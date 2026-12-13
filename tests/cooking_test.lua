local C=dofile("mods/lifecraft_life/cooking_rules.lua")
local R=dofile("mods/lifecraft_life/rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
assert(C.unlocked("fried_egg",0))
assert(not C.unlocked("apple_pie",4) and C.unlocked("apple_pie",5))
assert(C.has_materials("vegetable_soup",{turnip_silver=1,potato_gold=1},R.crops))
assert(not C.has_materials("vegetable_soup",{turnip=1},R.crops))
assert(C.has_materials("cheese_omelette",{egg=1,cheese=1},R.crops))
assert(C.restore(250,270,90)==20 and C.restore(270,270,50)==0)
assert(C.restore(10,100,40)==40)
assert(C.open(660) and C.open(1250) and not C.open(1260))
for _,key in ipairs(C.order) do
 local r=C.recipes[key]
 assert(r.price>0 and r.energy>0 and r.health>0)
end
local q=S.stations.restaurant
local h=S.plot("inn")
assert(S.house_node(h,q.x,q.y-1,q.z)=="planks")
assert(not S.house_node(h,q.x,q.y,q.z))
local k=S.plot("house_upgrade")
assert(S.house_node(k,-116,8,50)=="planks" and not S.house_node(k,-116,9,50))
print("Cooking and restaurant rules passed")

assert(#C.order==11)
assert(C.has_materials("fried_egg",{egg_gold=1},R.crops))
assert(C.has_materials("apple_pie",{apple=1,milk_silver=1},R.crops))
assert(C.has_materials("jam_pancakes",{egg_gold=1,blueberry_jam=1},R.crops))
assert(not C.has_materials("jam_pancakes",{egg_gold=1,blueberry=1},R.crops))
assert(not C.unlocked("maple_omelette",5) and C.unlocked("maple_omelette",6))
