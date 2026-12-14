-- Original sculpted meshes; decorative vegetation stays non-solid
-- and removable, preserving exploration and construction.
local path=core.get_modpath("lifecraft_world")
local G=dofile(path.."/vegetation_layout.lua")
local P=dofile(path.."/vegetation_visual_rules.lua")
local prefix="lifecraft_world:"
local function mesh_palette(colors)
 local data={}
 for y=1,8 do for i=1,8 do
  local c=colors[i]
  for x=1,4 do data[#data+1]=string.char(c[1],c[2],c[3],255) end
 end end
 return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end
for _,kind in ipairs(G.kinds) do for season=1,4 do
 core.register_node(prefix..G.name(kind,season),{
  description=G.labels[kind],drawtype="mesh",mesh="lc_outdoor_"..kind..".obj",
  tiles={{name=mesh_palette(P.colors(kind,season)),backface_culling=false}},
  visual_scale=1,paramtype2="facedir",paramtype="light",sunlight_propagates=true,
  walkable=false,buildable_to=true,diggable=true,pointable=true,drop="",
  groups={dig_immediate=3,lc_wild_vegetation=1,not_in_creative_inventory=1},
  selection_box={type="fixed",fixed={-.49,-.5,-.49,.49,P.top[kind]+.02,.49}},
 })
end end
