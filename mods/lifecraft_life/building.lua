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
-- Exact air targets only. Unlike native buildable_to replacement, this
-- never silently overwrites crops, machines, furniture or terrain.
function L.place_building_piece(stack,p,pointed)
    local key=stack:get_name():match("^lifecraft_life:(.+)$")
    if not B.pieces[key] or stack:is_empty() or not pointed or pointed.type~="node" then return stack end
    local pos,under=pointed.above,pointed.under
    if not pos or not under or not near(p,pos) or not B.adjacent(pos,under) then return stack end
    local a,b=core.get_node_or_nil(pos),core.get_node_or_nil(under)
    if not a or a.name~="air" or not b or b.name=="ignore" or core.is_protected(under,p:get_player_name()) then return stack end
    local name=p:get_player_name()
    if not B.anchor(M,S,pos,under,b.name,core.get_meta(under):get_string("owner"),name) then return stack end
    -- A conservative occupancy guard prevents placing blocks on players,
    -- mounted animals, or other entities in the target cell.
    if #core.get_objects_inside_radius(pos,0.9)>0 then return stack end
    local param2=core.dir_to_facedir(p:get_look_dir())
    core.set_node(pos,{name=P..key,param2=param2})
    if core.get_node(pos).name~=P..key then return stack end
    core.get_meta(pos):set_string("owner",name)
    stack:take_item(1)
    if L.sound_effect then L.sound_effect(p,key=="build_wall_stone" and "metal" or "wood",.28,pos) end
    return stack
end
function L.can_furnish_custom(p,pos)
    if not near(p,pos) then return false end
    local floor={x=pos.x,y=pos.y-1,z=pos.z}
    local n=core.get_node_or_nil(floor)
    return n and n.name==P.."build_floor" and not core.is_protected(floor,p:get_player_name())
        and core.get_meta(floor):get_string("owner")==p:get_player_name() or false
end
function L.toggle_build_gate(pos,p)
    if not owner(pos,p) then return false end
    local n=core.get_node_or_nil(pos)
    if not n or (n.name~=P.."build_gate" and n.name~=P..B.open_gate) then return false end
    local close=n.name==P..B.open_gate
    if close and #core.get_objects_inside_radius(pos,0.9)>0 then return false end
    core.swap_node(pos,{name=P..(close and "build_gate" or B.open_gate),param2=n.param2})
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
local geometry={
    build_pillar={{-.17,-.5,-.17,.17,.5,.17},{-.27,-.5,-.27,.27,-.35,.27},{-.25,.35,-.25,.25,.5,.25}},
    build_window={{-.5,-.5,-.10,.5,-.34,.10},{-.5,.34,-.10,.5,.5,.10},{-.5,-.34,-.10,-.34,.34,.10},{.34,-.34,-.10,.5,.34,.10},{-.055,-.34,-.06,.055,.34,.06},{-.34,-.055,-.06,.34,.055,.06}},
    build_roof={{-.5,.25,-.5,.5,.5,.5}},
    build_stairs=stairs,build_gate=gate_closed,build_gate_open=gate_open,
    build_lamp={{-.24,-.5,-.24,.24,-.36,.24},{-.06,-.36,-.06,.06,.13,.06},{-.19,.13,-.19,.19,.43,.19},{-.24,.43,-.24,.24,.5,.24}},
    build_path={{-.5,-.5,-.5,.5,-.41,.5}},
}
local textures={build_wall_wood=wood,build_wall_stone=stone,build_floor=wood,build_roof=roof,build_lamp=brass,build_path=wood}
local function register(id,label,drop,hidden)
    local boxes=geometry[id]
    local groups={dig_immediate=3,lc_build_piece=1}
    if hidden then groups.not_in_creative_inventory=1 end
    local def={description=label,tiles={textures[id] or grain},paramtype2="facedir",
        groups=groups,drop=P..drop,can_dig=owner,on_place=L.place_building_piece}
    if boxes then
        def.drawtype="nodebox"; def.paramtype="light"
        def.node_box={type="fixed",fixed=boxes}
        def.collision_box={type="fixed",fixed=boxes}
        def.selection_box={type="fixed",fixed=boxes}
        def.sunlight_propagates=true
    end
    if id=="build_path" then def.walkable=false end
    if id=="build_lamp" then def.light_source=12 end
    if id=="build_gate" or id==B.open_gate then
        def.on_rightclick=function(pos,node,p,stack)
            L.toggle_build_gate(pos,p)
            return stack
        end
    end
    core.register_node(P..id,def)
end
for _,id in ipairs(B.order) do register(id,B.pieces[id].label,id,false) end
register(B.open_gate,"Wooden gate (open)","build_gate",true)
