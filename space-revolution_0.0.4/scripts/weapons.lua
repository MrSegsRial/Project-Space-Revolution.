local C=require("scripts.config")
local M=require("scripts.beam_math")
local W={}
local function valid(o) return o and o.valid end
local function sound(e,path,operator)
  if path=="sr-warning" or path:find("^sr%-sustain") then
    -- Keep the sound audible while following the beam in remote view.
    for _,player in pairs(game.connected_players) do
      if player==operator then
        player.play_sound{path=path}
      elseif player.surface==e.surface then
        local dx,dy=player.position.x-e.position.x,player.position.y-e.position.y
        local dist=math.sqrt(dx*dx+dy*dy)
        if dist<300 then
          player.play_sound{path=path,volume_modifier=math.min(1,(300-dist)/80)}
        end
      end
    end
  else
    e.surface.play_sound{path=path,position=e.position}
  end
end
local F=require("scripts.effects")
local function enemy_forces(e)
  local f={}
  for _,other in pairs(game.forces) do
    if other.index~=e.force.index and other.name~="neutral" and
       not e.force.get_friend(other) and not e.force.get_cease_fire(other) then
      f[#f+1]=other
    end
  end
  return f
end
local function is_target(e,t)
  return valid(t) and t.surface==e.surface and t.health and t.destructible and t.force.index~=e.force.index and
    t.force.name~="neutral" and not e.force.get_friend(t.force) and not e.force.get_cease_fire(t.force)
end
local function distance2(a,b)
  return (a.x-b.x)^2+(a.y-b.y)^2
end
local function acquire(e,w)
  local forces=enemy_forces(e)
  if #forces==0 then return nil end
  local best,score
  for _,t in pairs(e.surface.find_entities_filtered{position=e.position,radius=w.range,force=forces}) do
    if is_target(e,t) then
      local dist=distance2(e.position,t.position)
      -- Nearest hostile; deterministic tie break by unit number.
      if dist<=w.range^2 and (not best or dist<score or (dist==score and (t.unit_number or 0)<(best.unit_number or 0))) then
        best,score=t,dist
      end
    end
  end
  return best
end
local function start_charge(s,w,tick)
  s.phase="charging";s.deadline=tick+w.charge
  sound(s.entity,s.entity.name.."-charge")
end
function W.register(e)
  if not valid(e) or not C.weapons[e.name] or not e.unit_number then return end
  local old=storage.sr_weapons[e.unit_number]
  if old then
    if not valid(old.coil) then F.clear(old);F.pose(old,C.weapons[e.name]) end
    return
  end
  local s={entity=e,enabled=true,warning_pending=true,phase="idle",heading=0,deadline=0}
  storage.sr_weapons[e.unit_number]=s
  F.pose(s,C.weapons[e.name])
end
function W.warn(s,operator)
  if (s.warning_until or 0)>game.tick then return end
  sound(s.entity,"sr-warning",operator)
  s.warning_until=game.tick+626
end
function W.drain(s)
  if s.phase~="idle" and s.phase~="cooldown" then return end
  s.entity.energy=0
end
function W.restart(s)
  -- Do not cut a one-shot sound in the middle: Factorio positional sound is not stoppable here.
  if s.phase=="charging" or s.phase=="firing" or s.phase=="startup" then return false end
  s.enabled=true;s.warning_pending=true
  s.target=nil
  -- Preserve a running cooldown so restart cannot bypass the 45-second recovery.
  if s.phase~="cooldown" then s.phase="idle" end
  return true
end
function W.toggle(s)
  if s.phase=="charging" or s.phase=="firing" or s.phase=="startup" then return false end
  s.enabled=not s.enabled
  if s.enabled then s.warning_pending=true end
  return true
end
local function beam_endpoints(s,w)
  local e=s.entity
  local muzzle=M.point(e.position,s.heading,w.size*.45)
  local endpoint=M.point(e.position,s.heading,w.range)
  return muzzle,endpoint
end
local function damage(s,w)
  local e=s.entity
  local a,b=beam_endpoints(s,w)
  local half=w.width/2
  local forces=enemy_forces(e)
  if #forces==0 then return end
  local area={{math.min(a.x,b.x)-half,math.min(a.y,b.y)-half},{math.max(a.x,b.x)+half,math.max(a.y,b.y)+half}}
  for _,t in pairs(e.surface.find_entities_filtered{area=area,force=forces}) do
    if is_target(e,t) and M.in_beam(t.position,a,b,w.width) then
      t.damage(w.dps*C.damage_interval/60,e.force,"laser",e)
    end
  end
end
local function track(s,w,tick)
  local e=s.entity
  local next_heading,aimed=M.turn(s.heading,M.heading(e.position,s.target.position),
    w.rotation/21600*(s.phase=="firing" and .28 or 1))
  if next_heading~=s.heading then
    if tick>=(s.motor_until or 0) then
      sound(e,e.name.."-rotate")
      s.motor_until=tick+(w.size==5 and 48 or w.size==9 and 70 or 100)
    end
    s.heading=next_heading
    F.pose(s,w)
  end
  return aimed
end
function W.step(s,tick)
  local e=s.entity
  if not valid(e) then return false end
  local w=C.weapons[e.name]
  if not w then return false end
  if not valid(s.barrel) or not valid(s.coil) then F.pose(s,w) end
  local id=e.unit_number
  local scan=(tick+id)%C.target_interval==0

  if s.phase=="cooldown" then
    if tick<s.deadline then return true end
    s.phase="idle"
  end
  if s.target and (not is_target(e,s.target) or distance2(e.position,s.target.position)>w.range^2) then s.target=nil end
  if s.phase=="idle" then
    if not s.enabled or e.energy<=0 then return true end
    if scan and not s.target then s.target=acquire(e,w) end
    if s.target then
      local aimed=track(s,w,tick)
      if aimed and e.energy>=C.energy(w)*.9999 then
        e.energy=math.max(0,e.energy-C.energy(w))
        if s.warning_pending and w.size==15 then sound(e,"sr-warning");s.warning_until=tick+626 end
        s.warning_pending=false
        start_charge(s,w,tick)
        F.active(s,w,tick)
      end
    end
  elseif s.phase=="startup" or s.phase=="charging" or s.phase=="firing" then
    if scan and not s.target then s.target=acquire(e,w) end
    if s.target then track(s,w,tick) end
    if s.phase=="startup" then start_charge(s,w,tick) end
    if s.phase=="charging" and tick>=s.deadline then
      s.phase="firing";s.deadline=tick+w.fire;s.fire_started=tick
      if w.size~=15 then sound(e,e.name.."-fire") end
    end
    if s.phase=="firing" and tick>=s.deadline then
      s.phase="cooldown";s.deadline=tick+w.cooldown
      F.stop(s,w)
      if w.size==15 then sound(e,"sr-warning");s.warning_until=tick+626 end
      sound(e,e.name.."-shutdown")
    else
      F.active(s,w,tick)
      if s.phase=="firing" then
        local elapsed=tick-s.fire_started
        if w.size==15 and elapsed%60==0 then sound(e,"sr-sustain-"..math.floor(elapsed/60)) end
        if elapsed%C.damage_interval==0 then damage(s,w) end
      end
    end
  end
  return true
end
function W.tick(tick)
  for id,s in pairs(storage.sr_weapons) do
    if not W.step(s,tick) then F.clear(s);storage.sr_weapons[id]=nil end
  end
end
return W
