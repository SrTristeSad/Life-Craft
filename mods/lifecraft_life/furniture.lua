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
local function furniture_palette(unlit)
    local colors={{172,123,75},{112,76,47},{172,83,72},{226,218,192},{216,174,76},{126,132,135},{78,88,92},{43,49,51}}
    if unlit then colors[4]={117,111,99}; colors[5]={136,113,70} end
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
 storage_chest={{-.44,-.5,-.34,.44,.12,.34}},
 storage_chest_large={{-.48,-.5,-.44,.48,.32,.44}},
 workbench={{-.48,.1,-.39,.48,.24,.39},{-.45,-.5,-.35,-.32,.1,.35},{.32,-.5,-.35,.45,.1,.35},{-.45,-.28,-.34,.45,-.16,.34},{.29,.24,-.44,.48,.39,-.13}},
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
L.owns_furniture=own
-- All storage furniture shares one inventory and interaction implementation.
local cabinet_list="storage"
local cabinet_sessions={}
local I=L.inventory_rules
local function storage_type(pos)
    local n=core.get_node_or_nil(pos)
    local id=n and n.name:match("^lifecraft_life:(.+)$")
    return id and F.storage[id] and id or nil
end
local function cabinet_access(pos,p)
    return storage_type(pos)~=nil and own(pos,p)
end
local function storage_title(pos,id)
    local label=core.get_meta(pos):get_string("lc_storage_label")
    return label~="" and label or F.items[id].label
end
local function ensure_cabinet(pos)
    local id=storage_type(pos)
    if not id then return end
    local meta=core.get_meta(pos)
    local inv=meta:get_inventory()
    if inv:get_size(cabinet_list)<F.storage[id].capacity then
        inv:set_size(cabinet_list,F.storage[id].capacity)
    end
    meta:set_string("infotext",storage_title(pos,id).." | "..inv:get_size(cabinet_list).." slots")
    return inv,id
end
function L.storage_inventory(pos,p)
    if not cabinet_access(pos,p) then return end
    return ensure_cabinet(pos)
end
-- Read-only discovery: do not create an inventory, change a label or
-- initialize old decorative cabinets simply because a bench is opened.
function L.storage_crafting_source(pos,p)
    if not cabinet_access(pos,p) then return end
    local inv=core.get_meta(pos):get_inventory()
    if inv:get_size(cabinet_list)>0 then return inv,cabinet_list end
end
-- Retain existing internal callers of the cabinet API.
L.cabinet_inventory=L.storage_inventory
function L.rename_storage(pos,p,raw)
    if not cabinet_access(pos,p) then return false,"Storage unavailable." end
    local value=F.storage_name(raw)
    if value==nil then return false,"Use at most 48 bytes and no control characters." end
    core.get_meta(pos):set_string("lc_storage_label",value)
    ensure_cabinet(pos)
    return true,value=="" and "Default name restored." or "Storage renamed."
end
local function place_outdoor_piece(stack,p,pointed)
    local id=stack:get_name():match("^lifecraft_life:(.+)$")
    if stack:is_empty() or not F.outdoor_piece(id)
        or not pointed or pointed.type~="node" or not pointed.above or not pointed.under then return stack end
    local q,b=pointed.above,pointed.under
    if not allowed(p,q) or q.x~=b.x or q.z~=b.z or q.y~=b.y+1
        or core.is_protected(b,p:get_player_name()) then return stack end
    local floor,target=core.get_node_or_nil(b),core.get_node_or_nil(q)
    if not floor or not target or target.name~="air" then return stack end
    local owned=L.can_furnish_custom and L.can_furnish_custom(p,q)
    local ground=q.y==9 and L.is_build_site and L.is_build_site(q)
    if not F.outdoor_floor(id,floor.name,inside(q),owned,ground) then return stack end
    for _,obj in ipairs(core.get_objects_inside_radius(q,.85)) do
        local props=obj:get_properties()
        if obj:is_player() or props and props.physical then return stack end
    end
    local rotation=L.build_rotation and L.build_rotation(p) or core.dir_to_facedir(p:get_look_dir())
    core.set_node(q,{name=P..id,param2=rotation})
    if core.get_node(q).name~=P..id then return stack end
    core.get_meta(q):set_string("owner",p:get_player_name())
    if F.storage[id] then ensure_cabinet(q) end
    stack:take_item(1)
    return stack
