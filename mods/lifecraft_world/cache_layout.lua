-- Deterministic, small surface landmarks. Independent of chunks and seasons.
-- The first valid candidate closest to the search centre is selected once.
local K={}
K.defs={
    {id="meadow",label="Forgotten boundary",zone="field",rect={-42,-52,-15,-20},
        clue="Search the open fields southeast of the farm, away from the main road.",gold=100,loot={fiber=8,herb=2}},
    {id="west_woods",label="Old woodsman's stash",zone="forest",rect={-181,8,-165,46},
        clue="A woodsman once hid supplies deep in the western forest.",gold=140,loot={wood=12,hardwood=2}},
    {id="north_woods",label="Moss-covered stones",zone="forest",rect={-38,158,-12,181},
        clue="Beyond the lake, search the northern forest west of the north road.",gold=180,loot={hardwood=3,maple_syrup=1}},
    {id="lakeside",label="Fisher's resting place",zone="lake_shore",rect={-94,106,-39,147},
        clue="Walk along the lake shore; look for two weathered stones.",gold=120,loot={bait=10,herb=2}},
    {id="coast",label="Washed-up supplies",zone="beach",rect={-92,-116,-42,-85},
        clue="Search the beach west of the coastal road, above the waterline.",gold=150,loot={stone=8,wood=8}},
    {id="highlands",label="Surveyor's refuge",zone="mountain",rect={151,146,176,175},
        clue="Climb the northeastern highlands, well beyond the mine entrance.",gold=250,loot={copper_bar=2,coal=3}},
}
local function clear(M,D,x,z,zone,h)
    if M.zone(x,z)~=zone or M.height(x,z)~=h or M.road(x,z) or D.at(M,x,z) then return false end
    for dz=-2,2 do for dx=-2,2 do
        if M.tree(x+dx,z+dz) then return false end
    end end
    return true
end
function K.layout(M,D)
    local sites={}
    for _,def in ipairs(K.defs) do
        local r=def.rect
        local cx,cz=(r[1]+r[3])/2,(r[2]+r[4])/2
        local best,dist
        for z=r[2],r[4] do for x=r[1],r[3] do
            local h=M.height(x,z)
            if clear(M,D,x,z,def.zone,h) and clear(M,D,x-1,z+1,def.zone,h)
                and clear(M,D,x+1,z+1,def.zone,h) and clear(M,D,x,z-1,def.zone,h) then
                local score=(x-cx)^2+(z-cz)^2
                if not dist or score<dist then best={x=x,y=h+1,z=z}; dist=score end
            end
        end end
        assert(best,"No safe cache position: "..def.id)
        local site={id=def.id,label=def.label,zone=def.zone,clue=def.clue,gold=def.gold,loot=def.loot,pos=best}
        site.fixtures={
            {x=best.x,y=best.y,z=best.z,node="exploration_cache"},
            {x=best.x-1,y=best.y,z=best.z+1,node="cache_marker"},
            {x=best.x+1,y=best.y,z=best.z+1,node="cache_marker"},
        }
        sites[#sites+1]=site
    end
    return sites
end
function K.floor(M,pos)
    local z=M.zone(pos.x,pos.z)
    if z=="beach" or z=="lake_shore" then return "sand" end
    if z=="mountain" and M.height(pos.x,pos.z)>=19 then return "stone" end
    return "grass"
end
return K
