local C = require("scripts.config")
local root="__space-revolution__/"
local function ingredients(rows)
  local t={}
  for _,v in ipairs(rows) do t[#t+1]={type="item",name=v[1],amount=v[2]} end
  return t
end
local function recipe(name,category,time,input,output,main)
  data:extend{{type="recipe",name=name,categories={category},enabled=false,
    energy_required=time,ingredients=ingredients(input),results=ingredients(output),
    main_product=main or output[1][1],
    allow_productivity=false}}
end
data:extend({
  {type="item-subgroup",name="sr-materials",group="intermediate-products",order="z[space-revolution]"},
  {type="item-subgroup",name="sr-industry",group="production",order="z[space-revolution]"},
  {type="recipe-category",name="sr-crushing"},
  {type="recipe-category",name="sr-blasting"},
  {type="recipe-category",name="sr-alloying"},
  {type="module-category",name="sr-clock"}
})
local materials={
  {"titanium-concentrate","iron-ore",{0.65,0.85,1}},
  {"tungsten-concentrate","iron-ore",{0.75,0.72,0.53}},
  {"nickel-concentrate","copper-ore",{0.67,0.95,0.65}},
  {"chromium-concentrate","iron-ore",{0.85,0.8,1}},
  {"crushed-iron","iron-ore",{0.9,0.9,1}},
  {"crushed-copper","copper-ore",{1,0.85,0.7}},
  {"slag","stone",{0.65,0.52,0.4}},
  {"reinforced-steel","steel-plate",{0.65,0.8,1}},
  {"stainless-steel","steel-plate",{1,1,1}},
  {"tungsten-carbide","steel-plate",{0.65,0.6,0.42}},
  {"titanium-alloy","steel-plate",{0.55,0.85,1}}
}
for i,m in ipairs(materials) do
  local source=data.raw.item[m[2]]
  data:extend{{type="item",name="sr-"..m[1],icons={{icon=source.icon,icon_size=source.icon_size or 64,tint=m[3]}},
    subgroup="sr-materials",order=string.format("%02d",i),stack_size=100}}
end
-- Native module effects give the machine exact crafting and active energy multipliers.
-- An isolated category prevents these clock chips from entering normal machines.
for p=125,500,25 do
  local speed,power=C.clock(p)
  data:extend{{type="module",name="sr-clock-"..p,
    icons={{icon="__base__/graphics/icons/speed-module.png",icon_size=64}},
    subgroup="module",order="z[sr-clock]-"..p,category="sr-clock",tier=1,stack_size=1,
    hidden=true,hidden_in_factoriopedia=true,
    effect={speed=speed-1,consumption=power-1}}}
end
local specs={
  {name="sr-crusher",cats={"sr-crushing"},input={{"assembling-machine-2",1},{"steel-plate",30},{"iron-gear-wheel",30}},tint={0.70,0.85,0.92}},
  {name="sr-blast-furnace",cats={"sr-blasting"},input={{"assembling-machine-2",1},{"steel-plate",50},{"stone-brick",40}},tint={1,0.72,0.48}},
  {name="sr-alloy-furnace",cats={"sr-alloying"},input={{"assembling-machine-2",1},{"steel-plate",60},{"advanced-circuit",10}},tint={0.8,0.58,0.94}},
  {name="sr-industrial-assembler",cats={"crafting","advanced-crafting","crafting-with-fluid"},input={{"assembling-machine-2",1},{"sr-reinforced-steel",40},{"advanced-circuit",20}},tint={0.6,1,0.78}}
}
local unlocks={}
local function unlock(name) unlocks[#unlocks+1]={type="unlock-recipe",recipe=name} end
for i,s in ipairs(specs) do
  local source=data.raw["assembling-machine"]["assembling-machine-2"]
  local e=table.deepcopy(source)
  local it=table.deepcopy(data.raw.item["assembling-machine-2"])
  e.name=s.name; e.minable={mining_time=.5,result=s.name}
  e.next_upgrade=nil; e.fast_replaceable_group=nil
  e.crafting_categories=s.cats
  if i<4 then e.fluid_boxes=nil end
  e.crafting_speed=C.machines[s.name].speed
  e.energy_usage=tostring(C.machines[s.name].power).."W"
  e.energy_source.drain="0W"
  e.module_slots=1
  e.allowed_effects={"speed","consumption"}
  e.allowed_module_categories={"sr-clock"}
  e.effect_receiver={uses_module_effects=true,uses_beacon_effects=false,uses_surface_effects=false}
  e.icons={{icon=it.icon,icon_size=it.icon_size or 64,tint=s.tint}}
  e.icon=nil
  it.name=s.name; it.place_result=s.name; it.subgroup="sr-industry"; it.order=tostring(i)
  it.icons=table.deepcopy(e.icons); it.icon=nil
  data:extend{e,it}
  recipe(s.name,"crafting",5,s.input,{{s.name,1}});unlock(s.name)
end
local all={
  {"sr-crush-iron","sr-crushing",2,{{"iron-ore",5}},{{"sr-crushed-iron",5},{"sr-nickel-concentrate",1}}, "sr-crushed-iron"},
  {"sr-crush-copper","sr-crushing",2,{{"copper-ore",5}},{{"sr-crushed-copper",5},{"sr-chromium-concentrate",1}}, "sr-crushed-copper"},
  {"sr-extract-titanium","sr-crushing",4,{{"stone",5},{"iron-ore",2}},{{"sr-titanium-concentrate",2},{"sr-slag",2}}},
  {"sr-extract-tungsten","sr-crushing",5,{{"stone",5},{"coal",2}},{{"sr-tungsten-concentrate",2},{"sr-slag",2}}},
  {"sr-blast-iron","sr-blasting",3,{{"sr-crushed-iron",5},{"coal",1}},{{"iron-plate",6},{"sr-slag",1}}},
  {"sr-blast-copper","sr-blasting",3,{{"sr-crushed-copper",5},{"coal",1}},{{"copper-plate",6},{"sr-slag",1}}},
  {"sr-recycle-slag","sr-crushing",3,{{"sr-slag",5}},{{"stone",3}}},
  {"sr-slag-bricks","sr-blasting",2,{{"sr-slag",2}},{{"stone-brick",1}}},
  {"sr-reinforced-steel","sr-alloying",5,{{"steel-plate",3},{"sr-nickel-concentrate",1}},{{"sr-reinforced-steel",2},{"sr-slag",1}}},
  {"sr-stainless-steel","sr-alloying",5,{{"steel-plate",2},{"sr-nickel-concentrate",1},{"sr-chromium-concentrate",1}},{{"sr-stainless-steel",2},{"sr-slag",1}}},
  {"sr-tungsten-carbide","sr-alloying",7,{{"sr-tungsten-concentrate",3},{"coal",1}},{{"sr-tungsten-carbide",2},{"sr-slag",1}}},
  {"sr-titanium-alloy","sr-alloying",7,{{"sr-titanium-concentrate",3},{"steel-plate",1}},{{"sr-titanium-alloy",2},{"sr-slag",1}}}
}
for _,r in ipairs(all) do recipe(table.unpack(r));unlock(r[1]) end
data:extend{{type="technology",name="sr-age-of-steel",icon="__base__/graphics/technology/advanced-material-processing-2.png",icon_size=256,
  prerequisites={"advanced-material-processing-2","advanced-circuit"},effects=unlocks,
  unit={count=150,time=30,ingredients={{"automation-science-pack",1},{"logistic-science-pack",1},{"chemical-science-pack",1}}},order="z[sr]-a"}}
