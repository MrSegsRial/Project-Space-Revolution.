-- Restrict clock modules to Space Revolution machines, including when other mods are installed.
local categories={}
for name in pairs(data.raw["module-category"]) do
  if name~="sr-clock" then categories[#categories+1]=name end
end
table.sort(categories)
local machines=require("scripts.config").machines
for _,type_name in ipairs({"assembling-machine","furnace","mining-drill","lab","beacon"}) do
  for name,p in pairs(data.raw[type_name] or {}) do
    if not machines[name] and not p.allowed_module_categories then
      p.allowed_module_categories=table.deepcopy(categories)
    end
  end
end
