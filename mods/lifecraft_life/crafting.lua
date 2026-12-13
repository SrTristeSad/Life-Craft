local L=lifecraft_life
local C=dofile(core.get_modpath("lifecraft_life").."/craft_rules.lua")
local P="lifecraft_life:"
local formname=P.."crafting"
local function texture(r,g,b)
    return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(r,g,b,255),64)))
end
local wood=texture(153,108,65)
local metal=texture(195,168,94)
local function farm_place(stack,p,pointed)
    if not p or not p:is_player() or not pointed or pointed.type~="node" then return stack end
    local pos=pointed.above
    if lifecraft_world.layout.zone(pos.x,pos.z)~="farm" then
        core.chat_send_player(p:get_player_name(),"Place crafted objects on your farm.")
        return stack
    end
    return core.item_place_node(stack,p,pointed)
end
local function chest_access(pos,p)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=5
        and core.get_meta(pos):get_string("owner")==p:get_player_name() and not core.is_protected(pos,p:get_player_name())
end
core.register_node(P.."chest",{
    description="Chest",tiles={wood,wood,wood,wood,wood,metal},groups={dig_immediate=3},
    on_place=farm_place,
    on_construct=function(pos) core.get_meta(pos):get_inventory():set_size("main",24) end,
    after_place_node=function(pos,p) if p then core.get_meta(pos):set_string("owner",p:get_player_name()) end end,
    can_dig=function(pos,p)
        local m=core.get_meta(pos)
        return chest_access(pos,p) and m:get_inventory():is_empty("main")
    end,
    on_rightclick=function(pos,node,p,stack)
        if not chest_access(pos,p) then return stack end
        local location="nodemeta:"..pos.x..","..pos.y..","..pos.z
        local size=p:get_inventory():get_size("main")
        local rows=math.ceil(size/8)
        core.show_formspec(p:get_player_name(),P.."chest",
            "formspec_version[4]size[11,"..(5.1+rows*1.15).."]label[0.4,0.3;Chest]list["..location..";main;0.4,0.8;8,3;]label[0.4,4.4;Backpack]list[current_player;main;0.4,4.9;8,"..rows..";]listring["..location..";main]listring[current_player;main]")
        return stack
    end,
    allow_metadata_inventory_put=function(pos,list,index,stack,p)
        return chest_access(pos,p) and list=="main" and stack:get_count() or 0
    end,
    allow_metadata_inventory_take=function(pos,list,index,stack,p)
        return chest_access(pos,p) and list=="main" and stack:get_count() or 0
    end,
    allow_metadata_inventory_move=function(pos,from,fi,to,ti,count,p)
        return chest_access(pos,p) and from=="main" and to=="main" and count or 0
    end,
})
core.register_node(P.."torch",{
    description="Torch",drawtype="nodebox",tiles={metal,wood,wood,wood,wood,wood},
    node_box={type="fixed",fixed={-0.08,-0.5,-0.08,0.08,0.2,0.08}},
    selection_box={type="fixed",fixed={-0.15,-0.5,-0.15,0.15,0.3,0.15}},
    paramtype="light",sunlight_propagates=true,walkable=false,light_source=12,
    groups={dig_immediate=3},on_place=farm_place,
})
core.register_node(P.."path",{
    description="Gravel path",drawtype="nodebox",tiles={texture(150,142,126)},
    node_box={type="fixed",fixed={-0.5,-0.5,-0.5,0.5,-0.38,0.5}},
    paramtype="light",sunlight_propagates=true,walkable=false,
    groups={dig_immediate=3},on_place=farm_place,
})
core.register_craftitem(P.."field_snack",{
    description="Field snack (+45 energy)",inventory_image=texture(135,166,71),
    on_use=function(stack,p)
        if p and p:is_player() and L.restore_energy(p,45)>0 then stack:take_item(1) end
        return stack
    end,
})
local function counts(inv)
    local out={}
    for _,stack in ipairs(inv:get_list("main") or {}) do
        local key=stack:get_name():match("^lifecraft_life:(.+)$")
        if key then out[key]=(out[key] or 0)+stack:get_count() end
    end
    return out
