-- Append to a disposable control.lua instead of integration.lua.
script.on_nth_tick(1,function(ev)
  local t=ev.tick
  local p=game.get_player(1)
  local surface=game.surfaces[1]
  if t==0 then
    local function make(name,x,y,force)
      return assert(surface.create_entity{name=name,position={x+.5,y+.5},force=force,raise_built=true})
    end
    local gun=make("sr-mass-destruction",0,0,"player")
    local s=storage.sr_weapons[gun.unit_number]
    gun.energy=C.energy(C.weapons[gun.name])
    G.open(p,gun)
    G.click{element=p.gui.screen.sr_panel.console.sr_manual,player_index=p.index}
    assert(s.operator==p.index and p.centered_on==gun)
    storage.test={gun=gun,s=s,tree=make("tree-01",2,-23,"neutral"),rock=make("big-rock",-2,-30,"neutral"),
      inside=make("steel-chest",7,-18,"enemy"),outside=make("steel-chest",8,-25,"enemy"),
      ally=make("steel-chest",0,-15,"player"),far=make("steel-chest",0,-399,"enemy")}
    storage.test.planted=make("tree-01",2,-36,"neutral")
    W.protect(storage.test.planted)
    storage.test.beyond=make("steel-chest",0,-402,"enemy")
    storage.test.cliff=assert(surface.create_entity{name="cliff",position={0,-42},cliff_orientation="west-to-east"})
    A.aim(p,{x=.5,y=-20},true)
    log("CAMERA LOCKED")
  end
  local q=storage.test
  if t==30 then
    assert(q.s.phase=="idle" and p.centered_on==q.gun)
    A.aim(p,{x=.5,y=-20})
  elseif t==1240 then
    assert(q.s.phase=="firing")
    for _,key in ipairs({"inside","far","tree","rock","cliff"}) do assert(not q[key].valid,key) end
    assert(q.planted.valid and q.beyond.valid and q.outside.valid and q.ally.valid)
    log("COLLATERAL AND WIDTH PASS")
    A.aim(p,{x=20,y=0})
  elseif t==1300 then
    assert(math.abs(q.s.heading-9.9*.28/360)<.0002)
    G.click{player_index=1,element=p.gui.top.sr_gunner.sr_release}
    assert(not q.s.operator and not p.gui.top.sr_gunner and not p.centered_on)
    log("MANUAL PASS")
    script.finish_test(true)
  end
end)
