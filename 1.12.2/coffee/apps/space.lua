-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("space")
local _ENV = kit
local SHIPS={a={[0]="...aa...","..abba..",".aabbaa.","aaabbaaa","aacaacaa","a..aa..a",n=6},e1={[0]="r......r","rr.rr.rr",".rrrrrr.",".rwrrwr.","..rrrr..","...rr...",n=6},e2={[0]="..vvvv..",".vvvvvv.","vwwvvwwv","vvvvvvvv",".v.vv.v.","v......v",n=6},e3={[0]="gg....gg","ggg..ggg",".gggggg.",".gwggwg.","gggggggg","g.g..g.g",n=6},bs={[0]="....rrrrrr....","..rrrrrrrrrr..",".rrddrrrrddrr.","rrdwdrrrrdwdrr","rrrddrrrrddrrr","rrrrrrddrrrrrr",".rrrrrrrrrrrr.","rr.rr.rr.rr.rr","r...r....r...r",n=9}}
local SPAL={a="#dfe7ee",b="#5b9be0",c="#e8893c",r="#d8564c",w="#fff",v="#9b6fd8",g="#4fb477",d="#7a2430"}
local FLASH={a="#ffffff",b="#ffffff",c="#ffffff",r="#ffffff",w="#ffffff",v="#ffffff",g="#ffffff",d="#ffffff"}
local UPS={[0]={[0]="dmg","Сильніші кулі","+35% шкоди",n=3},{[0]="rate","Швидший вогонь","+20% пострілів",n=3},{[0]="gun","Ще один ствол","до п'яти",n=3},{[0]="hull","Міцніший корпус","+1 життя і лікування",n=3},{[0]="shield","Щит","сам відновлюється за 12 с",n=3},{[0]="homing","Ракети","самі шукають ціль",n=3},{[0]="speed","Магніт","монети летять до тебе",n=3},n=7}
game({id="space",name="Космос",help="Корабель летить за мишкою й сам стріляє. Після кожної хвилі обираєш покращення. Кожна п'ята хвиля з босом.",start=function(self) self.x=(W/2)
self.y=540
self.u={dmg=0,rate=0,gun=0,hull=0,shield=0,homing=0,speed=0}
self.hp=4
self.w=0
self.score=0
self.e={n=0}
self.s={n=0}
self.f={n=0}
self.m={n=0}
self.cd=0
self.inv=0
self.res=nil
self.pickU=nil
self.sh=0
self.rc=0
self:wave()
self.go=false end,wave=function(self) self.w=self.w+1
local w=self.w local h=(9+(w*5))
self.e={n=0}
if ((w%5)==0) then _push(self.e,{k="bs",x=(W/2),y=(-70),ty=150,hp=(h*22),max=(h*22),fl=0,t=0,cd=1.5}) else local n=_min(10,(5+w)) local r=_min(4,(2+_floor((w/3))))
for j=0,_ceil(r)-1 do do for i=0,_ceil(n)-1 do do _push(self.e,{k=({[0]="e2","e1","e3","e1",n=4})[((j+w)%4)],ox=((i-((n-1)/2))*74),ty=(95+(j*56)),x=((W/2)+((i-((n-1)/2))*74)),y=(((-60)-(j*60))-(R()*40)),hp=(h*(_t(j) and 1 or 1.5)),max=(h*(_t(j) and 1 or 1.5)),fl=0,t=(R()*7),cd=(2+(R()*6))}) end end end end end
self.t=0 end,hurt=function(self) if (self.inv>0) then do return end end
if (_t(self.u.shield) and (self.sh>=12)) then self.sh=0
self.inv=1
boom(self.x,self.y,16,{[0]="#9fd0ff",n=1},180)
do return end end
self.hp=self.hp-1
self.inv=1.6
boom(self.x,self.y,30,{[0]="#ffb03b","#e5534b","#fff",n=3},220)
if (self.hp<=0) then self.res=1
best("space",self.score) end end,hit=function(self,e,d) e.hp=(e.hp-d)
e.fl=.07
if ((e.hp<=0) and not _t(e.end_)) then e.end_=true
local b=(e.k=="bs")
self.score=(self.score+(_t(b) and (500*self.w) or (10*self.w)))
boom(e.x,e.y,(_t(b) and 120 or 16),{[0]=SPAL[({e1="r",e2="v",e3="g",bs="r"})[e.k]],"#ffd25a","#fff",n=3},(_t(b) and 320 or 150),0,(_t(b) and 1.3 or .6))
do local i=0 while (i<(_t(b) and 18 or ((R()<.4) and 1 or 0))) do do _push(self.m,{x=(e.x+((R()-.5)*60)),y=e.y,u=((R()-.5)*80),w=(-60)}) end i=i+1 end end end end,draw=function(self,dt) local q=c.createLinearGradient(0,0,0,H)
q.addColorStop(0,"#0d1026")
q.addColorStop(1,"#241737")
c.fillStyle=q
c.fillRect(0,0,W,H)
for i=0,89 do do local v=(30+((i%4)*45))
circ((((i*i)*71)%W),((((i*i)*37)+(now*v))%H),(.8+((i%4)*.4)),"#fff",(.25+((i%4)*.17))) end end
local play=(not _t(self.res) and not _t(self.pickU))
if _t(play) then if (not _t(self.go) and not _t(held)) then if _t(over(0,48,W,H)) then self.go=true end end
self.t=(self.t+dt)
local tx=_if((mx>=0),mx,self.x) local ty=_if((my>=0),my,self.y) local k=_min(1,(dt*13))
local dx=(((_t(K.ArrowRight) or _t(K.KeyD)) and 1 or 0)-((_t(K.ArrowLeft) or _t(K.KeyA)) and 1 or 0)) local dy=(((_t(K.ArrowDown) or _t(K.KeyS)) and 1 or 0)-((_t(K.ArrowUp) or _t(K.KeyW)) and 1 or 0))
if (_t(dx) or _t(dy)) then self.x=(self.x+((dx*480)*dt))
self.y=(self.y+((dy*480)*dt))
self.om=(mx+my) else if (self.om~=(mx+my)) then self.om=nil
self.x=(self.x+((tx-self.x)*k))
self.y=(self.y+((ty-self.y)*k)) end end
self.x=cl(self.x,30,(W-30))
self.y=cl(self.y,300,(H-30))
self.inv=(self.inv-dt)
self.sh=(self.sh+dt)
self.cd=(self.cd-dt)
self.rc=(self.rc-dt)
if (self.cd<=0) then self.cd=(.24/(1+(self.u.rate*.2)))
local n=(1+self.u.gun)
for i=0,_ceil(n)-1 do do _push(self.s,{x=(self.x+((i-((n-1)/2))*13)),y=(self.y-22),u=((i-((n-1)/2))*42),w=(-760),d=(8*(1+(self.u.dmg*.35)))}) end end end
if ((_t(self.u.homing) and (self.rc<=0)) and _t(_len(self.e))) then self.rc=(1.7/self.u.homing)
_push(self.s,{x=self.x,y=self.y,u=((R()-.5)*300),w=(-200),d=(26*(1+(self.u.dmg*.35))),h=true}) end
for _,e in _of(self.e) do do e.t=(e.t+dt)
e.fl=(e.fl-dt)
e.cd=(e.cd-dt)
if (e.k=="bs") then e.y=(e.y+(((e.ty-e.y)*dt)*1.5))
e.x=((W/2)+(_sin((e.t*.7))*300))
if (e.cd<=0) then local ph=(_floor((e.t/4))%3)
e.cd=({[0]=.16,.9,1.2,n=3})[ph]
local sp=(170+(self.w*5))
if (ph==0) then local a=(e.t*2.4)
for _,s in _of({[0]=0,3.14,n=2}) do do _push(self.f,{x=e.x,y=(e.y+30),u=(_cos((a+s))*sp),w=(_sin((a+s))*sp)}) end end else if (ph==1) then local a=_atan((self.y-e.y),(self.x-e.x))
for i=(-2),2 do do _push(self.f,{x=e.x,y=(e.y+40),u=((_cos((a+(i*.17)))*sp)*1.3),w=((_sin((a+(i*.17)))*sp)*1.3)}) end end else for i=0,15 do do _push(self.f,{x=e.x,y=e.y,u=(_cos((i*.3927))*sp),w=(_sin((i*.3927))*sp)}) end end end end end else if _t(e.dive) then e.x=(e.x+(e.du*dt))
e.y=(e.y+((210+(self.w*8))*dt))
if (e.y>(H+40)) then e.dive=false
e.y=(-50) end else local gx=(((W/2)+e.ox)+(_sin((self.t*.8))*70))
e.x=(e.x+((gx-e.x)*_min(1,(dt*3))))
e.y=(e.y+((((e.ty+(_sin((e.t*2))*6))-e.y)*dt)*2.4))
if (e.cd<=0) then e.cd=((3+(R()*6))-_min(2,(self.w*.15)))
if ((R()<.3) and (self.w>1)) then e.dive=true
e.du=((self.x-e.x)*.5) else _push(self.f,{x=e.x,y=(e.y+18),u=0,w=(220+(self.w*9))}) end end end end
if (hyp((e.x-self.x),(e.y-self.y))<((e.k=="bs") and 70 or 32)) then self:hurt()
if (e.k~="bs") then self:hit(e,999) end end end end
for _,s in _of(self.s) do do if _t(s.h) then local t=nil local d=1e9
for _,e in _of(self.e) do do local q=hyp((e.x-s.x),(e.y-s.y))
if ((q<d) and not _t(e.end_)) then d=q
t=e end end end
if _t(t) then s.u=(s.u+((((t.x-s.x)/d)*1700)*dt))
s.w=(s.w+((((t.y-s.y)/d)*1700)*dt))
local l=hyp(s.u,s.w)
if (l>520) then s.u=(s.u*(520/l))
s.w=(s.w*(520/l)) end end end
s.x=(s.x+(s.u*dt))
s.y=(s.y+(s.w*dt))
for _,e in _of(self.e) do do if ((not _t(e.end_) and (_abs((e.x-s.x))<((e.k=="bs") and 68 or 23))) and (_abs((e.y-s.y))<((e.k=="bs") and 42 or 19))) then s.end_=true
self:hit(e,s.d)
do break end end end end end end
for _,f in _of(self.f) do do f.x=(f.x+(f.u*dt))
f.y=(f.y+(f.w*dt))
if (hyp((f.x-self.x),(f.y-self.y))<17) then f.end_=true
self:hurt() end end end
for _,m in _of(self.m) do do local d=hyp((self.x-m.x),(self.y-m.y)) local r=(_t(self.u.speed) and (190+(self.u.speed*70)) or 75)
if (d<r) then m.u=(m.u+((((self.x-m.x)/d)*1600)*dt))
m.w=(m.w+((((self.y-m.y)/d)*1600)*dt)) else m.w=_min(150,(m.w+(190*dt))) end
m.x=(m.x+(m.u*dt))
m.y=(m.y+(m.w*dt))
if (d<26) then m.end_=true
self.score=(self.score+25) end end end
self.e=_filter(self.e,function(e) do return not _t(e.end_) end end)
self.s=_filter(self.s,function(s) do return ((((not _t(s.end_) and (s.y>(-20))) and (s.y<(H+20))) and (s.x>(-20))) and (s.x<(W+20))) end end)
self.f=_filter(self.f,function(f) do return ((((not _t(f.end_) and (f.y<(H+20))) and (f.y>(-60))) and (f.x>(-20))) and (f.x<(W+20))) end end)
self.m=_filter(self.m,function(m) do return (not _t(m.end_) and (m.y<(H+20))) end end)
if (not _t(_len(self.e)) and not _t(_len(self.m))) then local l=_filter(_filter(UPS,function(u) do return ((u[0]~="gun") or (self.u.gun<4)) end end),function(u) do return ((u[0]~="shield") or not _t(self.u.shield)) end end)
self.pickU=_slice(_sort(l,function() do return (R()-.5) end end),0,3)
self.f={n=0} end end
for _,m in _of(self.m) do do circ(m.x,m.y,7,T.gold)
circ((m.x-2),(m.y-2),2.5,"#fff") end end
for _,s in _of(self.s) do do if _t(s.h) then line((s.x-(s.u*.03)),(s.y-(s.w*.03)),s.x,s.y,"#e8893c",5)
circ(s.x,s.y,4,"#fff") else line(s.x,s.y,s.x,(s.y+13),"#ffe08a",4) end end end
for _,f in _of(self.f) do do circ(f.x,f.y,8,"#ff6a5a",.35)
circ(f.x,f.y,4.5,"#ffd6cf") end end
for _,e in _of(self.e) do do local b=(e.k=="bs") local p=SHIPS[e.k] local s=(_t(b) and 10 or 5.4)
pix(p,_if((e.fl>0),FLASH,SPAL),(e.x-((_len(p[0])*s)/2)),(e.y-((_len(p)*s)/2)),s)
if _t(b) then box(((W/2)-200),56,400,10,"#000a",5)
box(((W/2)-200),56,((400*e.hp)/e.max),10,T.red,5) end end end
if (not _t(self.res) and ((self.inv<=0) or ((now%.16)<.08))) then poly({[0]={[0]=(self.x-6),(self.y+18),n=2},{[0]=(self.x+6),(self.y+18),n=2},{[0]=self.x,((self.y+30)+(R()*12)),n=2},n=3},"#ff9d3b")
pix(SHIPS.a,SPAL,(self.x-22),(self.y-17),5.5)
if (_t(self.u.shield) and (self.sh>=12)) then hoop(self.x,self.y,32,"#9fd0ff",3,.7) end end
sparks(dt)
txt((_s("Хвиля ").._s(self.w)),16,25,17,T.text,"left",true)
txt((_s("Рахунок ").._s(self.score)),120,25,17)
txt((_s("Рекорд ").._s(_or(best("space"),0))),290,25,15,T.dim)
do local i=0 while (i<self.hp) do do pix(SHIPS.a,SPAL,((W-150)-(i*36)),14,3.4) end i=i+1 end end
btn((W-116),10,100,30,"Заново",function() do return self:start() end end,{on=true})
if _t(self.pickU) then box(0,48,W,H,"#0a0b18",0,.6)
txt((_s((_s("Хвилю ").._s(self.w))).._s(" пройдено. Обери покращення")),(W/2),190,24,T.text,"center",true)
_each(self.pickU,function(u,i) local x=(((W/2)-330)+(i*226)) local y=240
box(x,y,208,140,(_t(over(x,y,208,140)) and "#3b3570" or "#27244a"),14)
ring(x,y,208,140,T.vio,2,14)
txt(u[1],(x+104),(y+44),18,T.text,"center",true)
txt(u[2],(x+104),(y+76),14,T.dim,"center")
txt((_s("Зараз: ").._s(self.u[u[0]])),(x+104),(y+108),14,T.gold,"center")
hit(x,y,208,140,function() self.u[u[0]]=self.u[u[0]]+1
if (u[0]=="hull") then self.hp=_min(8,(self.hp+2)) end
self.pickU=nil
self:wave() end) end) end
if _t(self.res) then end_("Корабель збито",(_s((_s((_s("Рахунок ").._s(self.score))).._s(", рекорд "))).._s(best("space"))),function() do return self:start() end end,"Ще раз",false) end end})
return app("Космос", 0x332B5E)
