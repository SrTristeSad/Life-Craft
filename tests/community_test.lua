local C=dofile("mods/lifecraft_life/community_rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local s=C.new()
assert(C.donate(s,"crops","turnip",2)==2)
assert(C.remaining(s,"crops","turnip")==1)
assert(C.donate(s,"crops","turnip",100)==1)
assert(C.donate(s,"crops","turnip",1)==0)
assert(C.donate(s,"crops","stone",20)==0)
assert(C.donate(s,"crops","potato",-1)==0)
assert(C.donate(s,"crops","potato",1.5)==0)
assert(C.claim(s,"crops")==0)
local total=0
for i,id in ipairs(C.order) do
    for _,row in ipairs(C.collections[id].items) do
        local remaining=C.remaining(s,id,row[1])
        assert(C.donate(s,id,row[1],row[2])==remaining)
    end
    assert(C.complete(s,id))
    local reward=C.claim(s,id)
    assert(reward==C.collections[id].reward+(i==#C.order and C.final_reward or 0))
    total=total+reward
    assert(C.claim(s,id)==0)
end
assert(C.completed(s)==5 and s.finished and total==7600)
local other=C.new()
assert(C.completed(other)==0 and not other.finished)
local h=S.plot("community_center")
local q=S.stations.community
assert(M.zone(q.x,q.z)=="town")
assert(S.house_node(h,q.x,q.y-1,q.z)=="planks" and not S.house_node(h,q.x,q.y,q.z))
for _,p in ipairs({{50,61},{60,61},{50,66},{60,66},{55,68}}) do
    assert(S.house_node(h,p[1],8,p[2])=="planks" and not S.house_node(h,p[1],9,p[2]))
end
print("Community collections and restoration checks passed")

local elevated=assert(loadfile("mods/lifecraft_world/structures.lua"))(function(plot)
 return plot=="town" and 12 or 8
end)
local original=C.fixtures(8)
local raised=C.fixtures(elevated.stations.community.y-1)
local h=elevated.plot("community_center")
for _,id in ipairs(C.order) do
 local q=assert(raised[id])
 assert(q.y==13 and q.x==original[id].x and q.z==original[id].z)
 assert(elevated.house_node(h,q.x,q.y-1,q.z)=="planks")
 assert(not elevated.house_node(h,q.x,q.y,q.z))
end
print("Community restoration displays follow the elevated building")
