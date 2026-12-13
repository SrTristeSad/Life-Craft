local R=dofile("mods/lifecraft_mines/rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
assert(R.enemy(1)=="slime" and R.enemy(5)=="slime" and R.enemy(6)=="bat" and R.enemy(11)=="guardian")
assert(R.enemies.guardian.hp>R.enemies.slime.hp)
assert(R.enemies.bat.speed>R.enemies.slime.speed)
assert(R.weapons.gold_sword.damage>R.weapons.iron_sword.damage)
assert(R.gem(1,0.05,false)=="quartz" and R.gem(15,0.05,false)=="emerald")
assert(not R.gem(5,0.15,false) and R.gem(5,0.15,true)=="amethyst")
assert(R.geode(0.2,true) and not R.geode(0.2,false))
assert(R.open_geode(0.95)=="emerald")
assert(R.ring_bonus("ruby_ring","damage")==4 and R.ring_bonus("emerald_ring","health")==15 and R.ring_bonus("amethyst_ring","defense")==3)
assert(R.ring_bonus("","health")==0)
for key,price in pairs(R.gems) do
    assert(E.prices[key].sale==price and R.gem_price(key,true)==math.floor(price*130/100))
end
local recipes={}
for _,r in ipairs(C.recipes) do recipes[r.id]=true end
for key in pairs(R.rings) do assert(recipes[key]) end
for key in pairs(R.weapons) do if key~="rusty_sword" then assert(recipes[key]) end end
print("Combat equipment, enemies, gems and geodes passed")
