local L=lifecraft_life
local F=dofile(core.get_modpath("lifecraft_life").."/furniture_rules.lua")
local P="lifecraft_life:"
local function tex(a,b)
    local data={}
    for y=0,15 do for x=0,15 do
        local c=(x+y*3)%11==0 and b or a
        data[#data+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(data)))
end
local wood=tex({172,123,75},{131,88,49})
local cloth=tex({172,83,72},{210,130,101})
local linen=tex({226,218,192},{201,191,169})
local brass=tex({216,174,76},{165,126,48})
local shapes={
 wooden_chair={{-0.36,-0.5,-0.36,-0.23,-0.08,-0.23},{0.23,-0.5,-0.36,0.36,-0.08,-0.23},{-0.36,-0.5,0.23,-0.23,0.48,0.36},{0.23,-0.5,0.23,0.36,0.48,0.36},{-0.38,-0.1,-0.38,0.38,0.02,0.38},{-0.36,0.28,0.24,0.36,0.48,0.36}},
 wooden_table={{-0.46,0.15,-0.46,0.46,0.27,0.46},{-0.4,-0.5,-0.4,-0.25,0.15,-0.25},{0.25,-0.5,-0.4,0.4,0.15,-0.25},{-0.4,-0.5,0.25,-0.25,0.15,0.4},{0.25,-0.5,0.25,0.4,0.15,0.4}},
 bed={{-0.44,-0.5,-0.48,0.44,-0.16,0.48},{-0.42,-0.16,-0.45,0.42,0.01,0.45},{-0.44,-0.16,0.36,0.44,0.46,0.48},{-0.28,0.01,0.1,0.28,0.12,0.35}},
 rug={{-0.48,-0.5,-0.48,0.48,-0.47,0.48}},
 floor_lamp={{-0.3,-0.5,-0.3,0.3,-0.39,0.3},{-0.06,-0.39,-0.06,0.06,0.25,0.06},{-0.25,0.16,-0.25,0.25,0.48,0.25}},
 cabinet={{-0.43,-0.5,-0.35,0.43,0.48,0.35},{-0.08,-0.05,-0.4,0.08,0.05,-0.35}},
}
local tiles={bed={linen,wood,cloth},rug={cloth},floor_lamp={brass,wood,brass}}
local function inside(pos)
    return F.inside(pos,L.in_house_extension and L.in_house_extension(pos))
end
local function allowed(p,pos)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=5
        and inside(pos) and not core.is_protected(pos,p:get_player_name())
end
local function place(stack,p,pointed)
    if not pointed or pointed.type~="node" or not allowed(p,pointed.above) then return stack end
    local q=pointed.above
    local floor=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
    if not floor or floor.name~="lifecraft_world:planks" then return stack end
    return core.item_place_node(stack,p,pointed,core.dir_to_facedir(p:get_look_dir()))
end
local function own(pos,p)
    return allowed(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name()
end
for _,id in ipairs(F.order) do
    local key=id
    local def={
        description=F.items[key].label,drawtype="nodebox",tiles=tiles[key] or {wood},
        paramtype="light",paramtype2="facedir",node_box={type="fixed",fixed=shapes[key]},
        groups={dig_immediate=3},walkable=key~="rug",on_place=place,
        after_place_node=function(pos,p) if p then core.get_meta(pos):set_string("owner",p:get_player_name()) end end,
        can_dig=own,
    }
    if key=="floor_lamp" then def.light_source=12 end
    if key=="bed" then
        def.on_rightclick=function(pos,node,p,stack)
            if own(pos,p) then
                local ok,msg=L.sleep(p)
                core.chat_send_player(p:get_player_name(),msg)
            end
            return stack
        end
    end
    core.register_node(P..key,def)
end
