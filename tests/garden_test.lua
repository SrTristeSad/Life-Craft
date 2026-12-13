local B=dofile("mods/lifecraft_life/building_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local recipes=C.list("garden")
assert(#recipes==6 and #B.garden_order==6)
local seen,seasonal={},0
local q={x=-70,y=9,z=48}
local ground={x=q.x,y=8,z=q.z}
local top={x=q.x,y=10,z=q.z}
for _,r in ipairs(recipes) do
    local id=r.id
    assert(B.garden[id] and r.category=="garden" and not seen[id])
    seen[id]=true
    assert(not B.finishable(id) and not B.pieces[id].support)
    assert(B.piece_anchor(id,M,S,q,ground,"lifecraft_world:grass","","alice"))
    assert(B.piece_anchor(id,M,S,top,q,"lifecraft_life:build_floor_finish_sage","alice","alice"))
    assert(not B.piece_anchor(id,M,S,top,q,"lifecraft_life:build_floor_finish_sage","bob","alice"))
    assert(not B.piece_anchor(id,M,S,top,q,"lifecraft_life:build_wall_wood","alice","alice"))
    assert(not B.piece_anchor(id,M,S,{x=q.x+1,y=q.y,z=q.z},q,"lifecraft_life:build_floor","alice","alice"))
    assert(not B.anchor(M,S,top,q,"lifecraft_life:"..id,"alice","alice"))
    for season=1,4 do
        local name=assert(B.garden_name(id,season))
        local base,current=B.garden_decode(name)
        assert(base==id and current==(B.garden[id].seasonal and season or 1))
        if season~=1 and name~=id then seasonal=seasonal+1 end
    end
    local file=assert(io.open("mods/lifecraft_life/models/lc_"..id..".obj","r"))
    local verts,faces=0,0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            for _,v in ipairs({x,y,z}) do assert(math.abs(tonumber(v))<=.500001,id.." out of bounds") end
            verts=verts+1
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(faces>=20 and verts==faces*3 and faces<1000)
end
assert(seasonal==9)
assert(not B.garden_name("garden_bench",5))
assert(not B.garden_decode("garden_bench_season_2"))
assert(not B.garden_decode("garden_hedge_season_1"))
print("Six garden recipes, nine seasonal variants, original mesh bounds and placement rules passed")
