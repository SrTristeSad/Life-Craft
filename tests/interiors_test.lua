local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local R=dofile("mods/lifecraft_npcs/rules.lua")
local P=dofile("mods/lifecraft_npcs/route_rules.lua")
local open=P.static_grid(M,S,V)
local used,nodes={},{}
local function key(x,y,z) return x..":"..y..":"..z end
S.visit({x=15,y=8,z=14},{x=133,y=10,z=86},function(x,y,z,n)
    nodes[key(x,y,z)]=n
end)
local types,houses={},{}
for _,d in ipairs(S.interiors) do
    local h=assert(S.plot(d.house))
    assert(not h.purchased and d.x>h.x and d.x<h.x+h.w-1 and d.z>h.z and d.z<h.z+h.d-1)
    assert(S.house_node(h,d.x,d.y-1,d.z)=="planks")
    assert(not S.house_node(h,d.x,d.y,d.z) and not S.house_node(h,d.x,d.y+1,d.z))
    local k=key(d.x,d.y,d.z)
    assert(not used[k]); used[k]=true
    assert(nodes[k]==d.node and not open(d.x,d.z))
    for _,s in pairs(S.stations) do assert(s.x~=d.x or s.z~=d.z) end
    for _,id in ipairs(R.order) do
        local v=R.villagers[id]
        for _,p in ipairs({v.home,v.work,v.leisure,R.places[id].alternate,R.festival_spots[id]}) do
            assert(p.x~=d.x or p.z~=d.z)
        end
    end
    types[d.node]=true
    houses[d.house]=true
end
assert(#S.interiors==54)
local count=0; for _ in pairs(types) do count=count+1 end; assert(count==24)
count=0; for _ in pairs(houses) do count=count+1 end; assert(count==7)
for _,id in ipairs(R.order) do
    local v=R.villagers[id]
    local bed=assert(S.residences[id])
    assert(nodes[key(bed.x,bed.y,bed.z)]==bed.node)
    assert(nodes[key(bed.x,bed.y,bed.z-1)]==bed.node.."_foot")
    assert(not open(bed.x,bed.z-1))
    assert(v.home.z==bed.z)
    assert(math.abs(v.home.x-bed.x)+math.abs(v.home.z-bed.z)==1)
    assert(open(v.home.x,v.home.z))
end
for _,id in ipairs(R.order) do
    local v=R.villagers[id]
    local q=assert(S.workstations[id])
    assert(nodes[key(q.x,q.y,q.z)]==q.node)
    assert(math.abs(q.x-v.work.x)+math.abs(q.z-v.work.z)==1)
    assert(open(v.work.x,v.work.z))
    assert(P.path(v.home,v.work,open,M.road),id.." cannot reach work")
end
-- Ensure each public business can still be entered and its existing counters reached.
local businesses={general_store={"shop","livestock"},blacksmith={"smith"},inn={"restaurant"},carpentry={"carpenter"}}
for house,stations in pairs(businesses) do
    local h=S.plot(house)
    local door={x=h.x+math.floor(h.w/2),y=9,z=h.z}
    assert(open(door.x,door.z))
    for _,id in ipairs(stations) do
        local q=S.stations[id]
        local reachable=false
        for _,o in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
            local p={x=q.x+o[1],y=9,z=q.z+o[2]}
            if open(p.x,p.z) and P.path(door,p,open,M.road) then reachable=true; break end
        end
        assert(reachable,"counter blocked: "..id)
    end
end
print("Interior fixtures, workstations and counter access passed")

local furniture=dofile("mods/lifecraft_life/furniture_rules.lua")
local mesh_keys={}
for _,id in ipairs(furniture.order) do mesh_keys[#mesh_keys+1]=id end
mesh_keys[#mesh_keys+1]="stove"
for _,id in ipairs(mesh_keys) do
    local file=assert(io.open("mods/lifecraft_life/models/lc_furniture_"..id..".obj","r"))
    local vertices,faces=0,0
    for line in file:lines() do
        local x,y,z=line:match("^v ([^ ]+) ([^ ]+) ([^ ]+)$")
        if x then
            vertices=vertices+1
            assert(math.abs(tonumber(x))<=5 and math.abs(tonumber(y))<=5 and math.abs(tonumber(z))<=5,id.." exceeds node bounds")
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(vertices>0 and faces>0,id.." missing geometry")
end

-- Town mesh coverage, including the alternate unlit residence lamp.
local town_meshes={"shop_shelf","pantry_shelf","medicine_cabinet","supply_crate","smith_anvil","smith_forge","smith_rack","clinic_cot","clinic_desk","dining_table","dining_chair","inn_hearth","carpenter_bench","carpenter_rack","lumber_stack","interior_lamp","residence_bed_green","residence_bed_blue","residence_bed_green_foot","residence_bed_blue_foot","residence_wardrobe","residence_bookcase","residence_trunk","residence_lamp","residence_lamp_off"}
for _,id in ipairs(town_meshes) do
    local file=assert(io.open("mods/lifecraft_world/models/lc_interior_"..id..".obj","r"))
    local vertices,faces=0,0
    for line in file:lines() do
        local x,y,z=line:match("^v ([^ ]+) ([^ ]+) ([^ ]+)$")
        if x then
            vertices=vertices+1
            assert(math.abs(tonumber(x))<=5 and tonumber(y)>=-5 and tonumber(y)<=10 and math.abs(tonumber(z))<=5,id.." exceeds interior bounds")
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(vertices>0 and faces>0,id.." missing geometry")
end

assert(furniture.cabinet_capacity==24)
for _,size in ipairs({12,24,40}) do
    local width,rows=furniture.backpack_grid(size)
    assert(width==8 and width*rows>=size and width*(rows-1)<size)
end
assert(furniture.inside({x=-120,y=9,z=34},false))
print("Furniture storage layout and farmhouse placement passed")
