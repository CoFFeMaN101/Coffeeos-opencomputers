-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("farm")
local _ENV = kit
local num
local SHOP={[0]={[0]="Кущ",15,.1,"#4f8a45",n=4},{[0]="Лійка",100,1,"#5b9be0",n=4},{[0]="Теплиця",1100,8,"#9fd3b4",n=4},{[0]="Збирач",12000,47,"#e8893c",n=4},{[0]="Обсмажка",130000,260,"#a8553a",n=4},{[0]="Кав'ярня",1.4e6,1400,"#cc8340",n=4},{[0]="Завод",2e7,7800,"#8f8a94",n=4},{[0]="Острів",3.3e8,44000,"#4fb477",n=4},{[0]="Орбітальна ферма",5.1e9,260000,"#9b6fd8",n=4},n=9}
function num(n) if (n<1000) then if ((n<10) and _t((n%1))) then do return _replace(_fixed(n,1),".",",") end else do return _s(_floor(n)) end end end
local u={[0]="тис.","млн","млрд","трлн","квдр",n=5}
local i=(-1)
while ((n>=1000) and (i<4)) do do n=(n/1000)
i=i+1 end end
do return (_s((_s((function() if (n<100) then return _replace(_fixed(n,1),".",",") end return _floor(n) end)()).._s(" "))).._s(u[i])) end end
game({id="farm",name="Кавова ферма",help="Клацай по зерну, купуй помічників, ферма росте, навіть коли гра закрита (до восьми годин).",start=function(self) local s=(function() local q_=store("farm") if not _t(q_) then return {} end return q_ end)()
self.b=_or(s.b,0)
self.all=_or(s.all,0)
self.n=_map(SHOP,function(_,i) do return _or(((function() local q_=s.n if not _t(q_) then return {n=0} end return q_ end)())[i],0) end end)
self.cl=_or(s.cl,0)
self.x2=_or(s.x2,0)
self.fl={n=0}
self.p=0
self.nt=0
self.sv=0
if _t(s.t) then local d=_min(28800,((_now()-s.t)/1000)) local g=(d*self:rate())
if ((g>=1) and (d>60)) then self.b=(self.b+g)
self.all=(self.all+g)
self.note=(_s("Поки тебе не було: +").._s(num(g)))
self.nt=6 end end
self.gold=(20+(R()*30)) end,rate=function(self) do return (_reduce(self.n,function(a,n,i) do return (a+((n*SHOP[i][2])*(2^_floor((n/25))))) end end,0)*(1+(self.x2*.1))) end end,hand=function(self) do return ((1+(self:rate()*.03))*(2^self.cl)) end end,price=function(self,i) do return _ceil((SHOP[i][1]*(1.15^self.n[i]))) end end,tap=function(self,X,Y,k) if k==nil then k=1 end local g=(self:hand()*k)
self.b=(self.b+g)
self.all=(self.all+g)
self.p=1
_push(self.fl,{[0]=(X+((R()-.5)*50)),(Y-20),(_s("+").._s(num(g))),0,n=4})
boom(X,Y,5,{[0]="#7a4a2e","#a8704a","#5b3420",n=3},150,400,.6) end,draw=function(self,dt) local r=self:rate()
self.b=(self.b+(r*dt))
self.all=(self.all+(r*dt))
if (_t(self.sure) and (now>self.su)) then self.sure=false end
self.sv=(self.sv-dt)
if (self.sv<=0) then self.sv=5
store("farm",{b=self.b,all=self.all,n=self.n,cl=self.cl,x2=self.x2,t=_now()}) end
local g=c.createLinearGradient(0,0,0,H)
g.addColorStop(0,"#7fb8d8")
g.addColorStop(.62,"#d8e6c0")
c.fillStyle=g
c.fillRect(0,0,610,H)
circ(500,90,34,"#fff2b8")
poly({[0]={[0]=0,380,n=2},{[0]=150,320,n=2},{[0]=330,372,n=2},{[0]=480,318,n=2},{[0]=610,360,n=2},{[0]=610,H,n=2},{[0]=0,H,n=2},n=7},"#8fb56a")
box(0,420,610,200,"#7a5236")
for i=0,7 do do box(0,(432+(i*24)),610,8,"#6b4529") end end
local q=0
_each(self.n,function(n,i) local s=SHOP[i]
do local k=0 while (k<_min(n,(_t(i) and 5 or 26))) do do if not _t(i) then local x=(16+((k%13)*46)) local y=(462+(_floor((k/13))*66))
circ((x+8),y,14,"#3f7a3a")
circ((x+16),(y+7),11,"#4f8a45")
circ((x+4),(y+4),3.4,"#d8473c")
circ((x+15),(y-2),3.4,"#d8473c") else local x=(24+((q%11)*53)) local y=((360+(_floor((q/11))*22))+(_sin(((now*2)+q))*((i==8) and 5 or ((i==3) and 2 or 0))))
box(x,(y-26),40,28,s[3],5)
box((x+4),(y-20),12,10,"#fff",2,.6)
box((x+22),(y-14),12,16,"#0004",2)
q=q+1 end end k=k+1 end end end)
self.p=_max(0,(self.p-(dt*7)))
local z=((112*(1-(self.p*.07)))+(_sin((now*1.7))*2))
c.save()
c.translate(305,206)
c.rotate((.45+(_sin((now*.6))*.05)))
c.scale(.76,1)
circ(5,10,z,"#0003")
circ(0,0,z,"#4e2b19")
circ((-6),(-8),(z*.9),"#6e4128")
circ((-22),(-34),(z*.4),"#8d5a3a",.7)
c.strokeStyle="#2f180d"
c.lineWidth=13
c.lineCap="round"
c.beginPath()
c.moveTo((-14),((-z)*.92))
c.bezierCurveTo(44,(-34),(-44),34,14,(z*.92))
c.stroke()
c.restore()
self.gold=(self.gold-dt)
if (self.gold<0) then local x=(90+((now*70)%430)) local y=(130+(_sin((now*3))*40))
circ(x,y,30,T.gold,.3)
circ(x,y,18,T.gold)
circ((x-5),(y-5),6,"#fff",.7)
hit((x-32),(y-32),64,64,function() self.gold=(35+(R()*50))
local a=_max(20,(r*45))
self.b=(self.b+a)
self.all=(self.all+a)
self.note=(_s("Золоте зерно: +").._s(num(a)))
self.nt=4
boom(x,y,40,{[0]=T.gold,"#fff",n=2},240) end)
if (self.gold<(-14)) then self.gold=(35+(R()*50)) end end
sparks(dt)
self.fl=_filter(self.fl,function(f) do return ((function() f[3]=(f[3]+dt) return f[3] end)()<1) end end)
for _,f in _of(self.fl) do do txt(f[2],f[0],(f[1]-(f[3]*60)),20,"#fff","center",true) end end
box(16,14,270,60,"#1a181dcc",12)
txt((_s(num(self.b)).._s(" зерен")),30,35,22,T.text,"left",true)
txt((_s((_s((_s("+").._s(num(r)))).._s(" за секунду, за клік "))).._s(num(self:hand()))),30,59,13,T.dim)
if (self.nt>0) then self.nt=(self.nt-dt)
box(130,96,350,36,"#1a181dee",10)
txt(self.note,305,115,16,T.gold,"center",true) end
box(610,0,330,H,T.win)
_each(SHOP,function(s,i) local y=(12+(i*49))
if ((((i>1) and not _t(self.n[i])) and not _t(self.n[(i-1)])) and (self.all<(s[1]*.4))) then box(622,y,306,44,T.field,8)
txt("Ще закрито",640,(y+22),15,T.line)
do return end end
local p=self:price(i) local ok=(self.b>=p)
box(622,y,306,44,(_t(ok) and (_t(over(622,y,306,44)) and "#4a3a2c" or T.title) or T.field),8)
box(630,(y+9),26,26,s[3],6)
txt(s[0],666,(y+15),15,(function() if _t(ok) then return T.text end return T.dim end)(),"left",true)
txt((_s((_s((_s(num(p)).._s(" · +"))).._s(num((s[2]*(2^_floor((self.n[i]/25)))))))).._s("/с")),666,(y+32),12.5,(function() if _t(ok) then return T.gold end return T.dim end)())
txt(self.n[i],916,(y+22),20,T.dim,"right",true)
if _t(ok) then hit(622,y,306,44,function() if (self.b>=p) then self.b=(self.b-p)
self.n[i]=self.n[i]+1 end end) end end)
local p1=_round((500*(12^self.cl))) local p2=_round((1e5*(6^self.x2)))
btn(622,462,306,40,(_s("Клік ×2: ").._s(num(p1))),function() self.b=(self.b-p1)
self.cl=self.cl+1 end,{on=true,off=(self.b<p1),z=14})
btn(622,508,306,40,(_s("Добриво +10%: ").._s(num(p2))),function() self.b=(self.b-p2)
self.x2=self.x2+1 end,{on=true,off=(self.b<p2),z=14})
txt("Кожні 25 однакових подвоюють їх",622,568,13,T.dim)
btn(810,582,118,26,(_t(self.sure) and "Точно?" or "Почати знову"),function() if _t(self.sure) then store("farm",{})
self.sure=false
self:start() else self.sure=true
self.su=(now+3) end end,{z=12.5}) end,down=function(self,X,Y) if (hyp((X-305),(Y-206))<118) then self:tap(X,Y) end end})
return app("Кавова ферма", 0x7A5A34)
