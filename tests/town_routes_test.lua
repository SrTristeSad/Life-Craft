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

local A=dofile("mods/lifecraft_npcs/activity_rules.lua")
local reserved={}
for id,b in pairs(A.benches) do
 local v=R.villagers[id]
 local seat,approach=A.seat(id,"Relaxing",v.leisure,v.leisure)
 assert(seat==b and open(approach.x,approach.z))
 assert(not open(b.x,b.z))
 assert(P.path(v.leisure,approach,open,M.road))
 local found=false
 for _,d in ipairs(V.decor) do if d.x==b.x and d.z==b.z and d.node=="town_bench" then found=true end end
 assert(found and not reserved[b.x..":"..b.z])
 reserved[b.x..":"..b.z]=true
 assert(not A.seat(id,"Working",v.work,v.leisure))
 assert(not A.seat(id,"Relaxing",R.places[id].alternate,v.leisure))
end
print("Four independent plaza seats with accessible approaches")

local chairs=0
for id,b in pairs(A.chairs) do
 local v=R.villagers[id]
 local seat,approach,kind=A.seat(id,"Resting indoors",v.home,v.leisure,v.home)
 assert(seat==b and kind=="dining_chair")
 assert(open(approach.x,approach.z) and not open(b.x,b.z))
 assert(P.path(v.home,approach,open,M.road),id.." no indoor seat route")
 local found=false
 for _,d in ipairs(S.interiors) do
  if d.x==b.x and d.y==b.y and d.z==b.z and d.node==kind then found=true end
 end
 assert(found and not reserved[b.x..":"..b.z])
 reserved[b.x..":"..b.z]=true
 assert(A.seat(id,"Staying indoors",v.home,v.leisure,v.home)==b)
 assert(not A.seat(id,"Working",v.work,v.leisure,v.home))
 assert(not A.seat(id,"At home",v.home,v.leisure,v.home))
 assert(not A.seat(id,"Resting indoors",v.work,v.leisure,v.home))
 local p=A.seat_position(b,kind)
 assert(math.abs(p.y-(b.y-.04))<1e-6 and p.z<b.z)
 chairs=chairs+1
end
assert(chairs==5)
print("Five residential chairs with reachable approaches and daytime-only seating")

-- Existing home destinations double as clear bedside approaches.
for _,id in ipairs(R.order) do
 local v=R.villagers[id]
 local b,approach,kind=A.sleep("At home",v.home,v.home,S.residences[id])
 assert(b and approach==v.home and kind==b.node)
 assert(open(approach.x,approach.z) and not open(b.x,b.z))
 assert(approach.z==b.z and math.abs(approach.x-b.x)==1)
 assert(not open(b.x,b.z-1))
 assert(P.path(v.work,approach,open,M.road))
 assert(not A.sleep("Resting indoors",v.home,v.home,b))
 assert(not A.sleep("Working",v.work,v.home,b))
 local p=A.sleep_position(b)
 assert(p.x==b.x and p.y>b.y and p.z<b.z)
end
print("Five personal beds have safe approach cells and nighttime-only use")

local meals=0
for id,p in pairs(A.meal_tables) do
 local v=R.villagers[id]
 local b,approach,kind=A.seat(id,"Eating breakfast",v.home,v.leisure,v.home)
 assert(b==A.chairs[id] and kind=="dining_chair")
 assert(math.abs(b.x-p.x)+math.abs(b.z-p.z)==1)
 local found=false
 for _,d in ipairs(S.interiors) do
  if d.x==p.x and d.y==p.y and d.z==p.z and d.node=="dining_table" then found=true end
 end
 assert(found and open(approach.x,approach.z))
 assert(P.path(v.home,approach,open,M.road))
 meals=meals+1
end
assert(meals==5)
print("Five breakfast locations have tables, chairs and safe approaches")

-- Simulated elevated city: all destinations, furniture and festival slots
-- must match translated structures and the same horizontal route grid.
local elevated=assert(loadfile("mods/lifecraft_world/structures.lua"))(function(plot)
 return plot=="town" and 12 or 8
end)
local ER=assert(loadfile("mods/lifecraft_npcs/rules.lua"))(12)
local EA=assert(loadfile("mods/lifecraft_npcs/activity_rules.lua"))(12)
local EF=assert(loadfile("mods/lifecraft_npcs/festival_rules.lua"))(12)
local EM={plot_floor=function() return 12 end,
 height=function(x,z) return M.height(x,z)+4 end}
local elevated_open=P.static_grid(EM,elevated,V)
local count=0
for _,id in ipairs(ER.order) do
 local v=ER.villagers[id]
 local original=R.villagers[id]
 local destinations={v.home,v.work,v.leisure,ER.places[id].alternate,ER.festival_spots[id]}
 for _,q in ipairs(destinations) do
  assert(q.y==13 and elevated_open(q.x,q.z))
  assert(open(q.x,q.z))
 end
 for _,a in ipairs(destinations) do for _,b in ipairs(destinations) do
  local route=assert(P.path(a,b,elevated_open,M.road,12))
  assert(same(route[1],a) and same(route[#route],b))
  for _,q in ipairs(route) do assert(q.y==13 and elevated_open(q.x,q.z)) end
  count=count+1
 end end
 assert(v.home.x==original.home.x and v.home.z==original.home.z)
 assert(not P.path(v.home,original.work,elevated_open,M.road,12))
 local bed,approach=EA.sleep("At home",v.home,v.home,elevated.residences[id])
 assert(bed and bed.y==13 and approach.y==13)
 local chair,approach=EA.seat(id,"Eating breakfast",v.home,v.leisure,v.home)
 assert(chair and chair.y==13 and approach.y==13 and EA.meal_tables[id].y==13)
 assert(P.path(v.home,approach,elevated_open,M.road,12))
end
for _,slot in ipairs(EF.slots) do assert(slot.y==13 and elevated_open(slot.x,slot.z)) end
print("Elevated town NPC navigation: "..count.." routes, five beds and meals, four festival fixtures")

-- Verify the real revision-9 height function with the translated buildings
-- (rather than the earlier synthetic flat-height mock).
local previous=M.revision
M.revision=9
local actual_open=P.static_grid(M,elevated,V)
for _,id in ipairs(ER.order) do
 local v=ER.villagers[id]
 for _,q in ipairs({v.home,v.work,v.leisure,ER.places[id].alternate,ER.festival_spots[id]}) do
  assert(M.height(q.x,q.z)+1==q.y and actual_open(q.x,q.z))
  assert(P.path(v.home,q,actual_open,M.road,12),id.." revision 9 route")
 end
end
local transport=dofile("mods/lifecraft_life/transport_rules.lua")
assert(transport.position(M,"town").y==13 and transport.position(M,"farm").y==9)
M.revision=previous
print("Revision 9 actual height profile matches elevated NPC routes and transport")
