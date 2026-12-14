local Q=dofile(core.get_modpath("lifecraft_world").."/slope_rules.lua")
local P="lifecraft_world:"
local function atlas(material)
    local data={}
    local tau=math.pi*2
    local top=material=="grass" and {117,163,81} or {133,138,132}
    local side=material=="grass" and {151,111,76} or top
    -- Match the existing terrain's subdued surface colors, with an earth
    -- face under the grassy top and a small softer fringe.
    for y=0,63 do for x=0,127 do
        local u,v=(x%64)/64*tau,y/64*tau
        local noise=.43*math.sin(2*u+v)+.25*math.cos(u-3*v)+.19*math.sin(5*u+3*v)+.13*math.cos(9*u-7*v)
        local c=x<64 and top or side
        local amount=x<64 and material=="grass" and 8 or 10
        local fringe=x>=64 and material=="grass" and math.max(0,math.min(1,(y-54)/5)) or 0
        local rgb={}
        for k=1,3 do rgb[k]=math.floor(math.max(0,math.min(255,c[k]*(1-fringe)+top[k]*fringe+noise*amount))+.5) end
        data[#data+1]=string.char(rgb[1],rgb[2],rgb[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(128,64,table.concat(data)))
end
for _,material in ipairs(Q.materials) do
    local original=assert(core.registered_nodes[P..material])
    local texture=atlas(material)
    for mask=1,14 do
        local boxes=Q.boxes(mask)
        local groups={}
        for k,v in pairs(original.groups or {}) do groups[k]=v end
        groups.not_in_creative_inventory=1
        groups.lc_natural_slope=1
        if material=="grass" then groups.lc_slope_grass=1 end
        core.register_node(P..Q.name(material,mask),{
            description=material=="grass" and "Grassy hillside" or "Rocky hillside",
            drawtype="mesh",mesh="lc_terrain_slope_"..mask..".obj",
            tiles={{name=texture,backface_culling=false}},visual_scale=1,
            paramtype="light",walkable=true,pointable=true,
            collision_box={type="fixed",fixed=boxes},
            selection_box={type="fixed",fixed=boxes},
            groups=groups,drop=P..material,
        })
    end
end
