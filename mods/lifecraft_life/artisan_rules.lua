-- Machine recipes are authoritative server-side and shared with shipping.
local A={}
A.machine_order={"mayonnaise_machine","cheese_press","preserves_jar"}
A.product_order={"mayonnaise","cheese","turnip_pickles","potato_pickles","tomato_jam","pumpkin_pickles"}
A.machines={
    mayonnaise_machine={label="Mayonnaise machine",level=2,ingredients={wood=15,stone=15,copper_bar=1},inputs={"egg"}},
    cheese_press={label="Cheese press",level=6,ingredients={wood=45,stone=45,copper_bar=1},inputs={"milk"}},
    preserves_jar={label="Preserves jar",level=4,ingredients={wood=50,stone=40,coal=8},inputs={"turnip","potato","tomato","pumpkin"}},
}
A.recipes={
    egg={machine="mayonnaise_machine",output="mayonnaise",minutes=180},
    milk={machine="cheese_press",output="cheese",minutes=200},
    turnip={machine="preserves_jar",output="turnip_pickles",minutes=1200},
    potato={machine="preserves_jar",output="potato_pickles",minutes=1200},
    tomato={machine="preserves_jar",output="tomato_jam",minutes=1200},
    pumpkin={machine="preserves_jar",output="pumpkin_pickles",minutes=1200},
}
A.products={
    mayonnaise={label="Mayonnaise",price=190,color={238,220,135}},
    cheese={label="Cheese",price=230,color={230,183,65}},
    turnip_pickles={label="Pickled turnip",price=120,color={217,181,163}},
    potato_pickles={label="Pickled potato",price=210,color={179,151,82}},
    tomato_jam={label="Tomato jam",price=180,color={188,66,55}},
    pumpkin_pickles={label="Pickled pumpkin",price=690,color={222,135,45}},
}
function A.price(key,artisan)
    local p=A.products[key]
    if not p then return end
    return math.floor(p.price*(artisan and 140 or 100)/100)
end
function A.start(machine,input,stamp)
    local r=A.recipes[input]
    if not r or r.machine~=machine then return end
    return {input=input,finish=stamp+r.minutes}
end
function A.result(machine,job,stamp)
    if type(job)~="table" or type(job.finish)~="number" then return end
    local r=A.recipes[job.input]
    if r and r.machine==machine and stamp>=job.finish then return r.output end
end
return A
