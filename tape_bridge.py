"""Private YouTube -> Computronics / CC video bridge. Run with py tape_bridge.py."""
from collections import Counter, deque
from concurrent.futures import ProcessPoolExecutor
import hashlib
import hmac
import json
import multiprocessing
import os
import re
import secrets
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import unicodedata
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

PORT = 8765
MAX_SECONDS = 16 * 60
MAX_BYTES = 6000 * MAX_SECONDS
MAX_VIDEO_SECONDS = 60 * 60
VIDEO_RATE = 96000  # Legacy single-drive requests keep their old format.
DUAL_MAX_SECONDS = 128 * 60
DUAL_RATES = (48000, 65536, 96000)
PLAYLIST_LIMIT = 100
LOCAL_MIX_ID = "TEKKIT_LOCAL_MIX"
LOCAL_MIX_FILE = Path(__file__).resolve().with_name("mix-links.txt")
LOCAL_MIX_MAX = 256 * 1024
# Number of parallel CPU workers for picture conversion; 1 = original serial mode.
FRAME_WORKERS = 10
USE_FIREFOX_COOKIES = True  # True: existing authenticated Firefox session on this PC
VIDEO_BYTES_PER_SECOND = VIDEO_RATE // 8
JOB_TTL = 4 * 3600
TOKEN = secrets.token_hex(16)
JOBS = {}
CONTROL = {}
CONTROL_TTL = 30
LIVE = {}
LIVE_TTL = 14
LOCK = threading.Lock()
CACHE = None
WALL_RATES = {"wall": 5, "wall10": 10, "wall20": 20}
HQ_RATES = {"hd": 20, "hd10": 10, **WALL_RATES}
JOB_PATH = re.compile(r"/job/([0-9a-f]{24})(?:/(audio|video)(?:/([1-9][0-9]{0,4}))?)?\Z")
VIDEO_ID = re.compile(r"[A-Za-z0-9_-]{11}\Z")
PLAYLIST_ID = re.compile(r"[A-Za-z0-9_-]{2,128}\Z")


def youtube_id(url):
    if not isinstance(url, str) or not (1 <= len(url) <= 1024):
        raise ValueError("Ungueltiger Link.")
    try:
        p = urlsplit(url.strip())
        if p.scheme != "https" or p.username or p.password or p.port:
            raise ValueError
        if p.hostname == "youtu.be":
            value = p.path.strip("/")
        elif p.hostname in ("www.youtube.com", "youtube.com", "m.youtube.com", "music.youtube.com"):
            if p.path == "/watch":
                value = parse_qs(p.query).get("v", [""])[0]
            elif p.path.startswith("/shorts/"):
                value = p.path.removeprefix("/shorts/").rstrip("/")
            else:
                raise ValueError
        else:
            raise ValueError
        if not VIDEO_ID.fullmatch(value):
            raise ValueError
    except ValueError:
        raise ValueError("Nur einzelne HTTPS-YouTube-Videos, keine Playlist oder Livestream.") from None
    return value


def invoke(argv, timeout):
    return subprocess.run(argv, shell=False, stdin=subprocess.DEVNULL, capture_output=True,
                          text=True, encoding="utf-8", errors="replace", timeout=timeout, check=True)


def playlist_id(url):
    if not isinstance(url, str) or not 1 <= len(url) <= 1024:
        raise ValueError("Ungueltige Playlist-Adresse.")
    p = urlsplit(url.strip())
    if (p.scheme != "https" or p.username or p.password or p.port
        or p.hostname not in ("www.youtube.com","youtube.com","m.youtube.com","music.youtube.com","youtu.be")):
        raise ValueError("Nur YouTube-Playlists per HTTPS.")
    values = parse_qs(p.query).get("list", [])
    if len(values) != 1 or not PLAYLIST_ID.fullmatch(values[0]):
        raise ValueError("Der YouTube-Link braucht eine gueltige list=-Angabe.")
    return values[0]


def auth_args():
    return ["--cookies-from-browser", "firefox"] if USE_FIREFOX_COOKIES else []


class LocalMixError(ValueError):
    """Short actionable error that may be returned to the authenticated player."""


