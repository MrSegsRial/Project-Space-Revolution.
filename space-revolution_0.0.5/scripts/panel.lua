local C=require("scripts.config")
local W=require("scripts.weapons")
local P={}
local tiers={
  [5]={"I",{.34,.83,1},"Single beam"},
  [9]={"II",{.8,.62,1},"Twin rails"},
  [15]={"III",{1,.45,.32},"Heavy beam"}
}
local function label(parent,text,name,color)
  local l=parent.add{type="label",caption=text,name=name}
  if color then l.style.font_color=color;l.style.font="default-bold" end
  return l
end
local function row(parent,name)
  local r=parent.add{type="flow",name=name,direction="horizontal"}
  r.style.vertical_align="center"
  r.style.horizontal_spacing=10
  return r
end
local function stretch(parent)
  parent.add{type="empty-widget"}.style.horizontally_stretchable=true
end
local function gauge(parent,name,color)
  local bar=parent.add{type="progressbar",name=name,value=0}
  bar.style.horizontally_stretchable=true
  bar.style.color=color
end
local function button(parent,name,text,tip,style)
  local b=parent.add{type="button",name=name,caption=text,tooltip=tip,style=style or "button"}
  b.style.width=204
end
function P.build(frame,e)
  local w=C.weapons[e.name]
  local tier=tiers[w.size]
  local accent=tier[2]
  local body=frame.add{type="frame",style="inside_shallow_frame",name="console",direction="vertical"}
  body.style.padding=14
  local head=row(body,"head")
  local icon=head.add{type="sprite",sprite="item/"..e.name}
  icon.style.size=60
  local id=head.add{type="flow",direction="vertical"}
  label(id,"TIER "..tier[1].."   /   "..tier[3]:upper(),nil,accent)
  label(id,"Unit #"..e.unit_number.."    •    "..w.size.." × "..w.size.." tiles")
  stretch(head)
  label(head,"","status",accent)
  body.add{type="line"}
  local energy=row(body,"energy")
  label(energy,"INTERNAL BUFFER",nil,accent)
  stretch(energy)
  label(energy,"","amount")
  gauge(body,"buffer",accent)
  local phase=row(body,"cycle")
  label(phase,"","sr_state")
  stretch(phase)
  label(phase,"","remaining")
  gauge(body,"progress",{1,.73,.29})
  body.add{type="line"}
  local grid=body.add{type="table",column_count=4}
  grid.style.horizontal_spacing=12
  grid.style.vertical_spacing=4
  local function spec(key,value)
    label(grid,key).style.width=92
    label(grid,value,nil,accent).style.width=89
  end
  spec("Range",w.range.." tiles");spec("Charge",w.charge/60 .." s")
  spec("Beam width",w.width.." tiles");spec("Fire",w.fire/60 .." s")
  spec("Laser DPS",tostring(w.dps));spec("Recovery",w.cooldown/60 .." s")
  spec("Grid input",w.power/1e6 .." MW");spec("Traverse",w.rotation.."°/s")
  spec("Firing turn",string.format("%.2f°/s",w.rotation*.28));spec("Base health",tostring(w.health))
  body.add{type="line"}
  local ops=row(body,"power")
  button(ops,"sr_toggle","Disable","Pause automatic firing. The buffer still charges.")
  button(ops,"sr_restart","Restart","Reacquire targets and re-arm the Tier III warning. Recovery still applies.","confirm_button")
  local aux=row(body,"aux")
  button(aux,"sr_warn","Play warning","Play the full siren for you and nearby players. Does not fire.")
  button(aux,"sr_drain","Drain buffer","Click twice to discard stored energy. Grid charging resumes immediately.","red_button")
  local manual=body.add{type="button",name="sr_manual",caption="Manual control",tooltip="Lock camera to cannon. Aim with [control=sr-point]. Fire with [control=sr-aim]. Exit with [control=sr-leave]."}
  manual.style.horizontally_stretchable=true
  label(body,"","hint")
end
function P.update(body,e,s)
  local w=C.weapons[e.name]
  local capacity=C.energy(w)
  local fraction=math.min(1,e.energy/capacity)
  local scale=capacity>=1e9 and 1e9 or 1e6
  body.energy.amount.caption=string.format("%.2f / %.2f %s   •   %.1f%%",e.energy/scale,capacity/scale,scale==1e9 and "GJ" or "MJ",fraction*100)
  body.buffer.value=fraction
  local left=math.max(0,s.deadline-game.tick)
  local duration=({charging=w.charge,firing=w.fire,cooldown=w.cooldown})[s.phase]
  local locked=s.phase~="idle" and s.phase~="cooldown"
  body.head.status.caption=s.enabled and "[color=green]ONLINE[/color]" or "[color=orange]OFFLINE[/color]"
  body.cycle.sr_state.caption=duration and s.phase:upper() or (not s.enabled and "STANDBY" or fraction<.9999 and "RECHARGING" or "READY")
  body.cycle.remaining.caption=duration and string.format("%.1f s remaining",left/60) or "Automatic targeting"
  body.progress.value=duration and math.max(0,1-left/duration) or 0
  body.sr_manual.caption=s.operator and "Manual control active" or "Take manual control"
  body.sr_manual.enabled=s.enabled and not s.operator
  body.power.sr_toggle.caption=s.enabled and "Disable" or "Enable"
  body.power.sr_toggle.enabled=not locked
  body.power.sr_restart.enabled=not locked
  local aux=body.aux
  local alarm=(s.warning_until or 0)-game.tick
  aux.sr_warn.enabled=alarm<=0
  aux.sr_warn.caption=alarm>0 and string.format("Warning   %.1f s",alarm/60) or "Play warning"
  local armed=(body.tags.confirm or 0)>game.tick and not locked
  aux.sr_drain.enabled=not locked and e.energy>0
  aux.sr_drain.caption=armed and "Confirm drain" or "Drain buffer"
  body.hint.caption=armed and "Click again within 3 s to discard stored energy." or
    locked and "Power controls locked until discharge ends." or
    (body.tags.notice or 0)>game.tick and body.tags.message or "Drain empties the buffer once. Grid input stays on."
end
function P.click(body,s,p,name)
  local message
  if name=="sr_warn" then W.warn(s,p)
  elseif name=="sr_toggle" then W.toggle(s)
  elseif name=="sr_restart" then
    if W.restart(s) then message="Restarted. Any remaining recovery time still applies." end
  elseif name=="sr_drain" then
    if (body.tags.confirm or 0)<=game.tick then body.tags={confirm=game.tick+180};return end
    W.drain(s);message="Buffer drained. Grid charging can resume."
  else return end
  body.tags=message and {message=message,notice=game.tick+180} or {}
end
return P
