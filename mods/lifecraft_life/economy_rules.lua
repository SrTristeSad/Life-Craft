-- Integer prices and a single settlement ledger per player.
local E={starting_gold=500,prices={
    turnip={seed=20,sale=35}, potato={seed=50,sale=80},
    tomato={seed=50,sale=65}, pumpkin={seed=100,sale=320},
    tulip={seed=20,sale=30},sunflower={seed=60,sale=100},blueberry={seed=80,sale=60},cranberry={seed=100,sale=85},
    tulip_silver={sale=37},tulip_gold={sale=45},sunflower_silver={sale=125},sunflower_gold={sale=150},
    blueberry_silver={sale=75},blueberry_gold={sale=90},cranberry_silver={sale=106},cranberry_gold={sale=127},
    honey={sale=100},tulip_honey={sale=160},sunflower_honey={sale=200},
    egg={sale=50}, milk={sale=125},wool={sale=280},goat_milk={sale=225},truffle={sale=625},apple={sale=100},
    turnip_silver={sale=43},turnip_gold={sale=52},potato_silver={sale=100},potato_gold={sale=120},
    tomato_silver={sale=81},tomato_gold={sale=97},pumpkin_silver={sale=400},pumpkin_gold={sale=480},
    copper_bar={sale=60},iron_bar={sale=120},gold_bar={sale=250},
    mayonnaise={sale=190},cheese={sale=230},turnip_pickles={sale=120},potato_pickles={sale=210},tomato_jam={sale=180},pumpkin_pickles={sale=690},
    goat_cheese={sale=400},cranberry_jam={sale=220},cloth={sale=470},truffle_oil={sale=1065},apple_cider={sale=300},blueberry_juice={sale=160},
    quartz={sale=25},amethyst={sale=100},ruby={sale=200},emerald={sale=250},bat_wing={sale=15},guardian_shard={sale=75},
    wild_leek={sale=60},wild_berry={sale=80},forest_mushroom={sale=110},winter_root={sale=70},hardwood={sale=40},maple_syrup={sale=200},pine_resin={sale=100},
    carp={sale=30}, perch={sale=55}, trout={sale=65}, sardine={sale=40}, tuna={sale=100}, flounder={sale=100},
    catfish={sale=200},pike={sale=100},salmon={sale=125},eel={sale=185},red_snapper={sale=90},halibut={sale=110},
    crayfish={sale=75},snail={sale=65},crab={sale=100},shrimp={sale=60},lobster={sale=150},
}}
E.prices.sunflower_oil={sale=220}
E.prices.wild_berry_jam={sale=190}
E.prices.pickled_leek={sale=160}
E.prices.pickled_mushroom={sale=270}
E.prices.winter_root_juice={sale=180}
E.prices.maple_candy={sale=450}
E.prices.blueberry_jam={sale=170}
E.prices.apple_jam={sale=250}
E.prices.cranberry_juice={sale=210}
E.prices.tomato_juice={sale=150}
E.prices.pumpkin_juice={sale=720}
E.prices.wild_berry_juice={sale=180}
E.animal_products={"egg","milk","wool","goat_milk","truffle"}
for _,key in ipairs(E.animal_products) do
    E.prices[key.."_silver"]={sale=math.floor(E.prices[key].sale*125/100)}
    E.prices[key.."_gold"]={sale=math.floor(E.prices[key].sale*150/100)}
end
function E.new() return {gold=E.starting_gold,pending=0,due=0,last_sale=0} end
function E.settle(a,day)
    if a.pending>0 and a.due<=day then
        local paid=a.pending
        a.gold=a.gold+paid
        a.pending=0
        a.due=0
        a.last_sale=paid
        return paid
    end
    return 0
end
function E.purchase(a,key,count)
    local price=E.prices[key]
    if not price or not price.seed or (count~=1 and count~=5) then return false end
    local cost=price.seed*count
    if a.gold<cost then return false end
    a.gold=a.gold-cost
    return true
end
function E.ship(a,key,count,day,unit_price)
    local price=E.prices[key]
    if not price or type(count)~="number" or count<1 or count~=math.floor(count) then return false end
    E.settle(a,day)
    a.pending=a.pending+(unit_price or price.sale)*count
    a.due=day+1
    return true
end
return E
