local M=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local K=dofile("mods/lifecraft_world/cache_layout.lua")
local B=dofile("mods/lifecraft_world/landmark_layout.lua")
local W=dofile("mods/lifecraft_life/wildlife_rules.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local F=dofile("mods/lifecraft_life/forest_rules.lua")
local function key(x,z) return x..":"..z end
local function scan(revision)
 M.revision=revision
 local map,count,field={},{},{}
 for z=M.min,M.max do for x=M.min,M.max do
  local h=M.tree(x,z)
  if h then
   assert(h>=4 and h<=6)
   local zone=M.zone(x,z)
   assert(zone=="forest" or zone=="field")
   map[key(x,z)]=h
   count[zone]=(count[zone] or 0)+1
   if zone=="field" then field[key(x,z)]=h end
   assert(V.species(M,x,z)==F.tree_type(M,x,z))
  end
 end end
 return map,count,field
end
local old,baseline,oldfield=scan(9)
local new,current,newfield=scan(10)
assert(current.forest>baseline.forest*1.15,"woodland density did not increase enough")
assert(current.field==baseline.field)
for k,h in pairs(oldfield) do assert(newfield[k]==h,"field tree moved") end
for z=M.min,M.max do for x=M.min,M.max do
 if new[key(x,z)] then
  for dz=-4,4 do for dx=-4,4 do
   if dx~=0 or dz~=0 then assert(not new[key(x+dx,z+dz)],"overlapping crown grid") end
  end end
 end
end end
local sites=K.layout(M,D)
assert(#sites==6)
for _,site in ipairs(sites) do for _,q in ipairs(site.fixtures) do
 for dz=-2,2 do for dx=-2,2 do assert(not M.tree(q.x+dx,q.z+dz),"cache blocked by tree") end end
end end
for _,site in ipairs(B.layout(M)) do sites[#sites+1]=site end
local animals=W.sites(M,D,sites)
local types={}
for _,site in ipairs(animals) do types[site.kind]=true end
assert(types.rabbit and types.deer and types.fox)
assert(M.plot_floor("town")==12 and M.plot_floor("farm")==8)
local again,counts=scan(9)
assert(counts.forest==baseline.forest and counts.field==baseline.field)
for k,h in pairs(old) do assert(again[k]==h,"old tree layout changed") end
print("Woodland density: "..baseline.forest.." -> "..current.forest.."; field trees unchanged: "..current.field)
print("Revision 10 forest spacing, caches, wildlife and legacy layouts passed")
