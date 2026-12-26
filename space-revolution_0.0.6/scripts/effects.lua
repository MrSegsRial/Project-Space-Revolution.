local Eclipse=require("scripts.eclipse")
local M=require("scripts.beam_math")
local F={}
local function valid(o) return o and o.valid end
local function style()
  local setting=settings.global["sr-effects"].value
  if setting=="LOW" then return 6,0 end
  if setting=="ULTRA" then return 1,2 end
  return 2,1
end
local function tint(c,a)
  return {r=c.r*a,g=c.g*a,b=c.b*a,a=a}
end
function F.clear(s)
  for _,key in ipairs({"barrel","coil"}) do
    if valid(s[key]) then s[key].destroy() end
    s[key]=nil
  end
  s.frame=nil
end
function F.pose(s,w)
  local e=s.entity
  local index=math.floor(s.heading*64+.5)
  local frame=index%64
  -- Interpolate only the residual angle between adjacent orthographic views.
  local delta=(s.heading-index/64)%1
  for _,key in ipairs({"barrel","coil"}) do
    local obj=s[key]
    if not valid(obj) then
      obj=rendering.draw_sprite{surface=e.surface,sprite=e.name.."-"..key.."-"..frame,
        target={type="entity",entity=e,offset={0,-.1664*w.size}},
        visible=key=="barrel",render_layer=key=="barrel" and "higher-object-above" or "entity-info-icon"}
      s[key]=obj
    elseif frame~=s.frame then obj.sprite=e.name.."-"..key.."-"..frame end
    obj.orientation=delta
  end
  s.frame=frame
end
local function muzzle(s,w)
  local a=M.point(s.entity.position,s.heading,w.size*.647)
  a.y=a.y-w.size*.1664
  return a
end
local function sprite(e,id,pos,col,x,y,angle,life,layer)
  rendering.draw_sprite{sprite="sr-"..id,target=pos,surface=e.surface,tint=col,
    x_scale=x,y_scale=y,orientation=angle,time_to_live=life,render_layer=layer or "light-effect"}
end
local function line(e,a,b,c,width,life)
  rendering.draw_line{surface=e.surface,from=a,to=b,color=c,width=width,time_to_live=life}
end
local function arc(e,a,b,c,seed,width,life)
  local p=a
  local dx,dy=b.x-a.x,b.y-a.y
  for j=1,6 do
    local k=j==6 and 0 or math.sin(seed+j*17.17)*.122
    local q={x=a.x+dx*j/6-dy*k,y=a.y+dy*j/6+dx*k}
    line(e,p,q,c,width,life)
    p=q
  end
end
local function scorch(e,p,w)
  sprite(e,"scorch",p,{1,1,1,.62},w*.58,w*.38,0,480,"decals")
end
local white={r=1,g=.97,b=.92,a=1}
local function halo(e,p,c,r,life)
  for j=6,1,-1 do
    rendering.draw_circle{surface=e.surface,target=p,radius=r*j/6,filled=true,
      color=j==1 and white or tint(c,.035+1.45/(j*j)),time_to_live=life}
  end
end
local function filaments(e,a,b,c,d,t,life,detail)
  local dx,dy=b.x-a.x,b.y-a.y
  local length=math.sqrt(dx*dx+dy*dy)
  local function point(f,h)
    return {x=a.x+dx*f-h*dy/length,y=a.y+dy*f+h*dx/length}
  end
  -- Travelling waves. Twin helices wrap the rails, plasma branches crawl on tier III.
  local n=math.ceil(length/(detail==2 and 1.35 or 2.4))
  for strand=1,(d==5 and 1 or d==10 and 2 or 3) do
    local prev=a
    for j=1,n do
      local f=j/n
      local phase=f*length*.48-t*.19+strand*math.pi
      local wobble=math.sin(phase)
      if d~=10 then wobble=wobble+.64*math.sin(j*73.2+t*.69+strand*4) end
      local h=d*.31*wobble*math.min(1,f*20,(1-f)*20)
      local q=point(f,h)
      line(e,prev,q,tint(c,.51),d*4,life)
      line(e,prev,q,tint(white,.72),d*.68,life)
      if detail==2 and (j+strand*5+math.floor(t/3))%17==0 then
        arc(e,q,point(f-.04,h*2.6),c,t+j,d*.42,life)
      end
      prev=q
    end
  end
  for k=1,4+detail*4 do
    local f=(k*.618+t*.013)%1
    local h=d*.48*math.sin(k*31+t*.045)
    line(e,point(f,h),point(math.min(f+.026,1),h),white,d*.79,life)
  end
