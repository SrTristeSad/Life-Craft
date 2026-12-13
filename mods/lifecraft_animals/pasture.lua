local M=lifecraft_animals
local A=M.rules
local L=lifecraft_life
local P="lifecraft_life:"
local function tex(r,g,b)
    return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(r,g,b,255),64)))
end
local function allowed(p,pos)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=6
        and lifecraft_world.layout.zone(pos.x,pos.z)=="farm" and not core.is_protected(pos,p:get_player_name())
end
local function grass_place(stack,p,pointed)
    if not pointed or pointed.type~="node" or not allowed(p,pointed.above) then return stack end
    local pos=pointed.above
    if not A.pasture(pos,"chicken") and not A.pasture(pos,"cow") then return stack end
    if core.get_node(pointed.under).name~="lifecraft_world:grass" then return stack end
    return core.item_place_node(stack,p,pointed)
end
core.register_node(":"..P.."pasture_grass",{
    description="Pasture grass",drawtype="plantlike",tiles={tex(90,150,52)},paramtype="light",
    walkable=false,sunlight_propagates=true,groups={dig_immediate=3},on_place=grass_place,
    after_place_node=function(pos,p) if p then core.get_meta(pos):set_string("owner",p:get_player_name()) end end,
    can_dig=function(pos,p) return allowed(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name() end,
})
core.register_node(":"..P.."fence",{
    description="Wooden fence",drawtype="nodebox",tiles={tex(148,101,55)},paramtype="light",paramtype2="facedir",
    node_box={type="fixed",fixed={{-0.08,-0.5,-0.08,0.08,0.5,0.08},{-0.5,-0.15,-0.055,0.5,0.02,0.055},{-0.5,0.22,-0.055,0.5,0.39,0.055}}},
    groups={dig_immediate=3},
    on_place=function(stack,p,pointed)
        if not pointed or pointed.type~="node" or not allowed(p,pointed.above) then return stack end
        return core.item_place_node(stack,p,pointed,core.dir_to_facedir(p:get_look_dir()))
    end,
    after_place_node=function(pos,p) if p then core.get_meta(pos):set_string("owner",p:get_player_name()) end end,
    can_dig=function(pos,p) return allowed(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name() end,
})
function M.find_pasture(p,kind)
    local chicken=kind=="chicken"
    for z=chicken and 66 or 74,chicken and 78 or 85 do
        for x=chicken and -143 or -126,chicken and -135 or -112 do
            local pos={x=x,y=9,z=z}
            local node=core.get_node_or_nil(pos)
            local head=core.get_node_or_nil({x=x,y=10,z=z})
            local floor=core.get_node_or_nil({x=x,y=8,z=z})
            if node and node.name==P.."pasture_grass" and head and head.name=="air"
                and floor and floor.name=="lifecraft_world:grass"
                and core.get_meta(pos):get_string("owner")==p:get_player_name()
                and not core.is_protected(pos,p:get_player_name()) then return pos end
        end
    end
end
