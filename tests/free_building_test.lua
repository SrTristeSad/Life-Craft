local B=dofile("mods/lifecraft_life/building_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local q={x=-70,y=9,z=48}
assert(B.site(M,S,q))
for _,p in ipairs({M.spawn,{x=-118,y=9,z=36},{x=-139,y=9,z=70},{x=-119,y=9,z=78},
    {x=-85,y=9,z=71},{x=-101,y=9,z=44},{x=70,y=9,z=60},{x=-70,y=19,z=48},{x=-70.5,y=9,z=48}}) do
    assert(not B.site(M,S,p))
end
for _,id in ipairs({"coop","barn","stable","house_upgrade"}) do
    local h=S.plot(id)
    for z=h.z-1,h.z+h.d do for x=h.x-1,h.x+h.w do
        assert(not B.site(M,S,{x=x,y=9,z=z}),id)
    end end
end
local below={x=q.x,y=8,z=q.z}
assert(B.anchor(M,S,q,below,"lifecraft_world:grass","","alice"))
assert(not B.anchor(M,S,q,{x=q.x+1,y=8,z=q.z},"lifecraft_world:grass","","alice"))
assert(not B.anchor(M,S,q,below,"lifecraft_life:tilled","","alice"))
local top={x=q.x,y=10,z=q.z}
assert(B.anchor(M,S,top,q,"lifecraft_life:build_wall_wood","alice","alice"))
assert(not B.anchor(M,S,top,q,"lifecraft_life:build_wall_wood","bob","alice"))
assert(not B.anchor(M,S,top,q,"lifecraft_life:build_gate","alice","alice"))
assert(not B.anchor(M,S,top,q,"lifecraft_life:chest","alice","alice"))
local seen={}
for _,r in ipairs(C.list("building")) do
    assert(not seen[r.id]); seen[r.id]=true
    if B.pieces[r.id] then
        assert(r.category==(B.garden[r.id] and "garden" or "building") and r.output==r.id and r.count>=1)
        assert(C.unlocked(r,r.level))
        for _,n in pairs(r.ingredients) do assert(n>=1 and n%1==0) end
    end
end
assert(#B.order==20)
for _,id in ipairs(B.order) do assert(seen[id]) end
assert(seen.bed and seen.fence and seen.gravel_path and not seen.field_snack)
assert(#C.list("all")==#C.recipes)
local door=B.recipe("build_door")
assert(door and door.count==1 and door.ingredients.wood==8 and B.pieces.build_door.height==2)
assert(not B.finishable("build_door") and not B.pieces.build_door.support)
assert(B.piece_anchor("build_door",M,S,q,below,"lifecraft_world:grass","","alice"))
assert(B.piece_anchor("build_door",M,S,top,q,"lifecraft_life:build_floor_finish_light","alice","alice"))
assert(not B.piece_anchor("build_door",M,S,top,q,"lifecraft_life:build_floor","bob","alice"))
assert(not B.piece_anchor("build_door",M,S,top,q,"lifecraft_life:build_wall_wood","alice","alice"))
assert(not B.piece_anchor("build_door",M,S,{x=q.x,y=18,z=q.z},{x=q.x,y=17,z=q.z},"lifecraft_life:build_floor","alice","alice"))
print("Twenty construction and garden recipes, door height, reserved plots, support and owner rules passed")
