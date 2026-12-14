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

local town=S.plot("general_store")
local center=town.x+math.floor(town.w/2)
assert(S.town_prefab.defs[S.architecture_at(town.x,13,town.z,town.roof)].old=="roof_red_rise")
assert(S.town_prefab.defs[S.architecture_at(center,19,town.z,town.roof)].old=="roof_red_ridge")
assert(S.town_prefab.defs[S.architecture_at(town.x+town.w-1,13,town.z,town.roof)].old=="roof_red_fall")
assert(S.town_prefab.defs[S.architecture_at(center-1,9,town.z,town.wall)].old=="plaster_jamb_left")
assert(S.town_prefab.defs[S.architecture_at(center+1,10,town.z,town.wall)].old=="plaster_jamb_right")
assert(S.town_prefab.defs[S.architecture_at(center,11,town.z,town.wall)].old=="plaster_lintel")
assert(S.architecture_at(center,9,town.z,"plaster")=="plaster")
assert(S.architecture_at(-124,13,32,"roof_red"):match("^farmhouse_prefab_"))
for _,shape in ipairs({"rise","fall","ridge","eave"}) do
    local file=assert(io.open("mods/lifecraft_world/models/lc_town_roof_"..shape..".obj","r"))
    local faces=0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then assert(math.abs(tonumber(x))<=.5 and math.abs(tonumber(y))<=.5 and math.abs(tonumber(z))<=.5)
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close(); assert(faces>0)
end

-- Exercise a town four nodes above the farm without enabling it in saves.
local elevated=assert(loadfile("mods/lifecraft_world/structures.lua"))(function(plot)
 return plot=="town" and 12 or 8
end)
local function snapshot(structures,a,b,doors)
 local nodes={}
 local visit=doors and structures.visit_doors or structures.visit
 visit(a,b,function(x,y,z,n)
  assert(x>=a.x and x<=b.x and y>=a.y and y<=b.y and z>=a.z and z<=b.z)
  nodes[x..":"..y..":"..z]=n
 end)
 return nodes
end
local a={x=15,y=0,z=14}
local b={x=133,y=30,z=86}
for _,doors in ipairs({false,true}) do
 local original=snapshot(S,a,b,doors)
 local raised=snapshot(elevated,a,b,doors)
 local count=0
 for key,node in pairs(original) do
  local x,y,z=key:match("^(%-?%d+):(%-?%d+):(%-?%d+)$")
  local moved=x..":"..(tonumber(y)+4)..":"..z
  assert(raised[moved]==node,"elevated prefab mismatch "..key)
  count=count+1
 end
 local actual=0
 for _ in pairs(raised) do actual=actual+1 end
 assert(count==actual and count>0)
end
for _,h in ipairs(elevated.houses) do
 local floor=elevated.house_floor(h)
 local original=S.plot(h.id)
 local center=h.x+math.floor(h.w/2)
 assert(floor==(h.x<0 and 8 or 12))
 assert(elevated.house_node(h,center,floor,h.z+1)=="planks")
 assert(not elevated.house_node(h,center,floor+1,h.z))
 assert(not elevated.house_node(h,center,floor+2,h.z))
 assert(elevated.architecture(h,center,floor+5+math.floor((h.w-1)/2),h.z+1,h.roof)
     ==S.architecture(original,center,13+math.floor((h.w-1)/2),h.z+1,h.roof))
end
for id,d in pairs(elevated.stations) do
 assert(d.y==S.stations[id].y+(d.x<0 and 0 or 4))
end
for id,d in pairs(elevated.residences) do assert(d.y==S.residences[id].y+4) end
for id,d in pairs(elevated.workstations) do assert(d.y==S.workstations[id].y+4) end
assert(elevated.starter_bed.y==S.starter_bed.y)
-- A vertically split mapgen chunk must generate the same raised buildings.
local whole=snapshot(elevated,a,b,false)
local lower=snapshot(elevated,a,{x=b.x,y=15,z=b.z},false)
for k,v in pairs(snapshot(elevated,{x=a.x,y=16,z=a.z},b,false)) do lower[k]=v end
for k,v in pairs(whole) do assert(lower[k]==v,"vertical chunk seam "..k) end
print("Elevated town prefab geometry, doors, fixtures and vertical chunk seams passed")
