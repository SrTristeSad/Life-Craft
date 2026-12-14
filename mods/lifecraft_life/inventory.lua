local L=lifecraft_life
local I=dofile(core.get_modpath("lifecraft_life").."/inventory_rules.lua")
L.inventory_rules=I
local E=dofile(core.get_modpath("lifecraft_life").."/economy_rules.lua")
function L.inventory_category(name)
    local def=core.registered_items[name]
    return I.category(name,def and def.type,L.rules.crops,E.prices)
end
function L.organize_backpack(p)
    local inv=p:get_inventory()
    local list=I.organize(inv:get_list("main") or {},ItemStack,I.hotbar,L.inventory_category)
    if not list then return false end
    inv:set_list("main",list)
    return true
end
-- Retain native selection/number-key controls; replace only slot artwork.
local function hotbar_art(slots,selected)
    local data={}
    for y=0,63 do for x=0,slots*64-1 do
        local xx=x%64
        local edge=math.min(xx,63-xx,y,63-y)
        local c
        if edge<2 then c={0,0,0,0}
        elseif edge<5 then c=selected and {238,202,120,255} or {116,93,63,235}
        elseif selected then c={0,0,0,0}
        else c={59,54,43,218} end
        data[#data+1]=string.char(c[1],c[2],c[3],c[4])
    end end
    return "[png:"..core.encode_base64(core.encode_png(slots*64,64,table.concat(data)))
end
local hotbar_image=hotbar_art(I.hotbar,false)
local hotbar_selected=hotbar_art(1,true)
function L.refresh_inventory(p)
    local inv=p:get_inventory()
    local meta=p:get_meta()
    local size=I.size(meta:get_int("lc_backpack_size"),inv:get_size("main"))
    if inv:get_size("main")<size then inv:set_size("main",size) end
    meta:set_int("lc_backpack_size",size)
    p:hud_set_hotbar_itemcount(I.hotbar)
    p:hud_set_hotbar_image(hotbar_image)
    p:hud_set_hotbar_selected_image(hotbar_selected)
    local rows=I.rows(size)
    local width=math.min(8,size-I.hotbar)
    local form={"formspec_version[4]size[10.8,"..(4.1+rows*1.25).."]",
        "label[0.4,0.35;Backpack: "..size.." slots]",
        "button[3.2,0.12;2,0.6;lc_calendar;Calendar]button[5.35,0.12;1.7,0.6;lc_social;Social]button[7.2,0.12;1.5,0.6;lc_crafting;Craft]button[8.85,0.12;1.5,0.6;lc_skills;Skills]",
        "label[0.4,1;Hotbar]list[current_player;main;0.4,1.25;8,1;0]",
        "label[0.4,2.6;Storage]list[current_player;main;0.4,2.9;"..width..","..rows..";8]",
        "button[0.4,"..(3.15+rows*1.25)..";2.6,0.65;lc_appearance;Appearance]",
        "button[3.2,"..(3.15+rows*1.25)..";2.1,0.65;lc_map;Map]",
        "button[5.5,"..(3.15+rows*1.25)..";2.2,0.65;lc_guide;Guide]",
        "button[7.9,"..(3.15+rows*1.25)..";2.45,0.65;lc_sort;Organize storage]"}
    p:set_inventory_formspec(table.concat(form))
end
core.register_on_joinplayer(L.refresh_inventory)
function L.upgrade_backpack(p)
    local inv=p:get_inventory()
    local tier=I.next_upgrade(inv:get_size("main"))
    if not tier then return false,"Backpack already at maximum." end
    if not L.pay_gold(p,tier.price) then return false,"Not enough gold." end
    inv:set_size("main",tier.size)
    p:get_meta():set_int("lc_backpack_size",tier.size)
    L.refresh_inventory(p)
    return true,"Backpack upgraded to "..tier.size.." slots."
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~="" or not fields.lc_sort then return end
    L.organize_backpack(p)
    return true
end)
