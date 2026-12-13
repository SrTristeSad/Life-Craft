local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local occupied={}
for _,h in ipairs(S.houses) do
    for z=h.z,h.z+h.d-1 do for x=h.x,h.x+h.w-1 do
        assert(M.height(x,z)==8,h.id.." uneven terrain")
        assert(M.zone(x,z)=="farm" or M.zone(x,z)=="town",h.id.." invalid plot")
        local key=x..":"..z
        assert(not occupied[key],"overlapping buildings")
        occupied[key]=true
    end end
    local center=h.x+math.floor(h.w/2)
    assert(S.house_node(h,center,9,h.z)==nil,"blocked entrance")
    assert(S.house_node(h,center,10,h.z)==nil,"low entrance")
    assert(S.house_node(h,center,8,h.z+1)=="planks")
    assert(S.house_node(h,center,9,h.z+1)==nil,"blocked interior")
    assert(S.house_node(h,center,13+math.floor((h.w-1)/2),h.z+1)==h.roof)
end
local function collect(a,b)
    local nodes={}
    S.visit(a,b,function(x,y,z,n)
        assert(x>=a.x and x<=b.x and y>=a.y and y<=b.y and z>=a.z and z<=b.z)
        nodes[x..":"..y..":"..z]=n
    end)
    return nodes
end
local all=collect({x=-192,y=0,z=-192},{x=191,y=30,z=191})
local bed=S.starter_bed
assert(S.house_node(S.plot("farmhouse"),bed.x,bed.y-1,bed.z)=="planks")
assert(S.house_node(S.plot("farmhouse"),bed.x,bed.y,bed.z)==nil)
assert(all[bed.x..":"..bed.y..":"..bed.z]==bed.node)
local split=collect({x=-192,y=0,z=-192},{x=49,y=30,z=191})
for k,v in pairs(collect({x=50,y=0,z=-192},{x=191,y=30,z=191})) do split[k]=v end
for k,v in pairs(all) do assert(split[k]==v,"chunk seam "..k) end
for k,v in pairs(split) do assert(all[k]==v,"unexpected node "..k) end
print("Landmark checks passed: "..#S.houses.." buildings")
