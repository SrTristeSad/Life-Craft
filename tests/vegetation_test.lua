local G=dofile("mods/lifecraft_world/vegetation_layout.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local K=dofile("mods/lifecraft_world/cache_layout.lua")
local B=dofile("mods/lifecraft_world/landmark_layout.lua")
local F=dofile("mods/lifecraft_life/forest_rules.lua")
local caches,landmarks=K.layout(M,D),B.layout(M)
local at,again=G.make(M,D,caches,landmarks),G.make(M,D,caches,landmarks)
local counts={}
for z=M.min,M.max do for x=M.min,M.max do
    local kind=at(x,z)
    assert(kind==again(x,z))
    if kind then
        counts[kind]=(counts[kind] or 0)+1
        local zone=M.zone(x,z)
        assert(zone=="field" or zone=="forest" or zone=="lake_shore" or zone=="beach" or (zone=="town" and G.garden(M,x,z)==kind))
        assert(not D.at(M,x,z) and not F.spot(M,x,z) and not M.road(x,z))
        for dz=-2,2 do for dx=-2,2 do assert(not M.tree(x+dx,z+dz)) end end
        if kind=="reed" then assert(zone=="lake_shore") end
        if kind=="dune_grass" then assert(zone=="beach" and M.height(x,z)>=2) end
    end
end end
for _,s in ipairs(caches) do for _,d in ipairs(s.fixtures) do assert(not at(d.x,d.z)) end end
for _,s in ipairs(landmarks) do
    for _,d in ipairs(s.cells) do assert(not at(d.x,d.z)) end
    for _,d in ipairs(s.walk) do assert(not at(d.x,d.z)) end
end
local total=0
for _,kind in ipairs(G.kinds) do
    assert(counts[kind] and counts[kind]>0,kind.." has no placements")
    total=total+counts[kind]
    for season=1,4 do
        local name=G.name(kind,season)
        local k,s=G.parse(name)
        assert(k==kind and s==season and G.matches(name,G.name(kind,1)))
    end
end
assert(not G.name("unknown",1) and not G.name("fern",5))
assert(not G.matches("cover_fern_1","cover_shrub_1"))
print("Six cover types, 24 seasonal variants and "..total.." deterministic placements passed")

-- Original outdoor meshes use node-sized coordinates and retain the existing layout.
for _,id in ipairs({"grass_tuft","meadow_flower","fern","shrub","reed","dune_grass","oak","maple","pine","lantern","bench","planter"}) do
    local file=assert(io.open("mods/lifecraft_world/models/lc_outdoor_"..id..".obj","r"))
    local vertices,faces=0,0
    local max_y=id=="lantern" and 1.3 or id=="reed" and .7 or .5
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            vertices=vertices+1
            assert(math.abs(tonumber(x))<=.501 and math.abs(tonumber(z))<=.501 and tonumber(y)>=-.501 and tonumber(y)<=max_y,id.." mesh bounds")
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close(); assert(vertices>0 and faces>0,id.." geometry")
end

local P=dofile("mods/lifecraft_world/vegetation_visual_rules.lua")
local rotations={}
for z=M.min,M.max do for x=M.min,M.max do
 if at(x,z) then
  local r=G.rotation(M,x,z)
  assert(r>=0 and r<=3 and r%1==0 and r==G.rotation(M,x,z))
  rotations[r]=(rotations[r] or 0)+1
 end
end end
for i=0,3 do assert(rotations[i] and rotations[i]>100) end
for _,kind in ipairs(G.kinds) do
 local prior
 for season=1,4 do
  local colors=P.colors(kind,season)
  assert(#colors==8)
  local values={}
  for _,color in ipairs(colors) do
   assert(#color==3)
   for _,c in ipairs(color) do assert(c>=0 and c<=255 and c%1==0);values[#values+1]=c end
  end
  local key=table.concat(values,",")
  assert(prior~=key);prior=key
 end
 local file=assert(io.open("mods/lifecraft_world/models/lc_outdoor_"..kind..".obj","r"))
 local vertices,faces,materials={},0,{}
 local bottom,top=100,-100
 for line in file:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   x,y,z=tonumber(x),tonumber(y),tonumber(z)
   assert(math.abs(x)<=.49 and math.abs(z)<=.49 and y>=-.501 and y<=P.top[kind]+1e-6)
   vertices[#vertices+1]={x,y,z};bottom=math.min(bottom,y);top=math.max(top,y)
  elseif line:sub(1,2)=="f " then
   local indices={}
   for a,b in line:gmatch("(%d+)/(%d+)") do
    a,b=tonumber(a),tonumber(b);assert(vertices[a] and b>=1 and b<=8)
    indices[#indices+1]=a;materials[b]=true
   end
   assert(#indices==3)
   local a,b,c=vertices[indices[1]],vertices[indices[2]],vertices[indices[3]]
   local u={b[1]-a[1],b[2]-a[2],b[3]-a[3]}
   local v={c[1]-a[1],c[2]-a[2],c[3]-a[3]}
   local x,y,z=u[2]*v[3]-u[3]*v[2],u[3]*v[1]-u[1]*v[3],u[1]*v[2]-u[2]*v[1]
   assert(x*x+y*y+z*z>1e-18,"Degenerate face")
   faces=faces+1
  end
 end
 file:close()
 assert(faces>100 and bottom<-.48 and top-bottom>.10 and materials[2] and materials[3])
 if kind=="meadow_flower" then assert(materials[5] and materials[6] and materials[7]) end
end
print("Sculpted ground cover, habitat palettes, model bounds and deterministic orientations passed")

-- Revision 4 introduces coherent vegetation patches while keeping all exclusions.
local dense,sparse=0,0
local old=M.revision
M.revision=3
local legacy=G.make(M,D,caches,landmarks)
local snapshot={}
for z=-80,90 do for x=-145,145 do
 if legacy(x,z) then snapshot[x..":"..z]=legacy(x,z) end
end end
M.revision=4
local patched=G.make(M,D,caches,landmarks)
local changed=0
for z=M.min,M.max do for x=M.min,M.max do
 local p=G.habitat(M,x,z)
 assert(p>=0 and p<=1 and p==G.habitat(M,x,z))
 assert(math.abs(p-G.habitat(M,x+1,z))<.1)
 local k=patched(x,z)
 if k then
  assert(not M.road(x,z) and not D.at(M,x,z) and not F.spot(M,x,z))
  assert(M.zone(x,z)~="farm" and M.zone(x,z)~="town")
  if p>.65 then dense=dense+1 elseif p<.35 then sparse=sparse+1 end
 end
 if z>=-80 and z<=90 and x>=-145 and x<=145 and k~=snapshot[x..":"..z] then changed=changed+1 end
end end
assert(dense>0 and sparse>0 and changed>0)
M.revision=old
print("Habitat patches and protected travel routes passed")

local S=dofile("mods/lifecraft_world/structures.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local T=dofile("mods/lifecraft_world/terrain_surface.lua")
local gardens=0
for z=14,86 do for x=15,133 do
 local k=G.garden(M,x,z)
 if k then
  assert(at(x,z)==k and not S.reserved(x,z) and not M.road(x,z))
  assert(T.surface(M,x,z)=="grass")
  for _,d in ipairs(V.decor) do assert(d.x~=x or d.z~=z) end
  gardens=gardens+1
 end
end end
assert(gardens>30)
M.revision=6
assert(not G.garden(M,59,72))
M.revision=old
print("Ornamental gardens preserve buildings and roads: "..gardens.." plants")

-- Actual imported cover models must fit the unchanged selection boxes,
-- retain seasonal materials and stay non-blocking at existing positions.
local imports={grass_tuft="grass_tuft_short",fern="fern_small",meadow_flower="flowers_daisies",reed="reeds"}
for kind,name in pairs(imports) do
 assert(P.mesh(kind)=="lc_cc0_"..name..".obj")
 local file=assert(io.open("mods/lifecraft_world/models/"..P.mesh(kind),"r"))
 local verts,faces=0,0
 for line in file:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   verts=verts+1
   assert(math.abs(tonumber(x))<=.49 and math.abs(tonumber(z))<=.49)
   assert(tonumber(y)>=-.501 and tonumber(y)<=P.top[kind]+.00001)
  elseif line:match("^f ") then
   faces=faces+1
   for a,b in line:gmatch("(%d+)/(%d+)") do assert(tonumber(a)<=verts and tonumber(b)<=8) end
  end
 end
 file:close()
 assert(verts>0 and faces>0)
 local first,last=P.render_colors(kind,1),P.render_colors(kind,4)
 assert(#first==8 and #last==8)
 assert(first[1][1]~=last[1][1] or first[1][2]~=last[1][2])
 for season=1,4 do for _,c in ipairs(P.render_colors(kind,season)) do
  for _,v in ipairs(c) do assert(v>=0 and v<=255 and v%1==0) end
 end end
end
assert(P.mesh("shrub")=="lc_outdoor_shrub.obj" and P.mesh("dune_grass")=="lc_outdoor_dune_grass.obj")
print("Four CC0 nature models and seasonal palettes match the original vegetation bounds")
