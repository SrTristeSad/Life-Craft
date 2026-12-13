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
        assert(zone=="field" or zone=="forest" or zone=="lake_shore" or zone=="beach")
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
