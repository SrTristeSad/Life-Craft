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

local function owned(pos,player)
    return allowed(player,pos) and core.get_meta(pos):get_string("owner")==player:get_player_name()
end
local function placed(pos,player)
    if player then core.get_meta(pos):set_string("owner",player:get_player_name()) end
end
local function equipment_place(stack,player,pointed)
    if not pointed or pointed.type~="node" or not allowed(player,pointed.above) or pointed.above.y~=9 then return stack end
    local ground=core.get_node(pointed.under).name
    if ground~="lifecraft_world:grass" and ground~="lifecraft_world:planks" then return stack end
    return core.item_place_node(stack,player,pointed,core.dir_to_facedir(player:get_look_dir()))
end
for _,open in ipairs({false,true}) do
    local name=P.."pasture_gate"..(open and "_open" or "")
    local boxes={{-.5,-.5,-.09,-.38,.5,.09},{.38,-.5,-.09,.5,.5,.09}}
    if not open then
        boxes[#boxes+1]={-.38,-.25,-.06,.38,-.08,.06}
        boxes[#boxes+1]={-.38,.18,-.06,.38,.35,.06}
    end
    core.register_node(":"..name,{
        description="Pasture gate",drawtype="nodebox",tiles={tex(148,101,55)},paramtype="light",paramtype2="facedir",
        node_box={type="fixed",fixed=boxes},walkable=not open,sunlight_propagates=true,
        groups={dig_immediate=3,not_in_creative_inventory=open and 1 or 0},drop=P.."pasture_gate",
        on_place=equipment_place,after_place_node=placed,can_dig=owned,
        on_rightclick=function(pos,node,player,stack)
            if owned(pos,player) then
                if open then
                    for _,obj in ipairs(core.get_objects_inside_radius(pos,1.2)) do
                        if obj:is_player() or obj:get_luaentity() then return stack end
                    end
                end
                core.swap_node(pos,{name=P.."pasture_gate"..(open and "" or "_open"),param2=node.param2})
            end
            return stack
        end,
    })
end
local function trough_label(pos)
    local meta=core.get_meta(pos)
    meta:set_string("infotext","Hay trough: "..meta:get_int("hay").."/"..A.trough_capacity)
end
core.register_node(":"..P.."hay_trough",{
    description="Hay trough",drawtype="nodebox",tiles={tex(160,112,65)},paramtype="light",paramtype2="facedir",
    node_box={type="fixed",fixed={{-.48,-.5,-.32,.48,-.34,.32},{-.48,-.34,-.32,.48,-.08,-.23},{-.48,-.34,.23,.48,-.08,.32},{-.48,-.34,-.23,-.38,-.08,.23},{.38,-.34,-.23,.48,-.08,.23}}},
    groups={dig_immediate=3},on_place=equipment_place,after_place_node=function(pos,player) placed(pos,player); trough_label(pos) end,
    can_dig=function(pos,player) return owned(pos,player) and core.get_meta(pos):get_int("hay")==0 end,
    on_rightclick=function(pos,node,player,stack)
        if not owned(pos,player) then return stack end
        local meta=core.get_meta(pos)
        local stock=meta:get_int("hay")
        if stack:get_name()==P.."hay" then
            local n=A.trough_fill(stock,stack:get_count())
            stack:take_item(n); meta:set_int("hay",stock+n)
        elseif stack:is_empty() and stock>0 then
            local used=M.feed_from_trough(player,pos,stock)
            meta:set_int("hay",stock-used)
            core.chat_send_player(player:get_player_name(),"Animals fed: "..used)
        end
        trough_label(pos)
        return stack
    end,
})

-- Search only loaded equipment; ownership and stock are checked again on arrival.
local function water_stock(pos)
    local meta=core.get_meta(pos)
    return A.water_stock(tonumber(meta:get_string("water")),true)
end
function M.find_feeder(owner,cell,allowed,water)
    local nodes=core.find_nodes_in_area({x=cell.x-6,y=9,z=cell.z-6},{x=cell.x+6,y=9,z=cell.z+6},{P..(water and "water_trough_full" or "hay_trough")})
    local best,path
    for _,pos in ipairs(nodes) do
        local meta=core.get_meta(pos)
        if meta:get_string("owner")==owner and (water and water_stock(pos)>0 or not water and meta:get_int("hay")>0) and not core.is_protected(pos,owner) then
            for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
                local goal={x=pos.x+d[1],y=9,z=pos.z+d[2]}
                if allowed(goal) then
                    local route=A.route(cell,goal,allowed,512)
                    if route and (not path or #route<#path) then best=pos; path=route end
                end
            end
        end
    end
    return best,path
end
function M.consume_feeder(player,kind,slot,pos)
    local node=core.get_node_or_nil(pos)
    if not node or node.name~=P.."hay_trough" then return false end
    local meta=core.get_meta(pos)
    local owner=player:get_player_name()
    local stock=meta:get_int("hay")
    if stock<=0 or meta:get_string("owner")~=owner or core.is_protected(pos,owner) then return false end
    if not M.feed_one(player,kind,slot,pos) then return false end
    meta:set_int("hay",stock-1)
    trough_label(pos)
    return true
end
local basin={{-.48,-.5,-.35,.48,-.34,.35},{-.48,-.34,-.35,.48,-.04,-.25},{-.48,-.34,.25,.48,-.04,.35},{-.48,-.34,-.25,-.38,-.04,.25},{.38,-.34,-.25,.48,-.04,.25}}
for _,full in ipairs({false,true}) do
    local boxes={}
    for _,box in ipairs(basin) do boxes[#boxes+1]=box end
    if full then boxes[#boxes+1]={-.38,-.33,-.25,.38,-.16,.25} end
    core.register_node(":"..P.."water_trough"..(full and "_full" or ""),{
        description=full and "Water trough (filled)" or "Water trough",
        drawtype="nodebox",tiles={full and tex(77,151,194) or tex(126,132,137),tex(126,132,137)},paramtype="light",paramtype2="facedir",
        node_box={type="fixed",fixed=boxes},groups={dig_immediate=3,not_in_creative_inventory=full and 1 or 0},
        drop=P.."water_trough",on_place=equipment_place,after_place_node=placed,can_dig=owned,
        on_rightclick=function(pos,node,player,stack)
            if owned(pos,player) and stack:get_name()==P.."watering_can" then
                core.swap_node(pos,{name=P.."water_trough_full",param2=node.param2})
                local meta=core.get_meta(pos)
                meta:set_int("water",A.water_capacity)
                meta:set_string("infotext","Water: "..A.water_capacity.."/"..A.water_capacity)
            end
            return stack
        end,
    })
end

function M.consume_water(player,kind,slot,pos)
    local node=core.get_node_or_nil(pos)
    if not node or node.name~=P.."water_trough_full" then return false end
    local meta=core.get_meta(pos)
    local owner=player:get_player_name()
    local stock=water_stock(pos)
    if stock<=0 or meta:get_string("owner")~=owner or core.is_protected(pos,owner) then return false end
    if not M.drink_one(player,kind,slot,pos) then return false end
    stock=stock-1
    meta:set_int("water",stock)
    meta:set_string("infotext","Water: "..stock.."/"..A.water_capacity)
    if stock==0 then core.swap_node(pos,{name=P.."water_trough",param2=node.param2}) end
    return true
end
