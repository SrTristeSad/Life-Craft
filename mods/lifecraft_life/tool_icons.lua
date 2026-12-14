-- Apply original 3D renders to every registered tool after all mods load.
local path=core.get_modpath("lifecraft_life")
local I=dofile(path.."/tool_icon_rules.lua")
lifecraft_life.tool_icon_rules=I
core.register_on_mods_loaded(function()
 local sources={}
 for id,def in pairs(I.specs) do
  local name="lifecraft_life:"..id
  local registered=core.registered_items[name]
  if registered then
   local kind=def[1]
   if not sources[kind] then
    local file=io.open(path.."/models/lc_tool_"..kind..".obj","r")
    if file then sources[kind]=file:read("*a");file:close() end
   end
   local pixels=sources[kind] and I.render(sources[kind],def[2])
   if pixels then
    local image="[png:"..core.encode_base64(core.encode_png(I.size,I.size,pixels))
    core.override_item(name,{inventory_image=image,wield_image=image,wield_scale={x=.78,y=.78,z=.32}})
   else
    core.log("warning","Life Craft could not render icon for "..name)
   end
  end
 end
end)
