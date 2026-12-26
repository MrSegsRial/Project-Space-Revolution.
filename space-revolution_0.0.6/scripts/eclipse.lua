-- Mass Destruction only. All objects expire without callbacks or changes to solar time.
local M=require("scripts.beam_math")
local E={}
local sin,cos,pi=math.sin,math.cos,math.pi
local function hot(a) return {a,.29*a,.048*a,a} end
local function red(a) return {.96*a,.033*a,.012*a,a} end
local function white(a) return {a,.89*a,.61*a,a} end
local function line(surface,a,b,color,width,life)
  rendering.draw_line{surface=surface,from=a,to=b,color=color,width=width,time_to_live=life}
end
local function ring(surface,p,r,c,width,life)
  rendering.draw_circle{surface=surface,target=p,radius=r,color=c,filled=false,width=width,time_to_live=life}
end
local function light(surface,p,r,strength,life)
  rendering.draw_light{sprite="utility/light_medium",surface=surface,target=p,color={1,.14,.035},
    intensity=strength,scale=r,minimum_darkness=0,time_to_live=life}
end
local function ease(x) return x*x*(3-2*x) end
-- One veil per viewer. Simultaneous cannons cannot stack to a black screen.
local function veil(p,power,tick)
  local x,y=p.position.x,p.position.y
  local opacity=.59*power
  rendering.draw_rectangle{surface=p.surface,players={p.index},left_top={x-900,y-900},right_bottom={x+900,y+900},
    filled=true,color={opacity*.112,opacity*.006,opacity*.017,opacity},time_to_live=3}
  -- Windblown ash in world coordinates, including away from the gun.
  local u,v=math.floor(x/20),math.floor(y/20)
  for i=u-5,u+5 do
    for j=v-3,v+3 do
      local seed=i*151+j*67
      local phase=(tick*.0027+seed*.72343)%1
      local f=(i+phase)*20
      local g=j*20+sin(seed*14.31)*9-8*phase+sin(phase*8+seed)*.64
      local a=power*sin(pi*phase)^2
      rendering.draw_line{surface=p.surface,players={p.index},from={f,g},to={f+.33,g-.12},
        color=seed%3==0 and hot(a) or {.28*a,.22*a,.2*a,a},width=2+seed%4,time_to_live=3}
    end
  end
end
local function fallout(s,t)
  local e=s.entity
  local surface=e.surface
  local f=1-t/600
  local p=e.position
  if t<150 then
    local r=1+t*1.52
    for i=1,3 do ring(surface,p,r*i/3,red((1-t/150)*.56),30/i,3) end
  end
  for i=1,32 do
    local d=10+15*i
    local q=M.point(p,s.heading,d)
    local a=f*(.65+.3*sin(i+t*.041))
    light(surface,q,2,a,3)
    for j=1,3 do
      local h=(t*.007+i*.31+j*.732)%1
      local x=q.x+sin(i*37+j*9)*10+h*3
      local y=q.y-h*9+cos(i*3+j)*8
      line(surface,{x,y},{x+.09,y-.36},hot(a*sin(h*pi)),4,3)
    end
    if (t+3*i)%87==0 and t<390 then surface.create_trivial_smoke{name="smoke",position=q} end
  end
end
function E.sky(tick)
  if tick%3~=0 then return end
  local levels={}
  for _,s in pairs(storage.sr_weapons) do
    local e=s.entity
    if e.valid and e.name=="sr-mass-destruction" then
      local k=e.surface.index
      local level=0
      if s.phase=="charging" then
        level=ease(math.max(0,math.min(1,1-(s.deadline-tick)/1200)))
      elseif s.phase=="firing" then
        level=.86+.075*sin((tick-s.fire_started)*.042)
      elseif s.eclipse_end then
        local t=tick-s.eclipse_end
        if t<600 then
          level=.84*ease(1-t/600)
          fallout(s,t)
        else s.eclipse_end=nil end
      end
      if level>0 then levels[k]=math.max(levels[k] or 0,level) end
    end
  end
  for _,p in pairs(game.connected_players) do
    local level=levels[p.surface.index]
    if level then veil(p,level,tick) end
  end
end
-- A forked lightning leader with a broad red penumbra and a white-hot center.
local function bolt(surface,p,q,seed,power,life)
  local last=p
  local dx,dy=q.x-p.x,q.y-p.y
  for j=1,15 do
    local u=j/15
    local z=sin(u*pi)*(.054*sin(j*23.81+seed)+.026*cos(j*67.4+seed*3))
    local nextp={x=p.x+dx*u-dy*z,y=p.y+dy*u+dx*z}
    line(surface,last,nextp,red(.38*power),18,life)
    line(surface,last,nextp,white(power),3,life)
    if j%4==0 then
      local fork={x=nextp.x+dx*.08+dy*z*2,y=nextp.y+dy*.08-dx*z*2}
      line(surface,nextp,fork,hot(.73*power),3,life)
      line(surface,fork,{fork.x+dx*.07-dy*z,fork.y+dy*.07+dx*z},red(.74*power),2,life)
    end
    last=nextp
  end
