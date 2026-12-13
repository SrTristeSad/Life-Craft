local L=lifecraft_life
local E=dofile(core.get_modpath("lifecraft_life").."/economy_rules.lua")
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local prefix="lifecraft_life:"
local formname=prefix.."economy"
local sessions={}
local order={"turnip","potato","tomato","pumpkin","tulip","sunflower","blueberry","cranberry"}
local G=L.greenhouse_rules
local shipping={"turnip","potato","tomato","pumpkin","egg","milk"}
local labels={egg="Egg",milk="Milk",wool="Wool",goat_milk="Goat milk",truffle="Truffle"}
local F=dofile(core.get_modpath("lifecraft_life").."/fishing_rules.lua")
local bars={"copper_bar","iron_bar","gold_bar"}
local bar_labels={copper_bar="Copper bar",iron_bar="Iron bar",gold_bar="Gold bar"}
local A=dofile(core.get_modpath("lifecraft_life").."/artisan_rules.lua")
local Q=L.farm_rules
local quality_goods={}
for _,key in ipairs(order) do for _,q in ipairs({"silver","gold"}) do quality_goods[#quality_goods+1]=Q.item(key,q) end end
local quality_pages={}
quality_goods[#quality_goods+1]="apple"
for i=1,#quality_goods,5 do
    local group={}
    for j=i,math.min(i+4,#quality_goods) do group[#group+1]=quality_goods[j] end
    quality_pages[#quality_pages+1]=group
end
local extra={"tulip","sunflower","blueberry","cranberry"}
local honey=G.honey_order
local artisan_pages={{},{},{},{}}
for i,key in ipairs(A.product_order) do artisan_pages[math.floor((i-1)/6)+1][#artisan_pages[math.floor((i-1)/6)+1]+1]=key end
local fish_pages={{},{}}
for i,key in ipairs(F.order) do local page=fish_pages[math.floor((i-1)/6)+1]; page[#page+1]=key end
local mine_goods={"quartz","amethyst","ruby","emerald","bat_wing","guardian_shard"}
local mine_labels={quartz="Quartz",amethyst="Amethyst",ruby="Ruby",emerald="Emerald",bat_wing="Bat wing",guardian_shard="Guardian shard"}
local gem_keys={quartz=true,amethyst=true,ruby=true,emerald=true}
local forest=L.forest_rules
local animal_pages={{"egg","milk","wool","goat_milk","truffle"},{},{}}
for _,key in ipairs(E.animal_products) do
    animal_pages[2][#animal_pages[2]+1]=key.."_silver"
    animal_pages[3][#animal_pages[3]+1]=key.."_gold"
end
local function ship_order(page)
    if page==21 then return artisan_pages[4] elseif page==20 then return artisan_pages[3] elseif page==18 then return animal_pages[2] elseif page==19 then return animal_pages[3] end
    if page==9 then return extra elseif page==10 then return honey elseif page==11 then return animal_pages[1] elseif page==12 then return artisan_pages[2] elseif page==13 then return fish_pages[2] elseif page==14 then return F.trap_order elseif page==15 then return mine_goods elseif page==16 then return forest.pages[1] elseif page==17 then return forest.pages[2] end
    return page>=5 and quality_pages[page-4] or page==4 and artisan_pages[1] or page==3 and bars or page==2 and fish_pages[1] or shipping
end
local function seeds(page)
    local available={}
    for _,key in ipairs(order) do
        if L.rules.crops[key].season==L.season() or (L.greenhouse_built and L.greenhouse_built()) then available[#available+1]=key end
    end
    local pages=math.max(1,math.ceil(#available/3))
    local out={}
    for i=(page-1)*3+1,math.min(page*3,#available) do out[#out+1]=available[i] end
    return out,pages
end
local function save(p,a)
    p:get_meta():set_string("lc_economy",core.serialize(a))
end
local function account(p)
    local raw=p:get_meta():get_string("lc_economy")
    local a=raw~="" and core.deserialize(raw,true) or nil
    if type(a)~="table" then a=E.new(); save(p,a) end
    local paid=E.settle(a,L.day())
    if paid>0 then
        save(p,a)
        core.chat_send_player(p:get_player_name(),"Shipping earnings: +"..paid.." gold.")
        if L.notify then L.notify(p,"shipping","Shipment earnings (G)",paid) end
        if L.guide_mark then L.guide_mark(p,"payment") end
    end
    return a
end
function L.gold(p) return account(p).gold end
function L.reward_gold(p,n)
    if type(n)~="number" or n<=0 or n~=math.floor(n) then return false end
    local a=account(p)
    a.gold=a.gold+n
    save(p,a)
    if L.notify then L.notify(p,"gold","Gold",n) end
    if L.refresh_hud then L.refresh_hud(p) end
    return true
end
function L.pay_gold(p,n)
    if type(n)~="number" or n<=0 or n~=math.floor(n) then return false end
    local a=account(p)
    if a.gold<n then return false end
    a.gold=a.gold-n
    save(p,a)
    if L.refresh_hud then L.refresh_hud(p) end
    return true
end
local function nearby(p,id)
    local station=S.stations[id]
    local pos=p:get_pos()
    if not station or not pos then return false end
    local dx,dy,dz=pos.x-station.x,pos.y-station.y,pos.z-station.z
    if dx*dx+dy*dy+dz*dz>25 then return false end
    local node=core.get_node_or_nil(station)
    return node and node.name=="lifecraft_world:"..station.node
end
local function shop_open()
    local m=L.minute()
    return m>=540 and m<1020
end
local function sale_price(p,key)
    if forest.goods[key] then return forest.price(key,L.has_profession(p,"foraging","botanist"),L.has_profession(p,"foraging","tapper")) end
    if mine_labels[key] then return math.floor(E.prices[key].sale*(gem_keys[key] and L.has_profession(p,"mining","gemologist") and 130 or 100)/100) end
    if G.honey_prices[key] then return math.floor(G.honey_prices[key]*(L.has_profession(p,"farming","artisan") and 140 or 100)/100) end
    local crop,q=Q.split(key)
    if q~="normal" and L.rules.crops[crop] then return Q.price(L.profession_rules.crop_price(E.prices[crop].sale,L.has_profession(p,"farming","tiller")),q) end
    if key=="apple" then return L.profession_rules.crop_price(E.prices.apple.sale,L.has_profession(p,"farming","tiller")) end
    if A.products[key] then return A.price(key,L.has_profession(p,"farming","artisan")) end
    if bar_labels[key] then return math.floor(E.prices[key].sale*(L.has_profession(p,"mining","blacksmith") and 1.5 or 1)) end
    if F.fish[key] or F.trap_goods[key] then
        return F.price(E.prices[key].sale,L.has_profession(p,"fishing","fisher"),L.has_profession(p,"fishing","angler"))
    end
    if labels[key] or (q~="normal" and labels[crop]) then
        local price=E.prices[key].sale
        return L.has_profession(p,"farming","rancher") and math.floor(price*120/100) or price
    end
    return L.profession_rules.crop_price(E.prices[key].sale,L.has_profession(p,"farming","tiller"))
end
local function show(p,id,msg,page)
    page=math.max(1,math.min(17,math.floor(page or 1)))
    if id=="shop" then local _,pages=seeds(1); page=math.min(page,pages) end
    if not nearby(p,id) then return end
    local a=account(p)
    local esc=core.formspec_escape
    local inv=p:get_inventory()
    local s={"formspec_version[4]size[12,9.3]",
        "label[0.5,0.4;"..(id=="shop" and "General store" or "Shipping box").."]",
        "label[0.5,0.9;Gold: "..a.gold.." | Pending shipment: "..a.pending.."]"}
    if id=="shop" then
        s[#s+1]="label[0.5,1.4;Open 09:00 - 17:00 | Seasonal seeds]"
        if shop_open() then
            local row=0
            local seedlist,pages=seeds(page)
            for _,key in ipairs(seedlist) do
                local c=L.rules.crops[key]
                do
                    local y=2+row
                    s[#s+1]="item_image[0.5,"..y..";0.8,0.8;"..prefix..key.."_seed]"
                    s[#s+1]="label[1.5,"..(y+0.35)..";"..esc(c.label.." seeds - "..E.prices[key].seed.."g each").."]"
                    s[#s+1]="button[7.2,"..y..";1.8,0.75;buy_"..key.."_1;Buy 1]"
                    s[#s+1]="button[9.2,"..y..";2,0.75;buy_"..key.."_5;Buy 5]"
                    row=row+1
                end
            end
            if row==0 then s[#s+1]="label[0.5,2.1;No seasonal seeds available.]" end
            if pages>1 then s[#s+1]="button[0.5,7;2.5,0.65;seed_next;Seeds "..page.."/"..pages.."]" end
            s[#s+1]="label[0.5,5.2;Apple tree seedling - 2000g]button[7.2,4.9;4,0.75;buy_apple_seedling;Buy]"
            local tier=L.inventory_rules.next_upgrade(inv:get_size("main"))
            if tier then
                s[#s+1]="label[0.5,6.2;"..tier.label.." ("..tier.size.." slots) - "..tier.price.."g]button[7.2,5.9;4,0.75;buy_backpack;Upgrade]"
            else s[#s+1]="label[0.5,6.2;Backpack fully upgraded.]" end
        else s[#s+1]="label[0.5,2.1;The store is closed.]" end
    else
        s[#s+1]="label[0.5,1.4;Payment arrives tomorrow.]"
        s[#s+1]="button[4.0,1.1;1.25,0.65;page_farm;Farm]button[5.3,1.1;1.25,0.65;page_fish;Fish]button[6.6,1.1;1.25,0.65;page_bars;Bars]button[7.9,1.1;1.6,0.65;page_artisan;Artisan]button[9.55,1.1;1.8,0.65;page_quality;Quality]"
        s[#s+1]="button[5.6,7;1.8,0.65;page_animals;Animals]button[7.6,7;1.8,0.65;page_extra;New crops]button[9.6,7;1.6,0.65;page_honey;Honey]"
        s[#s+1]="button[9.55,0.15;1.8,0.65;page_forest;Forest]"
        if page==11 or page==18 or page==19 then s[#s+1]="button[0.5,7;3.8,0.65;animal_next;Animal page "..(page==11 and 1 or page==18 and 2 or 3).."/3]" end
        if page==16 or page==17 then s[#s+1]="button[0.5,7;3.8,0.65;forest_next;Forest page "..(page==16 and 1 or 2).."/2]" end
        if page==3 or page==15 then s[#s+1]="button[0.5,7;3.8,0.65;mine_next;Mining page "..(page==3 and 1 or 2).."/2]" end
        if page==2 or page==13 or page==14 then s[#s+1]="button[0.5,7;3.8,0.65;fish_next;Fishing page "..(page==2 and 1 or page==13 and 2 or 3).."/3]" end
        if page==4 or page==12 or page==20 or page==21 then s[#s+1]="button[0.5,7;3.8,0.65;artisan_next;Artisan page "..(page==4 and 1 or page==12 and 2 or page==20 and 3 or 4).."/4]" end
        if page>=5 and page<=8 then s[#s+1]="button[0.5,7.0;3,0.65;quality_next;Quality page "..(page-4).."/4]" end
        for i,key in ipairs(ship_order(page)) do
            local y=1.8+(i-1)*0.85
            local crop,q=Q.split(key)
            local quality_label=q~="normal" and labels[crop] and (labels[crop].." ("..q..")") or q~="normal" and L.rules.crops[crop] and (L.rules.crops[crop].label.." ("..q..")") or (key=="apple" and "Apple") or (G.honey_prices[key] and ({honey="Honey",tulip_honey="Tulip honey",sunflower_honey="Sunflower honey"})[key])
            local count=0
            for _,stack in ipairs(inv:get_list("main") or {}) do
                if stack:get_name()==prefix..key then count=count+stack:get_count() end
            end
            s[#s+1]="item_image[0.5,"..y..";0.7,0.7;"..prefix..key.."]"
            s[#s+1]="label[1.4,"..(y+0.3)..";"..esc((quality_label or (A.products[key] and A.products[key].label) or bar_labels[key] or mine_labels[key] or (forest.goods[key] and forest.goods[key].label) or labels[key] or (F.fish[key] and F.fish[key].label) or (F.trap_goods[key] and F.trap_goods[key].label) or L.rules.crops[key].label).." - "..sale_price(p,key).."g | Owned: "..count).."]"
            s[#s+1]="button[7.2,"..y..";1.8,0.7;ship_"..key.."_1;Ship 1]"
            s[#s+1]="button[9.2,"..y..";2,0.7;ship_"..key.."_all;Ship all]"
        end
        if a.last_sale>0 and page<5 and page~=4 and page~=2 and page~=3 then s[#s+1]="label[0.5,7.1;Last shipment paid: "..a.last_sale.."g]" end
    end
    if msg then s[#s+1]="label[0.5,7.8;"..esc(msg).."]" end
    s[#s+1]="button_exit[9.2,8.3;2,0.75;close;Close]"
    sessions[p:get_player_name()]={id=id,page=page}
    core.show_formspec(p:get_player_name(),formname,table.concat(s))
end
function L.open_station(p,id) show(p,id) end
core.register_on_player_receive_fields(function(p,name,fields)
    if name~=formname then return end
    local pname=p:get_player_name()
    local session=sessions[pname]
    local id=session and session.id
    if fields.quit or not id or not nearby(p,id) then sessions[pname]=nil; return true end
    if id=="shop" and fields.seed_next then
        local _,pages=seeds(1); show(p,id,nil,session.page%pages+1); return true
    end
    if id=="shipping" and (fields.animal_next or fields.page_forest or fields.forest_next or fields.mine_next or fields.fish_next or fields.artisan_next or fields.page_animals or fields.page_extra or fields.page_honey or fields.page_farm or fields.page_fish or fields.page_bars or fields.page_artisan or fields.page_quality or fields.quality_next) then
        show(p,id,nil,fields.animal_next and (session.page==11 and 18 or session.page==18 and 19 or 11) or fields.page_forest and 16 or fields.forest_next and (session.page==16 and 17 or 16) or fields.mine_next and (session.page==15 and 3 or 15) or fields.fish_next and (session.page==2 and 13 or session.page==13 and 14 or 2) or fields.artisan_next and (session.page==4 and 12 or session.page==12 and 20 or session.page==20 and 21 or 4) or fields.page_animals and 11 or fields.page_extra and 9 or fields.page_honey and 10 or fields.quality_next and (session.page==8 and 5 or session.page+1) or fields.page_quality and 5 or fields.page_artisan and 4 or fields.page_bars and 3 or fields.page_fish and 2 or 1); return true
    end
    local inv=p:get_inventory()
    local a=account(p)
    local message="Select an item."
    if id=="shop" and fields.buy_backpack then
        if not shop_open() then message="Store is closed."
        else local ok; ok,message=L.upgrade_backpack(p) end
        show(p,id,message,session.page); return true
    end
    if id=="shop" and fields.buy_apple_seedling then
        if not shop_open() then message="Store is closed."
        elseif not inv:room_for_item("main",prefix.."apple_seedling") then message="Inventory full."
        elseif a.gold<Q.apple.seed_price then message="Not enough gold."
        else a.gold=a.gold-Q.apple.seed_price; inv:add_item("main",prefix.."apple_seedling"); save(p,a); message="Seedling purchased." end
        if L.refresh_hud then L.refresh_hud(p) end
        show(p,id,message,session.page); return true
    end
    for _,key in ipairs(id=="shop" and seeds(session.page) or ship_order(session.page)) do
        local count=fields["buy_"..key.."_1"] and 1 or fields["buy_"..key.."_5"] and 5
        if id=="shop" and count then
            local stack=ItemStack(prefix..key.."_seed "..count)
            if not shop_open() then message="Store is closed."
            elseif L.rules.crops[key].season~=L.season() and not (L.greenhouse_built and L.greenhouse_built()) then message="Not in season."
            elseif not inv:room_for_item("main",stack) then message="Inventory full."
            elseif not E.purchase(a,key,count) then message="Not enough gold."
            else
                local leftover=inv:add_item("main",stack)
                if leftover:is_empty() then
                    save(p,a); message="Purchased "..count.." seeds."
                    if L.guide_mark then L.guide_mark(p,"shop") end
                else
                    local added=count-leftover:get_count()
                    if added>0 then inv:remove_item("main",ItemStack(prefix..key.."_seed "..added)) end
                    message="Inventory full."
                end
            end
            break
        elseif id=="shipping" and (fields["ship_"..key.."_1"] or fields["ship_"..key.."_all"]) then
            local total=0
            for _,stack in ipairs(inv:get_list("main") or {}) do
                if stack:get_name()==prefix..key then total=total+stack:get_count() end
            end
            local wanted=fields["ship_"..key.."_all"] and total or math.min(1,total)
            if wanted<1 then message="No items to ship."
            else
                local remaining,removed=wanted,0
                -- Stack limit can be smaller than the total; remove in bounded batches.
                while remaining>0 do
                    local take=math.min(remaining,99)
                    local actual=inv:remove_item("main",ItemStack(prefix..key.." "..take)):get_count()
                    if actual<=0 then break end
                    removed=removed+actual
                    remaining=remaining-actual
                end
                if removed>0 then
                    E.ship(a,key,removed,L.day(),sale_price(p,key)); save(p,a); message="Shipped "..removed.." items."
                    if L.guide_mark and L.rules.crops[Q.split(key)] then L.guide_mark(p,"ship") end
                else message="No crops to ship." end
            end
            break
        end
    end
    if L.refresh_hud then L.refresh_hud(p) end
    show(p,id,message,session.page)
    return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
-- Install stations in worlds generated before the economy update, without replacing player builds.
local floors={}
for _,s in pairs(S.stations) do floors[(s.x)..":"..(s.y-1)..":"..s.z]=s end
core.register_lbm({
    name=prefix.."economy_stations_v1",label="Install missing economy stations",
    nodenames={"lifecraft_world:grass","lifecraft_world:planks"},run_at_every_load=true,
    action=function(pos)
        local s=floors[pos.x..":"..pos.y..":"..pos.z]
        if s then
            local n=core.get_node_or_nil(s)
            if n and n.name=="air" then core.set_node(s,{name="lifecraft_world:"..s.node}) end
        end
    end,
})
