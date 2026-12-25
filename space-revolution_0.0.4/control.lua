local C=require("scripts.config")
local W=require("scripts.weapons")
local G=require("scripts.gui")
local function init()
  storage.sr_weapons=storage.sr_weapons or {}
  storage.sr_panels=storage.sr_panels or {}
end
local function index_world()
  init()
  for index in pairs(storage.sr_panels) do local p=game.get_player(index);if p then G.close(p) end end
  for _,surface in pairs(game.surfaces) do
    for _,entity in pairs(surface.find_entities_filtered{name={"sr-thunderhawk","sr-point-breaker","sr-mass-destruction"}}) do W.register(entity) end
  end
end
script.on_init(index_world)
script.on_configuration_changed(index_world)
local function built(event)
  W.register(event.destination or event.entity)
end
for _,name in ipairs({"on_built_entity","on_robot_built_entity","script_raised_built","script_raised_revive","on_space_platform_built_entity","on_entity_cloned"}) do
  if defines.events[name] then script.on_event(defines.events[name],built) end
end
script.on_event(defines.events.on_tick,function(event)
  W.tick(event.tick)
  if event.tick%6==0 then G.refresh() end
end)
script.on_event("sr-open-panel",function(event)
  local p=game.get_player(event.player_index)
  if p then
    if p.gui.screen.sr_panel then G.close(p) else G.open(p,p.selected) end
  end
end)
script.on_event(defines.events.on_gui_click,G.click)
script.on_event(defines.events.on_gui_value_changed,G.slider)
script.on_event(defines.events.on_gui_closed,function(event)
  if event.element and event.element.valid and event.element.name=="sr_panel" then
    local p=game.get_player(event.player_index);if p then G.close(p) end
  end
end)
script.on_event(defines.events.on_player_left_game,function(event)
  local p=game.get_player(event.player_index);if p then G.close(p) end
end)
script.on_event("sr-inspect-cannon",function(event)
  local p=game.get_player(event.player_index)
  if p and p.cursor_stack and not p.cursor_stack.valid_for_read and p.selected and C.weapons[p.selected.name] then
    G.open(p,p.selected)
  end
end)
