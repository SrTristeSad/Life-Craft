local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local T=S.town_prefab
local R=dofile("mods/lifecraft_npcs/route_rules.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local open=R.static_grid(M,S,V)
local count=0
local used={}
for _,id in ipairs({"general_store","blacksmith","inn","clinic","carpentry","museum","community_center","home_west","home_east"}) do
    local h=S.plot(id)
    local center=h.x+math.floor(h.w/2)
    local cells=0
    for z=h.z-1,h.z+h.d do for x=h.x-1,h.x+h.w do for y=9,22 do
        local base=S.house_node(h,x,y,z)
        local target=S.architecture(h,x,y,z,base)
        if base==h.wall or base=="trunk" or base==h.roof then
            local d=assert(T.defs[target],id.." missing shell")
            assert(d.profile==id and d.base==base)
            assert(S.town_upgrade_at(x,y,z,base)==target)
            assert(S.town_upgrade_at(x,y,z,d.old)==target)
            assert(not S.town_upgrade_at(x,y,z,target))
            assert(not S.town_upgrade_at(x,y,z,"air"))
            assert(not S.town_upgrade_at(x,y,z,"wooden_chair"))
            used[target]=true; cells=cells+1
        else
            assert(target==base,"opening or floor altered")
        end
    end end end
    local declared=0
    for _ in pairs(T.cells[id]) do declared=declared+1 end
    assert(cells==declared and cells>200,id.." coverage")
    assert(open(center,h.z) and open(center,h.z+1),"entrance blocked")
    count=count+cells
end
local meshes={}
for _,name in ipairs(T.names) do
    local d=T.defs[name]
    assert(used[name],name.." unused")
    if not meshes[d.model] then
        local file=assert(io.open("mods/lifecraft_world/models/lc_"..d.model..".obj","r"))
        local vertices,faces=0,0
        for line in file:lines() do
            local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
            if x then
                x,y,z=tonumber(x),tonumber(y),tonumber(z)
                assert(math.abs(x)<=.50001 and y>=-.701 and y<=.50001 and z>=-1.08001 and z<=.50001)
                vertices=vertices+1
            elseif line:match("^f ") then faces=faces+1 end
        end
        file:close(); assert(vertices>0 and faces>0)
        meshes[d.model]=true
    end
end
for _,h in ipairs(S.houses) do if h.x>=0 and not h.purchased then assert(T.cells[h.id],h.id.." missing prefab") end end
print("Nine town prefabs, bounded geometry, legacy migration and preserved entrances passed: "..count.." cells")
