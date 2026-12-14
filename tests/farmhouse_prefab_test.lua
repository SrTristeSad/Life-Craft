local S=dofile("mods/lifecraft_world/structures.lua")
local F=S.farmhouse_prefab
local house=S.plot("farmhouse")
local n=0
for z=house.z-1,house.z+house.d do for x=house.x-1,house.x+house.w do for y=9,22 do
    local base=S.house_node(house,x,y,z)
    local target=S.architecture(house,x,y,z,base)
    if base=="roof_red" or base=="planks" or base=="trunk" then
        assert(target~=base and F.bases[target]==base,"uncovered shell "..x..","..y..","..z)
        n=n+1
    else assert(target==base,"nonarchitecture changed") end
end end end
local count=0
for _ in pairs(F.cells) do count=count+1 end
assert(n==count and n>=350)
assert(S.architecture_at(-118,9,32,"planks")=="planks","door opening unchanged")
assert(S.architecture_at(-118,9,42,"planks")~= "planks","upgrade connector matches prefab")
local sill_axes={farmhouse_prefab_16={z=-1},farmhouse_prefab_54={x=1},farmhouse_prefab_56={x=-1},farmhouse_prefab_70={z=1}}
for _,id in ipairs(F.names) do
    local file=assert(io.open("mods/lifecraft_world/models/lc_"..id..".obj","r"))
    local faces,vertices,ledge=0,0,0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            local px,py,pz=tonumber(x),tonumber(y),tonumber(z)
            local sill=sill_axes[id]
            if math.abs(px)>.50001 or math.abs(pz)>.50001 then
                assert(sill and py>=.36 and py<=.49,id.." unexpected protrusion")
                assert((sill.x and math.abs(px-sill.x*.62)<.00001 and math.abs(pz)<=.46) or
                       (sill.z and math.abs(pz-sill.z*.62)<.00001 and math.abs(px)<=.46),id.." invalid sill")
                ledge=ledge+1
            end
            assert(math.abs(px)<=.62001 and math.abs(pz)<=.62001
                and tonumber(y)>=-.701 and tonumber(y)<=.50001,id.." exceeds bounded section")
            vertices=vertices+1
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(vertices>0 and faces>0)
    assert(ledge==(sill_axes[id] and 4 or 0),id.." sill coverage")
end
local R=dofile("mods/lifecraft_life/furniture_rules.lua")
local seen={}
for _,d in ipairs(R.starter) do
    assert(R.inside(d,false) and R.items[d.id])
    assert(S.house_node(house,d.x,d.y-1,d.z)=="planks")
    assert(not S.house_node(house,d.x,d.y,d.z) and not S.house_node(house,d.x,d.y+1,d.z))
    assert(d.x~=S.starter_bed.x or d.z~=S.starter_bed.z)
    assert(d.x~=-118 or d.id=="rug","central path blocked")
    local key=d.x..":"..d.z
    assert(not seen[key]); seen[key]=true
end
print("Farmhouse shell coverage, model bounds, upgrade connector and starter room passed")
