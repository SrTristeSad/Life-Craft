local path=core.get_modpath(core.get_current_modname())
local A=dofile(path.."/rules.lua")
local L=lifecraft_life
local M={rules=A,active={}}
lifecraft_animals=M
local P="lifecraft_life:"
local W="lifecraft_world:"
local function icon(rows,colors)
    local data={}
    for _,row in ipairs(rows) do for i=1,#row do
        local c=colors[row:sub(i,i)] or {0,0,0,0}
        data[#data+1]=string.char(c[1],c[2],c[3],c[4] or 255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(#rows[1],#rows,table.concat(data)))
end
local colors={w={244,233,204},b={114,76,46},h={212,178,65},m={236,245,252},s={107,150,177}}
core.register_craftitem(":"..P.."hay",{description="Hay",inventory_image=icon({"........","........",".hhhhhh.",".hbhhbh.",".hhhhhh.",".hbhhbh.",".hhhhhh.","........"},colors)})
core.register_craftitem(":"..P.."egg",{description="Egg",inventory_image=icon({"........","...ww...","..wwww..","..wwww..",".wwwwww.",".wwwwww.","..wwww..","........"},colors)})
core.register_craftitem(":"..P.."milk",{description="Milk",inventory_image=icon({"...ss...","...ss...","..mmmm..","..mmmm..","..mmmm..","..mmmm..","..mmmm..","........"},colors)})
local function save(p,herd)
    p:get_meta():set_string("lc_livestock",core.serialize(herd))
end
local function load(p)
    local raw=p:get_meta():get_string("lc_livestock")
    local herd=raw~="" and core.deserialize(raw,true) or nil
    if type(herd)~="table" then herd={} end
    local changed=false
    for _,a in ipairs(herd) do
        if a.processed<L.day() then A.advance(a,L.day()); changed=true end
    end
    if changed then save(p,herd) end
    return herd
end
M.load=load
local function distance(p,q)
    local pos=p:get_pos()
    return pos and vector.distance(pos,q) or math.huge
end
local function shop_near(p)
    local q={x=34,y=9,z=48}
    local n=core.get_node_or_nil(q)
    return distance(p,q)<=5 and n and n.name==W.."livestock_counter"
end
local function shop_open() return L.minute()>=540 and L.minute()<1020 end
local function building_ready(kind,slot)
    if L.building_owned and not L.building_owned(kind=="chicken" and "coop" or "barn") then return false end
    local q=A.position(kind,slot)
    -- Load existing mapblocks before charging. Never buy into an unverified shelter.
    local below={x=q.x,y=q.y-1,z=q.z}
    core.load_area(below,q)
    local floor=core.get_node_or_nil(below)
    local node=core.get_node_or_nil(q)
    if not floor or not node or floor.name=="ignore" or node.name=="ignore" then return false end
    return floor.name==W.."planks" and node.name=="air"
end
function M.show_shop(p,msg)
    if not shop_near(p) then return end
    local herd=load(p)
    local f={"formspec_version[4]size[11,6.4]label[0.5,0.4;Animal supplies]",
        "label[0.5,0.9;Gold: "..L.gold(p).." | Open 09:00 - 17:00]"}
    for i,kind in ipairs(A.order) do
        local s=A.species[kind]
        local count=0
        for _,a in ipairs(herd) do if a.kind==kind then count=count+1 end end
        local y=1.6+(i-1)*1.05
        f[#f+1]="label[0.5,"..y..";"..s.label.." - "..s.price.."g | "..count.."/"..s.capacity.."]"
        if shop_open() and count<s.capacity and (not L.building_owned or L.building_owned(kind=="chicken" and "coop" or "barn")) then f[#f+1]="button[7.6,"..(y-0.2)..";2.8,0.75;buy_"..kind..";Buy]" end
    end
    f[#f+1]="item_image[0.5,3.8;0.7,0.7;"..P.."hay]label[1.4,4.15;10 hay - 100g]"
    if shop_open() then f[#f+1]="button[7.6,3.8;2.8,0.75;buy_hay;Buy]" end
    if msg then f[#f+1]="label[0.5,4.95;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[7.6,5.45;2.8,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),"lifecraft_animals:shop",table.concat(f))
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~="lifecraft_animals:shop" then return end
    if fields.quit or not shop_near(p) then return true end
    if not shop_open() then M.show_shop(p,"Store is closed."); return true end
    local herd=load(p)
    local msg="Choose an animal or hay."
    if fields.buy_hay then
        local stack=ItemStack(P.."hay "..A.hay_pack)
        local inv=p:get_inventory()
        if not inv:room_for_item("main",stack) then msg="Inventory full."
        elseif not L.pay_gold(p,A.hay_price) then msg="Not enough gold."
        else inv:add_item("main",stack); msg="Hay purchased." end
    else
        for _,kind in ipairs(A.order) do
            if fields["buy_"..kind] then
                local slot=A.slot(herd,kind)
                if not slot then msg="Shelter is full."
                elseif not building_ready(kind,slot) then msg="Build the appropriate shelter at the carpentry and visit it first."
                elseif not L.pay_gold(p,A.species[kind].price) then msg="Not enough gold."
                else
                    herd[#herd+1]=A.new(kind,slot,L.day())
                    save(p,herd)
                    msg="Animal purchased. Visit its shelter."
                end
                break
            end
        end
    end
    M.show_shop(p,msg)
    return true
end)
local function find(p,kind,slot)
    local herd=load(p)
    for _,a in ipairs(herd) do
        if a.kind==kind and a.slot==slot then return herd,a end
    end
end
local function animal_near(p,kind,slot)
    local id=p:get_player_name()..":"..kind..":"..slot
    local obj=M.active[id]
    local q=obj and obj:get_pos()
    return q and distance(p,q)<=4
end
function M.show_animal(p,kind,slot,msg)
    if not animal_near(p,kind,slot) then return end
    local _,a=find(p,kind,slot)
    if not a then return end
    local s=A.species[kind]
    local mature=A.age(a,L.day())>=s.maturity
    local f={"formspec_version[4]size[10,5.5]",
        "label[0.5,0.4;"..s.label.." "..slot.." | "..(mature and "Adult" or "Young").."]",
        "label[0.5,1;Age: "..A.age(a,L.day()).." days | Friendship: "..a.friendship.."/1000]",
        "label[0.5,1.6;"..(a.fed==L.day() and "Fed today" or "Needs hay").." | "..(a.petted==L.day() and "Petted today" or "Needs attention").."]",
        "label[0.5,2.2;Product ready: "..a.ready.."]"}
    if a.fed~=L.day() then f[#f+1]="button[0.5,2.9;2.7,0.75;feed;Feed hay]" end
    if a.petted~=L.day() then f[#f+1]="button[3.6,2.9;2.7,0.75;pet;Pet]" end
    if a.ready>0 then f[#f+1]="button[6.7,2.9;2.8,0.75;collect;Collect]" end
    if msg then f[#f+1]="label[0.5,4;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[7,4.5;2.5,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),"lifecraft_animals:care:"..kind..":"..slot,table.concat(f))
end
core.register_on_player_receive_fields(function(p,form,fields)
    local kind,slot=form:match("^lifecraft_animals:care:([a-z]+):(%d+)$")
    slot=tonumber(slot)
    if not A.species[kind] or not slot then return end
    if fields.quit or not animal_near(p,kind,slot) then return true end
    local herd,a=find(p,kind,slot)
    if not a then return true end
    local inv=p:get_inventory()
    local msg="Choose a care action."
    if fields.feed then
        if a.fed==L.day() then msg="Already fed."
        elseif not inv:contains_item("main",P.."hay") then msg="You need hay."
        else inv:remove_item("main",P.."hay"); A.feed(a,L.day()); msg="Fed." end
    elseif fields.pet then
        if A.pet(a,L.day()) then msg="Animal is happy." else msg="Already petted." end
    elseif fields.collect then
        local product=P..A.species[kind].product
        if a.ready<1 then msg="No product ready."
        elseif not inv:room_for_item("main",product) then msg="Inventory full."
        else
            inv:add_item("main",product)
            a.ready=a.ready-1
            L.add_xp(p,"farming",5)
            msg="Product collected."
        end
    end
    save(p,herd)
    M.show_animal(p,kind,slot,msg)
    return true
end)
dofile(path.."/entities.lua")
