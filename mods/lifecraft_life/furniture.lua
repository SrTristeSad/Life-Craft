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
local function furniture_palette()
    local colors={{172,123,75},{112,76,47},{172,83,72},{226,218,192},{216,174,76},{126,132,135},{78,88,92},{43,49,51}}
    local data={}
    for y=1,8 do for _,color in ipairs(colors) do for x=1,4 do data[#data+1]=string.char(color[1],color[2],color[3],255) end end end
    return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end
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
        and (inside(pos) or (L.is_build_site and L.is_build_site(pos)))
        and not core.is_protected(pos,p:get_player_name())
end
local function place(stack,p,pointed)
    if not pointed or pointed.type~="node" or not allowed(p,pointed.above) then return stack end
    local q=pointed.above
    local floor=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
    if not floor then return stack end
    if inside(q) then
        if floor.name~="lifecraft_world:planks" then return stack end
    else
        -- Sleep remains tied to the farmhouse, but other furniture can be
        -- installed on a player's own custom floor blocks.
        if stack:get_name()==P.."bed" or not L.can_furnish_custom or not L.can_furnish_custom(p,q) then return stack end
        local target=core.get_node_or_nil(q)
        if not target or target.name~="air" then return stack end
    end
    return core.item_place_node(stack,p,pointed,core.dir_to_facedir(p:get_look_dir()))
end
local function own(pos,p)
    return allowed(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name()
end
-- A fixed bed for new farms; a conservative migration for already generated
-- houses. Never replace a player's furniture or install into protected space.
local starter=dofile(core.get_modpath("lifecraft_world").."/structures.lua").starter_bed
local starter_name="lifecraft_world:"..starter.node
local sleep_form="lifecraft_life:sleep_confirm"
local sleep_sessions={}
local function bed_access(p,pos)
    if not allowed(p,pos) then return false end
    local n=core.get_node_or_nil(pos)
    if not n then return false end
    if n.name==starter_name then return pos.x==starter.x and pos.y==starter.y and pos.z==starter.z end
    return n.name==P.."bed" and inside(pos) and own(pos,p)
end
function L.open_sleep(p,pos)
    if not bed_access(p,pos) then return end
    local name=p:get_player_name()
    sleep_sessions[name]=vector.new(pos)
    local y,season,day=L.rules.date(L.day()+1)
    local text="Wake up at 06:00 on "..L.rules.seasons[season].." "..day..", Year "..y.."."
    core.show_formspec(name,sleep_form,
        "formspec_version[4]size[9,4.2]label[0.5,0.45;Sleep until tomorrow?]"..
        "label[0.5,1.15;"..core.formspec_escape(text).."]"..
        "label[0.5,1.75;Your energy will be restored.]"..
        "button_exit[0.5,2.8;3.8,0.8;sleep;Sleep]button_exit[4.7,2.8;3.8,0.8;cancel;Cancel]")
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=sleep_form then return end
    local name=p:get_player_name()
    local pos=sleep_sessions[name]
    sleep_sessions[name]=nil
    if fields.sleep and pos and bed_access(p,pos) then
        local ok,msg=L.sleep(p)
        core.chat_send_player(name,msg)
    end
    return true
end)
core.register_on_leaveplayer(function(p) sleep_sessions[p:get_player_name()]=nil end)
core.register_lbm({
    name=P.."starter_bed_v1",label="Install starter farmhouse bed on empty floor",
    nodenames={"lifecraft_world:planks"},run_at_every_load=true,
    action=function(pos)
        if pos.x~=starter.x or pos.y~=starter.y-1 or pos.z~=starter.z then return end
        local n=core.get_node_or_nil(starter)
        local head=core.get_node_or_nil({x=starter.x,y=starter.y+1,z=starter.z})
        if not n or n.name~="air" or not head or head.name~="air" or core.is_protected(starter,"") then return end
        for _,p in ipairs(core.get_connected_players()) do
            if p:get_pos() and vector.distance(p:get_pos(),starter)<1.5 then return end
        end
        core.set_node(starter,{name=starter_name})
    end,
})
for _,id in ipairs(F.order) do
    local key=id
    local def={
        description=F.items[key].label,drawtype="mesh",mesh="lc_furniture_"..key..".obj",visual_scale=0.1,tiles={furniture_palette()},
        paramtype="light",paramtype2="facedir",collision_box={type="fixed",fixed=shapes[key]},selection_box={type="fixed",fixed=shapes[key]},
        groups={dig_immediate=3},walkable=key~="rug",on_place=place,
        after_place_node=function(pos,p) if p then core.get_meta(pos):set_string("owner",p:get_player_name()) end end,
        can_dig=own,
    }
    if key=="floor_lamp" then def.light_source=12 end
    if key=="bed" then
        def.on_rightclick=function(pos,node,p,stack)
            L.open_sleep(p,pos)
            return stack
        end
    end
    core.register_node(P..key,def)
end
