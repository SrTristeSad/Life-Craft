local M=dofile("mods/lifecraft_life/museum_rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local W=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local s=M.new()
assert(M.discover(s,"ancient_coin") and not M.discover(s,"ancient_coin"))
assert(M.count(s,"found")==1 and M.count(s,"donated")==0)
assert(not M.donate(s,"invalid"))
local n,gold=0,0
for _,page in ipairs(M.pages) do for _,key in ipairs(page) do
    assert(M.donate(s,key) and not M.donate(s,key))
    n=n+1
    local reward=M.rewards(s)
    assert(reward==(n==3 and 300 or n==6 and 750 or n==10 and 2000 or 0))
    gold=gold+reward
    assert(M.rewards(s)==0)
end end
assert(M.count(s,"found")==10 and M.count(s,"donated")==10 and gold==3050)
assert(M.count(M.new(),"found")==0)
for _,source in ipairs({"dig","mine","fish","gather"}) do assert(M.artifacts[M.find(source,0)]) end
assert(not M.find("mine",0.05) and not M.find("fish",0.06))
local q=S.stations.museum
local h=S.plot("museum")
assert(W.zone(q.x,q.z)=="town" and S.house_node(h,q.x,8,q.z)=="planks" and not S.house_node(h,q.x,9,q.z))
local spots=0
for z=W.min,W.max do for x=W.min,W.max do
    if D.at(W,x,z)=="artifact_spot" then
        local zone=W.zone(x,z)
        assert(zone=="forest" or zone=="field")
        spots=spots+1
    end
end end
assert(spots>0)
print("Museum collections, rewards and excavation placement passed")
