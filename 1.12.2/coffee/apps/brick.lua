-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("brick")
local _ENV = kit
local BR={[0]=nil,"#e5534b","#e8893c","#f0c04c","#4fb477","#5b9be0","#9b6fd8","#8f8a94","#54505a",n=9}
local LVS={[0]={[0]="..............",".111111111111.",".222222222222.",".333333333333.",".444444444444.",".555555555555.",n=6},{[0]="......66......",".....6556.....","....654456....","...65433456...","..6543223456..","...65433456...","....654456....",".....6556.....","......66......",n=9},{[0]="1.2.3.4.5.6.1.",".1.2.3.4.5.6.1","1.2.3.4.5.6.1.",".7.7.7.7.7.7.7","1.2.3.4.5.6.1.",".1.2.3.4.5.6.1",n=6},{[0]="8............8","8.3333..3333.8","8.3..3..3..3.8","8.3333..3333.8","8............8","8.777777777..8","..1111111111..",n=7},{[0]="....2222222...","...2.......2..","..2.55...55.2.","..2.........2.","..2.4.....4.2.","..2..44444..2.","...2.......2..","....2222222...",n=8},{[0]="77777777777777","5.5.5.55.5.5.5","66666666666666","8.8.8.88.8.8.8","44444444444444","3.3.3.33.3.3.3",n=6},n=6}
game({id="brick",name="Арканоїд",ed=nil,help="Ракетка йде за мишкою, клік запускає м'яч. Є свій редактор рівнів. Бонуси: ширина, три м'ячі, лазер, повільно, життя.",load=function(self,l) self.b={n=0}
_each(l,function(r,j) do return _each(_cat(r),function(k,i) if (k~=".") then _push(self.b,{x=(20+(i*64.4)),y=(80+(j*27)),k=_n(k),h=((_n(k)==7) and 2 or 1)}) end end) end end) end,start=function(self) self.lv=_or(self.lv,0)
self.score=0
self.life=3
self.res=nil
self:level(0) end,level=function(self,n) self.lv=n
self:load((function() if (n<0) then return self:own() end return LVS[(n%_len(LVS))] end)())
self.pw=120
self.cd=0
self.wt=0
self.las=0
self.slow=0
self.bon={n=0}
self.sh={n=0}
self.balls={[0]={st=true,x=0,y=0,u=0,w=0},n=1}
self.ed=nil end,own=function(self) local l=(function() local q_=MEM.own if not _t(q_) then return store("own") end return q_ end)()
if (not _t(l) or not _some(l,function(r) do return _some(_cat(r),function(k) do return ((k~=".") and (k~="8")) end end) end end)) then l={[0]="..............","..1111..1111..",".111111111111.",".111111111111.","..1111111111..","....111111....","......11......",n=7} end
while (_len(l)<11) do do _push(l,"..............") end end
MEM.own=l do return MEM.own end end,v=function(self) do return ((370+(_min(((self.lv<0) and 0 or self.lv),8)*22))*((self.slow>0) and .65 or 1)) end end,go=function(self) for _,b in _of(self.balls) do do if _t(b.st) then b.st=false
local a=((-1.57)+((R()-.5)*.7))
b.u=_cos(a)
b.w=_sin(a) else if ((self.las>0) and (self.cd<=0)) then self.cd=.25
_push(self.sh,{[0]=((self.px-(self.pw/2))+8),560,n=2},{[0]=((self.px+(self.pw/2))-8),560,n=2}) end end end end end,smash=function(self,b) if (b.k==8) then do return end end
if ((function() b.h=b.h-1 return b.h end)()>0) then self.score=(self.score+5)
do return end end
b.end_=true
self.score=(self.score+(10*_max(1,(self.lv+1))))
boom((b.x+30),(b.y+11),10,{[0]=BR[b.k],"#fff",n=2},120,250,.5)
if (R()<.17) then _push(self.bon,{x=(b.x+30),y=b.y,k=pick({[0]="Ш","3","Л","П","+",n=5})}) end end,draw=function(self,dt) tabs(16,10,{[0]={[0]=0,"Гра",n=2},{[0]=1,"Мій рівень",n=2},{[0]=2,"Редактор",n=2},n=3},(_t(self.ed) and 2 or ((self.lv<0) and 1 or 0)),function(k) if (k==2) then self.ed=self:own()
self.col=1 else if _t(k) then self.score=0
self.life=3
self.res=nil
self:level((-1)) else self:start() end end end)
local q=c.createLinearGradient(0,56,0,H)
q.addColorStop(0,"#1d1a3a")
q.addColorStop(1,"#331f3d")
c.fillStyle=q
c.fillRect(0,56,W,(H-56))
for i=0,49 do do circ(((i*197)%W),(60+((i*131)%(H-70))),(1+((i%3)*.4)),"#fff",.25) end end
if _t(self.ed) then self:edit()
do return end end
txt((_s("Рахунок ").._s(self.score)),(W-330),25,16,T.text,"left",true)
txt(((self.lv<0) and "Мій рівень" or (_s("Рівень ").._s((self.lv+1)))),(W-190),25,16,T.dim)
do local i=0 while (i<self.life) do do circ(((W-24)-(i*22)),25,7,T.red) end i=i+1 end end
self.wt=_max(0,(self.wt-dt))
self.las=_max(0,(self.las-dt))
self.slow=_max(0,(self.slow-dt))
self.cd=_max(0,(_or(self.cd,0)-dt))
self.pw=(self.pw+((((self.wt>0) and 185 or 120)-self.pw)*_min(1,(dt*9))))
if (self.px==nil) then self.px=(W/2) end
if _t(K.ArrowLeft) then self.px=(self.px-(720*dt)) else if _t(K.ArrowRight) then self.px=(self.px+(720*dt)) else if ((mx>=0) and (mx~=self.om)) then self.px=mx
self.om=mx end end end
self.px=cl(self.px,((self.pw/2)+4),((W-(self.pw/2))-4))
if (((self.las>0) and _t(held)) and (self.cd<=0)) then self:go() end
local n=5
if not _t(self.res) then for i=0,_ceil(n)-1 do do local h=((dt/n)*self:v())
for _,b in _of(self.balls) do do if _t(b.st) then b.x=self.px
b.y=566
goto c152 end
b.x=(b.x+(b.u*h))
b.y=(b.y+(b.w*h))
if (b.x<8) then b.x=8
b.u=_abs(b.u) end
if (b.x>(W-8)) then b.x=(W-8)
b.u=(-_abs(b.u)) end
if (b.y<64) then b.y=64
b.w=_abs(b.w) end
if ((((b.w>0) and (b.y>566)) and (b.y<590)) and (_abs((b.x-self.px))<((self.pw/2)+8))) then local a=((-1.57)+(((b.x-self.px)/((self.pw/2)+8))*1.08))
b.u=_cos(a)
b.w=_sin(a)
b.y=566 end
for _,k in _of(self.b) do do if _t(k.end_) then goto c153 end
local X=cl(b.x,k.x,(k.x+60)) local Y=cl(b.y,k.y,(k.y+23)) local dx=(b.x-X) local dy=(b.y-Y)
if (((dx*dx)+(dy*dy))<64) then if ((_abs(dx)>_abs(dy)) or ((dy==0) and (dx~=0))) then b.u=((dx>0) and _abs(b.u) or (-_abs(b.u))) else b.w=(((function() local q_=dy if not _t(q_) then return ((b.y-k.y)-11) end return q_ end)()>0) and _abs(b.w) or (-_abs(b.w))) end
self:smash(k)
do break end end end ::c153:: end
if (_abs(b.w)<.12) then b.w=((b.w<0) and (-.2) or .2)
local l=hyp(b.u,b.w)
b.u=(b.u/l)
b.w=(b.w/l) end end ::c152:: end end end end
self.b=_filter(self.b,function(k) do return not _t(k.end_) end end)
self.balls=_filter(self.balls,function(b) do return (b.y<(H+20)) end end)
for _,s in _of(self.sh) do do s[1]=(s[1]-(700*dt))
local k=_find(self.b,function(k) do return ((((s[0]>k.x) and (s[0]<(k.x+60))) and (s[1]<(k.y+23))) and (s[1]>(k.y-10))) end end)
if _t(k) then self:smash(k)
s[1]=(-99) end
line(s[0],s[1],s[0],(s[1]+14),T.red,3) end end
self.sh=_filter(self.sh,function(s) do return (s[1]>50) end end)
for _,k in _of(self.b) do do box(k.x,k.y,60,23,BR[k.k],5)
box((k.x+3),(k.y+3),54,5,"#fff",3,.25)
if ((k.k==7) and (k.h==1)) then line((k.x+15),(k.y+4),(k.x+28),(k.y+19),"#54505a",2)
line((k.x+28),(k.y+10),(k.x+44),(k.y+17),"#54505a",2) end
if (k.k==8) then for _,a in _of({[0]=8,52,n=2}) do do circ((k.x+a),(k.y+11),3,"#8f8a94") end end end end end
for _,b in _of(self.bon) do do b.y=(b.y+(150*dt))
box((b.x-17),(b.y-11),34,22,({["Ш"]=T.blue,["3"]=T.green,["Л"]=T.red,["П"]=T.vio,["+"]=T.gold})[b.k],11)
txt(b.k,b.x,(b.y+1),15,"#fff","center",true)
if (((b.y>560) and (b.y<592)) and (_abs((b.x-self.px))<((self.pw/2)+17))) then b.end_=true
self.score=(self.score+20)
if (b.k=="Ш") then self.wt=15 end
if (b.k=="Л") then self.las=10 end
if (b.k=="П") then self.slow=9 end
if (b.k=="+") then self.life=_min(6,(self.life+1)) end
if (b.k=="3") then for _,a in _of(_slice(self.balls)) do do if (not _t(a.st) and (_len(self.balls)<12)) then for _,d in _of({[0]=(-.4),.4,n=2}) do do _push(self.balls,{x=a.x,y=a.y,u=((a.u*_cos(d))-(a.w*_sin(d))),w=((a.u*_sin(d))+(a.w*_cos(d)))}) end end end end end end end end end
self.bon=_filter(self.bon,function(b) do return (not _t(b.end_) and (b.y<(H+20))) end end)
box((self.px-(self.pw/2)),574,self.pw,15,"#e8e2da",8)
box((self.px-(self.pw/2)),574,18,15,(function() if (self.las>0) then return T.red end return T.acc end)(),8)
box(((self.px+(self.pw/2))-18),574,18,15,(function() if (self.las>0) then return T.red end return T.acc end)(),8)
for _,b in _of(self.balls) do do circ(b.x,b.y,8,"#fff")
circ(b.x,b.y,13,"#fff",.15) end end
sparks(dt)
if (_some(self.balls,function(b) do return b.st end end) and not _t(self.res)) then txt("Клацни, щоб почати",(W/2),430,20,T.dim,"center") end
if (not _t(_len(self.balls)) and not _t(self.res)) then if ((function() self.life=self.life-1 return self.life end)()<=0) then self.res=2
if (self.lv>=0) then best("brick",self.score) end else self.balls={[0]={st=true},n=1}
self.las=0 self.wt=self.las end end
if (not _t(self.res) and not _some(self.b,function(k) do return (k.k~=8) end end)) then if (self.lv<0) then self.res=1 else self.score=(self.score+100)
self:level((self.lv+1)) end end
if _t(self.res) then end_(((self.res==1) and "Рівень пройдено!" or "Гру закінчено"),(_s((_s("Рахунок ").._s(self.score))).._s(((self.lv<0) and "" or (_s(", рекорд ").._s(_or(best("brick"),0)))))),function() if (self.lv<0) then self.score=0
self.life=3
self.res=nil
self:level((-1)) else self:start() end end,"Ще раз",(self.res==1)) end end,edit=function(self) for j=0,10 do do for i=0,13 do do local x=(20+(i*64.4)) local y=(80+(j*27)) local k=_or(_n(ch(self.ed[j],i)),0)
if _t(k) then box(x,y,60,23,BR[k],5) else ring(x,y,60,23,"#fff",1,5,.15) end end end end end
if (_t(held) and _t(over(20,80,900,297))) then self:paint((_t(self.er) and 0 or self.col)) end
_each({[0]=1,2,3,4,5,6,7,8,n=8},function(k,i) box((20+(i*74)),420,64,28,BR[k],6)
if (self.col==k) then ring((16+(i*74)),416,72,36,"#fff",3,9) end
hit((20+(i*74)),420,64,28,function() self.col=k
self.er=false end) end)
btn(630,416,110,36,"Гумка",function() self.er=not _t(self.er) end,{on=self.er})
txt("Сіра цеглина тримає два удари, темна не ламається.",20,480,15,T.dim)
btn(20,510,130,42,"Стерти все",function() MEM.own=_fill({n=11},"..............") self.ed=MEM.own end)
btn(770,510,150,42,"Грати",function() store("own",self.ed)
self.score=0
self.life=3
self.res=nil
self:level((-1)) end,{on=true,z=17}) end,paint=function(self,k) local i=_floor(((mx-20)/64.4)) local j=_floor(((my-80)/27))
if ((((i<0) or (j<0)) or (i>13)) or (j>10)) then do return end end
local r=_cat(self.ed[j])
r[i]=_or(k,".")
self.ed[j]=_join(r,"") end,down=function(self,X,Y,b) if _t(self.ed) then if (b==2) then self:paint(0) end
do return end end
if not _t(self.res) then self:go() end end,key=function(self,k) if (((k=="Space") and not _t(self.res)) and not _t(self.ed)) then self:go() end end})
return app("Арканоїд", 0x5A3A86)
