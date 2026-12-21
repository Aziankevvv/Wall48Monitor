TEKKIT-VIDEOPLAYER: 60 MINUTEN / 96 kHz
=======================================
- Video: maximal 60 Minuten pro einzelnes YouTube-Video.
- Ton: 96 kHz Mono-DFPWM auf tape_drive_(tapedrive ID); Tempo 2.0 beim Abspielen.
  Tonhoehe und Songtempo bleiben richtig, da die Datei mit 96 kHz
  aufgenommen wird. Nach Ende setzt der Player das Laufwerk zurueck.
- Eine Stunde benoetigt bis zu 43.200.000 Byte. Eine Kassette mit nominell
  128 Minuten ist gross genug; eine 64-Minuten-Kassette bei 96 kHz nicht.
  Der Player prueft die echte Kapazitaet der eingelegten Kassette.
- Monitor: hd = feinste Skalierung, bis zu 320x180 und Ziel 20 FPS.
  hd10 = gleiche Bildpunkte, 10 FPS. Auch gross und normal bleiben.
- tape_youtube (nur Audio) bleibt 48 kHz. tape_install und tape_swap
  werden nicht geaendert. Diese 96-kHz-Tonspuren sind als [96k] beschriftet;
  bei separater Wiedergabe ohne tape_video brauchen sie manuell Tempo 2.0.

UPDATE
1. Auf Windows alte Bridge beenden. Die tape_bridge.py aus diesem ZIP in den
   bisherigen Ordner kopieren und starten. Deine Tekkit-Start.bat funktioniert
   weiterhin, wenn die neue Datei im selben Ordner liegt. Cloudflare darf
   alternativ im bisherigen Fenster weiterlaufen. NumPy muss vorhanden sein.
2. In Minecraft die tape_video.lua aus diesem ZIP hochladen und danach:
       tape_video setup
   Tunneladresse ohne Pfad und neuen Bridge-Schluessel eingeben.
3. Leere passende Kassette einlegen. Zuerst ein kurzer Test:
       tape_video demo hd
   Dann:
       tape_video "DEIN-YOUTUBE-LINK" hd
   Bei mehreren Monitoren: tape_video "DEIN-YOUTUBE-LINK" monitor_7 hd
   (monitor_7 durch den Namen aus peripherals ersetzen). Mit JA bestaetigen.

   48x max size monitor, einfach alle mit einem kabel modem verbinden und dann: tape_video wallsetup und alle bildschirme einmal anklicken, von oben links anfangen dann bis ganz nach rechts und dann solange bis man unten rechts ankommt

   4. wenn man ein computer als Host nimmt dann: tape_video host (ID vom remote computer) der 2 computer als remote dienen mit tape_video remoteconfig (ID vom computer) dann: tape_video menu

BEI LANGEN VIDEOS
- Bridge und Tunnel offen lassen. Die Bilddaten werden beim Abspielen
  in Teilen nachgeladen. Die Audioabschnitte werden vorab nacheinander
  direkt auf das Band geschrieben. Kein 43-MB-Download auf die CC-Festplatte.
- Der Player prueft Platz und fragt vor dem Schreiben. Bricht die Verbindung
  waehrenddessen ab, kann das Band teilweise ueberschrieben sein; dann mit
  derselben Testkassette neu starten. Es heisst bis zum Ende [96k unvollstaendig].
- Ein langer HD-Clip kann mehrere GB temporaeren Windows-Platz benoetigen,
  und die Aufbereitung kann deutlich dauern. Plane ca. 4 GB Platz fuer
  ein langes einzelnes Video ein, mehr bei mehreren Auftraegen.
- Wenn der Server Bildteile nicht rechtzeitig bekommt, hd10 versuchen.
  Die Bildaufloesung bleibt gleich. Strg+T beendet die Wiedergabe.
- YouTube muss die passende Quelle liefern (keine Playlist, kein Livestream,
  Limit der Quelldatei ca. 1.3 GB). Nur autorisierte Inhalte herunterladen.
