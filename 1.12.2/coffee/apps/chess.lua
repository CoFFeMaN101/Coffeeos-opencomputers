-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("chess")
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
local CP={p={[0]="............","............",".....oo.....","....oaao....","....oaao....",".....oo.....","....oaao....","....oaao....","...oaaaao...","..oaaaaaao..","..oooooooo..","............",n=12},r={[0]="............","..oo.oo.oo..","..oaoaaoao..","..oaaaaaao..","...oaaaao...","...oaaaao...","...oaaaao...","...oaaaao...","..oaaaaaao..",".oaaaaaaaao.",".oooooooooo.","............",n=12},n={[0]="............","....oo.o....","...oaaoao...","..oaaaaaao..",".oaoaaaaao..",".oaaaaaaaao.","..oo.oaaaao.","....oaaaaao.","...oaaaaaao.","..oaaaaaaao.","..ooooooooo.","............",n=12},b={[0]="............",".....oo.....","....oaao....","...oaaoao...","...oaoaao...","...oaaaao...","....oaao....","....oaao....","...oaaaao...","..oaaaaaao..","..oooooooo..","............",n=12},q={[0]="............",".o..oo..o.o.",".ao.oa.oa.o.",".oaooaaoaao.","..oaaaaaao..","..oaaaaaao..","...oaaaao...","...oaaaao...","..oaaaaaao..",".oaaaaaaaao.",".oooooooooo.","............",n=12},k={[0]=".....oo.....","....oaao....",".....oo.....","..ooaaaaoo..",".oaaoaaoaao.",".oaaaaaaaao.","..oaaaaaao..","...oaaaao...","..oaaaaaao..",".oaaaaaaaao.",".oooooooooo.","............",n=12}}
CP.q={[0]="............",".o..oo..oo..","oao.oao.oao.",".oaooaaooao.",".oaaaaaaaao.","..oaaaaaao..","..oaaaaaao..","...oaaaao...","..oaaaaaao..",".oaaaaaaaao.",".oooooooooo.","............",n=12}
local CC={[0]=nil,"p","n","b","r","q","k",n=7} local VAL={[0]=0,100,320,330,500,900,20000,n=7}
local CO={[2]={[0]=(-33),(-31),(-18),(-14),14,18,31,33,n=8},[3]={[0]=(-17),(-15),15,17,n=4},[4]={[0]=(-16),(-1),1,16,n=4},[5]={[0]=(-17),(-15),15,17,(-16),(-1),1,16,n=8},[6]={[0]=(-17),(-15),15,17,(-16),(-1),1,16,n=8}}
local chess={fresh=function(self) local b=_zero(128) local o={[0]=4,2,3,5,6,3,2,4,n=8}
for i=0,7 do do b[i]=(-o[i])
b[(16+i)]=(-1)
b[(96+i)]=1
b[(112+i)]=o[i] end end
do return {b=b,t=1,cs=15,ep=(-1)} end end,att=function(self,b,s,by) for _,d in _of(CO[2]) do do local q=(s+d)
if (not _t((q&0x88)) and (b[q]==(2*by))) then do return true end end end end
for _,d in _of(CO[6]) do do local q=(s+d)
if (not _t((q&0x88)) and (b[q]==(6*by))) then do return true end end end end
local p=(s+((by>0) and 16 or (-16)))
if ((not _t(((p-1)&0x88)) and (b[(p-1)]==by)) or (not _t(((p+1)&0x88)) and (b[(p+1)]==by))) then do return true end end
for i=0,7 do do local d=CO[5][i]
do local q=(s+d) while not _t((q&0x88)) do do local v=(b[q]*by)
if _t(b[q]) then if ((v==5) or (v==((i<4) and 3 or 4))) then do return true end end
do break end end end q=(q+d) end end end end
do return false end end,king=function(self,b,t) for i=0,119 do do if (not _t((i&0x88)) and (b[i]==(6*t))) then do return i end end end end
do return (-1) end end,pseudo=function(self,s,cap) local l={n=0} local b=s.b local t=s.t
for i=0,119 do do if _t((i&0x88)) then goto c8 end
local v=(b[i]*t)
if (v<=0) then goto c8 end
if (v==1) then local d=((-16)*t) local q=(i+d) local last=((t>0) and 0 or 7)
if ((not _t((q&0x88)) and not _t(b[q])) and (not _t(cap) or ((q>>4)==last))) then _push(l,{[0]=i,q,n=2})
if ((not _t(cap) and ((i>>4)==((t>0) and 6 or 1))) and not _t(b[(q+d)])) then _push(l,{[0]=i,(q+d),1,n=3}) end end
for _,e in _of({[0]=(-1),1,n=2}) do do local k=(q+e)
if (not _t((k&0x88)) and (((b[k]*t)<0) or (k==s.ep))) then _push(l,{[0]=i,k,((k==s.ep) and 2 or 0),n=3}) end end end else for _,d in _of(CO[v]) do do do local q=(i+d) while not _t((q&0x88)) do do if ((b[q]*t)>0) then do break end end
if (_t(b[q]) or not _t(cap)) then _push(l,{[0]=i,q,n=2}) end
if ((_t(b[q]) or (v==2)) or (v==6)) then do break end end end q=(q+d) end end end end end
if ((((v==6) and not _t(cap)) and _t((s.cs&((t>0) and 3 or 12)))) and not _t(self:att(b,i,(-t)))) then if (((_t((s.cs&((t>0) and 1 or 4))) and not _t(b[(i+1)])) and not _t(b[(i+2)])) and not _t(self:att(b,(i+1),(-t)))) then _push(l,{[0]=i,(i+2),3,n=3}) end
if ((((_t((s.cs&((t>0) and 2 or 8))) and not _t(b[(i-1)])) and not _t(b[(i-2)])) and not _t(b[(i-3)])) and not _t(self:att(b,(i-1),(-t)))) then _push(l,{[0]=i,(i-2),3,n=3}) end end end ::c8:: end
do return l end end,make=function(self,s,m) local b=_slice(s.b) local t=s.t
local cs=s.cs
b[m[1]]=b[m[0]]
b[m[0]]=0
if (m[2]==2) then b[(m[1]+(16*t))]=0 end
if (m[2]==3) then local r=(m[1]>m[0])
b[(_t(r) and (m[0]+1) or (m[0]-1))]=(4*t)
b[(_t(r) and (m[0]+3) or (m[0]-4))]=0 end
if ((b[m[1]]==t) and (((m[1]>>4)==0) or ((m[1]>>4)==7))) then b[m[1]]=(5*t) end
for _,q in _of(_slice(m,0,2)) do do if (q==116) then cs=(cs&(~3)) end
if (q==119) then cs=(cs&(~1)) end
if (q==112) then cs=(cs&(~2)) end
if (q==4) then cs=(cs&(~12)) end
if (q==7) then cs=(cs&(~4)) end
if (q==0) then cs=(cs&(~8)) end end end
do return {b=b,t=(-t),cs=cs,ep=((m[2]==1) and (m[0]-(16*t)) or (-1))} end end,ok=function(self,s) if _t(self:att(s.b,self:king(s.b,(-s.t)),s.t)) then do return false end else do return true end end end,legal=function(self,s) do return _filter(self:pseudo(s),function(m) do return self:ok(self:make(s,m)) end end) end end,score=function(self,s) local v=0
for i=0,119 do do if _t((i&0x88)) then goto c13 end
local p=s.b[i]
if not _t(p) then goto c13 end
local a=_abs(p) local t=((p>0) and 1 or (-1)) local r=((t>0) and (7-(i>>4)) or (i>>4)) local f=(i&7) local mid=(3.5-_max(_abs((f-3.5)),_abs(((i>>4)-3.5))))
v=(v+(t*(VAL[a]+((a==1) and (((r*r)*1.6)+(((f>2) and (f<5)) and (r*5) or 0)) or ((a==2) and ((mid*14)-20) or ((a==3) and ((mid*8)+(_t(r) and 6 or 0)) or ((a==4) and ((r==6) and 22 or 0) or ((a==5) and (mid*3) or ((r==0) and (((f==6) or (f==2)) and 35 or 0) or ((-r)*14)))))))))) end ::c13:: end
do return (v*s.t) end end,search=function(self,s,d,a,b) if (d<=0) then local v=self:score(s)
if ((v>=b) or (d<(-4))) then do return v end end
if (v>a) then a=v end end
breath()
if _t(late()) then do return 0 end end
local l=self:pseudo(s,(d<=0))
self.n=self.n+1
for _,m in _of(l) do do m.v=(_t(s.b[m[1]]) and ((VAL[_abs(s.b[m[1]])]*10)-VAL[_abs(s.b[m[0]])]) or 0) end end
_sort(l,function(x,y) do return (y.v-x.v) end end)
local any=false
for _,m in _of(l) do do local q=self:make(s,m)
if not _t(self:ok(q)) then goto c15 end
any=true
local v=(-self:search(q,(d-1),(-b),(-a)))
if (v>=b) then do return b end end
if (v>a) then a=v end end ::c15:: end
if (not _t(any) and (d>0)) then if _t(self:att(s.b,self:king(s.b,s.t),(-s.t))) then do return ((-90000)-(d*100)) end else do return 0 end end end
do return a end end,think=function(self,s,lv) local l=self:legal(s)
local good=nil
self.n=0
for _,m in _of(l) do do if _t(s.b[m[1]]) then m.v=VAL[_abs(s.b[m[1]])] else m.v=0 end end end
for d=_min(1,lv),lv do do _sort(l,function(a,b) do return (b.v-a.v) end end)
local r=nil local top=(-1e9)
for _,m in _of(l) do do local v=((-self:search(self:make(s,m),d,(-1e9),((-top)+30)))+(R()*((lv==0) and 130 or 8)))
if _t(late()) then do break end end
m.v=v
if (v>top) then top=v
r=m end end end
if (_t(r) and (not _t(late()) or not _t(good))) then good=r end
if _t(late()) then do break end end end end
do return (function() local q_=good if not _t(q_) then return l[0] end return q_ end)() end end}
game({id="chess",name="Шахи",mode="pc",lv=1,help="Клацни фігуру, потім клітинку. Є рокіровка, взяття на проході, пішак стає ферзем.",online=true,start=function(self) if _t(net) then if (self.mode=="net") then net.seek("") else net.stop() end end
self.s=chess:fresh()
self.l=chess:legal(self.s)
self.sel=(-1)
self.lastM=nil
self.h={n=0}
self.took={n=0}
self.res=nil
self.wait=0
self.a=nil end,play=function(self,m) local s=self.s local v=(function() local q_=s.b[m[1]] if not _t(q_) then return ((m[2]==2) and (-s.t) or 0) end return q_ end)()
if _t(v) then _push(self.took,v) end
_push(self.h,{[0]=s,self.lastM,(_len(self.took)-(_t(v) and 1 or 0)),n=3})
self.a={m=m,p=s.b[m[0]],t=0}
self.s=chess:make(s,m)
self.lastM=m
self.sel=(-1)
self.l=chess:legal(self.s)
self.wait=.45
if not _t(_len(self.l)) then self.res=(_t(chess:att(self.s.b,chess:king(self.s.b,self.s.t),(-self.s.t))) and ((self.s.t>0) and "Чорні" or "Білі") or "Пат") else if not _some(_cat(self.s.b),function(v,i) do return (function() local q_=(not _t((i&0x88)) and v) if _t(q_) then return (_abs(v)~=6) end return q_ end)() end end) then self.res="Нічия" end end end,undo=function(self) do local i=0 while ((i<((self.mode=="pc") and 2 or 1)) and _t(_len(self.h))) do do local q=_pop(self.h)
self.s=q[0]
self.lastM=q[1]
_cut(self.took,q[2]) end i=i+1 end end
self.res=nil
self.sel=(-1)
self.a=nil
self.l=chess:legal(self.s) end,draw=function(self,dt) vsBar(self)
local z=66 local x=30 local y=68 local s=self.s
boardFrame(x,y,z)
local bl=self:black() local px px=function(i) if _t(bl) then do return {[0]=(x+((7-(i&7))*z)),(y+((7-(i>>4))*z)),n=2} end else do return {[0]=(x+((i&7)*z)),(y+((i>>4)*z)),n=2} end end end
if _t(self.lastM) then for _,q in _of(_slice(self.lastM,0,2)) do do box(_u(_cat(px(q),{[0]=z,z,T.gold,0,.4,n=5}))) end end end
local k=chess:king(s.b,s.t)
if _t(chess:att(s.b,k,(-s.t))) then box(_u(_cat(px(k),{[0]=z,z,T.red,0,.65,n=5}))) end
if (self.sel>=0) then box(_u(_cat(px(self.sel),{[0]=z,z,T.green,0,.5,n=5}))) end
if _t(self.a) then self.a.t=(self.a.t+(dt*5))
if (self.a.t>=1) then self.a=nil end end
local man man=function(v,X,Y) do return pix(CP[CC[_abs(v)]],((v>0) and {o="#4b3524",a="#fffaf0"} or {o="#0f0c0b",a="#4e3f3a"}),(X+4),(Y+4),4.85) end end
for i=0,119 do do if ((not _t((i&0x88)) and _t(s.b[i])) and not (_t(self.a) and (self.a.m[1]==i))) then man(_u(_cat({[0]=s.b[i],n=1},px(i)))) end end end
if _t(self.a) then local A=px(self.a.m[0]) local B=px(self.a.m[1]) local t=self.a.t
man(self.a.p,(A[0]+((B[0]-A[0])*t)),(A[1]+((B[1]-A[1])*t))) end
if (self.sel>=0) then for _,m in _of(self.l) do do if (m[0]==self.sel) then local q=px(m[1])
if _t(s.b[m[1]]) then hoop((q[0]+(z/2)),(q[1]+(z/2)),((z/2)-5),T.green,5,.8) else circ((q[0]+(z/2)),(q[1]+(z/2)),10,T.green,.8) end end end end end
for i=0,7 do do txt(_chars("abcdefgh")[(_t(bl) and (7-i) or i)],(((x+(i*z))+z)-9),((y+(8*z))-10),11,(_t((i%2)) and "#9c6b45" or "#ead7b7"),"center",true) end end
local X=596
local bot=((self.mode=="pc") and (s.t<0))
txt((_t(self.res) and "Партію закінчено" or (function() if (self.mode=="net") then return netSay(s.t) end return (_t(bot) and "Думає комп'ютер…" or ((s.t>0) and "Хід білих" or "Хід чорних")) end)()),X,82,22,T.text,"left",true)
txt("Збиті",X,122,14,T.dim)
_each({[0]=1,(-1),n=2},function(t,j) do return _each(_sort(_filter(self.took,function(v) do return ((v*t)>0) end end),function(a,b) do return (_abs(b)-_abs(a)) end end),function(v,i) do return pix(CP[CC[_abs(v)]],((v>0) and {o="#4b3524",a="#fffaf0"} or {o="#0f0c0b",a="#6b5850"}),(X+((i%9)*34)),((138+(j*78))+(_floor((i/9))*34)),2.7) end end) end end)
local d=_reduce(self.took,function(a,v) do return (a-((((v>0) and 1 or (-1))*VAL[_abs(v)])/100)) end end,0)
txt((_s("Перевага: ").._s(((_abs(d)<1) and "нема" or (_s((_s(((d>0) and "білі" or "чорні")).._s(" +"))).._s(_round(_abs(d))))))),X,310,15,T.dim)
btn(X,340,150,36,"Назад хід",function() do return self:undo() end end,{off=(not _t(_len(self.h)) or (self.mode=="net"))})
if (_t(bot) and not _t(self.res)) then self.wait=(self.wait-dt)
if (self.wait<=0) then job(self,function() do return chess:think(s,({[0]=0,1,3,n=3})[self.lv]) end end,function(m) do return self:play(m) end end) end end
if _t(self.res) then end_((function() if (self.res=="Друг вийшов") then return self.res end return (function() if ((self.res=="Пат") or (self.res=="Нічия")) then return self.res end return (_s("Мат. Перемогли ").._s(((self.res=="Білі") and "білі" or "чорні"))) end)() end)(),(_s("Ходів: ").._s(_ceil((_len(self.h)/2)))),function() do return self:start() end end,"Ще партію",(function() if (self.mode=="pc") then return (self.res=="Білі") end return nil end)()) end end,black=function(self) do return (function() local q_=((self.mode=="net") and net.on) if _t(q_) then return not _t(net.first) end return q_ end)() end end,got=function(self,t) if (t=="on") then do return end end
if (t=="bye") then if not _t(self.res) then self.res="Друг вийшов" end else self:play(self.l[_n(t)]) end end,down=function(self,X,Y) if ((_t(self.res) or ((self.mode=="pc") and (self.s.t<0))) or ((self.mode=="net") and (not _t(net.on) or (net.first~=(self.s.t>0))))) then do return end end
local f=_floor(((X-30)/66)) local r=_floor(((Y-68)/66))
if ((((f<0) or (r<0)) or (f>7)) or (r>7)) then do return end end
if _t(self:black()) then f=(7-f)
r=(7-r) end
local q=((r*16)+f) local m=_find(self.l,function(m) do return ((m[0]==self.sel) and (m[1]==q)) end end)
if _t(m) then if (self.mode=="net") then net.send(_index(self.l,m)) end
self:play(m) else if ((self.s.b[q]*self.s.t)>0) then self.sel=q else self.sel=(-1) end end end})
return app("Шахи", 0x8C5F3B)
