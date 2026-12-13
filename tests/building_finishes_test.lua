local B=dofile("mods/lifecraft_life/building_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local seen={}
local painted=0
for _,id in ipairs(B.order) do
    local base,color=B.decode(id)
    assert(base==id and color=="natural")
    if B.finishable(id) then
        for _,finish in ipairs(B.finishes) do
            local variant=assert(B.variant(id,finish))
            local b,c=B.decode(variant)
            assert(b==id and c==finish and not seen[variant])
            seen[variant]=true
            if finish~="natural" then painted=painted+1 end
        end
    end
end
assert(painted==48)
for _,finish in ipairs(B.finishes) do
    local b,c=B.decode(B.variant(B.open_gate,finish))
    assert(b==B.open_gate and c==finish)
end
assert(not B.variant("build_lamp","sage"))
assert(not B.decode("build_wall_wood_finish_invalid") and not B.decode("build_wall_wood_finish_natural"))
local p={x=-70,y=9,z=48}
local top={x=-70,y=10,z=48}
assert(B.anchor(M,S,top,p,"lifecraft_life:build_wall_wood_finish_sage","alice","alice"))
assert(not B.anchor(M,S,top,p,"lifecraft_life:build_wall_wood_finish_sage","bob","alice"))
assert(not B.anchor(M,S,top,p,"lifecraft_life:build_gate_finish_sage","alice","alice"))
local recipes={}
for _,r in ipairs(C.list("building")) do recipes[r.id]=r end
assert(recipes.finish_kit.count==8 and recipes.finish_kit.ingredients.fiber==2)
for _,id in ipairs({"build_roof_slope","build_roof_ridge","build_half_wall"}) do assert(recipes[id] and B.pieces[id].support) end
for _,id in ipairs({"slope","ridge"}) do
    local file=assert(io.open("mods/lifecraft_life/models/lc_roof_"..id..".obj","r"))
    local faces=0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            for _,v in ipairs({x,y,z}) do assert(math.abs(tonumber(v))<=.5) end
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(faces==8)
end
print("Five finishes, variant support, three architectural pieces and roof mesh bounds passed")
