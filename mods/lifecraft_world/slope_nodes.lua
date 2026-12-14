-- Retain all 28 former slope IDs for save compatibility, but display
-- ordinary full terrain blocks until the LBM converts them to their base ID.
local Q=dofile(core.get_modpath("lifecraft_world").."/slope_rules.lua")
local P="lifecraft_world:"
for _,material in ipairs(Q.materials) do
    local original=assert(core.registered_nodes[P..material])
    for mask=1,14 do
        local groups={}
        for k,v in pairs(original.groups or {}) do groups[k]=v end
        groups.not_in_creative_inventory=1
        groups.lc_natural_slope=1
        if material=="grass" then groups.lc_slope_grass=1 end
        core.register_node(P..Q.name(material,mask),{
            description=original.description,drawtype="normal",
            tiles=original.tiles,paramtype="light",walkable=true,pointable=true,
            collision_box={type="regular"},selection_box={type="regular"},
            groups=groups,drop=P..material,
        })
    end
end