end
local function craft(p,r)
    r=C.effective(r,L.has_profession(p,"fishing","trapper"))
    if not C.unlocked(r,L.skill_level(p,r.skill)) then return "Recipe locked." end
    local inv=p:get_inventory()
    if not C.has_materials(r,counts(inv)) then return "Missing materials." end
    -- Work on a detached copy of the current inventory; publish once on success.
    local old=inv:get_list("main")
    local list={}
    for i,stack in ipairs(old) do list[i]=ItemStack(stack) end
    for key,need in pairs(r.ingredients) do
        for _,stack in ipairs(list) do
            if stack:get_name()==P..key and need>0 then
                local n=math.min(need,stack:get_count())
                stack:take_item(n); need=need-n
            end
        end
        if need>0 then return "Missing materials." end
    end
    local result=ItemStack(P..r.output.." "..r.count)
    for _,stack in ipairs(list) do
        if stack:get_name()==result:get_name() then result=stack:add_item(result) end
        if result:is_empty() then break end
    end
    if not result:is_empty() then
        for _,stack in ipairs(list) do
            if stack:is_empty() then result=stack:add_item(result) end
            if result:is_empty() then break end
        end
    end
    if not result:is_empty() then return "Inventory full." end
    inv:set_list("main",list)
    return "Crafted "..r.label.."."
end
function L.craft_recipe(p,id)
    if not p or not p:is_player() then return "Player required." end
    for _,r in ipairs(C.recipes) do
        if r.id==id then return craft(p,r) end
    end
    return "Unknown recipe."
end
local pages={}
local page_size=5
local function show(p,msg,page,category)
    category=(category=="building" or category=="garden") and category or "all"
    local recipes=C.list(category)
    local maxpage=math.ceil(#recipes/page_size)
    page=math.max(1,math.min(maxpage,page or 1))
    pages[p:get_player_name()]={page=page,category=category}
    local inv=p:get_inventory()
    local materials=counts(inv)
    local form={"formspec_version[4]size[12,8.8]label[0.5,0.4;"..(category=="garden" and "Garden decorations" or category=="building" and "Farm building" or "Crafting").."]",
        "button[4.9,0.12;1.85,0.62;all_recipes;All]button[6.95,0.12;2.2,0.62;building_recipes;Building]button[9.35,0.12;2.1,0.62;garden_recipes;Garden]"}
    for i=(page-1)*page_size+1,math.min(page*page_size,#recipes) do
        local r=C.effective(recipes[i],L.has_profession(p,"fishing","trapper"))
        local y=0.9+((i-1)%page_size)*1.25
        local level=L.skill_level(p,r.skill)
        local ready=C.unlocked(r,level)
        local req={}
        for k,n in pairs(r.ingredients) do req[#req+1]=k.." "..(materials[k] or 0).."/"..n end
        table.sort(req)
        form[#form+1]="item_image[0.5,"..y..";0.8,0.8;"..P..r.output.."]"
        form[#form+1]="label[1.5,"..(y+0.15)..";"..r.label.." x"..r.count.."]"
        form[#form+1]="label[1.5,"..(y+0.5)..";"..core.formspec_escape(table.concat(req," | ")).."]"
        if ready then form[#form+1]="button[8.5,"..y..";2.8,0.75;make_"..r.id..";Craft]"
        else form[#form+1]="label[7.7,"..(y+0.35)..";"..L.skill_rules.labels[r.skill].." Lv "..r.level.."]" end
    end
    form[#form+1]="button[0.5,7.9;1.8,0.7;prev;Previous]label[2.6,8.25;"..page.." / "..maxpage.."]button[4,7.9;1.8,0.7;next;Next]"
    if msg then form[#form+1]="label[0.5,7.5;"..core.formspec_escape(msg).."]"
    elseif category=="garden" then
        form[#form+1]="label[0.5,7.5;Place on grass or your own floor. Plants follow the seasons.]"
    elseif category=="building" then
        form[#form+1]="label[0.5,7.5;/rotate to orient pieces. /finish to select a finishing kit color.]"
    end
    form[#form+1]="button_exit[9,7.9;2.3,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),formname,table.concat(form))
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form=="" and fields.lc_crafting then show(p); return true end
    if form~=formname or fields.quit then return end
    local state=pages[p:get_player_name()]
    if not state then return true end
    if fields.all_recipes or fields.building_recipes or fields.garden_recipes then
        show(p,nil,1,fields.garden_recipes and "garden" or fields.building_recipes and "building" or "all")
        return true
    end
    local page,category=state.page,state.category
    local recipes=C.list(category)
    if fields.prev or fields.next then show(p,nil,page+(fields.next and 1 or -1),category); return true end
    for i=(page-1)*page_size+1,math.min(page*page_size,#recipes) do
        local r=recipes[i]
        if fields["make_"..r.id] then show(p,craft(p,r),page,category); return true end
    end
end)
core.register_on_leaveplayer(function(p) pages[p:get_player_name()]=nil end)
core.register_chatcommand("crafting",{description="Open crafting menu",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Player not connected." end
    show(p); return true
end})

core.register_chatcommand("build",{description="Open farm construction and furniture recipes",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Player not connected." end
    show(p,nil,1,"building"); return true
end})

core.register_chatcommand("garden",{description="Open garden decoration recipes",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Player not connected." end
    show(p,nil,1,"garden"); return true
end})
