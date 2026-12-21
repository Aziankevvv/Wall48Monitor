-- Skyline Sprint: CC:Tweaked 1.89+, local wall platformer.
local args={...}
local WALL_SETTING="tape_video.wall48"
local PW,PH,COLS,ROWS=32,16,8,6
local WIDTH,GROUND,FINISH=426,35,410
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
local starter={x=4,y=GROUND-5}
local PLAYER_W,PLAYER_H=3,5
local Game={}
function Game.new()
    local s={x=starter.x,y=starter.y,v=0,ground=true,face=1,t=0,coins=0,total=0,deaths=0,
        at=1,jump=0,coyote=0,phase="ready",coinsAt={},bugs={},flash=0}
    local function coin(x,y)
        s.coinsAt[#s.coinsAt+1]={x=x,y=y,taken=false}
    end
    for _,p in ipairs(pads) do
        for x=p[1]+1,p[1]+p[3]-1,3 do coin(x,p[2]-2) end
    end
    for _,g in ipairs(pits) do
        coin(g[1]-1,31);coin(math.floor((g[1]+g[2])/2),27);coin(g[2]+1,31)
    end
    s.total=#s.coinsAt
    for _,e in ipairs(enemies) do
        s.bugs[#s.bugs+1]={x=e[1],a=e[1],b=e[2],d=1,alive=true}
    end
    return s
end

local function retry(s)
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
    return top
end

function Game.tick(s,dt,move,shared)
    if s.phase~="play" then return end
    s.t=s.t+dt;s.flash=math.max(0,s.flash-dt)
    if s.ground then s.coyote=0.11 else s.coyote=math.max(0,s.coyote-dt) end
    if s.jump>0 and s.coyote>0 then
        s.v,s.ground,s.coyote,s.jump=-40,false,0,0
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
    else
        s.y,s.ground=yy,false
    end
    if s.y>48 then retry(s);return end
    for i=s.at+1,#checkpoints do
        if s.x>=checkpoints[i] and s.ground then s.at=i end
    end
    for _,e in ipairs(s.bugs) do
        if e.alive then
            if not shared then
                e.x=e.x+6*e.d*dt
                if e.x>e.b then e.x,e.d=e.b,-1 elseif e.x<e.a then e.x,e.d=e.a,1 end
            end
            if rectOverlap(s.x,s.y,PLAYER_W,PLAYER_H,e.x,32,4,3) then
                if old<=32.6 and s.v>=0 then
                    e.alive=false;s.y=32-PLAYER_H;s.v=-26;s.ground=false
                elseif s.flash==0 then retry(s);return end
            end
        end
    end
    for _,p in ipairs(spikes) do
        if s.flash==0 and rectOverlap(s.x,s.y,PLAYER_W,PLAYER_H,p[1],GROUND-2,p[2],2) then retry(s);return end
    end
    for _,c in ipairs(s.coinsAt) do
        if not c.taken and rectOverlap(s.x-0.25,s.y,PLAYER_W+0.5,PLAYER_H,c.x-0.5,c.y-1,2,2) then
            c.taken=true;s.coins=s.coins+1
        end
    end
    if s.x+PLAYER_W>=FINISH and s.y<GROUND then s.phase="won" end
end

local function openDisplay(solo)
    local targets={}
    local w,h=PW*COLS,PH*ROWS
    if solo then
        local m=term.current()
        w,h=m.getSize()
        if w<26 or h<15 or not m.isColor() then error("Advanced Computer mit mindestens 26x15 Textfeldern benoetigt.",0) end
        targets[1]={m=m,w=w,h=h}
    else
        local names=settings.get(WALL_SETTING)
        if type(names)~="table" or #names~=COLS*ROWS then
            error("Auf A zuerst tape_video wallsetup ausfuehren. Alternativ: skyline solo",0)
        end
        local used={}
        for i,name in ipairs(names) do
            local ok=type(name)=="string" and not used[name] and peripheral.getType(name)=="monitor"
            local m=ok and peripheral.wrap(name)
            if not m or not m.isColor() or not m.blit or not m.getPaletteColor then
                error("Monitor #"..i.." fehlt oder ist nicht als Advanced Monitor erreichbar.",0)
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
                if ww<PW or hh<PH then error("Monitor #"..i.." ist zu klein.",0) end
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
local function region(x)
    return x>=222 and "Kristallruinen" or "Abendwiesen"
end
local function render(d,s,solo,low,yieldRow)
    local sx,sy=solo and 1 or (low and 4 or 3),solo and 1 or 2
    local w,h=d.w,d.h
    local vw,vh=math.ceil(w/sx),math.ceil(h/sy)
    local cam=clamp(math.floor((s.cameraX or s.x)-vw*0.32),0,math.max(0,WIDTH-vw))
    local oy=solo and clamp(math.floor(s.y-vh*0.42),0,math.max(0,54-vh)) or 0
    local canvas={}
    for y=1,vh do
        local gy=y+oy-1
        local row={}
        for x=1,vw do
            local a=x+cam*0.35
            local hill=29+3*math.sin(a*0.12)+2*math.cos(a*0.24)
            local trees=32+2*math.sin((x+cam*0.6)*0.47)
            local ruins=cam+x>=222
            if ruins then
                local towers=31-((math.floor((x+cam*0.38)/7)*13)%12)
                row[x]=gy>=trees and "7" or gy>=towers and "a" or gy>=20 and "c" or gy>10 and "b" or "f"
            else
                row[x]=gy>=trees and "d" or gy>=hill and "9" or gy>20 and "8" or gy>12 and "3" or "b"
            end
        end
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
    for x=226,WIDTH,9 do
        local y=5+x%17
        fill(x,y,1,1,x%4==0 and "2" or "3")
        if x%3==0 then fill(x,31,2,4,"a");fill(x,31,1,2,"2");fill(x+1,32,1,2,"4") end
    end
    local sunX=math.floor(cam*0.8)+vw-12
    if cam+vw/2<222 then fill(sunX,6,6,6,"1");fill(sunX-1,7,8,4,"4");fill(sunX+1,8,4,3,"0") end
    for x=12,210,34 do
        local cx=math.floor(x+cam*0.55)
        local y=8+(x%5)
        fill(cx,y,11,2,"8");fill(cx+2,y-1,6,3,"3")
    end
    for _,g in ipairs(grounds) do
        local ruins=g[1]>=222
        fill(g[1],GROUND,g[2],23,ruins and "7" or "c")
        fill(g[1],GROUND,g[2],1,ruins and "3" or "5")
        fill(g[1],GROUND+1,g[2],2,ruins and "a" or "d")
        for a=g[1],g[1]+g[2]-1,3 do
            fill(a,GROUND+6+(a%3),2,1,"7")
            fill(a+1,GROUND+3,1,1,g[1]>=222 and "3" or "1")
            if a%2==0 then
                fill(a,GROUND-1,1,1,g[1]>=222 and "2" or "5")
                fill(a+1,GROUND+10+(a%2),1,1,"f")
            end
        end
    end
    for _,p in ipairs(pads) do
        fill(p[1],p[2],p[3],3,"7");fill(p[1],p[2],p[3],1,"1")
        for a=p[1],p[1]+p[3]-1,3 do fill(a,p[2]+1,1,1,"a") end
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
        if not c.taken then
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
    if solo then
        for _,e in ipairs(s.bugs) do if e.alive then sprite(e.x,32,bug,e.d<0) end end
        if s.other then sprite(s.other.x,s.other.y-1,outfit(hero,s.other.tone),s.other.face<0) end
        if s.flash==0 or math.floor(s.flash*14)%2==0 then sprite(s.x,s.y-1,outfit(hero,s.tone),s.face<0) end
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
    for j,row in ipairs(canvas) do
        local spans={}
        for i,v in ipairs(row) do spans[i]=spread[v] end
        model[j]=table.concat(spans):sub(1,w)
    end
    if not solo then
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
    local details=string.format("Muenzen %02d/%02d  Stuerze %02d",s.coins,s.total,s.deaths)
    local progress=math.floor(clamp(s.x/FINISH,0,1)*100)
    local hud=solo and string.format("%02d/%02d  Stuerze %02d   %d%%",s.coins,s.total,s.deaths,progress)
        or ("SKYLINE  SPRINT      "..region(s.x).."     "..details.."     "..progress.."%")
    if s.tone then hud=(solo and (s.tone=="red" and "ROT | " or "GRUEN | ") or "KOOP | ")..hud end
    local help=s.hint or "A/D Laufen  Leertaste Springen  P Pause  Q Ende"
    local title=s.phase=="ready" and "S K Y L I N E   S P R I N T" or
        (s.phase=="won" and (s.tone and "GEMEINSAM IM ZIEL!" or "ZIEL ERREICHT!") or "PAUSE")
    local subtitle=s.phase=="ready" and (solo and "ENTER: Start" or "ENTER am Computer: Start") or
        (s.phase=="won" and (details.."  |  R: Neustart") or "ENTER: Weiter  |  R: Neustart")
    if s.overlay then subtitle=s.overlay end
    local middle=math.floor(h/2)
    for y=1,h do
        local t,f,b=spaces,fbase,model[math.floor((y-1)/sy)+1]
        if model.fine and model.fine[y] then
            for _,p in ipairs(model.fine[y]) do
                b=b:sub(1,p[1]-1)..p[3]:rep(p[2]-p[1]+1)..b:sub(p[2]+1)
            end
        end
        if y==1 or (not solo and y<=3) then
            b=string.rep("f",w)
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

local PROTO="skyline.koop.v1"
local DRAW_EVENT="skyline_draw"
local YIELD_EVENT="skyline_render_yield"

local function radioId(v)
    local n=tonumber(v)
    if not n or n%1~=0 or n<0 or n>=2147483648 or n==os.getComputerID() then
        error("Bitte die Computer-ID des anderen Spielers angeben.",0)
    end
    return n
end
local function openRadio()
    if peripheral.getType("left")~="modem" or not peripheral.call("left","isWireless") then
        error("Fuer Koop muss links ein Ender Modem sitzen.",0)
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
        model.overlay=data.joined and "Enter auf A: Start" or "Warte auf Spieler Gruen"
    elseif data.phase=="paused" and not data.joined then
        model.overlay="Warte auf Spieler Gruen"
    end
    model.hint=me[7] and data.phase~="won" and "Im Ziel! Warte auf Mitspieler." or nil
    return model
end

local function drawYield()
    os.queueEvent(YIELD_EVENT)
    os.pullEvent(YIELD_EVENT)
end
local function painter(display,model,take)
    return function()
        while true do
            local s=take()
            if s then render(display,view(model,s,false,true),false,true,drawYield)
            else os.pullEvent(DRAW_EVENT) end
        end
    end
end
local function redrawEvent()
    os.queueEvent(DRAW_EVENT)
end

local function networkHost(client)
    local closeRadio=openRadio()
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
                        if id==keys.r then reset();wanted=true
                        elseif id==keys.enter then
                            if phase=="won" then reset() end
                            if frame-seen<=18 then phase="play";wanted=true end
                        elseif id==keys.p and phase=="play" then phase="paused";wanted=true
                        elseif jumpKey(id) and phase=="play" then a.jump=0.15 end
                    end
                elseif event=="key_up" then down[id]=nil
                elseif event=="peripheral_detach" then
                    if id=="left" then error("Ender Modem links getrennt.",0) end
                    for _,q in ipairs(wall.targets) do if q.name==id then error("Monitor getrennt: "..id,0) end end
                elseif event=="timer" and id==timer then
                    timer=os.startTimer(0.05)
                    frame=frame+1
                    local connected=frame-seen<=18
                    if connected~=wasConnected then wanted=true;wasConnected=connected end
                    if not connected and phase=="play" then phase="paused" end
                    if phase=="play" then
                        local moveA,green=control(down),moveB
                        if (a.x-b.x)*moveA>=42 then moveA=0 end
                        if (b.x-a.x)*green>=42 then green=0 end
                        local redActive=a.phase=="play"
                        Game.tick(a,0.05,moveA)
                        Game.tick(b,0.05,green,redActive)
                        if a.phase=="won" and b.phase=="won" then phase="won";wanted=true end
                    end
                    if wanted or frame%2==0 then
                        latest=snapshot(a,b,phase,connected)
                        if connected then rednet.send(client,latest,PROTO) end
                        if wanted or phase=="play" then render(preview,view(previewModel,latest,false,false),true,false) end
                        if wanted or (phase=="play" and frame%4==0) then
                            pending=latest
                            redrawEvent()
                        end
                        wanted=false
                    end
                end
            end
        end
        timer=os.startTimer(0.05)
        render(preview,view(previewModel,latest,false,false),true,false)
        parallel.waitForAny(update,painter(wall,wallModel,function()
            local s=pending;pending=nil;return s
        end))
    end)
    if timer then os.cancelTimer(timer) end
    if preview then preview.restore() end
    if wall then wall.restore() end
    closeRadio()
    if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
end

local function networkClient(host)
    local closeRadio=openRadio()
    local preview,timer
    local ok,err=pcall(function()
        preview=openDisplay(true)
        local model=Game.new()
        model.tone,model.overlay="green","Suche Computer A ..."
        local down={}
        local session=os.epoch and os.epoch("utc") or math.random(10000000,99999999)
        local jumps,quiet,last,frame=0,0,nil,0
        local function send()
            rednet.send(host,{kind="input",move=control(down),jump=jumps,session=session},PROTO)
        end
        send()
        timer=os.startTimer(0.05)
        render(preview,model,true,false)
        while true do
            local e,a,b,c=os.pullEvent()
            if e=="key" then
                if a==keys.q then break end
                down[a]=true
                if not b and jumpKey(a) then jumps=(jumps+1)%1000000 end
                send()
            elseif e=="key_up" then
                down[a]=nil;send()
            elseif e=="rednet_message" and a==host and c==PROTO and validState(b,model) then
                last,quiet=b,0
                render(preview,view(model,last,true,false),true,false)
            elseif e=="timer" and a==timer then
                timer=os.startTimer(0.05)
                frame=frame+1
                quiet=quiet+1
                if frame%3==0 then send() end
                if quiet==26 then
                    model.phase,model.overlay="ready","Computer A nicht erreichbar"
                    render(preview,model,true,false)
                end
            elseif e=="peripheral_detach" and a=="left" then error("Ender Modem links getrennt.",0) end
        end
    end)
    if timer then os.cancelTimer(timer) end
    if preview then preview.restore() end
    closeRadio()
    if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
end

local function play(solo,low,wallOnly)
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
        pending=copy
        redrawEvent()
    end
    local function renderWall()
        while true do
            if pending then
                local state=pending
                pending=nil
                render(d,state,false,low,drawYield)
            else os.pullEvent(DRAW_EVENT) end
        end
    end
    local termState={bg=term.getBackgroundColor(),fg=term.getTextColor()}
    local function run()
        if not solo and not preview then
            term.setBackgroundColor(colors.black);term.setTextColor(colors.white)
            term.clear();term.setCursorPos(1,1)
            print("SKYLINE SPRINT | Bild auf der Monitorwand")
            print("Enter: Start / Weiter")
            print("A/D oder Pfeile: laufen")
            print("Leertaste / W: springen")
            print("P: Pause   R: Neustart   Q: Ende")
            print("Computerfenster beim Steuern offen lassen.")
        end
        if preview then render(preview,s,true,false) end
        if solo then render(d,s,true,false) else stageWall() end
        local dirty=false
        frame=0
        timer=os.startTimer(0.05)
        while true do
            local event,a,b=os.pullEvent()
            if event=="key" then
                if a==keys.q then break end
                down[a]=true
                if not b then
                    if a==keys.enter then
                        if s.phase=="ready" or s.phase=="paused" then s.phase="play"
                        elseif s.phase=="won" then s=Game.new();s.phase="play" end
                        dirty=true
                    elseif a==keys.p then
                        if s.phase=="play" then s.phase="paused"
                        elseif s.phase=="paused" then s.phase="play" end
                        dirty=true
                    elseif a==keys.r then
                        s=Game.new();s.phase="play";dirty=true
                    elseif a==keys.space or a==keys.w or a==keys.up then
                        if s.phase=="ready" then s.phase="play";dirty=true end
                        s.jump=0.13
                    end
                end
            elseif event=="key_up" then down[a]=nil
            elseif event=="timer" and a==timer then
                timer=os.startTimer(0.05)
                local l=down[keys.a] or down[keys.left]
                local r=down[keys.d] or down[keys.right]
                local before=s.phase
                Game.tick(s,0.05,(r and 1 or 0)-(l and 1 or 0))
                frame=frame+1
                local changed=dirty or before~=s.phase
                if preview and (changed or (s.phase=="play" and frame%2==0)) then
                    render(preview,s,true,false)
                end
                if changed or (s.phase=="play" and frame%(low and 4 or 2)==0) then
                    if solo then render(d,s,true,false) else stageWall() end
                end
                dirty=false
            elseif event=="peripheral_detach" and not solo then
                for _,q in ipairs(d.targets) do if q.name==a then error("Ein Monitor wurde getrennt: "..a,0) end end
            elseif event=="term_resize" and (solo or preview) then
                error("Terminalgroesse geaendert. Starte skyline solo erneut.",0)
            end
        end
    end
    local ok,err
    if solo then ok,err=pcall(run)
    else ok,err=pcall(parallel.waitForAny,run,renderWall) end
    if timer then os.cancelTimer(timer) end
    d.restore()
    if preview then preview.restore() end
    if not solo and not preview then
        term.setBackgroundColor(termState.bg);term.setTextColor(termState.fg)
    end
    if not ok and not tostring(err):find("Terminated",1,true) then error(err,0) end
end

local ok,why=pcall(function()
    if args[1]=="host" then networkHost(radioId(args[2]))
    elseif args[1]=="join" then networkClient(radioId(args[2]))
    elseif not args[1] or args[1]=="solo" or args[1]=="low" or args[1]=="wall" then
        play(args[1]=="solo",args[1]=="low",args[1]=="wall")
    else
        print("skyline | skyline low | skyline solo | skyline wall")
        print("skyline host ID-VON-B | skyline join ID-VON-A")
    end
end)
if not ok then printError(tostring(why)) end
