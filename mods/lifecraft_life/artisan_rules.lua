-- Machine recipes are authoritative server-side and shared with shipping.
local A={}
A.machine_order={"mayonnaise_machine","cheese_press","preserves_jar","loom","oil_maker","keg"}
A.product_order={"mayonnaise","cheese","turnip_pickles","potato_pickles","tomato_jam","pumpkin_pickles","goat_cheese","cranberry_jam","cloth","truffle_oil","apple_cider","blueberry_juice"}
A.machines={
    mayonnaise_machine={label="Mayonnaise machine",level=2,ingredients={wood=15,stone=15,copper_bar=1},inputs={"egg"}},
    cheese_press={label="Cheese press",level=6,ingredients={wood=45,stone=45,copper_bar=1},inputs={"milk","goat_milk"}},
    preserves_jar={label="Preserves jar",level=4,ingredients={wood=50,stone=40,coal=8},inputs={"turnip","potato","tomato","pumpkin","cranberry"}},
    loom={label="Loom",level=7,ingredients={wood=60,fiber=30,copper_bar=1},inputs={"wool"}},
    oil_maker={label="Oil maker",level=8,ingredients={wood=50,stone=40,iron_bar=1},inputs={"truffle"}},
    keg={label="Beverage keg",level=8,ingredients={wood=30,copper_bar=1,iron_bar=1},inputs={"apple","blueberry"}},
}
A.recipes={
    egg={machine="mayonnaise_machine",output="mayonnaise",minutes=180},
    milk={machine="cheese_press",output="cheese",minutes=200},
    turnip={machine="preserves_jar",output="turnip_pickles",minutes=1200},
    potato={machine="preserves_jar",output="potato_pickles",minutes=1200},
    tomato={machine="preserves_jar",output="tomato_jam",minutes=1200},
    pumpkin={machine="preserves_jar",output="pumpkin_pickles",minutes=1200},
    goat_milk={machine="cheese_press",output="goat_cheese",minutes=200},
    cranberry={machine="preserves_jar",output="cranberry_jam",minutes=1200},
    wool={machine="loom",output="cloth",minutes=240},
    truffle={machine="oil_maker",output="truffle_oil",minutes=360},
    apple={machine="keg",output="apple_cider",minutes=2400},
    blueberry={machine="keg",output="blueberry_juice",minutes=600},
}
A.products={
    mayonnaise={label="Mayonnaise",price=190,color={238,220,135}},
    cheese={label="Cheese",price=230,color={230,183,65}},
    turnip_pickles={label="Pickled turnip",price=120,color={217,181,163}},
    potato_pickles={label="Pickled potato",price=210,color={179,151,82}},
    tomato_jam={label="Tomato jam",price=180,color={188,66,55}},
    pumpkin_pickles={label="Pickled pumpkin",price=690,color={222,135,45}},
    goat_cheese={label="Goat cheese",price=400,color={241,231,204}},
    cranberry_jam={label="Cranberry jam",price=220,color={163,44,79}},
    cloth={label="Cloth",price=470,color={233,220,190}},
    truffle_oil={label="Truffle oil",price=1065,color={211,173,61}},
    apple_cider={label="Apple cider",price=300,color={206,153,68}},
    blueberry_juice={label="Blueberry juice",price=160,color={85,76,155}},
}

