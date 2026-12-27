-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("sudoku")
local _ENV = kit
local cands,solve
local PEER=_from(81,function(_,i) local s=_set()
for k=0,80 do do if ((k~=i) and ((((k%9)==(i%9)) or (_i((k/9))==_i((i/9)))) or ((_i(((k%9)/3))==_i(((i%9)/3))) and (_i((k/27))==_i((i/27)))))) then _add(s,k) end end end
do return _cat(s) end end)
local UNIT={n=0}
for i=0,8 do do _push(UNIT,{[0]="рядку",_from(9,function(_,k) do return ((i*9)+k) end end),n=2})
_push(UNIT,{[0]="стовпчику",_from(9,function(_,k) do return ((k*9)+i) end end),n=2})
_push(UNIT,{[0]="квадраті",_from(9,function(_,k) do return ((((_i((i/3))*27)+((i%3)*3))+(_i((k/3))*9))+(k%3)) end end),n=2}) end end
function cands(b,i) local m=1022
for _,p in _of(PEER[i]) do do m=(m&(~(1<<b[p]))) end end
do return _filter(_from(9,function(_,k) do return (k+1) end end),function(n) do return (m&(1<<n)) end end) end end
function solve(b,lim) local n=0
local go go=function() breath()
local t=(-1) local l=nil
for i=0,80 do do if not _t(b[i]) then local q=cands(b,i)
if (not _t(l) or (_len(q)<_len(l))) then l=q
t=i
if (_len(q)<2) then do break end end end end end end
if (t<0) then do return ((function() n=n+1 return n end)()>=lim) end end
for _,v in _of(_sort(l,function() do return (R()-.5) end end)) do do b[t]=v
if _t(go()) then do return true end end
b[t]=0 end end
do return false end end
go()
do return n end end
game({id="sudoku",name="Судоку",lv=1,help="Клацни клітинку й натисни цифру. Права кнопка або «Нотатки»: маленькі цифри. «Підказка» пояснює, чому саме так.",start=function(self) local b=_zero(81)
solve(b,1)
self.sol=_slice(b)
local n=({[0]=40,32,26,n=3})[self.lv]
local k=81
for _,i in _of(_sort(_cat(_keys({n=81})),function() do return (R()-.5) end end)) do do if (k<=n) then do break end end
local v=b[i]
b[i]=0
if (solve(_slice(b),2)>1) then b[i]=v else k=k-1 end end end
self.fix=_slice(b)
self.b=b
self.note=_from(81,function() do return _set() end end)
self.sel=40
self.t=0
self.bad=0
self.hint=nil
self.res=nil
self.hs=0
self.h={n=0} end,put=function(self,n) local i=self.sel
if ((_t(self.res) or (i<0)) or _t(self.fix[i])) then do return end end
_push(self.h,{[0]=i,self.b[i],_cat(self.note[i]),n=3})
if (_t(self.pen) and _t(n)) then self.b[i]=0
if _in(self.note[i],n) then _del(self.note[i],n) else _add(self.note[i],n) end
do return end end
self.hint=nil
self.b[i]=((self.b[i]==n) and 0 or n)
if _t(self.b[i]) then _wipe(self.note[i])
for _,p in _of(PEER[i]) do do _del(self.note[p],n) end end
if (n~=self.sol[i]) then self.bad=self.bad+1 end end
if _every(self.b,function(v,k) do return (v==self.sol[k]) end end) then self.res=1
if not _t(self.hs) then best((_s("sud").._s(self.lv)),_round(self.t),true) end end end,help_=function(self) for i=0,80 do do if (_t(self.b[i]) and (self.b[i]~=self.sol[i])) then self.sel=i
self.hint={i=i,n=0,u={n=0},s=(_s((_s("Тут помилка: ").._s(self.b[i]))).._s(" сюди не підходить. Зітри її."))}
do return end end end end
self.hs=self.hs+1
for _,_v in _of(UNIT) do local nm=_v[0] local u=_v[1] do for n=1,9 do do if _some(u,function(i) do return (self.b[i]==n) end end) then goto c226 end
local l=_filter(u,function(i) do return (not _t(self.b[i]) and _has(cands(self.b,i),n)) end end)
if (_len(l)==1) then self.sel=l[0]
self.hint={i=l[0],n=n,u=u,s=(_s((_s((_s((_s((_s((_s("У цьому ").._s(nm))).._s(" цифра "))).._s(n))).._s(" може стояти лише тут: решту вільних клітинок закривають інші "))).._s(n))).._s("."))}
do return end end end ::c226:: end end end
for i=0,80 do do if not _t(self.b[i]) then local q=cands(self.b,i)
if (_len(q)==1) then self.sel=i
self.hint={i=i,n=q[0],u=PEER[i],s=(_s((_s("Сюди підходить лише ").._s(q[0]))).._s(": усі інші цифри вже є в рядку, стовпчику або квадраті."))}
do return end end end end end
local t=(-1) local c0=10
for i=0,80 do do if not _t(self.b[i]) then local q=_len(cands(self.b,i))
if (q<c0) then c0=q
t=i end end end end
self.sel=t
self.hint={i=t,n=self.sol[t],u=PEER[t],s=(_s((_s((_s((_s("Простого ходу нема. Тут може бути ").._s(_join(cands(self.b,t)," або ")))).._s(", правильно "))).._s(self.sol[t]))).._s("."))} end,draw=function(self,dt) if not _t(self.res) then self.t=(self.t+dt) end
tabs(16,10,{[0]={[0]=0,"Легко",n=2},{[0]=1,"Звичайно",n=2},{[0]=2,"Важко",n=2},n=3},self.lv,function(k) self.lv=k
self:start() end)
btn((W-116),10,100,30,"Заново",function() do return self:start() end end,{on=true})
local z=58 local x=30 local y=70 local s=self.sel local v=self.b[s]
box((x-8),(y-8),((z*9)+16),((z*9)+16),"#6b4a2e",10)
for i=0,80 do do local X=(x+((i%9)*z)) local Y=(y+(_i((i/9))*z))
local k="#f7efe0"
if _has(PEER[s],i) then k="#ecdcc0" end
if (_t(self.hint) and _has(self.hint.u,i)) then k="#d8e8c8" end
if (_t(v) and (self.b[i]==v)) then k="#f0cf93" end
if (i==s) then k="#f0b868" end
box((X+1),(Y+1),(z-2),(z-2),k,3)
if _t(self.b[i]) then local e=(self.b[i]~=self.sol[i])
txt(self.b[i],(X+(z/2)),((Y+(z/2))+2),32,(_t(e) and "#d02e25" or (_t(self.fix[i]) and "#2f2016" or "#2a6bb0")),"center",not not _t(self.fix[i])) else for _,n in _of(self.note[i]) do do txt(n,((X+13)+(((n-1)%3)*16)),((Y+14)+(_i(((n-1)/3))*16)),13,"#7a6248","center") end end end
hit(X,Y,z,z,function(b) self.sel=i
if (b==2) then self.pen=not _t(self.pen) end end) end end
for i=1,2 do do box(((x+((i*3)*z))-2),y,4,(z*9),"#6b4a2e")
box(x,((y+((i*3)*z))-2),(z*9),4,"#6b4a2e") end end
local S=596
txt(time(self.t),S,88,28,T.text,"left",true)
txt((_s("Помилок: ").._s(self.bad)),(S+110),88,15,T.dim)
local b=best((_s("sud").._s(self.lv)))
txt((_t(b) and (_s("Рекорд ").._s(time(b))) or ""),(S+215),88,15,T.dim)
for n=1,9 do do local k=_len(_filter(_cat(self.b),function(v,i) do return ((v==n) and (self.sol[i]==n)) end end))
btn((S+(((n-1)%3)*84)),(120+(_i(((n-1)/3))*70)),76,62,n,function() do return self:put(n) end end,{z=26,off=(k>8)})
if (k<9) then txt((9-k),((S+(((n-1)%3)*84))+66),((120+(_i(((n-1)/3))*70))+12),12,T.dim,"center") end end end
btn(S,340,120,38,"Нотатки",function() self.pen=not _t(self.pen) end,{on=self.pen})
btn((S+128),340,116,38,"Стерти",function() do return self:put(0) end end)
btn(S,386,120,38,"Назад",function() local q=_pop(self.h)
if _t(q) then self.b[q[0]]=q[1]
self.note[q[0]]=_set(q[2])
self.sel=q[0] end end,{off=not _t(_len(self.h))})
btn((S+128),386,116,38,"Підказка",function() do return self:help_() end end,{on=true})
if _t(self.hint) then box(S,440,320,144,T.field,10)
local Y=wrap(self.hint.s,(S+14),462,292,15,T.text)
if _t(self.hint.n) then btn((S+14),_min((Y+2),546),130,32,(_s("Поставити ").._s(self.hint.n)),function() local p=self.pen
self.pen=false
if (self.b[self.sel]~=self.hint.n) then self:put(self.hint.n) end
self.pen=p end,{on=true}) end end
if _t(self.res) then end_("Готово!",(_s((_s((_s((_s(time(self.t)).._s(", помилок "))).._s(self.bad))).._s(", підказок "))).._s(self.hs)),function() do return self:start() end end,"Ще одне",true) end end,key=function(self,k) for n=0,9 do do if ((k==(_s("Digit").._s(n))) or (k==(_s("Numpad").._s(n)))) then self:put(n) end end end
if ((k=="Backspace") or (k=="Delete")) then self:put(0) end
if (k=="KeyN") then self.pen=not _t(self.pen) end
local x=(self.sel%9) local y=_i((self.sel/9))
if ((k=="ArrowLeft") and _t(x)) then self.sel=self.sel-1 end
if ((k=="ArrowRight") and (x<8)) then self.sel=self.sel+1 end
if ((k=="ArrowUp") and _t(y)) then self.sel=(self.sel-9) end
if ((k=="ArrowDown") and (y<8)) then self.sel=(self.sel+9) end end})
return app("Судоку", 0xC79A63)
