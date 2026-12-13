local K=dofile("mods/lifecraft_world/cache_layout.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local X=dofile("mods/lifecraft_life/exploration_rules.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local sites=K.layout(M,D)
local repeated=K.layout(M,D)
assert(#sites==6)
local used={}
for i,s in ipairs(sites) do
    assert(s.pos.x==repeated[i].pos.x and s.pos.y==repeated[i].pos.y and s.pos.z==repeated[i].pos.z)
    assert(s.gold>0 and s.gold<=250 and #s.fixtures==3)
    for key,count in pairs(s.loot) do assert(count>=1 and count<=12 and (E.prices[key] or ({wood=true,stone=true,fiber=true,herb=true,bait=true,coal=true})[key])) end
    for _,d in ipairs(s.fixtures) do
        local k=d.x..":"..d.y..":"..d.z
        assert(not used[k]); used[k]=true
        assert(M.zone(d.x,d.z)==s.zone and M.height(d.x,d.z)+1==d.y and not M.road(d.x,d.z) and not D.at(M,d.x,d.z))
        for dz=-2,2 do for dx=-2,2 do assert(not M.tree(d.x+dx,d.z+dz)) end end
    end
end
local a,b={},{}
assert(not X.claim(a,sites[1].id))
assert(X.discover(a,sites[1].id))
assert(not X.discover(a,sites[1].id))
assert(X.claim(a,sites[1].id))
assert(not X.claim(a,sites[1].id))
assert(X.discover(b,sites[1].id) and X.claim(b,sites[1].id))
local found,claimed=X.count(X.normalize(a,sites),sites)
assert(found==1 and claimed==1)
assert(next(X.normalize({invalid="claimed"},sites))==nil)
print("Six deterministic exploration sites, valid loot and personal claim ledgers passed")
