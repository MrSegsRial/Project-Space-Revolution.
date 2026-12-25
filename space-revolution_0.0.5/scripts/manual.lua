local M=require("scripts.beam_math")
local C=require("scripts.config")
local A={}
local function hud(p)
  return p.gui.top.sr_gunner
end
function A.release(index)
  local s=storage.sr_operators[index]
  if not s then return end
  local p=game.get_player(index)
  storage.sr_operators[index]=nil
  s.operator=nil;s.aim=nil;s.request=nil
  if p then
    if hud(p) then hud(p).destroy() end
    if p.controller_type==defines.controllers.remote then
      if not s.entity.valid or p.centered_on==s.entity then p.centered_on=nil end
      if not s.was_remote then p.exit_remote_view() end
    end
  end
  s.was_remote=nil
end
function A.enter(p,s)
  if s.operator and s.operator~=p.index then p.print("Another gunner has control.");return end
  if not s.enabled then p.print("Enable the cannon first.");return end
  A.release(p.index)
  s.was_remote=p.controller_type==defines.controllers.remote
  p.centered_on=s.entity
  if p.centered_on~=s.entity then p.print("Remote camera unavailable.");return end
  storage.sr_operators[p.index]=s
  s.operator=p.index;s.target=nil;s.aim=s.heading
  local bar=p.gui.top.add{type="frame",name="sr_gunner",direction="horizontal"}
  bar.add{type="label",caption=s.entity.localised_name,style="heading_2_label"}
  bar.add{type="label",name="sr_readout",caption="Manual control"}
  bar.add{type="label",caption={"","[control=sr-point]  Aim    [control=sr-aim]  Fire"}}
  bar.add{type="button",name="sr_release",caption="Exit",tooltip={"","[control=sr-leave]".. "  Return to automatic targeting"}}
end
function A.aim(p,pos,point_only)
  local s=storage.sr_operators[p.index]
  if not s or not s.entity.valid or p.centered_on~=s.entity or p.force~=s.entity.force then return end
  local a=s.entity.position
  if (pos.x-a.x)^2+(pos.y-a.y)^2<.25 then return end
  s.aim=M.heading(a,pos)
  if s.phase=="idle" then s.request=not point_only end
end
function A.tick(tick)
  for index,s in pairs(storage.sr_operators) do
    local e=s.entity
    local p=game.get_player(index)
    if not e.valid or not p or not p.connected or p.force~=e.force or not s.enabled or
       p.controller_type~=defines.controllers.remote or p.surface~=e.surface then
      A.release(index)
    else
      if p.centered_on~=e then p.centered_on=e end
      if tick%4==0 then
        local w=C.weapons[e.name]
        local status=s.phase=="idle" and (s.request and "ARMED" or "HOLD") or s.phase:upper()
        hud(p).sr_readout.caption=string.format("%s   %.0f%%   %.1fs",status,e.energy/C.energy(w)*100,math.max(0,s.deadline-tick)/60)
        for _,h in ipairs({s.aim,s.heading}) do
          rendering.draw_line{surface=e.surface,players={index},from=e.position,to=M.point(e.position,h,w.range),
            color=h==s.aim and {1,.81,.21,.8} or w.color,width=2,dash_length=.8,gap_length=.4,time_to_live=4}
        end
      end
    end
  end
end
return A