def resolve_local_mix():
    try:
        with LOCAL_MIX_FILE.open("rb") as file:
            data = file.read(LOCAL_MIX_MAX + 1)
    except FileNotFoundError:
        raise LocalMixError("mix-links.txt fehlt neben tape_bridge.py auf Windows.") from None
    except OSError:
        raise LocalMixError("mix-links.txt konnte nicht gelesen werden.") from None
    if len(data) > LOCAL_MIX_MAX:
        raise LocalMixError("mix-links.txt ist zu gross (maximal 256 KiB).")
    try:
        # Windows PowerShell redirects with UTF-16 BOM; PowerShell 7 usually uses UTF-8.
        text = data.decode("utf-16" if data.startswith((b"\xff\xfe",b"\xfe\xff")) else "utf-8-sig")
    except UnicodeError:
        raise LocalMixError("mix-links.txt bitte mit UTF-8 speichern.") from None
    entries = []
    for line in text.splitlines():
        try:
            entries.append(youtube_id(line.strip()))
        except ValueError:
            continue
        if len(entries) >= PLAYLIST_LIMIT:
            break
    if not entries:
        raise LocalMixError("mix-links.txt enthaelt keine gueltigen YouTube-Links.")
    return dict(state="ready", mode="playlist", entries=entries, title="Lokale Mix-Liste")


def resolve_playlist(pid):
    if pid == LOCAL_MIX_ID:
        return resolve_local_mix()
    result = invoke([
        "yt-dlp","--ignore-config","--no-cache-dir","--flat-playlist",
        "--skip-download","--dump-single-json","--no-warnings","--encoding","utf-8",
        "--playlist-end",str(PLAYLIST_LIMIT),*auth_args(),"--",
        "https://www.youtube.com/playlist?list="+pid
    ],120)
    data = json.loads(result.stdout)
    entries = [e["id"] for e in data.get("entries", [])[:PLAYLIST_LIMIT]
               if isinstance(e,dict) and isinstance(e.get("id"),str) and VIDEO_ID.fullmatch(e["id"])]
    if not entries:
        raise ValueError("Keine Videos in der Playlist gefunden.")
    return dict(state="ready", mode="playlist", entries=entries,
                title=safe_title(data.get("title") or "YouTube-Playlist",pid))


def safe_title(title, video):
    title = unicodedata.normalize("NFKD", title).encode("ascii", "ignore").decode("ascii")
    title = "".join(c for c in title if 32 <= ord(c) <= 126).strip()
    return title[:75] or ("YouTube " + video)


def convert(video):
    with tempfile.TemporaryDirectory(prefix="tekkit-tape-") as directory:
        root = Path(directory)
        title = invoke([
            "yt-dlp", "--ignore-config", "--no-cache-dir", "--no-playlist",
            "--no-progress", "--no-color", "--no-warnings", "--encoding", "utf-8",
            "--max-filesize", "32M", "--match-filter", "!is_live & duration <= 960",
            "-f", "bestaudio", "-o", str(root / "source.%(ext)s"),
            "--print", "after_move:title", "--",
            "https://www.youtube.com/watch?v=" + video,
        ], 135).stdout.strip().splitlines()
        inputs = [p for p in root.glob("source.*") if p.is_file()]
        if len(inputs) != 1 or not title:
            raise ValueError("Keine Tonspur erhalten. Nur einzelne Videos bis 16 Minuten.")
        output = root / "tape.dfpwm"
        invoke([
            "ffmpeg", "-hide_banner", "-loglevel", "error", "-nostdin",
            "-i", str(inputs[0]), "-map", "0:a:0", "-vn",
            "-ac", "1", "-ar", "48000", "-t", str(MAX_SECONDS + 1),
            "-c:a", "dfpwm", str(output),
        ], 55)
        if not 0 < output.stat().st_size <= MAX_BYTES:
            raise ValueError("Tonspur ist leer oder laenger als 16 Minuten.")
        return safe_title(title[-1], video), output.read_bytes()


FPS = 6
SIZES = {"normal": (32, 12), "gross": (64, 24)}
AUDIO_PART_BYTES = 400000
HEX = b"0123456789abcdef"


