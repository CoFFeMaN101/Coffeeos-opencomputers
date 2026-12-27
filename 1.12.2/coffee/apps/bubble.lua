-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("bubble")
local _ENV = kit
local BC={[0]="#e5534b","#f0c04c","#4fb477","#5b9be0","#9b6fd8","#e8893c",n=6}
game({id="bubble",name="Кульки",help="Цілься мишкою, клік стріляє, кулька відбивається від стін. Три однакові зникають. Права кнопка міняє кульку.",start=function(self) self.lv=1
self.score=0
self:level() end,level=function(self) self.g={n=0}
self.off=0
self.n=_min(6,(3+_ceil((self.lv/2))))
do local j=0 while (j<_min(9,(4+self.lv))) do do _push(self.g,self:row(j)) end j=j+1 end end
self.cur=ri(0,(self.n-1))
self.nx=ri(0,(self.n-1))
self.b=nil
self.res=nil
self.miss=0
self.dr=0 end,row=function(self) local k=ri(0,(self.n-1))
do return _from(16,function() if (R()<.55) then k=ri(0,(self.n-1)) end
do return k end end) end end,odd=function(self,j) do return ((j+self.off)%2) end end,w=function(self,j) if _t(self:odd(j)) then do return 15 end else do return 16 end end end,at=function(self,i,j) do return {[0]=(((190+17.5)+(i*35))+(_t(self:odd(j)) and 17.5 or 0)),((66+17.5)+(j*30.5)),n=2} end end,near=function(self,i,j) local o=(_t(self:odd(j)) and 1 or 0)
do return _filter({[0]={[0]=(i-1),j,n=2},{[0]=(i+1),j,n=2},{[0]=((i-1)+o),(j-1),n=2},{[0]=(i+o),(j-1),n=2},{[0]=((i-1)+o),(j+1),n=2},{[0]=(i+o),(j+1),n=2},n=6},function(_p0) local a=_p0[0] local b=_p0[1] do return (function() local q_=(function() local q_=(function() local q_=((b>=0) and self.g[b]) if _t(q_) then return (a>=0) end return q_ end)() if _t(q_) then return (a<self:w(b)) end return q_ end)() if _t(q_) then return (self.g[b][a]~=nil) end return q_ end)() end end) end end,left=function(self) local s=_set()
_each(self.g,function(r,j) do return _each(r,function(k,i) if ((k~=nil) and (i<self:w(j))) then _add(s,k) end end) end end)
do return _cat(s) end end,draw=function(self,dt) txt((_s("Рівень ").._s(self.lv)),16,25,17,T.text,"left",true)
txt((_s("Рахунок ").._s(self.score)),110,25,17)
txt((_s("Рекорд ").._s(_or(best("bubble"),0))),280,25,15,T.dim)
btn((W-116),10,100,30,"Заново",function() do return self:start() end end,{on=true})
local g=c.createLinearGradient(0,56,0,H)
g.addColorStop(0,"#27466b")
g.addColorStop(1,"#1d2b46")
c.fillStyle=g
c.fillRect(190,56,560,(H-56))
box(0,56,190,(H-56),T.field)
box(750,56,190,(H-56),T.field)
self.dr=(self.dr*(1-_min(1,(dt*9))))
line(190,505,750,505,T.red,2,.35)
local ball ball=function(x,y,k,a) if a==nil then a=1 end circ(x,y,17,BC[k],a)
circ((x-5),(y-6),5.5,"#fff",(.45*a))
hoop(x,y,16,"#000",2,(.14*a)) end
_each(self.g,function(r,j) do return _each(r,function(k,i) if ((k~=nil) and (i<self:w(j))) then local p=self:at(i,j)
ball(p[0],(p[1]+self.dr),k) end end) end end)
local ox=470 local oy=570
local a=cl(_atan((my-oy),(mx-ox)),(-3.02),(-.12))
if (my>oy) then a=((mx<ox) and (-3.02) or (-.12)) end
self.a=a
if (not _t(self.b) and not _t(self.res)) then local x=ox local y=oy local u=_cos(a) local w=_sin(a)
for s=0,119 do do x=(x+(u*9))
y=(y+(w*9))
if (x<207.5) then x=(415-x)
u=(-u) end
if (x>732.5) then x=(1465-x)
u=(-u) end
if ((y<83) or _t(self:touch(x,y))) then do break end end
if (((s%2)==0) and (s>2)) then circ(x,y,2.7,"#fff",.5) end end end end
box((ox-34),(oy+16),68,34,"#4a3a2c",12)
line(ox,oy,(ox+(_cos(a)*36)),(oy+(_sin(a)*36)),"#cc8340",9)
if not _t(self.b) then ball(ox,oy,self.cur) end
ball((ox-84),(oy+16),self.nx)
txt("далі",(ox-84),(oy+42),12.5,T.dim,"center")
for i=0,4 do do circ(((ox+70)+(i*18)),(oy+20),5,(function() if (i<(5-self.miss)) then return T.gold end return T.line end)()) end end
if (_t(self.b) and not _t(self.res)) then do local s=0 while ((s<6) and _t(self.b)) do do local b=self.b
b.x=(b.x+((b.u*dt)*150))
b.y=(b.y+((b.w*dt)*150))
if (b.x<207.5) then b.x=(415-b.x)
b.u=(-b.u) end
if (b.x>732.5) then b.x=(1465-b.x)
b.u=(-b.u) end
if ((b.y<83) or _t(self:touch(b.x,b.y))) then self:stick() end end s=s+1 end end
if _t(self.b) then ball(self.b.x,self.b.y,self.b.k) end end
self.fall=_filter((function() local q_=self.fall if not _t(q_) then return {n=0} end return q_ end)(),function(f) do return (f.y<(H+20)) end end)
for _,f in _of(self.fall) do do f.w=(f.w+(900*dt))
f.x=(f.x+(f.u*dt))
f.y=(f.y+(f.w*dt))
ball(f.x,f.y,f.k,.9) end end
sparks(dt)
if _t(self.res) then end_(((self.res==1) and "Поле чисте!" or "Кульки дійшли донизу"),(_s("Рахунок ").._s(self.score)),function() if (self.res==1) then self.lv=self.lv+1
self:level() else self:start() end end,((self.res==1) and "Далі" or "Ще раз"),(self.res==1)) end end,touch=function(self,x,y) do return _some(self.g,function(r,j) do return _some(r,function(k,i) if ((k==nil) or (i>=self:w(j))) then do return false end end
local p=self:at(i,j)
do return (hyp((p[0]-x),(p[1]-y))<30) end end) end end) end end,stick=function(self) local b=self.b
self.b=nil
local t=nil local d=1e9
do local j=0 while (j<=_len(self.g)) do do do local i=0 while (i<self:w(j)) do do if (_t(self.g[j]) and (self.g[j][i]~=nil)) then goto c206 end
local p=self:at(i,j) local q=hyp((p[0]-b.x),(p[1]-b.y))
if ((q<d) and ((j==0) or _t(_len(self:near(i,j))))) then d=q
t={[0]=i,j,n=2} end end ::c206:: i=i+1 end end end j=j+1 end end
if not _t(self.g[t[1]]) then _push(self.g,_fill({n=16},nil)) end
self.g[t[1]][t[0]]=b.k
local seen=_set({[0]=_join(t),n=1}) local q={[0]=t,n=1}
while _t(_len(q)) do do local _d208=_pop(q) local i=_d208[0] local j=_d208[1]
for _,n in _of(self:near(i,j)) do do if ((self.g[n[1]][n[0]]==b.k) and not _in(seen,_join(n))) then _add(seen,_join(n))
_push(q,n) end end end end end
if (_size(seen)>2) then for _,s in _of(seen) do do local _d211=_map(_split(s,","),Number) local i=_d211[0] local j=_d211[1] local p=self:at(i,j)
self.g[j][i]=nil
boom(p[0],p[1],9,{[0]=BC[b.k],"#fff",n=2},130,0,.45) end end
local ok=_set() local z={n=0}
if _t(self.g[0]) then do local i=0 while (i<self:w(0)) do do if (self.g[0][i]~=nil) then _add(ok,(_s(i).._s(",0")))
_push(z,{[0]=i,0,n=2}) end end i=i+1 end end end
while _t(_len(z)) do do local _d214=_pop(z) local i=_d214[0] local j=_d214[1]
for _,n in _of(self:near(i,j)) do do if not _in(ok,_join(n)) then _add(ok,_join(n))
_push(z,n) end end end end end
local f=0
_each(self.g,function(r,j) do return _each(r,function(k,i) if (((k~=nil) and (i<self:w(j))) and not _in(ok,(_s((_s(i).._s(","))).._s(j)))) then local p=self:at(i,j)
_push(self.fall,{x=p[0],y=p[1],u=((R()-.5)*160),w=((-R())*120),k=k})
r[i]=nil
f=f+1 end end) end end)
self.score=(self.score+(((_size(seen)*10)+(f*20))*self.lv)) else if ((function() self.miss=self.miss+1 return self.miss end)()>4) then self.miss=0
_unshift(self.g,self:row())
self.off=(1-self.off)
self.dr=(-30) end end
while (_t(_len(self.g)) and _every(self.g[(_len(self.g)-1)],function(k,i) do return ((k==nil) or (i>=self:w((_len(self.g)-1)))) end end)) do do _pop(self.g) end end
local l=self:left()
if not _t(_len(l)) then self.res=1
self.score=(self.score+(200*self.lv)) else if (_len(self.g)>13) then self.res=2 end end
best("bubble",self.score)
if _t(_len(l)) then if not _has(l,self.cur) then self.cur=pick(l) end
if not _has(l,self.nx) then self.nx=pick(l) end end end,down=function(self,X,Y,b) if ((_t(self.res) or _t(self.b)) or (Y<56)) then do return end end
if (b==2) then self.cur,self.nx=self.nx,self.cur 
do return end end
self.b={x=470,y=570,u=_cos(self.a),w=_sin(self.a),k=self.cur}
self.cur=self.nx
self.nx=pick(self:left()) end})
return app("Кульки", 0x4A86A8)
