-- Register baked, bounded visual sections while retaining original node
-- collision, interaction and dig/drop semantics.
local F=dofile(core.get_modpath("lifecraft_world").."/farmhouse_prefab_layout.lua")
local P="lifecraft_world:"
-- Match the town's warmer plaster, timber and foundation finishes.
local finish={ [1]={242,223,187},[2]={211,189,151},[3]={108,73,46},[4]={163,117,75},[5]={105,109,100},[6]={151,150,134} }
local pixels={}
for y=1,8 do for slot,original in ipairs(F.palette) do for x=1,4 do
    local c=finish[slot] or original
    pixels[#pixels+1]=string.char(c[1],c[2],c[3],255)
end end end
local palette="[png:"..core.encode_base64(core.encode_png(#F.palette*4,8,table.concat(pixels)))
for _,name in ipairs(F.names) do
    local base=F.bases[name]
    local original=assert(core.registered_nodes[P..base])
    local groups={}
    for k,v in pairs(original.groups or {}) do groups[k]=v end
    groups.not_in_creative_inventory=1
    groups.lc_farmhouse_prefab=1
    core.register_node(P..name,{
        description="Farmhouse "..(base=="roof_red" and "roof" or "wall"),
        drawtype="mesh",mesh="lc_"..name..".obj",visual_scale=1,
        tiles={palette},paramtype="light",sunlight_propagates=false,
        walkable=true,collision_box={type="regular"},selection_box={type="regular"},
        diggable=original.diggable~=false,groups=groups,drop=P..base,
    })
end
