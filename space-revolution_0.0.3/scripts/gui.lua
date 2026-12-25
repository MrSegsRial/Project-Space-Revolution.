local C=require("scripts.config")
local W=require("scripts.weapons")
local G={}
local function valid(x) return x and x.valid end
function G.close(p)
  local frame=p.gui.screen.sr_panel
  if frame then frame.destroy() end
  storage.sr_panels[p.index]=nil
end
local function clock_of(e)
  local i=e.get_module_inventory()
  if i and i.valid and #i>0 and i[1].valid_for_read then
    return tonumber(i[1].name:match("^sr%-clock%-(%d+)$")) or 100
  end
  return 100
end
local function set_clock(e,percent)
  local i=e.get_module_inventory()
  if not i or not i.valid or #i==0 then return false end
  -- Never delete unfamiliar modules inserted by an external mod.
  if i[1].valid_for_read and not i[1].name:match("^sr%-clock%-%d+$") then return false end
  i[1].clear()
  if percent>100 then i[1].set_stack{name="sr-clock-"..percent,count=1} end
  return true
end
local function update(p,e)
  local frame=p.gui.screen.sr_panel
  if not valid(frame) or not valid(e) then G.close(p);return end
  if C.machines[e.name] then
    local m=C.machines[e.name];local percent=clock_of(e);local speed,power=C.clock(percent)
    frame.sr_value.caption=string.format("%d%%  |  Crafting speed %.2fx  |  Active power %.2f MW",percent,m.speed*speed,m.power*power/1000000)
  else
    local s=storage.sr_weapons[e.unit_number];if not s then G.close(p);return end
    local w=C.weapons[e.name]
    frame.sr_value.caption=string.format("%s | %s | %.1fs remaining",s.enabled and "ONLINE" or "OFFLINE",s.phase:upper(),math.max(0,(s.deadline-game.tick)/60))
    frame.sr_energy.caption=string.format("Stored energy: %.2f / %.2f GJ",e.energy/1e9,C.energy(w)/1e9)
    frame.sr_toggle.caption=s.enabled and "Disable" or "Enable"
    local locked=s.phase=="charging" or s.phase=="firing" or s.phase=="startup"
    frame.sr_toggle.enabled=not locked
    frame.sr_restart.enabled=not locked
  end
end
function G.open(p,e)
  if not valid(e) or e.force~=p.force or (not C.machines[e.name] and not C.weapons[e.name]) then return end
  G.close(p)
  if C.weapons[e.name] then W.register(e) end
  storage.sr_panels[p.index]=e
  local frame=p.gui.screen.add{type="frame",name="sr_panel",caption=e.localised_name,direction="vertical"}
  frame.auto_center=true
  frame.add{type="label",name="sr_value",caption=""}
  if C.machines[e.name] then
    frame.add{type="slider",name="sr_clock",minimum_value=100,maximum_value=500,value=clock_of(e),value_step=25,discrete_slider=true,discrete_values=true}
    frame.add{type="label",caption="No wear. No maintenance. More electricity."}
  else
    frame.add{type="label",name="sr_energy",caption=""}
    frame.add{type="button",name="sr_toggle",caption="Disable"}
    frame.add{type="button",name="sr_restart",caption=e.name=="sr-mass-destruction" and "Restart (re-arm startup warning)" or "Restart"}
    frame.add{type="label",caption="Automatic hostile targeting • allied entities protected"}
  end
  frame.add{type="button",name="sr_close",caption="Close"}
  p.opened=frame
  update(p,e)
end
function G.click(event)
  local p=game.get_player(event.player_index)
  local el=event.element;if not p or not valid(el) then return end
  if el.name=="sr_close" then G.close(p);return end
  local e=storage.sr_panels[p.index]
  if not valid(e) or e.force~=p.force then return end
  local s=storage.sr_weapons[e.unit_number]
  if s and el.name=="sr_toggle" then W.toggle(s);update(p,e)
  elseif s and el.name=="sr_restart" then W.restart(s);update(p,e) end
end
function G.slider(event)
  local p=game.get_player(event.player_index)
  local el=event.element;if not p or not valid(el) or el.name~="sr_clock" then return end
  local e=storage.sr_panels[p.index]
  if not valid(e) or not C.machines[e.name] or e.force~=p.force then return end
  local value=math.max(100,math.min(500,25*math.floor(el.slider_value/25+.5)))
  if not set_clock(e,value) then p.print("Overclock slot occupied by an incompatible module.") end
  update(p,e)
end
function G.refresh()
  for index,e in pairs(storage.sr_panels) do
    local p=game.get_player(index)
    if p and p.connected then update(p,e) end
  end
end
return G
