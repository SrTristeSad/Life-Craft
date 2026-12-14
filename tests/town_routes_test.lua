local P=dofile("mods/lifecraft_npcs/route_rules.lua")
local R=dofile("mods/lifecraft_npcs/rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local open=P.static_grid(M,S,V)
local function same(a,b) return a.x==b.x and a.y==b.y and a.z==b.z end
local checked=0
for _,id in ipairs(R.order) do
    local v=R.villagers[id]
    local destinations={v.home,v.work,v.leisure,R.places[id].alternate,R.festival_spots[id]}
    for _,a in ipairs(destinations) do for _,b in ipairs(destinations) do
        assert(open(a.x,a.z) and open(b.x,b.z),id.." blocked destination")
        local route=assert(P.path(a,b,open,M.road),id.." no route")
        assert(same(route[1],a) and same(route[#route],b))
        for i,q in ipairs(route) do
            assert(open(q.x,q.z))
            if i>1 then assert(math.abs(q.x-route[i-1].x)+math.abs(q.z-route[i-1].z)==1) end
        end
        checked=checked+1
    end end
    local workstart=id=="rowan" and 660 or 540
    local finish=id=="rowan" and 1260 or 1020
    assert(R.destination(id,workstart,1,"rain")==v.work)
    assert(R.destination(id,workstart-15,1,"sun")==v.work)
    assert(R.destination(id,435,1,"storm")==v.home)
    assert(R.destination(id,435,2,"sun")==R.places[id].alternate)
    assert(R.destination(id,finish,1,"snow")==v.home)
    assert(R.destination(id,700,13,"rain")==R.festival_spots[id])
end
local a,b={x=70,y=9,z=36},{x=70,y=9,z=40}
local route=assert(P.path(a,b,function(x,z) return open(x,z) and not (x==70 and z==38) end,M.road))
for _,q in ipairs(route) do assert(not (q.x==70 and q.z==38)) end
assert(not P.path(a,b,function(x,z) return x==70 and (z==36 or z==40) end))
print("Town routes passed: "..checked.." destination pairs plus obstacle detour and schedule checks")

local T=dofile("mods/lifecraft_world/terrain_surface.lua")
local F=dofile("mods/lifecraft_npcs/festival_rules.lua")
for _,slot in ipairs(F.slots) do
 assert(T.surface(M,slot.x,slot.z)=="plaza_paving")
 assert(open(slot.x,slot.z))
end
for _,spot in pairs(R.festival_spots) do assert(open(spot.x,spot.z)) end
print("Paved public square preserves festival and NPC destinations")

local G=dofile("mods/lifecraft_world/vegetation_layout.lua")
for _,id in ipairs(R.order) do
 local v=R.villagers[id]
 for _,p in ipairs({v.home,v.work,v.leisure,R.places[id].alternate,R.festival_spots[id]}) do
  assert(not G.garden(M,p.x,p.z),"Garden overlaps NPC destination")
 end
end
for _,slot in ipairs(F.slots) do assert(not G.garden(M,slot.x,slot.z)) end
