local V=dofile("mods/lifecraft_world/visual_layout.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local F=dofile("mods/lifecraft_life/forest_rules.lua")
local N=dofile("mods/lifecraft_npcs/rules.lua")
local counts={}
for _,kind in ipairs({"oak","maple","pine"}) do
 local seen={}
 local n=0
 V.crown(kind,function(dx,dy,dz)
  assert(math.abs(dx)<=2 and math.abs(dz)<=2 and dy>=-3 and dy<=2)
  local k=dx..":"..dy..":"..dz
  assert(not seen[k]); seen[k]=true; n=n+1
 end)
 counts[kind]=n
end
assert(counts.oak~=counts.pine and counts.maple~=counts.oak)
for z=M.min,M.max do for x=M.min,M.max do
 if M.tree(x,z) then assert(F.tree_type(M,x,z)==V.species(M,x,z)) end
end end
local used={}
for _,d in ipairs(V.decor) do
 assert(M.zone(d.x,d.z)=="town" and M.height(d.x,d.z)==8)
 local k=d.x..":"..d.z; assert(not used[k]); used[k]=true
 for _,h in ipairs(S.houses) do
  assert(not S.house_node(h,d.x,9,d.z))
 end
 for _,s in pairs(S.stations) do assert(s.x~=d.x or s.z~=d.z) end
 for _,id in ipairs(N.order) do
  local v=N.villagers[id]
  for _,p in ipairs({v.home,v.work,v.leisure}) do assert(p.x~=d.x or p.z~=d.z) end
 end
end
for _,id in ipairs(N.order) do
 local file=assert(io.open("mods/lifecraft_npcs/models/lc_"..id..".obj","r"))
 local data=file:read("*a"); file:close()
 assert(data:find("o "..id,1,true) and data:find("\nf ",1,true))
end
print("Visual canopy, landmark placement and villager meshes passed")
