local F=dofile("mods/lifecraft_life/farm_rules.lua")
local R=dofile("mods/lifecraft_life/rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
assert(F.quality(0,false,0)=="gold")
assert(F.quality(0,false,0.08)=="silver")
assert(F.quality(0,false,0.95)=="normal")
assert(F.quality(0,true,0.10)=="gold")
for k in pairs(R.crops) do
    for _,q in ipairs({"silver","gold"}) do
        local item=F.item(k,q)
        local base,quality=F.split(item)
        assert(base==k and quality==q)
        assert(E.prices[item].sale==F.price(E.prices[k].sale,q))
    end
end
for kind in pairs(F.sprinklers) do
    local n=0
    for x=-2,2 do for z=-2,2 do if F.covers(kind,x,z) then n=n+1 end end end
    assert(n==(kind=="sprinkler" and 4 or 8))
end
assert(F.regrow(R.crops.tomato)==3 and not F.regrow(R.crops.turnip))
assert(not F.apple_ready(1,0,28,3))
assert(F.apple_ready(1,0,57,3))
assert(not F.apple_ready(1,57,57,3))
assert(not F.apple_ready(1,0,40,2))
assert(E.prices.apple.sale==F.apple.price)
local n=0
for _,r in ipairs(C.recipes) do if r.id=="fertilizer" or F.sprinklers[r.id] then n=n+1 end end
assert(n==3)
print("Farm extension rules passed")
