-- Append to a disposable development copy of control.lua only.
local function check(t)
  local surface=game.surfaces[1]
  if not storage.check then
    settings.global["sr-effects"]={value=script.test_arg or "HIGH"}
    for i=0,18 do assert(helpers.is_valid_sound_path("sr-sustain-"..i)) end
    for name in pairs(C.weapons) do
      for frame=0,63 do
        for _,kind in ipairs({"barrel","coil"}) do
          assert(helpers.is_valid_sprite_path(name.."-"..kind.."-"..frame))
        end
      end
      for _,fx in ipairs({"charge","fire","rotate","shutdown"}) do
        assert(helpers.is_valid_sound_path(name.."-"..fx))
      end
    end
    for _,name in ipairs({"sr-warning"}) do assert(helpers.is_valid_sound_path(name)) end
    for name in pairs(C.machines) do
      local m=assert(surface.create_entity{name=name,position={120,10},force="player"})
      local slot=m.get_module_inventory()[1]
      for pct=125,500,25 do
        assert(slot.set_stack{name="sr-clock-"..pct,count=1})
        assert(math.abs(m.crafting_speed-C.machines[name].speed*pct/100)<.001)
      end
      m.destroy()
    end
    storage.check={};storage.start=t
    for i,name in ipairs({"sr-thunderhawk","sr-point-breaker","sr-mass-destruction"}) do
      local x=(i-2)*60+.5
      local function spawn(id,y,force)
        return assert(surface.create_entity{name=id,position={x,y+.5},force=force or "player",raise_built=true})
      end
      local gun=spawn(name,20)
      local w=C.weapons[name]
      gun.energy=C.energy(w)
      local a,b,friend=spawn("steel-chest",0,"enemy"),spawn("steel-chest",-6,"enemy"),spawn("steel-chest",4)
      local s=assert(storage.sr_weapons[gun.unit_number])
      local player=assert(game.get_player(1))
      G.open(player,gun)
      local body=player.gui.screen.sr_panel.console
      local function click(el) G.click{element=el,player_index=1} end
      assert(body.buffer.value>.999)
      click(body.aux.sr_warn)
      assert(not body.aux.sr_warn.enabled and s.warning_until==game.tick+626)
      click(body.power.sr_toggle);assert(not s.enabled)
      click(body.power.sr_restart);assert(s.enabled and s.warning_pending)
      click(body.aux.sr_drain);assert(gun.energy>0)
      click(body.aux.sr_drain);assert(gun.energy==0 and body.buffer.value==0)
      gun.energy=C.energy(w)
      G.close(player)
      log("PANEL PASS "..name)
      s.heading=.026
      storage.check[i]={gun=gun,a=a,b=b,friend=friend,hp=friend.health,s=s}
      if i==1 then
        local machine=spawn("sr-crusher",32)
        machine.set_recipe("sr-crush-iron")
        local inv=machine.get_module_inventory()
        assert(inv[1].set_stack{name="sr-clock-500",count=1})
        log("CHECK crafting speed "..machine.crafting_speed)
        assert(machine.crafting_speed==10)
        local p=game.get_player(1)
        if p then
          G.open(p,machine)
          local slider=p.gui.screen.sr_panel.sr_clock
          slider.slider_value=250
          G.slider{element=slider,player_index=1}
          assert(machine.crafting_speed==5)
          G.close(p);G.open(p,gun);G.close(p)
          log("CHECK GUI")
        end
      end
    end
  end
  for i,q in ipairs(storage.check) do
    local s=q.s
    local w=C.weapons[q.gun.name]
    if q.phase~=s.phase then
      log("CHECK "..i.." "..s.phase.." "..t)
      if s.phase=="charging" then
        local player=game.get_player(1)
        G.open(player,q.gun)
        local body=player.gui.screen.sr_panel.console
        assert(not body.power.sr_restart.enabled and not body.aux.sr_drain.enabled)
        G.close(player)
        q.charge=t
        assert(not W.restart(s))
      elseif s.phase=="firing" then
        assert(t-q.charge==w.charge)
        q.fire=t
      elseif s.phase=="cooldown" then
        assert(t-q.fire==w.fire and s.deadline==t+w.cooldown)
        assert(not q.a.valid and not q.b.valid and q.friend.valid and q.friend.health==q.hp)
        local player=game.get_player(1)
        G.open(player,q.gun)
        local button=player.gui.screen.sr_panel.console.power.sr_restart
        assert(button.enabled)
        G.click{element=button,player_index=1}
        assert(s.phase=="cooldown" and s.deadline==t+w.cooldown and s.warning_pending)
        G.close(player)
        q.cool=t
      elseif q.cool then
        assert(t-q.cool==w.cooldown)
        q.done=true
      end
      q.phase=s.phase
    end
  end
  if t-storage.start==5500 then
    for _,q in ipairs(storage.check) do assert(q.done) end
    assert(settings.global["sr-effects"].value==script.test_arg)
    log("CHECK PASS "..settings.global["sr-effects"].value)
    script.finish_test(true)
  end
end
script.on_nth_tick(1,function(ev) check(ev.tick) end)
