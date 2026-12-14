local T=dofile("mods/lifecraft_life/transport_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local C=dofile("mods/lifecraft_life/construction_rules.lua")
local s=T.new()
for _,id in ipairs(T.order) do
 local q=T.position(M,id)
 assert(M.zone(q.x,q.z)=="road",id)
 assert(T.nearest(M,q)==id)
 assert(T.visit(s,id) and not T.visit(s,id))
end
assert(not T.fee(s,"farm","town",false))
assert(T.fee(s,"farm","town",true)==40)
assert(not T.fee(s,"farm","farm",true))
assert(not T.fee(T.new(),"farm","town",true))
assert(T.travel_open(360) and not T.travel_open(1440))
local h=S.plot("stable")
assert(h and h.purchased and S.reserved(h.x,h.z))
assert(S.house_node(h,T.home.x,8,T.home.z)=="planks")
assert(not S.house_node(h,T.home.x,9,T.home.z))
assert(C.projects.stable and C.can_order(C.new(),"stable",10000,150,50))
print("Transport routes, unlocks and stable placement passed")

local surface=dofile("mods/lifecraft_world/terrain_surface.lua")
for _,id in ipairs({"road","road_paved","road_rural"}) do
 assert(T.safe_surface(surface,"lifecraft_world:"..id))
end
for _,id in ipairs({"air","lifecraft_world:grass","lifecraft_world:plaza_paving","lifecraft_world:water","other:road"}) do
 assert(not T.safe_surface(surface,id))
end
local raised={height=function(x,z)
 if x==70 and z==36 then return 12 end
 return M.height(x,z)
end}
local q=T.position(raised,"town")
assert(q.y==13 and T.nearest(raised,q)=="town")
assert(T.position(raised,"farm").y==T.position(M,"farm").y)
print("Paved road landing surfaces and elevated transport stops passed")
