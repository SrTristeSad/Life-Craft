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
