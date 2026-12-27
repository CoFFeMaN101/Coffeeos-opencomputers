-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("guns")
local _ENV = kit
local vsBar
function vsBar(g) local m={[0]={[0]="pc","Комп'ютер",n=2},{[0]="two","Удвох",n=2},n=2}
if (_t(net) and _t(g.online)) then _push(m,{[0]="net","З другом",n=2}) end
local x=tabs(16,10,m,g.mode,function(k) g.mode=k
g:start() end)
if (g.mode=="pc") then tabs((x+14),10,{[0]={[0]=0,"Легко",n=2},{[0]=1,"Звичайно",n=2},{[0]=2,"Важко",n=2},n=3},g.lv,function(k) g.lv=k
g:start() end) end
btn((W-116),10,100,30,"Заново",function() do return g:start() end end,{on=true}) end
local GUNS={[0]={[0]="Звичайний",34,34,99,n=4},{[0]="Важкий",58,60,3,n=4},{[0]="Три малі",22,24,4,n=4},{[0]="Земля",46,0,3,n=4},n=4}
game({id="guns",name="Артилерія",mode="pc",lv=1,help="Тягни мишкою від своєї гармати: напрям і сила. Стрілки теж працюють, пробіл стріляє. Вітер міняється щоходу.",start=function(self) local a=ri(330,430) local p={[0]=(R()*7),(R()*7),(R()*7),n=3}
self.g=_zero(W)
for x=0,_ceil(W)-1 do do self.g[x]=(((a+(_sin(((x/90)+p[0]))*55))+(_sin(((x/37)+p[1]))*20))+(_sin(((x/210)+p[2]))*50)) end end
self.p={[0]={x=ri(70,190),hp=100,an=55,pw=60,c="#58b87a",am=_map(GUNS,function(g) do return g[3] end end)},{x=ri(750,870),hp=100,an=125,pw=60,c="#d8694f",am=_map(GUNS,function(g) do return g[3] end end)},n=2}
for _,q in _of(self.p) do do do local x=(q.x-22) while (x<=(q.x+22)) do do self.g[x]=self.g[q.x] end x=x+1 end end end end
self.t=0
self.wind=ri((-60),60)
self.sh={n=0}
self.gun=0
self.wait=.8
self.res=nil
self.fx={n=0}
self.tr={n=0}
self.clouds=_map({[0]=0,1,2,3,n=4},function(i) do return {[0]=(R()*W),(80+(R()*110)),(.6+(R()*.7)),n=3} end end) end,yy=function(self,q) do return (self.g[_round(q.x)]-10) end end,shoot=function(self) local q=self.p[self.t]
if ((_t(_len(self.sh)) or _t(self.res)) or not _t(q.am[self.gun])) then do return end end
q.am[self.gun]=q.am[self.gun]-1
self.tr={n=0}
local a=((q.an*3.141592653589793)/180) local v=(q.pw*7.2) local n=((self.gun==2) and 3 or 1)
for i=0,_ceil(n)-1 do do local b=(a+((i-((n-1)/2))*.07))
_push(self.sh,{x=(q.x+(_cos(b)*30)),y=((self:yy(q)-10)-(_sin(b)*30)),u=(_cos(b)*v),w=((-_sin(b))*v),k=self.gun}) end end
self.fly=true end,bang=function(self,x,y,k) local g=GUNS[k] local r=g[1]
if (k==3) then do local i=_max(0,_i((x-r))) while (i<_min(W,(x+r))) do do local h=_sqrt(((r*r)-((i-x)^2)))
self.g[i]=_max(90,(self.g[i]-(h*1.3))) end i=i+1 end end
boom(x,y,20,{[0]="#8a6a4b","#6b4f38",n=2},140,300) else do local i=_max(0,_ceil((x-r))) while (i<_min(W,(x+r))) do do local h=_sqrt(((r*r)-((i-x)^2))) local top=_max(self.g[i],(y-h))
if (top<(y+h)) then self.g[i]=(self.g[i]+((y+h)-top)) end end i=i+1 end end
for _,q in _of(self.p) do do local d=hyp((q.x-x),(self:yy(q)-y))
if (d<(r+16)) then q.hp=_max(0,(q.hp-_round((g[2]*cl((1.25-(d/(r+16))),.15,1))))) end end end
boom(x,y,40,{[0]="#ffd25a","#ff8a3b","#e5534b","#fff",n=4},(r*5))
_push(self.fx,{[0]=x,y,r,0,n=4}) end end,sim=function(self,q,an,pw) local a=((an*3.141592653589793)/180) local v=(pw*7.2)
local x=(q.x+(_cos(a)*30)) local y=((self:yy(q)-10)-(_sin(a)*30)) local u=(_cos(a)*v) local w=((-_sin(a))*v)
for i=0,699 do do u=(u+(self.wind*.016))
w=(w+(260*.016))
x=(x+(u*.016))
y=(y+(w*.016))
if ((x<(-200)) or (x>(W+200))) then do return {[0]=x,y,n=2} end end
if (((x>=0) and (x<W)) and (y>self.g[_floor(x)])) then do return {[0]=x,y,n=2} end end end end
do return {[0]=x,y,n=2} end end,think=function(self) local q=self.p[1] local e=self.p[0]
local b={[0]=1e9,120,60,n=3}
for a=95,171,3 do do for p=25,100,3 do do local r=self:sim(q,a,p) local d=hyp((r[0]-e.x),(r[1]-self:yy(e)))
if (d<b[0]) then b={[0]=d,a,p,n=3} end end end end end
local s=({[0]=9,4,1,n=3})[self.lv]
q.to={[0]=(b[1]+((R()-.5)*s)),cl((b[2]+(((R()-.5)*s)*1.6)),5,100),n=2}
self.gun=(((_t(q.am[1]) and _t(self.lv)) and (R()<.3)) and 1 or ((_t(q.am[2]) and (R()<.3)) and 2 or 0)) end,draw=function(self,dt) local s=c.createLinearGradient(0,48,0,H)
s.addColorStop(0,"#567fa6")
s.addColorStop(.7,"#e2a77c")
c.fillStyle=s
c.fillRect(0,48,W,(H-48))
circ(700,170,40,"#ffe7b8",.8)
for _,k in _of(self.clouds) do do k[0]=(k[0]+(((self.wind*dt)*.25)*k[2]))
if (k[0]>(W+80)) then k[0]=(-80) end
if (k[0]<(-80)) then k[0]=(W+80) end
for _,_v in _of({[0]={[0]=(-24),4,16,n=3},{[0]=0,0,24,n=3},{[0]=26,5,17,n=3},n=3}) do local a=_v[0] local b=_v[1] local r=_v[2] do circ((k[0]+(a*k[2])),(k[1]+(b*k[2])),(r*k[2]),"#fff",.35) end end end end
c.fillStyle="#4b3a2e"
c.beginPath()
c.moveTo(0,H)
for x=0,_ceil(W)-1,2 do do c.lineTo(x,self.g[x]) end end
c.lineTo(W,H)
c.fill()
c.strokeStyle="#7da35a"
c.lineWidth=6
c.beginPath()
for x=0,_ceil(W)-1,2 do do if _t(x) then c.lineTo(x,(self.g[x]+2)) else c.moveTo(x,(self.g[x]+2)) end end end
c.stroke()
do local i=1 while (i<_len(self.tr)) do do circ(self.tr[i][0],self.tr[i][1],1.6,"#fff",.55) end i=(i+2) end end
_each(self.p,function(q,i) local y=self:yy(q)
if (q.sy==nil) then q.sy=y end
q.sy=(q.sy+((y-q.sy)*_min(1,(dt*8))))
local a=((q.an*3.141592653589793)/180)
line(q.x,(q.sy-10),(q.x+(_cos(a)*30)),((q.sy-10)-(_sin(a)*30)),"#2b2320",9)
circ(q.x,(q.sy-7),14,q.c)
box((q.x-22),(q.sy-5),44,15,"#2b2320",7)
for k=(-1),1 do do circ((q.x+(k*13)),(q.sy+3),4,"#7a6a5c") end end
box((q.x-24),(q.sy-44),48,6,"#0008",3)
box((q.x-24),(q.sy-44),((48*q.hp)/100),6,(function() if (q.hp>35) then return T.green end return T.red end)(),3)
if (((i==self.t) and not _t(self.fly)) and not _t(self.res)) then poly({[0]={[0]=(q.x-8),((q.sy-66)+(_sin((now*5))*3)),n=2},{[0]=(q.x+8),((q.sy-66)+(_sin((now*5))*3)),n=2},{[0]=q.x,((q.sy-55)+(_sin((now*5))*3)),n=2},n=3},T.gold) end end)
local q=self.p[self.t] local bot=((self.mode=="pc") and (self.t==1))
if (not _t(self.fly) and not _t(self.res)) then if not _t(bot) then local v=(dt*28)
if _t(K.ArrowLeft) then q.an=cl((q.an+v),0,180) end
if _t(K.ArrowRight) then q.an=cl((q.an-v),0,180) end
if _t(K.ArrowUp) then q.pw=cl((q.pw+v),5,100) end
if _t(K.ArrowDown) then q.pw=cl((q.pw-v),5,100) end
local a=((q.an*3.141592653589793)/180)
for i=0,9 do do local k=((((i+1)/10)*q.pw)/100)
circ((q.x+(_cos(a)*(36+(k*110)))),((q.sy-10)-(_sin(a)*(36+(k*110)))),2.6,"#fff",.8) end end else self.wait=(self.wait-dt)
if not _t(q.to) then self:think() end
q.an=(q.an+((q.to[0]-q.an)*_min(1,(dt*4))))
q.pw=(q.pw+((q.to[1]-q.pw)*_min(1,(dt*4))))
if (self.wait<(-.6)) then do local q_=q.to q.an=q_[0] q.pw=q_[1] end
q.to=nil
self:shoot() end end end
if _t(self.fly) then do local n=0 while (n<_max(1,_round((dt/.016)))) do do local n=n do for _,b in _of(self.sh) do do if _t(b.end_) then goto c114 end
b.u=(b.u+(self.wind*.016))
b.w=(b.w+(260*.016))
b.x=(b.x+(b.u*.016))
b.y=(b.y+(b.w*.016))
if (_len(self.tr)<900) then _push(self.tr,{[0]=b.x,b.y,n=2}) end
if (((b.x<(-150)) or (b.x>(W+150))) or (b.y>(H+50))) then b.end_=true else if ((((b.x>=0) and (b.x<W)) and (b.y>self.g[_floor(b.x)])) or _some(self.p,function(q) do return (hyp((q.x-b.x),(self:yy(q)-b.y))<16) end end)) then b.end_=true
self:bang(b.x,b.y,b.k) end end end ::c114:: end end end n=n+1 end end
for _,b in _of(self.sh) do do if not _t(b.end_) then if (b.y<48) then poly({[0]={[0]=(b.x-7),64,n=2},{[0]=(b.x+7),64,n=2},{[0]=b.x,54,n=2},n=3},"#fff") else circ(b.x,b.y,((b.k==1) and 8 or 5),"#1d1714") end end end end
self.sh=_filter(self.sh,function(b) do return not _t(b.end_) end end)
if not _t(_len(self.sh)) then self.fly=false
local d=_map(self.p,function(q) do return (q.hp<=0) end end)
if (_t(d[0]) or _t(d[1])) then self.res=((_t(d[0]) and _t(d[1])) and "Нічия" or (_t(d[0]) and 2 or 1)) else self.t=(1-self.t)
self.wind=cl((self.wind+ri((-35),35)),(-90),90)
self.gun=0
self.wait=.7 end end end
self.fx=_filter(self.fx,function(f) do return ((function() f[3]=(f[3]+(dt*3)) return f[3] end)()<1) end end)
for _,f in _of(self.fx) do do circ(f[0],f[1],(f[2]*(f[3]^.4)),"#ffcf6b",(.75*(1-f[3])))
hoop(f[0],f[1],(f[2]*(1+(f[3]*.5))),"#fff",(4*(1-f[3])),(1-f[3])) end end
sparks(dt)
box(0,0,W,48,T.win)
vsBar(self)
box(12,(H-62),650,50,"#1a181dcc",10)
_each(GUNS,function(g,i) do return btn((20+(i*126)),(H-54),120,34,(_s(g[0]).._s((_t(i) and (_s(" ").._s(q.am[i])) or ""))),function() if (not _t(self.fly) and not _t(bot)) then self.gun=i end end,{on=(self.gun==i),off=not _t(q.am[i]),z=14}) end end)
btn(530,(H-54),124,34,"Вогонь",function() if not _t(bot) then self:shoot() end end,{col=T.red})
box((W-226),(H-62),214,50,"#1a181dcc",10)
txt((_s((_s("Кут ").._s(_round(((q.an>90) and (180-q.an) or q.an))))).._s("°")),(W-214),(H-46),14)
txt((_s((_s("Сила ").._s(_round(q.pw)))).._s("%")),(W-214),(H-27),14)
txt("Вітер",(W-88),(H-46),14,T.dim,"center")
local w=((self.wind/90)*46)
line((W-88),(H-26),((W-88)+w),(H-26),T.gold,4)
if (_abs(w)>3) then poly({[0]={[0]=((W-88)+w),(H-33),n=2},{[0]=((W-88)+w),(H-19),n=2},{[0]=(((W-88)+w)+(_sign(w)*10)),(H-26),n=2},n=3},T.gold) end
if _t(self.res) then end_(((self.res=="Нічия") and "Нічия" or ((self.mode=="two") and (_s((_s("Перемогла ").._s(((self.res==1) and "ліва" or "права")))).._s(" гармата")) or ((self.res==1) and "Перемога!" or "Твою гармату розбито"))),"",function() do return self:start() end end,"Ще бій",(function() if (self.mode=="pc") then return (self.res==1) end return nil end)()) end end,aimAt=function(self,X,Y) local q=self.p[self.t] local dx=(X-q.x) local dy=((q.sy-10)-Y)
q.an=cl(((_atan(dy,dx)*180)/3.141592653589793),0,180)
if (dy<0) then q.an=((dx<0) and 180 or 0) end
q.pw=cl(((hyp(dx,dy)-36)/1.9),5,100) end,down=function(self,X,Y) if ((_t(self.fly) or _t(self.res)) or ((self.mode=="pc") and _t(self.t))) then do return end end
self.dr=true
self:aimAt(X,Y) end,move=function(self,X,Y) if (_t(self.dr) and not _t(self.fly)) then self:aimAt(X,Y) end end,up=function(self) self.dr=false end,key=function(self,k,r) if (((k=="Space") and not _t(r)) and not ((self.mode=="pc") and _t(self.t))) then self:shoot() end end})
return app("Артилерія", 0x5C8FB0)
