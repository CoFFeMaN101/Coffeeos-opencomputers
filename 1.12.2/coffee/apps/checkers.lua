-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("checkers")
local _ENV = kit
local vsBar,boardFrame,netSay
function vsBar(g) local m={[0]={[0]="pc","Комп'ютер",n=2},{[0]="two","Удвох",n=2},n=2}
if (_t(net) and _t(g.online)) then _push(m,{[0]="net","З другом",n=2}) end
local x=tabs(16,10,m,g.mode,function(k) g.mode=k
g:start() end)
if (g.mode=="pc") then tabs((x+14),10,{[0]={[0]=0,"Легко",n=2},{[0]=1,"Звичайно",n=2},{[0]=2,"Важко",n=2},n=3},g.lv,function(k) g.lv=k
g:start() end) end
btn((W-116),10,100,30,"Заново",function() do return g:start() end end,{on=true}) end
function boardFrame(x,y,z) box((x-12),(y-12),((z*8)+24),((z*8)+24),"#4a3426",12)
for i=0,63 do do box((x+((i%8)*z)),(y+((i>>3)*z)),z,z,(_t((((i%8)+(i>>3))%2)) and "#9c6b45" or "#ead7b7")) end end end
function netSay(t) if not _t(net.on) then do return "Чекаю на друга…" end else if (net.first==(t>0)) then do return "Твій хід" end else do return (_s("Ходить ").._s(net.who)) end end end end
local chk={fresh=function(self) local b=_zero(64)
for i=0,63 do do if _t((((i%8)+(i>>3))%2)) then b[i]=((i<24) and (-1) or ((i>39) and 1 or 0)) end end end
do return b end end,caps=function(self,b,i,v,taken,path,out) local t=((v>0) and 1 or (-1)) local x=(i%8) local y=(i>>3)
local any=false
for _,dx in _of({[0]=(-1),1,n=2}) do do for _,dy in _of({[0]=(-1),1,n=2}) do do local k=1 local n=((_abs(v)==2) and 8 or 1) local X local Y
do while (k<=n) do do X=(x+(dx*k))
Y=(y+(dy*k))
if (((((X<0) or (Y<0)) or (X>7)) or (Y>7)) or _t(b[((Y*8)+X)])) then do break end end end k=k+1 end end
if ((((((k>n) and (n>1)) or (X<0)) or (Y<0)) or (X>7)) or (Y>7)) then goto c27 end
if (n==1) then X=(x+dx)
Y=(y+dy)
if ((((X<0) or (Y<0)) or (X>7)) or (Y>7)) then goto c27 end end
local e=((Y*8)+X)
if (((b[e]*t)>=0) or _has(taken,e)) then goto c27 end
local lands={n=0}
do local j=1 while (j<=((n==1) and 1 or 8)) do do local a=(X+(dx*j)) local d=(Y+(dy*j))
if (((((a<0) or (d<0)) or (a>7)) or (d>7)) or _t(b[((d*8)+a)])) then do break end end
_push(lands,((d*8)+a)) end j=j+1 end end
if not _t(_len(lands)) then goto c27 end
any=true
local res={n=0}
for _,q in _of(lands) do do local nv=(((_abs(v)==1) and (function() if (t>0) then return (q<8) else return (q>55) end end)()) and (2*t) or v) local o={n=0}
self:caps(b,q,nv,_cat(taken,{[0]=e,n=1}),_cat(path,{[0]=q,n=1}),o)
_push(res,{[0]=q,nv,o,n=3}) end end
local more=_some(res,function(r) do return _some(r[2],function(m) do return (_len(m.path)>(_len(path)+1)) end end) end end)
for _,r in _of(res) do do for _,m in _of(r[2]) do do if (not _t(more) or (_len(m.path)>(_len(path)+1))) then _push(out,m) end end end end end end ::c27:: end end end
if (not _t(any) and _t(_len(taken))) then _push(out,{path=path,taken=taken,v=v}) end end,moves=function(self,b,t) local out={n=0}
for i=0,63 do do if ((b[i]*t)>0) then local v=b[i] local o={n=0}
b[i]=0
self:caps(b,i,v,{n=0},{n=0},o)
b[i]=v
for _,m in _of(o) do do m.from=i
_push(out,m) end end end end end
if _t(_len(out)) then do return out end end
for i=0,63 do do if ((b[i]*t)>0) then for _,dx in _of({[0]=(-1),1,n=2}) do do for _,dy in _of({[0]=(-1),1,n=2}) do do if ((_abs(b[i])==1) and (dy~=(-t))) then goto c37 end
do local k=1 while (k<=((_abs(b[i])==2) and 7 or 1)) do do local X=((i%8)+(dx*k)) local Y=((i>>3)+(dy*k))
if (((((X<0) or (Y<0)) or (X>7)) or (Y>7)) or _t(b[((Y*8)+X)])) then do break end end
local q=((Y*8)+X)
_push(out,{from=i,path={[0]=q,n=1},taken={n=0},v=(((_abs(b[i])==1) and (function() if (t>0) then return (q<8) else return (q>55) end end)()) and (2*t) or b[i])}) end k=k+1 end end end ::c37:: end end end end end end
do return out end end,make=function(self,b,m) local n=_slice(b)
n[m.from]=0
for _,e in _of(m.taken) do do n[e]=0 end end
n[m.path[(_len(m.path)-1)]]=m.v
do return n end end,score=function(self,b,t) local v=0
for i=0,63 do do if _t(b[i]) then local s=((b[i]>0) and 1 or (-1)) local r=((s>0) and (7-(i>>3)) or (i>>3))
v=(v+(s*((_abs(b[i])==2) and 320 or (((100+(r*4))+((r==0) and 8 or 0))+((((i%8)>1) and ((i%8)<6)) and 3 or 0))))) end end end
do return (v*t) end end,search=function(self,b,t,d,a,z) breath()
local l=self:moves(b,t)
if not _t(_len(l)) then do return ((-9000)-d) end end
if (((d<=0) and not _t(_len(l[0].taken))) or (d<(-6))) then do return self:score(b,t) end end
for _,m in _of(l) do do local v=(-self:search(self:make(b,m),(-t),(d-1),(-z),(-a)))
if (v>=z) then do return z end end
if (v>a) then a=v end end end
do return a end end,think=function(self,b,t,lv) local r=nil local top=(-1e9)
for _,m in _of(self:moves(b,t)) do do local v=((-self:search(self:make(b,m),(-t),({[0]=1,3,6,n=3})[lv],(-1e9),1e9))+(R()*({[0]=60,8,3,n=3})[lv]))
if (v>top) then top=v
r=m end end end
do return r end end}
game({id="checkers",name="Шашки",mode="pc",lv=1,help="Бити треба обов'язково, бити можна й назад, дамка ходить на будь-яку відстань.",online=true,start=function(self) if _t(net) then if (self.mode=="net") then net.seek("") else net.stop() end end
self.b=chk:fresh()
self.t=1
self.l=chk:moves(self.b,1)
self.sel=(-1)
self.done={n=0}
self.res=nil
self.wait=0
self.lastM=nil
self.q=0
self.a=nil
self.ask=""
self.say="" end,duel=function(self) do return (_every(self.b,function(v) do return (not _t(v) or (_abs(v)==2)) end end) and (_len(_filter(self.b,function(v) do return v end end))==2)) end end,offer=function(self) if (self.mode=="net") then if (self.ask=="in") then self:agree() else self.ask="out"
self.say="Чекаємо на відповідь друга"
net.send("draw") end else if (self.mode=="two") then self:agree() else if ((_len(_filter(self.b,function(v) do return v end end))<=8) and (chk:score(self.b,(-1))<60)) then self:agree() else self.say="Комп'ютер хоче грати далі" end end end end,agree=function(self) if (self.mode=="net") then net.send("draw+") end
self.res="Нічия"
self.why="За згодою" end,play=function(self,m) self.ask=""
self.say=""
self.q=((_t(_len(m.taken)) or (_abs(self.b[m.from])==1)) and 0 or (self.q+1))
self.a={m=m,v=self.b[m.from],t=0,b=self.b}
self.b=chk:make(self.b,m)
self.t=(-self.t)
self.sel=(-1)
self.done={n=0}
self.lastM=m
self.l=chk:moves(self.b,self.t)
self.wait=(.5+(_len(m.path)*.25))
if not _t(_len(self.l)) then self.res=((self.t>0) and "Чорні" or "Білі") else if ((self.q>29) or ((self.q>9) and _t(self:duel()))) then self.res="Нічия"
self.why=((self.q>29) and "30 ходів дамками без взяття" or "Дамка на дамку, ніхто не виграє") end end end,draw=function(self,dt) vsBar(self)
local z=66 local x=30 local y=68
boardFrame(x,y,z)
local bl=self:black() local at at=function(i) if _t(bl) then do return {[0]=((x+((7-(i%8))*z))+(z/2)),((y+((7-(i>>3))*z))+(z/2)),n=2} end else do return {[0]=((x+((i%8)*z))+(z/2)),((y+((i>>3)*z))+(z/2)),n=2} end end end local sq sq=function(i,k,a) local p=at(i)
box((p[0]-(z/2)),(p[1]-(z/2)),z,z,k,0,a) end
local man man=function(v,X,Y) local w=(v>0)
circ(X,(Y+4),25,"#000",.35)
circ(X,Y,25,(_t(w) and "#f3e6d0" or "#2c2320"))
hoop(X,Y,18,(_t(w) and "#cdb58f" or "#574740"),3)
if (_abs(v)==2) then local k=T.gold
poly({[0]={[0]=(X-11),(Y+8),n=2},{[0]=(X-13),(Y-7),n=2},{[0]=(X-5),Y,n=2},{[0]=X,(Y-10),n=2},{[0]=(X+5),Y,n=2},{[0]=(X+13),(Y-7),n=2},{[0]=(X+11),(Y+8),n=2},n=7},k) end end
if _t(self.lastM) then for _,q in _of(_cat({[0]=self.lastM.from,n=1},self.lastM.path)) do do sq(q,T.gold,.3) end end end
local bot=((self.mode=="pc") and (self.t<0))
if (((not _t(bot) and not _t(self.res)) and (self.sel<0)) and not _t(self.a)) then for _,f in _of(_set(_map(self.l,function(m) do return m.from end end))) do do if _t(_len(self.l[0].taken)) then local p=at(f)
ring((p[0]-(z/2)),(p[1]-(z/2)),z,z,T.green,4,4) end end end end
if (self.sel>=0) then sq(self.sel,T.green,.5) end
local show=self.b
if _t(self.a) then self.a.t=(self.a.t+(dt*4))
if (self.a.t>=_len(self.a.m.path)) then self.a=nil end end
for i=0,63 do do local v=self.b[i]
if _t(self.a) then if (self.a.m.path[(_len(self.a.m.path)-1)]==i) then v=0 end
local e=_index(self.a.m.taken,i)
if (e>=(self.a.t-.5)) then v=self.a.b[i] end end
if _t(v) then man(_u(_cat({[0]=v,n=1},at(i)))) end end end
if _t(self.a) then local p=_cat({[0]=self.a.m.from,n=1},self.a.m.path) local k=_floor(self.a.t) local f=(self.a.t-k) local A=at(p[k]) local B=at(p[(k+1)])
man(self.a.v,(A[0]+((B[0]-A[0])*f)),((A[1]+((B[1]-A[1])*f))-(_sin((f*3.14))*8))) end
if (self.sel>=0) then for _,q in _of(self:next()) do do circ(_u(_cat(at(q),{[0]=10,T.green,.85,n=3}))) end end end
for _,q in _of(self.done) do do circ(_u(_cat(at(q),{[0]=7,T.gold,n=2}))) end end
local X=596 local n n=function(s) do return _len(_filter(_cat(self.b),function(v) do return ((v*s)>0) end end)) end end
txt((_t(self.res) and "Партію закінчено" or (function() if (self.mode=="net") then return netSay(self.t) end return (_t(bot) and "Думає комп'ютер…" or ((self.t>0) and "Хід білих" or "Хід чорних")) end)()),X,82,22,T.text,"left",true)
man(1,(X+26),142)
txt((_s(n(1)).._s(" на дошці")),(X+66),142,17)
man((-1),(X+26),206)
txt((_s(n((-1))).._s(" на дошці")),(X+66),206,17)
if ((not _t(self.res) and not _t(bot)) and _t(_len(self.l[0].taken))) then txt("Треба бити",X,262,17,T.green,"left",true) end
if (not _t(self.res) and ((self.mode~="net") or _t(net.on))) then btn(X,300,((self.ask=="in") and 210 or 230),38,((self.ask=="in") and "Погодитись на нічию" or "Запропонувати нічию"),function() do return self:offer() end end,{off=(function() local q_=_or(bot,not not _t(self.a)) if not _t(q_) then return (self.ask=="out") end return q_ end)(),on=(self.ask=="in")})
txt(self.say,X,360,15,T.dim) end
if ((_t(bot) and not _t(self.res)) and not _t(self.a)) then self.wait=(self.wait-dt)
if (self.wait<=0) then job(self,function() do return chk:think(self.b,(-1),self.lv) end end,function(m) do return self:play(m) end end) end end
if (_t(self.res) and not _t(self.a)) then end_((function() if ((self.res=="Нічия") or (self.res=="Друг вийшов")) then return self.res end return (_s("Перемогли ").._s(((self.res=="Білі") and "білі" or "чорні"))) end)(),(function() if (self.res=="Нічия") then return self.why end return (_s("Залишилось шашок: ").._s((n(1)+n((-1))))) end)(),function() do return self:start() end end,"Ще партію",(function() if (self.mode=="pc") then return (self.res=="Білі") end return nil end)()) end end,black=function(self) do return (function() local q_=((self.mode=="net") and net.on) if _t(q_) then return not _t(net.first) end return q_ end)() end end,got=function(self,t) if (t=="on") then do return end end
if (t=="bye") then if not _t(self.res) then self.res="Друг вийшов" end else if (t=="draw") then self.ask="in"
self.say="Друг пропонує нічию" else if (t=="draw+") then self.res="Нічия"
self.why="За згодою" else self:play(self.l[_n(t)]) end end end end,cand=function(self) do return _filter(self.l,function(m) do return ((m.from==self.sel) and _every(self.done,function(q,i) do return (m.path[i]==q) end end)) end end) end end,next=function(self) do return _cat(_set(_map(self:cand(),function(m) do return m.path[_len(self.done)] end end))) end end,down=function(self,X,Y) if (((_t(self.res) or _t(self.a)) or ((self.mode=="pc") and (self.t<0))) or ((self.mode=="net") and (not _t(net.on) or (net.first~=(self.t>0))))) then do return end end
local f=_floor(((X-30)/66)) local r=_floor(((Y-68)/66))
if ((((f<0) or (r<0)) or (f>7)) or (r>7)) then do return end end
if _t(self:black()) then f=(7-f)
r=(7-r) end
local q=((r*8)+f)
if ((self.sel>=0) and _has(self:next(),q)) then _push(self.done,q)
local l=_filter(self:cand(),function(m) do return (_len(m.path)==_len(self.done)) end end)
if _t(_len(l)) then if (self.mode=="net") then net.send(_index(self.l,l[0])) end
self:play(l[0]) end
do return end end
if _t(_len(self.done)) then do return end end
if _some(self.l,function(m) do return (m.from==q) end end) then self.sel=q else self.sel=(-1) end end})
return app("Шашки", 0xA83E30)
