local M=dofile("mods/lifecraft_life/metal_rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local metal,fee=M.next_upgrade(0); assert(metal=="copper" and fee==2000)
assert(M.next_upgrade(1)=="iron" and M.next_upgrade(2)=="gold" and not M.next_upgrade(3))
assert(M.cost(4,0)==4 and M.cost(4,3)==1)
assert(M.yield(2,0)==2 and M.yield(2,3)==4)
assert(M.stamp(1,1560)==M.stamp(2,360))
local job={finish=M.finish(1,1550,"copper")}
assert(not M.ready(job,2,370) and M.ready(job,2,380))
assert(not M.upgrade_ready({due=3},2) and M.upgrade_ready({due=3},3))
for _,key in ipairs(M.order) do assert(E.prices[key.."_bar"].sale==M.metals[key].price) end
local recipe
for _,r in ipairs(C.recipes) do if r.id=="furnace" then recipe=r end end
assert(recipe and not C.unlocked(recipe,0) and C.unlocked(recipe,1))
assert(C.has_materials(recipe,{stone=25,copper_ore=20}))
print("Metalwork and upgrade rules passed")
