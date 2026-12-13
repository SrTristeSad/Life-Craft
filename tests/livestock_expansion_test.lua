local A=dofile("mods/lifecraft_animals/rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local seen={}
for _,kind in ipairs(A.order) do
    for i=1,A.species[kind].capacity do
        local q=A.position(kind,i)
        local key=q.x..":"..q.z
        assert(not seen[key])
        seen[key]=true
    end
    assert(E.prices[A.species[kind].product].sale>0)
end
local herd={A.new("sheep",1,1),A.new("sheep",2,1)}
for _,a in ipairs(herd) do a.friendship=500; A.feed(a,10) end
assert(A.breed(herd,herd[1],10) and herd[1].birth_slot==3)
assert(A.slot(herd,"sheep")==4 and not A.breed(herd,herd[2],10))
assert(A.births(herd,14)==0 and A.births(herd,15)==1 and #herd==3)
assert(A.births(herd,15)==0 and herd[3].slot==3)
local pig=A.new("pig",1,1)
A.feed(pig,10); A.advance(pig,11); assert(pig.ready==0)
A.feed(pig,11,true); A.advance(pig,12); assert(pig.ready==1)
local sheep=A.new("sheep",1,1)
A.feed(sheep,8); A.advance(sheep,9); assert(sheep.ready==1)
sheep.ready=0; A.feed(sheep,9); A.advance(sheep,10); assert(sheep.ready==0)
A.feed(sheep,11); A.advance(sheep,12); assert(sheep.ready==1)
assert(A.pasture({x=-120,y=9,z=78},"pig") and not A.pasture({x=-120,y=9,z=78},"chicken"))
local found={}
for _,r in ipairs(C.recipes) do found[r.id]=true end
assert(found.pasture_grass and found.fence)
print("Livestock expansion, breeding, pasture and shipping checks passed")
