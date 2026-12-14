local M=dofile("mods/lifecraft_world/layout.lua")
assert(M.max-M.min+1==384)
assert(M.zone(-100,32)=="farm")
assert(M.height(-100,32)==8)
assert(M.spawn.y>M.height(M.spawn.x,M.spawn.z))
assert(M.zone(75,60)=="town")
assert(M.zone(70,60)=="road")
assert(M.zone(90,140)=="forest")
assert(M.zone(140,40)=="field")
assert(M.zone(40,M.coast(40)+4)=="beach")
assert(M.zone(40,-150)=="sea")
assert(M.zone(100,0)=="road")
assert(M.zone(192,0)=="boundary")
assert(M.exit(190,0)=="east")
assert(M.exit(0,190)=="north")
local counts={}
local trees=0
for z=M.min,M.max do for x=M.min,M.max do
    local zone=M.zone(x,z)
    counts[zone]=(counts[zone] or 0)+1
    local h=M.height(x,z)
    assert(h==math.floor(h) and h>=-20 and h<=40)
    if M.tree(x,z) then
        assert(zone=="forest" or zone=="field")
        trees=trees+1
    end
end end
for _,zone in ipairs({"farm","town","forest","field","sea","beach","road","lake","lake_shore","mountain"}) do
    assert(counts[zone]>0,zone)
end
assert(trees>100)
assert(M.zone(-66,126)=="lake")
assert(M.height(-66,126)<6)
assert(M.zone(150,170)=="mountain")
assert(M.height(170,180)>20)
assert(M.zone(70,36)=="road")
assert(M.zone(-100,28)=="road")
print("Region layout checks passed; trees: "..trees)

local T=dofile("mods/lifecraft_world/terrain_surface.lua")
local surfaces={}
for z=M.min,M.max do for x=M.min,M.max do
    local zone,h=M.zone(x,z),M.height(x,z)
    local name=T.surface(M,x,z,h,zone)
    surfaces[name]=(surfaces[name] or 0)+1
    if zone=="sea" or zone=="beach" or zone=="lake" or zone=="lake_shore" then
        assert(T.base(name)=="sand")
    elseif zone=="farm" or zone=="town" then assert(T.base(name)=="grass")
    elseif zone=="road" then assert(T.base(name)=="road") end
    if name=="sand_wet" or name=="sand_pebbles" then assert(zone=="beach" or zone=="lake_shore") end
end end
assert(surfaces.sand_wet>0 and surfaces.sand_pebbles>0)
assert(T.surface(M,40,M.coast(40))=="sand_wet")
assert(T.surface(M,40,M.coast(40)+14)=="sand")
assert(T.surface(M,-66,126)=="sand")
assert(T.surface(M,-100,32)=="grass")
print("Shoreline surface variants preserve region, base terrain and farm compatibility")

assert(M.revision==8)
for x=-118,24 do assert(M.road(x,28) and M.height(x,28)==8,"direct farm road") end
for z=28,36 do assert(M.road(24,z) and M.height(24,z)==8,"town entrance connection") end
-- Fixed plots remain at their original height. Natural fields can rise
-- in clean block terraces but no longer crowd the farm with tall cliffs.
for z=14,87 do
 for _,x in ipairs({-152,-153,-45,-44}) do
  assert(math.abs(M.height(x,z)-8)<=1,"abrupt farm boundary")
 end
end
local core_before=core
core={ipc_get=function() return 1 end}
local legacy=dofile("mods/lifecraft_world/layout.lua")
core=core_before
assert(legacy.revision==1 and not legacy.road(-60,28))
assert(legacy.height(-100,32)==8 and legacy.road(-100,28))
-- Both town and farm borders are walkable on ordinary block terraces.
for z=14,86 do
 for _,x in ipairs({14,134}) do
  assert(math.abs(M.height(x,z)-8)<=1,"abrupt town boundary")
 end
end
for x=-118,24 do
 for _,z in ipairs({26,30}) do
  assert(math.abs(M.height(x,z)-8)<=1,"abrupt direct road shoulder")
 end
end
core={ipc_get=function() return 2 end}
local previous=dofile("mods/lifecraft_world/layout.lua")
core=core_before
assert(previous.revision==2 and previous.road(-60,28))
assert(previous.height(-100,32)==8)
print("Versioned relief, direct farm road, and preserved legacy world layouts passed")

