-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("pool")
local _ENV = kit
local vsBar
function vsBar(g) local m={[0]={[0]="pc","Комп'ютер",n=2},{[0]="two","Удвох",n=2},n=2}
if (_t(net) and _t(g.online)) then _push(m,{[0]="net","З другом",n=2}) end
local x=tabs(16,10,m,g.mode,function(k) g.mode=k
g:start() end)
if (g.mode=="pc") then tabs((x+14),10,{[0]={[0]=0,"Легко",n=2},{[0]=1,"Звичайно",n=2},{[0]=2,"Важко",n=2},n=3},g.lv,function(k) g.lv=k
g:start() end) end
btn((W-116),10,100,30,"Заново",function() do return g:start() end end,{on=true}) end
local PB={[0]="#f7f3ea","#f0c04c","#3b6fc4","#d8443a","#6b45a8","#e8833a","#2f8a55","#8a2f35","#1b191d",n=9} local BR_=11.5 local TX=70 local TY=130 local TWD=800 local THT=400
local POCK={[0]={[0]=(TX-3),(TY-3),n=2},{[0]=(TX+(TWD/2)),(TY-9),n=2},{[0]=((TX+TWD)+3),(TY-3),n=2},{[0]=(TX-3),((TY+THT)+3),n=2},{[0]=(TX+(TWD/2)),((TY+THT)+9),n=2},{[0]=((TX+TWD)+3),((TY+THT)+3),n=2},n=6}
game({id="pool",name="Більярд",mode="pc",lv=1,help="Цілься мишкою, затисни й відтягни назад для сили, відпусти для удару. Права кнопка скасовує. Правила вісімки.",start=function(self) local o={[0]=1,9,2,10,8,3,11,4,12,5,13,6,14,7,15,n=15}
self.b={[0]={n=0,x=(TX+200),y=(TY+200),u=0,w=0},n=1}
local k=0
for i=0,4 do do for j=0,i do do _push(self.b,{n=o[(function() local q_=k k=q_+1 return q_ end)()],x=((TX+570)+(i*20.4)),y=((TY+200)+((j-(i/2))*23.6)),u=0,w=0}) end end end end
self.t=0
self.grp={[0]=nil,nil,n=2}
self.run=false
self.res=nil
self.pull=0
self.dr=nil
self.hand=true
self.msg="Розбивай"
self.down_={n=0}
self.wait=1
self.aimA=0
self.brk=true end,kind=function(self,n) if ((n==0) or (n==8)) then do return nil end else if (n<8) then do return 0 end else do return 1 end end end end,cue=function(self) do return _find(self.b,function(b) do return (b.n==0) end end) end end,rest=function(self,p) do return _len(_filter(self.b,function(b) do return (self:kind(b.n)==self.grp[p]) end end)) end end,free=function(self,x,y,s) do return (((((x>(TX+BR_)) and (x<((TX+TWD)-BR_))) and (y>(TY+BR_))) and (y<((TY+THT)-BR_))) and not _some(self.b,function(b) do return ((b~=s) and (hyp((b.x-x),(b.y-y))<((BR_*2)+.5))) end end)) end end,hit=function(self,a,p) local q=self:cue()
q.u=(_cos(a)*p)
q.w=(_sin(a)*p)
self.run=true
self.first=nil
self.pot={n=0}
self.hand=false end,phys=function(self,h) local D=(BR_*2)
for _,b in _of(self.b) do do b.x=(b.x+(b.u*h))
b.y=(b.y+(b.w*h))
local v=hyp(b.u,b.w)
if (v>0) then local n=_max(0,(v-((95+(v*.32))*h)))
b.u=(b.u*(n/v))
b.w=(b.w*(n/v))
if (n<4) then b.w=0 b.u=b.w end end end end
do local i=0 while (i<_len(self.b)) do do do local j=(i+1) while (j<_len(self.b)) do do local p=self.b[i] local q=self.b[j] local dx=(q.x-p.x) local dy=(q.y-p.y) local d=hyp(dx,dy)
if ((d<D) and (d>0)) then local a=(dx/d) local b=(dy/d) local o=((D-d)/2)
p.x=(p.x-(a*o))
p.y=(p.y-(b*o))
q.x=(q.x+(a*o))
q.y=(q.y+(b*o))
local v=(((p.u-q.u)*a)+((p.w-q.w)*b))
if (v>0) then local k=(v*.97)
p.u=(p.u-(k*a))
p.w=(p.w-(k*b))
q.u=(q.u+(k*a))
q.w=(q.w+(k*b))
if (not _t(self.first) and ((p.n==0) or (q.n==0))) then self.first=(function() local q_=p.n if not _t(q_) then return q.n end return q_ end)() end end end end j=j+1 end end end i=i+1 end end
for _,b in _of(self.b) do do for _,p in _of(POCK) do do if (hyp((b.x-p[0]),(b.y-p[1]))<20) then b.in_=p
do break end end end end
if _t(b.in_) then goto c239 end
local mid=(_abs((b.x-(TX+(TWD/2))))<17) local cx=(_min((b.x-TX),((TX+TWD)-b.x))<22) local cy=(_min((b.y-TY),((TY+THT)-b.y))<22)
if (_t(cx) and _t(cy)) then goto c239 end
if (b.x<(TX+BR_)) then b.x=(TX+BR_)
b.u=(_abs(b.u)*.8) end
if (b.x>((TX+TWD)-BR_)) then b.x=((TX+TWD)-BR_)
b.u=((-_abs(b.u))*.8) end
if not _t(mid) then if (b.y<(TY+BR_)) then b.y=(TY+BR_)
b.w=(_abs(b.w)*.8) end
if (b.y>((TY+THT)-BR_)) then b.y=((TY+THT)-BR_)
b.w=((-_abs(b.w))*.8) end end end ::c239:: end
for _,b in _of(_filter(self.b,function(b) do return b.in_ end end)) do do _push(self.pot,b.n)
_splice(self.b,_index(self.b,b),1)
if _t(b.n) then _push(self.down_,b.n) end
boom(b.in_[0],b.in_[1],8,{[0]=PB[((b.n>8) and (b.n-8) or b.n)],"#fff",n=2},90,0,.4) end end end,rule=function(self) local p=self.t local g=self.grp[p] local pot=self.pot local scr=_has(pot,0)
local foul=(_t(scr) and "Биток у лузі" or (not _t(self.first) and "Не влучив у жодну кулю" or ""))
if (not _t(foul) and (g~=nil)) then local k=self:kind(self.first) local need=_if(_t(self.had),g,nil)
if (function() if (self.first==8) then return _t(self.had) else return (k~=g) end end)() then foul="Спершу треба бити свою" end else if (((not _t(foul) and (g==nil)) and (self.first==8)) and not _t(self.brk)) then foul="Вісімку бити рано" end end
if _has(pot,8) then self.res=(((not _t(foul) and (g~=nil)) and not _t(self.had)) and (p+1) or (2-p))
self.run=false
do return end end
local good=_filter(pot,function(n) do return n end end)
if ((((g==nil) and not _t(foul)) and _t(_len(good))) and not _t(self.brk)) then self.grp[p]=self:kind(good[0])
self.grp[(1-p)]=(1-self.grp[p]) end
local own=_some(good,function(n) do return ((self.grp[p]==nil) or (self:kind(n)==self.grp[p])) end end)
if _t(scr) then _push(self.b,{n=0,x=(TX+200),y=(TY+200),u=0,w=0}) end
local q=self:cue()
if _t(foul) then do local i=0 while ((i<200) and not _t(self:free(q.x,q.y,q))) do do q.x=((TX+100)+(R()*200))
q.y=((TY+40)+(R()*320)) end i=i+1 end end
self.hand=true end
self.brk=false
if (_t(foul) or not _t(own)) then self.t=(1-p) end
self.msg=(_t(foul) and (_s(foul).._s(", биток у руку")) or (_t(own) and (((g==nil) and (self.grp[p]~=nil)) and (_s((_t(self.grp[p]) and "Твої смугасті" or "Твої цілі")).._s(". Ще удар")) or "Є! Ще удар") or (_t(_len(good)) and "Чужа куля в лузі, хід переходить" or "Не забито, хід переходить")))
self.run=false
self.wait=.9 end,ray=function(self,a) local q=self:cue() local u=_cos(a) local w=_sin(a)
local t=1e9 local b=nil
for _,o in _of(self.b) do do if (o==q) then goto c243 end
local dx=(o.x-q.x) local dy=(o.y-q.y) local s=((dx*u)+(dy*w))
if (s<=0) then goto c243 end
local d2=(((dx*dx)+(dy*dy))-(s*s)) local r=(BR_*2)
if (d2<(r*r)) then local k=(s-_sqrt(((r*r)-d2)))
if (k<t) then t=k
b=o end end end ::c243:: end
for _,_v in _of({[0]={[0]=q.x,u,(TX+BR_),((TX+TWD)-BR_),n=4},{[0]=q.y,w,(TY+BR_),((TY+THT)-BR_),n=4},n=2}) do local p=_v[0] local v=_v[1] local l=_v[2] local h=_v[3] do if ((v>0) and (((h-p)/v)<t)) then t=((h-p)/v)
b=nil end
if ((v<0) and (((l-p)/v)<t)) then t=((l-p)/v)
b=nil end end end
do return {x=(q.x+(u*t)),y=(q.y+(w*t)),b=b} end end,clear=function(self,ax,ay,bx,by,skip) local l=_or(hyp((bx-ax),(by-ay)),1)
do return not _some(self.b,function(o) if _has(skip,o) then do return false end end
local s=((((o.x-ax)*(bx-ax))+((o.y-ay)*(by-ay)))/l)
if ((s<0) or (s>l)) then do return false end end
do return ((_abs((((o.x-ax)*(by-ay))-((o.y-ay)*(bx-ax))))/l)<((BR_*2)-.5)) end end) end end,think=function(self) local q=self:cue() local g=self.grp[self.t]
if (_t(self.hand) and not _t(self.brk)) then for i=0,39 do do local x=((TX+40)+(R()*720)) local y=((TY+40)+(R()*320))
if _t(self:free(x,y,q)) then q.x=x
q.y=y
local s=self:plan()
if (_t(s) and (s[0]>.75)) then do return s end end end end end end
do return (function() local q_=self:plan() if not _t(q_) then return {[0]=0,self:near(),520,n=3} end return q_ end)() end end,near=function(self) local q=self:cue() local g=self.grp[self.t] local l=_filter(self.b,function(b) do return (function() local q_=b.n if _t(q_) then return (function() if (g==nil) then return (b.n~=8) end return (function() if _t(self:rest(self.t)) then return (self:kind(b.n)==g) end return (b.n==8) end)() end)() end return q_ end)() end end)
local r=nil
for _,o in _of(l) do do local a=_atan((o.y-q.y),(o.x-q.x))
if ((self:ray(a)).b==o) then do return a end end
r=a end end
if (r==nil) then do return 0 end else do return r end end end,plan=function(self) local q=self:cue() local g=self.grp[self.t] local l=_filter(self.b,function(b) do return (function() local q_=b.n if _t(q_) then return (function() if (g==nil) then return (b.n~=8) end return (function() if _t(self:rest(self.t)) then return (self:kind(b.n)==g) end return (b.n==8) end)() end)() end return q_ end)() end end)
local best=nil
for _,o in _of(l) do do for _,p in _of(POCK) do do local dx=(p[0]-o.x) local dy=(p[1]-o.y) local d=hyp(dx,dy) local gx=(o.x-(((dx/d)*BR_)*2)) local gy=(o.y-(((dy/d)*BR_)*2)) local e=hyp((gx-q.x),(gy-q.y)) local cs=((((gx-q.x)*dx)+((gy-q.y)*dy))/(e*d))
if (((cs<.25) or not _t(self:clear(o.x,o.y,p[0],p[1],{[0]=o,q,n=2}))) or not _t(self:clear(q.x,q.y,gx,gy,{[0]=o,q,n=2}))) then goto c248 end
local s=(cs-((d+e)/2600))
if (not _t(best) or (s>best[0])) then best={[0]=s,_atan((gy-q.y),(gx-q.x)),cl((((380+(d*.95))+(e*.75))/_max(.45,cs)),380,1250),n=3} end end ::c248:: end end end
do return best end end,draw=function(self,dt) vsBar(self)
txt(self.msg,(W/2),72,16,T.gold,"center",true)
local bot=((self.mode=="pc") and (self.t==1))
_each({[0]="Ліворуч","Праворуч",n=2},function(s,i) local nm=((self.mode=="pc") and (_t(i) and "Комп'ютер" or "Ти") or (_t(i) and "Гравець 2" or "Гравець 1")) local X=(_t(i) and (W-30) or 30) local al=(_t(i) and "right" or "left")
txt(nm,X,62,17,(function() if ((self.t==i) and not _t(self.res)) then return T.gold end return T.text end)(),al,true)
local g=self.grp[i]
txt(((g==nil) and "" or (_s((_t(g) and "смугасті, лишилось " or "цілі, лишилось ")).._s(self:rest(i)))),X,82,14,T.dim,al) end)
box((TX-34),(TY-34),(TWD+68),(THT+68),"#5b3823",20)
box((TX-30),(TY-30),(TWD+60),(THT+60),"#74482d",18)
box((TX-10),(TY-10),(TWD+20),(THT+20),"#1d6146",6)
box(TX,TY,TWD,THT,"#2a8059",3)
line((TX+200),TY,(TX+200),(TY+THT),"#fff",1.5,.2)
circ((TX+570),(TY+200),3,"#fff",.35)
for _,p in _of(POCK) do do circ(p[0],p[1],21,"#12100f")
hoop(p[0],p[1],21,"#3b2517",3) end end
for i=1,7 do do if (i~=4) then for _,y in _of({[0]=(TY-21),((TY+THT)+21),n=2}) do do circ((TX+(i*100)),y,3,"#e8d9b8") end end end end end
if _t(self.run) then local k=_min(12,_ceil((dt/.0025)))
do local i=0 while ((i<k) and _t(self.run)) do do local i=i do self:phys((dt/k))
if not _some(self.b,function(b) do return (function() local q_=b.u if not _t(q_) then return b.w end return q_ end)() end end) then self:rule() end end end i=i+1 end end end
local q=self:cue()
if ((_t(q) and not _t(self.run)) and not _t(self.res)) then local a=self.aimA
if not _t(bot) then if _t(self.place) then if _t(self:free(mx,my,q)) then q.x=mx
q.y=my end else if _t(self.dr) then local d=(((mx-self.dr[0])*_cos(a))+((my-self.dr[1])*_sin(a)))
self.pull=cl(((-d)/160),0,1) else if (mx>=0) then self.aimA=_atan((my-q.y),(mx-q.x)) a=self.aimA end end end else if not _t(self.pl) then self.pl=self:think()
self.pl[1]=(self.pl[1]+((R()-.5)*({[0]=.075,.028,.006,n=3})[self.lv]))
self.wait=1.1 end
self.wait=(self.wait-dt)
local d=(self.pl[1]-self.aimA)
d=(d-(_round((d/6.2832))*6.2832))
self.aimA=(self.aimA+(d*_min(1,(dt*6))))
a=self.aimA
self.pull=((self.wait<.4) and (((.4-_max(0,self.wait))*self.pl[2])/520) or 0)
if (self.wait<=0) then self.pull=0
local p=self.pl
self.pl=nil
self.had=((self.grp[1]~=nil) and (self:rest(1)>0))
self:hit(p[1],(_t(self.brk) and 1500 or p[2])) end end
if (not _t(self.run) and not _t(self.place)) then local r=self:ray(a)
line(q.x,q.y,r.x,r.y,"#fff",1.6,.5)
hoop(r.x,r.y,BR_,"#fff",1.6,.7)
if _t(r.b) then local d=_atan((r.b.y-r.y),(r.b.x-r.x))
line(r.b.x,r.b.y,(r.b.x+(_cos(d)*70)),(r.b.y+(_sin(d)*70)),T.gold,2,.8) end
local u=(-_cos(a)) local w=(-_sin(a)) local s=(18+(self.pull*90))
line((q.x+(u*s)),(q.y+(w*s)),(q.x+(u*(s+250))),(q.y+(w*(s+250))),"#4a2e1b",9)
line((q.x+(u*s)),(q.y+(w*s)),(q.x+(u*(s+150))),(q.y+(w*(s+150))),"#d9ab6b",6)
line((q.x+(u*s)),(q.y+(w*s)),(q.x+(u*(s+5))),(q.y+(w*(s+5))),"#6fb3e0",6) end end
local mine=(((not _t(bot) and not _t(self.run)) and not _t(self.res)) and (self.grp[self.t]~=nil)) local left if _t(mine) then left=self:rest(self.t) else left=0 end
for _,b in _of(self.b) do do circ((b.x+2),(b.y+4),BR_,"#000",.3)
if ((_t(mine) and _t(b.n)) and (function() if _t(left) then return (self:kind(b.n)==self.grp[self.t]) else return (b.n==8) end end)()) then hoop(b.x,b.y,(BR_+4),T.gold,2.4,.9) end
self:ball(b.n,b.x,b.y,BR_) end end
sparks(dt)
if (self.pull>0) then box(20,150,14,320,T.field,7)
box(20,(150+(320*(1-self.pull))),14,(320*self.pull),(function() if (self.pull>.75) then return T.red end return T.gold end)(),7) end
_each(self.down_,function(n,i) do return self:ball(n,((TX+80)+(i*29)),(H-30),11) end end)
if (((not _t(bot) and _t(self.hand)) and not _t(self.run)) and not _t(self.res)) then btn((W-190),(H-44),160,32,(_t(self.place) and "Клацни, де поставити" or "Переставити биток"),function() self.place=not _t(self.place) end,{on=self.place,z=13.5}) end
if _t(self.res) then end_(((self.mode=="pc") and ((self.res==1) and "Перемога!" or "Виграв комп'ютер") or (_s("Виграв гравець ").._s(self.res))),(_has(self.pot,8) and "Вісімка в лузі" or ""),function() do return self:start() end end,"Ще партію",(function() if (self.mode=="pc") then return (self.res==1) end return nil end)()) end end,ball=function(self,n,x,y,r) local k=PB[((n>8) and (n-8) or n)]
if (n>8) then circ(x,y,r,"#f7f3ea")
c.save()
c.beginPath()
c.arc(x,y,r,0,7)
c.clip()
box((x-r),(y-(r*.56)),(r*2),(r*1.12),k)
c.restore() else circ(x,y,r,k) end
if _t(n) then circ(x,y,(r*.46),"#fff")
txt(n,x,(y+.5),(r*.68),"#222","center",true) end
circ((x-(r*.38)),(y-(r*.42)),(r*.2),"#fff",.75) end,down=function(self,X,Y,b) if ((_t(self.run) or _t(self.res)) or ((self.mode=="pc") and (self.t==1))) then do return end end
if (b==2) then self.dr=nil
self.pull=0
do return end end
if _t(self.place) then self.place=false
do return end end
self.dr={[0]=X,Y,n=2} end,up=function(self) if not _t(self.dr) then do return end end
self.dr=nil
local p=self.pull
self.pull=0
if (p>.03) then self.had=((self.grp[self.t]~=nil) and (self:rest(self.t)>0))
self:hit(self.aimA,(120+(p*1400))) end end})
return app("Більярд", 0x236B4E)
