-- Original garden meshes use a small, shared palette atlas.
local L=lifecraft_life
local B=L.building_rules
local P="lifecraft_life:"
local palettes={
    -- terracotta, wood, dark trim, soil, leaves, flowers, pale petals, stone, water, metal
    {{180,102,68},{163,117,76},{88,72,55},{82,66,47},{85,145,67},{241,176,82},{247,222,170},{156,161,155},{112,177,192},{72,82,85}},
    {{180,102,68},{163,117,76},{88,72,55},{82,66,47},{65,130,62},{235,128,133},{255,208,163},{156,161,155},{112,177,192},{72,82,85}},
    {{180,102,68},{163,117,76},{88,72,55},{82,66,47},{157,137,71},{211,120,59},{239,181,91},{156,161,155},{112,177,192},{72,82,85}},
    {{180,102,68},{163,117,76},{88,72,55},{82,66,47},{119,135,119},{203,221,212},{236,240,234},{156,161,155},{112,177,192},{72,82,85}},
}
local textures={}
local function texture(season)
    if textures[season] then return textures[season] end
    local rgba={}
    for y=0,7 do for x=0,79 do
        local color=palettes[season][math.floor(x/8)+1]
        rgba[#rgba+1]=string.char(color[1],color[2],color[3],255)
    end end
    textures[season]="[png:"..core.encode_base64(core.encode_png(80,8,table.concat(rgba)))
    return textures[season]
end
local boxes={
    garden_flowerpot={{-.22,-.5,-.22,.22,-.14,.22}},
    garden_planter={{-.46,-.5,-.26,.46,-.12,.26}},
    garden_hedge={{-.5,-.5,-.29,.5,.22,.29}},
    garden_bench={{-.46,-.5,-.22,.46,-.09,.22},{-.46,-.09,.14,.46,.38,.24}},
    garden_fence={{-.5,-.5,-.07,.5,.43,.07}},
    garden_birdbath={{-.24,-.5,-.24,.24,-.4,.24},{-.1,-.4,-.1,.1,.15,.1},{-.33,.12,-.33,.33,.27,.33}},
}
local selections={
    garden_flowerpot={{-.24,-.5,-.24,.24,.29,.24}},
    garden_planter={{-.46,-.5,-.29,.46,.31,.29}},
    garden_hedge={{-.5,-.5,-.31,.5,.29,.31}},
}
for _,id in ipairs(B.garden_order) do
    local d=B.garden[id]
    for season=1,(d.seasonal and 4 or 1) do
        local name=B.garden_name(id,season)
        local groups={dig_immediate=3,lc_build_piece=1,lc_garden=1}
        if d.seasonal then groups.lc_seasonal_garden=1 end
        if season~=1 then groups.not_in_creative_inventory=1 end
        local def={
            description=d.label,drawtype="mesh",mesh="lc_"..id..".obj",
            tiles={texture(season)},paramtype="light",paramtype2="facedir",
            sunlight_propagates=true,groups=groups,drop=P..id,
            collision_box={type="fixed",fixed=boxes[id]},
            selection_box={type="fixed",fixed=selections[id] or boxes[id]},
            range=5,can_dig=L.can_dig_building,on_place=L.place_building_piece,
            node_placement_prediction="",node_dig_prediction="",
        }
        if id=="garden_bench" then
            def.on_rightclick=function(pos,node,p,stack)
                if L.use_garden_bench then L.use_garden_bench(p,pos) end
                return stack
            end
            def.can_dig=function(pos,p)
                return L.can_dig_building(pos,p) and not (L.garden_bench_busy and L.garden_bench_busy(pos))
            end
        elseif id=="garden_birdbath" then
            def.on_rightclick=function(pos,node,p,stack)
                if p and p:is_player() and L.notify then L.notify(p,"birdbath","Small birds visit in clear daylight.") end
                return stack
            end
        end
        core.register_node(P..name,def)
    end
end
function L.refresh_garden(pos,season)
    local node=core.get_node_or_nil(pos)
    if not node then return false end
    local base,current=B.garden_decode(node.name:match("^lifecraft_life:(.+)$"))
    if not base or not B.garden[base].seasonal then return false end
    local desired=B.garden_name(base,season)
    if not desired or season==current then return false end
    core.swap_node(pos,{name=P..desired,param1=node.param1,param2=node.param2})
    return true
end
local function sync(pos) L.refresh_garden(pos,L.season()) end
core.register_abm({label="Seasonal garden plants",nodenames={"group:lc_seasonal_garden"},
    interval=5,chance=1,catch_up=false,action=sync})
core.register_lbm({name=P.."garden_season_v1",label="Synchronize loaded garden plants",
    nodenames={"group:lc_seasonal_garden"},run_at_every_load=true,action=sync})
