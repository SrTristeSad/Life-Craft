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

for _,name in ipairs(V.trunks) do assert(V.is_trunk("lifecraft_world:"..name)) end
assert(V.is_trunk("lifecraft_world:trunk") and not V.is_trunk("lifecraft_world:planks"))
assert(V.trunk(1,4)==V.trunks[1] and V.trunk(2,4)==V.trunks[2] and V.trunk(4,4)==V.trunks[3])
local examined={}
for z=M.min,M.max do for x=M.min,M.max do
 local h=M.tree(x,z)
 if h then
  local kind=V.species(M,x,z)
  if not examined[kind] then
   local y=M.height(x,z)
   assert(V.trunk_at(M,x,y+1,z)==V.trunks[1])
   assert(V.trunk_at(M,x,y+h,z)==V.trunks[3])
   assert(not V.trunk_at(M,x,y,z))
   local anchors=0
   V.crown(kind,function(dx,dy,dz)
    local k,a=V.crown_at(M,x+dx,y+h+dy,z+dz)
    assert(k==kind)
    if a then anchors=anchors+1 end
   end)
   assert(anchors==1)
   examined[kind]=true
  end
 end
end end
assert(examined.oak and examined.maple and examined.pine)
for _,key in ipairs({"trunk_base","trunk_middle","trunk_top","oak","maple","pine","loose_rock"}) do
 local file=assert(io.open("mods/lifecraft_world/models/lc_nature_"..key..".obj","r"))
 local s=file:read("*a");file:close();assert(s:find("\nf ",1,true))
end
print("Natural trunk migration and one canopy anchor per tree passed")

-- All canopies start above a standing player's head even for the
-- shortest generated tree (four trunk cells plus one anchor cell).
for _,kind in ipairs({"oak","maple","pine"}) do
 local file=assert(io.open("mods/lifecraft_world/models/lc_nature_"..kind..".obj","r"))
 local low,width=math.huge,0
 for line in file:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   low=math.min(low,tonumber(y));width=math.max(width,math.abs(tonumber(x)),math.abs(tonumber(z)))
  end
 end
 file:close()
 assert(5+low-.5>=2.8,kind.." obstructs walking view")
 if kind=="pine" then assert(width<=1.65,"pine crown too wide") end
end
local D=dofile("mods/lifecraft_world/resources.lua")
local house=S.plot("farmhouse")
assert(M.spawn.x==house.x+math.floor(house.w/2) and M.spawn.z<house.z-5)
for dz=-2,2 do for dx=-2,2 do
 local x,z=M.spawn.x+dx,M.spawn.z+dz
 assert(M.zone(x,z)=="farm" and M.height(x,z)==8 and not M.tree(x,z) and not D.at(M,x,z))
 assert(not S.house_node(house,x,9,z))
end end
print("Clear under-canopy sightlines and flat farmhouse starting forecourt passed")

-- The same decoration positions are used by mapgen and runtime restoration.
local raised={plot_floor=function(name) assert(name=="town"); return 12 end}
for _,d in ipairs(V.decor) do
 local original=V.decor_pos(M,d)
 local elevated=V.decor_pos(raised,d)
 assert(original.y==9 and elevated.y==13)
 assert(original.x==elevated.x and original.z==elevated.z)
end
print("All urban decorations share the configured town elevation")

-- The visible trunk geometry must share precisely matching seam rings.
local function trunk_section(key)
 local f=assert(io.open("mods/lifecraft_world/models/lc_nature_trunk_"..key..".obj","r"))
 local bottom,top,colors,vertices={},{},{},0
 for line in f:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   vertices=vertices+1
   local k=x..":"..z
   if tonumber(y)==-.5 and vertices<=16 then bottom[k]=true end
   if tonumber(y)==.5 then top[k]=true end
  elseif line:match("^f ") then
   for color in line:gmatch("/(%d+)") do colors[tonumber(color)]=true end
  end
 end
 f:close()
 assert(vertices>=64 and colors[4] and colors[5] and colors[6])
 return bottom,top
end
local _,base=trunk_section("base")
local middle_bottom,middle_top=trunk_section("middle")
local top_bottom=trunk_section("top")
for _,pair in ipairs({{base,middle_bottom},{middle_top,middle_bottom},{middle_top,top_bottom}}) do
 local count=0
 for k in pairs(pair[1]) do assert(pair[2][k],"trunk seam mismatch");count=count+1 end
 assert(count==16)
 for k in pairs(pair[2]) do assert(pair[1][k]) end
end
print("Three fluted trunk sections share continuous sixteen-vertex seams and bark palette")

-- Imported upper canopies retain the anchor coordinate and sightline envelope.
for _,d in ipairs({{"oak_small",2.1,1.8,6},{"pine_small",1.55,1.55,3}}) do
 local file=assert(io.open("mods/lifecraft_world/models/lc_cc0_"..d[1]..".obj","r"))
 local verts,faces,used=0,0,{}
 for line in file:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   verts=verts+1
   assert(math.abs(tonumber(x))<=d[2]+.00001 and math.abs(tonumber(z))<=d[3]+.00001)
   assert(tonumber(y)>=-1.5 and tonumber(y)<=1.45)
   assert(5+tonumber(y)-.5>=2.8)
  elseif line:match("^f ") then
   faces=faces+1
   for a,b in line:gmatch("(%d+)/(%d+)") do
    assert(tonumber(a)<=verts and tonumber(b)>=1 and tonumber(b)<=d[4])
    used[tonumber(b)]=true
   end
  end
 end
 file:close()
 assert(verts>0 and faces>0 and used[d[4]])
end
print("Imported oak and pine canopies preserve the walking clearance and source palette")
