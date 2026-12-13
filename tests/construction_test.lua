local C=dofile("mods/lifecraft_life/construction_rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local state=C.new()
assert(not C.can_order(state,"coop",3999,300,100))
assert(not C.can_order(state,"coop",4000,299,100))
assert(C.can_order(state,"coop",4000,300,100))
assert(C.start(state,"coop",1) and not C.start(state,"barn",1))
assert(not C.ready(state,2) and C.ready(state,3))
assert(C.finish(state) and state.done.coop and not C.can_order(state,"coop",99999,999,999))
assert(C.start(state,"house_upgrade",3) and not C.ready(state,5) and C.ready(state,6))
for _,id in ipairs(C.order) do
    local h=S.plot(id)
    assert(h and S.reserved(h.x,h.z))
    for z=h.z,h.z+h.d-1 do for x=h.x,h.x+h.w-1 do
        assert(M.zone(x,z)=="farm" and M.height(x,z)==8)
    end end
end
local nodes={}
S.visit({x=-151,y=8,z=14},{x=-46,y=22,z=87},function(x,y,z,node) nodes[x..":"..y..":"..z]=node end)
assert(not nodes["-141:8:56"] and not nodes["-122:8:62"])
assert(nodes["-118:8:36"]=="planks")
print("Construction and reserved plots passed")
