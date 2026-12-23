-- Tekkit Arcade Ultra: Skyline Expedition & Neonpass Kart.
local function playSkyline(...)
-- Skyline Sprint: CC:Tweaked 1.89+, local wall platformer.
local args={...}
local WALL_SETTING="tape_video.wall48"
local PW,PH,COLS,ROWS=32,16,8,6
local WIDTH,GROUND,FINISH=1320,35,1307
local palette={
    0xfff1cd,0xffae59,0xff5d9e,0x76dce7,0xfad769,0x93f1a0,0xffb2cc,0x31304c,
    0x9bc7ce,0x53a5a9,0x713fac,0x1d254e,0x774466,0x316963,0xef536b,0x101223
}
local hex="0123456789abcdef"
local unpack=table.unpack or unpack
local function clamp(n,a,b)return math.max(a,math.min(b,n))end
local function rectOverlap(x,y,w,h,xx,yy,ww,hh)
    return x<xx+ww and x+w>xx and y<yy+hh and y+h>yy
end

local grounds={{0,39},{47,40},{95,34},{137,36},{182,31},{222,38},
    {269,30},{307,34},{350,29},{388,38}}
local pads={{19,28,10},{54,28,12},{69,24,9},{99,28,11},{115,22,10},
    {141,29,13},{157,24,11},{187,27,10},{199,22,10},{228,27,14},{245,24,11},{274,28,12},{291,23,8},
    {310,28,10},{324,24,12},{354,28,12},{371,23,8},{394,27,12}}
local checkpoints={4,59,145,228,278,315,359}
local enemies={{23,34},{72,83},{112,125},{154,166},{198,210},{233,244},
    {283,294},{317,330},{359,373},{396,405}}
local pits={{39,47},{87,95},{129,137},{173,182},{213,222},{260,269},{299,307},{341,350},{379,388}}
local spikes={{250,4},{288,3},{333,3},{371,4},{399,3}}
local zones={
    {0,   "Twilight Woods",       "b","3","9","d","5","c","1"},
    {222, "Crystal Ruins",  "f","a","c","7","3","7","2"},
    {426, "Copper Canyon",  "c","1","8","7","1","c","e"},
    {650, "Snowy Pass",      "b","3","8","9","0","7","3"},
    {880, "Volcanic Caverns",   "f","7","c","a","e","7","1"},
    {1100,"Star City",    "f","b","a","7","2","7","3"},
}
local function region(x)
    for i=#zones,1,-1 do if x>=zones[i][1] then return zones[i],i end end
    return zones[1],1
end
local profiles={
    {33,6,26,8,36,7,31,9,38},
    {41,8,30,7,24,8,44,9,28},
    {27,7,41,9,39,8,25,9,33},
    {42,8,25,9,32,8,40,9,27}
}
for zi=3,#zones do
    local left=zones[zi][1]
    local right=(zones[zi+1] and zones[zi+1][1]) or WIDTH
    local shape=profiles[zi-2]
    local x=left
    for i=1,#shape,2 do
        local len=math.min(shape[i],right-x)
        if len<=0 then break end
        grounds[#grounds+1]={x,len}
        if i==1 or i==5 or i==9 then checkpoints[#checkpoints+1]=x+4 end
        if len>17 then
            local hy=zi%2==0 and 28 or 27
            pads[#pads+1]={x+7,hy,8}
            if len>=30 then pads[#pads+1]={x+18,hy-5,8} end
            if len>23 then enemies[#enemies+1]={x+11,x+len-8} end
            if zi>=4 and i~=1 and len>=30 then spikes[#spikes+1]={x+len-12,3} end
        end
        x=x+len
        if shape[i+1] and x+shape[i+1]+7<right then
            pits[#pits+1]={x,x+shape[i+1]};x=x+shape[i+1]
        end
    end
    if x<right then grounds[#grounds+1]={x,right-x} end
end
local pipes={{30,29,5},{122,28,6},{170,30,5},{240,29,6},{343,29,5},{452,28,6},
    {539,30,5},{691,29,6},{812,28,6},{942,29,5},{1031,28,6},{1144,29,6},{1261,28,6}}
local bonus={{15,25},{61,24},{104,25},{157,25},{228,24},{283,25},{379,24},
    {435,24},{518,24},{586,24},{665,25},{742,24},{826,25},{890,24},{974,25},{1060,25},
    {1113,25},{1200,24},{1287,25}}
local spring={{36},{84},{126},{169},{208},{255},{640},{870},{1090}}
-- Bonus and tube positions are fixed so both networked clients see the same terrain.

-- Minecraft 1.12 instruments, no DFPWM or resource pack.
local SFX={
    jump={{0,"pling",.39,10},{2,"pling",.27,15}},
    land={{0,"basedrum",.27,17}},
    spring={{0,"bass",.48,14},{1,"pling",.44,11},{2,"pling",.39,19},{4,"pling",.34,24}},
    stomp={{0,"snare",.47,6},{1,"bass",.39,13}},
    hit={{0,"snare",.53,7},{2,"bass",.34,5},{4,"bass",.26,1}},
    fall={{0,"bass",.43,12},{2,"bass",.34,8},{4,"bass",.27,4},{7,"bass",.22,0}},
    spike={{0,"hat",.54,16},{1,"snare",.4,15},{3,"bass",.36,6}},
    coin={{0,"pling",.43,17},{2,"bell",.37,22}},
    bonus={{0,"basedrum",.39,17},{1,"pling",.48,13},{3,"pling",.43,19},{5,"bell",.42,24}},
    checkpoint={{0,"chime",.44,8},{2,"chime",.43,13},{4,"chime",.41,17},{7,"bell",.36,20}},
    start={{0,"harp",.42,8},{2,"harp",.43,13},{4,"harp",.42,17},{6,"pling",.39,20}},
    pause={{0,"harp",.35,12},{3,"harp",.26,7}},
    resume={{0,"harp",.32,7},{3,"pling",.37,12}},
    reset={{0,"hat",.38,11},{2,"harp",.33,6},{4,"harp",.30,11}},
    finish={{0,"bell",.42,13},{3,"bell",.43,20}},
    win={{0,"pling",.51,13},{2,"pling",.48,17},{4,"pling",.46,20},{7,"bell",.46,24},{10,"harp",.4,20},{13,"bell",.44,24}},
    step1={{0,"hat",.13,9}},step2={{0,"basedrum",.15,21}},
    step3={{0,"hat",.16,15}},step4={{0,"snare",.14,21}},
    step5={{0,"basedrum",.17,11}},step6={{0,"hat",.13,22}},
    zone1={{0,"harp",.28,10},{4,"harp",.25,17}},
    zone2={{0,"chime",.32,16},{3,"chime",.29,22}},
    zone3={{0,"bass",.34,12},{4,"guitar",.30,12}},
    zone4={{0,"bell",.30,18},{3,"chime",.30,21}},
    zone5={{0,"basedrum",.37,11},{3,"bass",.34,8}},
    zone6={{0,"pling",.33,16},{3,"pling",.33,21},{6,"chime",.27,24}},
}
local priority={land=1,jump=3,coin=4,bonus=5,stomp=5,checkpoint=5,spring=6,
    start=6,pause=6,resume=6,reset=7,hit=8,fall=8,spike=8,finish=7,win=9}
local SOUND_WAKE="skyline_sfx_wake"
local SOUND_LEVEL="skyline.sound.level"
local SOUND_DEVICE="skyline.sound.speaker"
local function speaker(name)
    if name and peripheral.getType(name)=="speaker" then
        local device=peripheral.wrap(name)
        if device and type(device.playNote)=="function" then return device,name end
    end
end
local speakerSides={"right","top","back","bottom","left","front"}
local localSpeaker={}
for _,side in ipairs(speakerSides) do localSpeaker[side]=true end
local function findSpeakers()
    local found,seen={},{}
    local function add(name)
        if seen[name] then return end
        seen[name]=true
        local device=speaker(name)
        if device then
            found[#found+1]={name=name,device=device}
        end
    end
    local name=settings.get(SOUND_DEVICE)
    if name and name~="auto" and name~="all" then add(name);return found end
    for _,side in ipairs(speakerSides) do add(side) end
    for _,id in ipairs(peripheral.getNames()) do add(id) end
    return found
end
local function soundEngine()
    local api={}
    local devices=findSpeakers()
    local level=(settings.get(SOUND_LEVEL) or "on")
    local muted=false
    local clock,serial=0,0
    local queue={}
    function api.toggle() muted=not muted;queue={} end
    function api.wired()
        local shared={}
        if not muted and level~="off" then
            for _,out in ipairs(devices) do
                if not localSpeaker[out.name] then shared[out.name]=true end
            end
        end
        return shared
    end
    function api.add(id,skip)
        local phrase=SFX[id]
        if not phrase or #devices==0 or muted or level=="off" then return end
        if type(skip)=="table" then
            local available=false
            for _,out in ipairs(devices) do
                if localSpeaker[out.name] or skip[out.name]~=true then available=true;break end
            end
            if not available then return end
        else skip=nil end
        local fire=#queue==0
        for _,n in ipairs(phrase) do
            if #queue<48 then
                serial=serial+1
                queue[#queue+1]={at=clock+n[1],instrument=n[2],vol=n[3],pitch=n[4],
                    priority=priority[id] or (id:sub(1,4)=="zone" and 3 or 1),serial=serial,skip=skip}
            end
        end
        if fire then os.queueEvent(SOUND_WAKE) end
    end
    function api.worker()
        local timer
        while true do
            local event,id=os.pullEvent()
            if (event==SOUND_WAKE and not timer) or (event=="timer" and id==timer) then
                timer=nil
                if event=="timer" then clock=clock+1 end
                local best
                for i=#queue,1,-1 do
                    local n=queue[i]
                    if n.at<=clock then
                        if not best or n.priority>best.priority or
                            (n.priority==best.priority and n.serial<best.serial) then best=n end
                        table.remove(queue,i)
                    end
                end
                if best then
                    local vol=best.vol*(level=="quiet" and .45 or 1)
                    local refresh,attempted=false,0
                    for _,out in ipairs(devices) do
                        if muted then break end
                        if localSpeaker[out.name] or not best.skip or best.skip[out.name]~=true then
                            local ok=pcall(out.device.playNote,best.instrument,vol,best.pitch)
                            if not ok then refresh=true end
                            attempted=attempted+1
                            if attempted%24==0 then
                                -- Let game and network events run during very large fan-outs.
                                os.queueEvent("skyline_sfx_continue")
                                repeat
                                    local e=os.pullEvent()
                                    if e=="peripheral" or e=="peripheral_detach" then refresh=true end
                                until e=="skyline_sfx_continue"
                            end
                        end
                    end
                    if refresh then devices=findSpeakers() end
                end
                if #queue>0 then timer=os.startTimer(.05) end
            elseif event=="peripheral" or event=="peripheral_detach" then devices=findSpeakers() end
        end
    end
    return api
end
local soundDemo={"jump","land","step1","step2","step3","step4","step5","step6",
    "coin","bonus","spring","stomp","hit","fall","spike","checkpoint",
    "zone1","zone2","zone3","zone4","zone5","zone6","start","pause","resume","reset","finish","win"}
local function soundCommand(action,name)
    if action=="test" then
        local devices=findSpeakers()
        if #devices==0 then error("No speaker found. Check peripherals.",0) end
        if settings.get(SOUND_LEVEL)=="off" then error("Sound off. Run arcade.lua sound on first.",0) end
        local audio=soundEngine()
        print("Sound test on "..#devices.." speaker(s):")
        for _,out in ipairs(devices) do print("  "..out.name) end
        parallel.waitForAny(function()
            for _,id in ipairs(soundDemo) do
                print(id);audio.add(id);sleep(id=="win" and 1 or .42)
            end
        end,audio.worker)
    elseif action=="speaker" and name then
        if name=="auto" or name=="all" then settings.unset(SOUND_DEVICE)
        elseif speaker(name) then settings.set(SOUND_DEVICE,name)
        else error("No speaker named "..name,0) end
        settings.save()
    elseif action=="on" or action=="quiet" or action=="off" then
        settings.set(SOUND_LEVEL,action);settings.save()
    else
        local devices=findSpeakers()
        print("Speaker: "..#devices)
        for _,out in ipairs(devices) do print("  "..out.name) end
        print("Sound: "..(settings.get(SOUND_LEVEL) or "on"))
        print("sound test | on | quiet | off | speaker all/NAME")
    end
end

local starter={x=4,y=GROUND-5}
local PLAYER_W,PLAYER_H=3,5
local Game={}
function Game.new()
    local s={x=starter.x,y=starter.y,v=0,ground=true,face=1,t=0,coins=0,total=0,deaths=0,
        at=1,jump=0,coyote=0,phase="ready",coinsAt={},bugs={},flash=0}
    local function coin(x,y,kind)
        s.coinsAt[#s.coinsAt+1]={x=x,y=y,taken=false,kind=kind}
    end
    for _,p in ipairs(pads) do
        for x=p[1]+1,p[1]+p[3]-1,3 do coin(x,p[2]-2) end
    end
    for _,g in ipairs(pits) do
        coin(g[1]-1,31);coin(math.floor((g[1]+g[2])/2),27);coin(g[2]+1,31)
    end
    for _,p in ipairs(bonus) do coin(p[1],p[2],"block") end
    s.total=#s.coinsAt
    for _,e in ipairs(enemies) do
        s.bugs[#s.bugs+1]={x=e[1],a=e[1],b=e[2],d=1,alive=true}
    end
    return s
end

local function retry(s,emit,reason)
    emit(reason)
    s.deaths=s.deaths+1
    s.x,s.y,s.v=checkpoints[s.at],GROUND-PLAYER_H,0
    s.ground,s.coyote,s.jump,s.flash=true,0,0,0.65
end

local function catchTop(x,before,after)
    local top
    local function test(xx,yy,ww)
        if x+PLAYER_W>xx and x<xx+ww and before<=yy+0.01 and after>=yy then
            top=not top and yy or math.min(top,yy)
        end
    end
    for _,g in ipairs(grounds) do test(g[1],GROUND,g[2]) end
    for _,p in ipairs(pads) do test(p[1],p[2],p[3]) end
    for _,p in ipairs(pipes) do test(p[1],p[2],p[3]) end
    return top
end

function Game.tick(s,dt,move,shared,emit)
    if s.phase~="play" then return end
    local wasGround,previousFall=s.ground,s.v
    local _,oldZone=region(s.x)
    local oldCheckpoint=s.at
    s.t=s.t+dt;s.flash=math.max(0,s.flash-dt)
    if s.ground then s.coyote=0.11 else s.coyote=math.max(0,s.coyote-dt) end
    if s.jump>0 and s.coyote>0 then
        s.v,s.ground,s.coyote,s.jump=-40,false,0,0
        emit("jump")
    else
        s.jump=math.max(0,s.jump-dt)
    end
    if move~=0 then s.face=move end
    s.x=clamp(s.x+move*18*dt,0,WIDTH-PLAYER_W-1)
    local old=s.y+PLAYER_H
    s.v=math.min(44,s.v+93*dt)
    local yy=s.y+s.v*dt
    local landed=s.v>=0 and catchTop(s.x,old,yy+PLAYER_H)
    if landed then
        s.y,s.v,s.ground=landed-PLAYER_H,0,true
        if landed==GROUND then
            for _,p in ipairs(spring) do
                if s.x+PLAYER_W>p[1] and s.x<p[1]+3 then
                    s.v,s.ground,s.coyote=-50,false,0
                    emit("spring");break
                end
            end
        end
    else
        s.y,s.ground=yy,false
    end
    if s.y>48 then retry(s,emit,"fall");return end
    local _,newZone=region(s.x)
    if oldZone~=newZone and (not s.lastZoneSound or s.t-s.lastZoneSound>1.3) then
        s.lastZoneSound=s.t
        emit("zone"..newZone)
    end
    if landed and s.ground and not wasGround and previousFall>12 then emit("land") end
    if s.ground and move~=0 and s.t>=(s.nextStep or 0) then
        emit("step"..newZone);s.nextStep=s.t+.31
    end
    for i=s.at+1,#checkpoints do
        if s.x>=checkpoints[i] and s.ground then s.at=i end
    end
    if oldCheckpoint~=s.at then emit("checkpoint") end
    for _,e in ipairs(s.bugs) do
        if e.alive then
            if not shared then
                e.x=e.x+6*e.d*dt
                if e.x>e.b then e.x,e.d=e.b,-1 elseif e.x<e.a then e.x,e.d=e.a,1 end
            end
            if rectOverlap(s.x,s.y,PLAYER_W,PLAYER_H,e.x,32,4,3) then
                if old<=32.6 and s.v>=0 then
                    e.alive=false;s.y=32-PLAYER_H;s.v=-26;s.ground=false
                    emit("stomp")
                elseif s.flash==0 then retry(s,emit,"hit");return end
            end
        end
    end
    for _,p in ipairs(spikes) do
        if s.flash==0 and rectOverlap(s.x,s.y,PLAYER_W,PLAYER_H,p[1],GROUND-2,p[2],2) then retry(s,emit,"spike");return end
    end
    for _,c in ipairs(s.coinsAt) do
        if not c.taken then
            if c.kind=="block" then
                if s.v<0 and old-PLAYER_H>=c.y+2 and s.y<=c.y+2 and
                    s.x+PLAYER_W>c.x and s.x<c.x+3 then
                    c.taken=true;s.coins=s.coins+1
                    s.y,s.v=c.y+2,0
                    emit("bonus")
                end
            elseif rectOverlap(s.x-0.25,s.y,PLAYER_W+0.5,PLAYER_H,c.x-0.5,c.y-1,2,2) then
                c.taken=true;s.coins=s.coins+1;emit("coin")
            end
        end
    end
    if s.x+PLAYER_W>=FINISH and s.y<GROUND then s.phase="won";emit("finish") end
end

local function openDisplay(solo)
    local targets={}
    local w,h=PW*COLS,PH*ROWS
    if solo then
        local m=term.current()
        w,h=m.getSize()
        if w<26 or h<15 or not m.isColor() then error("An Advanced Computer with at least 26x15 text cells is required.",0) end
        targets[1]={m=m,w=w,h=h}
    else
        local names=settings.get(WALL_SETTING)
        if type(names)~="table" or #names~=COLS*ROWS then
            error("Run tape_video wallsetup on A first. Or use arcade.lua skyline terminal.",0)
        end
        local used={}
        for i,name in ipairs(names) do
            local ok=type(name)=="string" and not used[name] and peripheral.getType(name)=="monitor"
            local m=ok and peripheral.wrap(name)
            if not m or not m.isColor() or not m.blit or not m.getPaletteColor then
                error("Monitor #"..i.." missing or not an available Advanced Monitor.",0)
            end
            targets[i]={m=m,name=name}
            used[name]=true
        end
    end
    local d={w=w,h=h,targets=targets,last={}}
    function d.restore()
        for _,q in ipairs(targets) do
            if q.old then pcall(function()
                for i=1,16 do q.m.setPaletteColor(2^(i-1),unpack(q.old.palette[i])) end
                if q.old.scale then q.m.setTextScale(q.old.scale) end
                q.m.setBackgroundColor(q.old.bg);q.m.setTextColor(q.old.fg)
                q.m.clear();q.m.setCursorPos(1,1)
                if q.m.setCursorBlink and q.old.blink then q.m.setCursorBlink(true) end
            end) end
        end
    end
    local ok,err=pcall(function()
        for i,q in ipairs(targets) do
            local m=q.m
            local old={bg=m.getBackgroundColor(),fg=m.getTextColor(),
                scale=not solo and m.getTextScale() or nil,palette={},
                blink=m.getCursorBlink and m.getCursorBlink()}
            for j=1,16 do old.palette[j]={m.getPaletteColor(2^(j-1))} end
            q.old=old
            if not solo then
                m.setTextScale(2.5)
                local ww,hh=m.getSize()
                if ww<PW or hh<PH then error("Monitor #"..i.." is too small.",0) end
                q.extra=ww==PW+1
                q.x=math.floor((ww-PW)/2);q.y=math.floor((hh-PH)/2)
            else q.x,q.y=0,0 end
            for j=1,16 do m.setPaletteColor(2^(j-1),palette[j]) end
            m.setBackgroundColor(colors.black);m.clear()
            if m.setCursorBlink then m.setCursorBlink(false) end
        end
    end)
    if not ok then d.restore();error(err,0) end

    local function drawRow(q,id,y,t,f,b)
        local k=id*128+y
        local row=d.last[k]
        if row and row[1]==t and row[2]==f and row[3]==b then return end
        q.m.setCursorPos(1+q.x,y+q.y)
        if q.extra then t,f,b=t..t:sub(-1),f..f:sub(-1),b..b:sub(-1) end
        q.m.blit(t,f,b)
        if q.extra then t,f,b=t:sub(1,-2),f:sub(1,-2),b:sub(1,-2) end
        d.last[k]={t,f,b}
    end
    function d.row(y,t,f,b)
        if solo then drawRow(targets[1],1,y,t,f,b);return end
        local r=math.floor((y-1)/PH)
        for c=0,COLS-1 do
            local id=r*COLS+c+1
            local a,z=c*PW+1,(c+1)*PW
            drawRow(targets[id],id,(y-1)%PH+1,t:sub(a,z),f:sub(a,z),b:sub(a,z))
        end
    end
    return d
end

local hero={"111","101","888","33a","3aa","f.f"}
local bug={".ee.","e0e0","ee7e"}
-- These sprites use smaller subcells on the wall; collision still uses world units.
local heroFine={"..111.",".1444.","111881","101031","101031",".ee30.","e333aa","a33a.a",".a77a.","..77a.","..f.f.","..fff."}
local bugFine={"..eeee..",".e2242e.","e222222e","0e0e0e0e","e77ee77e",".ef..fe."}
local microChars={
    " ",string.char(129),string.char(130),string.char(132),string.char(136),
    string.char(144),string.char(133),string.char(138),string.char(147),
    string.char(153),string.char(150),string.char(156),
}
local textureTone={["0"]="8",["1"]="4",["2"]="a",["3"]="8",["4"]="1",["5"]="d",
    ["7"]="f",["8"]="9",["9"]="d",["a"]="c",["b"]="8",["c"]="7",["d"]="7",["e"]="1",["f"]="b"}

local ART_W=288
local ART={
{
"rff00b2100b",
"p4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b",
"pgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1ab",
"p00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab",
"p1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab1abhab",
"rff4ab214ab",
"rffhab21hab",
"p6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab6ab4ab",
"ppabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhab",
"prba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6ab",
"phabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpab",
"rffpba21pba",
"rffpab21pab",
"phbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapba",
"p6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab6bapab",
"ppbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahbapbahba",
"prab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6bafa1fa1fa1fa1fa16barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6barab6ba",
"rc5hba017a1013a10200101v1405f1402001012a1013a101fa14chba",
"rc24ba017a1011a10100101f140131401114090040131401b1401g4101001013a101g1a494ba",
"rc0hba017a1011b101v1401314100040121401b1401001013a101g1a47hba",
"p00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4bava11a1v14314004004004004004004004004004004004004004004004004004004004004214b14001ba100a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba",
"p1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba001n14004004004004004004004004004004004004004004004004004004004004004004004004214001aa1hba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba1bahba",
"p4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00ana1001714004004004004004004004004004004004004004004004004004004004004004004004004004004214g412a14ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a4ba00a",
"pgba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agbava1001n14004004004004004004004004004004004004004004004004004004004004004004004004004004004004214001aa100agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00agba00a",
"rbb00a011a101v141e00401a140100101k1a4200a",
"rba00a01na101001015141f00401g41012a14200a",
"pgca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00ala1001004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004l41001gca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00agca00a",
"rba00a0100101l140a00403f4c0b34c0800c0124c0131c0111c01bac01fac01gca3e00a",
"p1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca001a41f41f41f41f4cf4cf4c74c34c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c2ac3aceacfaceacfac1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca1cagca",
"rba4ca0100101l14018c42c00c01tca364ca",
"pgcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagc1a41c14c14e14f14f14f14bc4fc400c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00cvcavcajcajcajcajcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahcagcahca",
"rba4ca01la1010010a004033c40bfc40800c01vc101fc101fca027ca015ca3e4ca",
"ppcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcarca001n14314314314314314314314314314314314314314314314314314314314314314314314314314314314314314314314001n1apcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahca",
"prac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4caracka1001f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f4cf4cf4cf4cf4c541f1caacbacbacbacbacbac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4carac4caracbac3ac3ac3ac3ac00c00c00c00c00c00c",
"phcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcaeac6acf1cf1cf4c34c34c34c34c34c34c34c34c34c34c34c34c34c34c34c34c34c34c34c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c2ac2ac2ac2ac2ac6aceac6aceac6achcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapcahcapca00c00c00c00c00c00c00c00c00c00c00c00c",
"p6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac1ac1ac00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c1acmcapac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6capac6caoacfcagacfcagac00c00c00c00c00c00c",
"rb4pca016ac3f00c01vca2bpca",
"phacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpac1ac9ac1ac1ac1ac1ac1ac00c1ac1ac1ac1ac1ac9achacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacgac00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00cpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachac9ac1ac9ac",
"p6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6ac6ac6ac2ac00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c2ac2ac6ac6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6ac6ac6ac6ac2ac2ac2ac2ac2ac2ac2ac2ac2ac2ac2ac6ac6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acrca4acrca00cvca00cvca00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00cvca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6acpca6ac6ac6ac6ac6ac6ac2ac2ac2ac2ac2ac00c00c00c00c00c00c00c00c00c",
"ppachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpac1ac1ac1ac00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c1ac9achacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachac9ac1ac9ac1ac1ac1ac00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c1ac9ac1ac9achacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpachacpacb1cga1001341b41f4174c14c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00cgacgacgacoacgacoachacpachacpachacpachacpachacpachacpachacpachacpachac9ac1ac1ac1ac00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c",
"r01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac014ac016ac2300c016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac2300c016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca0121c0131c0111c2100c012ac014ac016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca016ac01rca2100c",
"r021ac2ahac111ac08hac061ac2800c021ac0dhac04gac1d00c02gac1ehac021ac2700c031ac13hac11gac0d00c",
"r2700c014ac4f00c154ac1300c224ac3200c2d4ac",
"r7900c011ac0100c01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac07gac0400c011ac0100c011ac0100c011ac0100c011ac0100c011ac0100c011ac0100c011ac0100c01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac01hac01gac011ac0100c011ac0100c01fca017ca033ca011ca012ca033ca01fca01gac4800c011ac0100c011ac0100c01hac01gac01hac01gac01hac01gac01hac01gac01hac",
"r4900c02fca017ca063ca02fca2900c014ac0100c014ac0100c014ac0100c014ac0100c014ac0100c014ac0100c014ac0100c014ac0100c014ac0100c014ac0100c014ac1f00c014ac0100c014ac0700c01vca017ca011ca0e00a013ca01fca01gac4c00c014ac0100c014ac0100c014ac",
"r4400c01fca017ca013ca0e00a012ca01bca01fca2a00c011ac0100c011ac0100c011ac0100c011ac0100c011ac0100c011ac2b00c01vca017ca011ca1400a012ca01fca4d00c011ac0100c",
"r0c00c014ac0100c014ac0100c014ac0100c014ac0100c014ac2b00c01vca017ca013ca1600a01bca01gac5b00c01fca011ca1a00a01bca01gac4c00c",
"r3c00c01fca017ca013ca1c00a012ca01fca5600c01vca017ca1f00a012ca01fca4a00c",
"r1a00c01fca017ca033ca0500a012ca043ca04fca0800c01vca02fca017ca013ca011ca2200a012ca01bca5200c01fca013ca2300a012ca01bca01gac4700c",
"r1600c01fca013ca011ca4600a012ca01bca4d00c01vca017ca0100a02fa701g7a2500a013ca01fca4500c",
"r1300c017ca011ca4d00a01bca4800c01vc7017c7013a708007013a701ba701fa72200a012ca01bca01gac4200c",
"r1000c01fca013ca5200a01bca01gac2200c01vca02fca0c3ca03fca01gac0b00c02fca01sac017c7011a70f00701ba701g7a2300a013ca01fca01gac1200c04fca017ca043ca04fca1f00c",
"r0d00c01vca017ca011ca2500a01fa7017a7023a706007023a701fa701g7a2300a013ca01gac1b00c01vca01fca013ca011ca1f00a01fa7011a714007012a701g7a2500a033ca07fca033ca011ca1200a012ca013ca02fca1600c01vc7013c701007",
"r0b00c01fca013ca2300a01va701fa7013a7011a70f007012a701ba701g7a2200a012ca01bca01gac1400c01vca01fca013ca2100a01va7017a719007012a701g7a4800a012ca013ca01fca01gac0f00c01vc7013c703007",
"r0800c01vca017ca02fa7083a701ba702fa71500a01va701fa7013a7011a716007012a701fa72300a012ca01bca01fca0d00c01fca017ca013ca2300a01va7013a71d007012a701g7a4b00a013ca01bca01fca01gac01gdc0700c01vc7017c705007",
"r0500c01fca01fa7017a7011a710007012a7023a703fa70700a03fa7023a71d007012a701fa72500a012ca023ca01bca02fca017ca033ca2600a01fa7011a721007013a701g7a4c00a011ad01lda0200a012ca023ca0100a017a707007",
"r02fca013ca01va7017a7011a71a0070137d29007012a701g7a1d00a01na701k7a3100a01va7017a7011a72500701ba74a00a01nad0100d012ad023ad011ad0200d0127d0137d01b7d01f7d05007",
"r0100a01va7013a71c00701l7d0100d020070137d28007012a701g7a1b00a0100701l7a2e00a01vad017ad0127d0700d0100701v7d01gd71f007012a701ba74700a01fad011ad0c00d0137d01f7d02007",
"r011a71e0070200d01ld70157d0100d2a00701ba71900a015a7020071000a03fa7073a704fa70c00a02fa7013ad011ad01vd701g7d0700d01nd701007012d70100d0127d01b7d1f007012a701fa74300a017ad011ad1000d0127d01b7d",
"r1e00701l7d0500d01a7d1b00701v7f01gf70e00701ba71600a01va70300701l7a0a00a01va701fa7013a7011a714007033a7011a70200701f7d0117d0300d011d701l7d0700d011d70200701bd701g7d0200d01b7d1f007012a701ba73b00a01na701k7a0200a017ad011ad1400d",
"r0100d0237d02f7d190070700d01f7d0177d0137d01cd70437d02f7d110070117f01lf70f007012a701g7a1400a015a70400701g7a0600a01va7017a7011a71c0070177d0117d0400d01nd701007012d70600d01nd70400701l7d0300d0127d01f7d2000701ba701g7a1700a02fa7017a7093a702fa701g7a1200a0100701l7a01vad011ad1600d",
"r0600d0127d0137d01f7d1400701n7d0900d01nd7010070700d0137d01f7d0d00701n7f0100f0127f11007013a701g7a1100a01va70500701aa70300a01va7017a7011a71c00701v7d0177d0700d011d70200701g7d0500d05007012d70500d0127d01gd720007012a701ba701g7a0e00a02fa7023a712007012a7013a701fa701g7a0600a013ad0500a015a7020071800d",
"r0a00d0127d0137d01b7d01f7d0c00702f7d0137d0117d0900d011d70100701k7d0900d01b7d01gd70a0070117f0200f01kf712007013a701gfa0f00a015a70600701g7a01fa7011a71d00701f7d0137d0800d01nd70300701ad70400d01ld70600701l7d0500d01nd7150070137d0e007012a7013a701ba705fa7033a7010070157f01lf701v7f01gf718007012a7013a702fa701lad0100d0400a01va70300701ad71700d",
"r1000d0127d01kd7010070437d0117d0200d015d701l7d0a00d0127d02007012d70b00d0137d01gd70700701n7f0300f0127f120070117f01lf70100d01gfa0c00a01na72400701v7d0177d0117d0a00d011d70400701g7d0300d080070500d1500701l7d0100d1900701v7f0100f01a7f0117f01lf71b00701v7d0200d01ld7033a7011a70400701g7d1600d",
"r1000d01vd70200701l7d0500d01vd70100701ad70a00d0400701l7d0c00d01b7d0137f050070117f0400f01lf71000701l7f0100f015fd0100d015f7012a701ba701g7a0900a01u7a01f7a2000701v7d0177d0117d0c00d01nd701gd703007018d70117d0200d01a7d01sd70700701ad70300d01a7d0137d014d7130070200d01ld7180070157f0300f0127f1b0070157d0300d010070177d01nd70500701ad71600d",
"r1000d015d7030070300d013d70100d015d70200701g7d0900d01kd7040070c00d015df0100f01gd70300701l7f0600f100070100f01vfd0200d01a7d04007023a701ba703fa7017a7023a70700701k7d0800d0127d0337d0af7d0237d1100d011d70400701k7d0300d011d70700701b7f0400d01vd71300701l7d0200d0127d1700701v7f0500f01kf71900701v7d0600d01u7d01gd7040070137d1600d",
"r0f00d01nd70400701ad70100d015d70100701fd7030070157d0a00d01gd70200701v7d0157d0a00d01vdf0200f01adf0127d01gd7010070700f01lf70e0070157f0100f015fd0300d01gd713007012d72800d015d70600701g7d0100d01nd70800701af701gfd0300d011d7130070400d01kd7160070117f0500f01a7f190070157d0600d01vd70500701ad71600d",
"r0f00d0177d014d70300701j7d01vd70500701v7d0a00d013d7011d702007012d70b00d015df0300f01gfd0100d01kdf0600f01vf701ff70e00701u7f01nfd0400d01a7d0900701v7d0177d011d70800701ad72600d01nd701f7d01gd7040070137d0117d01vd70a00701ad70200d01nd70600701v7d01f7d01b7d0a00701l7d0400d0127d1500701n7f0700f01gf70b00701v7d01gd7010070137f0800701v7d0700d011d70600701k7d1500d",
"r0f00d01nd704007012d7015d70500701ud701fd70900d01a7d0400701ad70900d01ndf0400f01adf0100d017fd01sdf0500f01a7f0f0070117f011fd0100d01vd7010070200d01gd7080070100d015d7080070237d0300d01ndf01kfd2200d01vd70500701ad70100d0127d0100d015d70700701v7f01f7f01gfd0100d0177d01kd705007012d70300d01b7d08007017d70400d01kd71300702f7d01uf701gdf0600f01a7f0b0070117d01ld701l7f0100f0700701v7d0117d0700d01gd70500702f7d1500d",
"r0e00d01vd70500701gd70700701n7d0a00d01kd70200701v7f0100f01k7d0800d011df0500f01kfd0100d011df0600f01kf70d00701af701n7d0200d015d7010070200d01a7d0700701ad70100d0117d0100d011d70600701ad70400d0100f01lfd2200d011d70600701k7d0100d01nd708007012f7013fd011fd0100d01vd70700701ad701gfd0200d0127d01gd7060070157d0500d01gd70d00701f7d0177d0137d0400d01vdf0800f01gfd0237d02f7d050070157d0100d01vd70200f01kf70400701f7d0137d0900d01vd70500701ad71600d",
"r0e00d0127d015d70b0070157d0c00d010070157d011df0100f01gfd01vd70100701vd701g7d0300d01ndf0600f012df01ndf0700f0127f0e00701ud701gfd01nd70200701l7d0100d013d70200701v7d01sd701gd70200701v7d0147d0100d015d70800701k7d0200d01ldf0200f2100d01q7d03f7d01gd701n7d0337d01vd70a00701ad70200d011d7070070117f01lfd0400d0127d01gd70300701n7d0600d0127d0900701v7d0177d0117d0800d015df0700f01jfd011fd0600d0237d01b7d0300d01gdf0100f0127f0177d0137d0117d0c00d011d70600701k7d1500d",
"r0e00d01vd70b00701n7d0a00d01kd703007015df0200f012df015d701007011d701l7d0300d017fd01sdf0400f012df0100d0900f01a7f0c00701qf701ff7011fd01u7d0200701v7d0100d01ldf01v7d0177d0200d011d70300701g7d01nd70a00701g7d0100d0300f01lfd2400d01ld701l7d0300d011d70700701v7f03f7f0147d015d70500701v7d01f7d01l7f0200f0600d01ld702007017d701s7d0400d01a7d0600701v7d01f7d0137d0b00d01ndf0800f012df0d00d01gdf0100f01adf0f00d01kd706007012d701g7d1400d",
"r0800d01fdf0500d0177f0157d01ldf0137f0100701n7d01kd7050070117d0900d023d70300701n7f0200f012df03007012d70400d011df0500f011df0800f023f70d00701l7d0100d015d70300701g7d0100d01qdf0200d0127d0200d010070100d01vd70800703f7d01d7d015df0400f2400d01ld701l7d0200d0127d0200d0127d01vdf0100f01lf701l7f01lf701l7f0300f01adf0117d0400d01ld701l7d0100d0300f01lfd0500d011d7030070117d0500d01kd702f7d0177d0137d0f00d017fd01sdf0800f01lfd0b00d01ldf0300f01gfd0f00d01f7d0137f01kf701l7f01vfd015fd1600d",
"r0700d01ndf0100f0400d01vdf01vfd0100d01afd0100f0100701h7d0500701l7d0300d0127d012d70500d02f7d040070200f01vf7015f70300701l7d0200d01ldf0700f01fdf0700f01adf0127d01f7d0b00701v7d0100d01nd701gd702007018d70117d0100d012fd0500d0137d0100d0167d0337d0117d0100d01ld701l7d0400d01vdf0500f01lfd1b00d01ndf01kfd0e00d015df0100f01lf701l7f01lf701l7f0400f01kfd0400d01ld701l7d015df0400f01gfd0300d01a7d01sd7020070157d1600d01vd7010070300d011df0900f01gfd0900d01afd01kdf0300f011fd0f00d015df0100f01lf701l7f0100f01gfd1600d",
"r0700d011df0100f01gfd0300d012fd0300d01gdf0137f01gf70400701v7d0500d01b7d0157d0500d01vd70400701af70200f01gf7040070100d01vdf0700f013fd0900f01kfd0100d0127d01b7d01gd70800701ud701fd701vd70400701k7d01mdf0e00d01ld701l7d0400d015df0500f01ffd1a00d01vdf0100f01lfd0400d015df01lfd0700d01ndf01ffd01gdf01a7f0157f0127f0117f0200f01adf0600d01a7d01qd70500f01adf0400d011d701007018d7023d701g7d1400d015d70100701g7d0100d015df0800f01nfd013fd01ud7010070800d01vdf0400f01adf0e00d01ndf0200f01a7f0157f0100f012df0b00d01g7d0a00d",
"r0500d015d701af70200f01lfd0700d01afd0100f0127f04007012d701n7d0300d0127d01g7d0600d015d70500701g7f01kd7011f70400701ad7012fd0100d011df1000f01gfd0300d0127d0137d01b7d04f7d0177d0137d0100d0167d0237d010070237d0100d01qdf0d00d01ld701l7d0400d011fd011df0400f01kfd0600d015df01lfd1200d015df0200f0300d01vdf0100f01adf0900d011df0700f01kfd0600d015df0600f01kfd0200d01nd705007012d71300d01vd70200701ad701ndf03ffd0700f01gfd015d70100701g7d0700d016fd013fd01kd701k7f023fd0e00d012fd014df0300f012df013df1600d",
"r0400d01vd70100701qf70200f01vfd0200d01vdf012df0400d01kdf01ff7015f70300701v7d0500d0187d0500d01nd70600701af70700701g7d015df0e00f03ffd01dfd1000d010070300d012fd01kfd0c00d0127d0117d0400d01ldf0600f01gfd0400d01vdf0100f01adf1100d01ndf01gdf0200f015fd0200d015df0200f01gfd0700d015df0900f01gfd0400d01ndf01ffd0500f01gfd0300d0177d014d70400701g7d1300d011d70300701g7d0200d01ndf0700f01tf70200701l7d0800d01vd70100701l7f1100d01afd0500f0900d01g7d01nd7013d701g7d0900d",
"r0400d01ld70100701n7f0200f012df0200d015df0100f0400d012fd01kf70400701ud701g7d0400d013d701ad70400d01u7d01f7d0400701n7d01od7060070137d01mdf0900f01jfd011fd01ndf0100f01adf2c00d01vdf0700f012df0400d015df0100f01nfd1100d01ndf0300f01adf0100d01ndf0300f01adf0600d01ndf0600f01ffd0300f012df0500d01ndf0500f01adf0300d01nd705007012d71200d01nd70400701ad70100d01vdf0800f015f7030070800d015d7020070f00d01vdf0200d01bfd01gdf0300f01kfd0700d01vd701ad7015d70100701ad70900d",
"r0400d01md701007012d70100d0100f0200d01vdf0200f01lfd0400d01kdf01gf7040070117d0400d01b7d01f7d0147d0400d01ld70500701i7d0100d011d70400701bd703ffd017fd013fd0100f013fd0500d011df0200f01kfd1500d01kfd0700d015df01lfd01vd7010070a00d01ufd01ffd0500f01kfd0400d01ndf0100f01vfd1200d0400f01nfd0100d01ufd0300f01jfd0500d01vdf0400f02ffd01nfd0100d017fd033fd011fd0400d011df0300f01vf7010070100f01kfd0100d01vd70400701v7d02f7d0157d1100d01u7d0400701n7d0100d011df0600f01vfd01ff70400701l7d0600d01vd70300701l7d1200d01ldf018df0200f01adf0700d011d70400701g7d0800d",
"r0400d0117d01ld701l7d0100d013fd0200d01ufd0200f01vfd0300d02ff701df7018d70137d010070117d0b00d01vd70600701ad7015d7060070500d0100f0500d01afd014df0200f01gfd1500d015fd0600d01vdf0100f01adf015d7010070b00d015df0600f01gfd0300d01ufd0100f012df0100f011fd0f00d01ldf0500f01gfd01ndf0300f012df0500d012fd1000d015df0400f011f70100701bf701ffd0100d0127d0300d01ld701l7d1400d015d70500701qfd043fd0100d01ldf01lfd0100d015d70400701f7d0600d01u7d0300701v7d1200d01afd017fd0200f01nfd0600d01nd70500701t7d0800d",
"r0b00d015df0300f01gfd0200d0127d0100701n7d0137d0100d018d70100d018fd014fd0900d015d70e00701ad70400d0100f0500d01ndf0300f012df1c00d011df0100f01nf70200701l7d0900d01ndf0700f012df0300d01ndf0200f01nfd1000d0400f01lfd0100d01vdf0400f01vfd015fd0b00d014fd0900d011fd01ndf0200f01lf70200701k7f01gfd0500d01ld701l7d1300d01nd706007012d70500d01ldf01lfd0100d01ud70400701ad70600d01nd703007012d71300d01qfd01ffd0100f01ffd0600d0177d014d7040070900d",
"r0a00d018fd01kdf0300f011fd0300d01kd70100701g7d0100d01f7d0b00d01nd701f7d0600701u7d01f7d0500701n7d0137d0a00d011fd011df0200f01kfd1b00d01ndf0200f01u7f0200701v7d0800d01vdf0500f01vfd03ffd015fd0100d01vdf0200f01vfd0d00d01nd701k7d0100d01ldf0400f015fd0100d012fd01ndf0300f012df0c00d013df0900d01vdf0300f01sf70200701n7f012df0400d01vdf01gfd1400d0177d01sd70400701ad70600d01ldf01lfd0100d011d70500701k7d0400d01vd70400701v7d0157d1400d0100f0700d01nd705007013d70800d",
"r0a00d01vdf0400f01adf0200d01vd701fd701007012d70e00d01nd706007012d7015d70600701g7d0a00d01qfd01ffd01gdf01vfd01ffd1b00d011df0200f015f7030070800d012fd0100d01vd70100701l7d01ldf01lfd0500d012fd01ndf0100f011fd0d00d01ld701ad70100d0400f01vfd015fd0100d01vdf0500f01adf1500d011df0300f0167f0137f010070137f0100f01adf0300d011df01lfd1500d011d70500701k7d0700d015d70500701v7d01f7d0400d0127d01nd703007012d71c00d01vd7070070117d0700d",
"r0a00d016fd023fd0100f0400d0127d0237f0137d0117d0c00d01vd70f007012d70c00d01ldf01lfd1b00d01afd01sdf0100f01nf701gf7030070157d0900d011d701007012d701ldf01lfd0500d01vdf0100f01adf033df01bdf0900d01l7d01ld70100701qfd01kdf0300f012df0200d016fd023fd01kdf01lfd1600d01qfd03ffd013fd01kdf01nfd0137d0500d015df0100f01vfd1400d015d70700701g7d0600d0117d01nd704007012d70500d01vd70500701ad71b00d01u7d01f7d0500701l7d0800d",
"r0d00d01ffd0500d01afd01ffd015fd0d00d011d71000701ad72900d01hdf0200f011f70300701k7d0900d011d70200701m7d011fd0500d01ufd02ffd01gdf01nfd023fd0800d01a7d014d70200701ed70500f01adf0400d01ldf01lfd1b00d01ldf01lfd0500d01vdf0300f01gfd1200d0187d0437d010070a00d01vd70600701ad70400d0167d0237d01kd701l7d1e00d015d70400701v7d0900d",
"r1400d01udf0d00d01a7d0537d010070100d0167d0437d01kd701l7d2d00d012fd0100f01q7f02f7f0100702f7d0800d0127d015d70200701g7d0900d01ldf01lfd0a00d01nd7030070117f0600f01kfd2000d01ldf01lfd0600d011df0200f01gfd1700d010070a00d011d70400703f7d0147d0600d01ld701l7d1d00d01nd705007012d701v7d0800d",
"r1000d01vdf04fdf01kfd1200d010070600d01ld701l7d2c00d012fd014df0400f010070a00d0187d0137d01kd701n7d0117d0900d012fd011fd0a00d01od70200701af701n7d014df0400f01gfd2800d012fd0100d01ldf01lfd1800d0137d0900d0127d0400d010072800d01vd704f7d01gd701n7d0137d0117d0800d",
"r0e00d01qfd015fd01afd01ffd0100f033fd1200d010070600d01ld701l7d2d00d01kdf0400f0137f0c00d01a7d0157d1600d011d70300701n7f0500f012df5300d010072d00d01ld701l7d0a00d",
"r1200d0100f4c00d01gdf0100f01vfd02ffd015fd2200d0127d0200d01ld701ad70700f01adf5200d0137d2d00d01ld701l7d0a00d",
"r1200d01ffd4900d012fd0300d01ldf01lfd2800d01a7d017fd033fd01kdf01lfd8f00d",
"r6000d01ldf01lfd2d00d01ldf01lfd8f00d",
"r8f00d012fd011fd8f00d",
"rff00d2100d",
"rff00d2100d",
"rff00d2100d",
"rff00d2100d"
},
{
"rff00f2100f",
"p4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f",
"pgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bf",
"p00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf",
"p1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bflbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf",
"r954bf0128f4a4bf0188f3f4bf",
"rffhbf21hbf",
"r5c4bf01g8fc34bf",
"ppbfhbfpbfhbfpbfhbfpbfhbfpbfg8fpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfefbpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfefbpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbf",
"prfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfbvf85b8ff8rfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb28frfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfjfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfqfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfqfb4bfrfb4bfrfb4bfjfbhf3c3f4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bf",
"phbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfa8bpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfg8fpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfefbpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbf13fpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfrbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbf",
"p6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfpfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfbfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfk3f6bfrfb6bfrfb",
"rffpbf1bpbf0133b01n3b04pbf",
"prfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfb9fbrfbpfb",
"rffpbf1fpbf016fb01pbf",
"r52pfb019fbcdpfb",
"prbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbf48bpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbf",
"phfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfb18bpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfb",
"p6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fb5b8fb8rbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf",
"ppfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfba8bpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfb",
"r684fb0123bb54fb01vb8014fb",
"rffhfb21hfb",
"rff4fb214fb",
"pgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfbgfbhfb",
"p00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00bg8b00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b18b00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb",
"p1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb13bgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fb10b1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbg8b1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfbg8bgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb28bgfb1fbgfb1fbgfb88bgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb",
"p4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb18b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b",
"pgfb00bgfb00bgfb00bnb000bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00b",
"r0500b0120b01kb00130bb700b01fb801ab801g8b5e00b",
"r1300b01vb85e00b01vb84d00b0158b5f00b",
"pgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00b48b00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00bgab00b",
"p00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab",
"p1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abg8b1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab",
"rff4ab214ab",
"rffhab21hab",
"rce4ab0e00b444ab",
"ppabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpab1ab9ab1ab1ab1ab1ab1ab00b00b00b1ab1ab1ab9ab1abpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpab1ab1ab00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b1ab9abhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhab",
"prba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6ab4ab6ab4ab6ab4ab6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6ab4ab6ab4ab2ab00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b2ab00b6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abjba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6ab00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrbamabrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6ab",
"phabpabhabpabhabpabhabpabhabpabhabpabhabpabebapabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhab9ab1ab1ab1ab00b00b00b00b00b00b00b00b00b00b00b00b00b1ab1ab1ab1ab1ab9ab1ab9ab1ab9ab1ab9ab1ab9ab1ab9ab1ab1ab1ab1ab00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b1ab9abhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabebapabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpab1ab1ab00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b00b1ab1abpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpabhabpab",
"r24pba026ab012ab4700b022ab4dpba026ab012ab2700b022ab37pba",
"r06pab01rab1bpab021ab4d00b011ab019ab29pab039ab091ab079ab06pab049ab021ab3000b011ab019ab33pab",
"r01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01eab016ab5400b012ab01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01eab016ab012ab2600b06fba01gab2800b022ab01eab01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01eab016ab01eab016ab082ab01aab016ab01eab016ab01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba",
"r01mba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01bab021ab5900b01bab019ab01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab016ba01rab019ab013ab011ab2500b01fba017ba013ba0a00a012ba013ba01fba2900b013ab011ab01bab019ab01bab019ab01bab019ab01bab019ab01bab019ab013ab011ab013ab011ab1600b013ab011ab01bab019ab01bab016ba01rab",
"r0100b022ab01eab01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba016ab012ab6000b012ab01eab01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba01pba01hba016ab01eab016ab012ab2600b01vba017ba011ba1200a012ba01fba5300b",
"r0500b012ab013ab01bab01kba0a4ba02bab013ab011ab0200b02fba023ba011ba0500a012ba023ba01bba02fba1a00b02fba017ba023ba0800a012ba013ba01bba01fba2a00b023ab08bab023ab011ab2800b01vba017ba011ba1800a013ba01gab5000b",
"r0b00b052ab0500b01vba017ba013ba1300a012ba013ba01bba02fba0c00b03fba023ba1400a012ba01bba01gab5800b01fba013ba1e00a012ba01fba4e00b",
"r1300b017ba011ba2000a023ba011ba2000a012ba01bba5200b01vba017ba013ba2300a012ba01fba4c00b",
"r1000b01vba013ba4900a013ba01gab3000b03fba073ba01bba04fba01gab0900b03fba013ba011ba2900a012ba01bba4a00b",
"r0e00b01fba011ba4d00a012ba01fba2900b01fba017ba013ba4c00a01bba4600b01vb701fb7",
"r0c00b01fba011ba5100a012ba01fba2300b01vba01fba013ba2200a01fa7017a7013a707007023a701fa72300a013ba01gab2200b06fba1900b01fb7013b702007",
"r0700b01vb701fb7013b7011b706007012a7013a701ba701fa701g7a4b00a012ba01bba1e00b01vba017ba011ba2100a01va7017a7011a70f007013a701fa72200a012ba01bba01gab1700b02fba023ba011ba0d00a023ba01bba02fba0e00b017b7011b704007",
"r0400b01vb7017b7011b710007013a701ba701g7a4a00a01bba01gab1900b01fba011ba2100a01fa7013a71600701ba701g7a2200a012ba01bba01fba0e00b01vba01fba017ba013ba1c00a093ba017a707007",
"r0200b01fb7011b717007013a701ba701fa71500a01va702fa7017a7073a702fa72600a012ba01fba1300b01vba01fba013ba2100a01fa7013a71b00701ba72500a012ba023ba05fba033ba011ba2800a017a709007",
"r01fb7011b71d007012a7013a701ba702fa70700a01va702fa7017a7023a710007012a701ba701fa72500a013ba01fba01gab0c00b01fba017ba011ba0600a03fa71700a01fa7017a7013a72000701ba75500a017a70b007",
"r44007012a701ba701g7a2600a023ba01bba03fba017ba023ba011ba0300a01va7017a7013a7011a70a007012a7033a705fa70200a01va703fa7017a7013a7011a725007012a701g7a4d00a01va901fa9033a90337901b7901f7908007",
"r47007013a701g7a2e00a01fa7013a748007012a701g7a4800a01va9017a9011a90b0090137901f7905007",
"r0137901b7901f7946007012a701g7a2900a01va7017a72500704f7901g972300701ba74500a01fa9011a9100090127901b7903007",
"r040090137901f7945007012a701g7a2500a01fa7011a72100701v7901f79013790117908009012790137901f7920007012a701fa72600a01va709fa701g7a1000a01fa9011a9140090127901b7901007",
"r060090127901b7901g9744007012a701g7a2100a01fa7011a72000701f7901779011791000901b7901g971f007012a701g7a1f00a01fa7017a7013a70f007012a7023a701ba708fa701g7a011a91800901279",
"r090090127901b794400701ba701g7a1d00a01o7a01e7903f7901g970200701g871800701f7901379160090137901g971f007012a701g7a1900a01va7017a7011a71d00701v79011791b009",
"r0c0090137901f794300701ba701g7a1600a01va9017a9013a90800901v930119301l830137301b7902f791000701f7901779011791b00901b7920007012a701fa71400a01fa7013a71f00701v79013791d009",
"r0f0090137901b7901f790f00701v7902f79017790737902f792500701ba701g7a1100a01va9017a9011a90900901v93011930200301l830200301b93030090237901b7907f7902379210090127901b792100701ba701fa70d00a01fa7017a7011a72000701v79013791e00901v9a",
"r13009012790237901b7904f790437910009012790137901f7923007013a701fa70d00a01va9013a90c00901l930300301q3803003320090127901g971d00701g2704007023a706fa7017a7013a7011a72200701v79013790d00901n9201ga9100090179a0100a",
"r3300901b7901g9723007013a701fa70800a01va9013a90e00901l930300301l38030033400901b791a00701v7a0117a01l2a01b7a2e00701f79011790d00901v9a0119a01l2a0100a01b9a0e00901n9a0100a01na2",
"r350090137901g9725007053a7017a910009012390300301l380300301k391700901g291c00901b79180070177a0100a01la20200a0127a01ga70f00708f7901g971000701v7901f79013790f00901n9a0100a01na20112a0200a0129a0d0090119a0100a01q2a",
"r2900901v9a01k290c0090137901g972600701f7901179120090300301l380300301l39160090119a01l2a01ka91c00901g2901g971500701v780200a01la20300a01la70a00701f7901779013790e0090337901b7905f790177902379130090200a01q2a0300a01la90c00901l9a0100a01va20152a",
"r2700901v9a0179a0100a01l2a0129a01f9a0c00901b7901g972200701v7901179140090300301l380300301l391400901v9a0119a0100a01l2a0100a01b9a1a0090159a01qa201ga901b791300701n730128301m830100a01q2a0300a0800701f79013793000901l9a0200a01l2a0300a0d0090200a01q2a0100a",
"r2600901n9a0300a01l2a0200a0129a0d00901b792000701779160090300301l380300301l391000901n920300901l9a0200a01l2a0200a190090159a0100a01la20100a01ga90127901g9710007017730200301m38012a30152a0300a0500701v7901379330090119a0100a01la20300a01na90c0090159a0100a01va20152a0100a",
"r2600901l9a0200a01na20112a0300a0e0090127901g971c00701v7901179170090300301a8301g830200301l390f00901v9a01la201a9a0200901l9a0200a01la20200a1900901g9a0100a01a2a01g2a01a9a0200901b790100701v7a01k270c00701k730300301l83012a30200a01na70300701f79011793400901n9a0200a01l2a0300a011a90b00901v9a0200a01q2a0200a",
"r2600901l9a0200a01la20400a100090127901g9719007017791200901v9a01la201b9a0400901k930300301l830200301a930f0090119a01la20100a01ka901009012a90200a01la20200a01ka91500901v9a01k290100901l9a0200a01l2a0100a030090159a01la20100a0127a01ga70b00701g730200301l380100301aa30100a01la701v7901779370090119a0100a01na20112a0200a01na90c0090159a0100a01va20152a0200a",
"r1b00901v920152a090090300a01la20300a01la91200901b7901g971500701779130090179a0100a0122a01k2a0129a01ga90200901l930300301l83030030f0090100a01la20100a01la9020090200a01la20200a01la91400901v9a0100a01l2a01a9a010090200a01qa20100a01la9010090119a0100a01l2a0300a01ka70800701g2701007012370300301q380100301k3a017a93800901n9a0200a01q2a0300a011a90b00901v9a0200a01q2a0300a",
"r1a00901n9a01la20100a0129a080090300a01la20300a01la91400901b7901g970800701v7a01k270700701779011791300901l9a0300a01l2a0200a0200901l930300301l83030030f0090100a01q2a0100a01la9020090200a01la20200a01la91300901n9a0200a01l2a0100a0129a01g9a0100a01la20100a01a9a0159a0100a01la20300a01va901b790700701n7a01a2a01g2701l7a01ka30100301v3a01la201b3a012a3390090159a0200a01l2a0200a01va90c0090119a0200a01l2a0200a01na9",
"r110090179801g390600901v9a0100a01l2a0200a015a9070090300a01la20300a01la9160090137901f790500701v7a0117a01l2a01b7a0300701v790182701g290800901g290c009012a90300a01l2a0200a01ka90100901l930300301l83030030e00901v9a0100a01l2a0100a015a9020090200a01la20200a01la91300901l9a0200a01l2a0200a01l9a0100a01a2a01g2a0300a01l2a0300a015a9020090127901b7901f7901g97020070117a0100a01ma20157a0100a0133a0100a01la20100a0123a01b9a3700901v9a0200a01la20300a015a90b00901n9a0200a01la20300a011a9",
"r0f00901f930119301l830100301b9301g39040090159a01la20200a01va9080090300a01la20300a01la9190090137901b7901f79010070117a0100a01la20100a01b7a017790117901g890100a01ma20700901n9a0122a01k290c0090300a01la20200a01la90100901l930300301l83030030e00901l9a0100a01l2a0100a030090200a01la20200a01la91100901v9a01ma201l9a0200a01l2a0200a012a90200a01l2a0200a01la20300a01na909009012a901g9a0500a0122a01k2a0200a01la9360090159a0200a01l2a0200a01va90c0090119a0200a01l2a0200a01na901009",
"r0e009011930100301n38011830300301k390200901n9a0100a01m2a0200a011a9080090300a01l2a0300a01a2a01g291300901v920800901g9a0100a01la20100a01a9a010090159301f830200a01q92060090119a0100a01ma901r920b00901k9a0200a01la20200a01a9a0100901a390300301m380300301g390d00901l9a0100a01l2a0100a0300901k9a0200a01l2a0100a0129a110090119a0100a0152a0200a01l2a0200a0100901g9a0100a0152a0200a01l2a0300a011a90b00901g9a0500a01l2a0200a01la30700901n9201ga92c00901v9a0200a01na20112a0200a015a90b00901l9a0200a01la20300a02009",
"r0d00901l930200301q8304003030090119a01na20112a0100a01na90800901l9a0300a01l2a0400a01qa201ka9120090119a01q920700901l9a0100a01a2a01g2a0100a0159301l3801003012a301ba90122a01k2901ga904009012a901g9a0100a01b9a01q920900901v9301l3a0200a01a2a01g2a0200a020090300301l380300301l390d00901l9a0100a01l2a0100a0300901l9a0200a01l2a0200a10009012a901g9a0400a01l2a0200a0100901aa901fa90200a01la20300a01na90c00901l9a0100a01na20300a01l2a0300a01a93050090179a01la20129a01ga92b00901l9a0200a01q2a0300a0c00903fa90152902fa9015a902009",
"r0d009011930200301l830300301n390200901n9a0100a01m2a0200a011a90800901l9a0300a01l2a0400a0122a01k2a01ga91000901n9a0100a0122a01r920600901l9a0200a01l2a0100a0100301q830200301539012a901229013a906009012a901g9a0100a01ma20800901e39015890300a01l2a0200a01ga9010090300301l380300301l390300901g290a00901m2a01ga90400901l9a0200a01l2a0200a11009012a901g9a0300a01l2a0200a0200901l9a0200a01l2a0300a0d00901l9a0100a01la20300a01l2a0300a0100301k390300901n9a0100a01la20100a0129a2b0090300a01l2a0200a01la915009",
"r0c00901n930200301l380400301139020090119a01va20152a0100a01na90900901l9a0300a01l2a0500a01ma20129a11009012a901fa90122a01k29060090200a01l2a0100a01la301l83020030c00901ba90100a0192a01g29080090300a01l2a0200a01la90100907339011390200901n9a0122a0192901f920700901m290100a01a9a1000901g290c00901g9a0200a01l2a0200a01la201b9a0200a01la20300a015a90d0090119a0100a01la20300a01qa20300a02f390300901l9a0100a01la20200a2a00901aa902fa901a2903fa916009",
"r0c009011930200301m830300301n390200901n9a0100a01q2a0200a011a90900901l9a0300a01l2a0300a01g9a0100a0122a01k2a01a9a12009012a901229013a9050090200a01qa20100a01la3015830100301l390e00901ba901a2a01g2a01ga9060090300a01la20200a01la90b0090119a0100a01ka9010090192901f920400901m290119a0100a017a90f0090159a01ma201ga90b00901l9a0200a01l2a0200a01la20300a01l2a0200a01va90e00901fa90100a01la20300a01la20300a0500901l9a0100a01la20200a47009",
"r0b00901v930200301v38015830300301539020090200a01l2a0100a01la90a00901l9a0200a01va20152a0300a01ma90200a01la20100a01ka91900901k9a0100a01la20100a0128a02003011390f009012a901229013a90600901l9a0200a01la20300a10009013a901129011a901v920162a0100a01fa9011a90f0090159a0100a0122a01k2a01ga90a00901l9a0200a01l2a0200a01a2a0200a01la20300a011a90f0090100a0122a01k2a0200a01la20300a01la90400901l9a0100a01la20200a3400901v9a01k2911009",
"r0192901ca909009015930200301l380300301v390200901aa901fa901a2902fa90b0090300a01la20400a0129a01l9a0200a01l2a0100a0200901g291600901l9a0100a01la20200a020031900901l9a0200a01a2a01g2a0200a120090179a0162a01va9011a91100901k9a0200a01ma20129a0a00901l9a0200a01l2a0500a01l2a0200a01na91000901l9a0100a01l2a0200a01la20300a01la90400901l9a0100a01la20200a3300901v9a0100a01la201a9a10009",
"r0b0090300301l830300301539120090300a01la20500a01ga901g9a0100a01a2a01g2a01a9a01n9a01ma21600901aa90100a0122a01k2a0100a01ga301l391a0090300a01l2a0200a01ka91000901ea901629017a90c00901v9a01q920600901g9a0200a01l2a01a9a09009012a9023a901k9a0400a01la20300a011a91000901l9a0100a01l2a0200a01la20300a01la90400901l9a0100a01la20200a3200901n9a0200a0122a01k2a0129a0f009",
"r0a00901l930200301l380400301a9a0b0090159a01r920500903fa901a2901g9a0200a01g2a0100a01a9a012a90200a01qa20300a01l29160090200a01l2a0100a01la3011391a0090300a01l2a0200a01la90400901g291500901v98040090119a0122a01k290500901aa90200a01la20100a01ga90c0090300a01g2a0152a0100a01va9015a91100901l9a0100a01l2a0300a01l2a0200a01a9a0400901l9a0100a01la20200a330090300a01ma20100a01la90e009",
"r0a0090300301m830300301l3a0100a01ga90900901v9a0100a01a9a0192901g290700901aa90200a01la20200a01ga901aa90100a01a2a01g2a0200a01a2a01a9a1500901239043391b00901k9a0200a01ma20200a0129a0300901n920112a150090119301a9802009012a90200a01a2a01g290500901k9a0200a01l2a0129a0c0090300a01l2a0200a01la91400901l9a0300a01l2a0300a0400901l9a0100a01la20200a0b0090182901g292600901l9a0200a01a2a01g2a0100a0e009",
"r0900901l930200301v3801583030030100a017a9011a909009012a9023a90100901ea901429014a90600901g9a0100a0122a01k2a0100a01a9a0100901k9a0100a01ma20300a01qa201ka93400901aa902fa901a2903fa90300901l2a0100a01ka91300901n93010030128301k890200901aa90200a01qa201ga9050090200a01la20100a01la90b0090300a01l2a0200a01la91400901l9a0300a01l2a0300a0400901aa901fa901a2902fa90b0090100a01na901r92260090300a01qa20100a01la90d009",
"r09009011930200301l380300301n391900901aa90200a01qa20200a01ga90400901aa90100a01a2a01g2a01ga90d00901n982e00901l920100a01va91500901b390100301a8301g890200901ba90100a0122a01k2a01ga90400901aa90200a01l2a0100a01ga90a0090300a01l2a0200a01la91400901l9a0300a01l2a0300a1300901aa901fa90100a01f9a0132901r922400901l9a0200a01la20200a0d009",
"r0500901r920200901n930300301l8303003011391a009023a901229023a9011a90500901k9a0100a01ma20129a0d00901l3801l392c00901v920152a01va9011a91600901b390100301a8301g890200901k9a0100a01la20129a0500901k9a0100a01a2a01g2a0129a0a0090300a01l2a0200a01la91400901aa90300a01ma20300a01o2915009012a901ba901da90192a01g2901ga92200901g9a0200a01l2a0100a01la90c009",
"r0400901l9a0100a0132901r92011930200301n38011830200301n392700901g9a0122a01k2a01a9a0b00901l9301l83010032b00901n9a01q2a0100a011a9180090123901g9301m3801k390200901k9a0100a01qa20129a04009012a90200a01qa20100a01ka9090090300a01qa20200a01la9150090300a01la20200a01o2a0112a01la93c00901aa90200a01la20200a01ga90b009",
"r0400901fa901g9a01a9a01v930300301q83030030153927009012a901fa901a2901fa9014a90a0090119301l8301n392a00901v9a01na20112a015a91a0090123901g9301q3801b930200901g9a0122a01k2a01a9a0400901aa90100a01a2a01g2a0100a01ga90800901l9a0200a01la20200a0129a1500903fa901a2901fa901o2a0112a0100a01va93d00901g9a0200a01l2a0100a01a9a0b009",
"r07009012390133901j3a0133a01b32033393700901v380158301l394100901v920c009012a901fa901a2901fa9014a904009023a901129013a9011a90800901l9a0200a01la20300a1900901n920112a0100a017a93e00901aa90200a01ma20200a01ga90a009",
"r0b009013a901129011a93700901l9301l3801003420090119a01q922100901l9a0200a01la20300a1800901n920112a01va9011a94000901g9a0100a0122a01k2a0100a01a9a0a009",
"r8900901n9a0100a0122a01k2920009012a9023a901229033a91600901v9a01na20112a017a94200901aa90200a01qa20200a01ga909009",
"r8b009012a901229013a93c009013a901129011a944009023a901229023a9011a909009",
"rff00921009",
"rff00921009",
"rff00921009"
},
{
"rff00721007",
"p4c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c7007",
"pgc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7",
"p0074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c7",
"rffhc721hc7",
"rff4c7214c7",
"rffhc721hc7",
"p6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c6c7r7c",
"ppc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7",
"pr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7cr7cp7c",
"phc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7hc7pc7",
"rffp7c21p7c",
"prc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7rc7pc7",
"ph7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7c",
"p67crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc767crc7",
"pp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7cp7ch7c",
"rc947c01vc105fc15147c",
"rc5h7c017c1013710200101v1405f1402001012c10137101fc14ch7c",
"rc247c017c1011c10100101f140131401114090040131401b1401g4101001013c101g1c4947c",
"pg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17c7c1171v14314004004004004004004004004004004004004004004004004214b14001371g1c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17cg7c17c",
"p00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47cvc11c1v14314004004004004004004004004004004004004004004004004004004004004214b14001bc100c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c00c47c",
"p17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17cvc1001n14004004004004004004004004004004004004004004004004004004004004004004004004214001ac100c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c17c00c",
"rbc00c01nc101001017141a0040121401g41012c14400c",
"rbb00c01vc10100101n141c004012140100101ac14300c",
"p1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec1c1v14004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004a14001k1c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c1ec00c",
"p4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00cjc1001514004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004g412c14ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c",
"pgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ec5c1001004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004l41001gec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ecgec1ec",
"p00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec001l14004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004004001l1c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec00c4ec",
"p1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec001a41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41f41001l1chec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec1echec",
"rba4ec0100101l14210040100101l1c284ec03bc1063c1011c10f001",
"rbahec01ge101a4104c140e34101s140dc1401r410100101l1c1bhec01ece07ec1022c1011e11b001",
"p6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ecrc19c1bc17e13c11c13c11c13c10010010010010010010010010010010010010010010010012e13c11c13c11c13c19c1bc19c1bc19c13c11c13c11c13c11c13c11c13c11c13c11c13c11c13c11c13c11c13c11c13c11c13c11c13c11c1bc19c1bc19c1bc19c1k1c6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ecrc19c1bc17e13c11c13c11c13c10010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010010013413413413411410019c1bc1mec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4ec6ec4eceechc1001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001001",
"r01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01ece012c14a001012c101be101h1c01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec016c101ec1016c1052c1011e13f001012c101ac101pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01rec01j1c01r1c01j1c01r1c01j1c01r1c01j1c02v1c01ge11b001",
"r01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01b1e4c00101v1e01oc101rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01oc103gc14600101v1e01qce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce01pce01rce03oc101b1e06gc10f001",
"r01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01r1c01j1c01r1c02v1c01ge11b00105v1c1a00106v1c0171e01j1c01r1c01j1c01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01jec01r1c01j1c01r1c02v1c01ge13700101n1c01r1c01h1c01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec01hec01pec",
"r36pce10oc101oce67pce0foc101gc12200101oc13fpce",
"r32pec039ec89pec01ge10124101j1401b1402f14050010431c01b1c03f1c01v1401f1401g410700102v1c0171e01r1c41pec",
"phcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehce00c00c00c00c00c00c00c00cpcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehceb1e001141j1431431431431431431400c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00cpcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepcehcepce",
"p6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6ce00c00c00c00c00c00c00c00c9ec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6ce6ce6c16c16c12c12c12c12c11e10010010010010010010010010010010010010010012c12c12c12c12c16c16c16c16c16c16c16c16c16c16c16c16c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c12c1be16c16c16c16c1pec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec21er1c001341f41v41f41f41n4c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00cpec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec6cepec",
"r01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce014ec0800c01lce01pce01hce01pce01hce01pce01hce019c101fe1019c1061c15c001012e1021c1019c101g1e01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01b1e01gc1010010134101b4101l4c1200c01lce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce01pce01hce",
"r01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec0200c011ec013ec011ec01bec019ec01bec019ec01bec019ec01bec019ec011ec1600c0121c0331c0df1c0171c0331c0111c0d00c0331c01b1c02f1c01gc12c0010171c0331c0111c0d00c011ec013ec011ec01bec019ec01bec019ec01bec019ec01bec019ec01bec019ec01bec019ec01bec019ec013ec011ec013ec011ec1b00c018ec01bec019ec01bec011ec013ec021ec0300c01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce01rec016ce",
"r1fhce4d00c01lc12c0014d00c3ahce",
"r1e4ce01hec4d00c01a1c2b00101v1c4d00c01lc104001073e101be103fe12a4ce",
"r0chce01fe1017e1031c10200101v1c01f1c04f1705e1703fc74c00c2b00101l1c2700c07fc701g7c1e00c01a1c09f1c080010dhce0deec0ehce",
"r0200c01kce014ce0100e014ce0100e014ce0100e01ve1013e10800101l1c0100c01lc70e007012c7033c701k7c4400c0a31c0100c1300101l1c0c31c0111c1e00c01nc7043c7011c70a00701l7c2b00c01lce0231e0100e014ce0100e014ce0100e014ce01nec043ec011ec1400c012ec093ec",
"r0200c01lce01hce011ce01hce011ce01hce011ce01hc10900101l1c0100c015c71200701l7c4f00c1300101l1c2b00c01lc70f00701ac72b00c01lce011ce01hce011ce01hce011ce01hce011ce01hce01kec2300c",
"r0200c012ec0100e014ce0100e014ce0100e014ce0100e014ce0131e01f1e01ge1050010200c0237c02f7c0177c0337c01b7c02f7c0137c01b7c02f7c04007012c74f00c01lc1120012c00c011c70400706f7c0177c0337c01b7c01f7c2c00c014ce0100e014ce0100e014ce0100e014ce0100e011ec2300c",
"r0300c0100e01gce0100e01gce0100e01gce0100e01gce0100e01gce0100e01gce01ve701fe702f17017c7013c70100c012c7023c701bc7011c702007033c7017c7023c701bc701g7c0137c0117c01vc70a00c04fc70d3c701bc703fc70d00c01vc701fc72200c01a1c02f1c0b31c0231701b1702f1701fc70d00c01vc703fc7017c70d3c703fc701g7c0900c01fc70127c0237c0187c023c701bc7023c701bc7011c702007013c70100c053c701bc703fc72300c01gce0100e01gce0100e01gce0100e01gce0100e2400c",
"r0c00c01lc70700701n7c01nc710007012c7010070100c2d0073000c01lc7300070100c04007011c70a00701g7c01gc7080074e00c01lc7",
"r0c00c01lc70700701l7c01lc71200701l7c01lc72c00701g7c2f00c011c72f00701l7c01lc70f00701l7c01lc70800701g7c4d00c01lc7",
"r0c00c01v7c02f7c02b7c02f7c01vc701fc7015c71200701l7c01a7c01gc70200704f7c01v7c01f7c0177c0137c0117c01fc70127c0237c0100c02fc701g7c0237c0117c01vc701fc701g7c01b7c06f7c0200701v7c03f7c01gc7020070237c0117c2f00c0637c01gc70100701v7c03f7c01gc70200706f7c0177c0137c01vc701fc70127c0237c0100c02fc701g7c0237c0117c01vc701fc70127c01b7c06f7c0200701v7c0157c01lc70f00701l7c0127c0100c02fc701g7c0137c01f7c0177c0137c0117c4d00c01f7c",
"r01nce013ce0bfce02c7c0177e033ce011ce0400e10007012c7013c703fc701vc7023c701bc701fc7013c701bc7011c705007011c705007012c703007023c701bc701fc7023c701bc702fc701g7c017c7023c703fc701tc701l7c01nc7013c7011c7070071d00c01lc7080070100c01007011c702007012c702fc701g7c017c7023c703fc701vc7023c701bc7017c7013c701bc7011c705007011c705007012c70200e0137e023ce01bce01fce01c7c01jc701bc702fc701g7c017c7011c711007011c703007012c7013c701bc701k7c01vc706fc701g7c1b00c0dfc7017c7033c70d007012c7033c701k7c09fce",
"r01lce1700e3d007012c70127c090071d00c01lc70700701n7c01nc7220070800e01le71e007012c70127c0600701l7c1b00c2200701l7e0900e",
"r011ce1200e04fe10100e01le73d0070100c0300701v7c03f7c01gc70100701l7c1c00c02f7c0200701v7c03f7c0157c01lc72100701l7e02fe101g1e0500e01a7e1f0070100c0600701ac71a00c01vc71000701v7c02f7c01gc70200704f7c0200701v7c02f7c030070157e0900e",
"r0100101f1e012e101be102fe1043e102fe1017e1023e101t1e012e1023e1018e10231e01b1e01ge101a7108f7e3500701fc701g7c01vc701fc701g7c017c7023c701fc701g7c01vc705fc71500c08fce02c7c01fce01a7c01f7e01ge71400701v7e0af7e0157101n1e0131e01f1e012e1053e11f00701g7c0137c01b7c02f7c0337c0900c01vc70dfc70300c01a7c02f7c0177c0337c01b7c02f7c0637c0117c01vc7023c703fc701vc7013c701s7c05fce01rc701fc70127c0137c01fe1043e102fe1017e1023e1",
"r010010200e0331e0171e0200e0121e0231e01b1e0111e0500e0111e0300e01le101l1e0a00e3c00701l7c01lc708007012c7053c701nc7033c701k7c033ce1500e0d37e0117e0e00e01le101l1e0400e0121e0171e0100e010010a37e17007033c7017c7010070100c063c71400701l7c01nc7013c701bc7011c702007033c7017c702007012c7011c701007012c70800701l7e0900e010010171e0200e0121e0231e01b1e0111e0100e",
"r01l1e1700e010010a00e3d0070100c0e00701lc70300701l7e3400e010010800e01ke101k1e0900e1c00701k7c01kc7190070157c011c7170070157e0800e01ve101n1e0900e",
"r01l1e1700e01001017e1033e101be102fe1013e101be101fe101le73c0070100c0437c01f7c01gc701v7c02f7c05007011c7030070117e0200e01ve101fe101g1e0200e043e102fe1017e1033e101be106fe10f00e01ve101fe1023e101be102fe1043e102fe1010010800e01le101l1e0900e01ke71b00701l7c01lc70400701v7c01f7c01gc70100701gc70437c02f7c0177c0337c01b7c05f7c0100c18007023e102fe1017e1023e101fe101g1e01le101l1e0900e",
"r01f1c01fec1600e0131e01b1e0111e0200e0331e0171e0131e01ke101a7101ge70d00704f7e0d37e01b7e03f7e19007013c7017c702007012c7013c701fc70100c0187c01rc701fc70127c0237c0200c01fc701g7c0137c013e1011e101v1e01f1e01f1c01gc102f1e0151e0200e0121e0231e01b1e0111e0200e0331e0171e0231e01b1e012e1013e1011e101v1e02f1e012e1023e10100102f1e01ge101v1e01f1e01ge10171e0111e0100e0331e0171e0200e0121e0231e01b1e0111e0700e01a1e01ge1023e1011e101v1e02f1e012e1023e101a7103f7e0237e01ke71500701ac701g7c0237c0117c01vc701fc7013c702fc7027c70100701n7e0137e033ce0337e033ce01fce02c7c01fce011c70c00701v7e02f7e01f7c0737c0631c01bec03f1c0151e0900e",
"r0600c01lce1b00e01a1e01ae12600e1d0071100c01lce1500e0121e0600e0111e1f00e0121e0500e01le101l1e0500e01le719007012c70800701l7e1e00e01lec1600c01lce0400e",
"r0600c01lce1c00e010012600e1c00701v7c1100c01aec4200e0121e01ae10500e0127e220070117e1e00e015ec1600c01lce0400e",
"r0700c1c00e0100101fe10100e01ve103fe101g1e0200e04fe101ve101fe1017e1013e1011e101f1e012e1023e10100102f1e01ge1023e1011e101v1e01f1e01ge101be105fe101le71b00701l7c1200c4300e01001063e1220070100101ge1023e1011e101v1e02f1e012e1063e101g1e0100e01ve103fe101g1e0200e06fe1017e11800c0400e",
"r0700c06fec01gce1500e0121e01b1e01f1e01ge10171e0231e03f1e01v1e0231e01b1e01f1e0131e01b1e0111e0500e0111e0500e0121e0300e0231e01b1e01f1e0131e01ke101a7107f7e01ge70d00701l7c0500c0117c1200c023ec0d00c012ec033ec0dfec017ec033ec011ec0900c1400e01a1e01f1e0200e0121e0200e010010700e1200701f7e02f7c0337c0117c0800c0400e0121e0131e0200e0121e02f1e01ge10171e0231e07f1c0171c0231c1800c04fec",
"r0d00c01lce3b00e01a1e01ae10700e01le70d00701l7c4600c1b00e01ke101g1e0600e120070100e01lec0d00c0e00e01lec2600c",
"r0d00c01aec3c00e010010700e01a7e0d0074700c01lce1a00e01le101ae102fe101g1e0200e01fe101le71000701v7e0100e015ec0d00c01lce0d00e015ec2600c",
"r0e00c0500e01vec0dfec2900e0100102fe1017e1033e101be101fe10500701v7e02f7e05f7c4700c01aec03fec1700e01e1e0171e0231e03f1e0100101a7102f7e01ge70d00701l7e017e10e00c01aec04fec0900e2700c",
"r0e00c013ec011ec1400c012ec0d3ec0100c01lce1600e0121e0231e01b1e0111e0200e0131e010010137e0117e0600e5200c01lce1b00e01a1e01ae10600e0127e0237e0737c0121c0131c1700c053ec2700c",
"r3300c01lce1e00e01ge101g1e0600e01vec5200c01lce1c00e010010900e4c00c",
"r3400c1e00e01le101l1e06fe101lec5300c1c00e01001023e101fe10100e01ve102fe10100e01nec4c00c",
"r3400c02fec073ec1500e01le1012e1018e10131e02f1c0171c0131c0111c5300c01gce1d00e0121e01b1e03f1c01b1e01f1e01l1c4c00c",
"r3d00c1700e0111e01lec5d00c1a00e01lec5200c",
"r3d00c01kce1700e015ec5d00c1a00e015ec5200c",
"r3d00c01lce1700e5e00c01lce1900e5300c",
"r4300c012ec033ec0dfec017ec5e00c01aec07fec0a00e01lec5a00c",
"rbb00c0a00e01lec5a00c",
"rbb00c01gce0900e5b00c",
"rbb00c01lce0400e05fec5b00c",
"rbb00c012ec011ec6300c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c",
"rff00c2100c"
},
{
"rff00b2100b",
"p49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b",
"pg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19bg9b19b",
"p00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b00b49b",
"p19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b98bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b98bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b19bh9b",
"r0449b0163b5149b01c8b0e49b01k8b7849b0168b2549b01rb31b49b",
"r2ah9b01j9bf5h9b",
"p69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b63b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b69b49b",
"pp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9b",
"prb969brb969brb969brb969brb969brb969brb969brb969brb9e9brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb968brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969b40b69brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969brb969b",
"ph9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9beb9p9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh3bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9bh9bp9b",
"p69bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb920bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bpb969bc39t39pb969bpb969bpb969bpb969bpb969bpb969bpb969bpb9",
"r0ap9b016b948p9b01r9b4bp9b016b917p9b016b968p9b",
"refpb90159801f982fpb9",
"p6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9r9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b96b96b8398198008008008008398398f986b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9a896b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b6b9p9b",
"ppb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9g89pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9f981b8008f80380180010010010010380b80g08008b989b9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9pb9hb9",
"pr9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b289r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9198v80780010010010010010010010010010010010280f80008b98r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9r9b6b9",
"r06hb901109c2hb90100801n80050100113009010012800100801a9838hb90159801f9809hb9",
"p6b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b9g896b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b9v986b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b9v98008n80010010010010010010010010010010010010010010010010010280008a986b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b94b96b9a896b94b96b94b96b94b96b94b96b94b9",
"r83hb901hb801c8942hb9011b801v801301001a800100801k8941hb9",
"p0094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90092890094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b9v98008580010010010010010010010010010010010010010010010010010010010010g08a984b90094b90094b90094b90094b90094b90094b90094b90094b91894b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b9",
"p1b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb9839hb91b9hb9l98008010010010010010010010010010010010010010010010010010010010010010l08008hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb91b9hb9",
"p4b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b9009l98008380380380380380380380380380380380380380380380380380380380380380k080080094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b90094b9009",
"pgb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9v98889gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9a89008f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08f08508v891b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9gb91b9",
"rc70090100801a081301001v080100801l8906009018093a009",
"p1b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b9a89008s80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80108v891b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b90091b9009",
"r68009012895f00901b890100801k80100100110801v890118942009",
"rc900901b89010080190801j800c38001c080110801v890118943009",
"p139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39339g38008308f08v08f08f08f08f08f08f08v08708108v89789g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39189g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39139g39",
"p439009439009439009439009439009439009439009439009439009439009439009439009439009439889439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009539009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009639b89g98008208308308308308008008f89789009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009439009",
"pg39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39f90a90g09h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39e98f98e98f98e98f98e98f98e98f98e98f98e98f98h39g39h39g39h39i39j89j89j89j89h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39p39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39g39h39f93698398138198008008008",
"r1d43901r9309b980c43901r9309b98044390150901439015397243901r9301b9802398140080239801b980243901g094443901f8901g9806008",
"pp39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39e93698138138008008008008008008008008008008008008008008008008008298138138138138008008008008008008008008008008008008008008008138138938h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39693790290g09p39h39p39h39p39h39p39h39p39h39693138138008008008008008008008008008008008008008008008008008008008008008008008008008008008008008v80780010010b80g08008298138138138a98938h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39p39h39r39j89o38j89",
"r01r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143902r93011982d00801b980143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r9301k3901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901r930143901v9001790040100129001f9001r930143901r930143904b981e00801v80013800601001b800600801a9811b980143901r930143901r930143901r9306b981339801a9806b980143901r930143901r930143901r930143901r930143901r9301439",
"r01h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901h382e00801f800179001b9001p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h3901p3901h390169301h3901p3901h3901p3901h3901p3901h3901p3901h3901790080100129001f90011382100801v8001180090100128001g083f008012980313801a980193801e9801938",
"r0163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901r8301g982700801f8001780013800501001b9001p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163902p930863807238019980263801p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p930163901p9301639017300c0100128001g081e00801v80011800d01001b8046008",
"r0b138029380913801v800333001b8004f8001g080700805838016980393801r3902o3801r8907g3801v8001f8001380011800501001f080170801g800301001b3012p390193802138170080129804138039381cp3901693011300f0100129003p3902o3802g380f00801v8903g3802o3801380090100130801f0801b0801f08030100128001g083e00801v8901g3804o38",
"r15008017800c010012800238001f8001g080f0080123801f80023300601001v0801708013080400801a080401001b300199301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301198240080199801h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p930173013010013300199301h9301p9301h9301p9301h9301p9301h9301r8301j8301r8301j8301r8301j8301r8301j8301r8301e3801638022380119802008017800901001v0801108050080130801f080201001b803300806v8301n8301r8301j8301p9301h9301p9301h9301p9301h9301p93",
"r1300801v80011800401001f0801b0804f0801g80080100138001b8001g080800801f8001780011800801001v08013080800801a08050100133001f300169301p390169301p390169301p390169301p390169301p390169301p3901f831800801g080900801v8901f8301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p3901693011301601001b3001p390169301p390169301p390169301p390169301p390169301p390169301p390169301p3905008017800a01001v0801108080080120801g80010100128001g080e00801v8901f8301g3801f8301g380178301o380178301p390169301p390169301p390169301p390169301p390169301p390169301790010100233001f300169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p390169301p39",
"r1200801v80011800301001308080080130801f08090100128001b8001g080200801v80013800b010017080b00801208060100123001b300199301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9302r8302v8301g980c00802f800178001380011800201001b8001n8301r8301j8301r8301j8301o9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301638011080120801g800901001g800d01001b9001h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301j8301v8301f80011800a01001v080c00801b08010100128001j8301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h930119007010012300133001f3001g0301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h9301p9301h93",
"pg38f83g38f83g38f83g38f83g38f83g38783838008008008008808f08010010010108008008008008008008008008008008008208f08010010010010010010010010010010380180010010010010010010010010010010010v08108008008008008008008008008008008008008008208010010010010010010010010330f30493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39v30f30380380010010010010010010010010010010230r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39r38338138008008008008008b08010010010010010010708108008b08b08f08g80010010010010010010010010010010010b30493r39493r39493r39493r39493r39493r39v30130010010010010010010010010010010010n08008008008008008008008008008008008008008008208g80010b30493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493r39493730010010708008308308f08010010010010010010010330f30493r39493r39493r39493r39493r39493r39493r39493r39493",
"r0bh93011981800801208150100170810008012080a01001b3001g030dh9301f3001730013301101001b3017h9301e38011980a00801b080101001v08017080110809008013080100801308011080130802b0801g800301001b3001g0308h93013300401001f08017080130801b080401001508100080120801g800101001a301bh93011900201001108050080120801f08080100123001b300eh93",
"r0949301r38011381b00801k801101001v0801108120080120801g800a0100123001f300849301f30013300501001v0801f080130801b080130802g800a0100123001f300b49301r38074930133801138220080110801b080301001b3001g030349301v30017300201001v080170801108050080120801g8001v0801508120080120801g80010100123001g0317493017300201001v0801108080080120801g80090100133001f300a49301v30",
"r01g9301h9301g9301h9301g9301h9301g9301h9301f38011980700801f89011890138901009012890138901f890f008013080f0100170815008012080d01001b3001g0301h9301g9301f30013300501001n080130808008012080170801g80090100123001f3001g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h93011382700801b0801g80020100123001f30017300101001v0801708011081f008012080301001k0301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g9301h9301g93017300301001v08011080b00801b080a0100123001b3001h9301g9301h9301g9301h9301v30017300113001010",
"r01n38010080233802b380100301r38011380500801v890178909009012890e0080120801k800b01001v08013081800801g800d01001330011300501001v08011080d0080110801b0801k80080100123001b30010030149301003014930100301493010030149301003014930100301r38011382b00801b080301001v08013082300801a080301001b300100301493010030149301003014930100301493010030149301003014930100301493010030148301v3801238012080130802f0801010011080d0080120801g800b01001b3001g0301f30013300201001v0801108",
"r0c00801v89017890d00901f890e00801b080801001v0801708011080500801g981400801k8012010017081200801g800a0100133001f3001003011930100301193010030119301003016380300801v890178901f8901b8902f8901v89240080120801b08013082600801a0803010012300100301193010030119301003011930100301193010030119301003011930100301v30017381700801f080c01001v080130801b080170802008",
"r0b00801v891000901b890e0080120803f0801708023080700801f8901189010090128901f891300801a0801g800f010013081400801g800c0100133001f3001g030100301v38011380100801v890138901189080090318901b894900801a08030100123001g030900301f3001330015080300801v8903f891200801b080a010017080500801898",
"r0b0080129801g891000901a891a00801389050090128901b89120080120801g800c01001v0801108150080120801g800e01001v08011080100801o9802f980139801b980b00901b894900801k800401001b300400301v3001730013300101001v08011080300801189060090138901g980f0080130801g800601001v08011080100801v870138701b8701g7802008",
"r0d00801b981000901a891700801n89090090138901g98120080130801f080901001v08180080120801g800b01001f0801708080080129801g890a0090128901f892900801v89017890138901f8901g981a00801g80040100123001330012300401001v08011080300801189090090128901g980f00801b0804010017080200801v87040070128701b87",
"r0e0080129801g890f0090138915008015890c00901b89130080120801b0801g800501001n081b00801g800601001v0801708011080d00801b980b0090128901g982400801v8901f8901389050090138901b8901g9817008012080501001708020080130801b080170804008015890c00901k980f008013080101001v08011080200801v8707007",
"r0300801v8701f870138701187050070138701g780200801b980f00901a891200801n89011890e00901b891500802108033081d0080130801g800201001708011080400803f8701v87090080129801g890b00901b8901g981c00801g9802v8901f8901789011890b0090128901f891600801a080201001v08011080900801n890e00901a891300801v8708007",
"r01008023870b0070128701g7801008012980f00901b8910008017891100901a8901g9837008013080300801v87017870118705007012870138701f870800801b980c009012890238905f8901v8903g980600801v8901f890138901189013890100901289160090128901f891500801k8001v08011080a0080139801g890e009012891100801v8709007",
"r015870f00701b87010080129801g890e00901k980d00801f8901189130090128901g981d00801f890178902b8902f8901g981400801v87017870b0070228701g78060080129801g89170090138901f890100801v89011890500904f9801g89150090128901f89220080129801g890d0090128901g980900801gd80400801v870a007",
"r11007012870200801g890e00901k980a00801f89016980139801f981500901k981700801v8901789011890900901g981200801v87011870e0070128701g78070080139801g891800901v9801f9802398080080129801g891500901b890b00801v8d01f8d0b00801f87017870128703007012870138701g78020080129801g890c0090128901g98060080178d0118d0100d01b8d03008011870a007",
"r120070128701g780100801k890e0090238901f890100804f89013890179801198040080139801f981300901b891400801v89017890c0090128901k981000801n871100701287090080139801g891300901v9801798011980a00801v8f01lf8010080129801g891500901a89090080178d0200d0128d01b8d0700801v8701187090070128701g78020080139801g890b0090128901g98030080178d0500d0128d01gd8011870b007",
"r13007012870200801b981300901v98013980a0080139801f981100901b8912008015891000901f890e00801v8713007012870200801gd8070080139801f980f00901f98011980d0080158f01a8f020080129801g89150090128901g980500801v8d0118d0600d01b8d05008011870c0070128701g780200801b980b0090128901g980178d0900d01b7d0b007",
"r01a7d13007012870200801b980f00901f9801798011980600801v8704f87040080139801g890f009012890f00801789011891100901f98014980c00801n87150070128701n8d01ld8090080129801b9801g890a009017980f00801v8f0200f01gf80300801g89150090128901g98030080178d0900d0128d01f8d02008015870200701n7801kd70a0070128701f870300801b980900901v9d0119d0b00d0127d01gd709007",
"r0100d0127d1300701a870200801b9804f980300904f9801398011980900801587060070138701f87030080129801b980e0090128901g980b00801v89017890400901v980139808f9801798023980900807f8d06f7d0237d01b7d0d00701n780118d0128d0500801v8701l78050080129801b980179801k7904009017980300801f870478701f87080080158f0200f01lf80400801g891600901k9801v8d0118d0c00d0128d017870300701l8d01ld70c00701b87030080129801f9801g89050090179d0f00d01kd708007",
"r0200d0127d1300701k7817008017870a007013870400801b9801g890d00901b890900801f8905009017981100801f8d0178d0138d1200d0127d01gd70b00701m8d0200d01kd8040080158701a870700801l8701l7801b9801g89017980300801787080070128701b8701g78040080400f0500801k891500901n9d1000d01b7d0100701l780200d0d00701k78040080118f01f980200901g890119d1100d01b7d07007",
"r0300d01a7d1300701g780c00801kf808008015870c0070128701g780400801b980d0090128901f890500801v89011890400901798011980100801f8d0238d0118d0600d0138d01b8d01f8d0100801v8d0178d1800d01b7d0900701n780118d0200d0187d01g780200801n870200701k780500801v870200701g7803008017870800701v7801gd7030070128702f8701l8f0400f01lf80500801b98130090179d1200d0127d01l8d0200d01ld70d00701b870200801n8f0100f01kf8012980178d1400d01b7d06007",
"r0400d01a7d12007012870b00801l8f01lf807008013870f00701b870500801b980d0090128901f890100801v89017890300901v980179801f8d0178d0118d0e00d0128d1b00d0127d01b7d0700701q870400d01gd701b870100801187020070128705008015870200701a870100801v870a00701m8d01ld70500701l780600f0600801b98110090179d1300d01q8d0400d01gd70d00701b87010080118f0100f0128f0118d0300d01vd801g7d1100d01b7d05007",
"r0500d01a7d1000701v780158f01a870a0080200f0500801v87011871100701387050080129801g890d00901289011890100901v9801f9d0178d0118d3000d0127d01f7d0400701v780158d0400d01a7d0100701m870400701k780300801v870400701b870a00701n780118d0127d0500701l8f0500f01ff7015f806008012980f0090159d1300d01vd80158d0400d01a7d0e00701n8f0300f01kfd0300d01m8701l7d1200d01b7d0200701g8701007",
"r0600d01a7d0f00701q870100f01gf70128701b870700801l8f0200f01lfd01f8d01gd80100801v87011871300701a8701g780500801b980a00901v9801f980179801s893700d0127d01b7d0200701q870600d01n7801187050070238701t78015870f00701m8d0200d01kd70300701a8701s7f0500f01a7f01k78070080129801g890c0090159d1400d01q8d0600d01gd70c00701l780400f012df0200d01nd801187012d71300d01b7d01n780118f01007",
"r0700d01b7d0d00701v780158f0100f01a7f020070128701b870400801v8f0400f01gfd0100d0128d01b7d01gd7140070128706008012980179801kd902f9802398011980400801v8d1800d01vd80400d01vd80c00d01k8d1000d0137d0158d0500d01nd701k870800701q870f00701n780118d0200d01a7d040070157f0600f01kf7012870800801k890a0090159d1400d01vd80158d0700d01b7d0a00701v7d01l8f0500f01kfd0100d01m870200701k7d1300d01l8f0100f01kf7",
"r0800d01kd70200701v780158f0400701q870300701m8f0300f01kf70200701g870138701f87020080158f0400f01adf0400d0127d01b7d1300701a870600801l8d01ld80800801v8d0b00d01vd801gfd0c00d01m8d0400d01m8d0b00d01ld80100f1000d0128d0600d0128d0800701n78011870f00701q870400d01gd70200701n7f0700f0127f0200701f8701g780600801b980100901k89060090159d1500d01q8d0900d01k8701b7d070070177d01ld80600f012df01ld8040071200d01q8d0200f0127f",
"r0500d01q8d01l7d0200d01kd70100701q870100f0300701n78011870200701n780118f0300f0127f0100701n780118f0200701f7d01q870600f01gfd0600d01b7d01gd71100701287050080200d0700801v8d0b00d01k8701m8f01lfd0b00d01nd80118d0300d01nd80118d0a00d01vd801l870100f01lfd1700d01ld70700701m870600701ad70700d0237d0158d0400d01a7d020070117f0600f01vf701ff7015f7020070128701387020080158f040080100d050090159d1600d0118d0800d01ld8010070100d0127d01b7d0300701f7d0117d0100d0158d01kdf0500f01gfd01l870400701l7d1000d01vd80158f0300f",
"r0400d01vd80158701ad70300d01b7d0158f0100f01lf70200701m870300701m8f0500f01kf701m8f0100f01kf70117d01vd80158f0600f01adf0800d0137d01gd70f00701v7801287030080158d0200d01ld8050080178d0b00d01q8d010070200f0b00d01m8d0400d01m8d0b00d015d8010070200f1800d01gd70500701v7d0137d015d70600701k7d0700d01q8d0600d01gd701af7013f701k7f0500f0127f0700701m8f0100f01gf8020080158d0100d01a8d01g89020090179d2000d01l870100701l7d0300d01b7d0117d0300d01vdf0600f01a8f0500701f7d1000d01m8d01gdf0300f",
"r0400d01q8d020070300d01q8d0200f01vf70100701l780300701n7801ef70400f01lf701n780118f0100f01vf80158f01q8d0600f01nfd013fd0a00d01b7d0d00701v780158d01ld701a870100801v8d0400d040080178d0800d01k870200d01nd8011870100701af70100f01lfd0900d01ld80400d01ld80b00d01vd801l870100701af70100f01adf1500d01nd7013d7011d70400701v7d01f7d01k8707007012d70600d01vd80158d0500d0187d011d70100701v7f0700f01a7f0500701n780118f0100f01a7f0128701v8d0300d01gd80139801n9d2100d01gd70200701g7d0700d015df0700f01kf70400701g7d1000d01vdf0400f",
"r0300d01vd8015870200701l7d0200d01ndf0200f0127f0100701l87040070157f0500f01m8f0200f01q8f0100f0158d01ndf0500f012df0c00d0127d01b7d0b00701m8d0200d01gd701l780158d0400d01ld80100801v8d0118d0800d01ld8010070200d01m870300701g7f0100f01gfd0400d01vd8015870200d01l8d0400d01l8d0b00d01q8d030070200f01gfd1500d01nd705007012d701ld8011d70800701ad70500d0128d0600d0128d01v7d010070117f0800f01kf70400701m8f0300f01kf70158d0300d01a8d01n8d2200d0127d0200701ad70600d01ndf0800f01ff704007012d71000d011df0400f",
"r0300d015d801kf7030070100d01vdf01g8f0300f01a870400701n7f0500f01lf80200f01vf80158f0100f01adf0700f01lfd0900d01vd80300d0127d01gd70800701a870147d0200d011d701q870500d01fd80178d0a00d01l870100701l7d01a8d01kd7030070117f0100f01adf0400d01q8d0100701g7d01a8d0400d01ld80b00d01nd8015870300701l7f0100f01adf1500d0127d0f0070237d0e00d015df0a00f01gf70200701l780400f01q8f0400d01nd80c00d01nd8011871400d01gd70400701g7d0500d017fd0148f0700f015f70500701ad70e00d01afd013fd0300f01q8f",
"r0200d01vd80158f01lf70200701v7d0157d01nd80118d0300f0118d011d70200701v7f0600f01l8f0200f01q8f0b00f01gfd0800d01m8d0500d01b7d0700701n7d0300d01a7d011870117d0400d0118d0a00d01ld80300701vd70400701af70200f01kfd0200d01nd8011870100701ad70500d0158d0b00d01u870400701v7f01nfd013fd1600d01a7d0600701k7d011870600701ad70e00d01ndf01ffd03ff7013f701k7f01nf7011f706007015870147f0200f01nf80118d0400d01l8d0b00d01vd8015870100701k7d1300d0127d0300701n7d0117d0500d0128d015df0700f01kf70400701j7d0137d0f00d015df0300f01mfd",
"r0200d01q8d0200f0300701g7d01m8d0100d01kdf0200f0127f03007012f7010070157f0300f01lf80200f01nf80118f0b00f012df0700d01nd80118d0600d0127d01gd70500701u7d0300d01kd701l7d0f00d01vd8015870300701v78040070137f01nf801k7d0300d01m87030070f00d01q8d0100d01nd701v780158f02007012f70100f01gfd1500d01g8d01fdf01f7f01gf701n7d0137d01k870137d014d70800701k7d0c00d01nd7013d701nd8011870300701l7f01a7f0700701n7f0300f01m8f01fdf0300d01q8d0c00d01nd70200701k7d1400d01a7d0200701v78015870500d01ndf0900f01gf703007012d70f00d01ndf0300f01vfd0100d",
"r0100d01vd80158f0200f01a7f0200701n780118d0200d0100f01nd701v780158d0300701n7f0400f01l8f0200f01m8f0b00f01gfd0800d01l8d0800d0127d01gd704007016d7013d701k7d01nd701s7d1000d01q8d0900701af701l8701ad70200d01nd8011870200701ad7013d70d00d01nd80118d01vd70100701q870100f01gf70200701af701adf1400d01ld80300f01lf701l7f01ld80100d01nd70a00701g7d0c00d01gd701m870400701l7f0100f0600701v7f0500f015fd0200d01vd80158d0c00d01sd70200701n7d1500d01kd70100701m870100701g7d0100d01vd801gfd01vdf0a00f01df70400701ad70e00d011fd0300d012df0100d",
"r0100d01m8f0400f01gf70100701m8d0300d01bfd0177d01q8d0100d01gd70100701v7f0400f01a8f0200f01nf80118f0b00f012df0700d01ld80b00d01b7d0400701f7d0157d0127d1000d01vd8015870500702f7f0100701f7f01q870200701kfd0100d01m870400701i870d00d01m8d0100d01u7d01n780118f0100f0127f0100701n7f0137f0100f01kfd1300d01l8f0300f01lf701l7f0158d01vd701v78015870600703f7d01d7d0c00d01nd8011870400701k8f0100f01kf705007012f701v7f0300f01nfd0300d01q8d0d00d0167d0137d010070137d0d00d01vd801fdf01gfd01vdf01fdf023df023d701n78011870100701ad70100d01m8f01lfd016fd0800f01vf701ff7015f70100701v7d03f7d0147d1100d01vfd0100d",
"r01nd801efd0300f01nf7011f701l780500d01vd80158d0100d01a7d01007016f7023f701n7d013fd0100f01ndf0100f01m8f0d00f01adf0600d01l8d0c00d0127d0137d1500d01q8d050070157f0200f0100701vf8015870200701af701ld80400701v7d0d00d01a8d0200d01ndf01m8f0300f01kf70100701g7f01gfd1300d01ld80400f0127f01uf701k870167d01m870600701k7d0100d01nd801k7d0d00d01vd70500701af70100f01vfd0100d0137d01f7d030070117f0300f011fd0200d01vd80158d0f00d0137d0e00d0128d01ndf01lfd01ldf0200f0127f0200701m870300701l780100f012df01afd013fd01sdf0600f012df0200d01ld701l7d1700d",
"r0100d015df0400f01gf701v8d0500d0128d0300d01gd70400701g7d1200f01kfd0400d01q8d2300d01vd80158705007011f701kd70100f0137f01q8f040070158701sd70300701o8d0400d01a8d0b00d01nd80118f0300f0127f01007012f7012df1300d0158d01kdf0400f01q8f0100701ld807007012d701vd80158701l7d0d00d011d70600701k7f012df0500d01rfd03ffd01adf0300d01m8d1f00d01vdf0100f01lfd01ldf0300f01a7f01l7804007012f701q8f01l7f01kfd0100d011df0700f01adf0100d01ld701l7d1700d",
"r01ndf0500f01lf80118d0900d01a7d01l7d0100d01nd80200d0b00f01vfd01gdf01vfd01ffd043fd0300d01vd80158d2300d0128d0100d011d70400701v7f0200f01nf8011870400701ad7015d70200701n780118d0f00d01vd701m8f0500f0127f0137f0117f01adf1200d01vdf0400f01vf80158701v7801587080070128701007012d70c00d01a7d0137d014d70400701g7f0100f01vfd015fd0800d0100f0200d01nd80118d1f00d011df0100f01lfd01ldf0400f015870200701v7801gf701nf80118701af7012df015df0900f01kfd0127d0117d1700d",
"r017fd01sdf0300f0127f01n8d0a00d01nd701l7d01vd80158d0100d01ndf02ffd0900f012df01ldf01lfd0800d0128d2500d01ld7050070117f0200f01m8f01gf704007014f70300701m8d0500d01ndf033df01kfd01ndf01nd80118701l7d0200d01ld80a00f01kfd1100d015df0400f01tf701007012870800701j7d01kd701007012d70d00d01nd705007012f70200f01gfd0400d01nd801k7d0200d01ffd2200d01afd013fd014df0500f01v7d0300701m8f01lf703007012df0b00f01gfd1300d01vd801g7d0300d",
"r0100d011df0300f01a8f0b00d0127d0157d01q8d0400d015df0100f01vf70600f01kfd0100d01ldf01lfd2d00d01vd70500701qf703ff701sdf0800701n7801g7d0500d0400f01lfd01ldf01587020070200d0158d01sdf0700f012df1200d01ndf0500f0167f0a007012d70117d01ld701l7d0c00d01vd70700701af7013fd011fd0400d01l8701l7d1800d01vd80158d0c00d01ndf0200f01k8d0300f012df0200701q870100f01a7f02007018f70117f01vfd02ffd013fd01k870100f013f701h7d1300d01k8d0300d01m8701l7d0300d",
"r015df0300f01vfd01dfd015fd0b00d01vd80158d0300d01ndf0200f0177f0700f01gfd01ldf01lfd2600d01vd80600d015d709007011d70800701v7d0500d01afd0400f01adf015df01gf7020070157d0200d011df0800f01adf1100d017fd013fd0400f01q7f01f7f0a00701ad70e00d0167d0177f0237d01kd701l7d0200d01ffd0500d01ld801007012d71800d01q8d0c00d01vdf0200f01lf80100d0300f01a7f01kf7010070157f0200f02gf701v7f01adf0300d01a8d010070100f0100701h7d1200d01ld80300d01q8d01007012d70300d",
"r011fd0200d01ldf01lfd0d00d01m8d0400d01gdf0a00f012df2800d01m8d0500d01nd701f7d01gd70600701ad7015d706007014d7020070117d0600d01kdf0300f01g8f012df011d70200701k7d0100d01ldf0a00f01kfd1100d015df0600f0b00701k7d0d00d01m8f0100f01gfd0100d01ld701l7d0800d01l870200701k7d1600d01nd80118d0c00d016fd023fd0158d0100d01ldf0300d011d7018f701k7f0200f011f701u7f0157f0100f01kfd0200d01q7d01gd70100f0100701d7d1100d01vd80158d0200d01nd801187020070157d0200d",
"r0300d01ldf01lfd0c00d01nd80118d0300d01ndf011df0b00f01adf2600d01ld80800d011d70700701l7d01nd70700701ad7013d70147d0400d01vdf0300f01nf80118f0127f01adf01ld701l7d0100d01vdf0700f01nfd011fd1300d01ndf0600f0187f01kf701007018f7010070137f01f7d0100701f7d0437d0c00d01nd80118f0100f01adf0100d0127d0117d0700d01a8d014d70200701g7d1600d01m8d0f00d01q8d0500d015d70100701v7f01ff701g7f01vfd01f7d01gd701nfd023fd0200d01vd70100701ff70100701k7d1100d01q8d0300d01vd70300701ad70200d",
"r1800d01qfd03ffd0100f01kd70100f013fd2a00d01l8d0700d015d71200701n7d0500d012fd0300f0158f0300f01mfd0117d0100d012fd0100d011df0500f01adf1300d01vdf0700f03ffd01dfd01007013fd0100d010071100d01m8f0300f01kfd0900d01nd70300701ad72500d01vd80158d0500d0117d0300d01l7f01lfd0100d01ldf01lfd0400d0167d0137d01kd701n7d0137d1100d0118d0300d0167d014d70200701j7d0200d",
"r1400d01m8701l7d0600d01vf801q7d0100f2a00d01q8d0700d01nd70e00701v7d03f7d0147d0700d01afd0400f01vfd02ffd0300d015df0700f01kfd1200d016fd033fd011fd0100d0100f0800d010071000d01ld80400f012df0900d0177d0300701n7d2500d0128d0a00d010070200d012fd011fd0600d01a7d0157d1600d01nd703007012d70200d",
"r1300d01q8d01007012d70600d01m8f01lfd0100f2a00d0118d0600d01vd70400702f7d0100701f7d0177d0337d0117d0100d01ld701l7d0500d013d70300d011fd0300d018fd0200f011fd0400d01ndf0900f01gfd1700d0100f0800d01f7d1000d0158d014df0300f01gfd0900d015d70400701g7d5200d0117d0100d01ld701l7d0300d",
"r1200d01nd801187020070157d0400d01q8d0100f012df013fd3100d0127d0600d010070700d01ld701l7d0500d01f7d0800d0100f013fd0400d01vdf03ffd017fd013fd0100f013fd1b00d0100f1900d01ndf0400f012df0800d0187d0237d01kd701n7d0137d0117d5400d0127d0117d0300d",
"r1200d01vd70300701k7d0400d0118f0200f01gfd3800d010070700d0127d0117d0e00d013fd0b00d0100f3500d01vdf0500f01ffd015fd0a00d01ld701l7d5b00d",
"r1200d0167d0300701j7d0300d012fd015df0100f012df3900d010072300d0100f3500d012fd01vdf0400f01adf6800d",
"r1200d01q7d01f7d01gd701v7d01d7d0300d018fd013fd01kdf01nfd011fd9300d011df0500f01kfd6700d",
"r1400d01ld701l7d0600d012fd011fd9300d01qfd03ffd0100f033fd6700d",
"rb500d0100f6a00d",
"rb500d01ffd6a00d",
"rff00d2100d",
"rff00d2100d",
"rff00d2100d",
"rff00d2100d"
},
{
"rff00f2100f",
"p47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f",
"pg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17fg7f17f",
"p00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f00f47f",
"p17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fef717fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f17fh7f",
"rff47f2147f",
"r4ch7f01l7f2fh7f01j7fa3h7f",
"rff47f2147f",
"pp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7ft7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7f",
"prf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747fjf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747fbf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747frf747f",
"ph7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7fh7fp7f",
"p67frf767frf767frf767frf767frf767frf767frf767frf777frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf767frf7m7frf767frf767frf767frf767frf767frf7",
"rffp7f21p7f",
"prf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7rf7pf7",
"r25p7f016f7fap7f",
"r24pf701hf701hf801c87f9pf7",
"pr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fr7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fv78p7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7fr7fp7f",
"phf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7f78a789f7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7",
"p6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f587r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f6f7r7f",
"ppf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7pf7hf7",
"pr7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7r7f4f7",
"rf6hf701g3729hf7",
"rff4f7214f7",
"rffhf721hf7",
"p0074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f7007g870074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f7v784f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f7007n730074f70074f70074f70074f70074f71874f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f7g874f70074f7",
"p1f7gf71f7gf71f7gf71f7gf71f78871f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7g871f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf7v73gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf7237k73337gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf71f7gf7",
"p4f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f74074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f70074f7007",
"pgf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7g37gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007gf7007",
"rff00721007",
"rff00721007",
"r7e007012877000701v700157001f702700701v7806007",
"r1200701237330070118717007012879100701a072f007",
"p1c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc7v70gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c78871c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc71c7gc7v78gc71c7gc7",
"p4c70071370074c70074c70074c70074c70074c70074c70074c74874c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c70074c7v734c70074c70074c70074c70074c7007",
"pgc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7f7ce7cf7ce7cgc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7e7cgc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7gc7hc7",
"r224c70128701r7c01b7c0237c0a00c0237c0197c01kc7274c701g87c34c7",
"r20hc701e7c0127c1400c0127c01e7c61hc702e7c0227c0a00c0327c02e7c15hc701n735ehc7",
"p4874c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c187r7c4c7r7c4c7r7c4c7r7c37c17c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c27cb7ckc7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c74874c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c187r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7b7c37c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c00c37cb7cb7ckc7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7p7ck733374c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7b7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7r7c4c7",
"r19hc701e7c0167c2200c0127c01e7c1bhc701pc738hc701e7c0127c1e00c0327c03e7c01f7801a7801g8707hc705e7c0c27c01a7c02e7c2ahc701lc70chc703e7c0327c0600c0527c01e7c",
"r016c701r7c016c701r7c016c701r7c016c701p7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c01p7c0137c0117c2800c01b7c0197c01r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c0197c0137c4700c0137c0197c01b7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701487016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c01mc701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c016c701r7c0197c0137c0117c1300c",
"r13pc70267c2f00c0227c0267c12pc70967c2apc70267c4e00c0127c0167c27pc70267c0127c1700c",
"r01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01b7c0197c0137c0117c0100c01vc701fc7083c701bc701fc72c00c0117c0137c0117c0137c0117c0137c0117c0137c0217c1200c0117c0137c0197c01b7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c0217c5300c0137c0197c01b7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c01r7c01p7c0137c0117c1a00c",
"r0200c0927c0500c01fc7013c70e007012c701bc701g7c4a00c0227c0167c17pc70167c01pc701fc7023c707007012c7013c701bc701fc74c00c0227c1bpc70267c1e00c",
"r0d00c01fc7013c714007012c701bc701g7c4c00c0117c0397c01p7c0197c0cp7c0197c01uc7016c7011c710007012c701bc701fc74c00c0297c14p7c0197c0217c2000c",
"r0a00c01vc7013c71a007013c701g7c5100c0127c0100c0127c0100c0127c0100c0127c0300c017c7011c717007013c701fc701g7c4c00c0127c0147c0167c01rc70167c01rc70167c01rc70167c01rc70167c01rc70167c0147c0167c0600c03fc7053c703fc701g7c1400c",
"r0800c017c7011c71e007012c701bc75600c01vc7017c71d007012c701bc701fc74f00c0517c0500c01vc7017c7013c710007023c701bc702fc70d00c",
"r0500c01fc7013c72400701bc701g7c5100c01vc7013c723007012c7013c701fc701g7c5100c01vc7017c7011c71c007012c7043c704007",
"r0200c01vc7017c7011c728007013c701fc74d00c01vc7011c72a007012c7033c701bc704fc7053c7011c70c007023c702fc72f00c017c7011c728007",
"r01c7a0167a0137a0700a0137a01b7a01f7a22007012c701bc701g7c4400c01vca01fca013ca011ca0600a0237a01f7a01ga744007013c701bc701g7c2800c01vc7017c72b007",
"r0e00a0137a01ga722007012c701bc701fc71500c01vc70afc71f00c017ca011ca0a00a017ae01g1e0200a0127a01b7a01ga744007012c701bc701g7c2300c01vc7013c72d007",
"r0e00a017ae01g1e0127a01f7a24007012c7013c701bc703fc70400c04fc7033c711007023c701fc701g7c1500c01vca017ca0d00a01aea01me101aae0400a0127a01f7a45007012c701bc701g7c1d00c02fca0127a0537a02f7a01ga727007",
"r0e00a01aea01me101aae0100a0127a01b7a49007023c701fc701g7c0e00c01vca017ca1000a01bea01me101aae0600a01b7a01ga745007013c701fc71700c01vca017ca011ca0500a017ae01g1e0600a0237a01f7a01ga72000702f7a",
"r0f00a01bea01me101aae0200a0127a01ga74c007023c702fc701g7c0600c01vc7017ca1300a01bea01me101aae0700a0137a01ga746007013c701fc71200c017ca011ca0800a01aea01me101aae0a00a0137a01b7a01f7a1300701v7a01f7a0177a0237a0600a",
"r1000a01bea01me101aae0300a0127a01ga7540070177a1600a01kae01qe101kea0800a0127a01b7a47007013c701fc701g7c0b00c01vca017ca0c00a01bea01me101aae0d00a0127a0237a04f7a0200701v7a04f7a0237a0d00a",
"r1100a01kae01qe101kea0400a01b7a01ga74b00701f7f0177f0137f0400f012af013af01faf01gfa1300a015ae0151e0c00a0137a01f7a48007023c706fc7017c7017ca0f00a01bea01me101aae1800a017ae01gea0f00a",
"r1100a015ae0151e0700a01b7a4700701v7f0137f0c00f012af01baf01gfa0f00a01nae01m1e011ea0f00a0137a01f7a01ga74b0070177a1200a01kae01qe101kea1600a012ea01a1e01g1e0f00a",
"r1000a01nae01m1e011ea0800a0127a01b7a4300701f7f0117f1100f013af01gfa0c00a01vae01q1e01lea1400a0237a0af7a0437a0900a0237a01b7a01f7a2600701f7f0237f0500f023af01faf01gfa0e00a015ae0151e1800a01aea0191e01g1e0e00a",
"r0f00a01vae01q1e01lea0b00a0127a01b7a3f00701v7f0117f1500f013af01gfa0a00a012ea01gae0100e01bae1800a017ae01gea1700a0127a0137a01f7a1f00701f7f0137f0d00f012af013af01faf0a00a01nae01m1e011ea1900a01aea0191e01g1e0d00a",
"r0f00a012ea01gae0100e01bae0c00a0127a01b7a01ga71800701v7a02f7a0937a02f7a01ga71300701v7f0137f1900f01baf0b00a01bea0100e012ae01gea1500a012ea01a1e01g1e1b00a0137a01f7a1a0070177f0117f1300f013af01faf0600a01vae01q1e01lea1b00a01aea01me101aae0c00a",
"r012af01gfa0f00a01bea0100e012ae01gea0d00a0137a01f7a1100701f7a0177a0137a0117a0e00a01va101bae0100a0127a0137a01b7a01f7a0d0070177f1d00f01baf0a00a012ea01gae0100e01bae1500a01aea0191e01g1e1900a01hae01k1e01gea0127a01b7a01ga71500701f7f0117f1800f013af01faf0300a012ea01gae0100e01bae1b00a01ne101nea0c00a",
"r0200f01baf0f00a012ea01gae0100e01bae0f00a0127a0137a03f7a0300701v7a02f7a0177a0237a1400a01kae01qe101kea0600a0237a02f7a01ga70400701v7f0117f1f00f012af01gfa0a00a01bea0100e01tea1500a01aea0191e01g1e1800a012ea01a1e01g1e01gea0200a0127a01f7a1100701v7f0117f1d00f013af01faf0200a01bea0100e012ae01gea1100a06faf01gfa015ae0151e0d00a",
"r0300f012af01gfa0f00a01bea0100e01tea1400a01vae1c00a0121e01re101kea0d00a017af2300f012af01gfa0200a01va10600a012ea1700a01aea01me101aae1800a012ea01a1e01g1e01gea0400a0137a01ga70d0070177f2200f012af013af01faf01gfe0100e01bae0800a02faf017af023af0b00f012af013af01faf0b00a",
"r0500f01baf0800a01vae01ba10500a012ea1400a018ea01me101aae1c00a0121e01re101kea0a00a01vaf011af2600f013af017ae01le1012ae01gea1800a01va10400a01ne101nea1900a012ea01a1e01g1e0600a0127a01b7a01f7a0800701v7f0117f2b00f013af1900f013af01faf0800a",
"r0600f012af01gfa0500a017ae0100e01l1e012ae01gea1900a01kae01qe101bae1c00a0121e01k1e01gea0700a01vaf011af2700f017fe0200e01l1e0200e012ae01gea1500a017ae01le1012ae01gea0100a015ae0151e1b00a01lae01p1e015ea0900a0237a04f7a0177f4900f012af01baf0600a",
"r0800f01baf0300a011ae0100e01le10300e01kea1900a01kae01qe101bae1b00a01lae01m1e011ea0600a017af2900f0300e01l1e0300e01lea1300a017ae0200e01q1e0200e012ae0161e011ea1b00a01ne101nea0f00a015af4d00f01baf0300a01vae",
"r0700f01vf10100f012af01gfa01vae0200e01le10300e015ea1a00a01kae01qe101kea1900a01vae01q1e015ea0500a017af2a00f01lfe0200e01ne10111e0300e0100f013af01faf1000a01faf0300e01l1e0300e01nef01baf02faf1800a015ae0151e0e00a01vaf011af2200f01vfe01le101bfe2a00f012af01faf0100a0100e",
"r0600f01vfe01a1e01afe0200f01kfe0200e01q1e0300e1b00a01vaf02fef063af03faf1000a01ne101nea0300a01vaf017af2c00f01lfe0200e01le10400e0400f012af023af01baf04faf017af033af0300f01nfe0300e01l1e0300e011ef0500f013af01faf01gfa1200a01nae0161e01aae0d00a017af2300f01vfe011fe01l1e0100e01bfe2b00f01tfa0100e",
"r0500f01vfe0200e01l1e01afe0100f01lfe0100e01ne10151e0300e1700a01faf013af011af0f00f012af013af01baf01faf01gfa0800a01aea0111e012ae01faf017af011af2e00f0300e01q1e0300e01lef1300f01lfe0300e01l1e0300e0900f012af01baf01gfa1000a01bea0100e012ae01gea0900a01vaf011af2300f01vfe0100e01ne10111e0200e015ef2a00f01lfe0100e",
"r0500f01aef0200e01qe10100e01gef011fe0100e01l1e0100e01le10100e01nea1300a01vaf017af011af1a00f073af3300f0300e01l1e0300e01lef1300f01lfe0200e01le10400e0c00f012af01faf0a00a01g1a0400a012ea01gae0100e01bae0600a01vaf017af2500f01lfe0100e01q1e0300e0800f01g1f2200f01lfe0100e",
"r0600f0200e01le10100e012fe0100e01ne10111e0100e01le10100e01aae1000a01faf013af5700f01lfe0300e01l1e0300e1400f011fe0200e01le10300e01nef0f00f013af01gfa0500a01vae011ae01qe101bae0500a01bea0100e012ae01gea0300a017af2700f0200e01l1e0200e0121e01gef0600f011fe01qe101kef2100f01lfe0100e",
"r0600f01lfe0100e01a1e01g1e0200e01m1e0300e01l1e0100e01lef013af01faf01gfa0700a01vaf01faf013af011af3700f017f101gef1a00f01vf10600f01lfe0200e01le10400e0200f01g1f1100f0300e01le10300e01lef1100f012af01baf01gfa0100a017ae0200e01le10100e012ae01gea0400a012ea01gae017ea01vaf017af01g1f2700f01lfe0100e01le10400e012fe0400f01vfe011fe0100e01le10100e01bfe2000f0200e",
"r0600f01aef0200e01l1e0100e01ve10151e0300e01l1e0100e01afe0500f023af011af1200f01a1e01g1f2800f017fe01l1e01k1e01gef1800f01nfe01m1e012fe0500f0300e01le10300e01lef01vfe011fe01l1e01bfe1000f0300e01m1e0300e01lef1400f012af01kfe0300e01l1e0100e01aae0400a01vaf01faf013af01vfe01ve10151e01bfe2600f0200e01m1e0500e011ef0300f01aef0200e0121e01k1e0100e01gef0100f01vf11d00f0200e",
"r0700f0400e01q1e0400e01l1e0200e1900f01nfe0100e01l1e1500f01vfe01le101bfe0f00f01nfe0100e01le10100e012fe01gef1600f017fe01ve10151e0100e012fe01gef0300f0300e01m1e0300e012fe0200e01le10100e012fe01gef0d00f01nfe0300e01l1e0300e011ef1500f01aef0300e01qe10200e033af0200f01vfe011fe0100e01le10300e01bfe2300f01nfe0100e01ve10151e0300e01vef011ef0500f0300e01l1e0100e01lef017fe01le1012fe01gef1b00f0200e",
"r0700f01kfe0300e01l1e0400e01l1e0200e1100f017fe01l1e01gef0500f01gfe0100e01le101afe1300f01vfe011fe01le10100e01bfe0e00f0200e01m1e0300e01kef0500f01vfe01bf10d00f01nfe0100e01q1e0300e011ef0200f01lfe0300e01l1e0600e01le10200e01lef0d00f01lfe0300e01l1e0300e0100f01nf11500f0300e01le10200e01lef0400f015fe0200e01m1e0300e01vef2300f011fe0100e01le10300e01vef011ef0600f01lfe0200e01le10300e01le10200e012fe01gef1800f01lfe0200e",
"r0700f01aef0200e01le10500e01le10200e0f00f01vfe011fe01le10200e01bfe0400f012ef0200e01l1e01kef1200f0200e0121e01k1e0100e01lef0c00f015fe0100e01ne10111e0300e0500f01vfe01ne10111e01afe0c00f011fe0100e01l1e0200e01nef0300f01lfe0200e01ve10151e0300e01lfe0200e0121e01k1e0200e0d00f01lfe0200e01ve10151e0300e01vfe0100e01af11400f01lfe0200e0121e01k1e0100e012fe0400f0200e01ve10151e0300e01lef2200f01vfe0200e01l1e0200e01vef0800f012ef0200e01le10300e01q1e0300e01lef1800f01lfe0200e",
"r0700f01lfe0200e01m1e0500e01le10200e01lef0e00f0200e01m1e0300e015ef0400f01kfe0100e01le1012fe1200f0300e01l1e0100e01lef0b00f01vfe0200e01q1e0300e01lef0400f01nfe0100e01le10200e012fe0500f017fe01l1e01gef0200f01nfe0100e01le10300e011ef0300f0300e01le10300e01lef01lfe0300e01l1e0121e01k1e0d00f011fe0200e01le10300e01nef01hfe0100e0121e01bf11300f012ef0300e01qe10200e01gef0200f01lfe0200e01le10400e1300f01a1e01g1f0e00f015fe0100e01ne10111e0100e01vef0a00f01gfe0200e01l1e0200e01l1e0300e01lef1800f01lfe0200e",
"r0700f011fe0100e01ne10111e0500e01le10200e01lef0a00f01nf101afe0100f01lfe0200e01l1e0300e0500f012ef0100e0121e01k1e01kef1100f01lfe0200e01l1e0200e0b00f015fe0100e01ve10151e0300e0500f011fe0100e01m1e0200e01nef0400f017fe0100e01l1e012fe01gef0100f011fe0100e01l1e0200e01nef0400f0300e01v1e0300e01lef0100f0300e0151e0100e0121e01l1f0c00f0300e01le10300e01lef012ef01gfe0100e01a1e01bfe1300f01gfe0200e01le10200e01lef0200f011fe0200e01m1e0300e01nef1200f01nfe0100e01qe10800f01vfe01af10300f01vfe0200e01q1e0200e015ef0a00f01lfe0200e01qe10200e01l1e0300e011ef1800f011fe0200e",
"r0600f01nfe0200e01q1e0300e01ne10200e01le10200e01lef0900f01vf10151e0100e01gef011fe0100e01le10300e01lef0600f01lfe0100e01me10100e1100f015fe0200e01l1e0200e0a00f01nfe0200e01q1e0300e01lef0500f0200e01l1e0200e01lef0300f01lfe0200e01l1e0200e01nfe0100e01ne10111e0200e01lef0300f01lfe0300e01l1e0100e01ne10100e0200f0300e01ve10200e0121e01k1f0b00f0300e01le10300e01lef0100f012ef0200e01me101kef1200f01lfe0200e0121e01k1e0200e0100f01vfe0300e01l1e0300e015ef1200f01gfe0100e01a1e01afe0700f011fe01le101kef0200f01lfe0200e01l1e0200e0b00f012ef0200e01le10200e0111e0300e1900f0300e",
"r0600f011fe0100e01ve10151e0200e01vef01a1e01gfe0200e01l1e0100e012fe0800f01vf10161e0100e01vef01ufe0200e01q1e0300e01h1f0700f0100e0121e01k1e01lef0f00f01nfe01l1e0200e01qe10200e0a00f011fe0200e01l1e0300e0500f01lfe0100e01le10300e0400f01lfe0200e01le10200e011fe0100e01m1e0300e015ef0100f01nfe01l1e012ef013ef01kfe0100e01l1e0200e01n1f0200f01lfe0200e01le10300e0121e01k1f0900f01nfe0300e01l1e0300e011ef0200f012ef0200e01qe101kef0100f01g1f1000f0300e01qe10200e01kef01lfe0200e01le10400e1300f012ef0200e01qe101kef0500f01aef0100e01a1e01g1e0200f02fef01a1e02fef015ef0c00f01gfe0100e0121e01k1e0500e1c00f",
"r0500f01nfe0200e01le10300e011ef0100f01lfe0200e01l1e0200e0800f01m1e0100e01vef0100f01lfe0200e01l1e0300e01i1f01rf10600f01aef0100e01qe10100e01gef0e00f011fe01l1e0200e01le10200e01gef01g1f0700f01nfe0200e01le10300e01lef0500f011fe0100e01le10200e01nef0400f01aef0200e01le10300e01ne10111e0300e0100f01nfe0100e01le1012fe0100f01lfe0100e01l1e0200e01me10200f01lfe0200e0121e01k1e0300e01a1e01bfe0800f01lfe0300e01l1e0300e0400f012ef0100e0121e01k1e011fe01me101gef0f00f01kfe0200e01le10200e01afe0300e01q1e0300e01lef1400f01aef0100e01a1e01g1e01gef0500f0200e0151e01l1e01gef1200f01lfe0200e01l1e0500e1c00f",
"r0500f011fe0200e01l1e0200e01nef0e00f01vfe01m1e0100e017ef0200f0200e01le10300e01nef01fef012fe0191e01g1f0500f013ef0131f01re1011ef0e00f013ef0131f0200e01le10200e01q1e012fe0700f01gfe0200e01l1e0300e0600f0200e01l1e0200e01lef0500f0200e01le10300e01q1e0400e0100f01gfe0100e0121e01k1e01afe01lfe0100e01l1e0100e01gfe0121e01k1e0200f0300e01l1e0200e01vef0100e01a1e01g1e01gef0500f01vfe011fe0100e01l1e0100e01bfe0800f01aef0100e01a1e01g1e01a1e01g1e01gef0e00f01aef0200e0121e01k1e0500e01l1e0300e011ef1500f01kfe0100e01me101afe0500f01lfe0100e01le10100e012fe01gef1200f0200e01le10500e0700f01nf11400f",
"r0400f01nfe0200e01le10300e011ef0d00f01vfe01q1e0100e015ef0200f01nfe0200e01q1e0300e0300f013ef01fef01def014ef0400f01lfe0121e01k1f1000f0200e01le10100e01o1e0111e0100e01kef0600f0200e01ne10111e0200e01lef0500f01lfe0200e01l1e0200e0600f0200e01le10200e01ve10151e0400e0100f01lfe0200e01l1e0100e01lfe0100e01l1e0100e012ef0100e01me101kef0100f0300e01qe10200e01lef01aef0100e01a1e01g1e01gef0400f01lfe0200e01l1e0200e0900f01aef0100e01me10100e0151e012fe0f00f0300e01l1e0400e01le10400e1600f012ef0100e0121e01k1e01kef0400f01lfe0100e01q1e0300e1200f011fe0200e01le10300e01lef0600f01vfe01le101afe1300f",
"r0400f011fe0200e01m1e0200e01nef0d00f018ef02fef011ef0300f015fe0200e01l1e0200e01nef0b00f01gfe0100e01a1e01g1f0f00f0200e0121e01o1e0111e01nef0700f01lfe0200e01m1e0300e0600f015fe0100e01le10200e01vef0600f0200e01le10200e01le10400e01lef0200f0200e01le10300e01l1e0100e0100f01aef01a1e01g1e01gef01lfe0200e01le10300e0100f012ef01gfe01a1e01g1e01bfe0300f01lfe0100e01le10300e0a00f012ef0200e01le10100e01kef0e00f01lfe0200e01le10400e01q1e0300e01lef1700f01aef0100e01me10100e01gef0300f0200e01l1e0200e01lef0400f01m1e01gef0c00f0300e01le10300e01lef0600f011fe01le10100e01kef1200f",
"r1f00f0200e01le10300e015ef0c00f01gfe0100e01me10f00f01lfe0200e01l1e0200e0700f0200e01ve10151e0200e01lef0600f0200e01q1e0200e01lef0600f0200e01ve10200e0151e0100e01ve10200e01lef0200f01kfe0100e01a1e01g1e0200e01l1e0100e0200f013ef0131f011ef01lfe0200e01le10300e0900f011fe0100e01le10200e01nef0b00f01kfe0100e0121e01k1e012fe0e00f012ef0200e0121e01k1e0300e01l1e0300e011ef1800f01kfe0121e01k1e012fe0200f01nfe0100e01ne10111e0200e011ef0300f015f10100e01afe0c00f0300e01le10300e01lef0600f0100e01le10100e01lef1200f",
"r1e00f01lfe0200e01q1e0300e0e00f01kfe0100e01qe10e00f01lfe0200e01l1e0200e0600f01lfe0200e01q1e0300e0600f01lfe0200e01l1e0200e0700f01kfe0200e01l1e0300e01le10200e01lef0200f012ef0200e01l1e0200e01l1e0100e0600f0300e01l1e0200e01lef0800f0200e01le10200e01lef0b00f012ef0200e01me10100e01kef0e00f033ef0111e0200e01ne10111e0200e01vef1f00f015fe0100e01le10300e01kef0200f01nf10111e0100e017ef0c00f0300e01le10300e01lef0600f0100e01le10100e01lef1200f",
"r01k1f1d00f011fe0200e01l1e0200e01lef0f00f01bef0121e01k1e01gef1800f0200e01ve10151e0200e01lef0600f015fe0100e01ve10151e0100e01vef0700f01lfe0200e01l1e0300e01m1e0200e011ef0300f01gfe0100e01le10100e018fe0131f013ef0600f033ef0131f023ef011ef0800f0200e01le10200e01lef0c00f01kfe0100e01a1e01g1e012fe1100f0300e01q1e0400e01kef1e00f0200e01l1e0200e01lef0200f01vf10151e0100e017ef0d00f0300e01q1e0300e01lef0600f0100e01le10100e01lef1200f",
"r01l1e1c00f01vfe0200e01ne10111e0200e011ef1000f01bef01a1e01g1e01gef1600f01lfe0200e01le10300e0700f02fef01a1e02fef015ef0700f01lfe0200e01l1e0300e01l1e0200e0400f01lfe0100e01a1e01g1e0100e1700f0200e01le10200e01lef0c00f012ef0200e01l1e0100e01kef0f00f01lfe0300e01l1e0300e01a1e01g1e01kef1c00f01lfe0100e01ne10111e0200e0200f017fe01m1e01vef011ef0d00f01lfe0300e01l1e0300e0700f0100e01le10100e01lef1200f",
"r0100e01lef1b00f01lfe0200e01q1e0200e01vef2b00f03fef0151e02fef015ef1800f012ef023ef0131f023ef0500f0200e01l1e0100e01lef1600f0200e01le10200e01lef0d00f01kfe0100e01le10100e012fe0f00f011fe0200e01ne10111e0400e01me10100e01gef1b00f011fe0100e01le10200e01nef0100f017fe01q1e01vef011ef0e00f01lfe0300e01l1e0300e0700f01fef01a1e01fef015ef1200f",
"r0100e011ef1b00f03fef0151e02fef015ef5500f01kfe0100e01le10100e012fe1500f01nfe0200e01l1e0200e011ef0d00f012ef0100e0121e01k1e0100e01kef0e00f033ef0131f033ef01bef0200e01qe10100e01gef1900f01vfe0200e01l1e0200e015ef1300f01aef03fef0151e03fef1d00f",
"r0100e9200f01lfe0200e01l1e0200e2a00f01aef0100e0121e01k1e0100e01gef1800f01lfe0100e01ve10151e0200e3900f",
"r01lef9200f01lfe0200e01l1e0200e2b00f01aef0100e01a1e01g1e0100e01gef1700f0200e01le10200e01lef3900f",
"re000f01nfe0200e01m1e0200e011ef3900f",
"re000f012ef023ef0131f023ef3a00f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f"
},
{
"rff00f2100f",
"p4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f",
"pgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bfgbf1bf",
"p00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf00f4bf",
"p1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bflbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfg3f1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf48fhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf1bfhbf",
"r564bf0188fc94bf",
"rffhbf03hbf01pbf0ahbf01efb12hbf",
"rff4bf214bf",
"ppbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbflbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbf",
"prfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfbfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb48frfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bfrfb4bf",
"phbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbfhbfpbf",
"ppfbrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb6bfrfb",
"r10pbf01rbfffpbf10pbf",
"prfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfbrfbpfb",
"r46pbf016fb015b301fb324pbf01rbf47pbf01tbf17pbf016fb017f8013b8011b804008023b801fb848pbf",
"r47pfb01a3b1cpfb019fb22pfb01hfb1fpfb019fb23pfb01fb8011f80100801f800138001180040100138001b8001g080100801bf8019fb45pfb",
"prbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbf6fb1b8v80780010010010010010010010010010010010280f80008bb8rbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbfrbfpbf",
"phfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbfb0ab09fbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfb008n80010010010010010010010010010010010010010010010280008ab8pfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfb",
"p6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf50brbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbvb8008n80010010010010010010010010010010010010010010010010010280008ab86fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf6fbrbf",
"ppfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfb1f8v80010010010010010010010010010010010010010010010010010010010a80008k8bhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfbpfbhfb",
"prbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbvb8008580010010010010010010010010010010010010010010010010010010010010g08ab84fbrbf4fbrbf13brbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fbrbf4fb",
"rc6hfb01lf8010081501001l080100841hfb",
"r764fb0123b014fb01g0b0e4fb0188b3e4fb01lb8010081538001k0801008414fb",
"rc6hfb01a8b0100815f080150801v8b41hfb",
"p00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00bvb800b4fb83b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b008a08010010010010010010010010010010010010010010010010010010010v08008l8b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb",
"p1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fba8b008s80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80c80108v8b1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb1fbgfb",
"p4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb28b4fb00bg8b00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00bvb800bb8b008k80010010010010010010010010010010010010010010010010108v8b18b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b4fb00b",
"pgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00b83b00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bfb3ab3g3b00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfbb8b008908j80380380380380380380380380380380380380c08108v8b18b00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb10bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb48bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00bgfb00b",
"r4200b01vb83400b0153b5200b0128b01f8b010080130801f0801v0806f0801v08017080110801v8b0178b4500b",
"r1800b01vb89600b0183b1c00b0128b01b8b01gb80100801208043080200801f8b0138b4700b",
"rd000b0128b0438b1f00b01g8b2b00b",
"rff00b0900b01k8b1700b",
"p1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1ab23b1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgabvb8gab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab48bgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1ab38bn8b18b1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab1abgab",
"p4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4abfb8ab8g8b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b4ab00b",
"pgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabvb0habgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgab18bgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhab58bhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhabgabhab",
"r214ab01bba033ba0800a012ba013ba02bba01kab344ab0148b314ab02bba023ba011ba0600a023ba02bba01kab214ab01nb8464ab0188b0f4ab",
"r0fhab01lab0dhab01eba012ba1300a022ba01eba5fhab01eba016ba1300a012ba0188a01eba1chab01jab01ka80138b46hab09eba06hab",
"prba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrbabba3ba1ba00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a3babbarba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrbarba3ba1ba00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a3babbabbarba4abrba4ab48b4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrbag8brba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrba4abrbarbabba3ba1ba00a00a00a00a00a00a00a00a00a00a00a00a00a00a2ba3ba3ba",
"r15hab02eba012ba2100a012ba01eba53hab01eba016ba2100a012ba01aba01eba3ehab01g8b15hab01eba012ba1600a",
"p6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abbba1ba3ba00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a1babba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba1ba1ba00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a2ba1babba9babba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abrba6abbba6abrba6abrba6abrba6abbba1ba00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a00a",
"r012ba0b6ba032ba3000a012ba016ba47pab026ba3200a0b2ba0e00a042ba016ba28pab016ba012ba1c00a",
"r1400a01vab03fab01gba2900a013ba019ba01bba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01bba019ba01bba019ba013ba011ba013ba011ba013ba011ba013ba019ba01bba019ba01bba019ba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba013ba01uab01fab083ab01fab01gba4900a013ba019ba01bba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba01rba01pba013ba011ba1e00a",
"r0e00a01vab01fab023ab0900b012ab013ab01fab2800a022ba036ba06pab056ba022ba1600a032ba026ba0dpab036ba012ba01fab013ab0e00b013ab01bab01gba4900a022ba016ba19pab026ba0200a06fab01gba1900a",
"r0b00a01fab013ab011ab1100b012ab01bab5700a051ba0400a01fab013ab1400b012ab01bab01gba4a00a011ba029ba12pba019ba011ba01eab017ab013ab0b00b023ab01fab01gba1300a",
"r0700a01vab01fab013ab1800b013ab01gba5a00a01vab017ab1a00b012ab01fab4d00a012ba0100a016ba014ba016ba01rab016ba01rab016ba01rab016ba014ba016ba0200a01fab013ab1400b013ab01bab01fab0f00a",
"r0400a01vab017ab011ab1d00b012ab01fab5600a01vab013ab1f00b01bab01gba5600a01vab017ab1b00b012ab013ab01fab01gba0a00a",
"r01fab017ab013ab2300b012ab01bab5200a01fab011ab2300b012ab01bab01gba5100a01vab013ab2300b033ab05fab",
"r2900b01bab3900a01vab08fab0b00a01fa7017a701eb703fb701g7b2400b012ab01bab01gba4c00a01fab011ab2d00b",
"r2b00b01bab01gba3600a01lab0800b0700a01fa7013a7011a709007013b701bb701g7b2300b012ab013ab01fab01gba1400a01vab03fab01gba2b00a01va702fa701eb703fb72c00b",
"r023b7011b703007023b701bb701fb72300b013ab01gba2200a08fab0900a013ab011ab0800b013ab01kba0200a01va7013a710007012b701bb72600b012ab023ab01bab05fab017ab043ab011ab0c00b012ab023ab01fab01gba1f00a01fa7017a7011a70a007013b701bb701g7b2700b",
"r0b007013b701fb72200b012ab01bab1900a02fab023ab0e00b012ab023ab01bab02fab0b00b01aab01fa7011a71500701bb701g7b4400b013ab01bab01fab1800a01va7017a7011a710007012b7013b701fb72400b",
"r0e00701bb701g7b1e00b01nb7033b7013ab01fab01gba1000a01fab017ab013ab011ab1f00b01a2b0152b0100b01f3b0100b01lb7160070337b3e00b01nb7093b7013a701bab01gba1200a01va7013a71700701bb701g7b2100b",
"r0800701l7b0200b01lb70400701bb701g7b1c00b01lb7030070400b023ab08fab017ab023ab01vb707fb701g7b2100b01lb7160074100b01lb70900701l7b0300b013ab01fab01gba0c00a01va7017a71b007012b701bb701g7b1e00b",
"r0700701f7b0157b0200b01a7b01f7b0500701bb70a00b0c3b70400b0600701l7b0f00b01lb70700701l7b1a00b013b30100b01nb401k4b0300b01lb71400701l7b4100b0d0070600b023ab08fab017ab06f7b01gb719007012b701bb701fb71800b01nb201k2b0100b",
"r070070600b06007012b701bb70800b0c0070400b0100701v7201g270300701l7b0e00b013b7011b707007012b7013b70200b01nb7023b71b00b01lb71400701l7b0100b01fb20100b01vb301g3b0100b01fb43300b01fb20600b0100701v7301g370a0070900b01vbf01fbf0c00b01lb71d007013b701bb701fb701g7b1600b",
"r070070600b08007012b701g7b0400b01lb70e00701l7b0200b0100701227011270300701l7b0400b023b70800b0b0070200b01lb7020070f00b013bf0b00b01nbf01f7f1300701l7b0100b0132b0100b0123b0113b0100b0134b0400b0100701bb71600b01fbf01gfb1500b0132b0600b0100701237011370a0070600b01fbf013bf0100f01nfb013fb0c00b0127b0137b22007073b7011b701l7b0600b01fb30100b01vb401g4b0100b",
"r070070600b0a00701bb70300b01lb70600701f730700701l7b0200b0600701l7b0400b020070800b0400701f270100701a3701537030070100b0500701l7b0d00b0100f0b00b01lbf0200f01b7f1100701l7b0b00b030071500b0100f01lfb0b00b01nb70c3b701k7b0300b0d0070400b017bf0400f01lfb0400b023b70900b2a00701l7b0600b0133b0100b0124b0114b0100b",
"r0800f01lfb0200b01fb40100b0c00701bb70100b01lb706007013370600701l7f0900f01lfb0200b01lb70400701l7b0200b01lb701l7b02fb70b00701g7b0500701l7b0d00b0100f0b00b01lbf0400f01b7f0b0070100f0300701l7b0100b01f4b0900b0100701l7b1400b01nbf013bf0100f012bf013bf0a00b01lb70c00701l7b0300b0600701a47015470400701f7f02fbf017bf0600f01lfb0300b01a3b020070900b0200701l7b0c00b040070500f1200701l7b0b00b",
"r0800f01abf01fbf0100b0134b0100b0d007012b7015b70c00701f7f0157f0900f01abf01fbf0100b01lb70400701ab701fb7013b7011b707007013740c007012b7023b701k7b0a00b0100f0100b01a3b0153b0100b01f4b0600b01lbf0500f0127f01gf70700701v7f01f7f0100f01f7f01gf70100701l7b0b00b0100701l7b0100b01fb30600b01vb70b00b01lbf0400f023b7011b7160070200b0c0070a00f01lfb0200b01lb70400701l7b0200b053b7011f701007012b7013b70b00b01f7b01gb701v7f01f7f0500f01f7f01gf71000701l7b0300b01a4b0154b0600b",
"r0a00f0300b1700701a3701537020070d00f0100b01lb71f00701l7b0300b01vb401g4b0100b01fb20300b0100f0700b0800701l7f0300f0127f01gf70500701l7f0300f01lf70100701l7b0300b01nb401k4b0300b01nb301k3b0100b0100701l7b0100b0133b0600b01lb702007083b70100701l7f0400f1200701f730100701v7401g47030070200b04007013720500701n7f0137f0a00f01lfb0100b013b401lb70400701l7b0200b090070c00b01lb701l7f0700f01lf71000701l7b0b00b",
"r01k4f0600f013f40200f0100b01f3b0100b1b0070d00f01fb7011b70700701n7401k470b00701f720900701v7f0157b0300b0124b0114b0100b0132b0300b0100f0500b01vb7017b70800701af701ff70400f01b7f0400701l7f0300f01lf70100701l7b0b00b0100701l7b01lb71300701l7f0400f1200701337010070124701147030070200b0a00701l7f0b00f01lfb0200b01lb70400701l7b01lb70b00701l7b0a00b01lb701l7f0700f01lf71000701l7b0300b01lbf0700f",
"r0a00f0300b1500701374050070d00f0300701f3712007013270700701v7f0177f0100f01lfb0a00b0100f0500b01lb70b007053fb0127f01gf70200701l7f0300f01lf70100701l7b0300b01vb301g3b0600b0100701ab7015b71300701l7f0100f013f40200f1a007013b70a00701l7f0600f01vf704ff701fb70200b01lb70400701l7b01lb70100701f730900701l7b0a00b01lb701l7f0700f01lfb01kb70f00701l7b0200b01fbf015bf0700f",
"r01g3f0900f0300b1b0070600f01vf201g2f0500f1e00701l7f0200f01lfb0100b01f2b0400b01f4b0300b0100f0500b01lb704f7f070070500b0200f01b7f0100701l7f0300f01lf70100701l7b0300b0123b0113b0600b1600701l7f0400f2500701l7f0600f01lf7050070200b01lb70100701f270200701l7b01lb701007013370500701l7f0b00f01lfb0200b01lb701l7f0700f01lfb01lb70f00701l7b0200b0900f",
"r0113f0900f0300b1200701v7201g270100701f730100701v7401g470100701f720600f0122f0112f0500f0e00701a47015470800701f7b0400701v7f0157f0200f01abf01fbf0900b0100f0500b01lb70400f070070600b01lbf0100f0127f0157f0300f01lf70100701l7b0b00b1600701l7f0400f2500701l7f0600f01lf7040070137f023bf0837f01kf70400701f7f0157f0b00f01abf01fbf0100b01lb701l7f0700f01lfb01vb701fb70600704f7f0400701l7b0200b0900f",
"r0a00f0300b1100701n7f0122f0112f0137f0133f0137f0124f0114701007013270d00f0137f01kf70400701v7f01f7f100070100b0400701l7f0500f0900b0100f0400b01nbf0137f0400f0137f01kf7050070600b01lbf0600f01lf70100701l7b0100b01f4b0900b1600701l7f0400f0d007013721100701f370500701l7f0600f01lf7040070b00f01lf7040070f00f01fb701db701h7f0700f01lfb01lb7030070b00f0137f01kfb0200b0900f",
"r0152f0300f01a4f0154f0100f01f2f0200f0300b1100701l7f0600f030070e00f01lf70100701f740200701l7f0100f040070100f0400701374060070100b0400701l7f0500f0900b0100f0100b01a3b0153b0100b0154f0600f01lf7050070600b01lbf0600f01lf70100701l7b0b00b0500701f721000701l7f0400f2500701l7f0600f01lf70200701l7f0e00f030070400f013f40100f01nf201k2f0100f013f30500f0200701l7f0700f01lf7011b703007013f701k7f0300f0800701l7b0100b0400f01ff30400f",
"r0a00f0100b01nb7013b70b00701v7b040070900f01lf7010070e00f01lf701007013470200701l7f0100f040070100f0b0070100b0400701l7f0500f01g7b0400b01lb70500701l7b0200b01lbf0300f01a4f0154f0100f01lf7050070600b01lbf0600f0127f01gf701l7b0100b013b30400b013b20400b05007013270a00701v7f02f7f0300701l7f0400f0300701l7f0c00f01g271400701l7f0600f01lf70200701l7f0300f01vf201g2f0100f01ff30700f01n7201k27010070f00f0200701l7f0700f01lf70200701v7f02f7f0157f0300f05f7f01gf70200701ab701fb70400f0133f0400f",
"r01k4f0100f013f20700f0100b015370c00701l7b040070900f01lf7010070e00f01lf70400701l7f0100f0100701n7401k47010070100f0100701v7201g270100701f73060070100b0400701l7f0100f01ff20300f01l7b0300b01fb7015b70500701ab701fb70100b01lbf0600f01lf7050070300b01f2b0200b01lbf0600f01vfb0100f01kfb0b00b100070300f0300701l7f0400f0200701f7f0157f0c00f01f7f01gf7080070177f0a00701l7f0600f01lf70200701l7f0300f0122f0112f0100f0133f0700f030070f00f0200701l7f0700f01lf70200701l7f0b00f01lf7040070900f",
"r0a00f0100b01lb70100701f270400701f470500701l7b0137b01kb7020070900f01lf7010070e00f01lf70400701l7f0100f040070100f0100701227011270100701337060070100b0400701l7f0100f0132f0300f012b7013b70200b090070100b01lbf0300f01nf301k3f0100f01lf7050070600b01lbf0600f01lfb0100f01lfb0600b01fb40400b0500701f470100701a27015270100701f37050070300f0300701l7f0400f020070f00f01lf7070070200f0900701f7301l7f0300f01a3f0153f0100f01lf70200701l7f0e00f030070f00f0200701l7f0700f01lf7010070137f0117f0b00f0127f0137f030070600f01a3f0153f0100f",
"r0200f01ff40100f01vf201g2f0100f01ff30200f0100b01lb70c00701l7b0100b01lb7020070900f01lf7010070400f01ff40100f01vf201g2f0100f01ff30300f01lfb01lb70400701l7b0100b040070100f0b0070100b0100701n7301k370100701l7f0500f020070200b0100701n7201k27060070100b01lbf0600f01lf7013720100703f7f06fbf015bf0400f01ff20100f01lfb0100f01lfb0300b0400701l7b0300b01f7f0f0070300f0100701n7201k2701l7f0400f01007013720100f01nf301k3f0100f013f40a00f01lf70500701f47010070200f090070133701l7f0600f01lf70200701l7f0300f01a4f0154f0900f030070f00f0200701l7f0300f01vf401g4f0200f01lf7010070f00f030070900f",
"r0200f0134f0100f0122f0112f0100f0133f0200f0100b01lb7010070137404007013730500701l7b0100b01lb7020070600f01a2f0152f0100f01lf701f720400f0134f0100f0122f0112f0100f0133f0300f015fb01lb70400701l7b0100b040070100f0400701f270400701f47010070100b0400701l7f0100f01f4f0300f020070200b05f7f01gf7030070100b01lbf0100f01ff40400f01lf7020070e00f0132f0100f01lfb0100f01lfb0100b01vb701fb70400701ab701fb70200b0100f0600701n7401k470300701n7301k3702007033fb0300701l7f0400f020070f00f01lf7070070200f0a00701l7f0100f013f40400f01lf70200701l7f0e00f030070400f01f2f0100f01a3f0153f0300f01a2f0152f0200f0200701l7f0300f0124f0114f0200f01lf7010070f00f030070400f013f40400f",
"r0a00f0100b01lb7020070b00f01lfb01lb7020070900f01lf7013270d00f0100b01lb70400701l7b0100b040070100f0b0070100b0400701l7f0500f020070200b0500f01lf7030070100b01lbf0100f0134f0400f01lf701n7f0137f1000f01lfb0100f01lfb0100b01lb7070070200b0100f0600701v7f08f7f02fbf01gfb0100701v7401g4701l7f0400f020070400f01ff30a00f01lf70500701373010070100f01vfb0400701f370100701a47015470100701f2701l7f0600f01lf70200701l7f0600f013f40100f01nf201k2f0400f030070f00f0200701l7f0700f01lf7010070f00f030070900f",
"r0400f01a4f0154f0400f0100b01lb701v7f01f7f0b00f01abf01a7b01gf7010070900f01lf7010070100f01a2f0152f0300f01a4f0154f0500f0100b01lb70100701f740200701l7b0100b040070100f0b0070100b0400701l7f0100f013f30300f0200701nbf013bf0500f0127f0137f020070100b01lbf0600f01lf701l7f0c00f01nf701k7f0300f01lfb0100f01lfb0100b01lb70100701372050070200b0100f0400701f720100701l7f0a00f01lfb01007012470114701l7f0400f020070400f0133f0a00f01lf70400703f7f0100f01abf07f7f01gf70200701l7f0300f01vf401g4f0100f01lf701f270100701l7f0e00f030070b00f01nf401k4f0200f0200701l7f0100f01f2f0500f01lf7010070100f01nf301k3f0100f013f40400f013f30100f01nf401k4f0200f030070100f01vf201g2f0600f",
"r0a00f0100b01lb701l7f0e00f01lf7010070900f01lf701f470d00f0100b01lb701007013470200701l7b0100b040070100f0b0070100b0400701l7f0500f0200701lbf0800f020070100b01lbf0600f01lf701l7f0c00f01lf701l7f0300f01lfb0100f01lfb0100b01k37070070200b0100f04007013270137f0117f0a00f012bf0137f0200701l7f0400f020070f00f01lf701f73030070c00f01lf70200701l7f0300f0124f0114f0100f01lf70200701l7f0100f01ff40100f01vf201g2f0900f030070f00f0200701l7f0700f01lf7010070f00f01a3701537010070100f0122f0112f0600f",
"r0200f013f20700f0100b01lb701l7f0100f013f20c00f01lf7010070100f01vf401g4f0600f01lf7010070100f01nf401k4f0600f013f40300f01vb3015b70200702f7f0157b01fbf04f7f0100f0100701v7201g270100701n7f0637f01kfb0400701l7f0500f0200701lbf0100f01f3f0600f020070100b01lbf0600f01lf701l7f0c00f01lf701l7f0100f013f30100f01lf701l7f01lfb0100b01a7b07f7f02fbf0100f01f7f01gf7030070e00f0200701l7f0400f0100701f370100f01a4f0154f0c00f01lf7013370100701n7f0137f0c00f0127f0137f0100701l7f0600f01lf7013740100701l7f0100f0134f0100f0122f0112f0900f030070400f01ff30400f01ff20100f01vf301g3f0200f0200701l7f0700f01lf701a270100f01vf201g2f0600f01ff20100f01vf301g3f0200f030070900f",
"r0a00f0100b01lb701l7f0e00f01lf7010070100f0124f0114f0600f01lf7013730d00f0123b01kb7020070900f0100701227011270100701l7f0600f01lfb0400701l7f0500f0200701lbf0800f020070100b01lbf0600f01lf701l7f0100f013f40a00f01lf701l7f0300f01lf701l7f01lfb0100b0c00f01a3f01537020070100f01a2f0152f0b00f0200701l7f0100f013f40200f020070f00f01lf70200701l7f0f00f0100701l7f0600f01lf70200701l7f0e00f030070400f0133f0400f0132f0100f0123f0113f0200f01a370153701l7f0700f01lf7010070100f0122f0112f0600f0132f0100f0123f0113f0200f01n7201k27010070600f01a3f0153f0100f",
"r01g3f0100f01ff40700f0100b01k2701l7f0e00f01lf7010070900f01lf7010070600f01vf201g2f0100f01ff30300f0100b01lb701n7f0137f0900f01kf7020070a00f0300701l7f0500f0200701lbf0600f013f40100f020070100b01lbf0600f01lf701k2f0c00f01lf701l7f0300f01lf701l7f012bf013bf0c00f0127f0137f020070e00f01n7201k2701l7f0400f020070100f01nf301k3f0c00f01lf70200701l7f0f00f0100701l7f0600f01lf70200701l7f0300f01a4f0154f0100f01f2f0400f01f4f0200f030070f00f0200701l7f0700f01lf701n740f00f030070900f",
"r0113f0100f0134f0700f0100b01lb701l7f0e00f01lf7010070900f01lf701f720600f0122f0112f0100f0133f0300f01a2b0152701l7f0a00f01lf7020070100f01vf201g2f0700f0300701l7f0500f0200701lbf0800f020070100b01lbf0600f01lf701l7f0300f01vf401g4f0300f01vf301g3f0200f01lf701l7f0300f01lf701l7f1000f020070100f01nf401k4f0b00f0200701l7f0100f01ff30200f020070f00f01lf70200701l7f0f00f0100701l7f0100f013f40400f01lf70200701l7f0e00f030070f00f0200701l7f0700f01lf7010070b00f01a2f0152f0200f01v7401g47010070600f01nf201k2f0100f",
"r0a00f0100b01lb701l7f0e00f01lf7010070900f01lf7013270d00f0100b01lb701l7f0100f01f4f0400f01f3f0300f01lf7020070100f0122f0112f0700f0300701l7f0500f0200701lbf0100f01ff40600f020070100b01lbf0600f01lf701l7f0300f0124f0114f0300f0123f0113f0200f01lf701l7f0300f01lf701l7f0200f01f4f0400f01f3f0100f01a4f0154f0100f01f2f0300f020070e00f01v7401g4701l7f0100f0133f0200f0100701f740b00f01vf301g3f0200f01lf70200701l7f0100f013f20d00f01f2701l7f0600f01lf70200701l7f0100f013f20600f01nf201k2f0100f013f30200f01a3701537010070f00f0200701l7f0700f01lf701v730f00f0124701147010070900f",
"r0400f01a4f0154f0500f01lf701l7f0100f01f3f0900f01f4f0200f01lf7010070100f01nf201k2f0100f013f30400f01lf7010070100f01a2f0152f0b00f01lf701l7f0a00f01lf7020070a00f0300701l7f0100f013f30300f020070200f0134f0600f020070800f01lf701l7f0c00f01lf701l7f0300f01lf701l7f1000f020070400f01ff40600f01vf401g4f0100f012470114701l7f0400f01007013470b00f0123f0113f0200f01lf70200701l7f0f00f0100701l7f0600f01lf701f270100701l7f0e00f030070100f01nf301k3f0600f013f30500f0200701l7f0300f01a3f0153f0200f01lf7012370900f013f30500f030070600f01vf401g4f0100f",
"r0b00f01lf701l7f0e00f01lf7010070900f01lf7010070e00f01lf701l7f0a00f01lf7020070400f01f2f0500f0300701l7f0500f020070900f020070800f01lf701l7f0300f01a3f0153f0700f01lf701k4f0300f01lf701l7f0700f013f20400f013f40300f020070400f0134f0600f0124f0114f0100f0200701l7f0400f020070f00f01lf70200701l7f0300f01vf201g2f0a00f0100701l7f0600f01lf70200701l7f0300f01vf201g2f0900f030070f00f0200701l7f0700f01lf7010070f00f01a3701537010070600f0124f0114f0100f",
"r0700f013f40300f01lf701l7f0600f013f40700f01lf7010070400f01ff20400f01lf7010070100f01nf401k4f0b00f01lf701l7f0a00f01lf7020070a00f0300701l7f0100f01ff20300f020070900f020070800f01lf701l7f0c00f01lf701l7f0100f013f30100f01lf701l7f1000f020070e00f0200701l7f0400f020070b00f01a2f0152f0200f01lf70200701l7f0300f0122f0112f0a00f0100701l7f0600f01lf70200701l7f0300f0122f0112f0900f030070400f01ff30100f01vf401g4f0700f0200701l7f0100f013f40500f01lf7010070600f01vf401g4f0700f030070900f",
"r0b00f01a7f0157f0e00f01a7f01f7f0400f0132f0400f01a7f01f7f0e00f01a7f0157f0a00f01a7f02f7f0a00f03f7f0157f0100f0132f0300f02f7f0900f02f7f0500f01nf301k3f0100f01a7f0157f0600f013f30500f01a7f0157f0300f01a7f0157f0700f01ff40800f02f7f0100f01a2f0152f0100f01f3f0900f02f7f0157f0400f02f7f0f00f01a7f02f7f0157f0f00f01f7f0157f0600f01a7f02f7f0157f0e00f03f7f0400f0133f0100f0124f0114f0700f02f7f0157f0700f01a7f01f7f0600f0124f0114f0700f03f7f0900f",
"r0200f01ff40100f01vf201g2f0100f01ff30800f01vf201g2f0600f01ff21300f01ff42f00f013f20100f01nf301k3f2900f0134f2200f01nf301k3f1800f01a3f0153f0100f01f4f1000f01f3f2400f01vf401g4f1f00f",
"r0200f0134f0100f0122f0112f0100f0133f0800f0122f0112f0600f0132f0a00f01a2f0152f0700f0134f6d00f01nf301k3f3400f013f41f00f01a3f0153f0d00f0124f0114f0800f01f2f0600f01a2f0152f0e00f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f",
"rff00f2100f"
},
}
local SPRITES={
red={{".........fffff........",".......ffeeeeeff......","......fe0000eeeef.....",".....f00000000eeef....",".....f00000000eeef....","....feee0000eeeeeef...","....feeeeeeeeeeeeef...","....fccccccccccccccc..",".....ccccccccccccccc..",".....f11111110ff01f...",".....f11111100ff00f...",".....f11111100ffffff..",".....f11111110ff1111f.",".....f111111110f1111f.",".....f111111111f1111f.",".....ff1111177777fff..",".....fef11111111ff....","....fee3ffffffffeef...","....fee33cccc33ceeff..","....ffe33cccc33ccf00f.","...f00f33cccc33cf0000f","..f0000f3cccc33cf0000f","..f0000f4333343cf0000f","...f00f33333333ccf00f.","....ffccccccccccccff..",".....feeccccccccef....",".....ffeeeccccceff....",".....f9fffffcfffbf....","....ff9bbbfff9bbbff...","...fff9bbbfff9bbbfff..","...fffffffffffffffff..","...fffffffffffffffff..","...fffffffffffffffff..","....fffffffffffffff...","......fffffffffff.....","........fffffff......."},{".........fffff........",".......ffeeeeeff......","......fe0000eeeef.....",".....f00000000eeef....",".....f00000000eeef....","....feee0000eeeeeef...","....feeeeeeeeeeeeef...","....fccccccccccccccc..",".....ccccccccccccccc..",".....f11111110ff01f...",".....f11111100ff00f...",".....f11111100ffffff..",".....f11111110ff1111f.",".....f111111110f1111f.",".....f111111111f1111f.",".....ff1111177777fff..",".....fef11111111ff....","....fee3ffffffffeef...","....fee33cccc33ceeff..","....ffe33cccc33ccf00f.","...f00f33cccc33cf0000f","..f0000f3cccc33cf0000f","..f0000f4333343cf0000f","...f00f33333333ccf00f.","....ffccccccccccccff..",".....feecccccccceff...","....fffeeeccccceffbf..","....f9bfffffcfffbbbf..","....fffffffff9bbbbbf..","...ffffffffff9bbbbbf..","...ffffffffff9bbbbbf..","...fffffffffffffffff..","...fffffffffffffffff..","....fffffffffffffffff.","......ffffffffffffff..","........fffffffffff..."}},
green={{".........fffff........",".......ff55555ff......","......f500005555f.....",".....f00000000555f....",".....f00000000555f....","....f5550000555555f...","....f5555555555555f...","....fddddddddddddddd..",".....ddddddddddddddd..",".....f11111110ff01f...",".....f11111100ff00f...",".....f11111100ffffff..",".....f11111110ff1111f.",".....f111111110f1111f.",".....f111111111f1111f.",".....ff1111177777fff..",".....f5f11111111ff....","....f553ffffffff55f...","....f5533dddd33d55ff..","....ff533dddd33ddf00f.","...f00f33dddd33df0000f","..f0000f3dddd33df0000f","..f0000f4333343df0000f","...f00f33333333ddf00f.","....ffddddddddddddff..",".....f55dddddddd5f....",".....ff555ddddd5ff....",".....f9fffffdfffbf....","....ff9bbbfff9bbbff...","...fff9bbbfff9bbbfff..","...fffffffffffffffff..","...fffffffffffffffff..","...fffffffffffffffff..","....fffffffffffffff...","......fffffffffff.....","........fffffff......."},{".........fffff........",".......ff55555ff......","......f500005555f.....",".....f00000000555f....",".....f00000000555f....","....f5550000555555f...","....f5555555555555f...","....fddddddddddddddd..",".....ddddddddddddddd..",".....f11111110ff01f...",".....f11111100ff00f...",".....f11111100ffffff..",".....f11111110ff1111f.",".....f111111110f1111f.",".....f111111111f1111f.",".....ff1111177777fff..",".....f5f11111111ff....","....f553ffffffff55f...","....f5533dddd33d55ff..","....ff533dddd33ddf00f.","...f00f33dddd33df0000f","..f0000f3dddd33df0000f","..f0000f4333343df0000f","...f00f33333333ddf00f.","....ffddddddddddddff..",".....f55dddddddd5ff...","....fff555ddddd5ffbf..","....f9bfffffdfffbbbf..","....fffffffff9bbbbbf..","...ffffffffff9bbbbbf..","...ffffffffff9bbbbbf..","...fffffffffffffffff..","...fffffffffffffffff..","....fffffffffffffffff.","......ffffffffffffff..","........fffffffffff..."}},
gold={{".........fffff........",".......ff44444ff......","......f400004444f.....",".....f00000000444f....",".....f00000000444f....","....f4440000444444f...","....f4444444444444f...","....f111111111111111..",".....111111111111111..",".....f11111110ff01f...",".....f11111100ff00f...",".....f11111100ffffff..",".....f11111110ff1111f.",".....f111111110f1111f.",".....f111111111f1111f.",".....ff1111177777fff..",".....f4f11111111ff....","....f443ffffffff44f...","....f4433111133144ff..","....ff43311113311f00f.","...f00f331111331f0000f","..f0000f31111331f0000f","..f0000f43333431f0000f","...f00f3333333311f00f.","....ff111111111111ff..",".....f44111111114f....",".....ff444111114ff....",".....f9fffff1fffbf....","....ff9bbbfff9bbbff...","...fff9bbbfff9bbbfff..","...fffffffffffffffff..","...fffffffffffffffff..","...fffffffffffffffff..","....fffffffffffffff...","......fffffffffff.....","........fffffff......."},{".........fffff........",".......ff44444ff......","......f400004444f.....",".....f00000000444f....",".....f00000000444f....","....f4440000444444f...","....f4444444444444f...","....f111111111111111..",".....111111111111111..",".....f11111110ff01f...",".....f11111100ff00f...",".....f11111100ffffff..",".....f11111110ff1111f.",".....f111111110f1111f.",".....f111111111f1111f.",".....ff1111177777fff..",".....f4f11111111ff....","....f443ffffffff44f...","....f4433111133144ff..","....ff43311113311f00f.","...f00f331111331f0000f","..f0000f31111331f0000f","..f0000f43333431f0000f","...f00f3333333311f00f.","....ff111111111111ff..",".....f44111111114ff...","....fff444111114ffbf..","....f9bfffff1fffbbbf..","....fffffffff9bbbbbf..","...ffffffffff9bbbbbf..","...ffffffffff9bbbbbf..","...fffffffffffffffff..","...fffffffffffffffff..","....fffffffffffffffff.","......ffffffffffffff..","........fffffffffff..."}},
coin={{"....ccc...","...c444c..","..c44444c.",".cc40444cc",".c4404414c",".c4404414c",".c4404414c",".c4404414c",".cc40441cc","..c44444c.","...c444c..","....ccc..."},{"....ccc...","...cc4cc..","...c444c..","..c40444c.","..c40441c.","..c40441c.","..c40441c.","..c40441c.","..c40441c.","...c444c..","...cc4cc..","....ccc..."},{".....c....","....c4c...","....c4c...","...c044c..","...c044c..","...c044c..","...c044c..","...c044c..","...c044c..","....c4c...","....c4c...",".....c...."},{"....ccc...","...cc4cc..","...c444c..","..c40444c.","..c40441c.","..c40441c.","..c40441c.","..c40441c.","..c40441c.","...c444c..","...cc4cc..","....ccc..."}},
bug={"........................","........ffffffff........",".....ffeeeeeeeecfff.....","....feee111111eeecff....","...eee1111111111eeeff...","..fee111eeeeee111eecffff",".fee11eeeefeeee00eeefff.",".feeeeeeeeeeee00ffeecff.",".fceeeeefeeee000ff0cccf.",".fceeeeeeeeee000ff0cccf.","..fcceeeeeeeee00ffcccf..","...fccceeeeeeee00cccfff.","...ffccccccccccccccfffff","...fffffccccccccffffffff","...fffffffffffffffffffff","...ffffffffff.ffffffffff","....fff..fff...fff..fff."}
}

local digits="0123456789abcdefghijklmnopqrstuv"
local glyph={}
for i=0,31 do glyph[digits:sub(i+1,i+1)]=i==0 and " " or string.char(128+i) end
local backdropCache,previewCache,cacheOrder={},{},{}
local function artRow(zone,y)
    if not backdropCache[zone] then
        if #cacheOrder>=3 then
            local old=table.remove(cacheOrder,1)
            backdropCache[old]=nil; previewCache[old]=nil
        end
        backdropCache[zone]={}
        previewCache[zone]={}
        cacheOrder[#cacheOrder+1]=zone
    end
    local cache=backdropCache[zone]
    if cache[y] then return unpack(cache[y]) end
    local p=ART[zone][y]
    local t,f,b={},{},{}
    if p:sub(1,1)=="r" then
        for i=2,#p,5 do
            local n=tonumber(p:sub(i,i+1),16)
            t[#t+1]=glyph[p:sub(i+2,i+2)]:rep(n)
            f[#f+1]=p:sub(i+3,i+3):rep(n)
            b[#b+1]=p:sub(i+4,i+4):rep(n)
        end
    else
        for i=2,#p,3 do
            t[#t+1]=glyph[p:sub(i,i)];f[#f+1]=p:sub(i+1,i+1);b[#b+1]=p:sub(i+2,i+2)
        end
    end
    local a={table.concat(t),table.concat(f),table.concat(b)}
    cache[y]=a
    return unpack(a)
end
local smallWorldW=ART_W/3
local function previewRow(zone,y)
    local cached=previewCache[zone] and previewCache[zone][y]
    if not cached then
        local t,f,b=artRow(zone,clamp(2*y-1,1,96))
        cached={(t:gsub("(.)(.)(.)","%2")),(f:gsub("(.)(.)(.)","%2")),(b:gsub("(.)(.)(.)","%2"))}
        previewCache[zone][y]=cached
    end
    return unpack(cached)
end
local smallSprites={}
local function forPreview(asset)
    if smallSprites[asset] then return smallSprites[asset] end
    local srcW,srcH=#asset[1],#asset
    local dstW,dstH=math.ceil(srcW/3),math.ceil(srcH/2)
    local rows={}
    for y=1,dstH do
        local a=asset[math.min(srcH,math.floor((y-.5)*srcH/dstH)+1)]
        local pixels={}
        for x=1,dstW do
            local ix=math.min(srcW,math.floor((x-.5)*srcW/dstW)+1)
            pixels[x]=a:sub(ix,ix)
        end
        rows[y]=table.concat(pixels)
    end
    smallSprites[asset]=rows
    return rows
end
local subBits={1,2,4,8,16}
local inkDistance={}
for i=1,16 do
    local row={}
    local a=palette[i]
    for j=1,16 do
        local b=palette[j]
        local r=math.floor(a/65536)-math.floor(b/65536)
        local g=math.floor(a/256)%256-math.floor(b/256)%256
        local bl=a%256-b%256
        row[hex:sub(j,j)]=2*r*r+4*g*g+bl*bl
    end
    inkDistance[hex:sub(i,i)]=row
end
local nativeSprites={}
local function spriteCells(asset,flip,dx,dy)
    local key=(flip and 6 or 0)+dy*2+dx
    local cache=nativeSprites[asset]
    if not cache then cache={};nativeSprites[asset]=cache end
    if cache[key] then return cache[key] end
    local rows={}
    local aw,ah=#asset[1],#asset
    for ry=0,math.ceil((ah+dy)/3)-1 do
        local line={}
        for rx=0,math.ceil((aw+dx)/2)-1 do
            local colors,visible,counts={},0,{}
            for i=0,5 do
                local y=ry*3+math.floor(i/2)-dy+1
                local x=rx*2+i%2-dx+1
                local pixel="."
                if y>=1 and y<=ah and x>=1 and x<=aw then
                    if flip then x=aw-x+1 end
                    pixel=asset[y]:sub(x,x)
                end
                colors[i+1]=pixel
                if pixel~="." then visible=visible+1;counts[pixel]=(counts[pixel] or 0)+1 end
            end
            if visible>0 then
                local a,b,hi,lo=nil,nil,0,0
                for i=1,16 do
                    local c=hex:sub(i,i)
                    local n=counts[c] or 0
                    if n>hi then b,lo=a,hi;a,hi=c,n
                    elseif n>lo then b,lo=c,n end
                end
                line[#line+1]={rx,colors,a,visible==6 and (b or a) or nil}
            end
        end
        rows[ry]=line
    end
    cache[key]=rows
    return rows
end

local function compositeArt(t,f,b,cells)
    if not cells then return t,f,b end
    for _,p in ipairs(cells) do
        local x,colors,a,chosenB=unpack(p)
        local back=chosenB or b:sub(x,x)
        if a~=back then
            local da,db=inkDistance[a],inkDistance[back]
            local flipped=colors[6]~="." and da[colors[6]]<=db[colors[6]]
            local mask=0
            for i=1,5 do
                local c=colors[i]
                local selected=c~="." and da[c]<=db[c]
                if selected~=flipped then mask=mask+subBits[i] end
            end
            local char=mask==0 and " " or string.char(128+mask)
            local cf,cb=a,back
            if flipped then cf,cb=back,a end
            t=t:sub(1,x-1)..char..t:sub(x+1)
            f=f:sub(1,x-1)..cf..f:sub(x+1)
            b=b:sub(1,x-1)..cb..b:sub(x+1)
        elseif chosenB then
            t=t:sub(1,x-1).." "..t:sub(x+1)
            b=b:sub(1,x-1)..a..b:sub(x+1)
        end
    end
    return t,f,b
end

local function render(d,s,solo,low,yieldRow)
    local sx,sy=solo and 1 or (low and 4 or 3),solo and 1 or 2
    local illustrated=solo or not low
    local w,h=d.w,d.h
    local vw,vh=math.ceil(w/sx),math.ceil(h/sy)
    local cam=clamp(math.floor((s.cameraX or s.x)-vw*0.32),0,math.max(0,WIDTH-vw))
    local oy=solo and clamp(math.floor(s.y-vh*0.42),0,math.max(0,54-vh)) or 0
    local canvas={}
    local column={}
    if not illustrated then for x=1,vw do
        local z,id=region(x+cam-1)
        local a=x+cam*0.35
        local hill=29+3*math.sin(a*.12+id)+2*math.cos(a*.24)
        local ridge=32+2*math.sin((x+cam*.6)*(.32+id*.025))
        local silhouette=math.floor((x+cam*.52)/6)
        if id==2 then hill=31-((silhouette*13)%12)
        elseif id==3 then hill=17+math.abs((a*0.68)%18-9);ridge=30+(math.floor(a*0.2)%3)*2
        elseif id==4 then hill=10+math.abs((a*.83)%30-15);ridge=23+4*math.sin(a*.16)
        elseif id==5 then hill=20+math.abs((a*.72)%24-12);ridge=34+math.sin(a*.38)*3
        elseif id==6 then hill=31-(silhouette*11%21);ridge=30-(math.floor((x+cam*.72)/5)*9%8)
        end
        column[x]={z,id,hill,ridge,silhouette}
    end end
    for y=1,vh do
        local gy=y+oy-1
        local row={}
        if illustrated then
            for x=1,vw do row[x]="." end
        else for x=1,vw do
            local c=column[x]
            local z,id=c[1],c[2]
            local color=gy>=c[4] and z[6] or gy>=c[3] and z[5] or gy>15 and z[4] or z[3]
            if id==4 and gy>=c[3] and gy<c[3]+3 then color="0" end
            if id==6 and gy>=c[3]+1 and gy<c[4] and gy%4==1 and (x+math.floor(cam*.52))%3==0 then color="4" end
            if id==5 and gy>GROUND+5 then color=gy<GROUND+8 and "4" or "e" end
            row[x]=color
        end end
        canvas[y]=row
    end
    local function fill(x,y,ww,hh,c)
        x,y=math.floor(x)-cam+1,math.floor(y)-oy+1
        for yy=math.max(1,y),math.min(vh,y+hh-1) do
            local row=canvas[yy]
            for xx=math.max(1,x),math.min(vw,x+ww-1) do row[xx]=c end
        end
    end
    local function sprite(x,y,sprite,flip)
        for j,r in ipairs(sprite) do
            for i=1,#r do
                local ch=r:sub(i,i)
                if ch~="." then fill(x+(flip and #r-i or i-1),y+j-1,1,1,ch) end
            end
        end
    end
    local zmid,idmid=region(cam+vw/2)
    if not illustrated and (idmid==1 or idmid==3) then
        local sunX=math.floor(cam*.8)+vw-12
        fill(sunX,6,6,6,"1");fill(sunX-1,7,8,4,"4");fill(sunX+1,8,4,3,"0")
    end
    if not illustrated then for x=cam-22,cam+vw+20 do
        local z,id=region(x)
        if id==1 and x%13==0 then
            sprite(x,22,{".dd.","dddd","d5dd",".cc.",".cc.",".cc."})
        elseif id==2 and x%11==0 then
            sprite(x,29,{"..2.",".a2a","aa4a","7a7a","7777"})
        elseif id==3 and x%19==0 then
            sprite(x,26,{"...1.","..11.","..1..","111..",".1...","c1..."})
        elseif id==4 and x%14==0 then
            sprite(x,22,{"..0..",".030.","03330",".333.","03330","..c..","..c.."})
        elseif id==5 then
            if x%9==0 then fill(x,11+x%13,1,1,"1");fill(x,32,1,3,"e") end
        elseif id==6 and x%11==0 then
            fill(x,4+x%13,1,1,x%2==0 and "0" or "3")
        end
    end end
    for _,g in ipairs(grounds) do
        local z,id=region(g[1])
        fill(g[1],GROUND,g[2],23,z[8])
        fill(g[1],GROUND,g[2],1,z[7])
        fill(g[1],GROUND+1,g[2],2,z[6])
        for a=math.max(cam-4,g[1]),math.min(cam+vw+2,g[1]+g[2]-1) do
            if (a-g[1])%3==0 then
                if not illustrated then fill(a,GROUND+6+(a%3),2,1,"7");fill(a+1,GROUND+3,1,1,z[9]) end
                if a%2==0 and not illustrated then
                    fill(a,GROUND-1,1,1,z[7])
                    fill(a+1,GROUND+10+(a%2),1,1,"f")
                end
            end
        end
    end
    for _,p in ipairs(pads) do
        fill(p[1],p[2],p[3],3,"7");fill(p[1],p[2],p[3],1,"1")
        for a=p[1],p[1]+p[3]-1,3 do fill(a,p[2]+1,1,1,"a") end
    end
    for _,p in ipairs(pipes) do
        local z,id=region(p[1])
        local light=id<=2 and "5" or z[7]
        local shade=id<=2 and "d" or z[6]
        fill(p[1]+1,p[2],p[3]-2,GROUND-p[2],shade)
        fill(p[1]+1,p[2]+2,1,GROUND-p[2]-2,light)
        fill(p[1],p[2],p[3],2,light)
        fill(p[1]+1,p[2],p[3]-2,1,"7")
    end
    for _,p in ipairs(spring) do
        fill(p[1],GROUND-1,3,1,"1")
        fill(p[1]+1,GROUND-2,1,1,"4")
    end
    for _,p in ipairs(spikes) do
        for x=p[1],p[1]+p[2]-1 do
            fill(x,GROUND-1,1,1,"e")
            if x%2==0 then fill(x,GROUND-2,1,1,"0") end
        end
    end
    for i=2,#checkpoints do
        local x=checkpoints[i]
        fill(x,29,1,6,"0");fill(x+1,29,4,2,i<=s.at and "5" or "2")
    end
    fill(FINISH,19,1,16,"0")
    sprite(FINISH+1,19,{"2222222","2555552","2505052","2555552","222222."})
    for _,c in ipairs(s.coinsAt) do
        if c.kind=="block" then
            fill(c.x,c.y,3,2,c.taken and "7" or "1")
            fill(c.x+1,c.y,1,1,c.taken and "c" or "4")
        elseif not c.taken and not illustrated then
            fill(c.x,c.y,1,2,"4")
            if math.floor(s.t*6+c.x)%4~=1 then fill(c.x+1,c.y,1,1,"1") end
        end
    end
    local function outfit(rows,tone)
        if tone=="red" then
            local out={}
            for i,row in ipairs(rows) do out[i]=row:gsub("[124]","e"):gsub("3","c") end
            return out
        elseif tone=="green" then
            local out={}
            for i,row in ipairs(rows) do out[i]=row:gsub("[124]","5"):gsub("3","d") end
            return out
        end
        return rows
    end
    local function textAt(t,f,b,x,words,foreground,background)
        if #words>w then words=words:sub(1,w) end
        x=clamp(x,1,w-#words+1)
        local e=x+#words
        return t:sub(1,x-1)..words..t:sub(e),f:sub(1,x-1)..foreground:rep(#words)..f:sub(e),
            b:sub(1,x-1)..background:rep(#words)..b:sub(e)
    end
    local spaces,fbase=string.rep(" ",w),string.rep("0",w)
    local spread={}
    for i=1,16 do local c=hex:sub(i,i);spread[c]=c:rep(sx) end
    local model={}
    if not illustrated then for j,row in ipairs(canvas) do
        local spans={}
        for i,v in ipairs(row) do spans[i]=spread[v] end
        model[j]=table.concat(spans):sub(1,w)
    end end
    if illustrated then
        model.native={}
        local function native(x,y,asset,flip)
            if solo then asset=forPreview(asset) end
            local xx=math.floor((x-cam)*(solo and 2 or 6))
            if xx+#asset[1]<0 or xx>=w*2 then return end
            local yy=math.floor((y-oy)*(solo and 3 or 6))
            local baseX,baseY=math.floor(xx/2)+1,math.floor(yy/3)+1
            for i,line in pairs(spriteCells(asset,flip,xx%2,yy%3)) do
                local row=baseY+i
                if row>=1 and row<=h then
                    local dst=model.native[row] or {}
                    model.native[row]=dst
                    for _,cell in ipairs(line) do
                        local column=baseX+cell[1]
                        if column>=1 and column<=w then dst[#dst+1]={column,cell[2],cell[3],cell[4]} end
                    end
                end
            end
        end
        for _,c in ipairs(s.coinsAt) do
            if not c.taken and c.kind~="block" then
                native(c.x-.22,c.y-.4,SPRITES.coin[math.floor(s.t*6+c.x)%4+1],false)
            end
        end
        for _,e in ipairs(s.bugs) do if e.alive then native(e.x,32.2,SPRITES.bug,e.d<0) end end
        local function heroArt(hero)
            local costume=SPRITES[hero.tone or "gold"] or SPRITES.gold
            native(hero.x-.23,hero.y-1,costume[math.floor(hero.x*1.1)%2+1],hero.face<0)
        end
        if s.other then heroArt(s.other) end
        if s.flash==0 or math.floor(s.flash*14)%2==0 then heroArt(s) end
    elseif not solo then
        local function fineSprite(x,y,rows,flip)
            local mx,my=(math.floor(x)-cam)*sx+1,(math.floor(y)-oy)*sy+1
            for j,row in ipairs(rows) do
                local yy=my+math.floor((j-1)*sy/2)
                if yy>=1 and yy<=h then
                    for i=1,#row do
                        local c=row:sub(flip and #row-i+1 or i,flip and #row-i+1 or i)
                        if c~="." then
                            local l=math.max(1,mx+math.floor((i-1)*sx/2))
                            local r=math.min(w,mx+math.floor(i*sx/2)-1)
                            if r>=l then model.fine[yy]=model.fine[yy] or {};model.fine[yy][#model.fine[yy]+1]={l,r,c} end
                        end
                    end
                end
            end
        end
        model.fine={}
        for _,e in ipairs(s.bugs) do if e.alive then fineSprite(e.x,32,bugFine,e.d<0) end end
        if s.other then fineSprite(s.other.x,s.other.y-1,outfit(heroFine,s.other.tone),s.other.face<0) end
        if s.flash==0 or math.floor(s.flash*14)%2==0 then fineSprite(s.x,s.y-1,outfit(heroFine,s.tone),s.face<0) end
    end
    local details=string.format("Coins %02d/%02d  Falls %02d",s.coins,s.total,s.deaths)
    local progress=math.floor(clamp(s.x/FINISH,0,1)*100)
    local hud=solo and string.format("%02d/%02d  Falls %02d   %d%%",s.coins,s.total,s.deaths,progress)
        or ("SKYLINE  EXPEDITION      "..region(s.x)[2].."     "..details.."     "..progress.."%")
    if s.tone then hud=(solo and (s.tone=="red" and "RED | " or "GREEN | ") or "CO-OP | ")..hud end
    local help=s.hint or "A/D Move  Space Jump  P Pause  Q Quit"
    local title=s.phase=="ready" and "S K Y L I N E   S P R I N T" or
        (s.phase=="won" and (s.tone and "YOU FINISHED TOGETHER!" or "LEVEL COMPLETE!") or "PAUSED")
    local subtitle=s.phase=="ready" and (solo and "ENTER: Start" or "ENTER on computer: Start") or
        (s.phase=="won" and (details.."  |  R: Restart") or "ENTER: Resume  |  R: Restart")
    if s.overlay then subtitle=s.overlay end
    local middle=math.floor(h/2)
    for y=1,h do
        local baseRow=math.floor((y-1)/sy)+1
        local t,f,b=spaces,fbase,model[baseRow]
        if illustrated then
            local artOffset,bt,bf,bb
            if solo then
                artOffset=clamp(math.floor((cam-zmid[1])/18+(smallWorldW-w)*.35),0,math.max(0,smallWorldW-w))
                bt,bf,bb=previewRow(idmid,y+oy)
                if #bt<w then
                    local n=w-#bt
                    bt,bf,bb=bt..bt:sub(-1):rep(n),bf..bf:sub(-1):rep(n),bb..bb:sub(-1):rep(n)
                end
            else
                artOffset=clamp(math.floor((cam-zmid[1])/6),0,ART_W-w)
                bt,bf,bb=artRow(idmid,y)
            end
            local ts,fs,bs={},{},{}
            local row=canvas[baseRow]
            for i,c in ipairs(row) do
                local left=(i-1)*sx+1
                if c=="." then
                    local a=left+artOffset
                    ts[i],fs[i],bs[i]=bt:sub(a,a+sx-1),bf:sub(a,a+sx-1),bb:sub(a,a+sx-1)
                else
                    local gx=i+cam
                    local seed=gx*13+y*7
                    local s0,fg="   ",textureTone[c] or c
                    if baseRow+oy>GROUND+3 then
                        -- Layered bands and small facets use the real 2x3 cell, not a speckled overlay.
                        local layer=(y+math.floor(gx/6)*3+math.floor(gx/19)*2)%13
                        if layer<2 then
                            s0=(string.char(131).." "..string.char(131))
                            fg=idmid==3 and "1" or (idmid==4 and "8" or "7")
                        elseif layer>=8 and layer<=10 and (gx+math.floor(y/5)*3)%9<=2 then
                            s0=string.char(133)..string.char(148).." "
                            fg=idmid==5 and "e" or (idmid==2 and "a" or "f")
                        elseif layer==7 and (gx*7+y)%17<=2 then
                            s0=" "..string.char(136).." "
                            fg=idmid==6 and "a" or (idmid==4 and "3" or "c")
                        end
                    end
                    local top=baseRow==1 or canvas[baseRow-1][i]=="."
                    local edge=(i==1 or row[i-1]==".") or row[i+1]=="."
                    if top and (solo or y%2==1) then
                        local shape=string.char(129+((seed%4)*2))
                        ts[i]=shape:rep(sx)
                        fs[i]=bb:sub(left+artOffset,left+artOffset+sx-1)
                    else
                        if edge then s0=" "..string.char(149).." "
                        elseif seed%18==0 then s0=" "..string.char(136).." "
                        elseif seed%21==0 then s0=string.char(133).."  " end
                        if solo then
                            local char=s0:match("[^ ]")
                            s0=char or " "
                        end
                        ts[i],fs[i]=s0,spread[fg]
                    end
                    bs[i]=spread[c]
                end
            end
            t,f,b=table.concat(ts):sub(1,w),table.concat(fs):sub(1,w),table.concat(bs):sub(1,w)
            t,f,b=compositeArt(t,f,b,model.native[y])
        end
        if model.fine and model.fine[y] then
            for _,p in ipairs(model.fine[y]) do
                local span=p[2]-p[1]+1
                b=b:sub(1,p[1]-1)..p[3]:rep(span)..b:sub(p[2]+1)
                t=t:sub(1,p[1]-1)..spaces:sub(1,span)..t:sub(p[2]+1)
            end
        end
        if y==1 or (not solo and y<=3) then
            t,f,b=spaces,fbase,string.rep("f",w)
            if y==(solo and 1 or 2) then t,f,b=textAt(t,f,b,2,hud,"4","f") end
        elseif solo and y==h then
            b=string.rep("f",w)
            local label=w<#help and "A/D  SPACE  P  Q" or help
            t,f,b=textAt(t,f,b,1,label,"3","f")
        elseif s.phase~="play" and y>=middle-2 and y<=middle+2 then
            local card=math.min(w,math.max(#title,#subtitle)+6)
            local x=math.floor((w-card)/2)+1
            t,f,b=textAt(t,f,b,x,spaces:sub(1,card),"0","f")
            if y==middle-1 then
                t,f,b=textAt(t,f,b,math.floor((w-#title)/2)+1,title,"4","f")
            elseif y==middle+1 then
                t,f,b=textAt(t,f,b,math.floor((w-#subtitle)/2)+1,subtitle,"3","f")
            end
        end
        d.row(y,t,f,b)
        if yieldRow and y%8==0 then yieldRow() end
    end
end

local GAME_FPS=20
local STEP=1/GAME_FPS
local function wallStride(low) return low and 4 or 1 end
local function wantsFrame(frame,low)
    return frame%wallStride(low)==0
end
local function wallMeter(low)
    local completed,sample=0,nil
    local function now()return os.epoch and os.epoch("utc")/1000 or os.clock() end
    local since=now()
    local goal=math.floor(GAME_FPS/wallStride(low))
    return {
        drawn=function()completed=completed+1 end,
        text=function()
            local at=now()
            if at-since>=1 then
                sample=string.format("%.0f",completed/(at-since))
                completed,since=0,at
            end
            return "Wall: "..(sample or "--").."/"..goal.." FPS | P Pause | Q Quit"
        end
    }
end

local PROTO="skyline.koop.expedition.v1"
local DRAW_EVENT="skyline_draw"
local YIELD_EVENT="skyline_render_yield"

local function radioId(v)
    local n=tonumber(v)
    if not n or n%1~=0 or n<0 or n>=2147483648 or n==os.getComputerID() then
        error("Specify the other player computer ID.",0)
    end
    return n
end
local function openRadio()
    if peripheral.getType("left")~="modem" or not peripheral.call("left","isWireless") then
        error("Co-op requires an Ender Modem on the left.",0)
    end
    local already=rednet.isOpen("left")
    if not already then rednet.open("left") end
    return function() if not already then rednet.close("left") end end
end

local function control(down)
    local l=down[keys.a] or down[keys.left]
    local r=down[keys.d] or down[keys.right]
    return (r and 1 or 0)-(l and 1 or 0)
end
local function jumpKey(k)return k==keys.space or k==keys.w or k==keys.up end

local function packPlayer(s)
    return {s.x,s.y,s.face,s.flash,s.deaths,s.at,s.phase=="won"}
end
local function snapshot(a,b,phase,connected)
    local e,coins={},{}
    for i,bug in ipairs(a.bugs) do e[i]={bug.x,bug.d,bug.alive} end
    for i,c in ipairs(a.coinsAt) do coins[i]=c.taken and "1" or "0" end
    return {kind="state",a=packPlayer(a),b=packPlayer(b),phase=phase,bugs=e,coins=table.concat(coins),
        time=a.t,joined=connected}
end

local function number(n,lo,hi) return type(n)=="number" and n>=lo and n<=hi end
local function validPlayer(p)
    return type(p)=="table" and number(p[1],0,WIDTH) and number(p[2],-80,55)
        and (p[3]==1 or p[3]==-1) and number(p[4],0,1)
        and number(p[5],0,1000000) and number(p[6],1,#checkpoints) and p[6]%1==0
        and type(p[7])=="boolean"
end
local function validState(w,model)
    if type(w)~="table" or w.kind~="state" or not validPlayer(w.a) or not validPlayer(w.b)
        or type(w.joined)~="boolean" or not number(w.time,0,10000000)
        or type(w.coins)~="string" or #w.coins~=#model.coinsAt or not w.coins:match("^[01]+$")
        or type(w.bugs)~="table" or #w.bugs~=#model.bugs
        or (w.phase~="ready" and w.phase~="play" and w.phase~="paused" and w.phase~="won") then return false end
    for _,e in ipairs(w.bugs) do
        if type(e)~="table" or not number(e[1],0,WIDTH) or (e[2]~=1 and e[2]~=-1)
            or type(e[3])~="boolean" then return false end
    end
    return true
end

local function view(model,data,green,wall)
    local me,other=data.a,data.b
    if green then me,other=data.b,data.a end
    model.x,model.y,model.face,model.flash,model.deaths,model.at=unpack(me,1,6)
    model.t,model.phase,model.tone=data.time,data.phase,green and "green" or "red"
    model.other={x=other[1],y=other[2],face=other[3],tone=green and "red" or "green"}
    -- Show both on the wall as long as they remain within the view.
    model.cameraX=wall and (math.min(me[1],other[1])+6) or nil
    model.coins=0
    for i,c in ipairs(model.coinsAt) do
        c.taken=data.coins:sub(i,i)=="1"
        if c.taken then model.coins=model.coins+1 end
    end
    for i,e in ipairs(model.bugs) do e.x,e.d,e.alive=unpack(data.bugs[i]) end
    model.overlay=nil
    if data.phase=="ready" then
        model.overlay=data.joined and "Enter on A: Start" or "Waiting for Green player"
    elseif data.phase=="paused" and not data.joined then
        model.overlay="Waiting for Green player"
    end
    model.hint=me[7] and data.phase~="won" and "Finished! Waiting for teammate." or nil
    return model
end

local function drawYield()
    os.queueEvent(YIELD_EVENT)
    os.pullEvent(YIELD_EVENT)
end
local function painter(display,model,take,low,meter)
    return function()
        while true do
            local s=take()
            if s then
                render(display,view(model,s,false,true),false,low,drawYield)
                meter.drawn()
            else os.pullEvent(DRAW_EVENT) end
        end
    end
end
local function redrawEvent()
    os.queueEvent(DRAW_EVENT)
end

local function networkHost(client,low)
    local closeRadio=openRadio()
    local audio=soundEngine()
    local cues={}
    local function emit(id)
        if #cues<16 then cues[#cues+1]=id end
    end
    local wall,preview,timer
    local ok,err=pcall(function()
        wall=openDisplay(false)
        preview=openDisplay(true)
        local a,b,phase
        local function reset()
            a,b=Game.new(),Game.new()
            b.x=8;b.coinsAt=a.coinsAt;b.bugs=a.bugs
            a.phase,b.phase,phase="play","play","ready"
        end
        reset()
        local previewModel,wallModel=Game.new(),Game.new()
        local seen,moveB,jumps=-100,0,nil
        local peer,wasConnected,wanted,frame=false,false,true,0
        local latest=snapshot(a,b,phase,false)
        local pending=latest
        local meter=wallMeter(low)
        local down={}
        local function update()
            while true do
                local event,id,msg,protocol=os.pullEvent()
                if event=="rednet_message" and id==client and protocol==PROTO and type(msg)=="table"
                    and msg.kind=="input" and (msg.move==-1 or msg.move==0 or msg.move==1)
                    and number(msg.jump,0,1000000) and msg.jump%1==0
                    and type(msg.session)=="number" and number(msg.session,0,1e15) then
                    if frame-seen>18 or peer~=msg.session then
                        peer,jumps=msg.session,0
                    end
                    seen,moveB=frame,msg.move
                    if msg.jump>jumps then
                        if phase=="play" then b.jump=0.15 end
                        jumps=msg.jump
                    end
                elseif event=="key" then
                    local repeatKey=msg
                    if id==keys.q then return end
                    down[id]=true
                    if not repeatKey then
                        if id==keys.m then audio.toggle()
                        elseif id==keys.r then reset();wanted=true;emit("reset")
                        elseif id==keys.enter then
                            if phase=="won" then reset() end
                            if frame-seen<=18 and phase~="play" then
                                emit(phase=="paused" and "resume" or "start")
                                phase="play";wanted=true
                            end
                        elseif id==keys.p and phase=="play" then phase="paused";wanted=true;emit("pause")
                        elseif jumpKey(id) and phase=="play" then a.jump=0.15 end
                    end
                elseif event=="key_up" then down[id]=nil
                elseif event=="peripheral_detach" then
                    if id=="left" then error("Left Ender Modem disconnected.",0) end
                    for _,q in ipairs(wall.targets) do if q.name==id then error("Monitor disconnected: "..id,0) end end
                elseif event=="timer" and id==timer then
                    timer=os.startTimer(STEP)
                    frame=frame+1
                    local connected=frame-seen<=18
                    if connected~=wasConnected then wanted=true;wasConnected=connected end
                    if not connected and phase=="play" then phase="paused";emit("pause") end
                    if phase=="play" then
                        local moveA,green=control(down),moveB
                        if (a.x-b.x)*moveA>=42 then moveA=0 end
                        if (b.x-a.x)*green>=42 then green=0 end
                        local redActive=a.phase=="play"
                        Game.tick(a,STEP,moveA,false,emit)
                        Game.tick(b,STEP,green,redActive,emit)
                        if a.phase=="won" and b.phase=="won" then phase="won";wanted=true;emit("win") end
                    end
                    if wanted or phase=="play" or frame%5==0 or #cues>0 then
                        latest=snapshot(a,b,phase,connected)
                        if #cues>0 then
                            local batch,used={},{}
                            for _,id in ipairs(cues) do
                                if not used[id] then
                                    batch[#batch+1]=id;used[id]=true;audio.add(id)
                                end
                            end
                            latest.fx,latest.fxFrame,latest.fxWired=batch,frame,audio.wired()
                            cues={}
                        end
                        if connected then rednet.send(client,latest,PROTO) end
                        if wanted or phase=="play" then
                            local now=view(previewModel,latest,false,false)
                            now.hint=now.hint or meter.text()
                            render(preview,now,true,false)
                        end
                        if wanted or (phase=="play" and wantsFrame(frame,low)) then
                            local wake=pending==nil
                            pending=latest
                            if wake then redrawEvent() end
                        end
                        wanted=false
                    end
                end
            end
        end
        timer=os.startTimer(STEP)
        render(preview,view(previewModel,latest,false,false),true,false)
        parallel.waitForAny(update,painter(wall,wallModel,function()
            local s=pending;pending=nil;return s
        end,low,meter),audio.worker)
    end)
    if timer then os.cancelTimer(timer) end
    if preview then preview.restore() end
    if wall then wall.restore() end
    closeRadio()
    if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
end

local function networkClient(host)
    local closeRadio=openRadio()
    local audio=soundEngine()
    local preview,timer
    local ok,err=pcall(function()
        preview=openDisplay(true)
        local model=Game.new()
        model.tone,model.overlay="green","Connecting to computer A ..."
        local down={}
        local session=os.epoch and os.epoch("utc") or math.random(10000000,99999999)
        local jumps,quiet,last,frame=0,0,nil,0
        local function send()
            rednet.send(host,{kind="input",move=control(down),jump=jumps,session=session},PROTO)
        end
        send()
        timer=os.startTimer(STEP)
        render(preview,model,true,false)
        local lastFx=0
        local function receive()
        while true do
            local e,a,b,c=os.pullEvent()
            if e=="key" then
                if a==keys.q then break end
                if a==keys.m and not b then audio.toggle() end
                down[a]=true
                if not b and jumpKey(a) then jumps=(jumps+1)%1000000 end
                send()
            elseif e=="key_up" then
                down[a]=nil;send()
            elseif e=="rednet_message" and a==host and c==PROTO and validState(b,model) then
                last,quiet=b,0
                if type(b.fx)=="table" and number(b.fxFrame,1,1e12) and b.fxFrame>lastFx then
                    lastFx=b.fxFrame
                    for i=1,16 do
                        if type(b.fx[i])=="string" then audio.add(b.fx[i],b.fxWired) end
                    end
                end
                render(preview,view(model,last,true,false),true,false)
            elseif e=="timer" and a==timer then
                timer=os.startTimer(STEP)
                frame=frame+1
                quiet=quiet+1
                if frame%3==0 then send() end
                if quiet==26 then
                    lastFx=0
                    model.phase,model.overlay="ready","Computer A unavailable"
                    render(preview,model,true,false)
                end
            elseif e=="peripheral_detach" and a=="left" then error("Left Ender Modem disconnected.",0) end
        end
        end
        parallel.waitForAny(receive,audio.worker)
    end)
    if timer then os.cancelTimer(timer) end
    if preview then preview.restore() end
    closeRadio()
    if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
end

local function play(solo,low,wallOnly)
    local audio=soundEngine()
    local d=openDisplay(solo)
    local preview
    if not solo and not wallOnly then
        local ok,screen=pcall(openDisplay,true)
        if ok then preview=screen
        else d.restore();error(screen,0) end
    end
    local s=Game.new()
    local down={}
    local timer,frame
    local pending
    local meter=not solo and wallMeter(low) or nil
    local function stageWall()
        local copy={}
        for k,v in pairs(s) do if type(v)~="table" then copy[k]=v end end
        for _,k in ipairs({"coinsAt","bugs"}) do
            copy[k]={}
            for i,obj in ipairs(s[k]) do
                local item={}
                for j,v in pairs(obj) do item[j]=v end
                copy[k][i]=item
            end
        end
        local wake=pending==nil
        pending=copy
        if wake then redrawEvent() end
    end
    local function renderWall()
        while true do
            if pending then
                local state=pending
                pending=nil
                render(d,state,false,low,drawYield)
                meter.drawn()
            else os.pullEvent(DRAW_EVENT) end
        end
    end
    local termState={bg=term.getBackgroundColor(),fg=term.getTextColor()}
    local function run()
        if not solo and not preview then
            term.setBackgroundColor(colors.black);term.setTextColor(colors.white)
            term.clear();term.setCursorPos(1,1)
            print("SKYLINE SPRINT | View on monitor wall")
            print("Enter: Start / Resume")
            print("A/D or arrows: move")
            print("Space / W: jump")
            print("P: Pause   R: Restart   Q: Quit")
            print("Keep the computer screen open to play.")
        end
        if preview then render(preview,s,true,false) end
        if solo then render(d,s,true,false) else stageWall() end
        local dirty=false
        frame=0
        timer=os.startTimer(STEP)
        while true do
            local event,a,b=os.pullEvent()
            if event=="key" then
                if a==keys.q then break end
                down[a]=true
                if not b then
                    if a==keys.m then audio.toggle()
                    elseif a==keys.enter then
                        if s.phase=="ready" or s.phase=="paused" then
                            audio.add(s.phase=="paused" and "resume" or "start");s.phase="play"
                        elseif s.phase=="won" then s=Game.new();s.phase="play";audio.add("start") end
                        dirty=true
                    elseif a==keys.p then
                        if s.phase=="play" then s.phase="paused";audio.add("pause")
                        elseif s.phase=="paused" then s.phase="play";audio.add("resume") end
                        dirty=true
                    elseif a==keys.r then
                        s=Game.new();s.phase="play";dirty=true;audio.add("reset")
                    elseif a==keys.space or a==keys.w or a==keys.up then
                        if s.phase=="ready" then s.phase="play";dirty=true;audio.add("start") end
                        s.jump=0.13
                    end
                end
            elseif event=="key_up" then down[a]=nil
            elseif event=="timer" and a==timer then
                timer=os.startTimer(STEP)
                local l=down[keys.a] or down[keys.left]
                local r=down[keys.d] or down[keys.right]
                local before=s.phase
                Game.tick(s,STEP,(r and 1 or 0)-(l and 1 or 0),false,function(id)
                    audio.add(id=="finish" and "win" or id)
                end)
                frame=frame+1
                local changed=dirty or before~=s.phase
                if preview and (changed or s.phase=="play") then
                    s.hint=meter.text()
                    render(preview,s,true,false)
                end
                if changed or (s.phase=="play" and wantsFrame(frame,low)) then
                    if solo then render(d,s,true,false) else stageWall() end
                end
                dirty=false
            elseif event=="peripheral_detach" and not solo then
                for _,q in ipairs(d.targets) do if q.name==a then error("A monitor was disconnected: "..a,0) end end
            elseif event=="term_resize" and (solo or preview) then
                error("Screen size changed. Restart the game.",0)
            end
        end
    end
    local ok,err
    if solo then ok,err=pcall(parallel.waitForAny,run,audio.worker)
    else ok,err=pcall(parallel.waitForAny,run,renderWall,audio.worker) end
    if timer then os.cancelTimer(timer) end
    d.restore()
    if preview then preview.restore() end
    if not solo and not preview then
        term.setBackgroundColor(termState.bg);term.setTextColor(termState.fg)
    end
    if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
end

local ok,why=pcall(function()
    if args[1]=="sound" then soundCommand(args[2],args[3])
    elseif args[1]=="version" then print("Skyline Expedition | Full graphics + all speakers")
    elseif args[1]=="host" then networkHost(radioId(args[2]),args[3]=="low")
    elseif args[1]=="join" then networkClient(radioId(args[2]))
    elseif args[1]=="solo" or args[1]=="terminal" then
        local wall=settings.get(WALL_SETTING)
        local wallConfigured=type(wall)=="table" and #wall==COLS*ROWS
        local terminalOnly=args[1]=="terminal" or not wallConfigured
        play(terminalOnly,args[2]=="low",false)
    elseif not args[1] or args[1]=="low" or args[1]=="wall" then
        play(false,args[1]=="low",args[1]=="wall")
    else
        print("arcade.lua skyline | solo [low] | terminal | low | wall | sound | version")
        print("arcade.lua skyline host ID-OF-B [low]")
        print("arcade.lua skyline join ID-OF-A")
    end
end)
if not ok then error(why,0) end

end
local function playKart(...)
local args={...}
local WALL_SETTING="tape_video.wall48"
local PW,PH,COLS,ROWS=32,16,8,6
local palette={0xfff0ce,0xff884f,0xf38aca,0x71ebf1,0xffd24b,0x63ed82,0xffb7d4,0x393e47,
    0x7d91a0,0x287a87,0x7450a4,0x272c63,0x802f61,0x264f54,0xff424f,0x121624}
local unpack=table.unpack or unpack
local function openDisplay(solo)
    local targets={}
    local w,h=PW*COLS,PH*ROWS
    if solo then
        local m=term.current()
        w,h=m.getSize()
        if w<26 or h<15 or not m.isColor() then error("An Advanced Computer with at least 26x15 text cells is required.",0) end
        targets[1]={m=m,w=w,h=h}
    else
        local names=settings.get(WALL_SETTING)
        if type(names)~="table" or #names~=COLS*ROWS then
            error("Run tape_video wallsetup on A first, or select Computer screen only.",0)
        end
        local used={}
        for i,name in ipairs(names) do
            local ok=type(name)=="string" and not used[name] and peripheral.getType(name)=="monitor"
            local m=ok and peripheral.wrap(name)
            if not m or not m.isColor() or not m.blit or not m.getPaletteColor then
                error("Monitor #"..i.." missing or not an available Advanced Monitor.",0)
            end
            targets[i]={m=m,name=name}
            used[name]=true
        end
    end
    local d={w=w,h=h,targets=targets,last={}}
    function d.restore()
        for _,q in ipairs(targets) do
            if q.old then pcall(function()
                for i=1,16 do q.m.setPaletteColor(2^(i-1),unpack(q.old.palette[i])) end
                if q.old.scale then q.m.setTextScale(q.old.scale) end
                q.m.setBackgroundColor(q.old.bg);q.m.setTextColor(q.old.fg)
                q.m.clear();q.m.setCursorPos(1,1)
                if q.m.setCursorBlink and q.old.blink then q.m.setCursorBlink(true) end
            end) end
        end
    end
    local ok,err=pcall(function()
        for i,q in ipairs(targets) do
            local m=q.m
            local old={bg=m.getBackgroundColor(),fg=m.getTextColor(),
                scale=not solo and m.getTextScale() or nil,palette={},
                blink=m.getCursorBlink and m.getCursorBlink()}
            for j=1,16 do old.palette[j]={m.getPaletteColor(2^(j-1))} end
            q.old=old
            if not solo then
                m.setTextScale(2.5)
                local ww,hh=m.getSize()
                if ww<PW or hh<PH then error("Monitor #"..i.." is too small.",0) end
                q.extra=ww==PW+1
                q.x=math.floor((ww-PW)/2);q.y=math.floor((hh-PH)/2)
            else q.x,q.y=0,0 end
            for j=1,16 do m.setPaletteColor(2^(j-1),palette[j]) end
            m.setBackgroundColor(colors.black);m.clear()
            if m.setCursorBlink then m.setCursorBlink(false) end
        end
    end)
    if not ok then d.restore();error(err,0) end

    local function drawRow(q,id,y,t,f,b)
        local k=id*128+y
        local row=d.last[k]
        if row and row[1]==t and row[2]==f and row[3]==b then return end
        q.m.setCursorPos(1+q.x,y+q.y)
        if q.extra then t,f,b=t..t:sub(-1),f..f:sub(-1),b..b:sub(-1) end
        q.m.blit(t,f,b)
        if q.extra then t,f,b=t:sub(1,-2),f:sub(1,-2),b:sub(1,-2) end
        d.last[k]={t,f,b}
    end
    function d.row(y,t,f,b)
        if solo then drawRow(targets[1],1,y,t,f,b);return end
        local r=math.floor((y-1)/PH)
        for c=0,COLS-1 do
            local id=r*COLS+c+1
            local a,z=c*PW+1,(c+1)*PW
            drawRow(targets[id],id,(y-1)%PH+1,t:sub(a,z),f:sub(a,z),b:sub(a,z))
        end
    end
    return d
end


local SFX={
    tick={{0,"hat",.25,12}},go={{0,"pling",.49,12},{2,"pling",.46,19},{4,"bell",.46,24}},
    boost={{0,"bass",.34,7},{2,"pling",.34,18}},box={{0,"chime",.40,13},{2,"bell",.38,21}},
    fire={{0,"snare",.47,11},{1,"pling",.32,15}},trap={{0,"basedrum",.37,14}},wall={{0,"hat",.32,7},{2,"basedrum",.25,17}},
    hit={{0,"snare",.53,7},{2,"bass",.38,5}},lap={{0,"bell",.40,14},{3,"bell",.42,19}},
    finish={{0,"pling",.50,13},{2,"pling",.48,17},{4,"pling",.46,20},{7,"bell",.46,24}},
}
local priority={tick=2,go=8,boost=3,box=4,fire=5,trap=4,wall=4,hit=7,lap=6,finish=9}
local SOUND_WAKE="neonpass_sfx_wake"
local SOUND_LEVEL="skyline.sound.level"
local SOUND_DEVICE="skyline.sound.speaker"
local function speaker(name)
    if name and peripheral.getType(name)=="speaker" then
        local device=peripheral.wrap(name)
        if device and type(device.playNote)=="function" then return device,name end
    end
end
local speakerSides={"right","top","back","bottom","left","front"}
local localSpeaker={}
for _,side in ipairs(speakerSides) do localSpeaker[side]=true end
local function findSpeakers()
    local found,seen={},{}
    local function add(name)
        if seen[name] then return end
        seen[name]=true
        local device=speaker(name)
        if device then
            found[#found+1]={name=name,device=device}
        end
    end
    local name=settings.get(SOUND_DEVICE)
    if name and name~="auto" and name~="all" then add(name);return found end
    for _,side in ipairs(speakerSides) do add(side) end
    for _,id in ipairs(peripheral.getNames()) do add(id) end
    return found
end
local function soundEngine()
    local api={}
    local devices=findSpeakers()
    local level=(settings.get(SOUND_LEVEL) or "on")
    local muted=false
    local clock,serial=0,0
    local queue={}
    function api.toggle() muted=not muted;queue={} end
    function api.wired()
        local shared={}
        if not muted and level~="off" then
            for _,out in ipairs(devices) do
                if not localSpeaker[out.name] then shared[out.name]=true end
            end
        end
        return shared
    end
    function api.add(id,skip)
        local phrase=SFX[id]
        if not phrase or #devices==0 or muted or level=="off" then return end
        if type(skip)=="table" then
            local available=false
            for _,out in ipairs(devices) do
                if localSpeaker[out.name] or skip[out.name]~=true then available=true;break end
            end
            if not available then return end
        else skip=nil end
        local fire=#queue==0
        for _,n in ipairs(phrase) do
            if #queue<48 then
                serial=serial+1
                queue[#queue+1]={at=clock+n[1],instrument=n[2],vol=n[3],pitch=n[4],
                    priority=priority[id] or (id:sub(1,4)=="zone" and 3 or 1),serial=serial,skip=skip}
            end
        end
        if fire then os.queueEvent(SOUND_WAKE) end
    end
    function api.worker()
        local timer
        while true do
            local event,id=os.pullEvent()
            if (event==SOUND_WAKE and not timer) or (event=="timer" and id==timer) then
                timer=nil
                if event=="timer" then clock=clock+1 end
                local best
                for i=#queue,1,-1 do
                    local n=queue[i]
                    if n.at<=clock then
                        if not best or n.priority>best.priority or
                            (n.priority==best.priority and n.serial<best.serial) then best=n end
                        table.remove(queue,i)
                    end
                end
                if best then
                    local vol=best.vol*(level=="quiet" and .45 or 1)
                    local refresh,attempted=false,0
                    for _,out in ipairs(devices) do
                        if muted then break end
                        if localSpeaker[out.name] or not best.skip or best.skip[out.name]~=true then
                            local ok=pcall(out.device.playNote,best.instrument,vol,best.pitch)
                            if not ok then refresh=true end
                            attempted=attempted+1
                            if attempted%24==0 then
                                -- Let game and network events run during very large fan-outs.
                                os.queueEvent("neonpass_sfx_continue")
                                repeat
                                    local e=os.pullEvent()
                                    if e=="peripheral" or e=="peripheral_detach" then refresh=true end
                                until e=="neonpass_sfx_continue"
                            end
                        end
                    end
                    if refresh then devices=findSpeakers() end
                end
                if #queue>0 then timer=os.startTimer(.05) end
            elseif event=="peripheral" or event=="peripheral_detach" then devices=findSpeakers() end
        end
    end
    return api
end

local N,LAPS=8,3
local DT=.05
local LANES={-.66,0,.66}
local COLORS={"e","5","3","4","2","1","a","8"}
local PICK={"BOOST","ORB","TRAP"}
local COURSES={
    {name="NEONPASS",len=1500,amp={.86,.52,.33},freq={3,5,7},pad={174,418,594,820,1035,1280},
        box={98,360,560,772,951,1208,1420},props=42},
    {name="FROST RIDGE",len=1680,amp={1.16,.52,.40},freq={2,5,9},pad={140,454,748,952,1339,1547},
        box={72,383,616,869,1121,1460,1610},props=36},
    {name="NIGHT HARBOR",len=1350,amp={.52,.88,.57},freq={2,4,8},pad={212,392,606,862,1070,1230},
        box={88,303,497,715,946,1122,1305},props=49},
}
-- Sections of wall on left and right, in the same track coordinates as the physics.
local WALL_X=1.13
local WALL_CLEARANCE=1.025
local BARRIERS={
    {left={{21,248},{427,630},{719,895},{1112,1315}},
     right={{49,218},{283,490},{687,866},{934,1214},{1360,1482}},
     height=.46,ink={"b","7","c","a","3","0"}, seam="f",post="2"},
    {left={{18,220},{338,545},{650,955},{1210,1565}},
     right={{12,162},{244,559},{702,910},{1145,1364},{1425,1655}},
     height=.51,ink={"d","9","8","3","0","0"}, seam="9",post="0"},
    {left={{17,278},{388,558},{663,918},{1012,1269}},
     right={{50,175},{217,382},{475,672},{690,961},{1102,1332}},
     height=.42,ink={"f","7","8","7","4","0"}, seam="f",post="1"},
}
local function wallAt(course,z,side)
    local spec=BARRIERS[course]
    z=z%COURSES[course].len
    for _,w in ipairs(side<0 and spec.left or spec.right) do
        if z>=w[1] and z<w[2] then return true end
    end
    return false
end
local function clamp(v,lo,hi) return math.max(lo,math.min(hi,v)) end
-- Curvature profiles use real straight sections and progressive turn entry/exit.
local function layRoad(c,index)
    local patterns={
        {{.16,0},{.17,1.05},{.13,0},{.11,-.68},{.15,0},{.16,1.20},{.12,0}},
        {{.13,0},{.21,-.95},{.12,0},{.15,1.05},{.12,0},{.18,-1.25},{.09,0}},
        {{.21,0},{.14,.86},{.12,0},{.17,.92},{.13,0},{.14,-1.2},{.09,0}},
        {{.11,0},{.16,-1.2},{.16,0},{.13,-.82},{.13,0},{.21,1.24},{.10,0}},
        {{.17,0},{.16,1.14},{.10,0},{.19,-1.38},{.10,0},{.17,.94},{.11,0}},
    }
    local pattern=patterns[(index-1)%#patterns+1]
    local league=math.floor((index-1)/5)
    local flip=league%2==1 and -1 or 1
    local strength=1+league*.12
    local sum=0
    local segments={}
    for j,k in ipairs(pattern) do
        -- Small variation in segment durations between leagues; normalize the lap.
        local duration=k[1]*(1+((index*13+j*7)%7-3)*.035)
        segments[j]={a=sum,b=sum+duration,bend=k[2]*flip*strength}
        sum=sum+duration
    end
    for _,q in ipairs(segments) do
        q.a=q.a/sum;q.b=q.b/sum
        if q.bend~=0 then
            local at=(q.a*c.len-16)%c.len
            c.scenery[#c.scenery+1]={dist=at,x=q.bend>0 and -1.42 or 1.42,kind=q.bend>0 and 4 or 5}
        end
    end
    for j=0,math.floor(c.len/120)-1 do
        local z=(30+j*120)%c.len
        c.scenery[#c.scenery+1]={dist=z,x=1.48,kind=6}
        c.scenery[#c.scenery+1]={dist=(z+60)%c.len,x=-1.42,kind=6}
    end
    for j=0,math.floor(c.len/57)-1 do
        local z=(17+j*57)%c.len
        c.scenery[#c.scenery+1]={dist=z,x=j%2==0 and 1.30 or -1.30,kind=7}
    end
    for j=0,255 do
        local pos=j/256;local value=0
        for _,q in ipairs(segments) do
            if pos>=q.a and pos<q.b then
                local t=(pos-q.a)/(q.b-q.a)
                local fade=math.min(1,t/.21,(1-t)/.21)
                fade=math.max(0,fade);fade=fade*fade*(3-2*fade)
                value=q.bend*fade;break
            end
        end
        c.curve[j]=value
    end
end

for i,c in ipairs(COURSES) do
    c.boxes,c.pads,c.scenery,c.curve={},{},{},{}
    for a,z in ipairs(c.box) do
        for j,lane in ipairs(LANES) do
            c.boxes[#c.boxes+1]={dist=z,x=lane}
        end
    end
    for a,z in ipairs(c.pad) do
        c.pads[#c.pads+1]={dist=z,x=(a+i)%2==0 and .56 or -.56}
    end
    for k=0,c.props-1 do
        local z=(20+k*c.len/c.props+(k*43%17))%c.len
        local sign=k%2==0 and 1 or -1
        c.scenery[#c.scenery+1]={dist=z,x=sign*(1.34+(k*13%9)*.082),kind=1+k%3}
        if k%4==0 then c.scenery[#c.scenery+1]={dist=(z+1)%c.len,x=-sign*1.35,kind=2} end
    end
    layRoad(c,i)
end
local function road(c,z)
    local f=(z%c.len)*256/c.len
    local i=math.floor(f);local a=c.curve[i]
    return a+(c.curve[(i+1)%256]-a)*(f-i)
end
local function gap(c,a,b) return (a-b+c.len/2)%c.len-c.len/2 end
local function fresh(players,seed,course)
    local s={players=players,people={},objects={},box={},state="grid",clock=0,seed=seed or 73481,finished=0,fx={},joined=players==1,course=course or 1}
    for i=1,N do s.people[i]={i=i,p=8-math.floor((i-1)/2)*7,x=(i%2==0 and 1 or -1)*.49,v=0,hit=0,
        boost=0,drift=0,slide=0,lock=0,flash=0,item=0,ai=0,finish=0} end
    return s
end
local function rnd(s)
    s.seed=(s.seed*48271)%2147483647
    return s.seed/2147483647
end
local function cue(s,k) s.fx[k]=true end
local function use(s,p)
    if p.item==0 or p.hit>0 or p.finish>0 then return end
    local k=p.item;p.item=0
    if k==1 then p.boost=1.65;cue(s,"boost")
    elseif k==2 then
        s.objects[#s.objects+1]={k=2,p=p.p+6,x=p.x,own=p.i,v=math.max(p.v+45,114),life=3.0}
        cue(s,"fire")
    else
        s.objects[#s.objects+1]={k=3,p=p.p-5,x=p.x,own=p.i,v=0,life=12}
        cue(s,"trap")
    end
end
local function ai(s,p,dt)
    local c=COURSES[s.course];local D=c.len
    local target=math.sin(s.clock*.72+p.i*2.39)*.58
    local nearest=36
    for i,g in ipairs(c.boxes) do
        local d=(g.dist-p.p)%D
        if d<nearest and d>0 and (s.box[i] or 0)<=s.clock and p.item==0 then
            nearest,target=d,g.x
        end
    end
    for _,other in ipairs(s.people) do
        local d=other.p-p.p
        if other~=p and d>0 and d<10 and math.abs(other.x-target)<.27 then
            target=clamp(target+(p.x<=other.x and -.33 or .33),-.83,.83)
        end
    end
    p.ai=p.ai-dt
    local fire=false
    if p.ai<=0 then
        p.ai=.55+rnd(s)*.65
        if p.item==1 then fire=true
        elseif p.item==2 then
            for _,other in ipairs(s.people) do
                local d=gap(c,other.p,p.p)
                if d>5 and d<100 and math.abs(other.x-p.x)<.36 then fire=true end
            end
        elseif p.item==3 then fire=rnd(s)>.32 end
    end
    return {steer=clamp((target-p.x)*2.1,-1,1),gas=true,drift=math.abs(road(c,p.p))>1 and math.abs(target-p.x)>.32,fire=fire}
end
local function hit(s,p)
    p.hit=.68;p.lock=1.5;p.v=p.v*.34;p.boost=0;p.flash=.8;cue(s,"hit")
end
local function step(s,a,b,dt)
    local track=COURSES[s.course];local D=track.len
    if s.state=="countdown" then
        local old=math.ceil(s.count)
        s.count=s.count-dt
        if s.count<=.00001 then s.state="play";cue(s,"go")
        elseif math.ceil(s.count)<old then cue(s,"tick") end
        return
    elseif s.state~="play" then return end
    s.clock=s.clock+dt
    for i,p in ipairs(s.people) do
        if p.finish==0 then
            local c
            if i==1 then c=a elseif i==2 and s.players==2 then c=b else c=ai(s,p,dt) end
            local old=p.p
            p.lock=math.max(0,p.lock-dt);p.hit=math.max(0,p.hit-dt);p.boost=math.max(0,p.boost-dt);p.flash=math.max(0,p.flash-dt)
            if c.fire then use(s,p) end
            local steering=c.steer or 0
            local isDrift=c.drift and math.abs(steering)>.16 and p.v>31 and p.hit<=0
            if isDrift then p.drift=math.min(1.7,p.drift+dt)
            elseif p.drift>0 then
                if p.drift>=.58 and p.hit<=0 then p.boost=math.max(p.boost,p.drift*.52);cue(s,"boost") end
                p.drift=0
            end
            local speed= (i>s.players and (65+(i%4)*2.1) or 77)
            if p.boost>0 then speed=speed+34 end
            if math.abs(p.x)>1 then speed=speed*.62 end
            if p.hit>0 then speed=speed*.42 end
            if c.brake then p.v=math.max(0,p.v-80*dt)
            elseif c.gas and p.v<speed then p.v=math.min(speed,p.v+dt*(p.boost>0 and 59 or 33))
            elseif not c.gas or p.v>speed then p.v=math.max(0,p.v-dt*(c.gas and 36 or 20)) end
            local move=(steering*(isDrift and 1.78 or 1.19)-road(track,p.p)*.29)*(p.v/77)
            if p.hit>0 then move=math.sin(p.hit*22)*.62 end
            p.slide=p.slide+(move-p.slide)*.26
            p.x=clamp(p.x+p.slide*dt,-1.34,1.34)
            p.p=p.p+p.v*dt
            p.wallSound=math.max(0,(p.wallSound or 0)-dt)
            if math.abs(p.x)>WALL_CLEARANCE then
                local side=p.x<0 and -1 or 1
                if wallAt(s.course,p.p,side) then
                    p.x=side*WALL_CLEARANCE
                    if p.slide*side>.04 then
                        p.slide=-side*.22;p.v=p.v*.79;p.boost=0;p.drift=0
                        if p.wallSound==0 then p.wallSound=.5;cue(s,"wall") end
                    end
                end
            end
            for j,g in ipairs(track.boxes) do
                local ahead=(g.dist-old)%D
                if ahead<=p.p-old and math.abs(p.x-g.x)<.30 and p.item==0 and (s.box[j] or 0)<=s.clock then
                    p.item=1+math.floor(rnd(s)*3);s.box[j]=s.clock+4.4;cue(s,"box")
                end
            end
            for _,g in ipairs(track.pads) do
                if (g.dist-old)%D<=p.p-old and math.abs(p.x-g.x)<.34 then p.boost=math.max(p.boost,.75);cue(s,"boost") end
            end
            if math.floor(p.p/D)>math.floor(math.max(0,old)/D) and p.p<D*LAPS then
                if i<=s.players then cue(s,"lap") end
            end
            if p.p>=D*LAPS then
                s.finished=s.finished+1;p.finish=s.finished;p.p=D*LAPS;p.v=0
                if i<=s.players then cue(s,"finish") end
            end
        end
    end
    for j=#s.objects,1,-1 do
        local o=s.objects[j];o.life=o.life-dt
        local prev=o.p
        o.p=o.p+o.v*dt
        local collided=false
        if o.life>0 then
            for _,p in ipairs(s.people) do
                if p.i~=o.own and p.lock<=0 and p.finish==0 and math.abs(p.x-o.x)<.25
                    and (o.k==3 and math.abs(gap(track,p.p,o.p))<4 or o.k==2 and gap(track,p.p,prev)>=-1.6 and gap(track,p.p,o.p)<=2.9) then
                    hit(s,p);collided=true;break
                end
            end
        end
        if collided or o.life<=0 then table.remove(s.objects,j) end
    end
    if s.people[1].finish>0 and (s.players==1 or s.people[2].finish>0) then s.state="won" end
end
local function pack(s,seq)
    local p,ob,ready={},{},{}
    for i,o in ipairs(s.people) do p[i]={o.p,o.x,o.v,o.item,o.finish,o.hit>0,o.boost>0,o.drift>.57} end
    for i,o in ipairs(s.objects) do ob[i]={o.k,o.p,o.x} end
    for i=1,#COURSES[s.course].boxes do ready[i]=(s.box[i] or 0)<=s.clock and "1" or "0" end
    return {course=s.course,p=p,ob=ob,ready=table.concat(ready),state=s.state,count=s.count or 0,clock=s.clock,fx=next(s.fx) and s.fx or nil,seq=seq,joined=s.joined}
end
local function finite(n,min,max) return type(n)=="number" and n>=min and n<=max end
local function valid(s)
    if type(s)~="table" or not finite(s.course,1,#COURSES) or s.course%1~=0 or type(s.p)~="table" or #s.p~=N or type(s.ob)~="table" or #s.ob>150
        or type(s.ready)~="string" or #s.ready~=#COURSES[s.course].boxes or not finite(s.count,-1,5) or not finite(s.clock,0,1e9)
        or not finite(s.seq,0,1e12) or type(s.joined)~="boolean"
        or not ({grid=true,play=true,countdown=true,paused=true,won=true})[s.state] then return false end
    local D=COURSES[s.course].len
    for _,p in ipairs(s.p) do
        if type(p)~="table" or not finite(p[1],-40,D*LAPS+1) or not finite(p[2],-2,2)
            or not finite(p[3],0,160) or not finite(p[4],0,3) or p[4]%1~=0 or not finite(p[5],0,N) then return false end
    end
    for _,o in ipairs(s.ob) do
        if type(o)~="table" or (o[1]~=2 and o[1]~=3) or not finite(o[2],-50,D*LAPS+1000) or not finite(o[3],-2,2) then return false end
    end
    return true
end
-- Each text cell represents two columns by three rows of actual subpixels.
local KART={
    "......................ffffff......................",
    "....................fffCCCCfff....................",
    "...................ffCHHHHCCCff...................",
    "..................ffCHHHHHHCCCff..................",
    "..................ffHHHHHHHHCCff..................",
    ".................ffCCHHHHHHCCCCff.................",
    ".................ffCCCHHHHCCCCCff.................",
    ".................fbbbbbbbbbbbbbff.................",
    "................ffbb33333333bbbfff................",
    "................ffbbbbbbbbbb33bbff................",
    "...............SffbbbbbbbbbbbbbbffS...............",
    "............SSSfffffbbbbbbbbbbfffffSSS............",
    "........SSSSSSSffffffbbbbbbbbffffffSSSSSSS........",
    ".....fffSSSCCCCCffffffffffffffffffCCCSSSSSfff.....",
    "....fffSSSCCCCCCCfCCCCCCCCCCCCCCfCCCCCCCSSSfff....",
    "....fffSSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSfff....",
    "...ffffSSCCHHHHCCCCCCCCCCCCCCCCCCCCHHHHHCCSffff...",
    "..ffff8SCCHHHCCCCCCCCCCCCCCCCCCCCCCCCCHHHCS8ffff..",
    "..ff7fSCHHHHCCCHHHHHHHHHHHHHHHHHHHHCCCCHHHCSf7ff..",
    "..ff7fCHHHCCCCCHHHHHHHHHHHHHHHHHHHHCCCCCHHHCf7ff..",
    "..ff7fSCHCCCCCfCCCCCCCCCCCCCCCCCCCCfCCCCCHCSf7ff..",
    "..ff7fSSCCCffffffCCCCCCCCCCCCCCCCffffffCCCSSf7ff..",
    "..ff7fSSfffHHHHfffCCCCCCCCCCCCCCfffHHHHfffSSf7ff..",
    "..ff7f8SfffSSSSffffffffffffffffffffSSSSfffS8f7ff..",
    "..ff7f8SSffSSSSffff778844448877ffffSSSSffSS8f7ff..",
    "..ff7f8SSffffffffff777744447777ffffffffffSS8f7ff..",
    "..fff7fSSffffffffff777777777777ffffffffffSSf7fff..",
    "...ff77777SSSSffffffffffffffffffffffSSSS77777ff...",
    "...ffffffffffSS88888888888888888888SSffffffffff...",
    "....ffffffffffffSSSSSSSSSSSSSSSSSSffffffffffff....",
    "....fffffff...ffffffffffffffffffffff...fffffff...."
}
local PINE={
    ".........3.........",
    ".........3.........",
    "........53d........",
    "........35d........",
    "........35d........",
    "........35d........",
    ".......535dd.......",
    ".......53ddd.......",
    ".......3dddd.......",
    ".......3dddd.......",
    "......53ddddd......",
    "......5dddddd......",
    ".....535dddddd.....",
    ".....35ddddddd.....",
    "....53ddddddddd....",
    "....5dddddddddd....",
    "....3555ddddddd....",
    "...535dddddddddd...",
    "...35ddddddddddd...",
    "..5dddddddddddddd..",
    "...355555ddddddd...",
    "..535555ddddddddd..",
    "..3555ddddddddddd..",
    ".35ddddddddddddddd.",
    "5dddddddddddddddddd",
    "........777........",
    "........777........"
}
local ICE={
    ".....................",
    ".....................",
    "...........0.........",
    "..........080........",
    ".........03880.......",
    "........033880.......",
    ".......03338880......",
    "......0333388880.....",
    ".....03333388888.....",
    ".....333333888888....",
    ".....333338888888....",
    "....3333338888888....",
    "....3333338888888....",
    "....33333388888888...",
    "....33333388888888...",
    "...333333388888888...",
    "...3333333888888888..",
    "...3333339998888888..",
    "...3333999999988888..",
    "..33399999999998888..",
    "..399999999999999888.",
    "....9999999999999998.",
    ".......9999999999....",
    ".........999999......",
    "...........9........."
}
local ROCK={
    "............................",
    "..............111...........",
    "..........111188811.........",
    ".......1118888888881........",
    "......888888888888888.......",
    ".....88888888888888888......",
    "....88888888888888888888....",
    "...88888888888888cccccccc...",
    "...788888888888cccccccccc...",
    "..7788888888ccccccccccccc7..",
    "..777cccccccccccccccccccc7..",
    ".777777cccccccccccccccccc77.",
    ".77777777ccccccccccccccccc7.",
    "77777777777ccccccccccccccc77",
    "777777777777cccccccccccccc77",
    ".7777777777777cccccccccccc7.",
    "..77777777777777cccccccccc7.",
    "..777777777777777777777777..",
    "...77777777777777777777777.."
}
local DEPOT={
    ".........................",
    ".....88888888888888888887",
    "....888888888888888888877",
    "...8888888888888888888877",
    "..88888888888888888888777",
    ".888888888888888888887777",
    ".fbbbbbbbbbbbbbbbbbbb7777",
    ".fb1119bb9bb9bb9bb9bb7777",
    ".fb1119bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb777.",
    ".fb9bb9bb9bb9bb9bb9bb77..",
    ".ffffffffffffffffffff7..."
}
local BEACON={
    "....99999.....",
    "...9933399....",
    "..993003399...",
    ".99300003399..",
    ".99300003399..",
    ".99330033399..",
    "..993333399...",
    "...9933399....",
    "....99999.....",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    "fffffffffffff.",
    "fffffffffffff.",
    "ffffffffffffff",
    "ffffffffffffff"
}
local CRANE={
    ".......e...........................",
    "......eee..........................",
    ".......e88888888888888888888888888.",
    ".......877777777777777777777777777.",
    ".......877777777777777777777777777.",
    ".......8777.........7..7...8....7..",
    ".......877.7.......7....77.8....7..",
    ".......877..7......7......78...7...",
    ".......877...77....7.......87..7...",
    ".......877.....7...7.......8.777...",
    ".......877......777........8...7...",
    ".......877........7........8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877...............111111....",
    ".......877...............111111....",
    ".......877...............111111....",
    ".......877.........................",
    ".......877.........................",
    ".......877.........................",
    ".......877.........................",
    ".......777.........................",
    ".......777........................."
}
local CORAL={
    "...................",
    "...................",
    "........2..........",
    ".......22..........",
    ".......22..........",
    "......2aa2.........",
    "......2aa2....3....",
    ".....2aaa2...a3....",
    "....2aaaa2...a3....",
    "....2aaaaa2.aa33...",
    "...2aaaaaa2aaa33...",
    "...aaaaaaa2aa3a3...",
    "...aaaaaaaaaa3aa...",
    "..7aaaaaaaaaa3aaa..",
    ".777aaaaaaaaa3aaa7.",
    "7777aaaaaaaaaaaaa77",
    "7777aaaaaaaaaaaa777",
    "7777aaaaaaaaaaaa777",
    ".777aaaaaaaaaaaa77.",
    "..7777777aaaaaa77..",
    "...77777777777a7...",
    "......7777777......"
}

local BOX={"....000....","..0033300..",".033333330.","033b?0b3330","033a?bb3330","033b0bb3330",".033333330.","..0033300..","....000...."}
local ORB={"..eee..",".e0e0e.","ee1e1ee",".eecee.","..eee.."}
local TRAP={"...4...","..044..",".04444.","444f444",".44444."}
local SPARK={"...3......3...","..3..0..0..3..",".3.......3...3","3..3..3....3.."}
local TURN_R={
    "....................","..0000000000000000..",".088888888888888880.",
    ".08ffffffffffffff80.",".08fffff4ffffffff80.",".08ffffff4fffffff80.",
    ".08fffffff4ffffff80.",".08444444444fffff80.",".08fffffff4ffffff80.",
    ".08ffffff4fffffff80.",".08fffff4ffffffff80.",".08ffffffffffffff80.",
    ".088888888888888880.","..0000000000000000..",".........77.........",
    ".........87.........",".........87.........",".........87.........",
    ".........87.........",".........87.........","........7777........"}
local TURN_L={}
for i,row in ipairs(TURN_R) do TURN_L[i]=row:reverse() end
local STREET_LAMP={
 ".........777777777777...",".........800000000003...","........8700000000033...",
 "........87..............","........87..............","........87..............",
 "........87..............","........87..............","........87..............",
 "........87..............","........87..............","........87..............",
 "........87..............","........87..............",".......8877.............",
 ".......7777.............","......777777............","......fffffff..........."}
local MARKER={
 "....0....","...888...","...8e8...","...888...","...8e8...","...888...",
 "...8e8...","...888...","...787...","..77777.."}
local THEME={
    {sky="b",haze="a",hill="c",near="b",sun="1",light="6",field="d",field2="9",shoulder="7",kerb="2",rail="3",road="7",road2="f",
     props={CORAL,BEACON,ROCK,TURN_R,TURN_L,STREET_LAMP,MARKER}, size={.30,.16,.29,.25,.25,.35,.105}},
    {sky="b",haze="9",hill="8",near="d",sun="3",light="0",field="8",field2="9",shoulder="0",kerb="1",rail="3",road="7",road2="f",
     props={PINE,BEACON,ICE,TURN_R,TURN_L,STREET_LAMP,MARKER},size={.30,.16,.25,.25,.25,.35,.105}},
    {sky="f",haze="b",hill="a",near="b",sun="8",light="3",field="d",field2="9",shoulder="7",kerb="4",rail="3",road="7",road2="f",
     props={DEPOT,BEACON,CRANE,TURN_R,TURN_L,STREET_LAMP,MARKER},size={.36,.16,.46,.25,.25,.35,.105}},
}
local shadow={e="c",["5"]="d",["3"]="9",["4"]="1",["2"]="a",["1"]="c",a="b",["8"]="7"}
local highlight={e="1",["5"]="0",["3"]="0",["4"]="0",["2"]="6",["1"]="4",a="2",["8"]="0"}
local cached,skyCache,decode={},{},{}
local hex="0123456789abcdef"
local ranks={}
for i=1,16 do ranks[hex:sub(i,i)]=i end
local function flat(ch,n)
    local c=cached[ch]
    if not c then c={};cached[ch]=c end
    if not c[n] then c[n]=ch:rep(n) end
    return c[n]
end
local function centerText(raw,w)
    if #raw>w then return raw:sub(1,w) end
    local left=math.floor((w-#raw)/2)
    return flat(" ",left)..raw..flat(" ",w-left-#raw)
end
local function rank(s,i)
    local p=s.p[i]
    if p[5]>0 then return p[5] end
    local n=1
    for j,q in ipairs(s.p) do if q[5]>0 or q[1]>p[1] or q[1]==p[1] and j<i then n=n+1 end end
    return n
end
local distance={}
for i=1,16 do
    distance[i]={}
    for j=1,16 do
        local a,b=palette[i],palette[j]
        local dr=math.floor(a/65536)-math.floor(b/65536)
        local dg=math.floor(a/256)%256-math.floor(b/256)%256
        local db=a%256-b%256
        distance[i][j]=dr*dr*2+dg*dg*4+db*db
    end
end
local codes,decodeCount={},0
local function signature(a,b,c)
    local key=a..b..c
    local known=codes[key]
    if known then return known[1],known[2],known[3] end
    local values,amount={},{}
    local first,second,top,nextTop
    for k=1,6 do
        local x=key:sub(k,k);values[k]=x
        if not amount[x] then amount[x]=0 end
        amount[x]=amount[x]+1
    end
    top,nextTop=-1,-1
    for k=1,6 do
        local x=values[k];local n=amount[x]
        if x~=first and x~=second then
            if n>top then second,nextTop=first,top;first,top=x,n
            elseif n>nextTop then second,nextTop=x,n end
        end
    end
    local glyph,fg,bg=" ",first,first
    if second then
        local lookupA,lookupB=ranks[first],ranks[second]
        local function nearer(x)
            return distance[ranks[x]][lookupB]<distance[ranks[x]][lookupA] and second or first
        end
        bg=nearer(values[6]);fg=bg==first and second or first
        local bits,power=0,1
        for k=1,5 do
            if nearer(values[k])==fg then bits=bits+power end
            power=power*2
        end
        if bits>0 then glyph=string.char(128+bits) end
    end
    if decodeCount>=10000 then codes={};decodeCount=0 end
    codes[key]={glyph,fg,bg};decodeCount=decodeCount+1
    return glyph,fg,bg
end
local function edge(mark,leftCell,w)
    if leftCell>=1 and leftCell<=w+1 then mark[leftCell]=true end
end
local function change(mark,pixel,w)
    local x=math.floor((pixel-1)/2)+1
    edge(mark,x,w)
    if pixel%2==0 then edge(mark,x+1,w) end
end
local function toRuns(row,mark,w,left)
    local last
    for i=1,#row do
        local x=row:sub(i,i)
        if x~=last then change(mark,left+i-1,w);last=x end
    end
end
local function packRaster(a,b,c,marks,w)
    local groups={}
    for x in pairs(marks) do if x>1 and x<=w then groups[#groups+1]=x end end
    table.sort(groups);groups[#groups+1]=w+1
    local tc,fc,bc={}, {}, {}
    local at=1
    for j,limit in ipairs(groups) do
        local k=at*2-1
        local t,f,g=signature(a:sub(k,k+1),b:sub(k,k+1),c:sub(k,k+1))
        local n=limit-at
        tc[j],fc[j],bc[j]=flat(t,n),flat(f,n),flat(g,n)
        at=limit
    end
    return table.concat(tc),table.concat(fc),table.concat(bc)
end
local function skyView(W,H,horizon,course)
    local key=W..":"..H..":"..course
    local sky=skyCache[key]
    if sky then return sky end
    sky={rows={},marks={},packed={}}
    local theme=THEME[course]
    local features={}
    for x=1,W do
        local u=x/W
        local ridge=horizon-3-(math.sin(u*19+.3)+math.cos(u*43))*H*.047
        local far=horizon-H*.13-(math.sin(u*13+1.5)+math.cos(u*24))*H*.038
        if course==2 then
            local one=1-math.abs((u*4.4+.12)%1*2-1)
            local two=1-math.abs((u*3.1+.44)%1*2-1)
            ridge=horizon-H*(.045+one*.133+math.sin(u*77)*.017)
            far=horizon-H*(.12+two*.19+math.cos(u*51)*.013)
        elseif course==3 then
            local block=math.floor(x/math.max(3,math.floor(W/38)))
            local farBlock=math.floor(x/math.max(2,math.floor(W/53)))
            ridge=horizon-3-(block*29%17)*H*.014
            far=horizon-H*.08-(farBlock*17%19)*H*.010
            if block%9==4 then ridge=ridge-H*.08 end
        end
        features[x]={ridge,far}
        if course==1 then
            features[x][1]=ridge+(math.sin(u*64)+math.cos(u*109))*H*.012
            features[x][2]=far+math.cos(u*57)*H*.013
        end
    end
    for y=1,horizon do
        local row={}
        for x=1,W do
            local f=features[x]
            local bg=theme.sky
            if y>horizon*.69 then bg=theme.haze end
            if course==2 and y<horizon*.56 then
                local ribbon=horizon*.22+math.sin(x/W*9)*horizon*.089
                if math.abs(y-ribbon)<2 then bg=math.abs(y-ribbon)<.65 and "3" or "9" end
            end
            local u=(x-W*.72)/(W*.064)
            local v=(y-horizon*.45)/(H*.09)
            if u*u+v*v<1 then bg=y%6<=1 and theme.light or theme.sun end
            if y>=f[2] then
                bg=theme.hill
                if course==2 and y<f[2]+H*.037 then bg=y<f[2]+2 and "0" or "8" end
            end
            if y>=f[1] then
                bg=theme.near
                if course==2 and y<f[1]+H*.034 then bg=y<f[1]+2 and "0" or "9" end
                if course==3 and y>=f[1]+2 then
                    if y%5==1 and x%6==2 then bg=((x+y)%11<6) and "4" or "3"
                    elseif y%5==2 and x%6==2 and (x+y)%4==0 then bg="9"
                    elseif x%math.max(3,math.floor(W/38))==0 then bg="f" end
                elseif course==2 and y>=f[1]+H*.034 and (x+y)%13==0 then bg="9" end
            elseif y<f[2]-1 and u*u+v*v>=1 and (x*29+y*17)%281==0 then bg="0" end
            row[x]=bg
        end
        sky.rows[y]=table.concat(row)
        local marks={};toRuns(sky.rows[y],marks,W/2,1);sky.marks[y]=marks
    end
    for i=3,horizon,3 do
        local mark={}
        for j=i-2,i do for x in pairs(sky.marks[j]) do mark[x]=true end end
        sky.packed[i/3]={packRaster(sky.rows[i-2],sky.rows[i-1],sky.rows[i],mark,W/2)}
    end
    skyCache[key]=sky
    return sky
end
local function render(d,s,index,off,h,yieldRows)
    local w=d.w;local W,H=w*2,h*3
    local track=COURSES[s.course];local theme=THEME[s.course]
    local p=s.p[index];local D=track.len
    local horizon=math.floor(h*.38)*3
    local depth=math.max(1,H-horizon-9)*20
    local centre=(W+1)*.5
    -- Integrate the upcoming road curvature in camera space. The same
    -- centerline is used by asphalt, vehicles, pads, scenery and walls.
    local path={[0]=0};local angle,position=0,0
    for i=1,80 do
        local curvature=road(track,p[1]+(i-.5)*4)
        position=position+angle*4+.5*curvature*16
        angle=angle+curvature*4;path[i]=position
    end
    local function project(z,x)
        local ahead=clamp(z-20,0,319.99)/4
        local j=math.floor(ahead)
        local offset=path[j]+(path[j+1]-path[j])*(ahead-j)
        local raw=offset*.0062/z
        local bend=W*raw/(1+math.abs(raw)/.50)
        local half=W*10.4/z
        return centre+bend+half*(x-p[2]*.86),horizon+depth/z,half
    end
    local sky=skyView(W,H,horizon,s.course)
    local wall=BARRIERS[s.course]
    -- Unroll visible segments once per view, at the same z origin used for props.
    local wallSections={}
    for side=-1,1,2 do
        for _,q in ipairs(side<0 and wall.left or wall.right) do
            local base=math.floor(p[1]/D)*D
            for lap=-1,1 do
                local za=base+lap*D+q[1]-p[1]+20
                local zb=base+lap*D+q[2]-p[1]+20
                if za<280 and zb>12 then wallSections[#wallSections+1]={a=za,b=zb,side=side} end
            end
        end
    end
    local objects={}
    local function add(dist,x,shape,tone,factor,scenic)
        local z=(dist-p[1])%D+20
        if z>=21 and z<275 then
            local sx,sy,half=project(z,x)
            local wid=clamp(math.floor(half*factor+.5),2,math.max(5,math.floor(W/7)))
            local hei=math.max(2,math.floor(wid*(#shape/#shape[1])*1.15))
            local left=math.floor(sx-wid/2)
            if left+wid-1>=1 and left<=W then
                objects[#objects+1]={z=z,x=left,y=math.floor(sy-hei+1),w=wid,h=hei,a=shape,c=tone,scenic=scenic}
            end
        end
    end
    for j,o in ipairs(s.p) do if j~=index and o[5]==0 then add(o[1],o[2],KART,COLORS[j],.30) end end
    for j,o in ipairs(track.boxes) do if s.ready:sub(j,j)=="1" then add(o.dist,o.x,BOX,nil,.17) end end
    for _,o in ipairs(s.ob) do add(o[2],o[3],o[1]==2 and ORB or TRAP,nil,.12) end
    for _,o in ipairs(track.scenery) do add(o.dist,o.x,theme.props[o.kind],nil,theme.size[o.kind],true) end
    table.sort(objects,function(a,b)return a.z>b.z end)
    local myw=math.max(18,math.min(65,math.floor(W*.13)))
    local myh=math.max(11,math.min(math.floor(H*.29),math.floor(myw*.68)))
    local myx=math.floor(centre+p[2]*W*.105-myw*.5)
    if not p[6] or math.floor(s.clock*14)%2==0 then
        if p[7] or p[8] then
            objects[#objects+1]={x=myx-4,y=H-7,w=myw+8,h=4,a=SPARK}
        end
        objects[#objects+1]={x=myx,y=H-myh-6,w=myw,h=myh,a=KART,c=COLORS[index]}
    end
    local label=index==1 and "RED" or "GREEN"
    local title=track.name.." / "..label.."   #"..rank(s,index).."/8   LAP "..math.min(3,math.floor(math.max(0,p[1])/D)+1).."/3"
    local status=(" %03d km/h   ITEM: %s   %s "):format(math.floor(p[3]*1.63),PICK[p[4]] or "--",
        p[7] and "BOOST!" or p[8] and "DRIFT!" or "SPACE")
    local notice
    if s.state=="grid" then notice=s.joined and "ENTER ON A: START RACE" or "WAITING FOR GREEN PLAYER"
    elseif s.state=="countdown" then notice="START IN "..math.max(1,math.ceil(s.count))
    elseif s.state=="paused" then notice=s.joined and "PAUSED / ENTER ON A" or "GREEN PLAYER DISCONNECTED"
    elseif s.state=="won" then notice="FINISH! PLACE "..p[5].."/8  |  ENTER: NEW RACE"
    elseif p[5]>0 then notice="FINISHED: PLACE "..p[5].."/8" end
    local function scan(py,marks,sprites)
        local row
        local occluders
        local function paint(x0,x1,color,z)
            local a=math.max(1,math.floor(math.min(x0,x1)+.5))
            local b=math.min(W,math.floor(math.max(x0,x1)+.5)-1)
            if a<=b then
                change(marks,a,w);change(marks,b+1,w)
                row=row:sub(1,a-1)..flat(color,b-a+1)..row:sub(b+1)
                if z then
                    if not occluders then occluders={} end
                    occluders[#occluders+1]={a,b,z}
                end
            end
        end
        if py<=horizon then
            row=sky.rows[py]
            for x in pairs(sky.marks[py]) do marks[x]=true end
        else
            local z=depth/(py-horizon)
            local center,_,half=project(z,0)
            local world=p[1]+z-20
            local stripe=world%26<12
            local roadcol=theme.road
            local grass=theme.field
            local bend=math.abs(road(track,world))
            local curb=bend>.30 and (world%14<7 and theme.kerb or "0") or "8"
            local buf,last,lastCol={},0,nil
            local function span(x,col)
                local j=clamp(math.floor(x+.5),0,W)
                if j>last then
                    if col~=lastCol then change(marks,last+1,w);lastCol=col end
                    buf[#buf+1]=flat(col,j-last);last=j
                end
            end
            local left,right=center-half,center+half
            local shoulder=math.max(2,half*.13)
            local rail=math.max(.55,math.min(1.7,half*.014))
            -- Asphalt shoulder, rumble strip, and thin solid edge line.
            span(left-shoulder,grass)
            span(left-shoulder+shoulder*.19,theme.field2)
            span(left-rail*2.7,"f")
            span(left,curb);span(left+rail,"0")
            span(left+rail*2,roadcol)
            local finish=math.abs(gap(track,world,0))<6
            if finish then
                for l=1,12 do span(left+half*l/6,((l+math.floor(world/3))%2==0) and "0" or "f") end
            else
                local line=math.max(.60,math.min(1.45,half*.013))
                local pad
                for _,v in ipairs(track.pads) do if math.abs(gap(track,world,v.dist))<7 then pad=v;break end end
                if pad then
                    span(center+half*(pad.x-.24),roadcol)
                    span(center+half*(pad.x-.22),"0")
                    span(center+half*(pad.x+.22),math.floor(world/2)%2==0 and "3" or "4")
                    span(center+half*(pad.x+.24),"0")
                elseif stripe then
                    local mid=center-half*.34
                    span(mid-line,roadcol);span(mid+line,"0")
                    mid=center+half*.34
                    span(mid-line,roadcol);span(mid+line,"0")
                end
                span(right-rail,roadcol)
            end
            span(right,"0");span(right+rail*2.7,curb)
            span(right+shoulder*.81,"f");span(right+shoulder,theme.field2);span(W,grass)
            row=table.concat(buf)
            -- Narrow ground flecks and small asphalt repair seams in world space.
            -- Unlike alternating full road slabs, these details stay localized.
            if z<180 and world%37<.9 and not finish then
                local x=center+half*(.53+.15*math.sin(math.floor(world/37)))
                paint(x-half*.07,x+half*.025,"8")
            end
            if z<290 then
                for k=1,3 do
                    if (world+k*7)%27<3.0 then
                        for _,side in ipairs({-1,1}) do
                            local x=center+side*half*(1.50+k*.37+(math.floor(world/27+k*3)%3)*.10)
                            local wide=math.max(.55,half*(.028+.013*k))
                            paint(x-wide,x+wide,theme.field2)
                        end
                    end
                end
            end
            -- The base and top of each face project at different distances on this scanline.
            -- Clip each stripe precisely to its section so the openings really pass the kart.
            if #wallSections>0 and z*(1-wall.height)<=280 and z>=12 then
                for _,section in ipairs(wallSections) do
                    local near=math.max(12,section.a,z*(1-wall.height))
                    local far=math.min(280,section.b,z)
                    if near<far then
                        local side=section.side
                        local at=WALL_X*side
                        -- Main face has horizontal strata, and narrow posts recurring in world units.
                        for j=1,6 do
                            local za=math.max(near,z*(1-wall.height*j/6))
                            local zb=math.min(far,z*(1-wall.height*(j-1)/6))
                            if za<zb then
                                local va=project(za,at)
                                local vb=project(zb,at)
                                local worldAt=p[1]+(za+zb)*.5-20
                                local panel=worldAt%18
                                local color=wall.ink[j]
                                if j<6 then
                                    if panel<1.6 then color=wall.post
                                    elseif j<=3 and panel<3 then color=wall.seam end
                                end
                                paint(va,vb,color,za)
                            end
                        end
                        -- Real top cap: narrow surface facing up, not a lane stripe.
                        local capZ=z*(1-wall.height)
                        if capZ>=near and capZ<=far then
                            local inner=project(capZ,at)
                            local outer=project(capZ,at+side*.11)
                            paint(inner,outer,wall.ink[6],capZ)
                        end
                        -- Show a distinct end face at openings.
                        local endZ=section.a
                        if endZ>=near and endZ<far then
                            local inner=project(endZ,at)
                            local outer=project(endZ,at+side*.105)
                            paint(inner,outer,wall.ink[2],endZ)
                        end
                    end
                end
            end
        end
        for _,o in ipairs(sprites) do
            if py>=o.y and py<o.y+o.h then
                local src=o.a[1+math.floor((py-o.y)*#o.a/o.h)]
                local left=math.max(1,o.x);local right=math.min(W,o.x+o.w-1)
                if left<=right then
                    local patch,last={}
                    for x=left,right do
                        local col=1+math.floor((x-o.x)*#src/o.w)
                        local ink=src:sub(col,col)
                        if ink~="." and o.scenic and occluders then
                            for _,mask in ipairs(occluders) do
                                if x>=mask[1] and x<=mask[2] and o.z>mask[3] then ink=".";break end
                            end
                        end
                        if ink=="." then ink=row:sub(x,x)
                        elseif ink=="C" then ink=o.c
                        elseif ink=="S" then ink=shadow[o.c]
                        elseif ink=="H" then ink=highlight[o.c]
                        elseif ink=="?" then ink="0" end
                        patch[#patch+1]=ink
                        if ink~=last then change(marks,x,w);last=ink end
                    end
                    change(marks,right+1,w)
                    row=row:sub(1,left-1)..table.concat(patch)..row:sub(right+1)
                end
            end
        end
        return row
    end
    for y=1,h do
        local t,fg,bg
        if y==1 then
            t=centerText(title,w);fg=flat(COLORS[index],w);bg=flat("f",w)
        elseif y==h then
            t=centerText(status,w);fg=flat(p[7] and "3" or p[4]>0 and "4" or "0",w);bg=flat("f",w)
        elseif notice and y==math.floor(h*.50) then
            t=centerText(notice,w);fg=flat("4",w);bg=flat("f",w)
        else
            local bottom=y*3;local sprites={}
            for _,o in ipairs(objects) do
                if o.y<=bottom and o.y+o.h>bottom-2 then sprites[#sprites+1]=o end
            end
            local packed=#sprites==0 and sky.packed[y]
            if packed then t,fg,bg=unpack(packed)
            else
                local marks={}
                local first=scan(bottom-2,marks,sprites)
                local second=scan(bottom-1,marks,sprites)
                local third=scan(bottom,marks,sprites)
                t,fg,bg=packRaster(first,second,third,marks,w)
            end
        end
        d.row(y+off,t,fg,bg)
        if yieldRows and y%8==0 then yieldRows() end
    end
end

local PROTO="neonpass.arcade.kart.v1"
local REDRAW,YIELD="neonpass_wall","neonpass_yield"
local FX_ORDER={"finish","go","hit","wall","fire","trap","lap","box","boost","tick"}
local function sound(audio,fx,skip)
    if type(fx)~="table" then return end
    for _,k in ipairs(FX_ORDER) do if fx[k]==true then audio.add(k,skip) end end
end
local function radio()
    if peripheral.getType("left")~="modem" or not peripheral.call("left","isWireless") then
        error("Co-op requires an Ender Modem on the left.",0)
    end
    local kept=rednet.isOpen("left")
    if not kept then rednet.open("left") end
    return function() if not kept then rednet.close("left") end end
end
local function parseCourse(v)
    local n=tonumber(v) or 1
    if n%1~=0 or n<1 or n>#COURSES then error("Track: 1, 2 or 3.",0) end
    return n
end
local function parseId(v)
    local n=tonumber(v)
    if not finite(n,0,2147483647) or n%1~=0 or n==os.getComputerID() then error("Invalid computer ID.",0) end
    return n
end
local function wallConfigured()
    local names=settings.get(WALL_SETTING)
    return type(names)=="table" and #names==COLS*ROWS
end
local function controls(down,fire)
    return {steer=((down[keys.d] or down[keys.right]) and 1 or 0)-((down[keys.a] or down[keys.left]) and 1 or 0),
        gas=(down[keys.w] or down[keys.up])==true,brake=(down[keys.s] or down[keys.down])==true,
        drift=(down[keys.leftShift] or down[keys.rightShift])==true,fire=fire==true}
end
local function yieldDraw()
    os.queueEvent(YIELD)
    os.pullEvent(YIELD)
end
local function race(peer,low,localOnly,course)
    local direct,wall,closer,timer
    local audio=soundEngine()
    local ok,err=pcall(function()
        if peer then closer=radio() end
        direct=openDisplay(true)
        if not localOnly and (peer or wallConfigured()) then wall=openDisplay(false) end
        local g=fresh(peer and 2 or 1,nil,course)
        local clock,seen,seq,lastFire=0,-100,0,0
        local session,inp,down=nil,{},{}
        local pending,localFire,remoteFire=nil,false,false
        local function stage(data,dirty)
            if clock%2==0 or dirty then render(direct,data,1,0,direct.h) end
            if wall and (dirty or not low or clock%2==0) then
                local wake=pending==nil;pending=data
                if wake then os.queueEvent(REDRAW) end
            end
        end
        local function paint()
            while true do
                local shot=pending;pending=nil
                if shot then
                    if peer then
                        local h=math.floor(wall.h/2)
                        render(wall,shot,1,0,h,yieldDraw)
                        render(wall,shot,2,h,wall.h-h,yieldDraw)
                    else render(wall,shot,1,0,wall.h,yieldDraw) end
                else os.pullEvent(REDRAW) end
            end
        end
        local function run()
            stage(pack(g,seq),true)
            local dirty=false
            timer=os.startTimer(DT)
            while true do
                local e,a,b,c=os.pullEvent()
                if e=="key" then
                    if a==keys.q then return end
                    down[a]=true
                    if not b then
                        if a==keys.m then audio.toggle()
                        elseif a==keys.space and g.state=="play" then localFire=true
                        elseif a==keys.r then
                            g=fresh(peer and 2 or 1,g.seed,course);g.joined=not peer or clock-seen<26;dirty=true
                        elseif a==keys.enter and g.joined then
                            if g.state=="won" then g=fresh(peer and 2 or 1,g.seed,course);g.joined=true end
                            if g.state=="grid" then g.state="countdown";g.count=3;cue(g,"tick");dirty=true
                            elseif g.state=="paused" then g.state=g.prior or "play";dirty=true end
                        elseif a==keys.p and (g.state=="play" or g.state=="countdown") then
                            g.prior=g.state;g.state="paused";dirty=true;localFire=false;remoteFire=false
                        end
                    end
                elseif e=="key_up" then down[a]=nil
                elseif peer and e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.kind=="ctrl"
                    and finite(b.fire,0,1e9) and finite(b.sid,0,1e15) and (b.steer==-1 or b.steer==0 or b.steer==1) then
                    if session~=b.sid then session,lastFire=b.sid,0 end
                    if b.fire>lastFire then remoteFire=g.state=="play";lastFire=b.fire end
                    inp={steer=b.steer,gas=b.gas==true,brake=b.brake==true,drift=b.drift==true}
                    seen=clock
                elseif e=="peripheral_detach" then
                    if peer and a=="left" then error("Ender Modem disconnected.",0) end
                    if wall then for _,q in ipairs(wall.targets) do if a==q.name then error("Monitor disconnected: "..a,0) end end end
                elseif e=="term_resize" then error("Screen size changed. Restart the race.",0)
                elseif e=="timer" and a==timer then
                    timer=os.startTimer(DT);clock=clock+1
                    local connected=not peer or clock-seen<26
                    if g.joined~=connected then g.joined=connected;dirty=true end
                    if not connected and (g.state=="play" or g.state=="countdown") then
                        g.prior=g.state;g.state="paused";localFire=false;remoteFire=false;dirty=true
                    end
                    inp.fire=remoteFire
                    local before=g.state
                    if before=="play" or before=="countdown" then step(g,controls(down,localFire),inp,DT) end
                    localFire,remoteFire=false,false
                    dirty=dirty or before~=g.state
                    if dirty or g.state=="play" or g.state=="countdown" or clock%8==0 then
                        seq=seq+1
                        local data=pack(g,seq)
                        if next(g.fx) then
                            data.fxWired=audio.wired()
                            sound(audio,data.fx)
                            g.fx={}
                        end
                        if peer and connected then rednet.send(peer,data,PROTO) end
                        if dirty or g.state=="play" or g.state=="countdown" then stage(data,dirty) end
                    end
                    dirty=false
                end
            end
        end
        if wall then parallel.waitForAny(run,paint,audio.worker) else parallel.waitForAny(run,audio.worker) end
    end)
    if timer then os.cancelTimer(timer) end
    if direct then direct.restore() end
    if wall then wall.restore() end
    if closer then closer() end
    if not ok then error(err,0) end
end
local function join(peer)
    local close,d,timer
    local audio=soundEngine()
    local ok,err=pcall(function()
        close=radio();d=openDisplay(true)
        local down={}
        local sid=os.epoch and os.epoch("utc") or math.random(10000,999999)
        local fire,clock,last,lastSeq=0,0,-100,0
        local function send()
            local ctrl=controls(down)
            ctrl.sid,ctrl.kind,ctrl.fire=sid,"ctrl",fire
            rednet.send(peer,ctrl,PROTO)
        end
        local function waiting()
            local s=pack(fresh(2),0)
            render(d,s,2,0,d.h)
        end
        local function run()
            waiting();send()
            timer=os.startTimer(DT)
            while true do
                local e,a,b,c=os.pullEvent()
                if e=="key" then
                    if a==keys.q then return end
                    down[a]=true
                    if not b then
                        if a==keys.space then fire=fire+1 end
                        if a==keys.m then audio.toggle() end
                    end
                    send()
                elseif e=="key_up" then down[a]=nil;send()
                elseif e=="rednet_message" and a==peer and c==PROTO and valid(b) then
                    if clock-last>=26 then lastSeq=0 end
                    last=clock
                    if b.seq>lastSeq then
                        sound(audio,b.fx,b.fxWired)
                        lastSeq=b.seq
                        if clock%2==0 or b.state~="play" then render(d,b,2,0,d.h) end
                    end
                elseif e=="timer" and a==timer then
                    timer=os.startTimer(DT);clock=clock+1
                    if clock%3==0 then send() end
                    if clock-last==26 then waiting() end
                elseif e=="peripheral_detach" and a=="left" then error("Ender Modem disconnected.",0)
                elseif e=="term_resize" then error("Screen size changed. Restart the race.",0)
                end
            end
        end
        parallel.waitForAny(run,audio.worker)
    end)
    if timer then os.cancelTimer(timer) end
    if d then d.restore() end
    if close then close() end
    if not ok then error(err,0) end
end
if args[1]=="host" then race(parseId(args[2]),args[3]=="low" or args[4]=="low",false,parseCourse(args[3]=="low" and args[4] or args[3]))
elseif args[1]=="join" then join(parseId(args[2]))
else race(nil,args[2]=="low" or args[3]=="low",args[1]=="terminal",parseCourse(args[2]=="low" and args[3] or args[2])) end

end

local function playZero(...)
local args={...}
local WALL_SETTING="tape_video.wall48"
local PW,PH,COLS,ROWS=32,16,8,6
local palette={0xfff0ce,0xff884f,0xf38aca,0x71ebf1,0xffd24b,0x63ed82,0xffb7d4,0x393e47,
    0x7d91a0,0x287a87,0x7450a4,0x272c63,0x802f61,0x264f54,0xff424f,0x121624}
local unpack=table.unpack or unpack
local function openDisplay(solo)
    local targets={}
    local w,h=PW*COLS,PH*ROWS
    if solo then
        local m=term.current()
        w,h=m.getSize()
        if w<26 or h<15 or not m.isColor() then error("An Advanced Computer with at least 26x15 text cells is required.",0) end
        targets[1]={m=m,w=w,h=h}
    else
        local names=settings.get(WALL_SETTING)
        if type(names)~="table" or #names~=COLS*ROWS then
            error("Run tape_video wallsetup on A first, or select Computer screen only.",0)
        end
        local used={}
        for i,name in ipairs(names) do
            local ok=type(name)=="string" and not used[name] and peripheral.getType(name)=="monitor"
            local m=ok and peripheral.wrap(name)
            if not m or not m.isColor() or not m.blit or not m.getPaletteColor then
                error("Monitor #"..i.." missing or not an available Advanced Monitor.",0)
            end
            targets[i]={m=m,name=name}
            used[name]=true
        end
    end
    local d={w=w,h=h,targets=targets,last={}}
    function d.restore()
        for _,q in ipairs(targets) do
            if q.old then pcall(function()
                for i=1,16 do q.m.setPaletteColor(2^(i-1),unpack(q.old.palette[i])) end
                if q.old.scale then q.m.setTextScale(q.old.scale) end
                q.m.setBackgroundColor(q.old.bg);q.m.setTextColor(q.old.fg)
                q.m.clear();q.m.setCursorPos(1,1)
                if q.m.setCursorBlink and q.old.blink then q.m.setCursorBlink(true) end
            end) end
        end
    end
    local ok,err=pcall(function()
        for i,q in ipairs(targets) do
            local m=q.m
            local old={bg=m.getBackgroundColor(),fg=m.getTextColor(),
                scale=not solo and m.getTextScale() or nil,palette={},
                blink=m.getCursorBlink and m.getCursorBlink()}
            for j=1,16 do old.palette[j]={m.getPaletteColor(2^(j-1))} end
            q.old=old
            if not solo then
                m.setTextScale(2.5)
                local ww,hh=m.getSize()
                if ww<PW or hh<PH then error("Monitor #"..i.." is too small.",0) end
                q.extra=ww==PW+1
                q.x=math.floor((ww-PW)/2);q.y=math.floor((hh-PH)/2)
            else q.x,q.y=0,0 end
            for j=1,16 do m.setPaletteColor(2^(j-1),palette[j]) end
            m.setBackgroundColor(colors.black);m.clear()
            if m.setCursorBlink then m.setCursorBlink(false) end
        end
    end)
    if not ok then d.restore();error(err,0) end

    local function drawRow(q,id,y,t,f,b)
        local k=id*128+y
        local row=d.last[k]
        if row and row[1]==t and row[2]==f and row[3]==b then return end
        q.m.setCursorPos(1+q.x,y+q.y)
        if q.extra then t,f,b=t..t:sub(-1),f..f:sub(-1),b..b:sub(-1) end
        q.m.blit(t,f,b)
        if q.extra then t,f,b=t:sub(1,-2),f:sub(1,-2),b:sub(1,-2) end
        d.last[k]={t,f,b}
    end
    function d.row(y,t,f,b)
        if solo then drawRow(targets[1],1,y,t,f,b);return end
        local r=math.floor((y-1)/PH)
        for c=0,COLS-1 do
            local id=r*COLS+c+1
            local a,z=c*PW+1,(c+1)*PW
            drawRow(targets[id],id,(y-1)%PH+1,t:sub(a,z),f:sub(a,z),b:sub(a,z))
        end
    end
    return d
end


local SFX={
    jump={{0,"pling",.36,9},{2,"pling",.38,20}},wreck={{0,"basedrum",.7,5},{2,"snare",.65,7},{4,"bass",.4,0}},
    tick={{0,"hat",.25,12}},go={{0,"pling",.49,12},{2,"pling",.46,19},{4,"bell",.46,24}},
    boost={{0,"bass",.34,7},{2,"pling",.34,18}},box={{0,"chime",.40,13},{2,"bell",.38,21}},
    fire={{0,"snare",.47,11},{1,"pling",.32,15}},trap={{0,"basedrum",.37,14}},wall={{0,"hat",.32,7},{2,"basedrum",.25,17}},
    hit={{0,"snare",.53,7},{2,"bass",.38,5}},lap={{0,"bell",.40,14},{3,"bell",.42,19}},
    finish={{0,"pling",.50,13},{2,"pling",.48,17},{4,"pling",.46,20},{7,"bell",.46,24}},
}
local priority={jump=4,wreck=10,tick=2,go=8,boost=3,box=4,fire=5,trap=4,wall=4,hit=7,lap=6,finish=9}
local SOUND_WAKE="hyperzero_sfx_wake"
local SOUND_LEVEL="skyline.sound.level"
local SOUND_DEVICE="skyline.sound.speaker"
local function speaker(name)
    if name and peripheral.getType(name)=="speaker" then
        local device=peripheral.wrap(name)
        if device and type(device.playNote)=="function" then return device,name end
    end
end
local speakerSides={"right","top","back","bottom","left","front"}
local localSpeaker={}
for _,side in ipairs(speakerSides) do localSpeaker[side]=true end
local function findSpeakers()
    local found,seen={},{}
    local function add(name)
        if seen[name] then return end
        seen[name]=true
        local device=speaker(name)
        if device then
            found[#found+1]={name=name,device=device}
        end
    end
    local name=settings.get(SOUND_DEVICE)
    if name and name~="auto" and name~="all" then add(name);return found end
    for _,side in ipairs(speakerSides) do add(side) end
    for _,id in ipairs(peripheral.getNames()) do add(id) end
    return found
end
local function soundEngine()
    local api={}
    local devices=findSpeakers()
    local level=(settings.get(SOUND_LEVEL) or "on")
    local muted=false
    local clock,serial=0,0
    local queue={}
    function api.toggle() muted=not muted;queue={} end
    function api.wired()
        local shared={}
        if not muted and level~="off" then
            for _,out in ipairs(devices) do
                if not localSpeaker[out.name] then shared[out.name]=true end
            end
        end
        return shared
    end
    function api.add(id,skip)
        local phrase=SFX[id]
        if not phrase or #devices==0 or muted or level=="off" then return end
        if type(skip)=="table" then
            local available=false
            for _,out in ipairs(devices) do
                if localSpeaker[out.name] or skip[out.name]~=true then available=true;break end
            end
            if not available then return end
        else skip=nil end
        local fire=#queue==0
        for _,n in ipairs(phrase) do
            if #queue<48 then
                serial=serial+1
                queue[#queue+1]={at=clock+n[1],instrument=n[2],vol=n[3],pitch=n[4],
                    priority=priority[id] or (id:sub(1,4)=="zone" and 3 or 1),serial=serial,skip=skip}
            end
        end
        if fire then os.queueEvent(SOUND_WAKE) end
    end
    function api.worker()
        local timer
        while true do
            local event,id=os.pullEvent()
            if (event==SOUND_WAKE and not timer) or (event=="timer" and id==timer) then
                timer=nil
                if event=="timer" then clock=clock+1 end
                local best
                for i=#queue,1,-1 do
                    local n=queue[i]
                    if n.at<=clock then
                        if not best or n.priority>best.priority or
                            (n.priority==best.priority and n.serial<best.serial) then best=n end
                        table.remove(queue,i)
                    end
                end
                if best then
                    local vol=best.vol*(level=="quiet" and .45 or 1)
                    local refresh,attempted=false,0
                    for _,out in ipairs(devices) do
                        if muted then break end
                        if localSpeaker[out.name] or not best.skip or best.skip[out.name]~=true then
                            local ok=pcall(out.device.playNote,best.instrument,vol,best.pitch)
                            if not ok then refresh=true end
                            attempted=attempted+1
                            if attempted%24==0 then
                                -- Let game and network events run during very large fan-outs.
                                os.queueEvent("hyperzero_sfx_continue")
                                repeat
                                    local e=os.pullEvent()
                                    if e=="peripheral" or e=="peripheral_detach" then refresh=true end
                                until e=="hyperzero_sfx_continue"
                            end
                        end
                    end
                    if refresh then devices=findSpeakers() end
                end
                if #queue>0 then timer=os.startTimer(.05) end
            elseif event=="peripheral" or event=="peripheral_detach" then devices=findSpeakers() end
        end
    end
    return api
end

local N,LAPS=8,5
local DT=.05
local COLORS={"3","5","e","4","2","1","a","8"}
local MACHINES={{name="AZURE JET",speed=149,acc=52,grip=1.35,armor=1.0,tone="3"},
 {name="VOLT FOX",speed=138,acc=66,grip=1.48,armor=.86,tone="4"},
 {name="CRIMSON RAY",speed=158,acc=43,grip=1.17,armor=.94,tone="e"},
 {name="EMERALD BULL",speed=143,acc=46,grip=1.28,armor=1.32,tone="5"}}
local names={"METRO DAWN","CRYSTAL VALLEY","SOLAR DESERT","NEON BAY","SKY BRIDGE",
 "METRO STORM","GLACIER RING","IRON HARBOR","RED RIFT","ORBITAL GATE",
 "METRO MIDNIGHT","MAGNETIC ICE","DUNE MAELSTROM","VOID HARBOR","NOVA CITADEL"}
local COURSES,BARRIERS={},{}
local WALL_X,WALL_CLEARANCE=1.13,1.015
local function clamp(v,lo,hi) return math.max(lo,math.min(hi,v)) end
-- Curvature profiles use real straight sections and progressive turn entry/exit.
local function layRoad(c,index)
    local patterns={
        {{.16,0},{.17,1.05},{.13,0},{.11,-.68},{.15,0},{.16,1.20},{.12,0}},
        {{.13,0},{.21,-.95},{.12,0},{.15,1.05},{.12,0},{.18,-1.25},{.09,0}},
        {{.21,0},{.14,.86},{.12,0},{.17,.92},{.13,0},{.14,-1.2},{.09,0}},
        {{.11,0},{.16,-1.2},{.16,0},{.13,-.82},{.13,0},{.21,1.24},{.10,0}},
        {{.17,0},{.16,1.14},{.10,0},{.19,-1.38},{.10,0},{.17,.94},{.11,0}},
    }
    local pattern=patterns[(index-1)%#patterns+1]
    local league=math.floor((index-1)/5)
    local flip=league%2==1 and -1 or 1
    local strength=1+league*.12
    local sum=0
    local segments={}
    for j,k in ipairs(pattern) do
        -- Small variation in segment durations between leagues; normalize the lap.
        local duration=k[1]*(1+((index*13+j*7)%7-3)*.035)
        segments[j]={a=sum,b=sum+duration,bend=k[2]*flip*strength}
        sum=sum+duration
    end
    for _,q in ipairs(segments) do
        q.a=q.a/sum;q.b=q.b/sum
        if q.bend~=0 then
            local at=(q.a*c.len-16)%c.len
            c.scenery[#c.scenery+1]={dist=at,x=q.bend>0 and -1.42 or 1.42,kind=q.bend>0 and 4 or 5}
        end
    end
    for j=0,math.floor(c.len/120)-1 do
        local z=(30+j*120)%c.len
        c.scenery[#c.scenery+1]={dist=z,x=1.48,kind=6}
        c.scenery[#c.scenery+1]={dist=(z+60)%c.len,x=-1.42,kind=6}
    end
    for j=0,math.floor(c.len/57)-1 do
        local z=(17+j*57)%c.len
        c.scenery[#c.scenery+1]={dist=z,x=j%2==0 and 1.30 or -1.30,kind=7}
    end
    for j=0,255 do
        local pos=j/256;local value=0
        for _,q in ipairs(segments) do
            if pos>=q.a and pos<q.b then
                local t=(pos-q.a)/(q.b-q.a)
                local fade=math.min(1,t/.21,(1-t)/.21)
                fade=math.max(0,fade);fade=fade*fade*(3-2*fade)
                value=q.bend*fade;break
            end
        end
        c.curve[j]=value
    end
end

for i,name in ipairs(names) do
    local league=math.floor((i-1)/5)
    local idx=(i-1)%5
    local theme=({3,2,1,3,1,3,2,3,1,3,3,2,1,3,1})[i]
    local len=1050+idx*78+league*90+(i*53%59)
    local pitX=i%2==0 and -.78 or .78
    local c={name=name,len=len,theme=theme,league=league+1,pitX=pitX,boxes={},pads={},scenery={},curve={},zones={}}
    c.zones[1]={a=28,b=128,x=pitX,width=.21,kind="pit"}
    for j=1,3 do
        local z=math.floor(len*(.15+j*.195))+(i*19+j*9)%44
        c.zones[#c.zones+1]={a=z,b=z+20,x=(j+i)%2==0 and .56 or -.56,width=.28,kind="dash"}
    end
    for j=1,2 do
        local z=math.floor(len*(.29+j*.285))+(i*7%40)
        c.zones[#c.zones+1]={a=z,b=z+14,x=j==1 and -.25 or .34,width=.30,kind="jump"}
    end
    for j=1,2+league do
        local z=math.floor(len*(j/(3+league)))-38+(i*13%36)
        c.zones[#c.zones+1]={a=z,b=z+14,x=((j+i)%3-1)*.52,width=.19,kind="rough"}
    end
    layRoad(c,i)
    for j=0,47 do
        local z=(20+j*len/48+(j*13%17))%len
        c.scenery[#c.scenery+1]={dist=z,x=(j%2==0 and 1 or -1)*(1.43+j%7*.11),kind=1+j%3}
    end
    COURSES[i]=c
    local rail=theme==2 and {"d","9","8","3","0","0"} or theme==3 and {"f","7","8","7","4","0"} or {"b","7","c","a","3","0"}
    BARRIERS[i]={left={{0,len}},right={{0,len}},height=.31+(idx%3)*.035,ink=rail,seam="f",post="1"}
end
local function road(c,z)
    local f=(z%c.len)*256/c.len
    local j=math.floor(f);local a=c.curve[j]
    return a+(c.curve[(j+1)%256]-a)*(f-j)
end
local function gap(c,a,b) return (a-b+c.len/2)%c.len-c.len/2 end
local function fresh(players,seed,course,carA,carB,difficulty,cup)
    local s={players=players,people={},objects={},box={},state="grid",clock=0,seed=seed or 73481,finished=0,fx={},joined=players==1,course=course or 1,
        difficulty=difficulty or 2,cup=cup or 0,scores={0,0},raceNumber=1,tries=3}
    for i=1,N do
        local machine=(i==1 and carA) or (i==2 and players==2 and carB) or 1+(i-1)%4
        s.people[i]={i=i,p=8-math.floor((i-1)/2)*7,x=(i%2==0 and 1 or -1)*.45,v=0,hit=0,boost=0,slide=0,lock=0,
            item=0,ai=0,finish=0,energy=100,air=0,machine=machine,dead=false,laps=0,lapStart=0,bestLap=0,finishTime=0}
        if s.cup==-1 and i>players then s.people[i].finish=N+1;s.people[i].dead=true end
    end
    if s.cup==-1 and players==1 and settings then s.best=settings.get("hyperzero.best."..s.course.."."..s.people[1].machine) end
    return s
end
local function rnd(s) s.seed=(s.seed*48271)%2147483647;return s.seed/2147483647 end
local function cue(s,k) s.fx[k]=true end
local function use(s,p)
    if p.item>0 and p.hit<=0 and p.finish==0 and p.boost<=0 then
        p.item=p.item-1;p.boost=2.8;cue(s,"boost")
    end
end
local function zone(c,p)
    local z=p.p%c.len
    for _,q in ipairs(c.zones) do
        if z>=q.a and z<=q.b and math.abs(p.x-q.x)<=q.width then return q end
    end
end
local function ai(s,p,dt)
    local c=COURSES[s.course];local target=math.sin(s.clock*.58+p.i*2.39)*.57
    local pos=p.p%c.len
    if p.energy<55 and (pos<145 or pos>c.len-70) then target=c.pitX end
    for _,q in ipairs(c.zones) do
        local next=(q.a-pos)%c.len
        if next<42 then
            if q.kind=="rough" then target=clamp(q.x>=0 and q.x-.55 or q.x+.55,-.84,.84)
            elseif q.kind=="dash" then target=q.x end
        end
    end
    local steer=clamp((target-p.x)*3.0+road(c,p.p)*.34,-1,1)
    local jet=p.item>0 and math.abs(road(c,p.p+45))<.58 and p.v>100
    return {steer=steer,gas=true,brake=false,drift=math.abs(road(c,p.p))>.9,fire=jet}
end
local function hurt(s,p,damage,kind)
    if p.lock>0 then return end
    p.energy=math.max(0,p.energy-damage/MACHINES[p.machine].armor)
    p.v=p.v*.78;p.boost=0;p.hit=.32;p.lock=.42;cue(s,kind)
    if p.energy<=0 then p.dead=true;p.finish=N+1;p.v=0;cue(s,"wreck") end
end
local function position(s,p)
    if p.finish>0 then return p.finish end
    local n=1
    for _,q in ipairs(s.people) do if q~=p and (q.finish>0 and not q.dead or not q.dead and (q.p>p.p or q.p==p.p and q.i<p.i)) then n=n+1 end end
    return n
end
local function step(s,a,b,dt)
    local c=COURSES[s.course];local D=c.len
    if s.state=="countdown" then
        local old=math.ceil(s.count);s.count=s.count-dt
        if s.count<=.00001 then s.state="play";cue(s,"go")
        elseif math.ceil(s.count)<old then cue(s,"tick") end
        return
    elseif s.state~="play" then return end
    s.clock=s.clock+dt
    local completed={}
    for i,p in ipairs(s.people) do
        if p.finish==0 then
            local input=i==1 and a or (i==2 and s.players==2 and b) or ai(s,p,dt)
            local m=MACHINES[p.machine];local old=p.p
            p.lock=math.max(0,p.lock-dt);p.hit=math.max(0,p.hit-dt);p.boost=math.max(0,p.boost-dt);p.air=math.max(0,p.air-dt)
            if input.fire then use(s,p) end
            local top=m.speed
            if i>s.players then top=top*({.76,.86,.96,1.04})[s.difficulty]*(.95+i%3*.033) end
            if p.boost>0 then top=top+47 end
            if p.hit>0 then top=top*.63 end
            local patch=zone(c,p)
            if patch and patch.kind=="pit" and p.air==0 then top=top*.81;p.energy=math.min(100,p.energy+dt*34) end
            if patch and patch.kind=="rough" and p.air==0 then top=top*.56;hurt(s,p,6,"wall") end
            if input.brake then p.v=math.max(0,p.v-116*dt)
            elseif input.gas and p.v<top then p.v=math.min(top,p.v+dt*m.acc*(p.boost>0 and 1.65 or 1))
            else p.v=math.max(0,p.v-dt*(input.gas and 73 or 32)) end
            local steer=input.steer or 0
            local move=(steer*m.grip*(input.drift and 1.4 or 1)-road(c,p.p)*.37)*(p.v/150)
            if p.air>0 then move=move*.48 end
            p.slide=p.slide+(move-p.slide)*(input.drift and .42 or .25)
            p.x=clamp(p.x+p.slide*dt,-1.27,1.27)
            p.p=p.p+p.v*dt
            if math.abs(p.x)>WALL_CLEARANCE then
                local side=p.x>0 and 1 or -1
                p.x=side*WALL_CLEARANCE
                if p.slide*side>.04 then p.slide=-side*.43;hurt(s,p,8+p.v*.034,"wall") end
            end
            for j,q in ipairs(c.zones) do
                local ahead=(q.a-old)%D
                if ahead<=p.p-old and math.abs(q.x-p.x)<q.width and p.air==0 then
                    if q.kind=="jump" then p.air=.68;cue(s,"jump")
                    elseif q.kind=="dash" then p.boost=math.max(p.boost,.64);cue(s,"boost") end
                end
            end
            if p.energy>0 and p.p>=D*LAPS then
                completed[#completed+1]=p
            elseif p.energy>0 and math.floor(p.p/D)>math.floor(math.max(0,old)/D) then
                local elapsed=s.clock-p.lapStart
                if p.bestLap==0 or elapsed<p.bestLap then p.bestLap=elapsed end
                p.lapStart=s.clock;p.laps=p.laps+1;p.item=math.min(3,p.item+1)
                if i<=s.players then cue(s,"lap") end
            end
        end
    end
    table.sort(completed,function(x,y)return x.p>y.p end)
    for _,p in ipairs(completed) do s.finished=s.finished+1;p.finish=s.finished;p.p=D*LAPS;p.v=0;p.finishTime=s.clock;local elapsed=s.clock-p.lapStart;if p.bestLap==0 or elapsed<p.bestLap then p.bestLap=elapsed end;if p.i<=s.players then cue(s,"finish") end end
    -- Contact between hovering machines, checked for lapped cars as well.
    for i=1,N-1 do
        local p=s.people[i]
        if p.finish==0 and p.air==0 then
            for j=i+1,N do
                local q=s.people[j]
                if q.finish==0 and q.air==0 and math.abs(gap(c,p.p,q.p))<4 and math.abs(p.x-q.x)<.17 then
                    local side=p.x<=q.x and -1 or 1
                    p.x,p.slide=clamp(p.x+side*.09,-WALL_CLEARANCE,WALL_CLEARANCE),side*.37
                    q.x,q.slide=clamp(q.x-side*.09,-WALL_CLEARANCE,WALL_CLEARANCE),-side*.37
                    hurt(s,p,4,"hit");hurt(s,q,4,"hit")
                end
            end
        end
    end
    if s.people[1].finish>0 and (s.players==1 or s.people[2].finish>0) then
        s.state="won"
        if s.cup>0 then
            for i=1,s.players do
                local p=s.people[i];local pts=({15,12,10,8,6,4,2,1})[p.finish] or 0
                if s.players==2 or p.finish<=3 then s.scores[i]=s.scores[i]+pts end
            end
            if s.players==1 and s.people[1].finish>3 then s.tries=s.tries-1 end
        end
    end
end
local function advance(g,retry)
    local index=g.course
    local ok=g.players==2 or g.people[1].finish>0 and g.people[1].finish<=3
    if g.cup>0 and not retry then
        if ok and g.raceNumber<5 then index=index+1
        elseif ok and g.raceNumber==5 or g.tries<=0 then return nil end
    end
    local n=fresh(g.players,g.seed,index,g.people[1].machine,g.people[2].machine,g.difficulty,g.cup)
    n.joined=g.joined;n.scores=g.scores;n.tries=g.tries
    n.raceNumber=g.raceNumber+(index~=g.course and 1 or 0)
    return n
end
local function pack(s,seq)
    local p={}
    for i,o in ipairs(s.people) do p[i]={o.p,o.x,o.v,o.item,o.finish,o.hit>0,o.boost>0,false,o.energy,o.machine,o.air,o.finishTime,o.bestLap,o.boost} end
    return {course=s.course,p=p,ob={},ready="",state=s.state,count=s.count or 0,clock=s.clock,fx=next(s.fx) and s.fx or nil,seq=seq,
        joined=s.joined,best=s.best,cup=s.cup,raceNumber=s.raceNumber,scores={s.scores[1],s.scores[2]},tries=s.tries,players=s.players}
end
local function finite(n,min,max) return type(n)=="number" and n>=min and n<=max end
local function valid(s)
    if type(s)~="table" or not finite(s.course,1,#COURSES) or s.course%1~=0 or type(s.p)~="table" or #s.p~=N
        or not finite(s.count,-1,5) or not finite(s.clock,0,1e9) or not finite(s.seq,0,1e12) or type(s.joined)~="boolean"
        or not ({grid=true,play=true,countdown=true,paused=true,won=true})[s.state] or not finite(s.cup,-1,3)
        or not finite(s.raceNumber,1,5) or not finite(s.tries,0,3) or not finite(s.players,1,2)
        or (s.best~=nil and not finite(s.best,0,1e9)) or type(s.scores)~="table" or not finite(s.scores[1],0,75) or not finite(s.scores[2],0,75) then return false end
    local D=COURSES[s.course].len
    for _,p in ipairs(s.p) do
        if type(p)~="table" or not finite(p[1],-40,D*LAPS+1) or not finite(p[2],-2,2)
            or not finite(p[3],0,250) or not finite(p[4],0,3) or p[4]%1~=0 or not finite(p[5],0,N+1)
            or not finite(p[9],0,100) or not finite(p[10],1,4) or p[10]%1~=0 or not finite(p[11],0,1) or not finite(p[12],0,1e9) or not finite(p[13],0,1e9) or (p[14]~=nil and not finite(p[14],0,2.8)) then return false end
    end
    return true
end

-- Each text cell represents two columns by three rows of actual subpixels.
local KART={
    "......................ffffff......................",
    "....................fffCCCCfff....................",
    "...................ffCHHHHCCCff...................",
    "..................ffCHHHHHHCCCff..................",
    "..................ffHHHHHHHHCCff..................",
    ".................ffCCHHHHHHCCCCff.................",
    ".................ffCCCHHHHCCCCCff.................",
    ".................fbbbbbbbbbbbbbff.................",
    "................ffbb33333333bbbfff................",
    "................ffbbbbbbbbbb33bbff................",
    "...............SffbbbbbbbbbbbbbbffS...............",
    "............SSSfffffbbbbbbbbbbfffffSSS............",
    "........SSSSSSSffffffbbbbbbbbffffffSSSSSSS........",
    ".....fffSSSCCCCCffffffffffffffffffCCCSSSSSfff.....",
    "....fffSSSCCCCCCCfCCCCCCCCCCCCCCfCCCCCCCSSSfff....",
    "....fffSSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSfff....",
    "...ffffSSCCHHHHCCCCCCCCCCCCCCCCCCCCHHHHHCCSffff...",
    "..ffff8SCCHHHCCCCCCCCCCCCCCCCCCCCCCCCCHHHCS8ffff..",
    "..ff7fSCHHHHCCCHHHHHHHHHHHHHHHHHHHHCCCCHHHCSf7ff..",
    "..ff7fCHHHCCCCCHHHHHHHHHHHHHHHHHHHHCCCCCHHHCf7ff..",
    "..ff7fSCHCCCCCfCCCCCCCCCCCCCCCCCCCCfCCCCCHCSf7ff..",
    "..ff7fSSCCCffffffCCCCCCCCCCCCCCCCffffffCCCSSf7ff..",
    "..ff7fSSfffHHHHfffCCCCCCCCCCCCCCfffHHHHfffSSf7ff..",
    "..ff7f8SfffSSSSffffffffffffffffffffSSSSfffS8f7ff..",
    "..ff7f8SSffSSSSffff778844448877ffffSSSSffSS8f7ff..",
    "..ff7f8SSffffffffff777744447777ffffffffffSS8f7ff..",
    "..fff7fSSffffffffff777777777777ffffffffffSSf7fff..",
    "...ff77777SSSSffffffffffffffffffffffSSSS77777ff...",
    "...ffffffffffSS88888888888888888888SSffffffffff...",
    "....ffffffffffffSSSSSSSSSSSSSSSSSSffffffffffff....",
    "....fffffff...ffffffffffffffffffffff...fffffff...."
}
local PINE={
    ".........3.........",
    ".........3.........",
    "........53d........",
    "........35d........",
    "........35d........",
    "........35d........",
    ".......535dd.......",
    ".......53ddd.......",
    ".......3dddd.......",
    ".......3dddd.......",
    "......53ddddd......",
    "......5dddddd......",
    ".....535dddddd.....",
    ".....35ddddddd.....",
    "....53ddddddddd....",
    "....5dddddddddd....",
    "....3555ddddddd....",
    "...535dddddddddd...",
    "...35ddddddddddd...",
    "..5dddddddddddddd..",
    "...355555ddddddd...",
    "..535555ddddddddd..",
    "..3555ddddddddddd..",
    ".35ddddddddddddddd.",
    "5dddddddddddddddddd",
    "........777........",
    "........777........"
}
local ICE={
    ".....................",
    ".....................",
    "...........0.........",
    "..........080........",
    ".........03880.......",
    "........033880.......",
    ".......03338880......",
    "......0333388880.....",
    ".....03333388888.....",
    ".....333333888888....",
    ".....333338888888....",
    "....3333338888888....",
    "....3333338888888....",
    "....33333388888888...",
    "....33333388888888...",
    "...333333388888888...",
    "...3333333888888888..",
    "...3333339998888888..",
    "...3333999999988888..",
    "..33399999999998888..",
    "..399999999999999888.",
    "....9999999999999998.",
    ".......9999999999....",
    ".........999999......",
    "...........9........."
}
local ROCK={
    "............................",
    "..............111...........",
    "..........111188811.........",
    ".......1118888888881........",
    "......888888888888888.......",
    ".....88888888888888888......",
    "....88888888888888888888....",
    "...88888888888888cccccccc...",
    "...788888888888cccccccccc...",
    "..7788888888ccccccccccccc7..",
    "..777cccccccccccccccccccc7..",
    ".777777cccccccccccccccccc77.",
    ".77777777ccccccccccccccccc7.",
    "77777777777ccccccccccccccc77",
    "777777777777cccccccccccccc77",
    ".7777777777777cccccccccccc7.",
    "..77777777777777cccccccccc7.",
    "..777777777777777777777777..",
    "...77777777777777777777777.."
}
local DEPOT={
    ".........................",
    ".....88888888888888888887",
    "....888888888888888888877",
    "...8888888888888888888877",
    "..88888888888888888888777",
    ".888888888888888888887777",
    ".fbbbbbbbbbbbbbbbbbbb7777",
    ".fb1119bb9bb9bb9bb9bb7777",
    ".fb1119bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb7777",
    ".fb9bb9bb9bb9bb9bb9bb777.",
    ".fb9bb9bb9bb9bb9bb9bb77..",
    ".ffffffffffffffffffff7..."
}
local BEACON={
    "....99999.....",
    "...9933399....",
    "..993003399...",
    ".99300003399..",
    ".99300003399..",
    ".99330033399..",
    "..993333399...",
    "...9933399....",
    "....99999.....",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    ".....877......",
    "fffffffffffff.",
    "fffffffffffff.",
    "ffffffffffffff",
    "ffffffffffffff"
}
local CRANE={
    ".......e...........................",
    "......eee..........................",
    ".......e88888888888888888888888888.",
    ".......877777777777777777777777777.",
    ".......877777777777777777777777777.",
    ".......8777.........7..7...8....7..",
    ".......877.7.......7....77.8....7..",
    ".......877..7......7......78...7...",
    ".......877...77....7.......87..7...",
    ".......877.....7...7.......8.777...",
    ".......877......777........8...7...",
    ".......877........7........8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877.................8.......",
    ".......877...............111111....",
    ".......877...............111111....",
    ".......877...............111111....",
    ".......877.........................",
    ".......877.........................",
    ".......877.........................",
    ".......877.........................",
    ".......777.........................",
    ".......777........................."
}
local CORAL={
    "...................",
    "...................",
    "........2..........",
    ".......22..........",
    ".......22..........",
    "......2aa2.........",
    "......2aa2....3....",
    ".....2aaa2...a3....",
    "....2aaaa2...a3....",
    "....2aaaaa2.aa33...",
    "...2aaaaaa2aaa33...",
    "...aaaaaaa2aa3a3...",
    "...aaaaaaaaaa3aa...",
    "..7aaaaaaaaaa3aaa..",
    ".777aaaaaaaaa3aaa7.",
    "7777aaaaaaaaaaaaa77",
    "7777aaaaaaaaaaaa777",
    "7777aaaaaaaaaaaa777",
    ".777aaaaaaaaaaaa77.",
    "..7777777aaaaaa77..",
    "...77777777777a7...",
    "......7777777......"
}
local HOVERS={{"....................................................","....................................................","....................................................",".......................ffffff.......................","......................fCCCCCCf......................",".............f.......fbbbbbbbCf.......f.............","..........fffSff....fC333333bbCf....ffSfff..........","........ffSSSSSSff.fCbbbbbbb3bCCf.ffSSSSSSff........",".....fffSSSSSSSSSCffCbbbbbbbb3bCffCSSSSSSSSSfff.....",".....SSSSSCCCCCCHHfCbbbbbbbbbbbCCfHHCCCCCCSSSSS.....","....fSSSSHHHHHHHHffCbbbbbbbbbbbbCffHHHHHHHHSSSSf....","....SSSSHHHCCCCCCffCCbbbbbbbbbbCCffCCCCCCHHHSSSS....","....SSSHHHCCCCCCCfCCCCbbbbbbbbCCCCfCCCCCCCHHHSSS....","...fSSHHHCCCCCCCCfCCCCCCCCCCCCCCCCfCCCCCCCCHHHSSf...","...SSSHHCCCCCCCCfffCCCCCCCCCCCCCCfffCCCCCCCCHHSSS...","..fSSHHHCCCCCCCCfffffCCCCCCCCCCfffffCCCCCCCCHHHSSf..","..SSHHHCCCCCCCCCCfffffCCCCCCCCfffffCCCCCCCCCCHHHSS..","..SHHHCCCCCCCCCCCCCffffffffffffffCCCCCCCCCCCCCHHHS..",".fSSHS777777777777CCffffffffffffCC777777777777SHSSf.",".SSSSS777000077777Cffff888888ffffC777770000777SSSSS.",".SSSSS777000077777CCfff811118fffCC777770000777SSSSS.",".....S777000077777SSfff811118fffSS777770000777S.....","....fffffS33SSSSSSSSSfff1111fffSSSSSSSSS33Sfffff....","..ffffffff33ffffffffffffffffffffffffffff33ffffffff..","....ffffffffffffffffffffffffffffffffffffffffffff....","............ffffffffffffffffffffffffffff............"},
{"....................................................",".........................f..........................","........................fSf.........................",".......................ffffff.......................","......................fCCCCCCf......................",".....................fbbbbbbbCf.....................","...........ffffffffffC333333bbCffffffffff...........","..........fSSSSSSSSfCbbbbbbb3bCCfSSSSSSSSf..........",".........fSSSSSSSCffCbbbbbbbb3bCffCSSSSSSSf.........","........fSCCCCCCHHfCbbbbbbbbbbbCCfHHCCCCCCSf........",".......fSHHHHHHHHffCbbbbbbbbbbbbCffHHHHHHHHSf.......","......fSHHHCCCCCCffCCbbbbbbbbbbCCffCCCCCCHHHSf......","......SHHHCCCCCCCfCCCCbbbbbbbbCCCCfCCCCCCCHHHS......",".....fHHHCCCCCCCCfCCCCCCCCCCCCCCCCfCCCCCCCCHHHf.....","....fSHHCCCCCCCCfffCCCCCCCCCCCCCCfffCCCCCCCCHHSf....","...fSHHHCCCCCCCCfffffCCCCCCCCCCfffffCCCCCCCCHHHSf...","..fSHHHCCCCCCCCCCfffffCCCCCCCCfffffCCCCCCCCCCHHHSf..",".fSHHHCCCCCCCCCCCCCffffffffffffffCCCCCCCCCCCCCHHHSf.","fSSSHS777777777777CCffffffffffffCC777777777777SHSSSf","SSSSSS777000077777Cffff888888ffffC777770000777SSSSSS","....SS777000077777CCfff811118fffCC777770000777SS....","......777000077777SSfff811118fffSS777770000777......","....ffffff33SSSSSSSSSfff1111fffSSSSSSSSS33ffffff....","..ffffffff33ffffffffffffffffffffffffffff33ffffffff..","....ffffffffffffffffffffffffffffffffffffffffffff....","............ffffffffffffffffffffffffffff............"},
{"....................................................","....................................................","....................................................",".......................ffffff.......................","............f.........fCCCCCCf.........f............","...........fSffff....fbbbbbbbCf....ffffSf...........","..........fSSSSSSffffC333333bbCffffSSSSSSf..........","..e.....ffSSSSSSSSSfCbbbbbbb3bCCfSSSSSSSSSff........",".eee...fSSSSSSSSSCffCbbbbbbbb3bCffCSSSSSSSSSf...e...","..ee..fSSSCCCCCCHHfCbbbbbbbbbbbCCfHHCCCCCCSSSf.eee..","..eeefSSSHHHHHHHHffCbbbbbbbbbbbbCffHHHHHHHHSSSfee...","...eeSSSHHHCCCCCCffCCbbbbbbbbbbCCffCCCCCCHHHSSeee...","..feeeSHHHCCCCCCCfCCCCbbbbbbbbCCCCfCCCCCCCHHHSeeSf..","..SSeSHHHCCCCCCCCfCCCCCCCCCCCCCCCCfCCCCCCCCHHeeeSS..","..SSSSHHCCCCCCCCfffCCCCCCCCCCCCCCfffCCCCCCCCHHeSSS..","..SSSHHHCCCCCCCCfffffCCCCCCCCCCfffffCCCCCCCCHHHSSS..","..SSHHHCCCCCCCCCCfffffCCCCCCCCfffffCCCCCCCCCCHHHSS..",".fSHHHCCCCCCCCCCCCCffffffffffffffCCCCCCCCCCCCCHHHSf.",".SSSHS777777777777CCffffffffffffCC777777777777SHSSS.",".SSSSS777000077777Cffff888888ffffC777770000777SSSSS.",".SSSSS777000077777CCfff811118fffCC777770000777SSSSS.",".SSSSS777000077777SSfff811118fffSS777770000777SSSSS.",".SSSSSSSSS33SSSSSSSSSfff1111fffSSSSSSSSS33SSSSSSSSS.","..ffffffff33ffffffffffffffffffffffffffff33ffffffff..","....ffffffffffffffffffffffffffffffffffffffffffff....","............ffffffffffffffffffffffffffff............"},
{"....................................................","....................................................","....................................................",".......................ffffff.......................","......................fCCCCCCf......................","............f........fbbbbbbbCf........f............","........ffffSff.....fC333333bbCf.....ffSffff........",".....fffSSSSSSSfff.fCbbbbbbb3bCCf.fffSSSSSSSfff.....",".ffffSSSSSSSSSSSSCffCbbbbbbbb3bCffCSSSSSSSSSSSSffff.",".SSSSSSSSSCCCCCCHHfCbbbbbbbbbbbCCfHHCCCCCCSSSSSSSSS.",".SSS888888HHHHHHHffCbbbbbbbbbbbbCffHHHHHHH888888SSS.",".SSS888888HCCCCCCffCCbbbbbbbbbbCCffCCCCCCH888888SSS.",".SSS888888CCCCCCCfCCCCbbbbbbbbCCCCfCCCCCCC888888SSS.",".SSS888888CCCCCCCfCCCCCCCCCCCCCCCCfCCCCCCC888888SSS.",".SSS888888CCCCCCfffCCCCCCCCCCCCCCfffCCCCCC888888SSS.","fSSS888888CCCCCCfffffCCCCCCCCCCfffffCCCCCC888888SSSf","SSSSHHHCCCCCCCCCCfffffCCCCCCCCfffffCCCCCCCCCCHHHSSSS","SSSHHHCCCCCCCCCCCCCffffffffffffffCCCCCCCCCCCCCHHHSSS","SSSSHS777777777777CCffffffffffffCC777777777777SHSSSS","SSSSSS777000077777Cffff888888ffffC777770000777SSSSSS","SSSSSS777000077777CCfff811118fffCC777770000777SSSSSS","SSSSSS777000077777SSfff811118fffSS777770000777SSSSSS","....fffffS33SSSSSSSSSfff1111fffSSSSSSSSS33Sfffff....","..ffffffff33ffffffffffffffffffffffffffff33ffffffff..","....ffffffffffffffffffffffffffffffffffffffffffff....","............ffffffffffffffffffffffffffff............"}}

local BOX={"....000....","..0033300..",".033333330.","033b?0b3330","033a?bb3330","033b0bb3330",".033333330.","..0033300..","....000...."}
local ORB={"..eee..",".e0e0e.","ee1e1ee",".eecee.","..eee.."}
local TRAP={"...4...","..044..",".04444.","444f444",".44444."}
local SPARK={"...3......3...","..3..0..0..3..",".3.......3...3","3..3..3....3.."}
local TURN_R={
    "....................","..0000000000000000..",".088888888888888880.",
    ".08ffffffffffffff80.",".08fffff4ffffffff80.",".08ffffff4fffffff80.",
    ".08fffffff4ffffff80.",".08444444444fffff80.",".08fffffff4ffffff80.",
    ".08ffffff4fffffff80.",".08fffff4ffffffff80.",".08ffffffffffffff80.",
    ".088888888888888880.","..0000000000000000..",".........77.........",
    ".........87.........",".........87.........",".........87.........",
    ".........87.........",".........87.........","........7777........"}
local TURN_L={}
for i,row in ipairs(TURN_R) do TURN_L[i]=row:reverse() end
local STREET_LAMP={
 ".........777777777777...",".........800000000003...","........8700000000033...",
 "........87..............","........87..............","........87..............",
 "........87..............","........87..............","........87..............",
 "........87..............","........87..............","........87..............",
 "........87..............","........87..............",".......8877.............",
 ".......7777.............","......777777............","......fffffff..........."}
local MARKER={
 "....0....","...888...","...8e8...","...888...","...8e8...","...888...",
 "...8e8...","...888...","...787...","..77777.."}
local THEME={
    {sky="b",haze="a",hill="c",near="b",sun="1",light="6",field="d",field2="9",shoulder="7",kerb="2",rail="3",road="7",road2="f",
     props={CORAL,BEACON,ROCK,TURN_R,TURN_L,STREET_LAMP,MARKER}, size={.30,.16,.29,.25,.25,.35,.105}},
    {sky="b",haze="9",hill="8",near="d",sun="3",light="0",field="8",field2="9",shoulder="0",kerb="1",rail="3",road="7",road2="f",
     props={PINE,BEACON,ICE,TURN_R,TURN_L,STREET_LAMP,MARKER},size={.30,.16,.25,.25,.25,.35,.105}},
    {sky="f",haze="b",hill="a",near="b",sun="8",light="3",field="d",field2="9",shoulder="7",kerb="4",rail="3",road="7",road2="f",
     props={DEPOT,BEACON,CRANE,TURN_R,TURN_L,STREET_LAMP,MARKER},size={.36,.16,.46,.25,.25,.35,.105}},
}
local shadow={e="c",["5"]="d",["3"]="9",["4"]="1",["2"]="a",["1"]="c",a="b",["8"]="7"}
local highlight={e="1",["5"]="0",["3"]="0",["4"]="0",["2"]="6",["1"]="4",a="2",["8"]="0"}
local cached,skyCache,decode={},{},{}
local hex="0123456789abcdef"
local ranks={}
for i=1,16 do ranks[hex:sub(i,i)]=i end
local function flat(ch,n)
    local c=cached[ch]
    if not c then c={};cached[ch]=c end
    if not c[n] then c[n]=ch:rep(n) end
    return c[n]
end
local function centerText(raw,w)
    if #raw>w then return raw:sub(1,w) end
    local left=math.floor((w-#raw)/2)
    return flat(" ",left)..raw..flat(" ",w-left-#raw)
end
local function rank(s,i)
    local p=s.p[i]
    if p[5]>0 then return p[5] end
    local n=1
    for j,q in ipairs(s.p) do if q[5]~=N+1 and (q[5]>0 or q[1]>p[1] or q[1]==p[1] and j<i) then n=n+1 end end
    return n
end
local distance={}
for i=1,16 do
    distance[i]={}
    for j=1,16 do
        local a,b=palette[i],palette[j]
        local dr=math.floor(a/65536)-math.floor(b/65536)
        local dg=math.floor(a/256)%256-math.floor(b/256)%256
        local db=a%256-b%256
        distance[i][j]=dr*dr*2+dg*dg*4+db*db
    end
end
local codes,decodeCount={},0
local function signature(a,b,c)
    local key=a..b..c
    local known=codes[key]
    if known then return known[1],known[2],known[3] end
    local values,amount={},{}
    local first,second,top,nextTop
    for k=1,6 do
        local x=key:sub(k,k);values[k]=x
        if not amount[x] then amount[x]=0 end
        amount[x]=amount[x]+1
    end
    top,nextTop=-1,-1
    for k=1,6 do
        local x=values[k];local n=amount[x]
        if x~=first and x~=second then
            if n>top then second,nextTop=first,top;first,top=x,n
            elseif n>nextTop then second,nextTop=x,n end
        end
    end
    local glyph,fg,bg=" ",first,first
    if second then
        local lookupA,lookupB=ranks[first],ranks[second]
        local function nearer(x)
            return distance[ranks[x]][lookupB]<distance[ranks[x]][lookupA] and second or first
        end
        bg=nearer(values[6]);fg=bg==first and second or first
        local bits,power=0,1
        for k=1,5 do
            if nearer(values[k])==fg then bits=bits+power end
            power=power*2
        end
        if bits>0 then glyph=string.char(128+bits) end
    end
    if decodeCount>=10000 then codes={};decodeCount=0 end
    codes[key]={glyph,fg,bg};decodeCount=decodeCount+1
    return glyph,fg,bg
end
local function edge(mark,leftCell,w)
    if leftCell>=1 and leftCell<=w+1 then mark[leftCell]=true end
end
local function change(mark,pixel,w)
    local x=math.floor((pixel-1)/2)+1
    edge(mark,x,w)
    if pixel%2==0 then edge(mark,x+1,w) end
end
local function toRuns(row,mark,w,left)
    local last
    for i=1,#row do
        local x=row:sub(i,i)
        if x~=last then change(mark,left+i-1,w);last=x end
    end
end
local function packRaster(a,b,c,marks,w)
    local groups={}
    for x in pairs(marks) do if x>1 and x<=w then groups[#groups+1]=x end end
    table.sort(groups);groups[#groups+1]=w+1
    local tc,fc,bc={}, {}, {}
    local at=1
    for j,limit in ipairs(groups) do
        local k=at*2-1
        local t,f,g=signature(a:sub(k,k+1),b:sub(k,k+1),c:sub(k,k+1))
        local n=limit-at
        tc[j],fc[j],bc[j]=flat(t,n),flat(f,n),flat(g,n)
        at=limit
    end
    return table.concat(tc),table.concat(fc),table.concat(bc)
end
local function skyView(W,H,horizon,course)
    local key=W..":"..H..":"..course
    local sky=skyCache[key]
    if sky then return sky end
    sky={rows={},marks={},packed={}}
    local theme=THEME[course]
    local features={}
    for x=1,W do
        local u=x/W
        local ridge=horizon-3-(math.sin(u*19+.3)+math.cos(u*43))*H*.047
        local far=horizon-H*.13-(math.sin(u*13+1.5)+math.cos(u*24))*H*.038
        if course==2 then
            local one=1-math.abs((u*4.4+.12)%1*2-1)
            local two=1-math.abs((u*3.1+.44)%1*2-1)
            ridge=horizon-H*(.045+one*.133+math.sin(u*77)*.017)
            far=horizon-H*(.12+two*.19+math.cos(u*51)*.013)
        elseif course==3 then
            local block=math.floor(x/math.max(3,math.floor(W/38)))
            local farBlock=math.floor(x/math.max(2,math.floor(W/53)))
            ridge=horizon-3-(block*29%17)*H*.014
            far=horizon-H*.08-(farBlock*17%19)*H*.010
            if block%9==4 then ridge=ridge-H*.08 end
        end
        features[x]={ridge,far}
        if course==1 then
            features[x][1]=ridge+(math.sin(u*64)+math.cos(u*109))*H*.012
            features[x][2]=far+math.cos(u*57)*H*.013
        end
    end
    for y=1,horizon do
        local row={}
        for x=1,W do
            local f=features[x]
            local bg=theme.sky
            if y>horizon*.69 then bg=theme.haze end
            if course==2 and y<horizon*.56 then
                local ribbon=horizon*.22+math.sin(x/W*9)*horizon*.089
                if math.abs(y-ribbon)<2 then bg=math.abs(y-ribbon)<.65 and "3" or "9" end
            end
            local u=(x-W*.72)/(W*.064)
            local v=(y-horizon*.45)/(H*.09)
            if u*u+v*v<1 then bg=y%6<=1 and theme.light or theme.sun end
            if y>=f[2] then
                bg=theme.hill
                if course==2 and y<f[2]+H*.037 then bg=y<f[2]+2 and "0" or "8" end
            end
            if y>=f[1] then
                bg=theme.near
                if course==2 and y<f[1]+H*.034 then bg=y<f[1]+2 and "0" or "9" end
                if course==3 and y>=f[1]+2 then
                    if y%5==1 and x%6==2 then bg=((x+y)%11<6) and "4" or "3"
                    elseif y%5==2 and x%6==2 and (x+y)%4==0 then bg="9"
                    elseif x%math.max(3,math.floor(W/38))==0 then bg="f" end
                elseif course==2 and y>=f[1]+H*.034 and (x+y)%13==0 then bg="9" end
            elseif y<f[2]-1 and u*u+v*v>=1 and (x*29+y*17)%281==0 then bg="0" end
            row[x]=bg
        end
        sky.rows[y]=table.concat(row)
        local marks={};toRuns(sky.rows[y],marks,W/2,1);sky.marks[y]=marks
    end
    for i=3,horizon,3 do
        local mark={}
        for j=i-2,i do for x in pairs(sky.marks[j]) do mark[x]=true end end
        sky.packed[i/3]={packRaster(sky.rows[i-2],sky.rows[i-1],sky.rows[i],mark,W/2)}
    end
    skyCache[key]=sky
    return sky
end
-- Animated twin plasma exhausts, built once and scaled by the sprite rasterizer.
local JET_PLUMES={}
for frame=0,5 do
    local art={}
    for y=1,20 do
        local row={}
        for x=1,52 do
            local dx=math.min(math.abs(x-12.5),math.abs(x-40.5))
            local len=15+(frame+(x<26 and 0 or 2))%6
            local t=(y-1)/len
            local width=4.4*math.max(0,1-t)^.70
            local ink="."
            if t<1 and dx<width then
                ink=dx<width*.34 and t<.69 and "0" or dx<width*.73 and "3" or "9"
            elseif t<1 and dx<width+1 and (x+y+frame)%4==0 then ink="b"
            elseif t>=1 and t<1.17 and dx<1.3 and (y+frame)%3==0 then ink="3" end
            row[x]=ink
        end
        art[y]=table.concat(row)
    end
    JET_PLUMES[frame+1]=art
end
local function render(d,s,index,off,h,yieldRows)
    local w=d.w;local W,H=w*2,h*3
    local track=COURSES[s.course];local theme=THEME[track.theme]
    local p=s.p[index];local D=track.len
    local horizon=math.floor(h*.38)*3
    local depth=math.max(1,H-horizon-9)*20
    local centre=(W+1)*.5
    -- Integrate the upcoming road curvature in camera space. The same
    -- centerline is used by asphalt, vehicles, pads, scenery and walls.
    local path={[0]=0};local angle,position=0,0
    for i=1,80 do
        local curvature=road(track,p[1]+(i-.5)*4)
        position=position+angle*4+.5*curvature*16
        angle=angle+curvature*4;path[i]=position
    end
    local function project(z,x)
        local ahead=clamp(z-20,0,319.99)/4
        local j=math.floor(ahead)
        local offset=path[j]+(path[j+1]-path[j])*(ahead-j)
        local raw=offset*.0062/z
        local bend=W*raw/(1+math.abs(raw)/.50)
        local half=W*10.4/z
        return centre+bend+half*(x-p[2]*.86),horizon+depth/z,half
    end
    local sky=skyView(W,H,horizon,track.theme)
    local wall=BARRIERS[s.course]
    -- Unroll visible segments once per view, at the same z origin used for props.
    local wallSections={}
    for side=-1,1,2 do
        for _,q in ipairs(side<0 and wall.left or wall.right) do
            local base=math.floor(p[1]/D)*D
            for lap=-1,1 do
                local za=base+lap*D+q[1]-p[1]+20
                local zb=base+lap*D+q[2]-p[1]+20
                if za<280 and zb>12 then wallSections[#wallSections+1]={a=za,b=zb,side=side} end
            end
        end
    end
    local objects={}
    local active=p[7] and p[5]==0
    local phase=math.floor(s.clock*20)
    local function exhaust(x,y,wid,hei,racer)
        local frame=(phase+racer*2)%6+1
        local length=math.max(3,math.floor(hei*(.54+.07*(frame%3))))
        objects[#objects+1]={z=nil,x=x,y=y+math.floor(hei*.78),w=wid,h=length,a=JET_PLUMES[frame]}
    end
    local function add(dist,x,shape,tone,factor,scenic,air,boost,racer)
        local z=(dist-p[1])%D+20
        if z>=21 and z<275 then
            local sx,sy,half=project(z,x)
            local wid=clamp(math.floor(half*factor+.5),2,math.max(5,math.floor(W/7)))
            local hei=math.max(2,math.floor(wid*(#shape/#shape[1])*1.15))
            local left=math.floor(sx-wid/2)
            if left+wid-1>=1 and left<=W then
                objects[#objects+1]={z=z,x=left,y=math.floor(sy-hei+1-(air or 0)*hei*.65),w=wid,h=hei,a=shape,c=tone,scenic=scenic,boost=boost,racer=racer}
            end
        end
    end
    for j,o in ipairs(s.p) do if j~=index and o[5]==0 then add(o[1],o[2],HOVERS[o[10]],MACHINES[o[10]].tone,.37,false,o[11],o[7],j) end end
    for j,o in ipairs(track.boxes) do if s.ready:sub(j,j)=="1" then add(o.dist,o.x,BOX,nil,.17) end end
    for _,o in ipairs(s.ob) do add(o[2],o[3],o[1]==2 and ORB or TRAP,nil,.12) end
    for _,o in ipairs(track.scenery) do add(o.dist,o.x,theme.props[o.kind],nil,theme.size[o.kind],true) end
    table.sort(objects,function(a,b)return a.z>b.z end)
    local sorted=objects;objects={}
    for _,obj in ipairs(sorted) do
        if obj.boost then exhaust(obj.x,obj.y,obj.w,obj.h,obj.racer) end
        objects[#objects+1]=obj
    end
    local myw=math.max(20,math.min(75,math.floor(W*.145)))
    local myh=math.max(11,math.min(math.floor(H*.29),math.floor(myw*.52)))
    local myx=math.floor(centre+p[2]*W*.105-myw*.5)
    if p[5]~=N+1 and (not p[6] or math.floor(s.clock*14)%2==0) then
        local lift=active and math.max(3,math.floor(myh*.44)) or 0
        local myy=H-myh-6-math.floor(p[11]*myh*.65)-lift
        if active then exhaust(myx,myy,myw,myh,index) end
        objects[#objects+1]={x=myx,y=myy,w=myw,h=myh,a=HOVERS[p[10]],c=MACHINES[p[10]].tone}
    end
    local label=index==1 and "A" or "B"
    local place=p[5]==N+1 and "OUT" or s.cup==-1 and ("%.1fs"):format(p[12]>0 and p[12] or s.clock) or "#"..rank(s,index).."/8"
    local title=track.name.." "..label.." "..place.." R"..math.min(LAPS,math.floor(math.max(0,p[1])/D)+1).."/"..LAPS
    if s.cup>0 and w>=70 then title=title.."   GP "..s.raceNumber.."/5  PTS "..s.scores[index].."  RETRIES "..s.tries end
    local status=("%03d km/h   POWER %3d%%   JET %d"):format(math.floor(p[3]*3.2),math.floor(p[9]),p[4])
    if active then status=status..("   JET ACTIVE %.1fs"):format(p[14] or 0) end
    if w>=70 then status=status.."   "..MACHINES[p[10]].name end
    if s.cup==-1 and s.best and w>=70 then status=status..("   RECORD %.1fs"):format(s.best) end
    local notice
    if s.state=="grid" then notice=s.joined and "ENTER ON A: START RACE" or "WAITING FOR PLAYER B"
    elseif s.state=="countdown" then notice="START IN "..math.max(1,math.ceil(s.count))
    elseif s.state=="paused" then notice=s.joined and "PAUSED / ENTER ON A" or "PLAYER B DISCONNECTED"
    elseif s.state=="won" then
        local qualified=s.players==2 or s.p[1][5]<=3
        if s.cup==-1 then notice=place.." / BEST LAP "..("%.1fs"):format(p[13]).." / ENTER"
        elseif s.cup==0 then notice=place.."   ENTER: NEW RACE"
        elseif s.tries<=0 then notice="GP OVER / Q: MAIN MENU"
        elseif qualified and s.raceNumber==5 then notice="GP COMPLETE / "..s.scores[index].." POINTS"
        elseif not qualified then notice="ELIMINATED / ENTER: RETRY"
        else notice="POINTS "..s.scores[index].." / ENTER: NEXT TRACK" end
    elseif p[5]>0 then notice=p[5]==N+1 and "POWER EMPTY / RETIRED" or "FINISH: "..place end
    local motion={}
    if active then
        local span=math.max(1,H-horizon-7)
        for k=1,14 do
            local side=(k%2==0) and -1 or 1
            local t=((phase*(.048+(k%3)*.008)+k*.137)%1)
            local length=.08+.13*t
            local slope=.31+(k%4)*.068
            local first=math.max(horizon+1,math.floor(horizon+t*span))
            local last=math.min(H-6,math.floor(horizon+(t+length)*span))
            for y=first,last do
                local depth=(y-horizon)/span
                local x=math.floor(centre+side*W*(.18+slope*depth))
                local r=motion[y] or {};motion[y]=r
                r[#r+1]={x=x,w=depth>.58 and 2 or 1,c=(k%4==0 and "0" or k%3==0 and "9" or "3")}
            end
        end
    end
    local function scan(py,marks,sprites)
        local row
        local occluders
        local function paint(x0,x1,color,z)
            local a=math.max(1,math.floor(math.min(x0,x1)+.5))
            local b=math.min(W,math.floor(math.max(x0,x1)+.5)-1)
            if a<=b then
                change(marks,a,w);change(marks,b+1,w)
                row=row:sub(1,a-1)..flat(color,b-a+1)..row:sub(b+1)
                if z then
                    if not occluders then occluders={} end
                    occluders[#occluders+1]={a,b,z}
                end
            end
        end
        if py<=horizon then
            row=sky.rows[py]
            for x in pairs(sky.marks[py]) do marks[x]=true end
        else
            local z=depth/(py-horizon)
            local center,_,half=project(z,0)
            local world=p[1]+z-20
            local stripe=world%26<12
            local roadcol=theme.road
            local grass=theme.field
            local bend=math.abs(road(track,world))
            local curb=bend>.30 and (world%14<7 and theme.kerb or "0") or "8"
            local buf,last,lastCol={},0,nil
            local function span(x,col)
                local j=clamp(math.floor(x+.5),0,W)
                if j>last then
                    if col~=lastCol then change(marks,last+1,w);lastCol=col end
                    buf[#buf+1]=flat(col,j-last);last=j
                end
            end
            local left,right=center-half,center+half
            local shoulder=math.max(2,half*.13)
            local rail=math.max(.55,math.min(1.7,half*.014))
            -- Asphalt shoulder, rumble strip, and thin solid edge line.
            span(left-shoulder,grass)
            span(left-shoulder+shoulder*.19,theme.field2)
            span(left-rail*2.7,"f")
            span(left,curb);span(left+rail,"0")
            span(left+rail*2,roadcol)
            local finish=math.abs(gap(track,world,0))<6
            if finish then
                for l=1,12 do span(left+half*l/6,((l+math.floor(world/3))%2==0) and "0" or "f") end
            else
                local line=math.max(.60,math.min(1.45,half*.013))
                local patch
                for _,v in ipairs(track.zones) do
                    local zz=world%D
                    if zz>=v.a and zz<=v.b then patch=v;break end
                end
                if patch then
                    local left=center+half*(patch.x-patch.width)
                    local right=center+half*(patch.x+patch.width)
                    local color=patch.kind=="pit" and (stripe and "5" or "0") or patch.kind=="jump" and (stripe and "a" or "2") or patch.kind=="dash" and (stripe and "3" or "4") or (stripe and "1" or "c")
                    span(left,roadcol);span(left+1,"0")
                    span(right-1,color);span(right,"0")
                elseif stripe then
                    local mid=center-half*.34
                    span(mid-line,roadcol);span(mid+line,"0")
                    mid=center+half*.34
                    span(mid-line,roadcol);span(mid+line,"0")
                end
                span(right-rail,roadcol)
            end
            span(right,"0");span(right+rail*2.7,curb)
            span(right+shoulder*.81,"f");span(right+shoulder,theme.field2);span(W,grass)
            row=table.concat(buf)
            -- Narrow ground flecks and small asphalt repair seams in world space.
            -- Unlike alternating full road slabs, these details stay localized.
            if z<180 and world%37<.9 and not finish then
                local x=center+half*(.53+.15*math.sin(math.floor(world/37)))
                paint(x-half*.07,x+half*.025,"8")
            end
            if z<290 then
                for k=1,3 do
                    if (world+k*7)%27<3.0 then
                        for _,side in ipairs({-1,1}) do
                            local x=center+side*half*(1.50+k*.37+(math.floor(world/27+k*3)%3)*.10)
                            local wide=math.max(.55,half*(.028+.013*k))
                            paint(x-wide,x+wide,theme.field2)
                        end
                    end
                end
            end
            -- The base and top of each face project at different distances on this scanline.
            -- Clip each stripe precisely to its section so the openings really pass the kart.
            if #wallSections>0 and z*(1-wall.height)<=280 and z>=12 then
                for _,section in ipairs(wallSections) do
                    local near=math.max(12,section.a,z*(1-wall.height))
                    local far=math.min(280,section.b,z)
                    if near<far then
                        local side=section.side
                        local at=WALL_X*side
                        -- Main face has horizontal strata, and narrow posts recurring in world units.
                        for j=1,6 do
                            local za=math.max(near,z*(1-wall.height*j/6))
                            local zb=math.min(far,z*(1-wall.height*(j-1)/6))
                            if za<zb then
                                local va=project(za,at)
                                local vb=project(zb,at)
                                local worldAt=p[1]+(za+zb)*.5-20
                                local panel=worldAt%18
                                local color=wall.ink[j]
                                if j<6 then
                                    if panel<1.6 then color=wall.post
                                    elseif j<=3 and panel<3 then color=wall.seam end
                                end
                                paint(va,vb,color,za)
                            end
                        end
                        -- Real top cap: narrow surface facing up, not a lane stripe.
                        local capZ=z*(1-wall.height)
                        if capZ>=near and capZ<=far then
                            local inner=project(capZ,at)
                            local outer=project(capZ,at+side*.11)
                            paint(inner,outer,wall.ink[6],capZ)
                        end
                        -- Show a distinct end face at openings.
                        local endZ=section.a
                        if endZ>=near and endZ<far then
                            local inner=project(endZ,at)
                            local outer=project(endZ,at+side*.105)
                            paint(inner,outer,wall.ink[2],endZ)
                        end
                    end
                end
            end
        end
        if motion[py] then
            for _,line in ipairs(motion[py]) do paint(line.x,line.x+line.w,line.c) end
        end
        for _,o in ipairs(sprites) do
            if py>=o.y and py<o.y+o.h then
                local src=o.a[1+math.floor((py-o.y)*#o.a/o.h)]
                local left=math.max(1,o.x);local right=math.min(W,o.x+o.w-1)
                if left<=right then
                    local patch,last={}
                    for x=left,right do
                        local col=1+math.floor((x-o.x)*#src/o.w)
                        local ink=src:sub(col,col)
                        if ink~="." and o.scenic and occluders then
                            for _,mask in ipairs(occluders) do
                                if x>=mask[1] and x<=mask[2] and o.z>mask[3] then ink=".";break end
                            end
                        end
                        if ink=="." then ink=row:sub(x,x)
                        elseif ink=="C" then ink=o.c
                        elseif ink=="S" then ink=shadow[o.c]
                        elseif ink=="H" then ink=highlight[o.c]
                        elseif ink=="?" then ink="0" end
                        patch[#patch+1]=ink
                        if ink~=last then change(marks,x,w);last=ink end
                    end
                    change(marks,right+1,w)
                    row=row:sub(1,left-1)..table.concat(patch)..row:sub(right+1)
                end
            end
        end
        return row
    end
    for y=1,h do
        local t,fg,bg
        if y==1 then
            t=centerText(title,w);fg=flat(COLORS[index],w);bg=flat("f",w)
        elseif y==h then
            t=centerText(status,w);fg=flat(p[7] and "3" or p[4]>0 and "4" or "0",w);bg=flat("f",w)
        elseif y==h-1 then
            local bw=math.max(1,math.floor(w*.40));local fill=math.floor(bw*p[9]/100)
            local bar=flat(p[9]<30 and "e" or "5",fill)..flat("7",bw-fill)
            t=flat(" ",w);fg=flat("0",w)
            if active and w>=24 then
                local jw=math.floor(w*.32)
                local jf=clamp(math.ceil(jw*(p[14] or 2.8)/2.8),0,jw)
                local l=math.floor((w-bw-jw-3)/2)
                bg=flat("f",l)..bar..flat("f",3)..flat("3",jf)..flat("9",jw-jf)..flat("f",w-l-bw-jw-3)
            else
                local l=math.floor((w-bw)/2)
                bg=flat("f",l)..bar..flat("f",w-l-bw)
            end
        elseif notice and y==math.floor(h*.50) then
            t=centerText(notice,w);fg=flat("4",w);bg=flat("f",w)
        else
            local bottom=y*3;local sprites={}
            for _,o in ipairs(objects) do
                if o.y<=bottom and o.y+o.h>bottom-2 then sprites[#sprites+1]=o end
            end
            local packed=#sprites==0 and sky.packed[y]
            if packed then t,fg,bg=unpack(packed)
            else
                local marks={}
                local first=scan(bottom-2,marks,sprites)
                local second=scan(bottom-1,marks,sprites)
                local third=scan(bottom,marks,sprites)
                t,fg,bg=packRaster(first,second,third,marks,w)
            end
        end
        d.row(y+off,t,fg,bg)
        if yieldRows and y%8==0 then yieldRows() end
    end
end

local PROTO="hyperzero.arcade.v1"
local REDRAW,YIELD="hyperzero_wall","hyperzero_yield"
local FX_ORDER={"wreck","finish","go","jump","hit","wall","fire","trap","lap","box","boost","tick"}
local function sound(audio,fx,skip)
    if type(fx)~="table" then return end
    for _,k in ipairs(FX_ORDER) do if fx[k]==true then audio.add(k,skip) end end
end
local function radio()
    if peripheral.getType("left")~="modem" or not peripheral.call("left","isWireless") then
        error("Co-op requires an Ender Modem on the left.",0)
    end
    local kept=rednet.isOpen("left")
    if not kept then rednet.open("left") end
    return function() if not kept then rednet.close("left") end end
end
local function parseCourse(v)
    local n=tonumber(v) or 1
    if n%1~=0 or n<1 or n>#COURSES then error("Track: 1 to 15.",0) end
    return n
end
local function parseId(v)
    local n=tonumber(v)
    if not finite(n,0,2147483647) or n%1~=0 or n==os.getComputerID() then error("Invalid computer ID.",0) end
    return n
end
local function wallConfigured()
    local names=settings.get(WALL_SETTING)
    return type(names)=="table" and #names==COLS*ROWS
end
local function controls(down,fire)
    return {steer=((down[keys.d] or down[keys.right]) and 1 or 0)-((down[keys.a] or down[keys.left]) and 1 or 0),
        gas=(down[keys.w] or down[keys.up])==true,brake=(down[keys.s] or down[keys.down])==true,
        drift=(down[keys.leftShift] or down[keys.rightShift])==true,fire=fire==true}
end
local function yieldDraw()
    os.queueEvent(YIELD)
    os.pullEvent(YIELD)
end
local function race(peer,low,localOnly,course,machine,difficulty,cup)
    local direct,wall,closer,timer
    local audio=soundEngine()
    local ok,err=pcall(function()
        if peer then closer=radio() end
        direct=openDisplay(true)
        if not localOnly and (peer or wallConfigured()) then wall=openDisplay(false) end
        local g=fresh(peer and 2 or 1,nil,course,machine,2,difficulty,cup)
        local clock,seen,seq,lastFire=0,-100,0,0
        local session,inp,down=nil,{},{}
        local pending,localFire,remoteFire=nil,false,false
        local function stage(data,dirty)
            if clock%2==0 or dirty then render(direct,data,1,0,direct.h) end
            if wall and (dirty or not low or clock%2==0) then
                local wake=pending==nil;pending=data
                if wake then os.queueEvent(REDRAW) end
            end
        end
        local function paint()
            while true do
                local shot=pending;pending=nil
                if shot then
                    if peer then
                        local h=math.floor(wall.h/2)
                        render(wall,shot,1,0,h,yieldDraw)
                        render(wall,shot,2,h,wall.h-h,yieldDraw)
                    else render(wall,shot,1,0,wall.h,yieldDraw) end
                else os.pullEvent(REDRAW) end
            end
        end
        local function run()
            stage(pack(g,seq),true)
            local dirty=false
            timer=os.startTimer(DT)
            while true do
                local e,a,b,c=os.pullEvent()
                if e=="key" then
                    if a==keys.q then return end
                    down[a]=true
                    if not b then
                        if a==keys.m then audio.toggle()
                        elseif a==keys.space and g.state=="play" then localFire=true
                        elseif a==keys.r then
                            if g.state~="won" then g=advance(g,true);g.joined=not peer or clock-seen<26;dirty=true end
                        elseif a==keys.enter and g.joined then
                            if g.state=="won" then local nextGame=advance(g,false);if nextGame then g=nextGame;g.joined=true;dirty=true end end
                            if g.state=="grid" then g.state="countdown";g.count=3;cue(g,"tick");dirty=true
                            elseif g.state=="paused" then g.state=g.prior or "play";dirty=true end
                        elseif a==keys.p and (g.state=="play" or g.state=="countdown") then
                            g.prior=g.state;g.state="paused";dirty=true;localFire=false;remoteFire=false
                        end
                    end
                elseif e=="key_up" then down[a]=nil
                elseif peer and e=="rednet_message" and a==peer and c==PROTO and type(b)=="table" and b.kind=="ctrl"
                    and finite(b.fire,0,1e9) and finite(b.sid,0,1e15) and (b.steer==-1 or b.steer==0 or b.steer==1) then
                    if session~=b.sid then session,lastFire=b.sid,0 end
                    if b.fire>lastFire then remoteFire=g.state=="play";lastFire=b.fire end
                    inp={steer=b.steer,gas=b.gas==true,brake=b.brake==true,drift=b.drift==true}
                    if g.state=="grid" and finite(b.machine,1,4) and b.machine%1==0 then g.people[2].machine=b.machine end
                    seen=clock
                elseif e=="peripheral_detach" then
                    if peer and a=="left" then error("Ender Modem disconnected.",0) end
                    if wall then for _,q in ipairs(wall.targets) do if a==q.name then error("Monitor disconnected: "..a,0) end end end
                elseif e=="term_resize" then error("Screen size changed. Restart the race.",0)
                elseif e=="timer" and a==timer then
                    timer=os.startTimer(DT);clock=clock+1
                    local connected=not peer or clock-seen<26
                    if g.joined~=connected then g.joined=connected;dirty=true end
                    if not connected and (g.state=="play" or g.state=="countdown") then
                        g.prior=g.state;g.state="paused";localFire=false;remoteFire=false;dirty=true
                    end
                    inp.fire=remoteFire
                    local before=g.state
                    if before=="play" or before=="countdown" then step(g,controls(down,localFire),inp,DT) end
                    localFire,remoteFire=false,false
                    if before~="won" and g.state=="won" and g.cup==-1 and g.players==1 and g.people[1].finish==1 then
                        local key="hyperzero.best."..g.course.."."..g.people[1].machine
                        local now=g.people[1].finishTime
                        local old=settings.get(key)
                        if not old or now<old then settings.set(key,now);settings.save();g.best=now end
                    end
                    dirty=dirty or before~=g.state
                    if dirty or g.state=="play" or g.state=="countdown" or clock%8==0 then
                        seq=seq+1
                        local data=pack(g,seq)
                        if next(g.fx) then
                            data.fxWired=audio.wired()
                            sound(audio,data.fx)
                            g.fx={}
                        end
                        if peer and connected then rednet.send(peer,data,PROTO) end
                        if dirty or g.state=="play" or g.state=="countdown" then stage(data,dirty) end
                    end
                    dirty=false
                end
            end
        end
        if wall then parallel.waitForAny(run,paint,audio.worker) else parallel.waitForAny(run,audio.worker) end
    end)
    if timer then os.cancelTimer(timer) end
    if direct then direct.restore() end
    if wall then wall.restore() end
    if closer then closer() end
    if not ok then error(err,0) end
end
local function join(peer,machine)
    local close,d,timer
    local audio=soundEngine()
    local ok,err=pcall(function()
        close=radio();d=openDisplay(true)
        local down={}
        local sid=os.epoch and os.epoch("utc") or math.random(10000,999999)
        local fire,clock,last,lastSeq=0,0,-100,0
        local function send()
            local ctrl=controls(down)
            ctrl.sid,ctrl.kind,ctrl.fire,ctrl.machine=sid,"ctrl",fire,machine
            rednet.send(peer,ctrl,PROTO)
        end
        local function waiting()
            local s=pack(fresh(2,nil,1,1,machine),0)
            render(d,s,2,0,d.h)
        end
        local function run()
            waiting();send()
            timer=os.startTimer(DT)
            while true do
                local e,a,b,c=os.pullEvent()
                if e=="key" then
                    if a==keys.q then return end
                    down[a]=true
                    if not b then
                        if a==keys.space then fire=fire+1 end
                        if a==keys.m then audio.toggle() end
                    end
                    send()
                elseif e=="key_up" then down[a]=nil;send()
                elseif e=="rednet_message" and a==peer and c==PROTO and valid(b) then
                    if clock-last>=26 then lastSeq=0 end
                    last=clock
                    if b.seq>lastSeq then
                        sound(audio,b.fx,b.fxWired)
                        lastSeq=b.seq
                        if clock%2==0 or b.state~="play" then render(d,b,2,0,d.h) end
                    end
                elseif e=="timer" and a==timer then
                    timer=os.startTimer(DT);clock=clock+1
                    if clock%3==0 then send() end
                    if clock-last==26 then waiting() end
                elseif e=="peripheral_detach" and a=="left" then error("Ender Modem disconnected.",0)
                elseif e=="term_resize" then error("Screen size changed. Restart the race.",0)
                end
            end
        end
        parallel.waitForAny(run,audio.worker)
    end)
    if timer then os.cancelTimer(timer) end
    if d then d.restore() end
    if close then close() end
    if not ok then error(err,0) end
end
if args[1]=="host" then
    race(parseId(args[2]),args[7]=="low",false,parseCourse(args[3]),clamp(tonumber(args[4]) or 1,1,4),clamp(tonumber(args[5]) or 2,1,4),tonumber(args[6]) or 0)
elseif args[1]=="join" then join(parseId(args[2]),clamp(tonumber(args[3]) or 2,1,4))
else
    race(nil,args[6]=="low",args[1]=="terminal",parseCourse(args[2]),clamp(tonumber(args[3]) or 1,1,4),clamp(tonumber(args[4]) or 2,1,4),tonumber(args[5]) or 0)
end

end
local original={...}
local HOST_ID,JOIN_ID=6871,6869
local menuWall
local function closeMenuWall()
    if menuWall then menuWall.restore();menuWall=nil end
end
local WALL_SETTING="tape_video.wall48"
local PW,PH,COLS,ROWS=32,16,8,6
local palette={0xfff7df,0xff884b,0xff4d9b,0x46f2ed,0xffdc63,0x84ef89,0xffb6bb,0x243156,
    0x8996c8,0x126987,0x9764f6,0x151937,0x59387e,0x3543a3,0xff414c,0x090d21}
local unpack=table.unpack or unpack
local function openDisplay(solo)
    local targets={}
    local w,h=PW*COLS,PH*ROWS
    if solo then
        local m=term.current()
        w,h=m.getSize()
        if w<26 or h<15 or not m.isColor() then error("An Advanced Computer with at least 26x15 text cells is required.",0) end
        targets[1]={m=m,w=w,h=h}
    else
        local names=settings.get(WALL_SETTING)
        if type(names)~="table" or #names~=COLS*ROWS then
            error("Run tape_video wallsetup on A first, or select Computer screen only.",0)
        end
        local used={}
        for i,name in ipairs(names) do
            local ok=type(name)=="string" and not used[name] and peripheral.getType(name)=="monitor"
            local m=ok and peripheral.wrap(name)
            if not m or not m.isColor() or not m.blit or not m.getPaletteColor then
                error("Monitor #"..i.." missing or not an available Advanced Monitor.",0)
            end
            targets[i]={m=m,name=name}
            used[name]=true
        end
    end
    local d={w=w,h=h,targets=targets,last={}}
    function d.restore()
        for _,q in ipairs(targets) do
            if q.old then pcall(function()
                for i=1,16 do q.m.setPaletteColor(2^(i-1),unpack(q.old.palette[i])) end
                if q.old.scale then q.m.setTextScale(q.old.scale) end
                q.m.setBackgroundColor(q.old.bg);q.m.setTextColor(q.old.fg)
                q.m.clear();q.m.setCursorPos(1,1)
                if q.m.setCursorBlink and q.old.blink then q.m.setCursorBlink(true) end
            end) end
        end
    end
    local ok,err=pcall(function()
        for i,q in ipairs(targets) do
            local m=q.m
            local old={bg=m.getBackgroundColor(),fg=m.getTextColor(),
                scale=not solo and m.getTextScale() or nil,palette={},
                blink=m.getCursorBlink and m.getCursorBlink()}
            for j=1,16 do old.palette[j]={m.getPaletteColor(2^(j-1))} end
            q.old=old
            if not solo then
                m.setTextScale(2.5)
                local ww,hh=m.getSize()
                if ww<PW or hh<PH then error("Monitor #"..i.." is too small.",0) end
                q.extra=ww==PW+1
                q.x=math.floor((ww-PW)/2);q.y=math.floor((hh-PH)/2)
            else q.x,q.y=0,0 end
            for j=1,16 do m.setPaletteColor(2^(j-1),palette[j]) end
            m.setBackgroundColor(colors.black);m.clear()
            if m.setCursorBlink then m.setCursorBlink(false) end
        end
    end)
    if not ok then d.restore();error(err,0) end

    local function drawRow(q,id,y,t,f,b)
        local k=id*128+y
        local row=d.last[k]
        if row and row[1]==t and row[2]==f and row[3]==b then return end
        q.m.setCursorPos(1+q.x,y+q.y)
        if q.extra then t,f,b=t..t:sub(-1),f..f:sub(-1),b..b:sub(-1) end
        q.m.blit(t,f,b)
        if q.extra then t,f,b=t:sub(1,-2),f:sub(1,-2),b:sub(1,-2) end
        d.last[k]={t,f,b}
    end
    function d.row(y,t,f,b)
        if solo then drawRow(targets[1],1,y,t,f,b);return end
        local r=math.floor((y-1)/PH)
        for c=0,COLS-1 do
            local id=r*COLS+c+1
            local a,z=c*PW+1,(c+1)*PW
            drawRow(targets[id],id,(y-1)%PH+1,t:sub(a,z),f:sub(a,z),b:sub(a,z))
        end
    end
    return d
end


local miniFont={
    A={14,17,17,31,17,17,17},B={30,17,17,30,17,17,30},C={15,16,16,16,16,16,15},
    D={30,17,17,17,17,17,30},E={31,16,16,30,16,16,31},F={31,16,16,30,16,16,16},
    G={15,16,16,19,17,17,15},H={17,17,17,31,17,17,17},I={31,4,4,4,4,4,31},
    J={7,2,2,2,18,18,12},K={17,18,20,24,20,18,17},L={16,16,16,16,16,16,31},
    M={17,27,21,21,17,17,17},N={17,25,21,19,17,17,17},O={14,17,17,17,17,17,14},
    P={30,17,17,30,16,16,16},Q={14,17,17,17,21,18,13},R={30,17,17,30,20,18,17},
    S={15,16,16,14,1,1,30},T={31,4,4,4,4,4,4},U={17,17,17,17,17,17,14},
    V={17,17,17,17,17,10,4},W={17,17,17,21,21,27,17},X={17,17,10,4,10,17,17},
    Y={17,17,10,4,4,4,4},Z={31,1,2,4,8,16,31},
    ["0"]={14,17,19,21,25,17,14},["1"]={4,12,4,4,4,4,14},["2"]={14,17,1,2,4,8,31},
    ["3"]={30,1,1,14,1,1,30},["4"]={2,6,10,18,31,2,2},["5"]={31,16,16,30,1,1,30},
    ["6"]={14,16,16,30,17,17,14},["7"]={31,1,2,4,8,8,8},["8"]={14,17,17,14,17,17,14},
    ["9"]={14,17,17,15,1,1,14},["/"]={1,1,2,4,8,16,16},["-"]={0,0,0,31,0,0,0},
}

-- The wall is 8 x 6 panels. Each cell has six individually addressed dots.
-- Keep the physical margins out of the hit map (some panels have a spare column).
local floor,min,max,abs=math.floor,math.min,math.max,math.abs
local function wallPoint(d,name,x,y)
    if not d then return end
    for i,q in ipairs(d.targets) do
        if q.name==name then
            x,y=x-q.x,y-q.y
            if q.extra and x==PW+1 then x=PW end
            if x<1 or x>PW or y<1 or y>PH then return end
            return ((i-1)%COLS*PW+x-1)*2, (floor((i-1)/COLS)*PH+y-1)*3+1
        end
    end
end
miniFont[":"]={0,4,4,0,4,4,0}
miniFont["."]={0,0,0,0,0,4,4}
miniFont["("]={2,4,8,8,8,4,2}
miniFont[")"]={8,4,2,2,2,4,8}
miniFont["+"]={0,4,4,31,4,4,0}
miniFont["&"]={12,18,20,8,21,18,13}
miniFont["%"]={17,2,4,4,8,16,17}
miniFont[">"]={16,8,4,2,4,8,16}

-- ComputerCraft mosaic characters store the bottom right dot as background.
-- Keep the main fill and the brightest edge when more than two inks meet.
local tileCache,cacheSize={},0
local inkWeight={["0"]=9,["4"]=8,["3"]=7,["5"]=6,["6"]=5,["2"]=4,["1"]=3,e=3,a=2}
local function tile(sig)
    local found=tileCache[sig]
    if found then return found end
    local dots,hits={},{}
    local main,edge,n,best=nil,nil,0,0
    for i=1,6 do
        local c=sig:sub(i,i)
        dots[i]=c
        hits[c]=(hits[c] or 0)+1
        if hits[c]>n then main,n=c,hits[c] end
    end
    local code=0
    if n<6 then
        for i=1,6 do
            local c=dots[i]
            local score=hits[c]*3+(inkWeight[c] or 0)
            if c~=main and score>best then edge,best=c,score end
        end
        for i=1,5 do if dots[i]==edge then code=code+2^(i-1) end end
        if dots[6]==edge then code=31-code;main,edge=edge,main end
    end
    local item={code==0 and " " or string.char(128+code),edge or main,main}
    if cacheSize>=4096 then tileCache,cacheSize={},0 end
    tileCache[sig]=item;cacheSize=cacheSize+1
    return item
end
local function canvas(d)
    local W,H=d.w*2,d.h*3
    local p={w=W,h=H}
    local rows,still,dirty,old,packed={},{},{},{},{}
    for y=0,H-1 do rows[y]=("f"):rep(W) end
    -- Track only the spans changed since the previous frame. Reuse the
    -- background and the packed blit strings for the rest of the picture.
    local function mark(r,x,z)
        local span=dirty[r]
        if span then span[1]=min(span[1],x);span[2]=max(span[2],z)
        else dirty[r]={x,z} end
    end
    local function rect(x,y,w,h,c)
        local a,z=max(0,floor(x)),min(W-1,floor(x+w-1))
        local t,b=max(0,floor(y)),min(H-1,floor(y+h-1))
        if z<a or b<t then return end
        local s=c:rep(z-a+1)
        for j=t,b do
            local r=rows[j]
            rows[j]=r:sub(1,a)..s..r:sub(z+2)
        end
        for k=floor(t/3),floor(b/3) do mark(k,a,z) end
    end
    p.rect=rect
    function p.line(x,y,u,v,c)
        local len=max(1,abs(u-x),abs(v-y))
        for i=0,len do rect(x+(u-x)*i/len+.5,y+(v-y)*i/len+.5,1,1,c) end
    end
    function p.disc(x,y,r,c)
        for v=-r,r do
            local dx=floor(math.sqrt(r*r-v*v))
            rect(x-dx,y+v,dx*2+1,1,c)
        end
    end
    function p.frame(x,y,w,h,c,s)
        s=s or 1
        rect(x,y,w,s,c);rect(x,y+h-s,w,s,c)
        rect(x,y+s,s,h-2*s,c);rect(x+w-s,y+s,s,h-2*s,c)
    end
    function p.text(x,y,label,c,s)
        s=s or 1
        label=label:upper()
        for i=1,#label do
            local glyph=miniFont[label:sub(i,i)]
            if glyph then
                for j,bits in ipairs(glyph) do
                    for k=0,4 do
                        if floor(bits/2^(4-k))%2==1 then rect(x+k*s,y+(j-1)*s,s,s,c) end
                    end
                end
            end
            x=x+6*s
        end
    end
    function p.center(x,y,label,c,s)
        p.text(floor(x-(#label*6-1)*(s or 1)/2),y,label,c,s)
    end
    function p.sample(x,y)
        return rows[y]:sub(x+1,x+1)
    end
    function p.snapshot()
        local picture={}
        for y=0,H-1 do picture[y]=rows[y] end
        return function()
            for y=0,H-1 do
                if rows[y]~=picture[y] then
                    rows[y]=picture[y];mark(floor(y/3),0,W-1)
                end
            end
        end
    end
    function p.freeze()
        for y=0,H-1 do still[y]=rows[y] end
    end
    function p.reset()
        for r in pairs(old) do
            local y=r*3
            rows[y],rows[y+1],rows[y+2]=still[y],still[y+1],still[y+2]
        end
    end
    function p.show()
        local nextDirty={}
        for r,v in pairs(dirty) do nextDirty[r]={v[1],v[2]} end
        for r,v in pairs(old) do mark(r,v[1],v[2]) end
        for r,span in pairs(dirty) do
            local u,v,w=rows[r*3],rows[r*3+1],rows[r*3+2]
            local first,last=floor(span[1]/2),floor(span[2]/2)
            local t,f,b={},{},{}
            local prev=packed[r]
            if not prev then first,last=0,d.w-1 end
            -- Distant moving gates often share a row. Copy unchanged
            -- runs between them from the previous frame, without repacking.
            local i=0
            for x=first,last,12 do
                local z=min(x+11,last)
                local left,right=x*2+1,z*2+2
                if prev and u:sub(left,right)==prev[4]:sub(left,right)
                    and v:sub(left,right)==prev[5]:sub(left,right)
                    and w:sub(left,right)==prev[6]:sub(left,right) then
                    i=i+1
                    t[i]=prev[1]:sub(x+1,z+1)
                    f[i]=prev[2]:sub(x+1,z+1)
                    b[i]=prev[3]:sub(x+1,z+1)
                else
                    for a=left,right,2 do
                        local glyph=tile(u:sub(a,a+1)..v:sub(a,a+1)..w:sub(a,a+1))
                        i=i+1
                        t[i],f[i],b[i]=glyph[1],glyph[2],glyph[3]
                    end
                end
            end
            local function join(parts,n)
                local s=table.concat(parts)
                if not prev then return s end
                return prev[n]:sub(1,first)..s..prev[n]:sub(last+2)
            end
            local text,fg,bg=join(t,1),join(f,2),join(b,3)
            if not prev or prev[1]~=text or prev[2]~=fg or prev[3]~=bg then
                d.row(r+1,text,fg,bg)
            end
            packed[r]={text,fg,bg,u,v,w}
        end
        old,dirty=nextDirty,{}
    end
    function p.bake()
        p.freeze();p.show();old={}
    end
    return p
end
local function sparkle(p,x,y,c)
    p.rect(x-2,y,5,1,c);p.rect(x,y-2,1,5,c)
end

local function isClient()
    return os.getComputerID()==(settings.get("tekkit_arcade.join_id") or JOIN_ID)
end
local speakers={}
local soundLevel=settings.get("skyline.sound.level","on")
local muted=settings.get("tekkit_arcade.mute",false) or soundLevel=="off"
local function refreshSpeakers()
    speakers={}
    local choice=settings.get("skyline.sound.speaker")
    for _,name in ipairs(peripheral.getNames()) do
        if peripheral.getType(name)=="speaker" and
            (not choice or choice=="all" or choice=="auto" or choice==name) and
            (not isClient() or not name:find("_",1,true)) then
            local s=peripheral.wrap(name)
            if s and s.playNote then speakers[#speakers+1]=s end
        end
    end
end
local function tone(note,voice,volume)
    if muted or not note or note<0 then return end
    for _,s in ipairs(speakers) do
        pcall(s.playNote,voice or "harp",(volume or .45)*(soundLevel=="quiet" and .45 or 1),note)
    end
end
local function toggleAudio()
    muted=not muted
    if not muted and soundLevel=="off" then
        soundLevel="on";settings.set("skyline.sound.level","on")
    end
    settings.set("tekkit_arcade.mute",muted);settings.save()
    tone(19)
end
local function audioLabel()
    return muted and "Muted" or (#speakers==0 and "No speaker" or "Sound on")
end
local function hit(list,x,y)
    if x then
        for _,b in ipairs(list) do
            if x>=b[1] and x<b[1]+b[3] and y>=b[2] and y<b[2]+b[4] then return b[5] end
        end
    end
end


-- Four little pixel landscapes, drawn once per page. All coordinates in
-- these scenes are relative to the inside of a 230 x 60 viewport.
local games={"Skyline Expedition","Neonpass Kart","Hyper Zero","Pulsebound"}
local accents={"4","2","3","5"}
local function landscape(p,id,x,y)
    local function box(a,b,w,h,c)
        p.rect(x+max(0,a),y+max(0,b),min(a+w,230)-max(0,a),min(b+h,60)-max(0,b),c)
    end
    local function line(a,b,u,v,c) p.line(x+a,y+b,x+u,y+v,c) end
    local function orb(a,b,r,c) p.disc(x+a,y+b,r,c) end
    local function stars(n,c)
        for i=1,n do box(i*73%226,(i*17+i*i*3)%23,1+i%2,1,c) end
    end
    local function city(floorY,base,window,seed)
        for j=0,22 do
            local a=j*10
            local h=5+((j*37+seed*j*j+seed)%24)
            box(a,floorY-h,9,h,base)
            if j%3==2 then box(a+4,floorY-h-6,1,7,base);box(a+4,floorY-h-7,1,1,"2") end
            for b=3,h-2,4 do
                if (b+j+seed)%3~=1 then box(a+2,floorY-h+b,2+j%4,1,window) end
            end
        end
    end
    local function ridge(b,c,seed)
        for i=0,229 do
            local t=abs((i+seed)%68-34)
            local h=floor(t*.6+4*math.sin(i*.22)+3*math.sin(i*.09))
            box(i,b-h,1,50-b+h,c)
        end
    end
    box(0,0,230,60,"b")
    if id==1 then
        box(0,0,230,60,"2");box(0,9,230,51,"1");box(0,22,230,38,"4")
        orb(156,25,20,"0")
        for i=0,7 do box(24+i*29,5+i*7%16,8+i,1,"6") end
        ridge(37,"c",5);ridge(45,"b",43)
        box(0,43,230,17,"9")
        for i=0,13 do box(132+i*31%38,43+i,15-i,1,i%3==0 and "0" or "4") end
        local function pine(a,b,h,c)
            box(a-1,b-h,2,h,c)
            for i=1,3 do
                local r=floor(h*(i+2)/16)
                for k=1,r do box(a-k,b-h+floor(h*(i-1)/5)+k,2*k+1,1,c) end
            end
        end
        for i=0,10 do pine(12+7*i,51,14+i*13%25,"b") end
        for i=0,4 do pine(191+i*7,53,20+i*7%19,"f") end
        box(0,47,114,13,"f");box(84,42,38,10,"f");box(85,42,37,2,"5")
        box(190,51,40,9,"f")
        for i=0,4 do line(101+i*5,45,95+i*5,53,"7") end
        -- A hiker looking out over a lake.
        box(99,28,8,14,"f");box(99,22,8,8,"f");box(101,22,6,6,"0")
        box(104,24,4,3,"f");box(99,28,8,3,"e");box(94,26,6,3,"e")
        box(87,27,8,2,"e");box(97,32,4,6,"1");box(102,39,2,3,"4")
        for i=0,2 do
            local a,b=132+11*i,10+i%2*4
            line(a,b,a+3,b+2,"b");line(a+3,b+2,a+6,b,"b")
        end
    elseif id==2 then
        box(0,0,230,27,"d");box(0,10,230,23,"a");box(0,17,230,16,"2")
        orb(91,16,14,"4")
        for i=0,3 do box(76,14+i*4,30,1,"2") end
        ridge(40,"c",12);ridge(48,"b",48)
        box(0,31,230,29,"f")
        for i=0,28 do
            local mid=91+floor(i*2.7+.5)
            local r=7+i*3
            local c=floor(i/5)%2==0 and "2" or "0"
            box(mid-r-5,31+i,2*r+10,1,c)
            box(mid-r,31+i,2*r,1,"7")
            if i%10<6 then box(mid-1,31+i,3,1,"4") end
        end
        for i=0,3 do
            local a=10+i*18
            box(a,27,9,10,"2")
            line(a+2,29,a+6,32,"0");line(a+6,32,a+2,35,"0")
        end
        for i=0,8 do line(3+i*8,57-i%4*3,14+i*8,54-i%4*3,"a") end
        -- Wide rear tyres, roll hoop, spoiler, exhaust.
        box(120,49,62,7,"f")
        box(120,39,12,15,"f");box(170,39,12,15,"f")
        box(136,31,30,14,"e");box(140,32,22,8,"f");box(144,33,12,2,"3")
        box(124,37,54,4,"f");box(124,37,54,2,"0")
        box(130,42,42,9,"e");box(135,45,32,6,"f")
        box(130,43,10,3,"4");box(162,43,10,3,"4")
        for i=0,3 do box(144+i*4,47,2,3,"8") end
        box(138,51,5,5,"1");box(159,51,5,5,"1")
    elseif id==3 then
        box(0,0,230,60,"d");box(0,0,230,16,"b");stars(36,"8")
        orb(178,19,17,"3");orb(172,15,14,"d")
        city(45,"b","9",13)
        box(0,44,230,16,"f")
        for i=0,9 do line(i*25,58,i*25+25,46,"d") end
        line(0,54,229,37,"3");line(0,58,229,41,"9")
        for i=0,6 do box(10+11*i,25+i*5%16,30+i*3,1,i%2==0 and "3" or "a") end
        -- Swept dart, twin thrusters and a glass canopy.
        for i=0,25 do
            local a=80+floor(i*.9)
            local w=8+floor((i<17 and i or 25-i)*5.5)
            box(a,13+i,w,1,i<16 and "0" or "9")
        end
        box(89,25,46,5,"d");box(120,23,20,5,"b");box(122,23,14,2,"3")
        line(102,35,181,30,"f");line(99,40,169,32,"0")
        box(74,21,16,5,"9");box(83,31,18,6,"9")
        box(43,22,40,2,"0");box(58,33,32,2,"3")
    else
        stars(46,"8")
        for i=0,44 do
            local h=5+(i*19+i*i*7)%29
            box(i*5,53-h,4,h,i%2==0 and "7" or "c")
            box(i*5,51-h,4,2,i%4==0 and "2" or "a")
        end
        box(0,51,230,9,"f");box(0,51,230,2,"5")
        for i=1,9 do line(i*23,53,i*23-5,59,"9") end
        for i,a in ipairs({54,147,207}) do
            local gap=i==2 and 17 or 32
            box(a-3,0,7,gap-12,"2");box(a-3,gap+12,7,51-gap-12,"2")
            box(a-1,0,3,gap-12,"c");box(a-1,gap+12,3,51-gap-12,"c")
            box(a-5,gap-13,11,3,"6");box(a-5,gap+10,11,3,"6")
            if i>1 then sparkle(p,x+a,y+gap,"4") end
        end
        for a=0,115 do
            local b=14+floor(21*math.sin((115-a)*.029)^2)
            box(a,b-1,1,3,a<48 and "9" or "3")
            if a>62 then box(a,b,1,1,"0") end
        end
        for i=-10,10 do
            local w=10-abs(i)
            box(119-w,14+i,w*2+1,1,i<0 and "0" or "5")
        end
        orb(120,14,5,"f");orb(122,13,2,"3")
        sparkle(p,x+92,y+9,"4");sparkle(p,x+180,y+20,"0")
    end
end

local function masthead(p,home)
    local box=p.rect
    box(0,0,512,288,"f")
    for j=0,35 do
        box((j*97)%506,3+j*13%280,2,1,"7")
    end
    -- Cabinet mark and two-tone wordmark
    box(14,26,30,7,"9");box(16,23,26,6,"3");box(22,14,4,10,"0")
    p.disc(24,12,6,"2");box(22,9,4,2,"6");box(33,19,6,4,"4")
    p.text(57,10,"TEKKIT","0",3);p.text(180,10,"ARCADE","3",3)
    p.text(328,15,home and "SELECT GAME" or "GAME SETUP","8")
    box(14,39,484,1,"7");box(14,39,94,1,"3")
    for i=0,4 do box(111+i*6,39,3,1,"9") end
end
local function equalizer(p,frame)
    for i=0,15 do
        local h=muted and 2 or 3+floor(17*abs(math.sin(i*.5+frame*.39)*math.cos(i*.32-frame*.44)))
        p.rect(420+i*5,30-h,3,h,muted and "7" or (i<8 and "3" or "a"))
    end
end
local function menuArt(p,home,title,items,game)
    masthead(p,home)
    local areas={}
    if home then
        for id=1,4 do
            local x,y=12+(id-1)%2*250,47+floor((id-1)/2)*101
            p.rect(x,y,238,94,"7");p.rect(x+2,y+2,234,90,"b")
            landscape(p,id,x+4,y+4)
            p.rect(x+4,y+4,26,15,"f")
            p.text(x+11,y+8,"0"..id,accents[id])
            p.center(x+119,y+72,games[id],"0",2)
            areas[id]={x,y,238,94,id}
        end
        areas[5]={222,250,120,21,5}
    else
        local c=accents[game] or "3"
        local left=14
        landscape(p,game or 1,left,54)
        p.rect(left,114,230,2,c)
        p.text(left,133,"PLAY  /  "..(game and ("0"..game) or "ARCADE"),c)
        local size=#title<=19 and 2 or 1
        p.text(left,150,title,"0",size)
        if game==4 then
            p.text(left,183,"10 STAGES / FLY THROUGH THE GATES","5")
            p.text(left,200,"HOLD SPACE UP / RELEASE DOWN","0")
            p.text(left,216,"P PAUSE    R RETRY    Q MENU","8")
        else
            p.text(left,192,"CHOOSE AN OPTION","8")
            p.text(left,209,"ENTER OR TAP TO CONFIRM","8")
        end
        for i=1,#items do
            areas[i]={258,55+(i-1)*36,240,31,i}
        end
    end
    areas[#items+1]={352,250,84,21,"mute"}
    areas[#items+2]={444,250,54,21,"back"}
    p.text(14,257,"W S / A D   MOVE    ENTER PLAY","8")
    return areas
end
local function menuFocus(p,areas,items,home,index,game)
    for i,b in ipairs(areas) do
        local active=i==index
        local x,y,w,h=b[1],b[2],b[3],b[4]
        local ink=accents[home and i or game] or "3"
        if home and i<=4 then
            if active then
                p.frame(x,y,w,h,ink,2)
                p.rect(x+2,y+65,w-4,27,ink)
                p.center(x+119,y+72,items[i],"f",2)
                p.rect(x+4,y+4,26,15,ink)
                p.text(x+11,y+8,"0"..i,"f")
            end
        else
            local footer=b[5]=="back" or b[5]=="mute" or (home and i==5)
            local label=b[5]=="back" and (home and "Q EXIT" or "Q BACK") or
                b[5]=="mute" and ("M "..audioLabel()) or items[i]
            p.rect(x,y,w,h,active and ink or "7")
            if footer then
                p.center(x+w/2,y+7,label,active and "f" or "0")
            else
                local size=#label<=16 and 2 or 1
                p.rect(x,y,25,h,active and "0" or "b")
                p.text(x+10,y+12,tostring(i),active and "f" or ink)
                p.text(x+34,y+floor((h-7*size)/2),label,active and "f" or "0",size)
            end
        end
    end
end

local thumbnails={}
local function thumbnail(id,width)
    local key=id*1000+width
    if thumbnails[key] then return thumbnails[key] end
    local source=canvas({w=115,h=20})
    landscape(source,id,0,0)
    local pic={}
    local dest=canvas({w=width,h=3,row=function(y,t,f,b) pic[y]={t,f,b} end})
    local remap={c="a",d="b",b="f"}
    for y=0,8 do
        for x=0,width*2-1 do
            local c=source.sample(floor((x+.5)*115/width),floor((y+.5)*60/9))
            dest.rect(x,y,1,1,remap[c] or c)
        end
    end
    dest.show()
    thumbnails[key]=pic
    return pic
end


local currentGame
local function terminalMenu(title,items,selected,footer,status)
    local home=title=="SELECT GAME"
    local w,h=term.getSize()
    local c=colors
    local shades={c.yellow,c.pink,c.cyan,c.lime}
    local regions={}
    term.setBackgroundColor(c.black);term.setTextColor(c.white);term.clear()
    local function draw(x,y,width,s,fg,bg)
        if y<1 or y>h or width<1 then return end
        term.setCursorPos(x,y);term.setTextColor(fg);term.setBackgroundColor(bg)
        term.write((s..(" "):rep(width)):sub(1,width))
    end
    draw(1,1,w,"  TEKKIT / ARCADE",c.black,c.cyan)
    if w>=35 then
        local device=menuWall and "WALL 48" or "COMPUTER"
        draw(w-11,1,12,"  "..device,c.white,c.blue)
    end
    draw(2,3,w-2,title,c.white,c.black)
    local step=min(2,max(1,floor((h-7)/#items)))
    local start=4+max(0,floor((h-7-step*#items)/2))
    local grid=home and w>=49 and h>=18 and term.blit
    for i,name in ipairs(items) do
        local mark=selected==i
        local y=start+(i-1)*step
        local accent=shades[home and i or currentGame] or c.cyan
        local fg,bg=mark and c.black or c.white, mark and accent or c.gray
        if grid and i<=4 then
            local width=floor((w-3)/2)
            local x=2+(i-1)%2*(width+1)
            y=4+floor((i-1)/2)*5
            for n,row in ipairs(thumbnail(i,width)) do
                term.setCursorPos(x,y+n-1);term.blit(unpack(row))
            end
            draw(x,y+3,width,i..(mark and " > " or "   ")..name,fg,bg)
            regions[i]={x,y,width,4,i}
        else
            if grid then y=h-5 end
            draw(2,y,3," "..i,mark and c.black or accent,mark and c.white or c.blue)
            draw(5,y,w-5,(mark and "> " or "  ")..name,fg,bg)
            regions[i]={2,y,w-2,1,i}
        end
    end
    local split=max(15,floor(w*.56))
    local back=selected==#items+2
    local audio=selected==#items+1
    draw(2,h-3,split-2," M "..audioLabel(),audio and c.black or c.white,audio and c.cyan or c.gray)
    draw(split+1,h-3,w-split-1,home and " Q Exit" or " Q Back",back and c.black or c.white,back and c.cyan or c.gray)
    regions[#items+1]={2,h-3,split-2,1,"mute"}
    regions[#items+2]={split+1,h-3,w-split-1,1,"back"}
    draw(2,h-1,w-1,w>=40 and "W S / A D  Move    Enter / Click  Play" or "WASD  Enter / Click",c.lightGray,c.black)
    draw(1,h,w,status or footer or "",status and c.orange or c.lightGray,c.black)
    term.setTextColor(c.white);term.setCursorPos(1,h)
    return regions
end

local menuTune={12,-1,16,19,7,-1,14,-1,9,16,-1,21,5,-1,14,16,
                12,-1,19,16,7,14,-1,19,9,-1,16,14,5,12,-1,-1}
local menuBeat=0
local function prompt(title,items,footer,initial)
    local home=title=="SELECT GAME"
    local selected=initial or 1
    local screen,buttons,art,resetPage,problem
    local frame,column=0,0
    local function wallConnect()
        art=nil
        if isClient() then closeMenuWall();problem="Client B / wall controlled by A";return end
        if not menuWall then
            local ok,d=pcall(openDisplay,false)
            if not ok then problem=tostring(d);return end
            menuWall=d
        end
        problem=nil
    end
    local function renderWall(changed)
        if not art then
            art=canvas(menuWall)
            buttons=menuArt(art,home,title,items,currentGame)
            resetPage=art.snapshot()
            changed=true
        end
        art.reset()
        if changed then
            resetPage()
            menuFocus(art,buttons,items,home,selected,currentGame)
            art.bake()
        end
        equalizer(art,frame)
        if home then
            local pulse=frame%8
            if pulse<3 then sparkle(art,160+2*pulse,98,"0") end
            art.rect(396,94,10,3,pulse<4 and "4" or "1")
            art.rect(428,94,10,3,pulse<4 and "4" or "1")
            art.rect(29+(frame*13)%49,175,17,1,"3")
            if pulse<4 then sparkle(art,413,169,"0") end
        end
        local b=buttons[selected]
        local x,y,w=b[1],b[2],b[3]
        local trail=(frame*5)%(w-14)
        art.rect(x+trail,y,14,2,"0")
        art.show()
    end
    local function render(changed)
        if menuWall then
            local ok,err=pcall(renderWall,changed)
            if not ok then
                closeMenuWall();art=nil
                problem="Wall offline / "..tostring(err)
                changed=true
            end
        end
        if changed then screen=terminalMenu(title,items,selected,footer,problem) end
    end
    refreshSpeakers()
    wallConnect()
    render(true)
    local timer=os.startTimer(.15)
    local shortcuts={keys.one,keys.two,keys.three,keys.four,keys.five}
    while true do
        local e,a,x,y=os.pullEvent()
        local action,redraw
        local prev=selected
        if e=="timer" and a==timer then
            frame=frame+1
            if frame%2==1 then
                tone(menuTune[menuBeat%#menuTune+1],menuBeat%4==0 and "bass" or "harp",.22)
                menuBeat=menuBeat+1
            end
            render(false)
            timer=os.startTimer(.15)
        elseif e=="key" and (not x or a==keys.w or a==keys.s or a==keys.up or a==keys.down) then
            if a==keys.q or a==keys.escape or a==keys.backspace then action="back"
            elseif a==keys.m then action="mute"
            elseif a==keys.enter or a==keys.space or a==keys.numPadEnter then action=screen[selected][5]
            elseif a==keys.w or a==keys.up or a==keys.s or a==keys.down then
                local down=a==keys.s or a==keys.down
                local grid=home and (menuWall or screen[1][4]>1)
                if grid and selected<=4 then
                    column=(selected-1)%2
                    if down then selected=selected<=2 and selected+2 or 5
                    else selected=selected>2 and selected-2 or 7 end
                elseif grid and selected==5 and not down then selected=3+column
                elseif grid and selected==7 and down then selected=1+column
                else selected=selected+(down and 1 or -1) end
            elseif a==keys.a or a==keys.left or a==keys.d or a==keys.right then
                local delta=(a==keys.a or a==keys.left) and -1 or 1
                if home and selected<=4 then
                    selected=selected+(selected%2==1 and 1 or -1)
                elseif selected>#items then
                    selected=selected==#items+1 and #items+2 or #items+1
                else selected=selected+delta end
            else
                for i,key in ipairs(shortcuts) do if key==a and items[i] then action=i end end
            end
        elseif e=="mouse_scroll" then selected=selected+a
        elseif e=="mouse_click" and a==1 then action=hit(screen,x,y)
        elseif e=="monitor_touch" and menuWall then action=hit(buttons,wallPoint(menuWall,a,x,y))
        elseif e=="term_resize" then redraw=true
        elseif e=="peripheral" or e=="peripheral_detach" then
            refreshSpeakers()
            if e=="peripheral_detach" and menuWall then
                for _,q in ipairs(menuWall.targets) do
                    if q.name==a then closeMenuWall();break end
                end
            end
            if not menuWall then wallConnect() end
            redraw=true
        end
        selected=(selected-1)%(#items+2)+1
        if action=="mute" then toggleAudio();redraw=true
        elseif action then
            os.cancelTimer(timer)
            if action=="back" then tone(6,"bass");return nil end
            tone(19);return action
        end
        if selected~=prev then tone(10+(selected*2)%12);redraw=true end
        if redraw then render(true) end
    end
end


-- Pulsebound. Each digit specifies the height of a gate, from 1 (high)
-- to 9 (low). Gates cross the pilot on exact beats of the score.
-- name, ticks/beat, beats/gate, horizontal speed, opening, colors, melody, gates
local stages={
    {"First Light",10,4,5,116,"d","b","3",{12,16,19,16,9,14,16,19},
     "53467534653"},
    {"Rose Transit",10,4,5.5,110,"c","b","2",{9,12,16,19,12,16,21,19},
     "5367357447635"},
    {"Sunken Radio",9,4,6,104,"9","b","5",{7,10,14,17,14,10,17,19},
     "536727435873654"},
    {"Solar Steps",9,4,6.5,98,"c","7","4",{5,9,12,16,17,16,12,9},
     "5286247364827356"},
    {"Blue Static",8,4,7,92,"d","b","3",{10,14,17,22,17,14,12,17},
     "537286352784625837"},
    {"Prism Rain",8,4,7.5,86,"a","b","6",{7,12,15,19,22,19,15,12},
     "57428367283518276354"},
    {"Night Signal",8,3,8,80,"9","7","4",{8,11,15,20,18,15,11,15},
     "528372846273581738269435"},
    {"Red Shift",8,3,8.5,74,"c","b","1",{9,12,16,21,19,16,14,12},
     "57283628175483627492638165"},
    {"Ion Garden",7,3,9,68,"d","7","5",{12,15,19,22,24,19,17,15},
     "53682746182735294738615283745"},
    {"Afterglow",7,3,9.5,62,"a","b","4",{12,16,19,24,21,19,16,14},
     "528374819263827354918372617482935"}
}
local ceiling,rail,pilotX=51,223,96
local function course(level)
    local s=stages[level]
    local m={name=s[1],beat=s[2],interval=s[3]*s[2],speed=s[4],gap=s[5],
        sky=s[6],shade=s[7],light=s[8],melody=s[9],gates={}}
    for b=1,#s[10] do
        local tick=6*m.beat+(b-1)*m.interval
        local height=137+(tonumber(s[10]:sub(b,b))-5)*10
        local swing=level>=8 and b%2==0 and 2*(level-6) or 0
        local inset=9+swing+m.gap/2
        height=max(ceiling+inset,min(rail-inset,height))
        m.gates[b]={time=tick,x=tick*m.speed,center=height,swing=swing}
        m.length=tick+3*m.beat
    end
    return m
end
local function gateY(g,tick)
    return g.center+floor(.5+g.swing*math.sin((tick-g.time)*.14))
end
local function startStage(r,level)
    r.level,r.map=level,course(level)
    r.tick,r.y,r.velocity=0,137,0
    r.phase,r.wait,r.paused="ready",30,false
    r.next,r.sync,r.flash=1,0,0
    r.trail={r.y}
end
local function newRun()
    local r={misses=0}
    startStage(r,1)
    return r
end
local function inputRun(r,action)
    if action=="rise" or action=="sink" then r.held=action=="rise";return end
    if action=="mute" then toggleAudio();return end
    if r.phase=="win" then
        if action=="accept" or action=="retry" then r.misses=0;startStage(r,1) end
    elseif action=="retry" then startStage(r,r.level)
    elseif action=="pause" then r.paused=not r.paused;tone(r.paused and 8 or 15)
    elseif action=="accept" then
        if r.paused then r.paused=false
        elseif r.phase=="crash" then startStage(r,r.level) end
    end
end
local function tickRun(r)
    if r.paused or r.phase=="win" then return end
    if r.phase~="run" then
        r.wait=r.wait-1
        if r.wait>0 then
            if r.phase=="clear" and r.wait%5==1 then tone(22-floor(r.wait/5)*2) end
            return
        end
        if r.phase=="crash" then startStage(r,r.level);return end
        if r.phase=="clear" then
            if r.level==#stages then r.phase="win";tone(24)
            else startStage(r,r.level+1) end
            return
        end
        r.phase="run"
    end
    local m=r.map
    local beat=floor(r.tick/m.beat)
    if r.tick%m.beat==0 then tone(m.melody[beat%8+1],beat%4==0 and "bass" or "harp",.3) end
    r.tick=r.tick+1
    r.flash=max(0,r.flash-1)
    -- Approach either vertical speed smoothly. The two rails are safe.
    r.velocity=.55*r.velocity+(r.held and -2.7 or 2.7)
    r.y=r.y+r.velocity
    if r.y<ceiling+10 or r.y>rail-10 then
        r.y=max(ceiling+10,min(rail-10,r.y));r.velocity=0
    end
    local trail=r.trail
    trail[#trail+1]=r.y
    if #trail>math.ceil(pilotX/m.speed)+2 then table.remove(trail,1) end
    local gate=m.gates[r.next]
    if gate then
        local distance=gate.x-r.tick*m.speed
        local offset=abs(r.y-gateY(gate,r.tick))
        if abs(distance)<=16 and offset>m.gap/2-7 then
            r.phase,r.wait="crash",15;r.misses=r.misses+1
            tone(2,"bass",.8)
        elseif r.tick==gate.time and offset<=11 then
            r.sync=r.sync+1;r.flash=6;tone(23,"harp",.45)
        elseif distance< -16 then r.next=r.next+1 end
    end
    if r.tick>=m.length then r.phase,r.wait="clear",22;tone(16) end
end


local function horizon(p,r)
    local box,line=p.rect,p.line
    local m,lv=r.map,r.level
    box(0,0,512,288,"f")
    box(0,44,512,152,"b")
    box(0,102,512,85,m.shade)
    box(0,123,512,63,m.sky)
    box(0,153,512,34,m.light)
    for i=1,84 do
        local x,y=(i*173+lv*64)%510,50+(i*37+i*i)%65
        if i%11==0 then sparkle(p,x,y,"0") else box(x,y,1+i%2,1,i%3==0 and "8" or "d") end
    end
    local sun=lv%2==1 and 354 or 170
    p.disc(sun,108,52,m.sky);p.disc(sun,108,46,m.light)
    p.disc(sun,108,39,"0")
    for j=0,6 do
        local a=math.floor(math.sqrt(39^2-(j*6)^2))
        box(sun-a,108+j*6,2*a+1,j+1,m.light)
    end
    if lv%3==0 then p.disc(sun-13,96,31,m.sky) end
    for i=-1,1 do
        line(sun-83,128+i,sun+82,88+i,i==0 and "0" or m.light)
    end
    for j=1,9 do
        local x,y=(j*77+lv*49)%478,68+j*23%64
        line(x,y,x+19,y-8,"8")
        box(x+19,y-9,3,2,"0")
    end
    for layer=1,2 do
        local base=layer==1 and 175 or 193
        local fill=layer==1 and m.shade or "f"
        local edge=layer==1 and m.sky or "7"
        if lv%2==0 or layer==2 then
            for i=0,42 do
                local x=i*12
                local h=12+((i*37+i*i*lv+lv*5)%41)
                local y=base-h
                box(x,y,12,h,fill);box(x,y,2,h,edge)
                if i%4==0 then box(x+5,y-7,1,7,fill);box(x+5,y-8,1,1,"2") end
                for j=y+4,base-3,5 do
                    if (i+j)%3~=0 then box(x+4,j,4,1,(i+j)%7==0 and m.light or edge) end
                end
            end
        else
            for x=0,511 do
                local h=12+floor(abs((x+lv*21)%119-60)*.78+math.sin(x*.17)*5+3*math.sin(x*.4))
                box(x,base-h,1,h,fill);box(x,base-h,1,3,m.sky)
            end
        end
    end
    box(0,180,512,26,"f")
    for x=0,510,8 do box(x,179-(x*17%9),6,1,"7") end
    box(0,ceiling-4,512,4,m.light)
    box(0,rail,512,4,m.light);box(0,rail+4,512,4,m.sky)
    box(0,231,512,24,m.shade)
    for i=0,30 do
        local x=i*18
        line(x,231,x+floor((x-256)*.17),253,m.sky)
    end
    for _,y in ipairs({234,239,247}) do box(0,y,512,1,m.sky) end
    box(0,252,512,5,"f")
    -- Header, stage sequence and level progress.
    p.text(12,9,("LV %02d"):format(lv),m.light,2)
    p.text(92,9,m.name,"0",2)
    for i=1,#stages do
        box(352+(i-1)*15,10,11,12,i<lv and "5" or i==lv and m.light or "7")
    end
    box(12,32,488,4,"7")
    box(0,257,512,1,"7")
    p.text(12,269,"SPACE UP / RELEASE DOWN","0")
    p.text(173,269,"P PAUSE","8");p.text(261,269,"R RETRY","8")
    p.text(433,269,"Q  MENU","8")
end
local function runSurface(display,large,r)
    local p=canvas(display)
    local box=p.rect
    local W,H=p.w,p.h
    local function X(a) return floor(a*W/512+.5) end
    local function Y(a) return floor(a*H/288+.5) end
    local m=r.map
    local top,bottom=Y(ceiling),Y(rail)
    if large then horizon(p,r)
    else
        box(0,0,W,H,"f");box(0,top,W,bottom-top,"b")
        p.disc(floor(.7*W),floor(.32*H),max(3,Y(34)),m.light)
        for i=1,20 do
            local x=i*79%W
            box(x,top+i*19%max(2,Y(60)),1,1,"8")
            local h=Y(20+i*17%38)
            box(x,bottom-h,4,h,"7");box(x+1,bottom-h+1,1,1,m.sky)
        end
        box(0,bottom,W,H-bottom-3,m.shade)
        box(0,top-1,W,1,m.light);box(0,bottom,W,1,m.light)
    end
    p.bake()
    local function gate(g,dx)
        local x=X(pilotX+dx)
        local goal=gateY(g,r.tick)
        local y1,y2=Y(goal-m.gap/2),Y(goal+m.gap/2)
        if large then
            local function column(y,h,cap,dir)
                if h<=0 then return end
                -- Twin light pipes in a dark casing, capped with warning lights.
                box(x-8,y,17,h,"f")
                box(x-6,y,13,h,"c")
                box(x-6,y,2,h,"2");box(x+5,y,2,h,"2")
                for t=6,h-9,11 do box(x-2,y+t,5,3,"a") end
                local base=dir==1 and cap-9 or cap
                box(x-11,base,23,9,"2")
                box(x-8,base+2,17,5,"f")
                box(x-5,base+3,11,3,g.swing>0 and "4" or "6")
                box(x-10,dir==1 and cap-2 or cap,21,2,"0")
            end
            column(top,y1-top,y1,1);column(y2,bottom-y2,y2,-1)
        else
            box(x-1,top,3,y1-top,"2");box(x-1,y2,3,bottom-y2,"2")
            box(x-2,y1-1,5,1,"6");box(x-2,y2,5,1,"6")
        end
        if dx>0 then
            local gy=Y(goal)
            if large then
                local size=5+floor(1.7*math.sin(r.tick*.35))
                for i=-size,size do
                    local a=size-abs(i)
                    box(x-a,gy+i,2*a+1,1,i<0 and "0" or "4")
                end
                box(x-1,gy-1,3,3,"1")
            else box(x,gy,1,1,"4") end
        end
    end
    -- The ribbon is built from recorded positions, including any simulation
    -- steps between rendered frames. It follows turns and fades off the left.
    local function ribbon()
        local trail=r.trail
        for i=2,#trail do
            local distance=(#trail-i)*m.speed
            local a=X(pilotX-distance-m.speed)
            local b=X(pilotX-distance)
            local prev,cur=Y(trail[i-1]),Y(trail[i])
            local ink=distance>69 and m.sky or m.light
            for x=a,b do
                local y=floor(prev+(cur-prev)*(x-a)/max(1,b-a)+.5)
                if large then
                    local rad=distance>60 and 1 or 2
                    box(x,y-rad-1,1,rad*2+3,m.shade)
                    box(x,y-rad,1,rad*2+1,ink)
                    if distance<40 then box(x,y,1,1,"0") end
                else box(x,y,1,1,ink) end
            end
        end
    end
    local function comet()
        local x,y=X(pilotX),Y(r.y)
        if r.phase=="crash" then
            for i=1,12 do
                local t=18-r.wait
                box(x+X(t*2*math.cos(i*2.4)),y+Y(t*2*math.sin(i*2.4)),max(1,X(4)),max(1,Y(4)),i%2==0 and "1" or "0")
            end
            return
        end
        local radius=max(2,Y(10))
        for i=-radius,radius do
            local w=floor((radius-abs(i))*1.12)
            box(x-w,y+i,2*w+1,1,i<=0 and "0" or m.light)
        end
        if large then
            p.disc(x+1,y,5,"f");p.disc(x+3,y+floor(r.velocity*.4),2,m.light)
            if r.flash>0 then
                sparkle(p,x+18,y-19+r.flash,"4");sparkle(p,x-19,y-14,"0")
            end
        else box(x,y,1,1,"f") end
    end
    local slot=floor(display.w/4)
    local function btn(s) return (s..(" "):rep(slot)):sub(1,slot) end
    local function strip(y,s,ink,bg)
        local w=display.w
        local text=(s..(" "):rep(w)):sub(1,w)
        display.row(y,text,ink:rep(w),bg:rep(w))
    end
    local labels={ready="GET READY",crash="TRY AGAIN",paused="PAUSED",clear="STAGE CLEAR",win="ALL 10 CLEAR"}
    local function paint()
        p.reset()
        local progress=r.tick/m.length
        local phase=r.paused and "paused" or r.phase
        local label=labels[phase]
        local sub=phase=="win" and ("RETRIES "..r.misses.."   /   ENTER REPLAY") or
            phase=="paused" and "P OR TAP TO RESUME" or phase=="ready" and "HOLD SPACE UP / RELEASE DOWN" or
            phase=="clear" and ("STARS "..r.sync.." / "..#m.gates) or "RESTARTING STAGE"
        if large then
            box(12,32,floor(488*progress),4,m.light)
            p.text(267,12,("STARS %02d/%02d"):format(r.sync,#m.gates),"4")
            p.text(345,269,muted and "M MUTED" or "M SOUND",muted and "8" or m.light)
            local pulse=r.tick%m.beat<2 and "0" or m.light
            box(0,rail,512,1,pulse);box(0,ceiling-1,512,1,pulse)
        end
        ribbon()
        for i=max(1,r.next-1),#m.gates do
            local g=m.gates[i]
            local dx=g.x-r.tick*m.speed
            if dx>512-pilotX+12 then break end
            if dx>= -pilotX-12 then gate(g,dx) end
        end
        comet()
        if large and label then
            box(104,101,304,58,"f");p.frame(104,101,304,58,m.light,2)
            p.center(256,111,label,"0",3)
            p.center(256,141,sub,m.light)
        end
        p.show()
        if not large then
            strip(1,(" %02d/10  %s  %d%%"):format(r.level,m.name:upper(),floor(100*progress)),"f",m.light)
            local hint=" Hold Space UP / Let go DOWN"
            if display.w>=42 then hint=hint.."    Stars "..r.sync.."/"..#m.gates end
            strip(2,label and (" "..label.." / "..sub) or hint,"0","f")
            local footer
            if display.w>=36 then
                footer=btn(" P Pause")..btn(" R Retry")..btn(muted and " M Muted" or " M Sound")..btn(" Q Menu")
            else footer=btn(" P")..btn(" R")..btn(" M")..btn(" Q") end
            strip(display.h,footer,"0","7")
        end
    end
    return paint
end


local function pulseLoop(screen,wall)
    local r=newRun()
    local small,big,lastMap
    local function draw()
        if r.map~=lastMap then
            small=runSurface(screen,false,r)
            if wall then big=runSurface(wall,true,r) end
            lastMap=r.map
        end
        small()
        if big then big() end
    end
    local function now()
        return os.epoch and os.epoch("utc") or os.clock()*1000
    end
    local function action(e,a,x,y)
        if e=="key_up" and a==keys.space then return "sink" end
        if e=="key" then
            if a==keys.q or a==keys.escape or a==keys.backspace then return "back" end
            if a==keys.r then return "retry" end
            if a==keys.p then return "pause" end
            if a==keys.m then return "mute" end
            if a==keys.space then return "rise" end
            if a==keys.enter then return "accept" end
        elseif e=="mouse_click" and a==1 then
            if y==screen.h then
                return ({"pause","retry","mute","back"})[min(4,1+floor((x-1)/floor(screen.w/4)))]
            end
            return "accept"
        elseif e=="monitor_touch" then
            local u,v=wallPoint(wall,a,x,y)
            if not u then return end
            if v>=258 then
                if u>=416 then return "back" end
                if u>=330 then return "mute" end
                if u>=245 then return "retry" end
                if u>=157 then return "pause" end
            end
            return "accept"
        end
    end
    draw()
    local timer=os.startTimer(.05)
    local anchor=now()
    while true do
        local e,a,x,y=os.pullEvent()
        if e=="timer" and a==timer then
            local stamp=now()
            local count=min(3,max(1,floor((stamp-anchor)/50)))
            anchor=max(anchor+count*50,stamp-45)
            timer=os.startTimer(.05)
            if not r.paused and r.phase~="win" then
                local phase=r.phase
                for i=1,count do tickRun(r) end
                if phase=="run" or phase=="crash" or phase~=r.phase then draw() end
            end
        elseif e=="peripheral" or e=="peripheral_detach" then
            refreshSpeakers()
            if wall and e=="peripheral_detach" then
                for _,q in ipairs(wall.targets) do
                    if q.name==a then
                        if wall==menuWall then closeMenuWall() else wall.restore() end
                        wall=nil;big=nil;break
                    end
                end
            end
        elseif e=="term_resize" then
            os.cancelTimer(timer);return
        else
            local command=action(e,a,x,y)
            if command=="back" then os.cancelTimer(timer);return end
            if command and not (e=="key" and x==true and command~="rise") then
                inputRun(r,command)
                if command~="rise" and command~="sink" then draw() end
            end
        end
    end
end
local function playPulse(mode)
    refreshSpeakers()
    local screen,wall
    local ok,err=pcall(function()
        screen=openDisplay(true)
        if mode~="terminal" and not isClient() then
            wall=menuWall
            if not wall then
                local connected,d=pcall(openDisplay,false)
                if connected then wall=d end
            end
        end
        pulseLoop(screen,wall)
    end)
    if screen then screen.restore() end
    if wall and wall~=menuWall then wall.restore() end
    if menuWall and wall then menuWall.last={} end
    if not ok then error(err,0) end
end

local function launch(game,...)
    if game=="skyline" then return playSkyline(...) end
    if game=="kart" then return playKart(...) end
    if game=="zero" then return playZero(...) end
    if game=="pulse" then return playPulse(...) end
    error("Unknown game.",0)
end
if original[1]=="skyline" or original[1]=="kart" or original[1]=="zero" or original[1]=="pulse" then
    launch(original[1],(table.unpack or unpack)(original,2));return
elseif original[1]=="sound" then
    playSkyline((table.unpack or unpack)(original));return
end

local function peerIds()
    return settings.get("tekkit_arcade.host_id") or HOST_ID,settings.get("tekkit_arcade.join_id") or JOIN_ID
end
local function changeIds()
    local h,j=peerIds()
    local which=prompt("CHANGE COMPUTER IDS",{"Host ID: "..h,"Join ID: "..j,"Restore defaults"},"Enter IDs only on this screen.")
    if which==3 then settings.unset("tekkit_arcade.host_id");settings.unset("tekkit_arcade.join_id");settings.save();return end
    if not which then return end
    term.clear();term.setCursorPos(1,1)
    local old=which==1 and h or j
    write("New ID (Enter keeps "..old.."): ")
    local raw=read()
    if raw=="" or raw:lower()=="q" then return end
    local n=tonumber(raw)
    if not n or n%1~=0 or n<0 or n>=2147483648 or n==(which==1 and j or h) then
        print("Invalid or already assigned ID.");sleep(1.5);return
    end
    settings.set(which==1 and "tekkit_arcade.host_id" or "tekkit_arcade.join_id",n);settings.save()
end
local function getRole(title)
    while true do
        local h,j=peerIds()
        local choice=prompt("2 PLAYERS / "..title,{"Host "..h.." / Target "..j,"Join "..j.." / Target "..h,"Change IDs"},"A="..h.."  B="..j)
        if not choice then return end
        if choice==3 then changeIds()
        else
            local role,id=choice==1 and "host" or "join",choice==1 and j or h
            if id==os.getComputerID() then
                print("Target is your own ID. Use Change IDs.");sleep(1.5)
            else return role,id end
        end
    end
end
local function chooseCourse()
    return prompt("SELECT TRACK",{"Neonpass","Frost Ridge","Night Harbor"},
        "Neon mountains / Snow & ice / Harbor lights")
end
local function note(message)
    term.setBackgroundColor(colors.black);term.setTextColor(colors.white);term.clear();term.setCursorPos(1,1)
    print(message);print();print("Press a key or click to return to the menu.")
    while true do
        local e,a=os.pullEvent()
        if e=="key" or (e=="mouse_click" and a==1) then return end
    end
end
local function safe(game,...)
    if game~="pulse" or (...)=="terminal" then closeMenuWall() end
    local ok,err=pcall(launch,game,...)
    if not ok then
        closeMenuWall()
        if tostring(err):find("Terminated",1,true) then error(err,0) end
        note(tostring(err))
    end
end
local zeroTracks={{"Metro Dawn","Crystal Valley","Solar Desert","Neon Bay","Sky Bridge"},
 {"Metro Storm","Glacier Ring","Iron Harbor","Red Rift","Orbital Gate"},
 {"Metro Midnight","Magnetic Ice","Dune Maelstrom","Void Harbor","Nova Citadel"}}
local function chooseMachine()
    return prompt("HOVERCRAFT",{"Azure Jet - Balance","Volt Fox - Acceleration","Crimson Ray - Speed","Emerald Bull - Armor"},"Four original hovercraft types")
end
local function zeroSetup()
    local kind=prompt("HYPER ZERO / MODE",{"Single race","Grand Prix (5 races)","Time trial (no AI)"},"5 laps per track")
    if not kind then return end
    local league=prompt("LEAGUE",{"Knight","Queen","King"},"5 original tracks each")
    if not league then return end
    local route=1
    if kind~=2 then route=prompt("TRACK",zeroTracks[league],"Press Enter after finishing to race again.");if not route then return end end
    local machine=chooseMachine();if not machine then return end
    local diff=prompt("DIFFICULTY",{"Beginner","Standard","Expert","Master"},"AI speed and challenge")
    if not diff then return end
    return (league-1)*5+route,machine,diff,kind==2 and league or kind==3 and -1 or 0
end
local function arcade()
    local focus=1
    while true do
        currentGame=nil
        local h,j=peerIds()
        local pick=prompt("SELECT GAME",{games[1],games[2],games[3],games[4],"Test speakers"},
            "ID "..os.getComputerID().."   /   Host "..h.."   Client "..j,focus)
        if not pick then return end
        focus,currentGame=pick,pick
        if pick==4 then
            local mode=prompt("PULSEBOUND",menuWall and {"Play on wall","Computer only"} or {"Play on computer"},
                "Ten stages / Auto advance / Retry this stage")
            if mode then safe("pulse",mode==1 and menuWall and "solo" or "terminal") end
        elseif pick==5 then
            closeMenuWall();term.clear();term.setCursorPos(1,1)
            local ok,err=pcall(playSkyline,"sound","test")
            if ok then note("Speaker test complete.")
            elseif not tostring(err):find("Terminated",1,true) then note(tostring(err)) end
        else
            local game=({"skyline","kart","zero"})[pick]
            local title=({"SKYLINE EXPEDITION","NEONPASS KART","HYPER ZERO"})[pick]
            local mode=prompt(title,{"Solo","2 Players","Computer screen only"},"Solo on A uses the saved 48-monitor wall.")
            if mode==1 or mode==3 then
                local m=mode==1 and "solo" or "terminal"
                if game=="zero" then
                    local route,car,diff,cup=zeroSetup()
                    if route then safe(game,m,route,car,diff,cup) end
                else
                    local route=game=="kart" and chooseCourse() or (game~="kart" and 1)
                    if route then safe(game,m,tostring(route)) end
                end
            elseif mode==2 then
                local role,id=getRole(title)
                if role then
                    if game=="zero" then
                        if role=="host" then
                            local route,car,diff,cup=zeroSetup()
                            if route then safe(game,role,id,route,car,diff,cup) end
                        else
                            local car=chooseMachine()
                            if car then safe(game,role,id,car) end
                        end
                    elseif game=="kart" and role=="host" then
                        local route=chooseCourse()
                        if route then safe(game,role,tostring(id),tostring(route)) end
                    else safe(game,role,tostring(id)) end
                end
            end
        end
    end
end
local ok,err=pcall(arcade)
closeMenuWall()
term.setBackgroundColor(colors.black);term.setTextColor(colors.white)
term.clear();term.setCursorPos(1,1)
if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
