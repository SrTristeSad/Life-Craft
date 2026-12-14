local L=lifecraft_life
local B=dofile(core.get_modpath("lifecraft_life").."/building_rules.lua")
local M=lifecraft_world.layout
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local P="lifecraft_life:"
L.building_rules=B
function L.is_build_site(pos) return B.site(M,S,pos) end
local function near(p,pos)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=6
        and B.site(M,S,pos) and not core.is_protected(pos,p:get_player_name())
end
local function owner(pos,p)
    return near(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name()
end
L.can_dig_building=owner
-- Preview and placement share the same read-only validation. Confirming
-- placement checks the current world again instead of trusting the preview.
function L.build_rotation(p)
    return B.rotation(p:get_meta():get_string("lc_build_rotation"),core.dir_to_facedir(p:get_look_dir()))
end
local function occupied(pos)
    for _,obj in ipairs(core.get_objects_inside_radius(pos,0.9)) do
        local ent=obj:get_luaentity()
        if not ent or (ent.name~=P.."build_preview_marker" and ent.name~=P.."garden_bird") then return true end
    end
    return false
end
function L.check_build_placement(stack,p,pointed)
    local key=stack:get_name():match("^lifecraft_life:(.+)$")
    if not B.pieces[key] or stack:is_empty() then return false,"Select a building piece." end
    if not p or not p:is_player() or not p:get_pos() then return false,"Player required." end
    if not pointed or pointed.type~="node" then return false,"Aim at ground or an owned support." end
    local pos,under=pointed.above,pointed.under
    if not pos or not under or not B.adjacent(pos,under) then return false,"Aim at an adjacent face." end
    if vector.distance(p:get_pos(),pos)>6 then return false,"Out of reach." end
    if not B.site(M,S,pos) then return false,"Outside the free building area." end
    if core.is_protected(pos,p:get_player_name()) or core.is_protected(under,p:get_player_name()) then
        return false,"Protected position."
    end
    local a,b=core.get_node_or_nil(pos),core.get_node_or_nil(under)
    if not a or not b or a.name=="ignore" or b.name=="ignore" then return false,"Terrain not loaded." end
    if a.name~="air" then return false,"Target is occupied." end
    if not B.piece_anchor(key,M,S,pos,under,b.name,core.get_meta(under):get_string("owner"),p:get_player_name()) then
        return false,B.garden[key] and "Requires grass or the top of your own floor." or "Requires natural grass or your own support."
    end
    if occupied(pos) then return false,"An entity is in the way." end
    if key=="build_door" then
        local upper={x=pos.x,y=pos.y+1,z=pos.z}
        if not B.site(M,S,upper) or core.is_protected(upper,p:get_player_name()) then return false,"Door needs two unprotected building cells." end
        local head=core.get_node_or_nil(upper)
        if not head or head.name=="ignore" then return false,"Door headroom is not loaded." end
        if head.name~="air" then return false,"Door needs two empty cells." end
        if occupied(upper) then return false,"An entity is in the doorway." end
    end
    return true,"Ready to place."
end
function L.place_building_piece(stack,p,pointed)
    local valid,reason=L.check_build_placement(stack,p,pointed)
    if not valid then
        if L.notify and p and p:is_player() then L.notify(p,"building_invalid",reason) end
        return stack
    end
    local pos=pointed.above
    local key=stack:get_name():match("^lifecraft_life:(.+)$")
    if key=="build_door" then return L.place_custom_door(stack,p,pos) end
    local placed=B.garden[key] and B.garden_name(key,L.season()) or key
    if not placed or not core.registered_nodes[P..placed] then return stack end
    core.set_node(pos,{name=P..placed,param2=L.build_rotation(p)})
    if core.get_node(pos).name~=P..placed then return stack end
    core.get_meta(pos):set_string("owner",p:get_player_name())
    stack:take_item(1)
    if L.sound_effect then L.sound_effect(p,key=="build_wall_stone" and "metal" or "wood",.28,pos) end
    return stack
end
function L.can_furnish_custom(p,pos)
    if not near(p,pos) then return false end
    local floor={x=pos.x,y=pos.y-1,z=pos.z}
    local n=core.get_node_or_nil(floor)
    return n and B.decode(n.name:match("^lifecraft_life:(.+)$"))=="build_floor" and not core.is_protected(floor,p:get_player_name())
        and core.get_meta(floor):get_string("owner")==p:get_player_name() or false
end
function L.toggle_build_gate(pos,p)
    if not owner(pos,p) then return false end
    local n=core.get_node_or_nil(pos)
    if not n then return false end
    local base,finish=B.decode(n.name:match("^lifecraft_life:(.+)$"))
    if base~="build_gate" and base~=B.open_gate then return false end
    local close=base==B.open_gate
    if close and occupied(pos) then return false end
    core.swap_node(pos,{name=P..B.variant(close and "build_gate" or B.open_gate,finish),param1=n.param1,param2=n.param2})
    if L.sound_effect then L.sound_effect(p,"wood",.22,pos) end
    return true
end
local function tex(a,b,style)
    local pixels={}
    for y=0,15 do for x=0,15 do
        local mark=style=="planks" and (y%5==0 or (x+(math.floor(y/5)%2)*8)%16==0)
            or style=="masonry" and (y%6==0 or (x+(math.floor(y/6)%2)*5)%10==0)
            or style=="roof" and (y%4==0 or (x+(math.floor(y/4)%2)*3)%6==0)
            or style=="grain" and (x%6==0 or (x*3+y*7)%29==0)
        local c=mark and b or a
        pixels[#pixels+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(pixels)))
end
local wood=tex({173,130,83},{128,88,54},"planks")
local grain=tex({162,115,69},{116,79,49},"grain")
local stone=tex({149,153,145},{102,108,104},"masonry")
local roof=tex({159,78,60},{112,51,42},"roof")
local brass=tex({219,177,75},{166,127,46},"grain")
local stairs={}
for i=0,3 do stairs[#stairs+1]={-.5,-.5,-.5+i*.25,.5,-.25+i*.25,-.25+i*.25} end
local gate_posts={{-.5,-.5,-.10,-.38,.5,.10},{.38,-.5,-.10,.5,.5,.10}}
local gate_closed={gate_posts[1],gate_posts[2],{-.38,-.30,-.065,.38,-.14,.065},{-.38,.12,-.065,.38,.28,.065},{-.05,-.38,-.08,.05,.36,.08}}
local gate_open={gate_posts[1],gate_posts[2],{-.46,-.30,0,-.33,-.14,.5},{-.46,.12,0,-.33,.28,.5},{-.46,-.38,.40,-.33,.36,.5}}
-- Mesh roofs have bounded stepped collision boxes; the visible surfaces are smooth.
local slopes,ridges={},{}
for i=0,7 do
    local z1=-.5+i/8
    slopes[#slopes+1]={-.5,-.5,z1,.5,-.5+(i+1)/8,z1+1/8}
    local high=math.min(1,(i<4 and i+1 or 8-i)/4)
    ridges[#ridges+1]={-.5,-.5,z1,.5,-.5+high,z1+1/8}
end
local geometry={
    build_roof_slope=slopes,build_roof_ridge=ridges,
    build_half_wall={{-.5,-.5,-.5,.5,0,.5}},
    build_pillar={{-.17,-.5,-.17,.17,.5,.17},{-.27,-.5,-.27,.27,-.35,.27},{-.25,.35,-.25,.25,.5,.25}},
    build_window={{-.5,-.5,-.10,.5,-.34,.10},{-.5,.34,-.10,.5,.5,.10},{-.5,-.34,-.10,-.34,.34,.10},{.34,-.34,-.10,.5,.34,.10},{-.055,-.34,-.06,.055,.34,.06},{-.34,-.055,-.06,.34,.055,.06}},
    build_roof={{-.5,.25,-.5,.5,.5,.5}},
    build_stairs=stairs,build_gate=gate_closed,build_gate_open=gate_open,
    build_lamp={{-.24,-.5,-.24,.24,-.36,.24},{-.06,-.36,-.06,.06,.13,.06},{-.19,.13,-.19,.19,.43,.19},{-.24,.43,-.24,.24,.5,.24}},
    build_path={{-.5,-.5,-.5,.5,-.41,.5}},
}
local textures={build_wall_wood=wood,build_wall_stone=stone,build_floor=wood,build_roof=roof,
    build_roof_slope=roof,build_roof_ridge=roof,build_half_wall=wood,build_lamp=brass,build_path=wood}
local styles={
    build_wall_stone="masonry",build_roof="roof",build_roof_slope="roof",build_roof_ridge="roof",
    build_wall_wood="planks",build_floor="planks",build_half_wall="planks",build_path="planks",
}
local palettes={
    light={{218,210,185},{173,162,139}},
    dark={{101,75,58},{70,52,41}},
    sage={{126,157,116},{81,111,76}},
    slate={{108,143,166},{66,95,116}},
}
local finish_textures={}
local function texture_for(base,finish)
    if finish=="natural" then return textures[base] or grain end
    local style=styles[base] or "grain"
    local key=style..":"..finish
    if not finish_textures[key] then
        local c=palettes[finish]
        finish_textures[key]=tex(c[1],c[2],style)
    end
    return finish_textures[key]
end
local meshes={build_roof_slope="lc_roof_slope.obj",build_roof_ridge="lc_roof_ridge.obj"}
local function register(base,finish)
    local id=finish=="natural" and base or assert(B.variant(base,finish))
    local drop=base==B.open_gate and "build_gate" or base
    local label=base==B.open_gate and "Wooden gate (open)" or B.pieces[base].label
    if finish~="natural" then label=label.." ("..B.finish_labels[finish]..")" end
    local boxes=geometry[base]
    local groups={dig_immediate=3,lc_build_piece=1}
    if finish~="natural" or base==B.open_gate then groups.not_in_creative_inventory=1 end
    local def={description=label,tiles={texture_for(base,finish)},paramtype2="facedir",
        groups=groups,drop=P..drop,can_dig=owner,on_place=L.place_building_piece,
        range=5,node_placement_prediction="",node_dig_prediction=""}
    if boxes then
        def.drawtype=meshes[base] and "mesh" or "nodebox"
        def.mesh=meshes[base]
        def.paramtype="light"
        if not meshes[base] then def.node_box={type="fixed",fixed=boxes} end
        def.collision_box={type="fixed",fixed=boxes}
        def.selection_box={type="fixed",fixed=boxes}
        def.sunlight_propagates=true
    end
    if base=="build_path" then def.walkable=false end
    if base=="build_lamp" then def.light_source=12 end
    if base=="build_gate" or base==B.open_gate then
        def.on_rightclick=function(pos,node,p,stack)
            L.toggle_build_gate(pos,p)
            return stack
        end
    end
    core.register_node(P..id,def)
end
for _,base in ipairs(B.order) do
    if not B.garden[base] and base~="build_door" then
        register(base,"natural")
        if B.finishable(base) then
            for _,finish in ipairs(B.finishes) do if finish~="natural" then register(base,finish) end end
        end
    end
end
for _,finish in ipairs(B.finishes) do register(B.open_gate,finish) end

-- Refinish existing owned pieces without changing their shape, orientation,
-- metadata, or resource value. Only a successful color change spends a kit.
function L.finish_building(stack,p,pos)
    if stack:get_name()~=P.."finish_kit" or stack:is_empty() then return stack,"Select a finishing kit." end
    if not pos or not owner(pos,p) then return stack,"Only your nearby building pieces can be finished." end
    local node=core.get_node_or_nil(pos)
    if not node then return stack,"Terrain not loaded." end
    local base,current=B.decode(node.name:match("^lifecraft_life:(.+)$"))
    if not base or not B.finishable(base) then return stack,"This piece cannot be finished." end
    local finish=p:get_meta():get_string("lc_build_finish")
    if not B.finish_labels[finish] then finish="light" end
    if current==finish then return stack,"This piece already has that finish." end
    local target=P..B.variant(base,finish)
    if not core.registered_nodes[target] then return stack,"Finish unavailable." end
    core.swap_node(pos,{name=target,param1=node.param1,param2=node.param2})
    if core.get_node(pos).name~=target then return stack,"Finish unavailable." end
    stack:take_item(1)
    if L.sound_effect then L.sound_effect(p,"wood",.18,pos) end
    return stack,"Applied "..B.finish_labels[finish].."."
end
local function finish_use(stack,p,pointed)
    if not pointed or pointed.type~="node" then return stack end
    local result,msg=L.finish_building(stack,p,pointed.under)
    if msg and L.notify then L.notify(p,"building_finish",msg) end
    return result
end
core.register_craftitem(P.."finish_kit",{
    description="Finishing kit (choose color with /finish)",
    inventory_image=tex({189,173,133},{103,131,104},"planks"),
    range=5,on_use=finish_use,on_place=finish_use,
})
core.register_chatcommand("finish",{
    params="[natural|light|dark|sage|slate]",description="Select the color of your finishing kit",
    func=function(name,param)
        local p=core.get_player_by_name(name)
        if not p then return false,"Not connected." end
        local meta=p:get_meta()
        if param~="" then
            if not B.finish_labels[param] then return false,"Choose natural, light, dark, sage or slate." end
            meta:set_string("lc_build_finish",param)
        end
        local selected=meta:get_string("lc_build_finish")
        if not B.finish_labels[selected] then selected="light" end
        return true,"Finish: "..B.finish_labels[selected]..". Use a finishing kit on your building piece."
    end,
})