assert(T.surface(M,-100,28)=="road_rural")
assert(T.surface(M,70,36)=="road_paved")
assert(T.surface(M,150,0)=="road")
assert(T.base("road_rural")=="road" and T.base("road_paved")=="road")
assert(surfaces.road_rural>0 and surfaces.road_paved>0 and surfaces.road>0)
M.revision=4
assert(T.surface(M,-100,28)=="road" and T.surface(M,70,36)=="road")
M.revision=8
print("Rural and urban road surfaces preserve legacy layout and road classification")

assert(T.surface(M,78,64)=="plaza_paving")
assert(T.surface(M,67,60)=="grass")
assert(T.surface(M,70,64)=="road_paved")
assert(surfaces.plaza_paving>0)
M.revision=5
assert(T.surface(M,78,64)=="grass")
M.revision=8

-- Revision 8 is localized to the unoccupied inter-regional field.
local old_revision=M.revision
M.revision=7
local baseline={}
for z=32,87 do for x=-44,-4 do baseline[x..":"..z]=M.height(x,z) end end
M.revision=8
local raised=0
for z=32,87 do for x=-44,-4 do
 local h=M.height(x,z)
 assert(h>=baseline[x..":"..z])
 if h>baseline[x..":"..z] then
  assert(M.zone(x,z)=="field")
  raised=raised+1
 end
 if x==-44 or x==-4 or z==32 or z==87 then assert(h==baseline[x..":"..z]) end
 -- Old terrain can already have a larger step; the ridge may smooth it
 -- but must never make it worse.
 if x<-4 then
  local oldstep=math.abs(baseline[x..":"..z]-baseline[(x+1)..":"..z])
  assert(math.abs(h-M.height(x+1,z))<=math.max(1,oldstep),"ridge east-west step")
 end
 if z<87 then
  local oldstep=math.abs(baseline[x..":"..z]-baseline[x..":"..(z+1)])
  assert(math.abs(h-M.height(x,z+1))<=math.max(1,oldstep),"ridge north-south step")
 end
end end
assert(raised>300 and M.height(-24,59)>=14)
for x=-118,24 do assert(M.height(x,28)==8) end
assert(M.height(-100,32)==8 and M.height(75,60)==8)
M.revision=old_revision
print("Revision 8 inter-regional ridge: "..raised.." raised columns, no new abrupt steps, fixed routes preserved")
assert(M.plot_at(-100,32)=="farm" and M.plot_floor("farm")==8)
assert(M.plot_at(75,60)=="town" and M.plot_floor("town")==8)
assert(not M.plot_at(-24,59) and M.plot_floor("unknown")==nil)
-- Roads retain their own classification inside the occupied plot.
assert(M.plot_at(70,36)=="town" and M.zone(70,36)=="road")
print("Central plot elevation references preserve existing terrain and routes")

-- Revision 9 is intentionally previewed here before it becomes the
-- default for newly generated worlds. Earlier revisions remain unchanged.
local saved=M.revision
M.revision=9
assert(M.plot_floor("farm")==8 and M.plot_floor("town")==12)
for z=14,86 do for x=15,133 do
 assert(M.height(x,z)==12,"uneven raised town")
end end
for x=-118,24 do
 assert(M.road(x,28))
 for z=27,29 do assert(M.height(x,z)==M.height(x,28),"cross-road height mismatch") end
 if x<24 then
  local delta=M.height(x+1,28)-M.height(x,28)
  assert(delta>=0 and delta<=1,"farm road climb")
 end
end
assert(M.height(-118,28)==8 and M.height(24,28)==12)
-- The southern approach must have the same smooth climb and crossfall.
for z=0,36 do
 assert(M.road(70,z))
 for x=68,72 do assert(M.height(x,z)==M.height(70,z)) end
 if z<36 then
  local delta=M.height(70,z+1)-M.height(70,z)
  assert(delta>=0 and delta<=1,"south road climb")
 end
end
assert(M.height(70,0)==8 and M.height(70,36)==12)
assert(M.height(125,122)==8 and M.height(-100,26)==8)
assert(M.height(0,184)==8 and M.height(184,0)==8)
for x=3,15 do
 assert(M.height(x,28)==8+M.town_rise(x,28))
 assert(M.town_rise(x,28)>=0 and M.town_rise(x,28)<=4)
end
M.revision=saved
assert(M.height(70,36)==8 and M.plot_floor("town")==8)
print("Revision 9 preview: four-block town plateau, full-width stepped road approaches, fixed regional stops")
