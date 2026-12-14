local L=lifecraft_life
local C=dofile(core.get_modpath("lifecraft_life").."/craft_rules.lua")
local T=dofile(core.get_modpath("lifecraft_life").."/craft_transaction.lua")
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
function L.workbench_access(p,pos)
    if not pos or not L.owns_furniture then return false end
    local n=core.get_node_or_nil(pos)
    return n and n.name==P.."workbench" and L.owns_furniture(pos,p) or false
end
local storage_names={P.."chest",P.."cabinet",P.."storage_chest",P.."storage_chest_large"}
function L.workbench_sources(p,pos)
    if not L.workbench_access(p,pos) then return {} end
    local radius=T.radius
    local minp={x=pos.x-radius,y=pos.y-radius,z=pos.z-radius}
    local maxp={x=pos.x+radius,y=pos.y+radius,z=pos.z+radius}
    local sources={}
    for _,q in ipairs(T.ordered(pos,core.find_nodes_in_area(minp,maxp,storage_names))) do
        local n=core.get_node_or_nil(q)
        local inv,list
        if n and n.name==P.."chest" and chest_access(q,p) then
            inv=core.get_meta(q):get_inventory()
            list="main"
        elseif n and L.storage_crafting_source then
            inv,list=L.storage_crafting_source(q,p)
        end
        if inv and list and inv:get_size(list)>0 then
            sources[#sources+1]={inv=inv,list=list,pos={x=q.x,y=q.y,z=q.z}}
        end
    end
    return sources
end
local function source_lists(p,bench,use_storage)
    local sources={{inv=p:get_inventory(),list="main"}}
    if bench and use_storage==true then
        for _,source in ipairs(L.workbench_sources(p,bench)) do sources[#sources+1]=source end
    end
    local lists={}
    for index,source in ipairs(sources) do lists[index]=source.inv:get_list(source.list) or {} end
    return sources,lists
end
local function craft(p,r,batch,bench,use_storage)
    batch=batch or 1
    if not C.batch_valid(batch) then return "Invalid batch." end
    r=C.effective(r,L.has_profession(p,"fishing","trapper"))
    if not C.unlocked(r,L.skill_level(p,r.skill)) then return "Recipe locked." end
    if not core.registered_items[P..r.output] then return "Recipe unavailable." end
    -- Discover accessible, currently loaded sources again for every action.
    local sources,original=source_lists(p,bench,use_storage)
    if not C.has_materials(r,T.counts(original),batch) then return "Missing materials." end
    local lists,changed,err=T.plan(r,batch,original,ItemStack)
    if not lists then return err end
    -- Lua callbacks run synchronously. Publish only changed lists after all
    -- materials and result space have been checked. Never deposit into chests.
    for index,source in ipairs(sources) do
        if changed[index] then source.inv:set_list(source.list,lists[index]) end
    end
    if batch==1 then return "Crafted "..r.label.."." end
    return "Crafted "..r.label.." x"..(r.count*batch).."."
end
function L.craft_recipe(p,id)
    if not p or not p:is_player() then return "Player required." end
    local r=C.find(id)
    return r and craft(p,r,1) or "Unknown recipe."
end
function L.craft_at_workbench(p,pos,id,batch,use_storage)
    if not L.workbench_access(p,pos) then return "Workbench unavailable." end
    if not C.batch_valid(batch) then return "Invalid batch." end
    local r=C.find(id)
    return r and craft(p,r,batch,pos,use_storage) or "Unknown recipe."
end
local pages={}
local page_size=5
local function show(p,msg,state)
    state=state or {}
    local category=C.category_labels[state.category] and state.category or "all"
    local bench=state.bench
    if bench and not L.workbench_access(p,bench) then
        bench=nil
        msg="Workbench unavailable. Single crafting only."
    end
    local batch=bench and C.batch_valid(state.batch) and state.batch or 1
    local recipes=C.list(category)
    local maxpage=math.max(1,math.ceil(#recipes/page_size))
    local page=math.max(1,math.min(maxpage,state.page or 1))
    local use_storage=bench~=nil and state.use_storage~=false
    pages[p:get_player_name()]={page=page,category=category,bench=bench,batch=batch,use_storage=use_storage}
    local sources,lists=source_lists(p,bench,use_storage)
    local materials=T.counts(lists)
    local form={"formspec_version[4]size[12,10.7]",
        "label[0.5,0.38;"..(bench and "Workbench" or "Crafting").." - "..C.category_labels[category].."]"}
    for index,d in ipairs(C.categories) do
        local x=.5+((index-1)%5)*2.2
        local y=.85+math.floor((index-1)/5)*.68
        form[#form+1]="button["..x..","..y..";2.1,.61;cat_"..d.id..";"..(d.id==category and "> " or "")..d.label.."]"
    end
    if bench then
        form[#form+1]="label[.5,2.42;Batch size:]"
        for index,n in ipairs({1,5,10}) do
            form[#form+1]="button["..(2.35+(index-1)*1.6)..",2.14;1.5,.62;batch_"..n..";"..(n==batch and "> " or "").."x"..n.."]"
        end
        form[#form+1]="button[7.35,2.14;4.1,.62;toggle_storage;"..
            (use_storage and ("Nearby storage: "..(#sources-1)) or "Nearby storage: Off").."]"
    else
        form[#form+1]="label[.5,2.42;Build and use a workbench to craft in batches.]"
    end
    for index=(page-1)*page_size+1,math.min(page*page_size,#recipes) do
        local recipe=C.effective(recipes[index],L.has_profession(p,"fishing","trapper"))
        local y=2.93+((index-1)%page_size)*1.27
        local unlocked=C.unlocked(recipe,L.skill_level(p,recipe.skill))
        local enough=C.has_materials(recipe,materials,batch)
        local req={}
        for k,n in pairs(recipe.ingredients) do
            local def=core.registered_items[P..k]
            local label=def and def.description and def.description:match("^[^\n]+") or k
            req[#req+1]=label.." "..(materials[k] or 0).."/"..(n*batch)
        end
        table.sort(req)
        form[#form+1]="item_image[.5,"..y..";.8,.8;"..P..recipe.output.."]"
        form[#form+1]="label[1.5,"..(y+.13)..";"..core.formspec_escape(recipe.label).." x"..(recipe.count*batch).."]"
        form[#form+1]="label[1.5,"..(y+.47)..";"..core.formspec_escape(table.concat(req," | ")).."]"
        if unlocked and enough then
            form[#form+1]="button[9,"..y..";2.4,.7;make_"..recipe.id..";Craft]"
        elseif not unlocked then
            form[#form+1]="label[9,"..(y+.15)..";"..core.formspec_escape(L.skill_rules.labels[recipe.skill].." Lv "..recipe.level).."]"
        else
            form[#form+1]="label[9,"..(y+.15)..";Missing materials]"
        end
    end
    local help=use_storage and "Backpack first, then owned storage within 4 blocks. Results go to backpack."
        or "Materials shown as available / required for the selected batch."
    form[#form+1]="label[.5,9.45;"..core.formspec_escape(msg or help).."]"
    form[#form+1]="button[.5,9.85;1.8,.7;prev;Previous]label[2.6,10.2;"..page.." / "..maxpage.."]button[4,9.85;1.8,.7;next;Next]"
    form[#form+1]="button_exit[9,9.85;2.3,.7;close;Close]"
    core.show_formspec(p:get_player_name(),formname,table.concat(form))
end
function L.open_workbench(p,pos)
    if not L.workbench_access(p,pos) then return false end
    show(p,nil,{bench=vector.new(pos),batch=1,use_storage=true})
    return true
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form=="" and fields.lc_crafting then show(p); return true end
    if form~=formname then return end
    local name=p:get_player_name()
    local state=pages[name]
    if fields.quit or fields.close then pages[name]=nil; return true end
    if not state then return true end
    if state.bench and not L.workbench_access(p,state.bench) then
        show(p,"Workbench unavailable.",{category=state.category,page=state.page})
        return true
    end
    for _,d in ipairs(C.categories) do
        if fields["cat_"..d.id] then state.category=d.id; state.page=1; show(p,nil,state); return true end
    end
    if state.bench then
        if fields.toggle_storage then
            state.use_storage=not state.use_storage
            show(p,nil,state)
            return true
        end
        for _,n in ipairs({1,5,10}) do
            if fields["batch_"..n] then state.batch=n; show(p,nil,state); return true end
        end
    end
    if fields.prev or fields.next then
        state.page=state.page+(fields.next and 1 or -1)
        show(p,nil,state); return true
    end
    local recipes=C.list(state.category)
    for index=(state.page-1)*page_size+1,math.min(state.page*page_size,#recipes) do
        local recipe=recipes[index]
        if fields["make_"..recipe.id] then
            local msg
            if state.bench then msg=L.craft_at_workbench(p,state.bench,recipe.id,state.batch,state.use_storage)
            else msg=L.craft_recipe(p,recipe.id) end
            show(p,msg,state); return true
        end
    end
    return true
end)
core.register_on_leaveplayer(function(p) pages[p:get_player_name()]=nil end)
for _,command in ipairs({{name="crafting",category="all"},{name="build",category="building"},{name="garden",category="garden"}}) do
    local category=command.category
    core.register_chatcommand(command.name,{description="Open "..C.category_labels[category].." crafting recipes",func=function(name)
        local p=core.get_player_by_name(name)
        if not p then return false,"Player not connected." end
        show(p,nil,{category=category}); return true
    end})
end
