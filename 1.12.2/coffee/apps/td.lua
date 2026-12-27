-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("td")
local _ENV = kit
local MAPS={[0]={[0]="Сад",{[0]={[0]=(-1),2,n=2},{[0]=5,2,n=2},{[0]=5,8,n=2},{[0]=10,8,n=2},{[0]=10,3,n=2},{[0]=15,3,n=2},{[0]=15,9,n=2},{[0]=19,9,n=2},n=8},n=2},{[0]="Каньйон",{[0]={[0]=3,(-1),n=2},{[0]=3,9,n=2},{[0]=7,9,n=2},{[0]=7,1,n=2},{[0]=11,1,n=2},{[0]=11,9,n=2},{[0]=15,9,n=2},{[0]=15,4,n=2},{[0]=19,4,n=2},n=9},n=2},{[0]="Коротка дорога",{[0]={[0]=(-1),5,n=2},{[0]=8,5,n=2},{[0]=8,8,n=2},{[0]=13,8,n=2},{[0]=13,2,n=2},{[0]=19,2,n=2},n=6},n=2},n=3}
local TW={[0]={n="Стріли",c=60,r=115,d=12,s=.55,k="#6fae5b",t="швидко б'є одного"},{n="Лазер",c=110,r=135,d=26,s=.2,k="#d8564c",t="пече без перерви"},{n="Гармата",c=140,r=125,d=48,s=1.7,k="#8f8578",t="вибух по площі"},{n="Мороз",c=90,r=95,d=4,s=.9,k="#5b9be0",t="сповільнює всіх поруч"},n=4}
local FOE={bug={[0]="#7a4b2e",1,52,6,n=4},run={[0]="#c9a13b",.6,98,6,n=4},tank={[0]="#5b6470",3.4,33,14,n=4},fly={[0]="#9b6fd8",1.1,64,9,n=4},boss={[0]="#a32e3a",16,28,90,n=4}}
game({id="td",name="Оборона бази",map=0,help="Вибери башту праворуч і постав біля дороги. Клік по башті: покращити або продати. 25 хвиль, боси на кожній п'ятій.",start=function(self) self.z=38
local p=MAPS[self.map][1]
self.path=_map(p,function(q) do return {[0]=((q[0]*38)+19),(((q[1]*38)+19)+56),n=2} end end)
self.block=_set()
do local i=1 while (i<_len(p)) do do local _d124=p[(i-1)] local x=_d124[0] local y=_d124[1]
local dx=_sign((p[i][0]-x)) local dy=_sign((p[i][1]-y))
while ((x~=p[i][0]) or (y~=p[i][1])) do do _add(self.block,(_s((_s(x).._s(","))).._s(y)))
x=(x+dx)
y=(y+dy) end end end i=i+1 end end
_add(self.block,_join(p[(_len(p)-1)]))
self.len=0
do local i=1 while (i<_len(self.path)) do do self.len=(self.len+hyp((self.path[i][0]-(self.path[(i-1)])[0]),(self.path[i][1]-(self.path[(i-1)])[1]))) end i=i+1 end end
self.t={n=0}
self.e={n=0}
self.sh={n=0}
self.q={n=0}
self.wave=0
self.money=220
self.life=20
self.sel=0
self.pickT=nil
self.res=nil
self.next=0
self.sp=_or(self.sp,1)
self.deco={n=0}
for i=0,33 do do local x=ri(0,18) local y=ri(0,13)
if not _in(self.block,(_s((_s(x).._s(","))).._s(y))) then _push(self.deco,{[0]=((x*38)+ri(8,30)),(((y*38)+56)+ri(8,30)),ri(0,2),n=3}) end end end end,pos=function(self,d) do local i=1 while (i<_len(self.path)) do do local a=self.path[(i-1)] local b=self.path[i] local l=hyp((b[0]-a[0]),(b[1]-a[1]))
if (d<=l) then do return {[0]=(a[0]+(((b[0]-a[0])*d)/l)),(a[1]+(((b[1]-a[1])*d)/l)),n=2} end end
d=(d-l) end i=i+1 end end
do return self.path[(_len(self.path)-1)] end end,send=function(self) if ((_t(_len(self.q)) or _t(_len(self.e))) or _t(self.res)) then do return end end
local w=(function() self.wave=self.wave+1 return self.wave end)() local add add=function(k,n,g) for i=0,_ceil(n)-1 do do _push(self.q,{[0]=k,g,n=2}) end end end
if ((w%5)==0) then add("bug",(4+w),.5)
add("boss",_ceil((w/10)),2) else if ((w%4)==3) then add("fly",(5+w),.55) else if ((w%3)==2) then add("run",(8+w),.35)
add("bug",w,.5) else add("bug",(8+w),.6)
if (w>3) then add("tank",_floor((w/2)),1) end end end end
self.next=0
self.rich=0 end,val=function(self,t) local w=TW[t.k]
do return {r=(w.r+(t.l*13)),d=((w.d*(1+(t.l*.75)))*((t.l>3) and 1.25 or 1)),s=(w.s*(1-(t.l*.05))),up=_round((w.c*(.8+(t.l*.7)))),sell=_round((t.paid*.7))} end end,hurt=function(self,e,d) if (e.k=="tank") then d=(d*.75) end
e.hp=(e.hp-d)
if ((e.hp<=0) and not _t(e.dead)) then e.dead=true
local m=FOE[e.k][3]
self.money=(self.money+m)
local p=self:pos(e.d)
boom(p[0],p[1],((e.k=="boss") and 50 or 9),{[0]=FOE[e.k][0],T.gold,n=2},110)
_push(self.fl,{[0]=p[0],p[1],(_s("+").._s(m)),0,n=4}) end end,fl={n=0},tick=function(self,dt) if _t(_len(self.q)) then self.next=(self.next-dt)
if (self.next<=0) then local _d130=_shift(self.q) local k=_d130[0] local g=_d130[1]
local h=(((22+(self.wave*9))+((self.wave^2)*1.5))*FOE[k][1])
_push(self.e,{k=k,d=0,hp=h,max=h,ice=0})
self.next=g end end
for _,e in _of(self.e) do do e.ice=_max(0,(e.ice-dt))
e.d=(e.d+((FOE[e.k][2]*((e.ice>0) and .5 or 1))*dt))
if (e.d>=self.len) then e.dead=true
self.life=(self.life-((e.k=="boss") and 5 or 1))
if (self.life<=0) then self.life=0
self.res=2 end end end end
for _,t in _of(self.t) do do local v=self:val(t) local w=TW[t.k]
t.cd=(t.cd-dt)
local near=_sort(_filter(self.e,function(e) do return (not _t(e.dead) and (function() e.p=self:pos(e.d) return (hyp((e.p[0]-t.x),(e.p[1]-t.y))<v.r) end)()) end end),function(a,b) do return (b.d-a.d) end end)
t.beam=nil
if not _t(_len(near)) then goto c132 end
local e=near[0]
t.a=_atan((e.p[1]-t.y),(e.p[0]-t.x))
if (t.k==1) then t.beam=e.p
self:hurt(e,(v.d*dt))
goto c132 end
if (t.cd>0) then goto c132 end
t.cd=v.s
if (t.k==3) then t.wave=.4
for _,q in _of(near) do do q.ice=(1.6+(t.l*.3))
self:hurt(q,v.d) end end else _push(self.sh,{x=t.x,y=t.y,e=e,d=v.d,k=t.k,v=((t.k==2) and 300 or 520),p=e.p}) end end ::c132:: end
for _,s in _of(self.sh) do do if not _t(s.e.dead) then s.p=self:pos(s.e.d) end
local dx=(s.p[0]-s.x) local dy=(s.p[1]-s.y) local d=hyp(dx,dy) local m=(s.v*dt)
if (d<=m) then s.end_=true
if (s.k==2) then boom(s.p[0],s.p[1],14,{[0]="#ffd25a","#ff8a3b",n=2},130,0,.4)
for _,e in _of(self.e) do do if not _t(e.dead) then local p=self:pos(e.d)
if (hyp((p[0]-s.p[0]),(p[1]-s.p[1]))<48) then self:hurt(e,s.d) end end end end else if not _t(s.e.dead) then self:hurt(s.e,s.d) end end else s.x=(s.x+((dx/d)*m))
s.y=(s.y+((dy/d)*m))
s.a=_atan(dy,dx) end end end
self.sh=_filter(self.sh,function(s) do return not _t(s.end_) end end)
local was=_len(self.e)
self.e=_filter(self.e,function(e) do return not _t(e.dead) end end)
if (((not _t(_len(self.e)) and not _t(_len(self.q))) and _t(self.wave)) and not _t(self.rich)) then self.rich=1
self.money=(self.money+(25+(self.wave*4)))
best((_s("td").._s(self.map)),self.wave)
if ((self.wave>=25) and not _t(self.res)) then self.res=1 end end end,draw=function(self,dt) local X=tabs(16,10,_map(MAPS,function(m,i) do return {[0]=i,m[0],n=2} end end),self.map,function(k) self.map=k
self:start() end)
tabs((X+10),10,{[0]={[0]=1,"×1",n=2},{[0]=2,"×2",n=2},{[0]=4,"×4",n=2},n=3},self.sp,function(k) self.sp=k end)
btn((W-116),10,100,30,"Заново",function() do return self:start() end end,{on=true})
if not _t(self.res) then do local i=0 while (i<self.sp) do do self:tick(dt) end i=i+1 end end end
c.save()
c.beginPath()
c.rect(0,56,722,(H-56))
c.clip()
box(0,56,722,(H-56),({[0]="#5f8a4c","#b5834f","#6d8f56",n=3})[self.map])
for i=0,18 do do for j=0,14 do do if _t(((i+j)%2)) then box((i*38),((j*38)+56),38,38,"#000",0,.045) end end end end end
for _,w in _of({[0]=34,26,n=2}) do do c.strokeStyle=((w==34) and "#0003" or "#d6b98a")
c.lineWidth=w
c.lineJoin="round"
c.lineCap="butt"
c.beginPath()
_each(self.path,function(p,i) if _t(i) then do return c.lineTo(_u(_cat(p))) end else do return c.moveTo(_u(_cat(p))) end end end)
c.stroke() end end
for _,_v in _of(self.deco) do local x=_v[0] local y=_v[1] local k=_v[2] do if (k==0) then circ(x,y,9,"#3f6a35")
circ((x-3),(y-3),5,"#5b8c4a") else if (k==1) then circ(x,y,5,"#8d877c") else circ(x,y,3,"#e8d25a") end end end end
local E=self.path[(_len(self.path)-1)]
box((E[0]-22),(E[1]-22),40,44,"#5d4a3b",6)
box((E[0]-14),(E[1]-8),24,30,T.acc,4)
for _,t in _of(self.t) do do local w=TW[t.k]
circ(t.x,(t.y+3),17,"#0004")
box((t.x-16),(t.y-16),32,32,"#4b4540",7)
box((t.x-13),(t.y-13),26,26,"#6a625a",6)
if (t.wave>0) then t.wave=(t.wave-dt)
hoop(t.x,t.y,((self:val(t)).r*(1-((t.wave/.4)*.9))),"#bfe0ff",4,(t.wave*2)) end
if (t.k==3) then circ(t.x,t.y,9,w.k)
circ((t.x-2),(t.y-2),4,"#dff0ff") else line(t.x,t.y,(t.x+(_cos(t.a)*17)),(t.y+(_sin(t.a)*17)),"#26221f",((t.k==2) and 10 or 6))
circ(t.x,t.y,9,w.k) end
do local i=0 while (i<t.l) do do circ(((t.x-9)+(i*6)),(t.y+13),2.3,T.gold) end i=i+1 end end
if _t(t.beam) then line(t.x,t.y,t.beam[0],t.beam[1],T.red,(3+t.l),.45)
line(t.x,t.y,t.beam[0],t.beam[1],"#fff",1.5) end end end
for _,e in _of(_sort(_cat(self.e),function(a,b) do return (a.d-b.d) end end)) do do local p=self:pos(e.d) local f=FOE[e.k] local r=((e.k=="boss") and 19 or ((e.k=="tank") and 12 or ((e.k=="run") and 7 or 9))) local q=self:pos((e.d+4)) local a=_atan((q[1]-p[1]),(q[0]-p[0])) local w=(_sin(((now*14)+e.d))*3)
for i=(-1),1 do do line(((p[0]+(((_cos(a)*i)*r)*.6))-(_sin(a)*(r+4))),(((p[1]+(((_sin(a)*i)*r)*.6))+(_cos(a)*(r+4)))+((w*_or(i,1))*.4)),((p[0]+(((_cos(a)*i)*r)*.6))+(_sin(a)*(r+4))),(((p[1]+(((_sin(a)*i)*r)*.6))-(_cos(a)*(r+4)))-((w*_or(i,1))*.4)),"#2b1d14",2) end end
if (e.k=="fly") then circ((p[0]-(_sin(a)*9)),(p[1]+(_cos(a)*9)),(7+(w*.5)),"#fff",.55)
circ((p[0]+(_sin(a)*9)),(p[1]-(_cos(a)*9)),(7+(w*.5)),"#fff",.55) end
circ(p[0],p[1],r,f[0])
circ((p[0]+((_cos(a)*r)*.75)),(p[1]+((_sin(a)*r)*.75)),(r*.5),"#2b1d14")
if ((e.k=="tank") or (e.k=="boss")) then hoop(p[0],p[1],(r-3),"#fff",2,.35) end
if (e.ice>0) then circ(p[0],p[1],(r+2),"#9fd0ff",.45) end
if (e.hp<e.max) then box((p[0]-13),((p[1]-r)-9),26,4,"#0008",2)
box((p[0]-13),((p[1]-r)-9),((26*e.hp)/e.max),4,T.green,2) end end end
for _,s in _of(self.sh) do do if (s.k==2) then circ(s.x,s.y,5,"#1d1714") else line((s.x-(_cos(_or(s.a,0))*9)),(s.y-(_sin(_or(s.a,0))*9)),s.x,s.y,"#3b2a1c",3) end end end
sparks(dt)
self.fl=_filter(self.fl,function(f) do return ((function() f[3]=(f[3]+dt) return f[3] end)()<.8) end end)
for _,f in _of(self.fl) do do txt(f[2],f[0],((f[1]-10)-(f[3]*26)),14,T.gold,"center",true) end end
local cx=_floor((mx/38)) local cy=_floor(((my-56)/38))
if ((((not _t(self.pickT) and (self.sel~=nil)) and _t(over(0,56,722,(H-62)))) and not _t(self.res)) and not _some(self.t,function(t) do return ((t.cx==cx) and (t.cy==cy)) end end)) then local ok=(function() local q_=self:free(cx,cy) if _t(q_) then return (self.money>=TW[self.sel].c) end return q_ end)()
circ(((cx*38)+19),((cy*38)+75),TW[self.sel].r,(_t(ok) and "#fff" or T.red),.16)
box(((cx*38)+3),((cy*38)+59),32,32,(function() if _t(ok) then return T.green end return T.red end)(),7,.7) end
if _t(self.pickT) then local v=self:val(self.pickT)
circ(self.pickT.x,self.pickT.y,v.r,"#fff",.15)
hoop(self.pickT.x,self.pickT.y,v.r,"#fff",2,.5) end
c.restore()
local S=736
txt((_s((_s("Хвиля ").._s(self.wave))).._s(" з 25")),S,74,19,T.text,"left",true)
circ((S+8),102,8,T.gold)
txt(self.money,(S+24),103,18,T.gold,"left",true)
circ((S+100),102,8,T.red)
txt(self.life,(S+116),103,18,T.text,"left",true)
txt((_s("Рекорд: ").._s(_or(best((_s("td").._s(self.map))),0))),S,130,14,T.dim)
if _t(self.pickT) then local t=self.pickT local v=self:val(t)
txt((_s((_s(TW[t.k].n).._s(", рівень "))).._s((t.l+1))),S,170,18,T.text,"left",true)
txt((_s((_s("Шкода ").._s(_round(v.d)))).._s(((t.k==1) and " за с" or ""))),S,198,15,T.dim)
txt((_s("Дальність ").._s(v.r)),S,220,15,T.dim)
btn(S,242,188,40,((t.l>3) and "Найвищий рівень" or (_s("Покращити: ").._s(v.up))),function() self.money=(self.money-v.up)
t.paid=(t.paid+v.up)
t.l=t.l+1 end,{on=true,off=((t.l>3) or (self.money<v.up))})
btn(S,290,188,36,(_s("Продати: ").._s(v.sell)),function() self.money=(self.money+v.sell)
_splice(self.t,_index(self.t,t),1)
self.pickT=nil end)
btn(S,334,188,36,"Назад",function() self.pickT=nil end) else _each(TW,function(w,i) local y=(154+(i*74))
box(S,y,188,68,((self.sel==i) and "#4a3a2c" or T.field),9)
if (self.sel==i) then ring(S,y,188,68,T.acc,2,9) end
circ((S+24),(y+24),13,w.k)
txt(w.n,(S+46),(y+19),16,(function() if (self.money<w.c) then return T.dim end return T.text end)(),"left",true)
txt(w.c,(S+178),(y+19),15,(function() if (self.money<w.c) then return T.red end return T.gold end)(),"right",true)
txt(w.t,(S+12),(y+50),13,T.dim)
hit(S,y,188,68,function() self.sel=i end) end) end
local busy=(function() local q_=_len(self.q) if not _t(q_) then return _len(self.e) end return q_ end)()
btn(S,(H-62),188,46,(_t(busy) and (_s("Лишилось: ").._s((_len(self.q)+_len(self.e)))) or (_t(self.wave) and "Наступна хвиля" or "Почати")),function() do return self:send() end end,{on=true,off=not not _t(busy),z=17})
if _t(self.res) then end_(((self.res==1) and "Базу врятовано!" or "Базу захоплено"),(_s("Хвиль пройдено: ").._s(((self.res==1) and 25 or (self.wave-1)))),function() do return self:start() end end,"Ще раз",(self.res==1)) end end,free=function(self,x,y) do return ((((((x>=0) and (y>=0)) and (x<19)) and (y<14)) and not _in(self.block,(_s((_s(x).._s(","))).._s(y)))) and not _some(self.t,function(t) do return ((t.cx==x) and (t.cy==y)) end end)) end end,down=function(self,X,Y,b) if ((_t(self.res) or (X>722)) or (Y<56)) then do return end end
local x=_floor((X/38)) local y=_floor(((Y-56)/38)) local t=_find(self.t,function(t) do return ((t.cx==x) and (t.cy==y)) end end)
if _t(t) then self.pickT=t
do return end end
if _t(self.pickT) then self.pickT=nil
do return end end
local w=TW[self.sel]
if (((b==0) and _t(self:free(x,y))) and (self.money>=w.c)) then self.money=(self.money-w.c)
_push(self.t,{k=self.sel,wave=0,cx=x,cy=y,x=((x*38)+19),y=((y*38)+75),l=0,cd=0,a=(-1.57),paid=w.c}) end end})
return app("Оборона бази", 0x4F8146)
