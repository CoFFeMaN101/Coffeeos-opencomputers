-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("hockey")
local _ENV = kit
local vsBar
function vsBar(g) local m={[0]={[0]="pc","Комп'ютер",n=2},{[0]="two","Удвох",n=2},n=2}
if (_t(net) and _t(g.online)) then _push(m,{[0]="net","З другом",n=2}) end
local x=tabs(16,10,m,g.mode,function(k) g.mode=k
g:start() end)
if (g.mode=="pc") then tabs((x+14),10,{[0]={[0]=0,"Легко",n=2},{[0]=1,"Звичайно",n=2},{[0]=2,"Важко",n=2},n=3},g.lv,function(k) g.lv=k
g:start() end) end
btn((W-116),10,100,30,"Заново",function() do return g:start() end end,{on=true}) end
game({id="hockey",name="Аерохокей",mode="pc",lv=1,help="Рухай биту мишкою. Удвох: кожен своєю мишкою на своїй половині, або праворуч WASD. До семи голів.",move=function(self,X,Y) if (X<470) then self.ma={[0]=X,Y,n=2} else self.mb={[0]=X,Y,n=2} end end,start=function(self) self.sc={[0]=0,0,n=2}
self.a={x=200,y=334,u=0,w=0}
self.b={x=740,y=334,u=0,w=0}
self.res=nil
self:serve(0)
self.goal=0 end,serve=function(self,s) self.k={x=(_t(s) and 590 or 350),y=334,u=0,w=0} end,draw=function(self,dt) vsBar(self)
local L=30 local Rr=(W-30) local TT=66 local B=(H-18) local my0=((TT+B)/2) local g0=(my0-85) local g1=(my0+85)
box((L-14),(TT-14),((Rr-L)+28),((B-TT)+28),"#33567a",24)
box(L,TT,(Rr-L),(B-TT),"#eaf0f4",12)
box((L-14),g0,16,170,"#c93d36")
box((Rr-2),g0,16,170,"#3b7fc4")
line((W/2),TT,(W/2),B,T.red,4,.5)
hoop((W/2),my0,70,T.red,4,.5)
c.save()
c.beginPath()
c.rect(L,TT,(Rr-L),(B-TT))
c.clip()
hoop(L,my0,110,"#3b7fc4",3,.25)
hoop(Rr,my0,110,"#3b7fc4",3,.25)
c.restore()
box(0,g0,(L-14),170,T.win)
for y=(TT+30),_ceil(B)-1,56 do do for x=(L+40),_ceil(Rr)-1,56 do do circ(x,y,1.6,"#c7d5df") end end end end
txt(self.sc[0],((W/2)-60),(TT+44),54,"#c93d36","center",true)
txt(self.sc[1],((W/2)+60),(TT+44),54,"#3b7fc4","center",true)
local n=4 local h=(dt/n) local k=self.k local go go=function(p,tx,ty,v,x0,x1) local dx=(tx-p.x) local dy=(ty-p.y) local d=hyp(dx,dy) local m=_min(d,(v*h))
local ox=p.x local oy=p.y
if (d>.01) then p.x=(p.x+((dx/d)*m))
p.y=(p.y+((dy/d)*m)) end
p.x=cl(p.x,x0,x1)
p.y=cl(p.y,(TT+30),(B-30))
p.u=((p.x-ox)/h)
p.w=((p.y-oy)/h) end
if (not _t(self.res) and (h>0)) then for i=0,_ceil(n)-1 do do if (self.goal>0) then self.goal=(self.goal-h) end
if (self.mode=="two") then if _t(self.ma) then go(self.a,self.ma[0],self.ma[1],2200,(L+30),((W/2)-32)) end else if (mx>=0) then go(self.a,mx,my,2200,(L+30),((W/2)-32)) end end
if (((self.mode=="two") and _t(self.mb)) and not (((_t(K.KeyW) or _t(K.KeyA)) or _t(K.KeyS)) or _t(K.KeyD))) then go(self.b,self.mb[0],self.mb[1],2200,((W/2)+32),(Rr-30)) else if (self.mode=="two") then go(self.b,(self.b.x+(((_t(K.KeyD) and 1 or 0)-(_t(K.KeyA) and 1 or 0))*99)),(self.b.y+(((_t(K.KeyS) and 1 or 0)-(_t(K.KeyW) and 1 or 0))*99)),620,((W/2)+32),(Rr-30)) else local tx=(Rr-120) local ty=(my0+((k.y-my0)*.6))
if ((k.x>((W/2)-20)) or (k.u>100)) then if (k.x<(self.b.x-8)) then if ((k.x>((W/2)+10)) and (_abs(k.u)<520)) then if (not _t(self.am) or (R()<.004)) then self.am=((R()-.5)*(_t(self.lv) and 300 or 120)) end
local ax=(L-k.x) local ay=((my0+self.am)-k.y) local l=hyp(ax,ay)
tx=(k.x-((ax/l)*26))
ty=(k.y-((ay/l)*26)) else local t=_max(0,(((Rr-130)-k.x)/_max(80,k.u)))
ty=(k.y+(k.w*t))
while ((ty<(TT+18)) or (ty>(B-18))) do do ty=((ty<(TT+18)) and ((2*(TT+18))-ty) or ((2*(B-18))-ty)) end end end else tx=(Rr-40)
ty=(k.y+((k.y<my0) and 60 or (-60))) end end
go(self.b,tx,ty,({[0]=330,560,900,n=3})[self.lv],((W/2)+32),(Rr-30)) end end
if (self.goal>0) then goto c119 end
k.x=(k.x+(k.u*h))
k.y=(k.y+(k.w*h))
k.u=(k.u*(1-(.25*h)))
k.w=(k.w*(1-(.25*h)))
local r=18 local inG=((k.y>(g0+12)) and (k.y<(g1-12)))
if (k.y<(TT+r)) then k.y=(TT+r)
k.w=(_abs(k.w)*.92) end
if (k.y>(B-r)) then k.y=(B-r)
k.w=((-_abs(k.w))*.92) end
if not _t(inG) then if (k.x<(L+r)) then k.x=(L+r)
k.u=(_abs(k.u)*.92) end
if (k.x>(Rr-r)) then k.x=(Rr-r)
k.u=((-_abs(k.u))*.92) end end
for _,p in _of({[0]=self.a,self.b,n=2}) do do local dx=(k.x-p.x) local dy=(k.y-p.y) local d=_or(hyp(dx,dy),1)
if (d<(30+r)) then local a=(dx/d) local b=(dy/d)
k.x=(p.x+(a*48.2))
k.y=(p.y+(b*48.2))
local v=(((k.u-p.u)*a)+((k.w-p.w)*b))
if (v<0) then k.u=(k.u-((1.85*v)*a))
k.w=(k.w-((1.85*v)*b))
local s=hyp(k.u,k.w)
if (s>1300) then k.u=(k.u*(1300/s))
k.w=(k.w*(1300/s)) end
if ((-v)>150) then boom((k.x-(a*r)),(k.y-(b*r)),4,{[0]="#fff","#8fb6cf",n=2},90,0,.25) end end end end end
if ((k.x<(L-16)) or (k.x>(Rr+16))) then local s=((k.x<L) and 1 or 0)
self.sc[s]=self.sc[s]+1
boom(cl(k.x,L,Rr),k.y,40,(_t(s) and {[0]="#3b7fc4","#fff",n=2} or {[0]="#c93d36","#fff",n=2}),260)
self:serve((_t(s) and 0 or 1))
self.goal=.9
if (self.sc[s]>6) then self.res=(s+1) end end end ::c119:: end end
if ((self.goal<=0) or ((now%.2)<.1)) then circ(k.x,(k.y+3),18,"#0004")
circ(k.x,k.y,18,"#22262b")
hoop(k.x,k.y,12,"#4a525b",2) end
for _,_v in _of({[0]={[0]=self.a,"#c93d36","#8d2620",n=3},{[0]=self.b,"#3b7fc4","#234f7e",n=3},n=2}) do local p=_v[0] local a=_v[1] local b=_v[2] do circ(p.x,(p.y+5),30,"#0003")
circ(p.x,p.y,30,a)
hoop(p.x,p.y,23,b,4)
circ(p.x,p.y,12,b)
circ((p.x-3),(p.y-4),5,"#fff",.35) end end
sparks(dt)
if _t(self.res) then end_(((self.mode=="pc") and ((self.res==1) and "Перемога!" or "Програв") or ((self.res==1) and "Перемогли червоні" or "Перемогли сині")),_join(self.sc," : "),function() do return self:start() end end,"Ще матч",(function() if (self.mode=="pc") then return (self.res==1) end return nil end)()) end end})
return app("Аерохокей", 0x8FB6CF)
