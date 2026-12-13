local G=dofile("mods/lifecraft_life/greenhouse_rules.lua")
local R=dofile("mods/lifecraft_life/rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local F=dofile("mods/lifecraft_life/farm_rules.lua")
assert(G.inside({x=-89,y=8,z=68}) and not G.inside({x=-91,y=8,z=68}))
assert(G.can_plant(R.crops.tomato,4,true) and not G.can_plant(R.crops.tomato,4,false))
local p,d,alive=R.advance(R.crops.tomato,0,28,28,29,nil,true)
assert(p==1 and alive and d==29)
p,d,alive=R.advance(R.crops.tomato,0,28,28,29,nil,false)
assert(not alive)
for _,key in ipairs({"tulip","sunflower","blueberry","cranberry"}) do
    assert(R.crops[key] and E.prices[key].seed)
    for _,q in ipairs({"silver","gold"}) do assert(E.prices[F.item(key,q)].sale==F.price(E.prices[key].sale,q)) end
end
assert(G.honey("tulip")=="tulip_honey" and G.honey("sunflower")=="sunflower_honey" and G.honey(nil)=="honey")
assert(not G.honey_ready(1,4) and G.honey_ready(1,5))
for _,key in ipairs(G.honey_order) do assert(E.prices[key].sale==G.honey_prices[key]) end
for x=G.plot.x,G.plot.x+G.plot.w-1 do for z=G.plot.z,G.plot.z+G.plot.d-1 do
    assert(S.reserved(x,z) and M.zone(x,z)=="farm" and M.height(x,z)==8)
end end
print("Greenhouse, new crops and apiculture rules passed")
