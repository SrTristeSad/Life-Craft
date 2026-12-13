local A=dofile("mods/lifecraft_life/artisan_rules.lua")
local M=dofile("mods/lifecraft_life/metal_rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local products={}
for _,key in ipairs(A.machine_order) do
    local machine=A.machines[key]
    local craft
    for _,r in ipairs(C.recipes) do if r.id==key then craft=r end end
    assert(craft and C.unlocked(craft,machine.level) and not C.unlocked(craft,machine.level-1))
    for _,input in ipairs(machine.inputs) do
        local stamp=M.stamp(1,1550)
        local job=A.start(key,input,stamp)
        assert(job and not A.result(key,job,job.finish-1))
        local out=A.result(key,job,job.finish)
        assert(out and A.products[out] and not products[out])
        products[out]=true
        assert(E.prices[out].sale==A.price(out,false))
        assert(A.price(out,true)==math.floor(A.price(out,false)*140/100))
        assert(A.price(out,false)>E.prices[input].sale)
        for _,other in ipairs(A.machine_order) do if other~=key then assert(not A.start(other,input,stamp) and not A.result(other,job,job.finish)) end end
    end
end
for _,out in ipairs(A.product_order) do assert(products[out]) end
assert(not A.start("preserves_jar","stone",0))
assert(not A.result("preserves_jar",{input="tomato",finish="bad"},100))
local ledger=E.new()
assert(E.ship(ledger,"cheese",2,1,A.price("cheese",true)))
assert(E.settle(ledger,2)==644 and E.settle(ledger,2)==0)
print("Artisan machines, recipes and shipping checks passed")

local job=A.start("mayonnaise_machine","egg",100)
assert(A.progress("mayonnaise_machine",job,100)==0)
assert(A.progress("mayonnaise_machine",job,190)==0.5)
assert(A.progress("mayonnaise_machine",job,300)==1)
assert(A.progress("loom",job,190)==0)
for _,key in ipairs(A.machine_order) do
    local f=assert(io.open("mods/lifecraft_life/models/lc_artisan_"..key..".obj","r"))
    local data=f:read("*a"); f:close(); assert(data:find("\nv ") and data:find("\nf "))
end