end
L.place_storage_chest=place_outdoor_piece
function L.storage_action(pos,p,action)
    if action~="store" and action~="merge" and action~="take" and action~="sort" and action~="sort_bag" then return nil,"Unknown storage action." end
    local inv=L.storage_inventory(pos,p)
    if not inv then return nil,"Storage unavailable." end
    local bag=p:get_inventory()
    local storage=inv:get_list(cabinet_list) or {}
    if action=="sort" then
        local sorted=I.organize(storage,ItemStack,0,L.inventory_category)
        if not sorted then return nil,"Cannot organize storage." end
        inv:set_list(cabinet_list,sorted)
        return 0,"Storage organized."
    elseif action=="sort_bag" then
        if not L.organize_backpack(p) then return nil,"Cannot organize backpack." end
        return 0,"Backpack organized."
    end
    local main=bag:get_list("main") or {}
    local a,b,moved
    if action=="take" then
        a,b,moved=I.transfer(storage,main,ItemStack,0,I.hotbar,false)
        if moved>0 then inv:set_list(cabinet_list,a); bag:set_list("main",b) end
    else
        a,b,moved=I.transfer(main,storage,ItemStack,I.hotbar,0,action=="merge")
        if moved>0 then bag:set_list("main",a); inv:set_list(cabinet_list,b) end
    end
    return moved,moved>0 and ("Transferred "..moved.." items.") or "No compatible items or free space."
end
L.cabinet_action=L.storage_action
local function cabinet_open(pos,p,msg,page)
    local inv,id=L.storage_inventory(pos,p)
    if not inv then return false end
    local size=inv:get_size(cabinet_list)
    local width,rows=F.backpack_grid(p:get_inventory():get_size("main"))
    local current,pages,offset,storage_rows=F.storage_page(size,page)
    local controls_y=1.65+storage_rows*1.25
    local bag_y=controls_y+1.45
    local loc="nodemeta:"..pos.x..","..pos.y..","..pos.z
    local used=0
    for _,stack in ipairs(inv:get_list(cabinet_list) or {}) do
        if not stack:is_empty() then used=used+1 end
    end
    local label=core.get_meta(pos):get_string("lc_storage_label")
    local title=core.formspec_escape(storage_title(pos,id))
    cabinet_sessions[p:get_player_name()]={pos=vector.new(pos),page=current}
    core.show_formspec(p:get_player_name(),P.."cabinet",
        "formspec_version[4]size[10.8,"..(bag_y+rows*1.25+1.25).."]"..
        "label[0.4,0.35;"..title.." - "..used.." / "..size.." occupied slots]"..
        "field[0.4,0.75;5.9,.65;storage_label;;"..core.formspec_escape(label).."]"..
        "field_close_on_enter[storage_label;false]"..
        "button[6.45,0.75;1.65,.65;rename;Rename]"..
        "button[8.2,.75;.85,.65;prev_page;<]"..
        "label[9.13,1.08;"..current.."/"..pages.."]"..
        "button[9.65,.75;.85,.65;next_page;>]"..
        "list["..loc..";"..cabinet_list..";0.4,1.5;8,"..storage_rows..";"..offset.."]"..
        "button[0.4,"..controls_y..";2.4,.65;store;Store backpack]"..
        "button[2.9,"..controls_y..";2.4,.65;merge;Stack matching]"..
        "button[5.4,"..controls_y..";2.4,.65;take;Take to backpack]"..
        "button[7.9,"..controls_y..";2.4,.65;sort;Sort storage]"..
        "label[0.4,"..(controls_y+.83)..";"..core.formspec_escape(msg or "Quick transfer uses all pages and protects the hotbar.").."]"..
        "label[0.4,"..(bag_y-.28)..";Backpack (first row: hotbar)]"..
        "list[current_player;main;0.4,"..bag_y..";"..width..","..rows..";]"..
        "listring["..loc..";"..cabinet_list.."]listring[current_player;main]"..
        "button[0.4,"..(bag_y+rows*1.25+.1)..";3,.65;sort_bag;Sort backpack]"..
        "button_exit[7.7,"..(bag_y+rows*1.25+.1)..";2.6,.65;close;Close]")
    return true
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=P.."cabinet" then return end
    local name=p:get_player_name()
    local session=cabinet_sessions[name]
    if fields.quit or fields.close or not session then cabinet_sessions[name]=nil; return true end
    local pos,page=session.pos,session.page
    if not cabinet_access(pos,p) then
        cabinet_sessions[name]=nil
        core.close_formspec(name,form)
        return true
    end
    if fields.rename then
        local _,msg=L.rename_storage(pos,p,fields.storage_label)
        cabinet_open(pos,p,msg,page)
    elseif fields.prev_page or fields.next_page then
        cabinet_open(pos,p,nil,page+(fields.next_page and 1 or -1))
    else
        for _,action in ipairs({"store","merge","take","sort","sort_bag"}) do
            if fields[action] then
                local _,msg=L.storage_action(pos,p,action)
                cabinet_open(pos,p,msg,page)
                break
            end
        end
    end
    return true
end)
core.register_on_leaveplayer(function(p) cabinet_sessions[p:get_player_name()]=nil end)
local function cabinet_can_dig(pos,p)
    local inv=L.storage_inventory(pos,p)
    return inv~=nil and inv:is_empty(cabinet_list)
end
function L.toggle_floor_lamp(pos,p)
    if not own(pos,p) then return false end
    local n=core.get_node_or_nil(pos)
    if not n or (n.name~=P.."floor_lamp" and n.name~=P.."floor_lamp_off") then return false end
    core.swap_node(pos,{name=P..(n.name==P.."floor_lamp" and "floor_lamp_off" or "floor_lamp"),
        param1=n.param1,param2=n.param2})
    return true