-- Additional recipes use distinct existing ingredients, preserving saved jobs.
A.product_order[#A.product_order+1]="sunflower_oil"
A.machines.oil_maker.inputs[#A.machines.oil_maker.inputs+1]="sunflower"
A.recipes.sunflower={machine="oil_maker",output="sunflower_oil",minutes=360}
A.products.sunflower_oil={label="Sunflower oil",price=220,color={235,194,76}}
A.product_order[#A.product_order+1]="wild_berry_jam"
A.machines.preserves_jar.inputs[#A.machines.preserves_jar.inputs+1]="wild_berry"
A.recipes.wild_berry={machine="preserves_jar",output="wild_berry_jam",minutes=1200}
A.products.wild_berry_jam={label="Wild berry jam",price=190,color={128,66,122}}
A.product_order[#A.product_order+1]="pickled_leek"
A.machines.preserves_jar.inputs[#A.machines.preserves_jar.inputs+1]="wild_leek"
A.recipes.wild_leek={machine="preserves_jar",output="pickled_leek",minutes=1200}
A.products.pickled_leek={label="Pickled wild leek",price=160,color={128,157,85}}
A.product_order[#A.product_order+1]="pickled_mushroom"
A.machines.preserves_jar.inputs[#A.machines.preserves_jar.inputs+1]="forest_mushroom"
A.recipes.forest_mushroom={machine="preserves_jar",output="pickled_mushroom",minutes=1200}
A.products.pickled_mushroom={label="Pickled forest mushroom",price=270,color={157,114,80}}
A.product_order[#A.product_order+1]="winter_root_juice"
A.machines.keg.inputs[#A.machines.keg.inputs+1]="winter_root"
A.recipes.winter_root={machine="keg",output="winter_root_juice",minutes=600}
A.products.winter_root_juice={label="Winter root juice",price=180,color={183,124,86}}
A.product_order[#A.product_order+1]="maple_candy"
A.machines.preserves_jar.inputs[#A.machines.preserves_jar.inputs+1]="maple_syrup"
A.recipes.maple_syrup={machine="preserves_jar",output="maple_candy",minutes=600}
A.products.maple_candy={label="Maple candy",price=450,color={193,125,45}}
-- Recipe identity is machine + ingredient; legacy jobs retain their input field.
A.by_machine={}
for _,machine in ipairs(A.machine_order) do
    A.by_machine[machine]={}
    for _,input in ipairs(A.machines[machine].inputs) do
        A.by_machine[machine][input]=A.recipes[input]
    end
end
function A.recipe(machine,input)
    return A.by_machine[machine] and A.by_machine[machine][input]
end
A.product_order[#A.product_order+1]="blueberry_jam"
A.machines.preserves_jar.inputs[#A.machines.preserves_jar.inputs+1]="blueberry"
A.by_machine.preserves_jar.blueberry={machine="preserves_jar",output="blueberry_jam",minutes=1200}
A.products.blueberry_jam={label="Blueberry jam",price=170,color={86,68,143}}
A.product_order[#A.product_order+1]="apple_jam"
A.machines.preserves_jar.inputs[#A.machines.preserves_jar.inputs+1]="apple"
A.by_machine.preserves_jar.apple={machine="preserves_jar",output="apple_jam",minutes=1200}
A.products.apple_jam={label="Apple jam",price=250,color={201,151,65}}
A.product_order[#A.product_order+1]="cranberry_juice"
A.machines.keg.inputs[#A.machines.keg.inputs+1]="cranberry"
A.by_machine.keg.cranberry={machine="keg",output="cranberry_juice",minutes=600}
A.products.cranberry_juice={label="Cranberry juice",price=210,color={169,48,75}}
A.product_order[#A.product_order+1]="tomato_juice"
A.machines.keg.inputs[#A.machines.keg.inputs+1]="tomato"
A.by_machine.keg.tomato={machine="keg",output="tomato_juice",minutes=600}
A.products.tomato_juice={label="Tomato juice",price=150,color={185,69,48}}
A.product_order[#A.product_order+1]="pumpkin_juice"
A.machines.keg.inputs[#A.machines.keg.inputs+1]="pumpkin"
A.by_machine.keg.pumpkin={machine="keg",output="pumpkin_juice",minutes=900}
A.products.pumpkin_juice={label="Pumpkin juice",price=720,color={230,151,56}}
A.product_order[#A.product_order+1]="wild_berry_juice"
A.machines.keg.inputs[#A.machines.keg.inputs+1]="wild_berry"
A.by_machine.keg.wild_berry={machine="keg",output="wild_berry_juice",minutes=600}
A.products.wild_berry_juice={label="Wild berry juice",price=180,color={128,66,122}}
function A.price(key,artisan)
    local p=A.products[key]
    if not p then return end
    return math.floor(p.price*(artisan and 140 or 100)/100)
end
function A.start(machine,input,stamp)
    local r=A.recipe(machine,input)
    if not r or r.machine~=machine then return end
    return {input=input,finish=stamp+r.minutes,output=r.output}
end
function A.progress(machine,job,stamp)
    if type(job)~="table" or type(job.finish)~="number" then return 0 end
    local recipe=A.recipe(machine,job.input)
    if not recipe or (job.output and job.output~=recipe.output) or recipe.machine~=machine then return 0 end
    return math.max(0,math.min(1,1-(job.finish-stamp)/recipe.minutes))
end
function A.result(machine,job,stamp)
    if type(job)~="table" or type(job.finish)~="number" then return end
    local r=A.recipe(machine,job.input)
    if r and (not job.output or job.output==r.output) and r.machine==machine and stamp>=job.finish then return r.output end
end
A.queue_capacity=5
-- The head retains the legacy lc_job format. Completed products occupy
-- a slot until collected; following jobs run on their original schedule.
function A.enqueue(machine,jobs,input,stamp)
    if #jobs>=A.queue_capacity then return false end
    local tail=jobs[#jobs]
    local job=A.start(machine,input,tail and math.max(stamp,tail.finish) or stamp)
    if not job then return false end
    jobs[#jobs+1]=job
    return true
end
function A.queue_state(machine,jobs,stamp)
    local ready,working=0,nil
    for _,job in ipairs(jobs) do
        if A.result(machine,job,stamp) then ready=ready+1
        elseif not working then working=job end
    end
    return ready,working
end
return A
