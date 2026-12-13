local S=dofile("mods/lifecraft_life/skill_rules.lua")
assert(S.level(0)==0 and S.level(99)==0 and S.level(100)==1)
assert(S.level(2150)==5 and S.level(14999)==9 and S.level(15000)==10)
assert(S.add(14990,50)==15000 and S.add(100,-2)==100)
assert(S.cost(2,0)==2 and S.cost(2,3)==1 and S.cost(2,10)==1)
local M=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local counts={}
for z=M.min,M.max do for x=M.min,M.max do
    local k=D.at(M,x,z)
    if k then
        local zone=M.zone(x,z)
        assert(zone=="farm" or zone=="field" or zone=="forest")
        if zone=="farm" then assert(x>=-105 and z>=37) end
        assert(k==D.at(M,x,z))
        for dz=-2,2 do for dx=-2,2 do assert(not M.tree(x+dx,z+dz)) end end
        counts[k]=(counts[k] or 0)+1
    end
end end
for _,k in ipairs({"loose_rock","fallen_branch","weeds","wild_herb"}) do assert((counts[k] or 0)>0,k) end
print("Skill and resource checks passed")
