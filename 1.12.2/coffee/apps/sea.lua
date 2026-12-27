-- Made from the mock-up by tool/js2lua.js of the mod's sources; change it there.
local C = ...
local kit = C.kit("sea")
local _ENV = kit
local ink,inkBox,hatch,paperBtn,shipPic,plane,armPic,shipCells,fits,fleet
local INK="#27408f" local INK2="#5a72bd" local PEN="#cf3b30" local MARK="#e39a3b" local PZ=38 local BX={[0]=60,516,n=2} local BY=124 local FLEET={[0]=4,3,3,2,2,2,1,1,1,1,n=10} local TRAY={[0]={[0]=12,0,n=2},{[0]=12,2,n=2},{[0]=16,2,n=2},{[0]=12,4,n=2},{[0]=15,4,n=2},{[0]=18,4,n=2},{[0]=12,6,n=2},{[0]=14,6,n=2},{[0]=16,6,n=2},{[0]=18,6,n=2},n=10}
local ARMS={bomb={[0]="Бомбардувальник",20,2,"Бомбить квадрат 2×2",n=4},torp={[0]="Торпеда",15,3,"Пливе рядком до цілі",n=4},scout={[0]="Розвідник",15,2,"Показує квадрат 3×3",n=4},aa={[0]="ППО",15,2,"Збиває літак, два рядки",n=4},mine={[0]="Міна",5,4,"Пастка: ти б'єш двічі",n=4}}
local ARMK={[0]="bomb","torp","scout","aa","mine",n=5}
local jit jit=function(n) local v=(_sin((n*127.1))*43758.5)
do return ((v-_floor(v))-.5) end end
function ink(a,b,x,y,col,t,s) if col==nil then col=INK end if t==nil then t=2 end if s==nil then s=1 end for k=0,1 do do line((a+(jit((s+(k*7)))*2.4)),(b+(jit(((s+(k*7))+1))*2.4)),(x+(jit(((s+(k*7))+2))*2.4)),(y+(jit(((s+(k*7))+3))*2.4)),col,t,(_t(k) and .55 or .95)) end end end
function inkBox(x,y,w,h,col,t,s) if t==nil then t=2.4 end if s==nil then s=1 end local o=5
ink((x-o),y,((x+w)+o),y,col,t,s)
ink(x,(y+h),((x+w)+o),(y+h),col,t,(s+20))
ink(x,(y-o),x,((y+h)+o),col,t,(s+40))
ink((x+w),(y-2),(x+w),((y+h)+o),col,t,(s+60)) end
function hatch(x,y,w,h,col,a,g,s) if a==nil then a=.5 end if g==nil then g=5 end if s==nil then s=1 end c.save()
c.beginPath()
c.rect(x,y,w,h)
c.clip()
do local i=(-h) local k=0 while (i<w) do do line(((x+i)+(jit((s+k))*3)),((y+h)+2),(((x+i)+(h*.55))+(jit(((s+k)+50))*4)),(y-2),col,1.6,a) end i=(i+g)
k=k+1 end end
c.restore() end
function paperBtn(x,y,w,h,s,f,o) if o==nil then o={} end local off=o.off local h_=(not _t(off) and over(x,y,w,h))
box((x+2),(y+4),w,h,"#000",9,(_t(off) and .06 or .2))
box(x,y,w,h,(_t(off) and "#f1f1ec" or (_t(o.on) and "#f6dfb8" or (_t(h_) and "#fff6e6" or "#fff"))),9)
ring((x+3),(y+3),(w-6),(h-6),(_t(off) and "#b9bfd2" or INK),2,7)
txt(s,(x+(w/2)),((y+(h/2))+1),_or(o.z,16),(_t(off) and "#a4abc2" or INK),"center",true)
if not _t(off) then hit(x,y,w,h,f) end end
function shipPic(x,y,n,v,col,a) if col==nil then col=INK end if a==nil then a=1 end local l=((n*PZ)-6) local w=(PZ-10)
c.save()
c.globalAlpha=a
c.translate((x+(PZ/2)),(y+(PZ/2)))
if _t(v) then c.rotate((3.141592653589793/2)) end
c.translate((((-PZ)/2)+3),((-w)/2))
local A=c.globalAlpha local P P=function() c.beginPath()
c.moveTo(0,(w/2))
c.bezierCurveTo(5,(w*.2),13,0,24,0)
c.lineTo((l-7),0)
c.quadraticCurveTo(l,(w*.12),l,(w/2))
c.quadraticCurveTo(l,(w*.88),(l-7),w)
c.lineTo(24,w)
c.bezierCurveTo(13,w,5,(w*.8),0,(w/2))
c.closePath() end
P()
c.fillStyle="#fff"
c.fill()
c.save()
P()
c.clip()
c.strokeStyle=col
c.lineWidth=1.4
c.globalAlpha=(A*.38)
for i=(-w),_ceil(l)-1,5 do do c.beginPath()
c.moveTo(i,w)
c.lineTo((i+(w*.6)),0)
c.stroke() end end
c.restore()
c.globalAlpha=A
c.strokeStyle=col
c.fillStyle="#fff"
c.lineWidth=2.3
P()
c.stroke()
c.lineWidth=1.8
local gun gun=function(gx,d) c.beginPath()
c.moveTo(gx,((w/2)-2))
c.lineTo((gx+(d*13)),((w/2)-2))
c.moveTo(gx,((w/2)+2))
c.lineTo((gx+(d*13)),((w/2)+2))
c.stroke()
c.beginPath()
c.arc(gx,(w/2),5,0,7)
c.fill()
c.stroke() end local cab cab=function(gx,b) c.beginPath()
c.roundRect((gx-(b/2)),(w*.2),b,(w*.6),4)
c.fill()
c.stroke() end local pipe pipe=function(gx) c.beginPath()
c.arc(gx,(w/2),3.4,0,7)
c.fillStyle=col
c.fill()
c.fillStyle="#fff" end
if (n==1) then cab(20,12) else gun(25,(-1))
cab((((PZ*n)*.5)+((n==2) and 6 or 0)),((n>2) and 26 or 18))
pipe((((PZ*n)*.5)+((n==2) and 6 or 0)))
if (n>2) then pipe((((PZ*n)*.5)+20))
gun((l-15),1) end
if (n>3) then gun(((PZ*1.25)+6),(-1)) end end
c.restore() end
function plane(x,y,s,col,r) if col==nil then col=INK end if r==nil then r=0 end c.save()
c.translate(x,y)
c.rotate(r)
c.scale(s,s)
c.strokeStyle=col
c.fillStyle="#fff"
c.lineWidth=2
c.lineJoin="round"
for _,p in _of({[0]={[0]={[0]=(-4),(-4),n=2},{[0]=(-12),(-26),n=2},{[0]=(-3),(-26),n=2},{[0]=9,(-4),n=2},n=4},{[0]={[0]=(-4),4,n=2},{[0]=(-12),26,n=2},{[0]=(-3),26,n=2},{[0]=9,4,n=2},n=4},{[0]={[0]=(-20),(-3),n=2},{[0]=(-27),(-11),n=2},{[0]=(-21),(-11),n=2},{[0]=(-13),(-3),n=2},n=4},{[0]={[0]=(-20),3,n=2},{[0]=(-27),11,n=2},{[0]=(-21),11,n=2},{[0]=(-13),3,n=2},n=4},n=4}) do do c.beginPath()
_each(p,function(q,i) if _t(i) then do return c.lineTo(_u(_cat(q))) end else do return c.moveTo(_u(_cat(q))) end end end)
c.closePath()
c.fill()
c.stroke() end end
c.beginPath()
c.ellipse(0,0,25,5.5,0,0,7)
c.fill()
c.stroke()
c.beginPath()
c.arc(12,0,2.6,0,7)
c.stroke()
c.restore() end
function armPic(k,x,y,s,col) if s==nil then s=1 end if col==nil then col=INK end if (k=="bomb") then plane(x,(y-3),(s*.85),col,(-.25))
for _,d in _of({[0]=(-8),6,n=2}) do do circ((x+(d*s)),(y+(21*s)),(3.5*s),PEN) end end end
if (k=="scout") then plane((x-(6*s)),(y+(5*s)),(s*.62),col,(-.25))
hoop((x+(15*s)),(y-(9*s)),(8*s),PEN,2.4)
line((x+(21*s)),(y-(3*s)),(x+(27*s)),(y+(4*s)),PEN,3) end
if (k=="torp") then c.save()
c.translate(x,y)
c.scale(s,s)
box((-22),(-6),38,12,"#fff",6)
ring((-22),(-6),38,12,PEN,2.4,6)
line((-22),(-7),(-27),(-10),PEN,2.4)
line((-22),7,(-27),10,PEN,2.4)
line((-22),0,(-29),0,PEN,2.4)
for i=0,2 do do hoop(((-36)-(i*6)),(3-(i*3)),2,col,1.5) end end
c.restore() end
if (k=="aa") then line((x-(3*s)),(y+(2*s)),(x+(18*s)),(y-(17*s)),col,(4*s))
line((x+(4*s)),(y+(7*s)),(x+(25*s)),(y-(11*s)),col,(4*s))
circ((x-(4*s)),(y+(7*s)),(9*s),"#fff")
hoop((x-(4*s)),(y+(7*s)),(9*s),col,2.4)
line((x-(18*s)),(y+(19*s)),(x+(12*s)),(y+(19*s)),col,3.4) end
if (k=="mine") then for i=0,7 do do line(x,y,(x+((_cos((i*.785))*15)*s)),(y+((_sin((i*.785))*15)*s)),col,2.4) end end
circ(x,y,(10*s),"#fff")
hoop(x,y,(10*s),col,2.4)
circ((x-(3*s)),(y-(3*s)),(2.4*s),col) end end
function shipCells(s) do return _from(s.n,function(_,i) do return ((((s.y+_if(_t(s.v),i,0))*10)+s.x)+(_t(s.v) and 0 or i)) end end) end end
function fits(l,s) if ((((s.x<0) or (s.y<0)) or ((s.x+(_t(s.v) and 1 or s.n))>10)) or ((s.y+(function() if _t(s.v) then return s.n end return 1 end)())>10)) then do return false end end
for _,o in _of(l) do do if ((o==s) or (o.x>9)) then goto c55 end
for _,a in _of(shipCells(s)) do do for _,b in _of(shipCells(o)) do do if ((_abs(((a%10)-(b%10)))<2) and (_abs((_i((a/10))-_i((b/10))))<2)) then do return false end end end end end end end ::c55:: end
do return true end end
function fleet() do while true do do local l={n=0}
local ok=true
for _,n in _of(FLEET) do do local s local k=0
repeat do s={n=n,v=(R()<.5),x=ri(0,9),y=ri(0,9),hits=0} end until not (not _t(fits(l,s)) and ((function() k=k+1 return k end)()<300))
if (k>=300) then ok=false
do break end end
_push(l,s) end end
if _t(ok) then do return l end end end end end end
local side side=function(l) do return {l=l,sh=_zero(100),see=_set(),aa={n=0},mine=_set(),inv={bomb=0,torp=0,scout=0},more=0} end end
game({id="sea",name="Морський бій",lv=1,arms=true,vs="pc",meet=function(self) local q=self.s[0]
net.send((_s((_s((_s((_s((_s("f").._s(_join(_map(q.l,function(s) do return _join({[0]=s.n,(_t(s.v) and 1 or 0),s.x,s.y,n=4}) end end),";")))).._s("|"))).._s(_join(_map(q.aa,function(a) do return a.r end end))))).._s("|"))).._s(_join(_cat(q.mine))))) end,got=function(self,t) if (t=="bye") then if (not _t(self.res) and (self.step>1)) then self.gone=true
self.res=1 end
do return end end
if (t=="on") then self:meet()
do return end end
local d=_slice(t,1)
if _starts(t,"f") then local p=_split(d,"|") local q=side(_map(_split(p[0],";"),function(s) local a=_split(s,",")
do return {n=_n(a[0]),v=(a[1]=="1"),x=_n(a[2]),y=_n(a[3]),hits=0} end end))
for _,a in _of(_split(p[1],",")) do do if (a~="") then _push(q.aa,{r=_n(a)}) end end end
for _,m in _of(_split(p[2],",")) do do if (m~="") then _add(q.mine,_n(m)) end end end
self.s[1]=q
self.step=2
self.turn=(_t(net.first) and 0 or 1)
self.wait=.5
self.say=(_t(self.turn) and (_s("Стріляє ").._s(net.who)) or "Твій постріл") else _push(self.inq,_split(d,",")) end end,help="Тягни кораблі на поле, клік по кораблю повертає. Потім обери техніку й починай. Влучив: стріляєш ще.",start=function(self) if _t(net) then net.stop() end
self.inq={n=0}
self.gone=false
self.s={[0]=side(_map(FLEET,function(n,i) do return {n=n,v=false,x=TRAY[i][0],y=TRAY[i][1],hits=0} end end)),side(fleet()),n=2}
self.step=0
self.pts=100
self.turn=0
self.wait=0
self.res=nil
self.drag=nil
self.use=nil
self.an=nil
self.say="Розстав свій флот"
self.shots=0
local b=self.s[1]
if _t(self.arms) then local p=pick({[0]={bomb=2,torp=1,scout=1,aa=1,mine=3},{bomb=1,torp=3,scout=1,aa=0,mine=4},{bomb=1,torp=2,scout=1,aa=1,mine=4},{bomb=2,torp=2,scout=0,aa=1,mine=3},n=4})
for _,k in _of({[0]="bomb","torp","scout",n=3}) do do b.inv[k]=p[k] end end
if _t(p.aa) then _push(b.aa,{r=ri(0,8)}) end
local e=_filter(_cat(_keys({n=100})),function(i) do return not _t(self:at(b,i)) end end)
while (_size(b.mine)<p.mine) do do _add(b.mine,pick(e)) end end end end,at=function(self,q,i) do return _find(q.l,function(s) do return ((s.x<10) and _has(shipCells(s),i)) end end) end end,cell=function(self,t,i) local q=self.s[t] local sh=q.sh
if _t(sh[i]) then do return 0 end end
local s=self:at(q,i) local X=((BX[t]+((i%10)*PZ))+19) local Y=((BY+(_i((i/10))*PZ))+19)
if not _t(s) then if _in(q.mine,i) then sh[i]=3
boom(X,Y,24,{[0]=INK,PEN,MARK,n=3},150,0,.6)
do return 3 end end
sh[i]=1
do return 1 end end
sh[i]=2
boom(X,Y,14,{[0]=PEN,MARK,n=2},110,0,.5)
if ((function() s.hits=s.hits+1 return s.hits end)()>=s.n) then s.dead=true
for _,a in _of(shipCells(s)) do do for dx=(-1),1 do do for dy=(-1),1 do do local x=((a%10)+dx) local y=(_i((a/10))+dy)
if (((((x>=0) and (y>=0)) and (x<10)) and (y<10)) and not _t(sh[((y*10)+x)])) then sh[((y*10)+x)]=1 end end end end end end end end
do return 2 end end,go=function(self,t,k,i) local me=self.s[(1-t)]
if ((k~="shot") and not ((self.vs=="net") and not _t(t))) then if not _t(me.inv[k]) then do return end end
me.inv[k]=me.inv[k]-1 end
if (_t(t) and (self.vs=="net")) then net.send((_s((_s((_s("g").._s(k))).._s(","))).._s(i))) end
if not _t(t) then self.use=self.use else self.shots=self.shots+1 end
local x=(i%10) local y=_i((i/10)) local q=self.s[t]
local end_=x local down=nil
if ((k=="bomb") or (k=="scout")) then local rows=((k=="bomb") and {[0]=y,(y+1),n=2} or {[0]=(y-1),y,(y+1),n=3})
down=_find(q.aa,function(a) do return (not _t(a.used) and _some(rows,function(r) do return ((r==a.r) or (r==(a.r+1))) end end)) end end) end
if (k=="torp") then end_=0
while (((end_<9) and not (_t(self:at(q,((y*10)+end_))) and not _t(q.sh[((y*10)+end_)]))) and not (_in(q.mine,((y*10)+end_)) and not _t(q.sh[((y*10)+end_)]))) do do end_=end_+1 end end end
self.an={t=t,k=k,i=i,p=0,down=down,end_=end_,d=({shot=.3,bomb=1.1,scout=1,torp=(.35+(end_*.09))})[k]}
self.use=nil end,done=function(self) local t=self.an.t local k=self.an.k local i=self.an.i local down=self.an.down local end_=self.an.end_ local q=self.s[t] local x=(i%10) local y=_i((i/10)) local foe if (self.vs=="net") then foe=net.who else foe="Комп'ютер" end local who=(_t(t) and "" or (_s(foe).._s(": ")))
self.an=nil
local r={n=0} local msg=""
if _t(down) then down.used=true
msg=(_t(t) and "ППО збило твій літак" or "Твоє ППО збило літак") else if (k=="scout") then local n=0
for a=(-1),1 do do for b=(-1),1 do do local X=(x+a) local Y=(y+b)
if ((((X<0) or (Y<0)) or (X>9)) or (Y>9)) then goto c71 end
local j=((Y*10)+X)
if _t(self:at(q,j)) then if not _t(q.sh[j]) then _add(q.see,j)
n=n+1 end else if (not _t(q.sh[j]) and not _in(q.mine,j)) then q.sh[j]=1 end end end ::c71:: end end end
self.say=(_t(t) and (_t(n) and (_s("Розвідник знайшов цілей: ").._s(n)) or "Тут порожньо") or (_s(foe).._s(" розвідав твоє поле")))
self.wait=.8
do return end else if (k=="bomb") then for _,_v in _of({[0]={[0]=0,0,n=2},{[0]=1,0,n=2},{[0]=0,1,n=2},{[0]=1,1,n=2},n=4}) do local a=_v[0] local b=_v[1] do _push(r,self:cell(t,((((y+b)*10)+x)+a))) end end else if (k=="torp") then for a=0,end_ do do _push(r,self:cell(t,((y*10)+a))) end end else _push(r,self:cell(t,i)) end end end end
local h=_len(_filter(r,function(v) do return (v==2) end end)) local m=(_has(r,3) and (k=="shot"))
if _every(q.l,function(s) do return s.dead end end) then self.res=(_t(t) and 1 or 2)
do return end end
if not _t(msg) then msg=(_t(h) and (_s(who).._s(((h>1) and (_s("влучань: ").._s(h)) or "влучив"))) or (_t(m) and (_s((_s(who).._s("міна! "))).._s((_t(t) and (_s(foe).._s(" стріляє двічі")) or "Ти стріляєш двічі"))) or (_s(who).._s("мимо")))) end
if _t(m) then q.more=q.more+1 end
local me=self.s[(1-t)]
if _t(h) then self.wait=.7 else if ((me.more>0) and not _t(m)) then me.more=me.more-1
msg=(_s(msg).._s(", але є ще постріл"))
self.wait=.7 else self.turn=(_t(t) and 1 or 0)
self.wait=.9 end end
self.say=cap(msg) end,think=function(self) local q=self.s[0] local sh=q.sh local me=self.s[1] local op op=function(i) do return not _t(sh[i]) end end
local seen=_filter(_cat(q.see),op)
local hurt=_filter(_cat(_keys({n=100})),function(i) do return ((sh[i]==2) and not _t((self:at(q,i)).dead)) end end)
if (_t(_len(hurt)) and (_t(self.lv) or (R()<.6))) then local l={n=0} local ln=(_len(hurt)>1) local hz=(function() local q_=ln if _t(q_) then return (_i((hurt[0]/10))==_i((hurt[1]/10))) end return q_ end)()
for _,h in _of(hurt) do do for _,_v in _of({[0]={[0]=1,0,n=2},{[0]=(-1),0,n=2},{[0]=0,1,n=2},{[0]=0,(-1),n=2},n=4}) do local dx=_v[0] local dy=_v[1] do if (_t(ln) and (function() if _t(hz) then return _t(dy) else return _t(dx) end end)()) then goto c75 end
local X=((h%10)+dx) local Y=(_i((h/10))+dy)
if (((((X>=0) and (Y>=0)) and (X<10)) and (Y<10)) and _t(op(((Y*10)+X)))) then _push(l,((Y*10)+X)) end end ::c75:: end end end
if _t(_len(l)) then local s=_filter(l,function(i) do return _in(q.see,i) end end)
do return {[0]="shot",pick(_if(_t(_len(s)),s,l)),n=2} end end end
if _t(_len(seen)) then do return {[0]="shot",pick(seen),n=2} end end
local free=_filter(_cat(_keys({n=100})),op) local w=_zero(100)
for _,s in _of(q.l) do do if not _t(s.dead) then for v=0,1 do do for i=0,99 do do if (((_t(v) and _i((i/10)) or (i%10))+s.n)>10) then goto c78 end
local z=_from(s.n,function(_,k) do return (i+(k*(_t(v) and 10 or 1))) end end)
if _every(z,op) then for _,k in _of(z) do do w[k]=w[k]+1 end end end end ::c78:: end end end end end end
local inv=_filter(_slice(ARMK,0,3),function(k) do return me.inv[k] end end)
if (_t(_len(inv)) and (R()<({[0]=.18,.32,.45,n=3})[self.lv])) then local k=pick(inv)
local b=nil
for n=0,59 do do local x if (k=="scout") then x=ri(1,8) else x=ri(0,8) end local y if (k=="scout") then y=ri(1,8) else y=ri(0,8) end local i=((y*10)+x)
local v=R()
if (k=="torp") then for a=0,9 do do v=(v+(w[((y*10)+a)]/3)) end end else for a=0,1 do do for d=0,1 do do v=(v+w[((i+a)+(d*10))]) end end end end end
if (not _t(b) or (v>b[0])) then b={[0]=v,i,n=2} end end end
do return {[0]=k,b[1],n=2} end end
if (self.lv<2) then do return {[0]="shot",pick(free),n=2} end end
local t=free[0]
for _,i in _of(free) do do if ((w[i]+(R()*.5))>w[t]) then t=i end end end
do return {[0]="shot",t,n=2} end end,paper=function(self) box(0,48,W,(H-48),"#fcfcf7")
do local x=22 while (x<W) do do line(x,48,x,H,"#bfe0ee",1.6,.9) end x=(x+PZ) end end
do local y=(BY-(PZ*2)) while (y<H) do do line(0,y,W,y,"#bfe0ee",1.6,.9) end y=(y+PZ) end end
hoop(330,592,38,"#a8713f",5,.13)
hoop(333,594,35,"#a8713f",2,.12)
line(0,90,W,90,PEN,2,.75) end,field=function(self,t,show) local q=self.s[t] local x=BX[t] local y=BY
for i=0,9 do do txt((i+1),((x+(i*PZ))+19),(y-14),16,INK,"center",true)
txt(_chars("АБВГДЕЖЗИК")[i],(x-15),((y+(i*PZ))+20),16,INK,"center",true) end end
if (_t(t) and (self.step==2)) then c.save()
c.globalAlpha=.1
c.translate((x+190),(y+190))
for i=0,7 do do c.rotate((3.141592653589793/4))
poly({[0]={[0]=0,(-(_t((i%2)) and 165 or 105)),n=2},{[0]=17,(-20),n=2},{[0]=0,0,n=2},n=3},INK,.13)
poly({[0]={[0]=0,(-(_t((i%2)) and 165 or 105)),n=2},{[0]=(-17),(-20),n=2},{[0]=0,0,n=2},n=3},INK,.07) end end
c.restore()
hoop((x+190),(y+190),120,INK,2,.12) end
if (_t(show) or _t(self.res)) then for _,a in _of(q.aa) do do hatch(x,(y+(a.r*PZ)),(PZ*10),(PZ*2),(_t(a.used) and "#9aa3b8" or MARK),.33,8,(a.r+(t*9)))
armPic("aa",((x+(PZ*10))-20),((y+(a.r*PZ))+PZ),.62,(_t(a.used) and "#9aa3b8" or INK)) end end else for _,a in _of(q.aa) do do if _t(a.used) then hatch(x,(y+(a.r*PZ)),(PZ*10),(PZ*2),"#9aa3b8",.3,9,a.r) end end end end
for _,s in _of(q.l) do do if ((s~=self.drag) and (function() if (s.x<10) then return ((_t(show) or _t(s.dead)) or _t(self.res)) else return true end end)()) then local col=(_t(s.dead) and "#8d3b36" or ((_t(t) and not _t(s.dead)) and INK2 or INK))
shipPic((x+(s.x*PZ)),(y+(s.y*PZ)),s.n,s.v,col,(_t(s.dead) and .8 or ((_t(t) and not _t(s.dead)) and .45 or 1))) end end end
if (_t(show) or _t(self.res)) then for _,m in _of(q.mine) do do if (q.sh[m]~=3) then armPic("mine",((x+((m%10)*PZ))+19),((y+(_i((m/10))*PZ))+19),.85) end end end end
for i=0,99 do do local X=((x+((i%10)*PZ))+19) local Y=((y+(_i((i/10))*PZ))+19) local v=q.sh[i]
if (v==1) then circ((X+(jit(i)*3)),(Y+(jit((i+9))*3)),3.6,INK,.8) end
if (v==3) then armPic("mine",X,Y,.8,PEN)
hoop(X,Y,17,PEN,2,.6) end
if (v==2) then ink((X-12),(Y-12),(X+12),(Y+12),PEN,3.4,i)
ink((X+12),(Y-12),(X-12),(Y+12),PEN,3.4,(i+5)) else if ((_t(t) and not _t(v)) and _in(q.see,i)) then hatch((X-18),(Y-18),36,36,MARK,.85,6,i) end end end end
inkBox(x,y,(PZ*10),(PZ*10),INK,2.6,((t*100)+3)) end,draw=function(self,dt) self:paper()
box(0,0,W,48,T.win)
local X=tabs(16,10,{[0]={[0]=true,"З технікою",n=2},{[0]=false,"Класика",n=2},n=2},self.arms,function(k) self.arms=k
self:start() end)
if _t(net) then X=tabs((X+10),10,{[0]={[0]="pc","Комп'ютер",n=2},{[0]="net","З другом",n=2},n=2},self.vs,function(k) self.vs=k
self:start() end) end
if (self.vs=="pc") then tabs((X+10),10,{[0]={[0]=0,"Легко",n=2},{[0]=1,"Звичайно",n=2},{[0]=2,"Важко",n=2},n=3},self.lv,function(k) self.lv=k
self:start() end) end
btn((W-116),10,100,30,"Заново",function() do return self:start() end end,{on=true})
txt(self.say,60,70,18,INK,"left",true)
local me=self.s[0]
self:field(0,true)
if (self.step==0) then self:dock(me) else if (self.step==1) then self:shop(me) else if (self.step==3) then for i=0,7 do do local a=((now*3)-(i*.35))
circ((706+(_cos(a)*46)),(300+(_sin(a)*46)),(8-(i*.8)),INK,(1-(i*.11))) end end
txt("Чекаю на друга",706,390,19,INK,"center",true) else self:battle(dt) end end end
sparks(dt)
if _t(self.res) then end_((_t(self.gone) and "Друг вийшов" or ((self.res==1) and "Перемога!" or "Твій флот потонув")),(_s("Твоїх ходів: ").._s(self.shots)),function() do return self:start() end end,"Ще бій",(self.res==1)) end end,dock=function(self,me) local d=self.drag
if _t(d) then local g=self:spot(d)
if _t(g) then local o={[0]=d.x,d.y,n=2}
do local q_=g d.x=q_[0] d.y=q_[1] end
local ok=fits(me.l,d)
hatch((BX[0]+(g[0]*PZ)),(BY+(g[1]*PZ)),((_t(d.v) and 1 or d.n)*PZ),((function() if _t(d.v) then return d.n end return 1 end)()*PZ),(_t(ok) and "#4fa56a" or PEN),.6,6)
do local q_=o d.x=q_[0] d.y=q_[1] end end
shipPic((mx-self.gr[0]),(my-self.gr[1]),d.n,d.v,INK,.8) end
local all=_every(me.l,function(s) do return (s.x<10) end end)
if not _t(all) then txt("Корабель на полі: клік повертає його",516,((BY+(PZ*7))+38),14,INK2) end
paperBtn(516,540,150,46,"Авто",function() me.l=fleet()
self.say="Флот готовий" end)
paperBtn(720,540,176,46,(_t(self.arms) and "Далі" or "У бій!"),function() do return self:next() end end,{on=all,off=not _t(all),z=19}) end,spot=function(self,d) local x=_round((((mx-self.gr[0])-BX[0])/PZ)) local y=_round((((my-self.gr[1])-BY)/PZ))
if ((((x>=0) and (y>=0)) and ((x+(_t(d.v) and 1 or d.n))<=10)) and ((y+(function() if _t(d.v) then return d.n end return 1 end)())<=10)) then do return {[0]=x,y,n=2} end else do return nil end end end,next=function(self) if ((self.step==0) and _t(self.arms)) then self.step=1
self.say="Обери техніку"
do return end end
if (self.vs=="net") then self.step=3
self.use=nil
self.say=(_s("Чекаю на друга. Хай теж обере «З другом»").._s((_t(self.arms) and ", з технікою" or ", класику")))
net.seek((_t(self.arms) and "a" or "c"))
do return end end
self.step=2
self.use=nil
self.say="Твій постріл" end,shop=function(self,me) local q=self.pts
txt((_s("Лишилось очок: ").._s(q)),896,70,18,(_t(q) and INK or PEN),"right",true)
box(590,63,110,14,"#fff",7)
if _t(q) then box(590,63,_max(14,((110*q)/100)),14,"#8fbf5f",7) end
ring(590,63,110,14,INK,2,7)
_each(ARMK,function(k,i) local a=ARMS[k] local x=516 local y=(112+(i*81)) local def=((k=="aa") or (k=="mine")) local n if (k=="aa") then n=_len(me.aa) else n=(function() if (k=="mine") then return _size(me.mine) end return me.inv[k] end)() end local can=((q>=a[1]) and (n<a[2])) local on=(self.use==k)
box((x+2),(y+4),380,74,"#000",9,.14)
box(x,y,380,74,(_t(on) and "#f6dfb8" or "#fff"),9)
ring((x+3),(y+3),374,68,(_t(on) and MARK or INK2),2,7)
armPic(k,(x+42),(y+36),.95)
txt(a[0],(x+86),(y+24),17,INK,"left",true)
txt((_t(on) and "Клацни на своєму полі" or a[3]),(x+86),(y+50),13.5,(_t(on) and PEN or INK2))
txt((_s(a[1]).._s(" оч.")),(x+262),(y+24),14,(_t(can) and INK2 or "#b0b6c8"))
txt((_s((_s(n).._s("/"))).._s(a[2])),(x+326),(y+25),17,INK,"center",true)
paperBtn((x+336),(y+38),34,28,(_t(def) and "▸" or "+"),function() if _t(def) then if _t(on) then self.use=nil else self.use=k end else me.inv[k]=me.inv[k]+1
self.pts=(self.pts-a[1]) end end,{off=(not _t(can) and not _t(on)),z=17,on=on})
paperBtn((x+296),(y+38),34,28,"−",function() if (k=="aa") then _pop(me.aa) else if (k=="mine") then _del(me.mine,_pop(_cat(me.mine))) else me.inv[k]=me.inv[k]-1 end end
self.pts=(self.pts+a[1]) end,{off=not _t(n),z=17}) end)
if (_t(self.use) and _t(over(BX[0],BY,380,380))) then local x=_i(((mx-BX[0])/PZ)) local y=_i(((my-BY)/PZ))
if (self.use=="aa") then hatch(BX[0],(BY+(_min(8,y)*PZ)),380,76,MARK,.6,7) else armPic("mine",((BX[0]+(x*PZ))+19),((BY+(y*PZ))+19),.85,(_t(self:at(me,((y*10)+x))) and PEN or INK)) end end
paperBtn(60,540,130,46,"Назад",function() self.step=0
self.use=nil
self.say="Розстав свій флот"
if _t(_size(me.mine)) then self.pts=(self.pts+(5*_size(me.mine)))
_wipe(me.mine) end end)
paperBtn(720,540,176,46,"У бій!",function() do return self:next() end end,{on=true,z=19}) end,battle=function(self,dt) self:field(1,false)
local me=self.s[0] local pc=self.s[1] local a=self.an local mine=((not _t(self.turn) and not _t(a)) and not _t(self.res))
local y=(BY+190)
poly((_t(self.turn) and {[0]={[0]=494,(y-24),n=2},{[0]=494,(y+24),n=2},{[0]=466,y,n=2},n=3} or {[0]={[0]=466,(y-24),n=2},{[0]=466,(y+24),n=2},{[0]=494,y,n=2},n=3}),(_t(self.turn) and PEN or "#8fbf5f"))
if (_t(mine) and _t(over(BX[1],BY,380,380))) then local x=_i(((mx-BX[1])/PZ)) local v=_i(((my-BY)/PZ))
local u=self.use
if (u=="bomb") then hatch((BX[1]+(_min(8,x)*PZ)),(BY+(_min(8,v)*PZ)),76,76,PEN,.7,7) else if (u=="scout") then hatch((BX[1]+((cl(x,1,8)-1)*PZ)),(BY+((cl(v,1,8)-1)*PZ)),114,114,MARK,.7,7) else if (u=="torp") then hatch(BX[1],(BY+(v*PZ)),380,38,PEN,.55,7) else ring(((BX[1]+(x*PZ))+2),((BY+(v*PZ))+2),34,34,PEN,3,5) end end end end
if _t(a) then a.p=(a.p+(dt/a.d))
local X=((BX[a.t]+((a.i%10)*PZ))+19) local Y=((BY+(_i((a.i/10))*PZ))+19) local p=_min(1,a.p)
if (a.k=="shot") then circ(X,(Y-((1-p)*70)),(4+(8*(1-p))),INK) else if (a.k=="torp") then local x=((BX[a.t]-20)+(((a.end_*PZ)+30)*p))
armPic("torp",x,Y,.72) else local ox=((a.k=="bomb") and 19 or 0) local x=((BX[a.t]-60)+((((X+ox)-BX[a.t])+60)*p))
local yy=(Y+ox)
if (_t(a.down) and (p>.65)) then if not _t(a.hit_) then a.hit_=true
boom(x,yy,18,{[0]=PEN,MARK,"#999",n=3},120) end
yy=(yy+((p-.65)*130))
c.globalAlpha=(1-((p-.65)*2.4)) end
plane(x,yy,.95,INK,((_t(a.down) and (p>.65)) and ((p-.65)*3) or 0))
c.globalAlpha=1 end end
if (a.p>=1) then self:done() end else if not _t(self.res) then if (self.wait>0) then self.wait=(self.wait-dt) else if _t(self.turn) then if (self.vs=="net") then if _t(_len(self.inq)) then local z=_shift(self.inq)
self:go(0,z[0],_n(z[1])) end else local z=self:think()
self:go(0,z[0],z[1]) end end end end end
if _t(self.arms) then _each({[0]="bomb","torp","scout",n=3},function(k,i) local x=(516+(i*128)) local n=me.inv[k] local on=(self.use==k)
box((x+2),530,120,76,"#000",9,.14)
box(x,526,120,76,(_t(on) and "#f6dfb8" or (_t(n) and "#fff" or "#f1f1ec")),9)
ring((x+3),529,114,70,(_t(on) and MARK or (_t(n) and INK or "#c3c8d6")),2,7)
armPic(k,(x+48),562,.8,(_t(n) and INK or "#b7bdce"))
txt(n,(x+100),582,20,(_t(n) and INK or "#b7bdce"),"center",true)
if (_t(n) and _t(mine)) then hit(x,526,120,76,function() if _t(on) then self.use=nil else self.use=k end
if _t(self.use) then self.say=ARMS[k][3] else self.say="Твій постріл" end end) end end) else _each(pc.l,function(s,i) local x=(516+({[0]=0,96,96,200,200,200,290,290,290,290,n=10})[i]) local y=(526+({[0]=0,0,34,0,26,52,0,20,40,60,n=10})[i])
box(x,y,(s.n*18),13,(_t(s.dead) and PEN or "#fff"),5,(_t(s.dead) and .5 or 1))
ring(x,y,(s.n*18),13,INK2,1.6,5) end) end
_each({[0]=me,n=1},function() local x=60
_each(me.l,function(s) local w=(s.n*15)
box(x,540,w,14,(_t(s.dead) and PEN or "#8fbf5f"),5,.75)
ring(x,540,w,14,INK,1.6,5)
x=(x+(w+7)) end) end)
txt("Мій флот",60,574,14,INK2) end,down=function(self,X,Y,b) local me=self.s[0]
if (self.step==0) then local g=_find(me.l,function(s) do return ((((X>=(BX[0]+(s.x*PZ))) and (Y>=(BY+(s.y*PZ)))) and (X<(BX[0]+((s.x+(_t(s.v) and 1 or s.n))*PZ)))) and (Y<(BY+((s.y+(function() if _t(s.v) then return s.n end return 1 end)())*PZ)))) end end)
if _t(self.drag) then do return end end
if not _t(g) then do return end end
if (b==2) then self:spin(g)
do return end end
self.drag=g
self.gr={[0]=((X-BX[0])-(g.x*PZ)),((Y-BY)-(g.y*PZ)),n=2}
self.st={[0]=X,Y,n=2}
do return end end
if (self.step==1) then if ((((not _t(self.use) or (X<BX[0])) or (Y<BY)) or (X>=(BX[0]+380))) or (Y>=(BY+380))) then do return end end
local x=_i(((X-BX[0])/PZ)) local y=_i(((Y-BY)/PZ)) local i=((y*10)+x) local k=self.use local a=ARMS[k]
if (k=="mine") then if _in(me.mine,i) then _del(me.mine,i)
self.pts=(self.pts+5) else if ((not _t(self:at(me,i)) and (_size(me.mine)<a[2])) and (self.pts>=5)) then _add(me.mine,i)
self.pts=(self.pts-5) end end
if ((_size(me.mine)>=a[2]) or (self.pts<5)) then self.use=nil end else local r=_min(8,y)
if _some(me.aa,function(q) do return (_abs((q.r-r))<2) end end) then self.say="Тут уже стоїть ППО"
do return end end
_push(me.aa,{r=r})
self.pts=(self.pts-a[1])
if ((_len(me.aa)>=a[2]) or (self.pts<a[1])) then self.use=nil end end
do return end end
if (b~=0) then self.use=nil
do return end end
if ((((((_t(self.turn) or _t(self.an)) or _t(self.res)) or (X<BX[1])) or (Y<BY)) or (X>=(BX[1]+380))) or (Y>=(BY+380))) then do return end end
local x=_i(((X-BX[1])/PZ)) local y=_i(((Y-BY)/PZ))
local u=self.use
if not _t(u) then if not _t(self.s[1].sh[((y*10)+x)]) then self:go(1,"shot",((y*10)+x)) end
do return end end
if (u=="bomb") then x=_min(8,x)
y=_min(8,y) end
if (u=="scout") then x=cl(x,1,8)
y=cl(y,1,8) end
self:go(1,u,((y*10)+x)) end,spin=function(self,s) if (s.x>9) then do return end end
local o={[0]=s.x,s.y,s.v,n=3}
s.v=not _t(s.v)
do local d=0 while (d<s.n) do do s.x=(o[0]-(_t(s.v) and 0 or d))
s.y=(o[1]-_if(_t(s.v),d,0))
if _t(fits(self.s[0].l,s)) then self.say="Розстав свій флот"
do return end end end d=d+1 end end
do local q_=o s.x=q_[0] s.y=q_[1] s.v=q_[2] end
self.say="Тут не повернути: заважає край або сусід" end,up=function(self,X,Y,b) local d=self.drag
if (not _t(d) or _t(self.step)) then do return end end
self.drag=nil
if (hyp((X-self.st[0]),(Y-self.st[1]))<6) then self:spin(d)
do return end end
local g=self:spot(d) local o={[0]=d.x,d.y,n=2}
if _t(g) then do local q_=g d.x=q_[0] d.y=q_[1] end
if not _t(fits(self.s[0].l,d)) then do local q_=o d.x=q_[0] d.y=q_[1] end
self.say="Кораблі не можуть торкатися" else self.say=(_every(self.s[0].l,function(s) do return (s.x<10) end end) and "Флот готовий" or "Розстав свій флот") end else local i=_index(self.s[0].l,d)
do local q_=TRAY[i] d.x=q_[0] d.y=q_[1] end
d.v=false end end,key=function(self,k) if ((k=="KeyR") and _t(self.drag)) then self.drag.v=not _t(self.drag.v)
self.gr={[0]=self.gr[1],self.gr[0],n=2} end
if (k=="Backspace") then self.use=nil end end})
return app("Морський бій", 0x2F6CA8)
