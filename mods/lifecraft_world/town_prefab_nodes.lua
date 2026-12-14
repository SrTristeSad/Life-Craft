-- Baked continuous shop, smithy and inn architecture. Keep the previous
-- node's collision and dig/drop rules; protruding awnings are visual only.
local T=dofile(core.get_modpath("lifecraft_world").."/town_prefab_layout.lua")
local P="lifecraft_world:"
local F=dofile(core.get_modpath("lifecraft_world").."/town_finish_rules.lua")
local palettes={}
for profile,colors in pairs(T.palettes) do
    local pixels={}
    for y=1,8 do for slot,original in ipairs(colors) do for x=1,4 do
        local c=F.pixel(profile,slot,original,x,y)
        pixels[#pixels+1]=string.char(c[1],c[2],c[3],255)
    end end end
    palettes[profile]="[png:"..core.encode_base64(core.encode_png(#colors*4,8,table.concat(pixels)))
end
for _,name in ipairs(T.names) do
    local d=T.defs[name]
    local previous=assert(core.registered_nodes[P..d.old])
    local groups={}
    for k,v in pairs(previous.groups or {}) do groups[k]=v end
    groups.not_in_creative_inventory=1
    groups.lc_town_prefab=1
    core.register_node(P..name,{
        description=previous.description,drawtype="mesh",mesh="lc_"..d.model..".obj",visual_scale=1,
        tiles={{name=palettes[d.profile],backface_culling=false}},
        paramtype="light",sunlight_propagates=false,walkable=true,
        collision_box={type="regular"},selection_box={type="regular"},
        diggable=previous.diggable~=false,groups=groups,
        drop=previous.drop or (previous.diggable==false and "" or P..d.base),
    })
end
