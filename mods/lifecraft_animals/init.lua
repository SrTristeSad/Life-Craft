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
for _,product in ipairs({{"wool","Wool",{"........","..wwww..",".wwwwww.",".wwwwww.",".wwwwww.","..wwww..","........","........"}},{"goat_milk","Goat milk",{"...ss...","...ss...","..mmmm..","..mmmm..","..mmmm..","..mmmm..","..mmmm..","........"}},{"truffle","Truffle",{"........","........","..bbbb..",".bbbbbb.",".bbbbbb.","..bbbb..","...bb...","........"}}}) do
    core.register_craftitem(":"..P..product[1],{description=product[2],inventory_image=icon(product[3],colors)})
end
for _,kind in ipairs(A.order) do
    local key=A.species[kind].product
    local def=core.registered_items[P..key]
    for _,quality in ipairs({"silver","gold"}) do
        local mark=quality=="silver" and {205,218,230} or {255,192,53}
        local rows={"........","........","........","........","........","......s.",".....sss","......s."}
        local marker=icon(rows,{s=mark})
        core.register_craftitem(":"..P..key.."_"..quality,{
            description=def.description.." ("..quality..")",
            inventory_image=def.inventory_image.."^"..marker,
        })
    end
end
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
    if A.births(herd,L.day())>0 then changed=true end
    if changed then save(p,herd) end
    return herd
end
M.load=load
function M.drink_one(p,kind,slot,pos)
    local obj=M.active[p:get_player_name()..":"..kind..":"..slot]
    local q=obj and obj:get_pos()
    if not q or vector.distance(q,pos)>1.6 then return false end
    local herd=load(p)
    for _,animal in ipairs(herd) do
        if animal.kind==kind and animal.slot==slot and A.drink(animal,L.day(),L.minute()) then
            save(p,herd)
            local ent=obj:get_luaentity()
            if ent then ent.drinking=3; ent.path=nil; ent.target=nil end
            return true
        end
    end
    return false
end
function M.feed_one(p,kind,slot,pos)
    local obj=M.active[p:get_player_name()..":"..kind..":"..slot]
    local q=obj and obj:get_pos()
    if not q or vector.distance(q,pos)>1.6 then return false end
    local herd=load(p)
    for _,animal in ipairs(herd) do
        if animal.kind==kind and animal.slot==slot and A.can_auto_feed(animal,L.day(),L.minute()) and A.feed(animal,L.day()) then
            save(p,herd); M.feedback(p,kind,slot); return true
        end
    end
    return false
end
function M.feed_from_trough(p,pos,stock)
    local herd=load(p)
    local used=0
    for _,animal in ipairs(herd) do
        if used>=stock then break end
        local obj=M.active[p:get_player_name()..":"..animal.kind..":"..animal.slot]
        local q=obj and obj:get_pos()
        if q and vector.distance(q,pos)<=4 and animal.fed~=L.day() and A.feed(animal,L.day()) then
            used=used+1; M.feedback(p,animal.kind,animal.slot)
        end
    end
    if used>0 then save(p,herd) end
    return used
end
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
    local f={"formspec_version[4]size[11,9.5]label[0.5,0.4;Animal supplies]",
        "label[0.5,0.9;Gold: "..L.gold(p).." | Open 09:00 - 17:00]"}
    for i,kind in ipairs(A.order) do
        local s=A.species[kind]
        local count=0
        for _,a in ipairs(herd) do if a.kind==kind then count=count+1+(a.birth_slot and 1 or 0) end end
        local y=1.6+(i-1)*1.05
        f[#f+1]="label[0.5,"..y..";"..s.label.." - "..s.price.."g | "..count.."/"..s.capacity.."]"
        if shop_open() and count<s.capacity and (not L.building_owned or L.building_owned(kind=="chicken" and "coop" or "barn")) then f[#f+1]="button[7.6,"..(y-0.2)..";2.8,0.75;buy_"..kind..";Buy]" end
    end
    f[#f+1]="item_image[0.5,7.0;0.7,0.7;"..P.."hay]label[1.4,7.35;10 hay - 100g]"
    if shop_open() then f[#f+1]="button[7.6,7.0;2.8,0.75;buy_hay;Buy]" end
    if msg then f[#f+1]="label[0.5,8.05;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[7.6,8.55;2.8,0.7;close;Close]"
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
    local f={"formspec_version[4]size[10,7.5]",
        "label[0.5,0.4;"..s.label.." "..slot.." | "..(mature and "Adult" or "Young").."]",
        "label[0.5,1;Age: "..A.age(a,L.day()).." days | Friendship: "..a.friendship.."/1000]",
        "label[0.5,1.6;"..(a.fed==L.day() and "Fed today" or "Needs hay").." | "..(a.petted==L.day() and "Petted today" or "Needs attention").."]",
        "label[0.5,2.2;Product ready: "..a.ready..(a.ready>0 and " ("..(a.ready_quality or "normal")..")" or "").." | "..(a.watered==L.day() and "Watered today" or "Needs water").."]"}
    if a.fed~=L.day() then f[#f+1]="button[0.5,2.9;2.7,0.75;feed;Feed hay]" end
    if a.petted~=L.day() then f[#f+1]="button[3.6,2.9;2.7,0.75;pet;Pet]" end
    if a.ready>0 then f[#f+1]="button[6.7,2.9;2.8,0.75;collect;Collect]" end
    if a.fed~=L.day() and L.season()~=4 then f[#f+1]="button[0.5,3.9;3.5,0.75;graze;Feed from pasture]" end
    if mature and not a.birth_day then f[#f+1]="button[4.2,3.9;3.5,0.75;breed;Breed]" end
    if a.birth_day then f[#f+1]="label[0.5,5;Offspring due day "..a.birth_day.."]" end
    if msg then f[#f+1]="label[0.5,5.85;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[7,6.5;2.5,0.7;close;Close]"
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
        else inv:remove_item("main",P.."hay"); A.feed(a,L.day()); M.feedback(p,kind,slot); msg="Fed." end
    elseif fields.graze then
        if a.fed==L.day() then msg="Already fed."
        elseif L.season()==4 or L.weather_rules.waters(L.day()) then msg="Pasture unavailable in winter or rain."
        else
            local q=M.find_pasture(p,kind)
            if not q then msg="Plant pasture grass in the paddock behind the shelter."
            else core.remove_node(q); A.feed(a,L.day(),true); a.pasture_pos=q; M.feedback(p,kind,slot); msg="Fed from pasture." end
        end
    elseif fields.breed then
        local slot=A.slot(herd,kind)
        if slot and building_ready(kind,slot) and A.breed(herd,a,L.day()) then msg="Offspring expected on day "..a.birth_day.."."
        else msg="Need two fed adults, 200 friendship each and a free shelter space." end
    elseif fields.pet then
        if A.pet(a,L.day()) then
            msg="Animal is happy."
            if L.sound_effect and (kind=="cow" or kind=="chicken") then L.sound_effect(p,kind,0.4) end
        else msg="Already petted." end
    elseif fields.collect then
        local product=P..A.product_item(a)
        if a.ready<1 then msg="No product ready."
        elseif not inv:room_for_item("main",product) then msg="Inventory full."
        else
            inv:add_item("main",product)
            a.ready=a.ready-1
            if a.ready==0 then a.ready_quality=nil end
            L.add_xp(p,"farming",5)
            msg="Product collected."
        end
    end
    save(p,herd)
    M.show_animal(p,kind,slot,msg)
    return true
end)
dofile(path.."/pasture.lua")
dofile(path.."/entities.lua")