end
local function lamp_click(pos,node,p,stack)
    L.toggle_floor_lamp(pos,p)
    return stack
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
    if key=="floor_lamp" then
        def.light_source=12
        def.on_rightclick=lamp_click
        def.drop=P.."floor_lamp"
    elseif key=="wooden_chair" then
        def.on_rightclick=function(pos,node,p,stack)
            if L.use_furniture_chair then L.use_furniture_chair(p,pos) end
            return stack
        end
        def.can_dig=function(pos,p)
            return own(pos,p) and not (L.garden_bench_busy and L.garden_bench_busy(pos))
        end
    elseif key=="workbench" then
        def.on_place=place_outdoor_piece
        def.on_rightclick=function(pos,node,p,stack)
            if L.open_workbench then L.open_workbench(p,pos) end
            return stack
        end
    elseif F.storage[key] then
        if F.storage[key].outdoor then def.on_place=L.place_storage_chest end
        def.on_construct=ensure_cabinet
        def.on_rightclick=function(pos,node,p,stack) cabinet_open(pos,p); return stack end
        def.can_dig=cabinet_can_dig
        def.allow_metadata_inventory_put=function(pos,list,index,stack,p)
            return list==cabinet_list and cabinet_access(pos,p) and stack:get_count() or 0
        end
        def.allow_metadata_inventory_take=def.allow_metadata_inventory_put
        def.allow_metadata_inventory_move=function(pos,from,fi,to,ti,count,p)
            return from==cabinet_list and to==cabinet_list and cabinet_access(pos,p) and count or 0
        end
    end
    if key=="bed" then
        def.on_rightclick=function(pos,node,p,stack)
            L.open_sleep(p,pos)
            return stack
        end
    end
    core.register_node(P..key,def)
end

core.register_node(P.."floor_lamp_off",{
    description="Floor lamp (unlit)",drawtype="mesh",mesh="lc_furniture_floor_lamp.obj",visual_scale=.1,
    tiles={furniture_palette(true)},paramtype="light",paramtype2="facedir",
    collision_box={type="fixed",fixed=shapes.floor_lamp},selection_box={type="fixed",fixed=shapes.floor_lamp},
    groups={dig_immediate=3,not_in_creative_inventory=1},light_source=0,drop=P.."floor_lamp",
    can_dig=own,on_rightclick=lamp_click,
    on_place=function(stack) return stack end,
})

-- Upgrade the starter bed's mesh without changing its existing sleep action,
-- coordinates, collision or fixed-bed access rules. Mesh media are shared by mods.
local starter_def=core.registered_nodes[starter_name]
core.override_item(starter_name,{
    drawtype="mesh",mesh="lc_furniture_bed.obj",visual_scale=.1,tiles={furniture_palette()},
    collision_box=starter_def.node_box,selection_box=starter_def.node_box,
})
-- One-time furnishing, including old worlds. Existing occupied/protected
-- cells are left untouched, and removed furniture is never respawned.
local room_storage=core.get_mod_storage()
local room_key="lc_starter_furniture_v1"
function L.install_starter_furniture(p)
    if room_storage:get_int(room_key)==1 or not p or not p:is_player() or not p:get_pos()
        or vector.distance(p:get_pos(),{x=-118,y=9,z=37})>14 then return false end
    local owner=p:get_player_name()
    if owner=="" then return false end
    local pending={}
    for _,d in ipairs(F.starter) do
        local pos={x=d.x,y=d.y,z=d.z}
        local floor={x=d.x,y=d.y-1,z=d.z}
        local head={x=d.x,y=d.y+1,z=d.z}
        local a,b,c=core.get_node_or_nil(pos),core.get_node_or_nil(floor),core.get_node_or_nil(head)
        if not a or not b or not c or a.name=="ignore" or b.name=="ignore" or c.name=="ignore" then return false end
        if a.name=="air" and b.name=="lifecraft_world:planks" and c.name=="air"
            and not core.is_protected(pos,owner) and not core.is_protected(floor,owner)
            and not core.is_protected(head,owner) then
            for _,obj in ipairs(core.get_objects_inside_radius(pos,.9)) do
                local props=obj:get_properties()
                if obj:is_player() or props and props.physical then return false end
            end
            pending[#pending+1]={pos=pos,id=d.id,rotation=d.rotation}
        end
    end
    for _,d in ipairs(pending) do
        core.set_node(d.pos,{name=P..d.id,param2=d.rotation})
        core.get_meta(d.pos):set_string("owner",owner)
        if F.storage[d.id] then ensure_cabinet(d.pos) end
    end
    room_storage:set_int(room_key,1)
    return true
end
local room_elapsed=0
core.register_globalstep(function(dt)
    if room_storage:get_int(room_key)==1 then return end
    room_elapsed=room_elapsed+dt
    if room_elapsed<3 then return end
    room_elapsed=0
    for _,p in ipairs(core.get_connected_players()) do
        if L.install_starter_furniture(p) then break end
    end
end)
