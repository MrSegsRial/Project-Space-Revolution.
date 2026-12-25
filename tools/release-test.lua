-- Scenario control.lua. No modifications to the release mod.
script.on_init(function()
  local surface=game.surfaces[1]
  local function build(name,x,y,force)
    return assert(surface.create_entity{name=name,position={x+.5,y+.5},force=force or "player",raise_built=true})
  end
  for _,name in ipairs({"sr-age-of-steel","sr-thunderhawk","sr-point-breaker","sr-mass-destruction"}) do
    local tech=game.forces.player.technologies[name]
    tech.researched=true
    for _,effect in pairs(tech.prototype.effects) do
      if effect.type=="unlock-recipe" then assert(game.forces.player.recipes[effect.recipe].enabled) end
    end
  end
  storage.tests={}
  for i,name in ipairs({"sr-thunderhawk","sr-point-breaker","sr-mass-destruction"}) do
    local x=(i-2)*114
    local g=build(name,x,10)
    local offset=({4,6,9})[i]
    build("substation",x+offset,10)
    local power=build("electric-energy-interface",x+offset+3,10)
    power.electric_buffer_size=5e9
    power.power_production=1e8
    local a,b,c=build("steel-chest",x,-10,"enemy"),build("steel-chest",x,-16,"enemy"),build("steel-chest",x,-6)
    storage.tests[i]={g=g,a=a,b=b,c=c,hp=c.health}
  end
end)
script.on_event(defines.events.on_tick,function(ev)
  for i,q in ipairs(storage.tests) do
    if ev.tick==60 then log("GRID "..i.." "..q.g.energy);assert(q.g.energy>0) end
    if ev.tick%500==0 then log("POWER "..i.." "..q.g.energy) end
    if not q.a.valid and not q.first then
      q.first=ev.tick
      assert(not q.b.valid)
      log("PIERCE "..i.." "..ev.tick)
    end
    if ev.tick==3200 then assert(q.first and q.c.valid and q.c.health==q.hp) end
  end
  if ev.tick==3200 then script.finish_test(true) end
end)
