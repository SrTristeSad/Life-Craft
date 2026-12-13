local F=dofile("mods/lifecraft_life/fishing_rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local function contains(t,key) for _,x in ipairs(t) do if x==key then return true end end end
assert(contains(F.available("lake",1,600),"carp"))
assert(not contains(F.available("lake",1,600),"tuna"))
assert(contains(F.available("lake",2,600),"trout"))
assert(not contains(F.available("lake",2,1200),"trout"))
assert(contains(F.available("sea",4,600),"tuna"))
assert(#F.available("sea",1,1400)==0)
assert(F.width(10,1)>F.width(0,1))
assert(F.width(0,4)<F.width(0,1))
assert(F.hit(0.5,0.5,0.2) and not F.hit(0.8,0.5,0.2))
for i=0,1000 do local n=F.marker(i/10,4); assert(n>=0 and n<=1) end
local s={hits=0,misses=0}
assert(F.strike(s,true)=="continue")
assert(F.strike(s,false)=="continue")
assert(F.strike(s,true)=="continue")
assert(F.strike(s,true)=="caught")
s={hits=0,misses=0}
assert(F.strike(s,false)=="continue" and F.strike(s,false)=="escaped")
assert(F.price(100,true,false)==125 and F.price(100,true,true)==150)
for _,key in ipairs(F.order) do assert(E.prices[key].sale==F.fish[key].price and not E.prices[key].seed) end
local a=E.new()
assert(E.ship(a,"tuna",2,1,F.price(100,true,true)))
assert(E.settle(a,2)==300)
print("Fishing rules and prices passed")
