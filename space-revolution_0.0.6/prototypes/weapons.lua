local C=require("scripts.config")
local root="__space-revolution__/"
data:extend{{type="item-subgroup",name="sr-beam-weapons",group="combat",order="z[space-revolution]"}}
local names={"sr-thunderhawk","sr-point-breaker","sr-mass-destruction"}
local cost={
  {{"sr-reinforced-steel",100},{"sr-tungsten-carbide",40},{"advanced-circuit",50},{"accumulator",20}},
  {{"sr-thunderhawk",2},{"sr-stainless-steel",250},{"sr-titanium-alloy",150},{"processing-unit",150},{"accumulator",100}},
  {{"sr-point-breaker",2},{"sr-tungsten-carbide",1000},{"sr-titanium-alloy",1000},{"processing-unit",500},{"accumulator",500},{"low-density-structure",250}}
}
for i,name in ipairs(names) do
  local w=C.weapons[name]
  local short=name:sub(4)
  local n=({512,768,1024})[i]
  local barrel=({288,448,672})[i]
  local span=w.size*17/10.5*32
  local icon=root.."graphics/"..short.."-icon.png"
  for frame=0,63 do
    for _,kind in ipairs({"barrel","coil"}) do
      local id=short.."-"..kind.."-"..frame
      local size=kind=="coil" and barrel/2 or barrel
      data:extend{{type="sprite",name="sr-"..id,filename=root.."graphics/"..id..".png",
        width=size,height=size,scale=span/size,draw_as_glow=kind=="coil"}}
    end
  end
  do
    for _,suffix in ipairs({"-rotate","-shutdown"}) do
      data:extend{{type="sound",priority=16,name=name..suffix,filename=root.."sound/"..short..suffix..".ogg",
        volume=suffix=="-rotate" and .31 or (i==3 and .24 or .72)}}
    end
  end
  local ingredients={}
  for _,v in ipairs(cost[i]) do ingredients[#ingredients+1]={type="item",name=v[1],amount=v[2]} end
  data:extend{
    {type="item",name=name,icon=icon,icon_size=64,subgroup="sr-beam-weapons",order=tostring(i),place_result=name,stack_size=5},
    {type="electric-energy-interface",name=name,icon=icon,icon_size=64,
     flags={"placeable-player","player-creation"},minable={mining_time=2,result=name},
     max_health=w.health,collision_box={{-w.size/2+.15,-w.size/2+.15},{w.size/2-.15,w.size/2-.15}},
     selection_box={{-w.size/2,-w.size/2},{w.size/2,w.size/2}},
     energy_source={type="electric",usage_priority="secondary-input",buffer_capacity=tostring(C.energy(w)).."J",
       input_flow_limit=tostring(w.power).."W",output_flow_limit="0W",drain="0W"},
     energy_production="0W",energy_usage="0W",gui_mode="none",
     picture={filename=root.."graphics/"..short.."-base.png",width=n,height=n,scale=span/n}},
    {type="recipe",name=name,enabled=false,energy_required=30*i,ingredients=ingredients,results={{type="item",name=name,amount=1}}},
    {type="technology",name=name,icon=icon,icon_size=64,
     prerequisites={i==1 and "sr-age-of-steel" or names[i-1],i==1 and "laser-turret" or "processing-unit"},
     effects={{type="unlock-recipe",recipe=name}},
     unit={count=250*i,time=30,ingredients={{"automation-science-pack",1},{"logistic-science-pack",1},{"chemical-science-pack",1},{"military-science-pack",1}}},
     order="z[sr]-weapon-"..i},
    {type="sound",priority=1,name=name.."-charge",filename=root.."sound/"..short.."-charge.ogg",volume=.85},
    {type="sound",priority=0,name=name.."-fire",filename=root.."sound/"..short.."-fire.ogg",volume=1}
  }
end
data:extend{
  {type="sound",priority=0,name="sr-warning",filename=root.."sound/railgun-warning.ogg",volume=.85},
}
local function fx(id,w,h)
  data:extend{{type="sprite",name="sr-"..id,filename=root.."graphics/"..id..".png",
    width=w,height=h,draw_as_glow=id~="scorch"}}
end
fx("scorch",128,128)
for i=0,18 do
  data:extend{{type="sound",priority=0,name="sr-sustain-"..i,filename=root.."sound/sustain-"..i..".ogg",volume=1}}
end
