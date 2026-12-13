local A=dofile("mods/lifecraft_life/artisan_rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local M=dofile("mods/lifecraft_life/metal_rules.lua")
local expected={
    goat_milk={"cheese_press","goat_cheese",200,400},
    cranberry={"preserves_jar","cranberry_jam",1200,220},
    wool={"loom","cloth",240,470},
    truffle={"oil_maker","truffle_oil",360,1065},
    apple={"keg","apple_cider",2400,300},
    blueberry={"keg","blueberry_juice",600,160},
}
assert(#A.machine_order==6 and #A.product_order==12)
for input,row in pairs(expected) do
    local machine,product,minutes,price=unpack(row)
    local start=M.stamp(28,1550)
    local job=A.start(machine,input,start)
    assert(job.finish==start+minutes)
    assert(not A.result(machine,job,job.finish-1))
    assert(A.result(machine,job,job.finish)==product)
    assert(E.prices[product].sale==price and A.price(product,true)==math.floor(price*1.4))
    local a=E.new()
    assert(E.ship(a,product,1,28,A.price(product,true)))
    assert(E.settle(a,28)==0 and E.settle(a,29)==A.price(product,true))
end
assert(A.result("cheese_press",{input="milk",finish=1000},1000)=="cheese")
assert(A.result("preserves_jar",{input="tomato",finish=1000},1000)=="tomato_jam")
print("Artisan expansion and backwards compatibility passed")