end
local function collapse(surface,a,t,p,life,detail)
  local strength=.12+.88*p
  local radius=1.1+5.8*p^2
  light(surface,a,3+8*p,strength,life)
  for j=1,3 do
    local f=(t/180+j/3)%1
    ring(surface,a,radius+35*(1-f)^2,red(.58*strength*sin(pi*f)),4+9*f,life)
  end
  -- Curving streams of cinders fall inward; acceleration increases near the horizon.
  for i=1,48+detail*36 do
    local u=(i*.61803+t/168)%1
    local function orbit(f)
      local angle=i*.3819+.62*f^3+t*.0008
      local r=radius+(1-f^2)*(13+27*(.5+.5*sin(i*34.55)))
      return M.point(a,angle,r)
    end
    local alpha=sin(u*pi)*strength
    line(surface,orbit(u),orbit(u+.014),i%5==0 and white(alpha) or hot(alpha),2+i%7,life)
  end
  for i=1,detail+1 do
    local k=math.floor(t/15)+i*17
    local q=M.point(a,k*.618,24+13*cos(k*43))
    bolt(surface,q,a,k,(.3+.58*sin((t%15)*pi/15))*strength,life)
  end
  for j=8,1,-1 do
    ring(surface,a,radius+j*.24,red(strength*.33),j*14,life)
  end
  rendering.draw_circle{surface=surface,target=a,radius=radius,color={.006,.001,.004,1},filled=true,time_to_live=life}
  ring(surface,a,radius,white(strength),6,life)
  -- Broken, tilted accretion belt crossing the dark core.
  for j=1,96 do
    local function belt(u)
      local x=radius*2.24*cos(u)
      return {x=a.x+x,y=a.y+radius*.34*sin(u)-x*.24}
    end
    local u=j*pi/48+t*.018
    local k=(.55+.42*sin(u*5-t*.13))*strength
    line(surface,belt(u),belt(u+.07),red(k),17,life)
    line(surface,belt(u),belt(u+.07),white(k),4,life)
  end
end
function E.active(e,a,b,t,firing,ratio,life,detail)
  local surface=e.surface
  if not firing then collapse(surface,a,t,ratio,life,detail);return end
  local dx,dy=b.x-a.x,b.y-a.y
  local length=math.sqrt(dx*dx+dy*dy)
  local function path(u,h)
    return {x=a.x+dx*u-h*dy/length,y=a.y+dy*u+h*dx/length}
  end
  light(surface,a,12,1,life)
  light(surface,b,16,1,life)
  if t<144 then
    local f=t/144
    for j=1,4 do ring(surface,a,1+f*(64+j*18),hot(.85*(1-f)),36/j,life) end
  end
  -- Tearing plasma sheath, broken by branching discharges along the whole ray.
  for i=1,24 do
    local u=(i-.5)/24
    local side=i%2==0 and 1 or -1
    light(surface,path(u,0),5,.96,life)
    if i%(3-detail)==0 then
      local k=math.floor((t+i*3)/18)
      local reach=17+12*(.5+.5*sin(k+i))
      bolt(surface,path(u,side*6),path(u-.016,reach*side),i*43+k,.82,life)
    end
    if (t+6*i)%36==0 then
      local q=path(u,side*9)
      surface.create_trivial_smoke{name="smoke-fast",position=q}
      rendering.draw_sprite{sprite="sr-scorch",target=q,surface=surface,x_scale=4.5,y_scale=3.2,
        tint={.7,.51,.44,.67},render_layer="decals",time_to_live=900}
    end
  end
  -- A sustained column and falling molten fragments at the terminal impact.
  for i=1,9 do
    local x=b.x+sin(i*43+t*.031)*i
    line(surface,{x,b.y},{x+i-4,b.y-50+sin(i+t*.065)*13},red(.22),120-i*11,life)
  end
  for i=1,45+detail*25 do
    local u=(t/115+i*.618)%1
    local function drift(f)
      return {b.x+f*52*sin(i*73),b.y-f*(54+22*sin(i*98))+78*f*f}
    end
    line(surface,drift(u),drift(u+.021),hot(1-u),4+i%9,life)
  end
end
return E