end
function F.active(s,w,tick)
  local step,detail=style()
  local firing=s.phase=="firing"
  local elapsed=firing and tick-s.fire_started or tick-s.deadline+w.charge
  if elapsed%step~=0 then return end
  local life=math.min(step,s.deadline-tick)
  local e,c,d=s.entity,w.color,w.width
  local ratio=firing and 1 or elapsed/w.charge
  local pulse=.8+.2*math.sin(tick*.36)
  local a=muzzle(s,w)
  local b=M.point(e.position,s.heading,w.range)
  local gain=(.18+.82*ratio)*pulse
  s.coil.visible=true
  s.coil.color={gain,gain,gain,gain}
  local size=d*(.14+.68*ratio)*pulse
  if w.size~=15 or firing then halo(e,a,c,w.size==15 and size*.38 or size,life) end
  if detail>0 and elapsed%6==0 then
    for j=1,detail do
      local start=M.point(a,s.heading+.5,.36*w.size)
      start=M.point(start,s.heading+(j==1 and .25 or -.25),.12*w.size)
      arc(e,start,a,c,tick+j,d*.8,math.min(6,s.deadline-tick))
    end
  end
  if w.size==15 then
    Eclipse.active(e,a,b,elapsed,firing,ratio,life,detail)
  end
  if not firing then return end
  local angle=(M.heading(a,b)-.25)%1
  -- A narrow throat expands to the beam envelope beyond the physical muzzle.
  local function beam(color,width)
    local p=a
    for i=1,8 do
      local f=(w.size*1.7/w.range)*i/8
      local q={x=a.x+(b.x-a.x)*f,y=a.y+(b.y-a.y)*f}
      line(e,p,q,color,width*(.19+.81*i/8),life)
      p=q
    end
    line(e,p,b,color,width,life)
  end
  for j=7,1,-1 do
    beam(tint(c,.033+1.1/(j*j)),d*(16+j*6)*(.85+.15*pulse))
  end
  halo(e,b,c,d*.85,life)
  if detail>0 then filaments(e,a,b,c,d,elapsed,life,detail) end
  -- A compression front travels down the barrel axis, followed by an expanding impact ring.
  if w.size==15 then
    local u=(elapsed%42)/42
    local front={x=a.x+(b.x-a.x)*u,y=a.y+(b.y-a.y)*u}
    halo(e,front,c,d*(.5+.42*math.sin(u*math.pi)),life)
    for j=0,2 do
      local r=((elapsed+j*16)%48)/48
      rendering.draw_circle{surface=e.surface,target=b,radius=d*(.3+1.55*r),filled=false,
        width=4+12*(1-r),color=tint(c,.8*(1-r)),time_to_live=life}
    end
  end
  -- Radial ejecta at the impact, independently phased by particle.
  for k=1,8+detail*8 do
    local u=(elapsed/24+k*.381966)%1
    local theta=(k*.618+math.floor(elapsed/24+k*.381966)*.17)%1
    local r=d*(1-(1-u)^2)*1.68
    line(e,M.point(b,theta,r),M.point(b,theta,r+d*.2*(1-u)),tint(white,1-u),d*.77,life)
  end
  if w.size==9 then
    for _,side in ipairs({-.25,.25}) do
      local heading=angle+.25+side
      line(e,M.point(a,heading,1.35),M.point(b,heading,1.35),white,16,life)
    end
  else
    beam(white,d*(w.size==15 and 10 or 7))
  end
  if detail==2 and elapsed%6==0 then
    local p=M.point(a,s.heading,4*d)
    arc(e,a,p,white,tick*.93,d*.6,math.min(6,s.deadline-tick))
  end
  if elapsed%(detail==2 and 18 or 36)==0 then
    local p=M.point(e.position,s.heading,w.size+(w.range-w.size)*((elapsed*7%101)/101))
    scorch(e,p,d)
    if detail>0 then e.surface.create_trivial_smoke{name="smoke-fast",position=p} end
  end
end
function F.stop(s,w)
  local e=s.entity
  if w.size==15 then s.eclipse_end=game.tick end
  s.coil.visible=false
  local a=muzzle(s,w)
  local _,detail=style()
  halo(e,a,w.color,w.width,9)
  scorch(e,M.point(e.position,s.heading,w.range),w.width)
  for j=-detail,detail do
    e.surface.create_trivial_smoke{name="smoke",position=M.point(a,s.heading+.25,j*w.width*.18)}
  end
end
return F