def rgb_from_key(k):
    return tuple(((k >> shift) & 31) * 255 // 31 for shift in (10, 5, 0))


def video_palette(keys):
    histogram = Counter(keys[::4])
    if not histogram:
        raise ValueError("Keine Videobilder.")
    histogram.pop(0, None)  # black is always palette entry zero
    boxes = [[(rgb_from_key(k), weight) for k, weight in histogram.items()]] if histogram else []

    def shape(box):
        spans = [max(p[0][i] for p in box) - min(p[0][i] for p in box) for i in range(3)]
        axis = max(range(3), key=spans.__getitem__)
        return spans[axis] * sum(v for _, v in box), axis

    while len(boxes) < 15:
        ranked = [(shape(b), j) for j, b in enumerate(boxes) if len(b) > 1]
        if not ranked:
            break
        (_, axis), j = max(ranked)
        box = sorted(boxes[j], key=lambda v: v[0][axis])
        running, halfway = 0, sum(v for _, v in box) / 2
        for split, (_, v) in enumerate(box, 1):
            running += v
            if running >= halfway:
                break
        split = min(split, len(box) - 1)
        boxes[j:j + 1] = [box[:split], box[split:]]

    palette = [(0, 0, 0)]
    for box in boxes:
        n = sum(v for _, v in box)
        palette.append(tuple(round(sum(p[i] * v for p, v in box) / n) for i in range(3)))
    palette.extend([(0, 0, 0)] * (16 - len(palette)))
    return palette


def build_frame_encoder(cols, rows, per):
    # NumPy is needed only for the full-resolution modes. The old modes work
    # without any extra dependencies.
    try:
        import numpy as np
    except ImportError:
        raise ValueError("Video braucht NumPy: py -m pip install numpy") from None
    w,h=cols*2,rows*3
    frame_bytes=w*h*3
    lookup_levels = (np.arange(32768,dtype=np.int32)[:,None] >> np.array([10,5,0])) & 31
    lookup_levels = lookup_levels * 255 // 31
    weights = np.array([2,4,1],dtype=np.int32)
    hexbytes = np.frombuffer(HEX,dtype=np.uint8)
    bitvalues = np.array([1,2,4,8,16],dtype=np.int32)
    cells = cols*rows
    idx = np.arange(cells)

    def palette_for(chunk):
        sample = np.frombuffer(chunk,dtype=np.uint8).reshape(-1,h,w,3)[::max(1,per//6),::2,::2].reshape(-1,3)
        sample = sample.astype(np.int32) >> 3
        keys = (sample[:,0]<<10) + (sample[:,1]<<5) + sample[:,2]
        return np.asarray(video_palette(keys.tolist()),dtype=np.int32)

    def distances(p,q):
        return ((p-q)**2 * weights).sum(axis=-1)

    def encode_frame(frame,palette,lut):
        pixels = np.frombuffer(frame,dtype=np.uint8).reshape(rows,3,cols,2,3)
        pixels = pixels.transpose(0,2,1,3,4).reshape(cells,6,3).astype(np.int32)
        start = pixels[:,0]
        a = pixels[idx,distances(pixels,start[:,None,:]).argmax(axis=1)]
        b = pixels[idx,distances(pixels,a[:,None,:]).argmax(axis=1)]
        mask = distances(pixels,a[:,None,:]) < distances(pixels,b[:,None,:])
        n = mask.sum(axis=1)
        a = np.where((n != 0)[:,None], (pixels*mask[:,:,None]).sum(axis=1)//np.maximum(n,1)[:,None], a)
        b = np.where((n != 6)[:,None], (pixels*(~mask)[:,:,None]).sum(axis=1)//np.maximum(6-n,1)[:,None], b)
        qa, qb = a >> 3, b >> 3
        ai = lut[(qa[:,0]<<10)+(qa[:,1]<<5)+qa[:,2]]
        bi = lut[(qb[:,0]<<10)+(qb[:,1]<<5)+qb[:,2]]
        da = distances(pixels,palette[ai,None,:])
        db = distances(pixels,palette[bi,None,:])
        rev = da[:,5] < db[:,5]
        mask = np.where(rev[:,None], db[:,:5] < da[:,:5], da[:,:5] < db[:,:5])
        bits = mask @ bitvalues
        txt = np.where(bits == 0,32,128+bits).astype(np.uint8)
        fg = hexbytes[np.where(rev,bi,ai)]
        bg = hexbytes[np.where(rev,ai,bi)]
        return np.concatenate([txt.reshape(rows,cols),fg.reshape(rows,cols),bg.reshape(rows,cols)],axis=1).tobytes()

    def encode(chunk):
        palette = palette_for(chunk)
        lut = distances(lookup_levels[:,None,:],palette[None,:,:]).argmin(axis=1)
        out = bytearray(palette.astype(np.uint8).tobytes())
        view=memoryview(chunk)
        for i in range(len(chunk)//frame_bytes):
            out.extend(encode_frame(view[i*frame_bytes:(i+1)*frame_bytes],palette,lut))
        return bytes(out)

    return encode


_FRAME_ENCODER = None


def init_frame_worker(cols, rows, per):
    global _FRAME_ENCODER
    _FRAME_ENCODER = build_frame_encoder(cols, rows, per)


def encode_frame_part(chunk):
    return _FRAME_ENCODER(chunk)


def make_hq_frames(source, target, cols, rows, fps, notice, max_seconds=MAX_VIDEO_SECONDS, *, workers=None, demo_seconds=6):
    w, h = cols*2, rows*3
    frame_bytes = w*h*3
    per = min(fps*2, 900000//(cols*rows*3)) if cols > 160 else fps*2
    mode_filter = (f"fps={fps}:round=up:eof_action=pass,"
                   f"scale={w}:{h}:flags=lanczos:force_original_aspect_ratio=decrease:"
                   f"force_divisible_by=2,pad={w}:{h}:(ow-iw)/2:(oh-ih)/2,setsar=1,format=rgb24")
    if source is None:
        src = ["-f", "lavfi", "-i", f"testsrc2=size={w}x{h}:rate=30:duration={demo_seconds}"]
    else:
        src = ["-i", str(source)]
    cmd = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-nostdin"] + src + [
        "-map","0:v:0","-an","-t",str(max_seconds),"-vf",mode_filter,"-c:v","rawvideo",
        "-frames:v",str(max_seconds*fps),"-threads","1","-pix_fmt","rgb24","-f","rawvideo","pipe:1"]
    nworkers = FRAME_WORKERS if workers is None else workers
    if type(nworkers) is not int or not 1 <= nworkers <= 10:
        raise ValueError("FRAME_WORKERS muss eine ganze Zahl zwischen 1 und 10 sein.")
    # Windows uses spawn. Use the same clean-start model on Linux even
    # though this function also runs inside the bridge's job thread.
    if nworkers == 1:
        encode = build_frame_encoder(cols, rows, per)
        pool = None
    else:
        pool = ProcessPoolExecutor(max_workers=nworkers, mp_context=multiprocessing.get_context("spawn"),
                                   initializer=init_frame_worker, initargs=(cols, rows, per))

    submitted = count = 0
    progress_interval = fps*20
    next_notice = progress_interval
    pending = deque()
    start = time.monotonic()
    try:
        with target.open("wb") as out, tempfile.TemporaryFile() as logs:
            def write_completed(span, result):
                nonlocal count, next_notice
                out.write(result)
                count += span
                if count >= next_notice:
                    if shutil.disk_usage(target.parent).free < 256 * 1024**2:
                        raise ValueError("Zu wenig freier Speicher fuer die Videodaten.")
                    notice(f"HD verarbeitet: {count//fps} Videosekunden")
                    next_notice += progress_interval

            def check_time():
                remaining = (14400 if max_seconds > MAX_VIDEO_SECONDS else 7200) - (time.monotonic()-start)
                if remaining <= 0:
                    raise ValueError("Video-Aufbereitung dauerte zu lange. Kuerzeren Clip versuchen.")
                return remaining

            with subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=logs,stdin=subprocess.DEVNULL) as reader:
                try:
                    while submitted < max_seconds*fps:
                        check_time()
                        chunk = reader.stdout.read(per*frame_bytes)
                        if not chunk: break
                        span, remainder = divmod(len(chunk),frame_bytes)
                        if remainder or span > per or submitted+span > max_seconds*fps:
                            raise ValueError("Ungueltige HD-Bilddaten.")
                        submitted += span
                        if not pool:
                            write_completed(span,encode(chunk))
                        else:
                            pending.append((span,pool.submit(encode_frame_part,chunk)))
                            if len(pending) >= 2*nworkers:
                                saved_span,future=pending.popleft()
                                write_completed(saved_span,future.result(timeout=check_time()))
                    while pending:
                        span,future=pending.popleft()
                        write_completed(span,future.result(timeout=check_time()))
                    if reader.wait(timeout=15) != 0:
                        logs.seek(0)
                        raise ValueError("FFmpeg-Bildfehler: " + logs.read().decode("utf-8","replace")[-1000:])
                finally:
                    if reader.poll() is None: reader.kill()
    finally:
        if pool: pool.shutdown(wait=True,cancel_futures=True)
    if not count:
        raise ValueError("Das Video enthaelt keine Bilder.")
    return count, per


def convert_hq(video, size, cols, rows, key, notice, rate=VIDEO_RATE, max_seconds=MAX_VIDEO_SECONDS):
    if CACHE is None: raise ValueError("HD-Zwischenspeicher nicht verfuegbar.")
    fps = HQ_RATES.get(size, FPS)
    if size in SIZES: cols, rows = SIZES[size]
    target = CACHE / (key + ".frames")
    sound_target = CACHE / (key + ".dfpwm")
    try:
        with tempfile.TemporaryDirectory(prefix="tekkit-hd-") as directory:
            root = Path(directory)
            if video is None:
                title, source = "Tekkit HD Bildschirmtest", None
                sound = ["-f","lavfi","-i","sine=frequency=440:sample_rate=48000:duration=6","-af","volume=0.35"]
            else:
                notice("Lade YouTube fuer die HD-Aufbereitung ...")
                tl = invoke([
                    "yt-dlp","--ignore-config","--no-cache-dir","--no-playlist","--no-progress",
                    "--no-color","--no-warnings","--encoding","utf-8","--max-filesize","1300M",*auth_args(),
                    "--match-filter",f"!is_live & duration <= {max_seconds}","-f","best[height<=480]/bv[height<=480]+ba/best",
                    "-o",str(root/"source.%(ext)s"),"--print","after_move:title","--",
                    "https://www.youtube.com/watch?v="+video],(3600 if max_seconds > MAX_VIDEO_SECONDS else 1800)).stdout.strip().splitlines()
                inputs=list(root.glob("source.*"))
                if len(inputs)!=1 or not tl: raise ValueError(f"Kein Video oder Einzelvideo laenger als {max_seconds/60:g} Minuten.")
                title,source=safe_title(tl[-1],video),inputs[0]
                sound=["-i",str(source)]
            notice(f"Skaliere und berechne HD-Bildpunkte mit {FRAME_WORKERS} CPU-Prozessen ...")
            count,per = make_hq_frames(source,target,cols,rows,fps,notice,max_seconds)
            out=sound_target
            notice("Konvertiere Ton fuer die Kassette ...")
            invoke(["ffmpeg","-hide_banner","-loglevel","error","-nostdin"] + sound + [
                "-map","0:a:0","-vn","-t",str(count/fps),"-ar",str(rate),"-ac","1","-c:a","dfpwm",str(out)],300)
            audio_size = min(out.stat().st_size, count*rate//(8*fps))
            if not audio_size: raise ValueError("Das Video enthaelt keinen passenden Ton.")
            with out.open("r+b") as f: f.truncate(audio_size)
            return dict(state="ready", mode="video", title=title, rate=rate,
                        size=audio_size, audio_path=out,
                        cols=cols, rows=rows, fps=fps, frames=count, video_part_frames=per,
                        audio_part_bytes=AUDIO_PART_BYTES, palette_bytes=48, video_path=target)
    except BaseException:
        target.unlink(missing_ok=True)
        sound_target.unlink(missing_ok=True)
        raise


def forget(key):
    old = JOBS.pop(key,None)
    if old:
        for kind in ("video_path", "audio_path"):
            if old.get(kind):
                try: old[kind].unlink(missing_ok=True)
                except OSError: pass


def run_job(key, video, mode, size, cols, rows, rate=VIDEO_RATE, max_seconds=MAX_VIDEO_SECONDS):
    def notice(message):
        with LOCK:
            if key in JOBS:
                JOBS[key]["message"] = message
                progress = re.fullmatch(r"HD verarbeitet: ([0-9]+) Videosekunden",message)
                if progress:
                    JOBS[key]["encoded_seconds"] = int(progress[1])
                JOBS[key]["updated"] = time.monotonic()
        print(message, flush=True)
    try:
        if mode == "playlist":
            notice("Lese YouTube-Playlist ...")
            result = resolve_playlist(video)
        elif mode == "music":
            title, track = convert(video)
            result = dict(state="ready", title=title, size=len(track), rate=48000, audio=track)
        else:
            result = convert_hq(video,size,cols,rows,key,notice,rate,max_seconds)
    except subprocess.CalledProcessError as e:
        print(e.stderr.strip()[-1800:], flush=True)
        result = dict(state="error", message="Download oder Umwandlung fehlgeschlagen. Siehe Windows-Fenster.")
    except subprocess.TimeoutExpired:
        result = dict(state="error", message="Zeitlimit beim Download oder bei der Umwandlung erreicht.")
    except (ValueError, OSError, RuntimeError) as e:
        print(f"Fehler: {e}", flush=True)
        message = str(e) if isinstance(e, LocalMixError) or (isinstance(e, ValueError) and str(e).startswith(("Video braucht", "Kein Video", "Zu wenig"))) else "Keine passende Datei. Siehe Windows-Fenster."
        result = dict(state="error", message=message)
    with LOCK:
        JOBS[key] = dict(result, updated=time.monotonic(), _request=(mode,video,size,cols,rows,rate,max_seconds))


class Bridge(BaseHTTPRequestHandler):
    def setup(self):
        super().setup()
        self.connection.settimeout(12)

    def log_message(self, fmt, *args):
        pass  # No requests or credentials in logs.

    def reply(self, status, content, mime):
        self.send_response(status)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(len(content)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        try:
            self.wfile.write(content)
        except (BrokenPipeError, ConnectionResetError, TimeoutError):
            pass

    def json(self, status, payload):
        self.reply(status, json.dumps(payload, ensure_ascii=True).encode("ascii"), "application/json")

    def authorized(self):
        received = self.headers.get("X-Tape-Key", "").encode("latin-1", errors="replace")
        if not hmac.compare_digest(received, TOKEN.encode("ascii")):
            self.json(403, dict(message="Schluessel stimmt nicht. tape_youtube setup erneut ausfuehren."))
            return False
        return True

    def do_GET(self):
        if self.path == "/health":
            self.reply(200, b"Tekkit Tape Bridge OK\n", "text/plain; charset=utf-8")
            return
        if not self.authorized():
            return
        if self.path == "/auth":
            self.json(200, dict(ok=True))
            return
        match = JOB_PATH.fullmatch(self.path)
        with LOCK:
            job = JOBS.get(match[1]) if match else None
        if not job or time.monotonic() - job["updated"] > JOB_TTL:
            self.json(404, dict(message="Auftrag nicht gefunden oder abgelaufen."))
        elif match[2]:
            kind = match[2]
            asset = job.get(kind+"_path")
            if asset is not None:
                if not match[3]:
                    self.json(413,dict(message="Neue tape_video.lua aus dem Playlist-Paket verwenden."))
                    return
                p = int(match[3])
                if kind == "video":
                    length = job["palette_bytes"]+job["video_part_frames"]*job["cols"]*job["rows"]*3
                    exists = (p-1)*job["video_part_frames"] < job["frames"]
                else:
                    length = job["audio_part_bytes"]
                    exists = (p-1)*length < job["size"]
                if not exists:
                    self.json(404,dict(message="Dateiteil nicht vorhanden."))
                    return
                try:
                    with asset.open("rb") as f:
                        f.seek((p-1)*length)
                        content=f.read(length)
                    self.reply(200,content,"application/octet-stream")
                except OSError:
                    self.json(404,dict(message="Dateiteil nicht mehr im Cache."))
                return
            if job["state"] != "ready":
                self.json(409, dict(message="Datei ist noch nicht fertig."))
                return
            content = job.get(match[2])
            if content is None:
                self.json(404, dict(message="Der Auftrag enthaelt diese Datei nicht."))
                return
            if match[3]:
                self.json(404,dict(message="Dateiteile nur im Videomodus."))
                return
            self.reply(200, content, "application/octet-stream")
        else:
            self.json(200, {k: v for k, v in job.items() if k not in ("audio", "video", "video_path", "audio_path", "updated", "_request")})

    def live_status(self):
        writing = self.path.endswith("/write")
        try:
            length = int(self.headers.get("Content-Length","0"))
            if not 1 <= length <= 2048:
                raise ValueError
            body = json.loads(self.rfile.read(length))
            host, client = body["host"], body["client"]
            if any(type(n) is not int or not 0 <= n < 2**31 for n in (host,client)) or host == client:
                raise ValueError
            data = {}
            if writing:
                phase = body["phase"]
                if phase not in ("arming","idle","prepare","confirm","writing","playing"):
                    raise ValueError
                data["phase"] = phase
                for field in ("job","next_job"):
                    v = body.get(field)
                    if isinstance(v,str) and re.fullmatch(r"[a-f0-9]{24}",v):
                        data[field] = v
                approval = body.get("approval")
                if isinstance(approval,str) and re.fullmatch(r"[a-f0-9]{32}",approval):
                    data["approval"] = approval
                for field, cap in (("clip",100),("total",100),("audio",100),("position",DUAL_MAX_SECONDS),("duration",DUAL_MAX_SECONDS)):
                    v = body.get(field)
                    if type(v) is int and 0 <= v <= cap:
                        data[field] = v
                for field in ("title","note"):
                    v = body.get(field)
                    if isinstance(v,str):
                        data[field] = safe_title(v,"")[:100]
        except (ValueError,TypeError,KeyError,TimeoutError):
            self.json(400,dict(message="Ungueltige Statusdaten."))
            return
        now = time.monotonic()
        ident = host,client
        with LOCK:
            for k, item in list(LIVE.items()):
                if now - item[0] > LIVE_TTL:
                    del LIVE[k]
            if writing:
                if ident not in LIVE and len(LIVE) >= 24:
                    del LIVE[min(LIVE,key=lambda k:LIVE[k][0])]
                LIVE[ident] = (now,data)
                result = dict(ok=True)
            elif ident not in LIVE:
                result = dict(online=False)
            else:
                result = dict(LIVE[ident][1],online=True)
                def job_view(job_id):
                    if not job_id:
                        return None
                    j = JOBS.get(job_id,{})
                    if not j:
                        return None
                    v = dict(state=j["state"],message=j.get("message"),title=j.get("title"),
                             seconds=j.get("encoded_seconds"))
                    if j.get("fps") and j.get("frames"):
                        v["seconds"] = j["frames"] // j["fps"]
                    return v
                result["windows"] = job_view(result.get("job"))
                result["next_windows"] = job_view(result.get("next_job"))
        self.json(200,result)

    def control(self):
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 1 <= length <= 2048:
                raise ValueError
            body = json.loads(self.rfile.read(length))
            host, client = body["host"], body["client"]
            if any(type(n) is not int or not 0 <= n < 2**31 for n in (host,client)) or host == client:
                raise ValueError
            if self.path == "/control":
                action = body["action"]
                if action not in ("play","playlist","next","stop","confirm"):
                    raise ValueError
                url, mode = body.get("url"), body.get("size","wall20")
                if not isinstance(mode,str) or mode not in WALL_RATES:
                    raise ValueError
                cmd = dict(action=action)
                if action == "play":
                    cmd.update(url="https://youtu.be/"+youtube_id(url),size=mode)
                elif action == "playlist":
                    cmd.update(url="https://www.youtube.com/playlist?list="+playlist_id(url),size=mode)
                elif action == "confirm":
                    approval = body.get("approval")
                    if not isinstance(approval,str) or not re.fullmatch(r"[a-f0-9]{32}",approval):
                        raise ValueError
                    cmd["approval"] = approval
            else:
                code = body["ticket"]
                if not isinstance(code,str) or not re.fullmatch(r"[a-f0-9]{32}",code):
                    raise ValueError
        except (ValueError,TypeError,KeyError,TimeoutError):
            self.json(400,dict(message="Ungueltige Fernsteuerungsdaten oder unpassender Link."))
            return
        now = time.monotonic()
        result = None
        with LOCK:
            for k, item in list(CONTROL.items()):
                if item[0] <= now:
                    del CONTROL[k]
            if self.path == "/control":
                if len(CONTROL) < 32:
                    code = secrets.token_hex(16)
                    CONTROL[code] = (now+CONTROL_TTL,host,client,cmd)
                    result = dict(ticket=code)
            else:
                item = CONTROL.get(code)
                if item and item[1:3] == (host,client):
                    result = dict(command=CONTROL.pop(code)[3])
        if result is not None:
            self.json(200,result)
        else:
            self.json(429 if self.path == "/control" else 404,
                      dict(message="Zu viele offene Anfragen." if self.path == "/control" else "Anfrage abgelaufen oder ungueltig."))

    def do_POST(self):
        if not self.authorized():
            return
        if self.path in ("/control","/control/take"):
            self.control()
            return
        if self.path in ("/control/status/read","/control/status/write"):
            self.live_status()
            return
        if self.path != "/jobs":
            self.json(404, dict(message="Unbekannter Pfad."))
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 1 <= length <= 2048:
                raise ValueError("Ungueltige Anfrage.")
            body = json.loads(self.rfile.read(length))
            mode = body.get("mode", "music") if isinstance(body, dict) else None
            size = body.get("size", "normal") if isinstance(body, dict) else None
            if mode not in ("music", "video", "demo", "playlist") or not isinstance(size, str) or size not in (set(SIZES) | set(HQ_RATES)):
                raise ValueError("Ungueltiger Modus.")
            rate, max_seconds = VIDEO_RATE, MAX_VIDEO_SECONDS
            if mode in ("video", "demo") and ("rate" in body or "max_seconds" in body):
                rate, max_seconds = body["rate"], body["max_seconds"]
                if type(rate) is not int or rate not in DUAL_RATES or type(max_seconds) is not int or not 1 <= max_seconds <= DUAL_MAX_SECONDS:
                    raise ValueError("Ungueltige Bandparameter.")
            cols, rows = None, None
            if size in HQ_RATES:
                cols,rows=body.get("cols"),body.get("rows")
                if size in WALL_RATES:
                    if type(cols) is not int or type(rows) is not int or (cols,rows)!=(256,96):
                        raise ValueError("Ungueltige Monitorwand-Groesse.")
                elif type(cols) is not int or type(rows) is not int or not(64<=cols<=160) or cols%8 or rows!=cols//8*3:
                    raise ValueError("Ungueltige HD-Groesse.")
            video = (None if mode == "demo" else playlist_id(body["url"]) if mode == "playlist" else youtube_id(body["url"]))
        except (ValueError, KeyError, TypeError, TimeoutError):
            self.json(400, dict(message="YouTube-HTTPS-Link pruefen; bei Playlist muss list= enthalten sein."))
            return
        now = time.monotonic()
        with LOCK:
            for k, v in list(JOBS.items()):
                if now - v["updated"] > JOB_TTL:
                    forget(k)
            reuse = next((k for k, j in JOBS.items() if mode == "video"
                          and j.get("_request") == (mode,video,size,cols,rows,rate,max_seconds)
                          and j["state"] == "ready" and j["audio_path"].is_file()
                          and j["video_path"].is_file()), None)
            if reuse:
                JOBS[reuse]["updated"] = now
                key = reuse
            elif any(j["state"] == "working" for j in JOBS.values()):
                key = None
            else:
                while len(JOBS) >= 3:
                    forget(min(JOBS, key=lambda x: JOBS[x]["updated"]))
                key = secrets.token_hex(12)
                JOBS[key] = dict(state="working", updated=now)
        if reuse:
            self.json(200, dict(job=reuse, cached=True))
            return
        if not key:
            self.json(429, dict(message="Es laeuft schon eine Umwandlung. Bitte kurz warten."))
            return
        threading.Thread(target=run_job, args=(key, video, mode, size, cols, rows, rate, max_seconds), daemon=True).start()
        print(f"Auftrag: {mode} {video or 'Testbild'}", flush=True)
        self.json(202, dict(job=key))


def main():
    global CACHE
    print(f"Bildumwandlung: {FRAME_WORKERS} CPU-Prozesse", flush=True)
    missing = [exe for exe in ("yt-dlp", "ffmpeg") if not shutil.which(exe)]
    if missing:
        raise SystemExit("Nicht gefunden: " + ", ".join(missing) + ". PowerShell nach Installation neu starten.")
    if not shutil.which("deno"):
        print("Hinweis: Deno fehlt. YouTube kann deshalb scheitern.", flush=True)
    try:
        server = ThreadingHTTPServer(("127.0.0.1", PORT), Bridge)
    except OSError as e:
        raise SystemExit(f"Port {PORT} nicht verfuegbar. Alten Python-Testserver beenden. ({e})") from None
    print(f"Tekkit Tape Bridge laeuft auf http://127.0.0.1:{PORT}", flush=True)
    print(f"Schluessel fuer tape_youtube setup: {TOKEN}", flush=True)
    print("Schluessel nicht teilen. Strg+C beendet die Bridge.", flush=True)
    with tempfile.TemporaryDirectory(prefix="tekkit-hd-cache-",ignore_cleanup_errors=True) as cache, server:
        CACHE=Path(cache)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


def benchmark():
    if not shutil.which("ffmpeg"):
        raise SystemExit("FFmpeg nicht gefunden.")
    print("Gleicher 512x288-Testclip bei 20 FPS; kein Download, keine Kassetten.", flush=True)
    results, expected = {},None
    with tempfile.TemporaryDirectory(prefix="tekkit-benchmark-") as directory:
        for workers in (1,2,4,10):
            path = Path(directory)/"test.frames"
            start = time.monotonic()
            frames, _ = make_hq_frames(None,path,256,96,20,lambda _: None,
                                       workers=workers,demo_seconds=12)
            seconds = time.monotonic()-start
            with path.open("rb") as f:
                checksum = hashlib.sha256()
                for block in iter(lambda: f.read(1024*1024),b""):
                    checksum.update(block)
            fingerprint = (frames,checksum.hexdigest())
            if expected is not None and fingerprint != expected:
                raise SystemExit("Test fehlgeschlagen: Die Bilddaten weichen ab.")
            expected = fingerprint
            results[workers] = seconds
            print(f"{workers} Prozess(e): {seconds:.1f} Sekunden ({frames/seconds:.1f} Bilder/s)",flush=True)
    fastest=min(results,key=results.get)
    print(f"Alle Bilddaten identisch. Schnellster Test: FRAME_WORKERS = {fastest}",flush=True)

if __name__ == "__main__":
    multiprocessing.freeze_support()
    if sys.argv[1:] == ["--benchmark"]:
        benchmark()
    else:
        main()
