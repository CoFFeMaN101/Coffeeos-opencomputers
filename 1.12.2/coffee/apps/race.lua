-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("race")
local _ENV = kit
local TRK={[0]={[0]="Узбережжя","#7ec8e8","#f3dfb5","#58a35a","#4d9450",11,n=6},{[0]="Захід сонця","#47305f","#f08a5a","#8a5a4a","#7d5043",29,n=6},{[0]="Ніч у місті","#0b1024","#2a2f5c","#23324a","#1f2c42",47,n=6},n=3}
game({id="race",name="Гонки",tr=0,help="Стрілки або WASD: газ, гальмо, кермо. Мишкою: затисни, і машина їде туди, де курсор. Три кола, трафік і рекорди.",start=function(self) local sd=TRK[self.tr][5]
local rnd rnd=function() do return ((function() sd=((sd*16807)%2147483647) return sd end)()/2147483647) end end
self.S={n=0}
local add add=function(n,cv,hl) local y0 if _t(_len(self.S)) then y0=(self.S[(_len(self.S)-1)]).y else y0=0 end
for i=0,_ceil(n)-1 do do local t=(i/n) local e=((t<.3) and (t/.3) or ((t>.7) and ((1-t)/.3) or 1)) local s=((1-_cos((3.141592653589793*t)))/2)
_push(self.S,{c=(((cv*e)*e)*(3-(2*e))),y=(y0+(hl*s))}) end end end
add(60,0,0)
for i=0,12 do do add((35+_floor((rnd()*60))),((rnd()-.5)*9),((rnd()-.5)*2600))
if (rnd()<.4) then add(30,0,((rnd()-.5)*1400)) end end end
add(70,2,(-(self.S[(_len(self.S)-1)]).y))
add(40,0,0)
_each(self.S,function(s,i) s.o={n=0}
if ((i%9)==0) then _push(s.o,{[0]=((-1.5)-(rnd()*2.4)),_floor((rnd()*3)),n=2})
_push(s.o,{[0]=(1.5+(rnd()*2.4)),_floor((rnd()*3)),n=2}) end
if (((i%6)==0) and (_abs(s.c)>2.4)) then _push(s.o,{[0]=((s.c>0) and (-1.35) or 1.35),3,s.c,n=3}) end end)
self.L=(_len(self.S)*200)
self.z=0
self.x=0
self.v=0
self.lap=1
self.t=0
self.lt=0
self.laps={n=0}
self.cd=3.2
self.res=nil
self.sky=0
self.shake=0
self.tilt=0
self.hz=(-1)
self.cars={n=0}
for i=0,33 do do _push(self.cars,{z=((((i+2)*self.L)/36)+(rnd()*2500)),x=(({[0]=(-.62),0,.62,n=3})[(i%3)]+(rnd()*.1)),v=(3200+(rnd()*3300)),k=({[0]="#5b9be0","#f0c04c","#e8e2da","#9b6fd8","#4fb477",n=5})[(i%5)],b=((i%6)==5)}) end end end,draw=function(self,dt) local T0=TRK[self.tr] local M=12000 local N=_len(self.S) local seg seg=function(z) do return self.S[(_floor((z/200))%N)] end end
local gas=(function() local q_=K.ArrowUp if not _t(q_) then return K.KeyW end return q_ end)() local br=(function() local q_=(function() local q_=K.ArrowDown if not _t(q_) then return K.KeyS end return q_ end)() if not _t(q_) then return K.Space end return q_ end)() local st=(((_t(K.ArrowRight) or _t(K.KeyD)) and 1 or 0)-((_t(K.ArrowLeft) or _t(K.KeyA)) and 1 or 0))
if (_t(held) and (my>48)) then gas=true
st=cl(((mx-(W/2))/210),(-1),1) end
if (self.cd>0) then self.cd=(self.cd-dt)
gas=0
st=0 end
if not _t(self.res) then local p=(self.v/M) local s=seg((self.z+900))
self.x=(self.x+(((st*dt)*2.1)*_min(1,(p*2.4))))
self.x=(self.x-(((((dt*2.05)*p)*p)*s.c)*.17))
self.tilt=(_or(self.tilt,0)+(((st*_min(1,(p*2)))-_or(self.tilt,0))*_min(1,(dt*8))))
self.v=(self.v+((_t(br) and (-9000) or (_t(gas) and (3900*(1-(p*.72))) or (-2300)))*dt))
if ((_abs(self.x)>1.02) and (self.v>3200)) then self.v=(self.v-(11000*dt)) end
self.v=cl(self.v,0,M)
self.x=cl(self.x,(-2.3),2.3)
local oz=self.z
self.z=(self.z+(self.v*dt))
if (self.cd<=0) then self.t=(self.t+dt)
self.lt=(self.lt+dt) end
self.sky=(self.sky+(((s.c*p)*dt)*42))
for _,o in _of(s.o) do do if ((o[1]~=3) or true) then local zz=(_floor(((self.z+900)/200))*200)
if ((((_abs((self.x-(o[0]*1)))<.28) and (_abs(self.x)>1.02)) and (self.v>1500)) and (self.hz~=zz)) then self.hz=zz
self.v=(self.v*.15)
self.shake=.4 end end end end
for _,q in _of(self.cars) do do q.z=((q.z+(q.v*dt))%self.L)
local d=((((q.z-self.z)-900)+(self.L*2))%self.L)
if ((((d<340) or (d>(self.L-120))) and (_abs((q.x-self.x))<.42)) and (self.v>q.v)) then self.v=(q.v*.55)
self.shake=.3 end end end
if (self.z>=self.L) then self.z=(self.z-self.L)
_push(self.laps,self.lt)
best((_s("race").._s(self.tr)),(_round((self.lt*100))/100),true)
self.lt=0
if ((function() self.lap=self.lap+1 return self.lap end)()>3) then self.res=1 end end end
local g=c.createLinearGradient(0,48,0,360)
g.addColorStop(0,T0[1])
g.addColorStop(1,T0[2])
c.fillStyle=g
c.fillRect(0,0,W,H)
if (self.tr==2) then for i=0,59 do do circ(((((((i*i)*91)+(i*137))-(self.sky*.4))+9e4)%W),(50+(((i*i)*47)%200)),(1+((i%3)*.3)),"#fff",.6) end end end
circ((((W/2)+180)-((self.sky*.1)%600)),((self.tr==0) and 130 or 215),((self.tr==2) and 26 or 44),((self.tr==2) and "#e8ecff" or "#fff0c0"),.9)
for k=0,1 do do c.fillStyle=(({[0]={[0]="#9cc4b0","#74a886",n=2},{[0]="#7a4666","#5d3552",n=2},{[0]="#1a2145","#141a36",n=2},n=3})[self.tr])[k]
c.beginPath()
c.moveTo(0,400)
for x=0,W,10 do do local q=((x+(self.sky*(_t(k) and 1.6 or .9)))/(_t(k) and 110 or 170))
c.lineTo(x,((self.tr==2) and (290-(((_sin((_floor((q*4))*12.9))*.5)+.5)*(_t(k) and 95 or 135))) or (300-(_abs((_sin(q)+(_sin((q*2.3))*.4)))*(_t(k) and 46 or 80))))) end end
c.lineTo(W,400)
c.fill() end end
local D=120 local dep=.84 local cz=self.z local i0=_floor((cz/200)) local f=((cz%200)/200) local pf=(((cz+900)%200)/200) local A=seg((cz+900)) local B=seg((cz+1100)) local cy=((A.y+((B.y-A.y)*pf))+1050) local sx=(self.x*2000)
local x=0 local dx=(-((self.S[(i0%N)]).c*f)) local top=H
local pr={n=0} local sh if (self.shake>0) then sh=(function() self.shake=(self.shake-dt) return ((R()-.5)*9) end)() else sh=0 end
local P P=function(X,Y,Z) local s=(dep/_max(1,Z))
do return {[0]=(((W/2)+(((s*X)*W)/2))+sh),((340-((((s*Y)*H)/2)*1.35))+0),((s*W)/2),n=3} end end
for n=0,_ceil(D)-1 do do local s=self.S[((i0+n)%N)] local t=self.S[(((i0+n)+1)%N)] local z1=((n*200)-(f*200)) local z2=(z1+200) local a=P((x-sx),(s.y-cy),z1) local b=P(((x+dx)-sx),(t.y-cy),z2)
x=(x+dx)
dx=(dx+s.c)
s.p=a
s.clip=top
_push(pr,s)
if (((z1<20) or (b[1]>=a[1])) or (b[1]>=top)) then goto c190 end
local e=(((i0+n)%6)<3) local q=(1-_exp(((-((n/D)^2))*3.2)))
if _t(e) then c.fillStyle=T0[3] else c.fillStyle=T0[4] end
c.fillRect(0,b[1],W,((_min(top,a[1])-b[1])+1))
local quad quad=function(l,r,k) c.fillStyle=k
c.beginPath()
c.moveTo((a[0]+(a[2]*l)),(a[1]+1.2))
c.lineTo((a[0]+(a[2]*r)),(a[1]+1.2))
c.lineTo((b[0]+(b[2]*r)),b[1])
c.lineTo((b[0]+(b[2]*l)),b[1])
c.fill() end
quad((-2250),2250,(_t(e) and "#d94f45" or "#efe9e0"))
quad((-2000),2000,((((i0+n)%N)<4) and "#efe9e0" or (_t(e) and "#57545e" or "#524f59")))
if _t(e) then quad((-700),(-640),"#efe9e0")
quad(640,700,"#efe9e0") end
if (q>.02) then c.globalAlpha=q
c.fillStyle=T0[2]
c.fillRect(0,b[1],W,((_min(top,a[1])-b[1])+1))
c.globalAlpha=1 end
top=b[1] end ::c190:: end
for n=(D-1),_floor(2)+1,-1 do do local s=pr[n] local k=s.p[2]
if (k<=0) then goto c191 end
c.save()
c.beginPath()
c.rect(0,0,W,s.clip)
c.clip()
for _,o in _of(s.o) do do local X=(s.p[0]+((o[0]*2000)*k)) local Y=s.p[1] local z=(k*1000)
if (o[1]==3) then line(X,Y,X,(Y-(z*.55)),"#efe9e0",_max(1,(z*.05)))
box((X-(z*.4)),(Y-(z*.95)),(z*.8),(z*.45),"#22202a",(z*.05))
local d=((o[2]>0) and 1 or (-1))
poly({[0]={[0]=(X-((d*z)*.2)),(Y-(z*.88)),n=2},{[0]=(X+((d*z)*.22)),(Y-(z*.72)),n=2},{[0]=(X-((d*z)*.2)),(Y-(z*.57)),n=2},n=3},T.gold) else if (self.tr==2) then line(X,Y,X,(Y-(z*2.6)),"#6b7090",_max(1,(z*.07)))
circ(X,(Y-(z*2.6)),(z*.2),"#ffe7a0")
circ(X,(Y-(z*2.6)),(z*.5),"#ffe7a0",.25) else if (o[1]==0) then box((X-(z*.07)),(Y-(z*.8)),(z*.14),(z*.8),"#6b4a33")
for i=0,2 do do poly({[0]={[0]=(X-(z*(.62-(i*.13)))),(Y-(z*(.6+(i*.5)))),n=2},{[0]=(X+(z*(.62-(i*.13)))),(Y-(z*(.6+(i*.5)))),n=2},{[0]=X,(Y-(z*(1.5+(i*.5)))),n=2},n=3},(_t(self.tr) and "#5b3b4b" or "#2f7247")) end end else if (o[1]==1) then line(X,Y,(X+(z*.25)),(Y-(z*2)),"#8a6a48",_max(1,(z*.13)))
for i=0,4 do do local a=((i*1.256)+.3)
line((X+(z*.25)),(Y-(z*2)),((X+(z*.25))+((_cos(a)*z)*.8)),(((Y-(z*2))+((_sin(a)*z)*.35))+(z*.15)),(_t(self.tr) and "#6d4350" or "#3b8a4d"),_max(1,(z*.15))) end end else circ(X,(Y-(z*.25)),(z*.42),(_t(self.tr) and "#6d4a4f" or "#4b8a4a")) end end end end end end
for _,q in _of(self.cars) do do if (_floor((q.z/200))==((i0+n)%N)) then self:car((s.p[0]+((q.x*2000)*k)),s.p[1],((k*760)*(_t(q.b) and 1.25 or 1)),q.k,q.b,0) end end end
c.restore() end ::c191:: end
if ((_abs(self.x)>1.02) and (self.v>800)) then boom(((W/2)+((R()-.5)*120)),(H-46),1,{[0]=T0[3],"#a98a6a",n=2},120,200,.4) end
sparks(dt)
self:car(((W/2)+sh),((H-30)+((self.v>0) and (((_sin((now*40))*self.v)/M)*1.4) or 0)),178,T.red,false,_or(self.tilt,0),br)
box(0,0,W,48,T.win)
tabs(16,10,_map(TRK,function(t,i) do return {[0]=i,t[0],n=2} end end),self.tr,function(k) self.tr=k
self:start() end)
txt((_s((_s("Коло ").._s(_min(3,self.lap)))).._s(" з 3")),430,25,17,T.text,"left",true)
txt((_s((_s(time(self.lt)).._s("."))).._s(_floor(((self.lt*10)%10)))),540,25,17)
local b=best((_s("race").._s(self.tr)))
txt((_t(b) and (_s((_s((_s("Рекорд кола ").._s(time(b)))).._s("."))).._s(_floor(((b*10)%10)))) or "Рекорду ще нема"),620,25,15,T.dim)
btn((W-116),10,100,30,"Заново",function() do return self:start() end end,{on=true})
box((W-154),(H-74),138,56,"#1a181dcc",12)
txt(_round(((self.v/M)*290)),(W-64),(H-46),32,T.text,"right",true)
txt("км/год",(W-58),(H-40),13,T.dim)
if (self.cd>0) then txt(((self.cd>.2) and _min(3,_ceil((self.cd-.2))) or "Руш!"),(W/2),220,80,"#fff","center",true) else if (self.t<1) then txt("Руш!",(W/2),220,80,T.gold,"center",true) end end
if _t(self.res) then end_("Фініш!",(_s((_s(_join(_map(self.laps,function(l) do return (_s((_s(time(l)).._s("."))).._s(_floor(((l*10)%10)))) end end)," ")).._s(" разом "))).._s(time(self.t))),function() do return self:start() end end,"Ще заїзд",true) end end,car=function(self,x,y,w,k,truck,tl,br) local h=(_t(truck) and (w*.95) or (w*.52))
c.save()
c.translate(x,y)
if _t(tl) then c.transform(1,(tl*.05),((-tl)*.1),1,0,0) end
c.globalAlpha=.3
c.fillStyle="#000"
c.beginPath()
c.ellipse(0,0,(w*.56),(w*.08),0,0,7)
c.fill()
c.globalAlpha=1
box(((-w)*.48),((-w)*.17),(w*.2),(w*.17),"#17151a",(w*.03))
box((w*.28),((-w)*.17),(w*.2),(w*.17),"#17151a",(w*.03))
if _t(truck) then box(((-w)*.46),(-h),(w*.92),(h*.88),k,(w*.03))
line(0,((-h)*.95),0,((-h)*.2),"#0005",(w*.015)) else poly({[0]={[0]=((-w)*.36),((-w)*.3),n=2},{[0]=((-w)*.27),(-h),n=2},{[0]=(w*.27),(-h),n=2},{[0]=(w*.36),((-w)*.3),n=2},n=4},k)
poly({[0]={[0]=(((-w)*.29)+((tl*w)*.02)),((-w)*.31),n=2},{[0]=(((-w)*.22)+((tl*w)*.02)),((-h)+(w*.04)),n=2},{[0]=((w*.22)+((tl*w)*.02)),((-h)+(w*.04)),n=2},{[0]=((w*.29)+((tl*w)*.02)),((-w)*.31),n=2},n=4},"#23222a")
box(((-w)*.5),((-w)*.32),w,(w*.22),k,(w*.06))
box(((-w)*.5),((-w)*.36),w,(w*.05),"#0004",(w*.02)) end
local l=(_t(br) and "#ff5a4a" or "#a3322b")
box(((-w)*.45),((-w)*.26),(w*.17),(w*.07),l,(w*.02))
box((w*.28),((-w)*.26),(w*.17),(w*.07),l,(w*.02))
box(((-w)*.12),((-w)*.2),(w*.24),(w*.07),"#efe9e0",(w*.01))
c.restore() end})
return app("Гонки", 0xB8604A)
