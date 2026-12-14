-- Never loaded in a normal game. Copied into a disposable game by smoke.sh.
local L=lifecraft_life
local W="lifecraft_world:"
local P="lifecraft_life:"
local M=lifecraft_world.layout
local Surface=dofile(core.get_modpath("lifecraft_world").."/terrain_surface.lua")
local town_floor=M.plot_floor("town")
local Mine=lifecraft_world.mine
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local E=dofile(core.get_modpath("lifecraft_life").."/economy_rules.lua")
local C=dofile(core.get_modpath("lifecraft_life").."/craft_rules.lua")
local FR=dofile(core.get_modpath("lifecraft_life").."/furniture_rules.lua")
local checked=0
local storage=core.get_mod_storage()
local reopening=storage:get_int("phase")==1
local ledger_pos={x=-97,y=8,z=33}
local soil_pos={x=-96,y=8,z=33}
local crop_pos={x=-96,y=9,z=33}
local function check(ok,msg)
    assert(ok,"LIFECRAFT_SMOKE: "..msg)
    checked=checked+1
end
local function node(pos,name)
    local n=core.get_node(pos).name
    local lighting=lifecraft_world.lighting_rules
    local actual=n:match("^lifecraft_world:(.+)$")
    local expected=name:match("^lifecraft_world:(.+)$")
    local vegetation=lifecraft_world.vegetation and lifecraft_world.vegetation.rules
    check(n==name or (actual and expected and lighting and lighting.matches(actual,expected))
        or (actual and expected and vegetation and vegetation.matches(actual,expected)),
        core.pos_to_string(pos).." expected "..name..", got "..n)
end
local function item(key)
    check(core.registered_items[P..key]~=nil,"unregistered item "..key)
end
local function registry()
    check(M.revision==10 and town_floor==12 and M.plot_floor("farm")==8,"new world and reopened world must use revision 10")
    for key,d in pairs(E.prices) do
        item(key)
        if d.seed then item(key.."_seed") end
    end
    for _,r in ipairs(C.recipes) do
        item(r.output)
        for key in pairs(r.ingredients) do item(key) end
    end
    for _,s in pairs(S.stations) do check(core.registered_nodes[W..s.node]~=nil,"unregistered station "..s.node) end
    for _,name in ipairs({"map","travel","horse","museum","appearance","camera","view","atmosphere","calendar","skills","sleep","ring","guide","audio","explore","wildlife","build","rotate","buildpreview","finish","garden"}) do
        check(core.registered_chatcommands[name]~=nil,"unregistered command "..name)
    end
    for _,site in ipairs(lifecraft_world.exploration_sites) do for key in pairs(site.loot) do item(key) end end
    check(core.registered_nodes[W.."water"].pointable,"water must be selectable with a liquid-pointing tool")
    -- Visual replacements must preserve registered IDs and crop callbacks.
    local V=L.crop_visuals
    local icons={}
    for _,key in ipairs(V.order) do
        local base=core.registered_items[P..key]
        check(base and base.inventory_image and not icons[base.inventory_image],"unique harvest icon "..key)
        icons[base.inventory_image]=true
        local seed=core.registered_items[P..key.."_seed"]
        check(seed and seed.inventory_image~=base.inventory_image and type(seed.on_place)=="function","seed visual and callback "..key)
        local silver=core.registered_items[P..key.."_silver"].inventory_image
        local gold=core.registered_items[P..key.."_gold"].inventory_image
        check(silver~=base.inventory_image and gold~=base.inventory_image and silver~=gold,"distinct quality icons "..key)
        for stage=1,4 do
            local d=core.registered_nodes[P..key.."_"..stage]
            check(d and d.drawtype=="mesh" and d.mesh==V.mesh(key,stage),"crop mesh "..key.." stage "..stage)
            check(d._lc_crop==key and not d.walkable and not d.diggable and d.drop=="" and type(d.on_rightclick)=="function","crop behavior preserved")
        end
    end
    for _,key in ipairs({"apple_sapling","apple_tree","apple_tree_ripe"}) do
        local d=core.registered_nodes[P..key]
        check(d and d.drawtype=="mesh" and d.mesh==V.mesh(key) and d.groups.lc_fruit_tree==1
            and not d.walkable and type(d.on_rightclick)=="function","fruit tree visual and behavior "..key)
    end
    check(core.registered_nodes[P.."withered"].drawtype=="mesh" and not core.registered_nodes[P.."withered"].diggable,"withered crop mesh")
    for _,name in ipairs({"axe","pickaxe","hoe","watering_can","scythe","fishing_rod","copper_rod","iron_rod","rusty_sword","copper_sword","iron_sword","gold_sword"}) do
        local d=core.registered_items[P..name]
        check(d and d.inventory_image and d.inventory_image:sub(1,5)=="[png:" and d.wield_scale.x<1,"rendered tool icon "..name)
    end
    for _,name in ipairs({"tree_trunk_base","tree_trunk_middle","tree_trunk_top"}) do
        local d=core.registered_nodes[W..name]
        check(d and d.drawtype=="mesh" and d.walkable and d.groups.tree==1,"natural tree trunk "..name)
    end
    for _,kind in ipairs({"oak","maple","pine"}) do
        local crown=core.registered_nodes[W.."crown_"..kind.."_1"]
        local fill=core.registered_nodes[W.."leaves_"..kind.."_1"]
        check(crown and crown.drawtype=="mesh" and not crown.walkable and crown.groups.leaves==1,"whole tree canopy "..kind)
        check(fill and fill.drawtype=="airlike" and not fill.walkable and fill.groups.leaves==1,"nonobstructive crown marker "..kind)
        local expected=kind=="oak" and "lc_cc0_oak_small.obj" or kind=="pine" and "lc_cc0_pine_small.obj" or "lc_nature_maple.obj"
        for season=1,4 do
            local d=core.registered_nodes[W.."crown_"..kind.."_"..season]
            check(d.mesh==expected and not d.walkable and d.groups.leaves==1,"seasonal canopy registration "..kind)
        end
    end
    core.log("action","LIFECRAFT_SMOKE registry passed")
end
local function farm_cycle()
    local soil={x=-96,y=8,z=33}
    local crop={x=-96,y=9,z=33}
    local farm_pos={x=-95,y=9,z=33}
    local sleep_pos={x=-118,y=9,z=36}
    -- Earlier probes are deliberately spread across the region. Reload the
    -- generated farm blocks before touching persistent test metadata: Luanti
    -- can evict unused blocks during a long headless run without players.
    core.load_area({x=-125,y=8,z=31},{x=-93,y=12,z=43})
    node(ledger_pos,W.."grass")
    local meta=core.get_meta(ledger_pos)
    local inv=core.create_detached_inventory("lifecraft_smoke_inventory",{})
    inv:set_size("main",32)
    -- Exercise real registered item/node callbacks using real ItemStacks, map
    -- metadata and a detached inventory. No network client is impersonated.
    local pos=farm_pos
    local p={}
    function p:is_player() return true end
    function p:get_player_name() return "lifecraft_smoke" end
    function p:get_pos() return pos end
    function p:get_meta() return meta end
    function p:get_inventory() return inv end
    function p:get_wielded_item() return ItemStack(P.."hoe") end
    local sneak=false
    function p:get_player_control() return {sneak=sneak} end
    node(soil,W.."grass"); node(crop,"air")
    check(L.gold(p)==E.starting_gold,"starting gold")
    check(L.pay_gold(p,100) and L.gold(p)==400,"gold debit")
    check(not L.pay_gold(p,99999),"reject insufficient funds")
    check(L.reward_gold(p,50) and L.gold(p)==450,"gold reward")
    local pointed={type="node",under=soil,above=crop}
    core.registered_items[P.."hoe"].on_use(ItemStack(P.."hoe"),p,pointed)
    node(soil,P.."tilled")
    local seed=core.registered_items[P.."turnip_seed"].on_place(ItemStack(P.."turnip_seed 2"),p,pointed)
    check(seed:get_count()==1,"plant consumes exactly one seed")
    node(crop,P.."turnip_1")
    check(not core.registered_nodes[P.."turnip_1"].diggable,"growing crop cannot be dug")
    check(not core.registered_nodes[P.."tilled"].can_dig(soil,p),"occupied soil cannot be dug")
    check(core.get_meta(crop):get_string("infotext"):find("4 growth days",1,true),"crop growth status")
    -- An out-of-range call must not change the selected plot.
    pos=sleep_pos
    local other={x=-94,y=8,z=33}
    core.registered_items[P.."hoe"].on_use(ItemStack(P.."hoe"),p,{type="node",under=other,above=vector.add(other,{x=0,y=1,z=0})})
    node(other,W.."grass")
    -- Clearing a healthy crop requires explicit sneak + scythe.
    pos=farm_pos
    local other_crop={x=other.x,y=other.y+1,z=other.z}
    local other_point={type="node",under=other,above=other_crop}
    core.registered_items[P.."hoe"].on_use(ItemStack(P.."hoe"),p,other_point)
    local remaining=core.registered_items[P.."turnip_seed"].on_place(ItemStack(P.."turnip_seed 1"),p,other_point)
    check(remaining:is_empty(),"second seed planted")
    local scythe_point={type="node",under=other_crop,above=vector.add(other_crop,{x=0,y=1,z=0})}
    core.registered_items[P.."scythe"].on_use(ItemStack(P.."scythe"),p,scythe_point)
    node(other_crop,P.."turnip_1")
    sneak=true
    core.registered_items[P.."scythe"].on_use(ItemStack(P.."scythe"),p,scythe_point)
    sneak=false
    node(other_crop,"air")
    check(core.registered_nodes[P.."tilled"].can_dig(other,p),"empty soil can be dug")
    for d=1,4 do
        pos=farm_pos
        core.registered_items[P.."watering_can"].on_use(ItemStack(P.."watering_can"),p,pointed)
        check(core.get_meta(soil):get_int("lc_watered")==L.day(),"daily watering")
        check(core.get_meta(crop):get_string("infotext"):find("Watered today",1,true),"watering status updated")
        pos=sleep_pos
        check(L.sleep(p),"advance day at farmhouse")
        L.update_farm_soil(soil)
    end
    pos=farm_pos
    node(crop,P.."turnip_4")
    check(core.get_meta(crop):get_string("infotext"):find("Ready to harvest",1,true),"harvest status")
    core.registered_nodes[P.."turnip_4"].on_rightclick(crop,core.get_node(crop),p,ItemStack(""))
    node(crop,"air")
    local count,harvested=0,nil
    for _,key in ipairs({"turnip","turnip_silver","turnip_gold"}) do
        for _,stack in ipairs(inv:get_list("main")) do
            if stack:get_name()==P..key then count=count+stack:get_count(); harvested=key end
        end
    end
    check(count==1,"harvest produces exactly one crop")
    check(L.skill_xp(p,"farming")>0,"harvest awards farming XP")
    local guide=core.deserialize(meta:get_string("lc_guide"),true)
    check(guide and guide.till and guide.plant and guide.water and guide.sleep and guide.harvest,"guide tracks actual farming callbacks")
    check(not guide.ship and not guide.payment and not guide.shop,"guide does not award unrelated progress")
    -- Seed a pending shipment through the real economy ledger rules, then
    -- settle it through L.gold after advancing the actual game clock.
    local ledger=core.deserialize(meta:get_string("lc_economy"),true)
    local proceeds=E.prices[harvested].sale
    check(E.ship(ledger,harvested,1,L.day()),"enqueue harvested crop")
    meta:set_string("lc_economy",core.serialize(ledger))
    check(L.gold(p)==450,"shipment is not paid early")
    pos=sleep_pos
    check(L.sleep(p),"advance to shipment due date")
    check(L.gold(p)==450+proceeds,"shipment paid after dawn")
    check(L.gold(p)==450+proceeds,"shipment not paid twice")
    local final=core.deserialize(meta:get_string("lc_economy"),true)
    check(final.pending==0 and final.last_sale==proceeds,"settled shipment ledger")
    local guide_after=core.deserialize(meta:get_string("lc_guide"),true)
    check(guide_after.payment and not guide_after.ship,"payment recorded without pretending the shipping UI was exercised")
    storage:set_string("expected_economy",meta:get_string("lc_economy"))
    storage:set_int("expected_gold",450+proceeds)
    storage:set_int("expected_day",L.day())
    storage:set_int("expected_xp",L.skill_xp(p,"farming"))
    storage:set_string("expected_soil",core.get_node(soil).name)
    storage:set_int("phase",1)
    core.remove_detached_inventory("lifecraft_smoke_inventory")
    core.log("action","LIFECRAFT_SMOKE farm cycle and settlement passed")
end
local probes={}
local function add(pos,name)
    probes[#probes+1]={pos=pos,name=name}
end
add({x=M.spawn.x,y=M.spawn.y-1,z=M.spawn.z},W.."grass")
add(M.spawn,"air")
add({x=M.spawn.x,y=M.spawn.y+1,z=M.spawn.z},"air")
add(soil_pos,reopening and storage:get_string("expected_soil") or W.."grass")
add(crop_pos,"air")
add(ledger_pos,W.."grass")
add({x=-118,y=8,z=36},W.."planks")
add(S.starter_bed,W..S.starter_bed.node)
local farmhouse_probe={x=-124,y=9,z=32}
local farmhouse_roof={x=-118,y=19,z=37}
add(farmhouse_probe,W..S.architecture_at(-124,9,32,"trunk"))
add(farmhouse_roof,W..S.architecture_at(-118,19,37,"roof_red"))
for _,d in ipairs(FR.starter) do
    local expected=d.id=="rug" and P.."wooden_table" or d.id=="wooden_chair" and "air" or P..d.id
    add({x=d.x,y=d.y-1,z=d.z},W.."planks")
    add({x=d.x,y=d.y,z=d.z},reopening and expected or "air")
end
local commercial_probes={}
for _,id in ipairs({"general_store","blacksmith","inn","clinic","carpentry","museum","community_center","home_west","home_east"}) do
    local h=S.plot(id)
    local cx=h.x+math.floor(h.w/2)
    local q={x=cx,y=S.house_floor(h)+4,z=h.z}
    local base=S.house_node(h,q.x,q.y,q.z)
    local target=S.architecture(h,q.x,q.y,q.z,base)
    commercial_probes[#commercial_probes+1]={pos=q,base=base,target=target}
    add(q,W..target)
    local roof={x=cx,y=S.house_floor(h)+5+math.min(cx-h.x,h.x+h.w-1-cx),z=h.z+2}
    local name=S.architecture(h,roof.x,roof.y,roof.z,h.roof)
    commercial_probes[#commercial_probes+1]={pos=roof,base=h.roof,target=name}
    add(roof,W..name)
end
for _,d in ipairs(S.doors) do
    add({x=d.x,y=d.y,z=d.z},W.."door_closed_lower")
    add({x=d.x,y=d.y+1,z=d.z},W.."door_closed_upper")
end
for _,s in pairs(S.stations) do add({x=s.x,y=s.y,z=s.z},W..s.node) end
for _,d in ipairs(S.interiors) do add({x=d.x,y=d.y,z=d.z},W..d.node) end
for _,d in ipairs(S.roof_details) do add(d,W..d.node) end
for _,d in ipairs(lifecraft_world.visual.decor) do
    if d.node=="town_lantern" then add(lifecraft_world.visual.decor_pos(M,d),W..d.node) end
end
add(Mine.entrance,W.."mine_entrance")
for _,level in ipairs({1,5,10,15}) do
    local p=Mine.spawn(level)
    add(p,"air")
    add({x=p.x,y=p.y-1,z=p.z},W.."mine_wall")
    add(Mine.lift(level),W.."mine_lift")
end
local lake={x=-66,y=6,z=126}
add(lake,W.."water")
-- Choose ordinary natural surface probes for legacy-slope conversion.
local slope_probes={}
for _,material in ipairs({"grass","stone"}) do
    local found
    local x1,x2,z1,z2=-45,-8,15,85
    if material=="stone" then x1,x2,z1,z2=145,179,151,183 end
    for z=z1,z2 do
        for x=x1,x2 do
            local h=M.height(x,z)
            local zone=M.zone(x,z)
            if (material=="grass" and zone=="field") or (material=="stone" and zone=="mountain" and h>=19) then
                found={pos={x=x,y=h,z=z},name="slope_"..material.."_3",base=material}
                break
            end
        end
        if found then break end
    end
    assert(found,"No "..material.." cube regression position")
    slope_probes[#slope_probes+1]=found
    add(found.pos,W..found.base)
end
if M.revision>=2 then
    for _,q in ipairs({{x=-60,z=28},{x=24,z=32},{x=70,z=36},{x=6,z=28},{x=9,z=28},{x=12,z=28}}) do
        q.y=M.height(q.x,q.z)
        add(q,W..Surface.surface(M,q.x,q.z))
    end
end
local N=lifecraft_npcs
for _,site in ipairs(lifecraft_world.caches) do
    for _,d in ipairs(site.fixtures) do add(d,W..d.node) end
end
-- Locate two original, empty adjacent farm tiles for the building regression.
local BD=L.building_rules
local debris=dofile(core.get_modpath("lifecraft_world").."/resources.lua")
local build_pos,gate_pos,garden_pos,bench_pos,bath_pos
for z=38,58 do for x=-72,-55 do
    local a,b={x=x,y=9,z=z},{x=x+1,y=9,z=z}
    if not build_pos and BD.site(M,S,a) and BD.site(M,S,b)
        and not debris.at(M,x,z) and not debris.at(M,x+1,z) then build_pos=a; gate_pos=b end
end end
assert(build_pos,"No clear farm construction test area")
local build_floor={x=build_pos.x,y=10,z=build_pos.z}
local function ground(q) return {x=q.x,y=q.y-1,z=q.z} end
add(ground(build_pos),W.."grass")
add(ground(gate_pos),W.."grass")
local build_roof={x=build_floor.x,y=build_floor.y+1,z=build_floor.z}
for z=build_pos.z-2,build_pos.z+2 do for x=build_pos.x-3,build_pos.x+3 do
    local q={x=x,y=9,z=z}
    if not garden_pos and (x~=build_pos.x or z~=build_pos.z) and (x~=gate_pos.x or z~=gate_pos.z)
        and BD.site(M,S,q) and not debris.at(M,x,z) and (x-build_pos.x)^2+(z-(build_pos.z-2))^2<=16 then garden_pos=q end
end end
assert(garden_pos,"No clear garden test area")
for z=build_pos.z-2,build_pos.z+3 do for x=build_pos.x-3,build_pos.x+3 do
    local q={x=x,y=9,z=z}
    local function different(a) return not a or a.x~=x or a.z~=z end
    if different(build_pos) and different(gate_pos) and different(garden_pos) and different(bench_pos)
        and BD.site(M,S,q) and not debris.at(M,x,z)
        and (x-build_pos.x)^2+(z-(build_pos.z-2))^2<=25 then
        if not bench_pos then bench_pos=q elseif not bath_pos then bath_pos=q end
    end
end end
assert(bench_pos and bath_pos,"No clear garden activity test area")
add(ground(bench_pos),W.."grass")
add(ground(bath_pos),W.."grass")
add(bench_pos,reopening and P.."garden_bench" or "air")
add(bath_pos,reopening and P.."garden_birdbath" or "air")
add({x=bath_pos.x,y=bath_pos.y+3,z=bath_pos.z},"air")
add(ground(garden_pos),W.."grass")
add(garden_pos,reopening and P..BD.garden_name("garden_flowerpot",L.season()) or "air")
add(build_pos,reopening and P.."build_wall_wood_finish_sage" or "air")
add(build_floor,reopening and P.."build_floor_finish_light" or "air")
add(gate_pos,reopening and P.."build_gate_open_finish_slate" or "air")
add(build_roof,reopening and P.."build_roof_slope_finish_dark" or "air")
local door_pos
for z=54,58 do for x=-72,-55 do
    local q={x=x,y=9,z=z}
    if not door_pos and BD.site(M,S,q) and not debris.at(M,x,z)
        and vector.distance(q,build_pos)>5 and not M.tree(x,z) then door_pos=q end
end end
assert(door_pos,"No clear custom door test area")
local door_top={x=door_pos.x,y=10,z=door_pos.z}
add(ground(door_pos),W.."grass")
add(door_pos,reopening and P.."build_door_closed_lower" or "air")
add(door_top,reopening and P.."build_door_closed_upper" or "air")
local cabinet_pos={x=-120,y=9,z=34}
local chair_pos={x=-119,y=9,z=34}
local lamp_pos={x=-118,y=9,z=34}
for _,d in ipairs({{pos=cabinet_pos,id="cabinet"},{pos=chair_pos,id="wooden_chair"},{pos=lamp_pos,id="floor_lamp_off"}}) do
    add(ground(d.pos),W.."planks")
    add(d.pos,reopening and P..d.id or "air")
end
local chest_pos,large_chest_pos
for z=44,58 do for x=-90,-75 do
    local q={x=x,y=9,z=z}
    if BD.site(M,S,q) and not debris.at(M,x,z) then
        if not chest_pos then chest_pos=q
        elseif not large_chest_pos and vector.distance(chest_pos,q)<=3 then large_chest_pos=q end
    end
end end
assert(chest_pos and large_chest_pos,"No outdoor storage test area")
for _,d in ipairs({{pos=chest_pos,id="storage_chest"},{pos=large_chest_pos,id="storage_chest_large"}}) do
    add(ground(d.pos),W.."grass")
    add(d.pos,reopening and P..d.id or "air")
end
local workbench_pos
for z=44,58 do for x=-90,-75 do
    local q={x=x,y=9,z=z}
    if not workbench_pos and BD.site(M,S,q) and not debris.at(M,x,z)
        and vector.distance(q,chest_pos)>0 and vector.distance(q,large_chest_pos)>0
        and vector.distance(q,chest_pos)<=4 then workbench_pos=q end
end end
assert(workbench_pos,"No workbench test area")
add(ground(workbench_pos),W.."grass")
add(workbench_pos,reopening and P.."workbench" or "air")
local wildlife_sites={}
for _,s in ipairs(L.wildlife.sites) do
    if not wildlife_sites[s.kind] then
        wildlife_sites[s.kind]=s
        local cover=lifecraft_world.vegetation.at(s.pos.x,s.pos.z)
        add(s.pos,cover and W..lifecraft_world.vegetation.rules.name(cover,1) or "air")
        add({x=s.pos.x,y=s.pos.y-1,z=s.pos.z},W..(lifecraft_world.slope_at(s.pos.x,s.pos.z,s.pos.y-1) or "grass"))
        add({x=s.pos.x,y=s.pos.y+1,z=s.pos.z},"air")
    end
end
local cover_sites={}
local vegetation=lifecraft_world.vegetation
for z=M.min,M.max do for x=M.min,M.max do
    local kind=vegetation.at(x,z)
    if kind and not cover_sites[kind] then
        local pos={x=x,y=M.height(x,z)+1,z=z}
        cover_sites[kind]=pos
        add(pos,W..vegetation.rules.name(kind,1))
    end
end end
local landmarks=lifecraft_world.landmarks
local ruin,grotto=landmarks[1],landmarks[2]
add(ruin.entrance,"air")
add(ruin.pos,W.."exploration_cache")
add(ruin.cells[1],W..ruin.cells[1].node)
add(grotto.approach,"air")
for i=1,#grotto.walk,3 do
    local q=grotto.walk[i]
    add(q,"air")
    add({x=q.x,y=q.y-1,z=q.z},W.."cave_floor")
    add({x=q.x,y=q.y+2,z=q.z},"air")
end
add(grotto.chamber,"air")
add(grotto.pos,W.."exploration_cache")
add({x=grotto.chamber.x,y=grotto.floor_y+4,z=grotto.chamber.z},W.."stone")
add({x=grotto.entrance.x-3,y=grotto.floor_y+2,z=grotto.entrance.z+11},W.."cave_crystal")
for _,slot in ipairs(N.festival_rules.slots) do add(slot,"air") end
for _,id in ipairs(N.rules.order) do
    local v=N.rules.villagers[id]
    add(v.home,"air")
    add(v.work,"air")
    add(v.leisure,"air")
    add(N.rules.places[id].alternate,"air")
    add(N.rules.festival_spots[id],"air")
end
local index=1
local function finish()
    for _,d in ipairs(slope_probes) do
        local p=d.pos
        core.load_area(p,p)
        node(p,W..d.base)
        local def=core.registered_nodes[W..d.name]
        check(def.drawtype=="normal" and def.walkable and def.groups.lc_natural_slope==1,"legacy slope now full cube")
        check(def.collision_box.type=="regular","legacy slope full collision")
        core.swap_node(p,{name=W..d.name})
        check(lifecraft_world.restore_block_terrain(p),"restore old slope ID")
        node(p,W..d.base)
        check(not lifecraft_world.restore_block_terrain(p),"cube conversion idempotent")
    end
    core.log("action","LIFECRAFT_SMOKE full-block terrain and legacy conversion passed")
    for _,id in ipairs(N.rules.order) do
        local v=N.rules.villagers[id]
        core.load_area(v.home,v.home)
        core.load_area(v.work,v.work)
        local route=N.plan_route(v.home,v.work)
        check(route and #route>1,"villager route "..id)
        check(vector.equals(route[1],v.home) and vector.equals(route[#route],v.work),"villager route endpoints "..id)
        local obj=core.add_entity(v.home,"lifecraft_npcs:villager",id)
        check(obj and obj:get_pos() and N.active[id]==obj,"villager spawned "..id)
        local e=obj:get_luaentity()
        check(e and e.id==id,"villager identity "..id)
        local props=obj:get_properties()
        check(props.mesh=="lc_"..id..".b3d","animated villager mesh "..id)
        check(type(props.textures[1])=="string" and props.textures[1]:sub(1,5)=="[png:","villager outfit texture "..id)
        check(math.abs(props.collisionbox[1]+.29)<.001,"villager collision preserved "..id)
        local frames=obj:get_animation()
        check(frames and frames.x==1 and frames.y==20,"initial idle animation "..id)
        obj:remove()
    end
    local d=S.doors[2]
    local lower={x=d.x,y=d.y,z=d.z}
    local upper={x=d.x,y=d.y+1,z=d.z}
    core.load_area(lower,upper)
    check(lifecraft_world.door_can_pass(lower),"closed door remains plannable")
    check(lifecraft_world.open_door_for_npc(lower),"NPC door open")
    node(lower,W.."door_opening_lower"); node(upper,W.."door_opening_upper")
    core.registered_nodes[W.."door_opening_lower"].on_timer(lower)
    node(lower,W.."door_open_lower"); node(upper,W.."door_open_upper")
    check(not core.registered_nodes[W.."door_open_lower"].walkable,"opened door passable")
    core.registered_nodes[W.."door_open_lower"].on_timer(lower)
    node(lower,W.."door_closing_lower"); node(upper,W.."door_closing_upper")
    core.registered_nodes[W.."door_closing_lower"].on_timer(lower)
    node(lower,W.."door_closed_lower"); node(upper,W.."door_closed_upper")
    check(core.registered_nodes[W.."door_closed_lower"].walkable,"closed door collision")
    core.log("action","LIFECRAFT_SMOKE town route and entity checks passed")
    local F=N.festival_rules
    for _,slot in ipairs(F.slots) do
        core.load_area({x=slot.x,y=slot.y-1,z=slot.z},{x=slot.x,y=slot.y+1,z=slot.z})
        node(slot,"air")
        for _,event in ipairs(N.rules.calendar.events) do
            local day=(event.season-1)*28+event.day
            check(N.sync_festival_fixture(slot,day,700),"place seasonal fixture")
            node(slot,F.fixture_name(event,slot))
            check(not N.sync_festival_fixture(slot,day,700),"do not replace same fixture")
            check(N.sync_festival_fixture(slot,day,1080),"remove closed festival fixture")
            node(slot,"air")
        end
        core.set_node(slot,{name=W.."planks"})
        check(not N.sync_festival_fixture(slot,13,700),"do not replace occupied festival space")
        node(slot,W.."planks")
        core.remove_node(slot)
    end
    core.log("action","LIFECRAFT_SMOKE seasonal festival fixtures and cleanup passed")
    -- Verify migration against actual loaded nodes, including preservation of an
    -- existing occupied space. Restore the fixture for the restart checks.
    local fixture=S.interiors[1]
    local fp={x=fixture.x,y=fixture.y,z=fixture.z}
    core.load_area({x=fp.x,y=fp.y-1,z=fp.z},{x=fp.x,y=fp.y+1,z=fp.z})
    node(fp,W..fixture.node)
    core.set_node(fp,{name=W.."planks"})
    check(not lifecraft_world.install_interior(fp),"occupied interior must not be overwritten")
    node(fp,W.."planks")
    core.remove_node(fp)
    check(lifecraft_world.install_interior(fp),"restore missing interior on free floor")
    node(fp,W..fixture.node)
    check(not lifecraft_world.install_interior(fp),"existing furniture not replaced")
    for _,id in ipairs({"bram","ada","rowan"}) do
        local def=core.registered_nodes[W..S.workstations[id].node]
        check(def and type(def.on_rightclick)=="function","professional service fixture "..id)
    end
    core.log("action","LIFECRAFT_SMOKE professional interiors and safe migration passed")
    -- Explicit schedule transitions on real nodes. No mocked engine light.
    local fixtures={{pos={x=66,y=town_floor+1,z=58},name="town_lantern"},{pos={x=37,y=town_floor+1,z=81},name="residence_lamp"}}
    for _,d in ipairs(fixtures) do
        -- All probes may have taken longer than the mapblock eviction period.
        core.load_area(d.pos,d.pos)
        node(d.pos,W..d.name)
        lifecraft_world.refresh_light(d.pos,720)
        check(core.get_node(d.pos).name==W..d.name.."_off","lamp off at noon")
        check(core.registered_nodes[W..d.name.."_off"].light_source==0,"unlit lamp emits no light")
        check(lifecraft_world.refresh_light(d.pos,1200),"switch lamp at night")
        check(core.get_node(d.pos).name==W..d.name,"lamp on at night")
        check(core.registered_nodes[W..d.name].light_source>0,"lit lamp emits light")
        check(not lifecraft_world.refresh_light(d.pos,1200),"no redundant light swap")
        lifecraft_world.refresh_light(d.pos,L.minute())
    end
    core.log("action","LIFECRAFT_SMOKE residential furnishings and scheduled lighting passed")
    -- Test a real cache against a separate test ledger and detached inventory.
    local site=lifecraft_world.caches[1]
    local cp=site.pos
    core.load_area(cp,cp)
    node(cp,W.."exploration_cache")
    local meta=core.get_meta(cp)
    local inv=core.create_detached_inventory("lifecraft_cache_test",{})
    inv:set_size("main",1)
    local p={}
    local pos={x=cp.x+20,y=cp.y,z=cp.z}
    function p:is_player() return true end
    function p:get_player_name() return "lifecraft_cache_test" end
    function p:get_pos() return pos end
    function p:get_inventory() return inv end
    function p:get_meta() return meta end
    if not reopening then
        check(L.claim_cache(p,cp):find("closer",1,true),"reject remote cache")
        check(meta:get_string("lc_exploration")=="","remote claim does not discover")
        pos={x=cp.x,y=cp.y,z=cp.z-1}
        inv:set_stack("main",1,ItemStack(P.."stone 99"))
        check(L.claim_cache(p,cp):find("Free inventory space",1,true),"full cache inventory")
        check(inv:get_stack("main",1):get_count()==99,"full inventory unchanged")
        check(L.gold(p)==E.starting_gold,"no payout on full inventory")
        inv:set_size("main",8)
        check(L.claim_cache(p,cp):find("recovered",1,true),"recover cache with room")
        check(L.gold(p)==E.starting_gold+site.gold,"cache gold")
        for key,count in pairs(site.loot) do check(inv:contains_item("main",P..key.." "..count),"cache loot "..key) end
        check(L.skill_xp(p,"foraging")==20,"cache XP")
    else
        pos={x=cp.x,y=cp.y,z=cp.z-1}
        check(L.gold(p)==E.starting_gold+site.gold,"cache gold survived restart")
        check(L.skill_xp(p,"foraging")==20,"cache XP survived restart")
    end
    check(L.claim_cache(p,cp):find("already",1,true),"cache cannot be claimed again")
    check(L.gold(p)==E.starting_gold+site.gold,"no duplicate cache payout")
    core.remove_detached_inventory("lifecraft_cache_test")
    local marker=site.fixtures[2]
    core.load_area({x=marker.x,y=marker.y-1,z=marker.z},{x=marker.x,y=marker.y+1,z=marker.z})
    node(marker,W..marker.node)
    core.set_node(marker,{name=W.."planks"})
    check(not lifecraft_world.install_cache_fixture(marker),"cache migration respects occupied space")
    node(marker,W.."planks")
    core.remove_node(marker)
    check(lifecraft_world.install_cache_fixture(marker),"cache migration restores empty marker")
    node(marker,W..marker.node)
    core.log("action","LIFECRAFT_SMOKE exploration caches, loot and persistence passed")
    -- The grotto is a physical passage, not a teleport destination. Check
    -- all walkable centerline cells, including the return route uphill.
    for _,q in ipairs(grotto.walk) do
        core.load_area({x=q.x,y=q.y-1,z=q.z},{x=q.x,y=q.y+2,z=q.z})
        node(q,"air")
        node({x=q.x,y=q.y-1,z=q.z},W.."cave_floor")
        node({x=q.x,y=q.y+1,z=q.z},"air")
    end
    local cavern_inventory=core.create_detached_inventory("lifecraft_grotto_test",{})
    cavern_inventory:set_size("main",8)
    core.load_area(grotto.pos,grotto.pos)
    node(grotto.pos,W.."exploration_cache")
    local cm=core.get_meta(grotto.pos)
    local explorer={}
    function explorer:is_player() return true end
    function explorer:get_player_name() return "lifecraft_grotto_test" end
    function explorer:get_pos() return grotto.walk[#grotto.walk] end
    function explorer:get_inventory() return cavern_inventory end
    function explorer:get_meta() return cm end
    if not reopening then
        check(L.claim_cache(explorer,grotto.pos):find("recovered",1,true),"grotto treasure recovered")
        check(cavern_inventory:contains_item("main",P.."amethyst"),"grotto gem received")
        local museum=core.deserialize(cm:get_string("lc_museum"),true)
        check(museum and museum.found.amethyst,"grotto gem registered in museum")
    end
    check(L.claim_cache(explorer,grotto.pos):find("already",1,true),"grotto claim persistent")
    check(L.gold(explorer)==E.starting_gold+grotto.gold,"single grotto payout")
    core.remove_detached_inventory("lifecraft_grotto_test")
    core.log("action","LIFECRAFT_SMOKE ruins and walkable grotto passed")
    -- Real engine entities; no claim of client animation playback.
    core.load_area(grotto.pos,grotto.pos)
    local wm=core.get_meta(grotto.pos)
    local observer={}
    function observer:get_player_name() return "lifecraft_wildlife_test" end
    function observer:get_meta() return wm end
    for _,kind in ipairs(L.wildlife.rules.order) do
        local s=wildlife_sites[kind]
        check(s~=nil,"habitat exists "..kind)
        core.load_area({x=s.pos.x,y=s.pos.y-1,z=s.pos.z},{x=s.pos.x,y=s.pos.y+1,z=s.pos.z})
        check(L.wildlife.clear(kind,s.pos),"wildlife habitat has safe ground "..kind)
        local obj=core.add_entity(s.pos,P.."wild_"..kind,s.id)
        check(obj and obj:get_pos() and L.wildlife.active[s.id]==obj,"spawn wildlife "..kind)
        local ent=obj:get_luaentity()
        check(ent and ent.kind==kind,"wildlife identity "..kind)
        check(obj:get_properties().mesh=="lc_"..kind..".b3d","wildlife animated mesh "..kind)
        local frame=obj:get_animation()
        check(frame and frame.x==1 and frame.y==20,"wildlife idle frames "..kind)
        local duplicate=core.add_entity(s.pos,P.."wild_"..kind,s.id)
        check(L.wildlife.active[s.id]==obj,"prevent duplicate wildlife")
        if duplicate and duplicate:get_pos() and duplicate~=obj then duplicate:remove() end
        obj:remove()
        local zone=M.zone(s.pos.x,s.pos.z)
        if not reopening then check(L.record_wildlife(observer,kind,L.day(),zone),"record first sighting "..kind) end
        check(not L.record_wildlife(observer,kind,L.day(),zone),"persistent sighting remains unique "..kind)
    end
    core.log("action","LIFECRAFT_SMOKE wildlife entities and journal passed")
    for _,kind in ipairs(vegetation.rules.kinds) do
        local pos=cover_sites[kind]
        check(pos~=nil,"generated vegetation site "..kind)
        core.load_area(pos,pos)
        node(pos,W..vegetation.rules.name(kind,1))
        local expected_rotation=vegetation.rules.rotation(M,pos.x,pos.z)
        check(core.get_node(pos).param2==expected_rotation,"generated cover orientation "..kind)
        local n=core.get_node(pos)
        core.swap_node(pos,{name=n.name,param2=(expected_rotation+1)%4})
        check(lifecraft_world.upgrade_cover_rotation(pos),"migrate original plant orientation")
        check(not lifecraft_world.upgrade_cover_rotation(pos),"stable plant orientation")
        for season=1,4 do
            local name=W..vegetation.rules.name(kind,season)
            lifecraft_world.refresh_vegetation(pos,season)
            check(core.get_node(pos).name==name,"seasonal cover transition "..kind)
            local def=core.registered_nodes[name]
            check(def and not def.walkable and def.buildable_to and def.drop=="","non-blocking decorative cover")
            check(def.drawtype=="mesh" and def.paramtype2=="facedir","sculpted plant and orientation")
            check(core.get_node(pos).param2==expected_rotation,"season preserves plant orientation")
            check(not lifecraft_world.refresh_vegetation(pos,season),"skip unchanged cover")
        end
        lifecraft_world.refresh_vegetation(pos,L.season())
    end
    -- The new vegetation must not prevent an animal from crossing a safe cell.
    local rabbit=wildlife_sites.rabbit
    local q=rabbit.pos
    core.load_area({x=q.x,y=q.y-1,z=q.z},{x=q.x,y=q.y+1,z=q.z})
    local old=core.get_node(q)
    core.swap_node(q,{name=W.."cover_grass_tuft_1"})
    check(L.wildlife.clear("rabbit",q),"rabbit crosses decorative grass")
    core.swap_node(q,{name=W.."planks"})
    check(not L.wildlife.clear("rabbit",q),"rabbit rejects solid obstacle")
    core.swap_node(q,old)
    core.log("action","LIFECRAFT_SMOKE vegetation and wildlife traversal passed")
    -- Real inventory stacks, placement callbacks and persisted node metadata.
    core.load_area(ground(build_pos),{x=gate_pos.x,y=build_floor.y+1,z=gate_pos.z})
    local bi=core.create_detached_inventory("lifecraft_build_test",{})
    bi:set_size("main",8)
    local player_pos={x=build_pos.x,y=9,z=build_pos.z-2}
    local builder={}
    local builder_name="lifecraft_builder_test"
    function builder:is_player() return true end
    function builder:get_player_name() return builder_name end
    function builder:get_pos() return player_pos end
    function builder:get_inventory() return bi end
    function builder:get_meta() return core.get_meta(ground(build_pos)) end
    function builder:get_look_dir() return {x=0,y=0,z=1} end
    local function point(a,b) return {type="node",under=a,above=b} end
    if not reopening then
        bi:set_stack("main",1,ItemStack(P.."wood 3"))
        check(L.craft_recipe(builder,"build_wall_wood"):find("Crafted",1,true),"craft building wall")
        check(bi:contains_item("main",P.."build_wall_wood 4") and not bi:contains_item("main",P.."wood"),"wall crafting material cost")
        check(L.craft_recipe(builder,"build_gate")=="Missing materials.","construction recipe rejects missing materials")
        check(L.craft_recipe(builder,"build_wall_stone")=="Recipe locked.","construction recipe skill gate")
        local wall=ItemStack(P.."build_wall_wood 4")
        local def=core.registered_nodes[P.."build_wall_wood"]
        player_pos={x=build_pos.x+30,y=9,z=build_pos.z}
        local ok,reason=L.check_build_placement(wall,builder,point(ground(build_pos),build_pos))
        check(not ok and reason=="Out of reach.","remote placement preview")
        wall=def.on_place(wall,builder,point(ground(build_pos),build_pos))
        check(wall:get_count()==4,"reject remote placement")
        player_pos={x=build_pos.x,y=9,z=build_pos.z-2}
        local target=point(ground(build_pos),build_pos)
        local ok,reason=L.check_build_placement(wall,builder,target)
        check(ok and reason=="Ready to place.","valid placement preview")
        check(wall:get_count()==4 and core.get_node(build_pos).name=="air","preview is read-only")
        builder:get_meta():set_string("lc_build_rotation","3")
        check(L.build_rotation(builder)==3,"locked orientation")
        wall=def.on_place(wall,builder,target)
        check(core.get_node(build_pos).param2==3,"placement uses selected orientation")
        check(wall:get_count()==3,"place one timber wall")
        node(build_pos,P.."build_wall_wood")
        check(core.get_meta(build_pos):get_string("owner")==builder_name,"construction owner")
        local kit=ItemStack(P.."finish_kit 8")
        local function finish_at(q,color)
            builder:get_meta():set_string("lc_build_finish",color)
            kit=L.finish_building(kit,builder,q)
        end
        builder_name="lifecraft_build_stranger"
        finish_at(build_pos,"sage")
        check(kit:get_count()==8,"foreign wall cannot be painted")
        builder_name="lifecraft_builder_test"
        finish_at(build_pos,"sage")
        check(kit:get_count()==7,"one kit spent for finish")
        node(build_pos,P.."build_wall_wood_finish_sage")
        check(core.get_node(build_pos).param2==3 and core.get_meta(build_pos):get_string("owner")==builder_name,"paint preserves rotation and owner")
        finish_at(build_pos,"sage")
        check(kit:get_count()==7,"same finish costs nothing")
        finish_at(build_pos,"natural")
        node(build_pos,P.."build_wall_wood")
        check(kit:get_count()==6,"restore natural finish")
        finish_at(build_pos,"sage")
        check(kit:get_count()==5,"reapply finish")
        local ok,reason=L.check_build_placement(wall,builder,target)
        check(not ok and reason=="Target is occupied.","stale valid preview rechecked")
        wall=def.on_place(wall,builder,target)
        check(wall:get_count()==3,"occupied target does not consume item")
        local floor=ItemStack(P.."build_floor 2")
        builder_name="lifecraft_build_stranger"
        floor=core.registered_nodes[P.."build_floor"].on_place(floor,builder,point(build_pos,build_floor))
        check(floor:get_count()==2,"cannot build on another owner's wall")
        builder_name="lifecraft_builder_test"
        floor=core.registered_nodes[P.."build_floor"].on_place(floor,builder,point(build_pos,build_floor))
        check(floor:get_count()==1,"attach floor above wall")
        node(build_floor,P.."build_floor")
        finish_at(build_floor,"light")
        node(build_floor,P.."build_floor_finish_light")
        check(kit:get_count()==4,"paint floor")
        local furnished={x=build_floor.x,y=build_floor.y+1,z=build_floor.z}
        check(L.can_furnish_custom(builder,furnished),"painted floor supports furniture")
        local roof=core.registered_nodes[P.."build_roof_slope"].on_place(ItemStack(P.."build_roof_slope 2"),builder,point(build_floor,build_roof))
        check(roof:get_count()==1,"sloped roof attaches to painted floor")
        finish_at(build_roof,"dark")
        node(build_roof,P.."build_roof_slope_finish_dark")
        check(kit:get_count()==3,"paint sloping roof")
        local gate=core.registered_nodes[P.."build_gate"].on_place(ItemStack(P.."build_gate 1"),builder,point(ground(gate_pos),gate_pos))
        check(gate:is_empty(),"place gate")
        node(gate_pos,P.."build_gate")
        finish_at(gate_pos,"slate")
        node(gate_pos,P.."build_gate_finish_slate")
        check(kit:get_count()==2,"paint gate")
        local param2=core.get_node(gate_pos).param2
        check(param2==3,"gate uses locked orientation")
        builder_name="lifecraft_build_stranger"
        check(not L.toggle_build_gate(gate_pos,builder),"gate owner restriction")
        builder_name="lifecraft_builder_test"
        check(L.toggle_build_gate(gate_pos,builder),"open gate")
        node(gate_pos,P.."build_gate_open_finish_slate")
        check(L.toggle_build_gate(gate_pos,builder),"close empty gate")
        node(gate_pos,P.."build_gate_finish_slate")
        check(L.toggle_build_gate(gate_pos,builder),"reopen gate")
        check(core.get_node(gate_pos).param2==param2,"gate orientation preserved")
    end
    -- Exercise both halves, occupied headroom, access, transitions and one-item recovery.
    core.load_area(ground(door_pos),door_top)
    player_pos={x=door_pos.x,y=9,z=door_pos.z-2}
    local target=point(ground(door_pos),door_pos)
    if not reopening then
        local door=ItemStack(P.."build_door")
        core.set_node(door_top,{name=P.."build_wall_wood"})
        check(not L.check_build_placement(door,builder,target),"door rejects blocked headroom")
        door=core.registered_items[P.."build_door"].on_place(door,builder,target)
        check(door:get_count()==1,"blocked door costs nothing")
        node(door_pos,"air")
        core.remove_node(door_top)
        check(L.check_build_placement(door,builder,target),"valid two-cell door preview")
        door=core.registered_items[P.."build_door"].on_place(door,builder,target)
        check(door:is_empty(),"one item places paired door")
        node(door_pos,P.."build_door_closed_lower"); node(door_top,P.."build_door_closed_upper")
        builder_name="lifecraft_build_stranger"
        check(not L.toggle_custom_door(door_top,builder),"foreign door cannot be opened")
        check(not L.remove_custom_door(door_top,builder),"foreign door cannot be dismantled")
        builder_name="lifecraft_builder_test"
        check(L.toggle_custom_door(door_top,builder),"owner opens upper half")
        core.registered_nodes[P.."build_door_opening_lower"].on_timer(door_pos)
        node(door_pos,P.."build_door_open_lower"); node(door_top,P.."build_door_open_upper")
        check(L.toggle_custom_door(door_pos,builder),"owner closes lower half")
        core.registered_nodes[P.."build_door_closing_lower"].on_timer(door_pos)
        node(door_pos,P.."build_door_closed_lower"); node(door_top,P.."build_door_closed_upper")
        check(L.remove_custom_door(door_top,builder),"remove door from upper half")
        node(door_pos,"air"); node(door_top,"air")
        check(bi:contains_item("main",P.."build_door"),"recover door item")
        check(not L.remove_custom_door(door_pos,builder),"no duplicate recovery")
        local recovered=bi:remove_item("main",P.."build_door")
        check(recovered:get_count()==1 and not bi:contains_item("main",P.."build_door"),"exactly one item recovered")
        recovered=core.registered_items[P.."build_door"].on_place(recovered,builder,target)
        check(recovered:is_empty(),"replace recovered door")
    end
    node(door_pos,P.."build_door_closed_lower"); node(door_top,P.."build_door_closed_upper")
    check(core.get_node(door_pos).param2==3 and core.get_node(door_top).param2==3,"door rotation preserved")
    check(core.get_meta(door_pos):get_string("owner")==builder_name and core.get_meta(door_top):get_string("owner")==builder_name,"both door owners persisted")
    player_pos={x=build_pos.x,y=9,z=build_pos.z-2}
    node(build_pos,P.."build_wall_wood_finish_sage")
    node(build_floor,P.."build_floor_finish_light")
    node(gate_pos,P.."build_gate_open_finish_slate")
    node(build_roof,P.."build_roof_slope_finish_dark")
    check(core.get_node(build_roof).param2==3 and core.get_meta(build_roof):get_string("owner")==builder_name,"roof finish and orientation persisted")
    check(core.get_node(build_pos).param2==3 and core.get_node(gate_pos).param2==3,"selected orientation persists")
    check(builder:get_meta():get_string("lc_build_rotation")=="3","rotation preference persists")
    check(core.registered_nodes[P.."build_wall_wood"].node_placement_prediction=="","disable premature placement prediction")
    local preview_def=core.registered_entities[P.."build_preview_marker"]
    check(preview_def and not preview_def.initial_properties.physical and not preview_def.initial_properties.pointable
        and not preview_def.initial_properties.static_save,"preview does not collide, intercept clicks or persist")
    check(core.get_meta(build_pos):get_string("owner")==builder_name,"wall ownership persisted")
    check(core.get_meta(build_floor):get_string("owner")==builder_name,"floor ownership persisted")
    check(core.get_meta(gate_pos):get_string("owner")==builder_name,"gate ownership persisted")
    local furnish={x=build_floor.x,y=build_floor.y+1,z=build_floor.z}
    check(L.can_furnish_custom(builder,furnish),"owner can furnish custom floor")
    check(core.registered_nodes[P.."build_wall_wood"].can_dig(build_pos,builder),"owner can dismantle wall")
    builder_name="lifecraft_build_stranger"
    check(not L.can_furnish_custom(builder,furnish),"foreign floor furniture restricted")
    check(not core.registered_nodes[P.."build_wall_wood"].can_dig(build_pos,builder),"foreign wall protected")
    check(core.registered_nodes[P.."build_gate_open_finish_slate"].drop==P.."build_gate","painted open gate recovers base item")
    check(core.registered_nodes[P.."build_wall_wood_finish_sage"].drop==P.."build_wall_wood","painted wall recovers base item")
    for _,id in ipairs({"build_roof_slope","build_roof_ridge"}) do
        local def=core.registered_nodes[P..id]
        check(def and def.drawtype=="mesh" and type(def.mesh)=="string" and #def.collision_box.fixed==8,"roof mesh and bounded collision "..id)
    end
    check(builder:get_meta():get_string("lc_build_finish")=="slate","finish preference persisted")
    -- Place a plant using the existing building validator, then exercise all
    -- seasonal variants without changing metadata, orientation or inventory.
    core.load_area(ground(garden_pos),garden_pos)
    builder_name="lifecraft_builder_test"
    local pot=P.."garden_flowerpot"
    local planted=P..BD.garden_name("garden_flowerpot",L.season())
    if not reopening then
        local stack=ItemStack(pot.." 2")
        local ok,reason=L.check_build_placement(stack,builder,point(build_pos,build_roof))
        check(not ok,"garden placement rejects invalid anchor")
        bi:set_list("main",{})
        bi:set_size("main",8)
        bi:set_stack("main",1,ItemStack(P.."stone 3"))
        bi:set_stack("main",2,ItemStack(P.."fiber 2"))
        bi:set_stack("main",3,ItemStack(P.."herb"))
        check(L.craft_recipe(builder,"garden_flowerpot"):find("Crafted",1,true),"craft flower pot")
        check(bi:contains_item("main",pot) and not bi:contains_item("main",P.."stone"),"flower pot material cost")
        local valid=L.check_build_placement(stack,builder,point(ground(garden_pos),garden_pos))
        check(valid,"garden preview accepts natural grass")
        stack=core.registered_nodes[pot].on_place(stack,builder,point(ground(garden_pos),garden_pos))
        check(stack:get_count()==1,"place garden pot")
        node(garden_pos,planted)
        local meta=core.get_meta(garden_pos)
        meta:set_string("garden_test","preserve")
        for season=1,4 do
            local target=P..BD.garden_name("garden_flowerpot",season)
            L.refresh_garden(garden_pos,season)
            node(garden_pos,target)
            check(core.get_node(garden_pos).param2==3 and meta:get_string("owner")==builder_name
                and meta:get_string("garden_test")=="preserve","garden metadata and orientation preserved")
            check(not L.refresh_garden(garden_pos,season),"unchanged garden season is a no-op")
            check(core.registered_nodes[target].drop==pot,"seasonal plant returns base item")
        end
        L.refresh_garden(garden_pos,L.season())
        local kit=ItemStack(P.."finish_kit 1")
        kit=L.finish_building(kit,builder,garden_pos)
        check(kit:get_count()==1,"garden does not consume finishing kits")
    end
    node(garden_pos,planted)
    check(core.get_meta(garden_pos):get_string("owner")==builder_name and
        core.get_meta(garden_pos):get_string("garden_test")=="preserve","garden ownership and data survived")
    local def=core.registered_nodes[planted]
    check(def.can_dig(garden_pos,builder),"garden owner may dismantle")
    builder_name="lifecraft_build_stranger"
    check(not def.can_dig(garden_pos,builder),"foreign garden protected")
    for _,id in ipairs(BD.garden_order) do
        local d=core.registered_nodes[P..id]
        check(d and d.drawtype=="mesh" and d.mesh=="lc_"..id..".obj" and d.drop==P..id,"garden model and drop "..id)
    end
    builder_name="lifecraft_builder_test"
    core.load_area(ground(bench_pos),{x=bench_pos.x,y=bench_pos.y+3,z=bench_pos.z})
    core.load_area(ground(bath_pos),{x=bath_pos.x,y=bath_pos.y+3,z=bath_pos.z})
    local gr=L.garden_activity.rules
    if not reopening then
        for _,row in ipairs({{pos=bench_pos,id="garden_bench"},{pos=bath_pos,id="garden_birdbath"}}) do
            local stack=ItemStack(P..row.id)
            stack=core.registered_nodes[P..row.id].on_place(stack,builder,point(ground(row.pos),row.pos))
            check(stack:is_empty(),"place interactive garden object "..row.id)
        end
        local meta=builder:get_meta()
        meta:set_int("lc_energy",200)
        meta:set_int("lc_bench_day",0)
        local gained,left=L.garden_recovery(builder,L.day())
        check(gained==3 and left==27,"bench recovery first tick")
        for i=1,15 do L.garden_recovery(builder,L.day()) end
        check(L.energy(builder)==230 and meta:get_int("lc_bench_energy")==30,"daily shared recovery cap")
        check(L.garden_recovery(builder,L.day())==0,"no more recovery after cap")
        local oldday=L.day()-1
        meta:set_int("lc_bench_day",oldday)
        check(L.garden_recovery(builder,L.day())==3,"new day resets rest allowance")
        meta:set_int("lc_bench_energy",30)
    else
        check(builder:get_meta():get_int("lc_bench_energy")==30,"rest ledger survived restart")
        check(builder:get_meta():get_int("lc_energy")==233,"rested energy survived restart")
    end
    node(bench_pos,P.."garden_bench")
    node(bath_pos,P.."garden_birdbath")
    check(type(core.registered_nodes[P.."garden_bench"].on_rightclick)=="function","bench interaction registered")
    check(not L.garden_bench_busy(bench_pos),"seat occupancy is not persisted")
    local pose=L.player_visual_rules
    check(pose.attachment(P.."garden_seat")=="sit" and pose.frames.sit.x==101 and pose.frames.sit.y==120,
        "dedicated bench animation range")
    check(pose.carry(P.."turnip_gold",L.rules.crops) and not pose.carry(P.."hoe",L.rules.crops),
        "carry harvest and not tools")
    check(pose.state({up=true},{x=1,z=0},false,true)=="walk_carry","carry movement state")
    check(not L.play_tool_action(builder,"axe"),"fake disconnected player does not start visual action")
    check(not L.sleep_transition(builder),"fake disconnected player does not create fade")
    local visual=core.registered_entities[P.."held_tool_visual"]
    check(visual and not visual.initial_properties.physical and not visual.initial_properties.pointable
        and not visual.initial_properties.static_save,"held visuals are cosmetic and nonpersistent")
    check(not L.garden_bird_spawn(bath_pos,720,"rain"),"no rain bird")
    check(not L.garden_bird_spawn(bath_pos,1200,"sun"),"no night bird")
    check(not L.garden_bird_spawn(bench_pos,720,"sun"),"no bird on bench")
    local bird=L.garden_bird_spawn(bath_pos,720,"sun")
    check(bird and bird:get_pos(),"garden bird spawned on bath")
    local ent=bird:get_luaentity()
    check(ent and ent.phase=="perch" and bird:get_properties().mesh=="lc_garden_bird_perch.obj","bird perch state")
    check(not L.garden_bird_spawn(bath_pos,720,"sun"),"only one bird per bath")
    bird:remove()
    -- Original decorative furniture is upgraded in place; no network player is
    -- fabricated for attachment or formspec tests.
    core.load_area(ground(cabinet_pos),{x=lamp_pos.x,y=10,z=lamp_pos.z})
    player_pos={x=-119,y=9,z=36}
    if not reopening then
        for _,d in ipairs({{pos=cabinet_pos,id="cabinet"},{pos=chair_pos,id="wooden_chair"},{pos=lamp_pos,id="floor_lamp"}}) do
            core.set_node(d.pos,{name=P..d.id,param2=3})
            core.get_meta(d.pos):set_string("owner",builder_name)
        end
        -- Simulate a cabinet created by an older version with no inventory.
        core.get_meta(cabinet_pos):get_inventory():set_size("storage",0)
    end
    local ci=assert(L.cabinet_inventory(cabinet_pos,builder))
    local cd=core.registered_nodes[P.."cabinet"]
    check(ci:get_size("storage")==24,"cabinet initializes 24 slots")
    if not reopening then
        local stack=ItemStack(P.."wood 13")
        check(cd.allow_metadata_inventory_put(cabinet_pos,"storage",1,stack,builder)==13,"owner cabinet deposit allowed")
        check(cd.can_dig(cabinet_pos,builder),"empty cabinet may be dismantled")
        ci:set_stack("storage",1,stack)
        check(not cd.can_dig(cabinet_pos,builder),"nonempty cabinet cannot be dismantled")
        check(L.toggle_floor_lamp(lamp_pos,builder),"switch owned lamp off")
        node(lamp_pos,P.."floor_lamp_off")
        check(L.toggle_floor_lamp(lamp_pos,builder),"switch owned lamp on")
        node(lamp_pos,P.."floor_lamp")
        check(L.toggle_floor_lamp(lamp_pos,builder),"persist lamp off")
    end
    check(ci:get_stack("storage",1):get_name()==P.."wood" and ci:get_stack("storage",1):get_count()==13,"cabinet contents persisted")
    check(cd.allow_metadata_inventory_take(cabinet_pos,"storage",1,ci:get_stack("storage",1),builder)==13,"owner cabinet withdrawal allowed")
    check(not cd.can_dig(cabinet_pos,builder),"filled cabinet protected")
    check(core.get_node(lamp_pos).param2==3 and core.get_meta(lamp_pos):get_string("owner")==builder_name,"lamp orientation and owner persisted")
    node(lamp_pos,P.."floor_lamp_off")
    check(core.registered_nodes[P.."floor_lamp_off"].light_source==0 and core.registered_nodes[P.."floor_lamp_off"].drop==P.."floor_lamp","unlit lamp recovery")
    check(core.registered_nodes[P.."floor_lamp"].light_source==12,"lit lamp emission")
    check(type(core.registered_nodes[P.."wooden_chair"].on_rightclick)=="function" and not L.garden_bench_busy(chair_pos),"chair uses shared seat system")
    builder_name="lifecraft_build_stranger"
    check(not L.cabinet_inventory(cabinet_pos,builder),"foreign cabinet access rejected")
    check(cd.allow_metadata_inventory_take(cabinet_pos,"storage",1,ci:get_stack("storage",1),builder)==0,"foreign withdrawal rejected")
    check(cd.allow_metadata_inventory_move(cabinet_pos,"storage",1,"storage",2,13,builder)==0,"foreign movement rejected")
    check(not L.toggle_floor_lamp(lamp_pos,builder),"foreign lamp toggle rejected")
    check(L.cabinet_action(cabinet_pos,builder,"take")==nil,"foreign bulk transfer rejected")
    builder_name="lifecraft_builder_test"
    if not reopening then
        local saved=bi:get_list("main")
        bi:set_size("main",12)
        bi:set_list("main",{})
        bi:set_stack("main",1,ItemStack(P.."wood 7"))
        bi:set_stack("main",9,ItemStack(P.."wood 12"))
        bi:set_stack("main",10,ItemStack(P.."stone 5"))
        check(L.cabinet_action(cabinet_pos,builder,"merge")==12,"bulk stack matching")
        check(ci:get_stack("storage",1):get_count()==25 and bi:get_stack("main",9):is_empty(),"merge fills existing stack")
        check(bi:get_stack("main",10):get_count()==5 and bi:get_stack("main",1):get_count()==7,"merge protects new items and hotbar")
        check(L.cabinet_action(cabinet_pos,builder,"store")==5,"bulk store backpack")
        check(bi:get_stack("main",10):is_empty() and ci:contains_item("storage",P.."stone 5"),"bulk deposit conserved")
        check(L.cabinet_action(cabinet_pos,builder,"sort")==0,"sort cabinet")
        check(L.cabinet_action(cabinet_pos,builder,"take")==30,"bulk take into backpack")
        check(ci:is_empty("storage") and bi:get_stack("main",1):get_count()==7,"withdraw leaves hotbar untouched")
        check(bi:contains_item("main",P.."wood 32") and bi:contains_item("main",P.."stone 5"),"bulk transfer counts conserved")
        -- Full destination: nothing may be lost or overwrite hotbar or other items.
        for k=9,12 do bi:set_stack("main",k,ItemStack(P.."stone 99")) end
        ci:set_stack("storage",1,ItemStack(P.."wood 13"))
        check(L.cabinet_action(cabinet_pos,builder,"take")==0,"full backpack blocks transfer")
        check(ci:get_stack("storage",1):get_count()==13,"full destination leaves remainder")
        bi:set_size("main",8)
        bi:set_list("main",saved)
    end
    player_pos={x=build_pos.x,y=9,z=build_pos.z-2}
    check(cd.allow_metadata_inventory_take(cabinet_pos,"storage",1,ci:get_stack("storage",1),builder)==0,"remote cabinet withdrawal rejected")
    check(L.cabinet_action(cabinet_pos,builder,"store")==nil,"remote bulk transfer rejected")
    -- Both new chests share the same safe inventory operations and persistence.
    core.load_area(ground(chest_pos),chest_pos)
    core.load_area(ground(large_chest_pos),large_chest_pos)
    player_pos={x=chest_pos.x,y=9,z=chest_pos.z-1}
    if not reopening then
        for _,d in ipairs({{pos=chest_pos,id="storage_chest"},{pos=large_chest_pos,id="storage_chest_large"}}) do
            local stack=ItemStack(P..d.id)
            stack=core.registered_nodes[P..d.id].on_place(stack,builder,point(ground(d.pos),d.pos))
            check(stack:is_empty(),"place outdoor "..d.id)
        end
        local basic=assert(L.storage_inventory(chest_pos,builder))
        local large=assert(L.storage_inventory(large_chest_pos,builder))
        basic:set_stack("storage",1,ItemStack(P.."wood 20"))
        large:set_stack("storage",48,ItemStack(P.."stone 9"))
        check(L.rename_storage(chest_pos,builder,"  Seeds; [summer]  "),"rename chest")
        check(L.rename_storage(large_chest_pos,builder,"Ore reserve"),"rename reinforced chest")
        check(not L.rename_storage(large_chest_pos,builder,string.rep("x",49)),"reject oversized label")
    end
    node(chest_pos,P.."storage_chest")
    node(large_chest_pos,P.."storage_chest_large")
    local basic=assert(L.storage_inventory(chest_pos,builder))
    local large=assert(L.storage_inventory(large_chest_pos,builder))
    check(basic:get_size("storage")==24 and large:get_size("storage")==48,"outdoor chest capacities")
    check(basic:get_stack("storage",1):get_count()==20 and large:get_stack("storage",48):get_count()==9,"storage contents including second page persisted")
    check(core.get_meta(chest_pos):get_string("lc_storage_label")=="Seeds; [summer]","custom chest name persisted")
    check(core.get_meta(large_chest_pos):get_string("lc_storage_label")=="Ore reserve","reinforced name persisted")
    check(core.get_node(chest_pos).param2==3 and core.get_meta(chest_pos):get_string("owner")==builder_name,"chest orientation and owner persisted")
    check(not core.registered_nodes[P.."storage_chest_large"].can_dig(large_chest_pos,builder),"filled reinforced chest cannot be dismantled")
    builder_name="lifecraft_build_stranger"
    check(not L.rename_storage(chest_pos,builder,"Foreign"),"foreign rename rejected")
    check(not L.storage_inventory(large_chest_pos,builder),"foreign chest access rejected")
    check(L.storage_action(large_chest_pos,builder,"take")==nil,"foreign chest transfer rejected")
    builder_name="lifecraft_builder_test"
    check(L.rename_storage(chest_pos,builder,""),"restore default chest name")
    check(core.get_meta(chest_pos):get_string("lc_storage_label")=="","default name reset")
    check(L.rename_storage(chest_pos,builder,"Seeds; [summer]"),"restore test name")
    core.load_area(ground(workbench_pos),workbench_pos)
    player_pos={x=workbench_pos.x,y=9,z=workbench_pos.z-1}
    local saved=bi:get_list("main")
    if not reopening then
        bi:set_list("main",{})
        bi:set_stack("main",1,ItemStack(P.."wood 25"))
        bi:set_stack("main",2,ItemStack(P.."stone 5"))
        check(L.craft_recipe(builder,"workbench"):find("Crafted",1,true),"craft workbench")
        local bench=bi:remove_item("main",P.."workbench")
        check(bench:get_count()==1,"workbench crafted")
        bench=core.registered_nodes[P.."workbench"].on_place(bench,builder,point(ground(workbench_pos),workbench_pos))
        check(bench:is_empty(),"place workbench on farm grass")
    end
    node(workbench_pos,P.."workbench")
    check(L.workbench_access(builder,workbench_pos),"owned workbench accessible")
    check(core.get_node(workbench_pos).param2==3 and core.get_meta(workbench_pos):get_string("owner")==builder_name,"workbench rotation and ownership persisted")
    bi:set_list("main",{})
    bi:set_stack("main",1,ItemStack(P.."wood 15"))
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",2)=="Invalid batch.","invalid batch rejected")
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",10)=="Missing materials.","batch missing materials rejected")
    check(bi:get_stack("main",1):get_count()==15,"failed batch leaves materials intact")
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",5):find("Crafted",1,true),"five wall batches")
    check(bi:contains_item("main",P.."build_wall_wood 20") and not bi:contains_item("main",P.."wood"),"batch costs and yields")
    bi:set_list("main",{})
    for k=1,8 do bi:set_stack("main",k,ItemStack(P.."stone 99")) end
    bi:set_stack("main",1,ItemStack(P.."wood 16"))
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",5)=="Inventory full.","full inventory rejects whole batch")
    check(bi:get_stack("main",1):get_count()==16,"full batch leaves all materials")
    builder_name="lifecraft_build_stranger"
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",5)=="Workbench unavailable.","foreign workbench rejected")
    builder_name="lifecraft_builder_test"
    player_pos={x=workbench_pos.x+30,y=9,z=workbench_pos.z}
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",5)=="Workbench unavailable.","remote workbench rejected")
    -- Use the real existing chest and a temporary legacy chest at the bench.
    -- Restore their original contents after exercising a multi-source batch.
    player_pos={x=workbench_pos.x,y=9,z=workbench_pos.z}
    local legacy={x=workbench_pos.x,y=10,z=workbench_pos.z}
    core.load_area(legacy,legacy)
    node(legacy,"air")
    core.set_node(legacy,{name=P.."chest"})
    local oldmeta=core.get_meta(legacy)
    oldmeta:set_string("owner",builder_name)
    local oldinv=oldmeta:get_inventory()
    oldinv:set_size("main",24)
    oldinv:set_stack("main",1,ItemStack(P.."wood 8"))
    local nearby=assert(L.storage_inventory(chest_pos,builder))
    local before=nearby:get_list("storage")
    local found_basic,found_legacy=false,false
    for _,source in ipairs(L.workbench_sources(builder,workbench_pos)) do
        if vector.equals(source.pos,chest_pos) then found_basic=true end
        if vector.equals(source.pos,legacy) then found_legacy=true end
    end
    check(found_basic and found_legacy,"discover owned modern and legacy chests")
    bi:set_list("main",{})
    for k=1,8 do bi:set_stack("main",k,ItemStack(P.."stone 99")) end
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",5,true)=="Inventory full.","full backpack rejects storage batch")
    check(nearby:get_stack("storage",1):get_count()==20 and oldinv:get_stack("main",1):get_count()==8,"failed batch preserves both storage inventories")
    bi:set_list("main",{})
    bi:set_stack("main",1,ItemStack(P.."wood 2"))
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",10,false)=="Missing materials.","storage toggle off")
    check(bi:get_stack("main",1):get_count()==2,"disabled storage leaves backpack")
    oldmeta:set_string("owner","lifecraft_build_stranger")
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",10,true)=="Missing materials.","foreign legacy chest excluded")
    check(oldinv:get_stack("main",1):get_count()==8 and nearby:get_stack("storage",1):get_count()==20,"denied storage remains intact")
    oldmeta:set_string("owner",builder_name)
    check(L.craft_at_workbench(builder,workbench_pos,"build_wall_wood",10,true):find("Crafted",1,true),"craft from backpack and two nearby storage inventories")
    check(bi:contains_item("main",P.."build_wall_wood 40") and not bi:contains_item("main",P.."wood"),"storage batch yields backpack result")
    check(nearby:get_stack("storage",1):is_empty() and oldinv:get_stack("main",1):is_empty(),"both storage costs consumed once")
    nearby:set_list("storage",before)
    core.remove_node(legacy)
    bi:set_list("main",saved)
    -- Validate the actual prefab nodes, an old-node upgrade, and furnishing
    -- without requiring a graphical client or connected player.
    local corner_name=W..S.architecture_at(-124,9,32,"trunk")
    local roof_name=W..S.architecture_at(-118,19,37,"roof_red")
    core.load_area(farmhouse_probe,farmhouse_probe)
    core.load_area(farmhouse_roof,farmhouse_roof)
    node(farmhouse_probe,corner_name)
    node(farmhouse_roof,roof_name)
    check(core.registered_nodes[corner_name].drawtype=="mesh" and core.registered_nodes[corner_name].walkable,"prefab wall collision")
    check(core.registered_nodes[roof_name].drawtype=="mesh" and core.registered_nodes[roof_name].walkable,"prefab roof collision")
    check(core.registered_nodes[W.."farmhouse_bed"].drawtype=="mesh" and type(core.registered_nodes[W.."farmhouse_bed"].on_rightclick)=="function","starter bed mesh and sleep callback")
    core.swap_node(farmhouse_probe,{name=W.."trunk"})
    check(lifecraft_world.upgrade_farmhouse_cell(farmhouse_probe),"upgrade original wall node")
    node(farmhouse_probe,corner_name)
    check(not lifecraft_world.upgrade_farmhouse_cell(farmhouse_probe),"prefab upgrade idempotent")
    for _,d in ipairs(commercial_probes) do
        core.load_area(d.pos,d.pos)
        node(d.pos,W..d.target)
        local def=core.registered_nodes[W..d.target]
        check(def.drawtype=="mesh" and def.walkable,"commercial mesh collision")
        core.swap_node(d.pos,{name=W..S.town_prefab.defs[d.target].old})
        check(lifecraft_world.upgrade_town_prefab_cell(d.pos),"migrate legacy commercial node")
        node(d.pos,W..d.target)
        check(not lifecraft_world.upgrade_town_prefab_cell(d.pos),"commercial migration idempotent")
    end
    player_pos={x=-118,y=9,z=37}
    core.load_area({x=-123,y=8,z=34},{x=-113,y=10,z=41})
    local blocked=FR.starter[#FR.starter]
    local blocked_pos={x=blocked.x,y=blocked.y,z=blocked.z}
    if not reopening then
        core.set_node(blocked_pos,{name=P.."wooden_table"})
        core.get_meta(blocked_pos):set_string("owner","existing_furniture")
        check(L.install_starter_furniture(builder),"install starter furnishings once")
        for _,d in ipairs(FR.starter) do
            local q={x=d.x,y=d.y,z=d.z}
            if d.id~="rug" then
                node(q,P..d.id)
                check(core.get_meta(q):get_string("owner")==builder_name,"starter furniture owner "..d.id)
                if d.id=="wooden_chair" then core.remove_node(q) end
            end
        end
    end
    check(not L.install_starter_furniture(builder),"starter room never restocks")
    for _,d in ipairs(FR.starter) do
        local q={x=d.x,y=d.y,z=d.z}
        node(q,d.id=="rug" and P.."wooden_table" or d.id=="wooden_chair" and "air" or P..d.id)
    end
    check(core.get_meta(blocked_pos):get_string("owner")=="existing_furniture","preserve existing furniture")
    core.remove_detached_inventory("lifecraft_build_test")
    core.log("action","LIFECRAFT_SMOKE farmhouse prefab and starter furnishings passed")
    core.load_area({x=-66,y=4,z=126},{x=-66,y=8,z=126})
    local ray=core.raycast({x=-66,y=8,z=126},{x=-66,y=4,z=126},false,true)
    local hit=ray:next()
    check(hit and hit.type=="node" and core.get_item_group(core.get_node(hit.under).name,"water")>0,"liquid raycast")
    if reopening then
        core.load_area({x=-97,y=8,z=33},{x=-96,y=9,z=33})
        node(ledger_pos,W.."grass")
        local meta=core.get_meta(ledger_pos)
        local raw=meta:get_string("lc_economy")
        check(raw~="","saved farm ledger is present before account access")
        local persisted=core.deserialize(raw,true)
        local expected=core.deserialize(storage:get_string("expected_economy"),true)
        check(type(persisted)=="table" and type(expected)=="table","saved farm ledger is valid")
        for _,key in ipairs({"gold","pending","due","last_sale"}) do
            check(persisted[key]==expected[key],"saved farm ledger field "..key.." expected "..tostring(expected[key]).." got "..tostring(persisted[key]))
        end
        local p={}
        function p:get_meta() return meta end
        function p:get_player_name() return "lifecraft_smoke" end
        function p:is_player() return true end
        check(L.day()==storage:get_int("expected_day"),"saved day survived restart")
        local actual_gold=L.gold(p)
        check(actual_gold==storage:get_int("expected_gold"),"saved gold survived restart: expected "..storage:get_int("expected_gold").." got "..actual_gold)
        check(L.skill_xp(p,"farming")==storage:get_int("expected_xp"),"saved XP survived restart")
        local ledger=core.deserialize(meta:get_string("lc_economy"),true)
        check(ledger.pending==0 and ledger.last_sale>0,"settled shipment survived restart")
        local guide=core.deserialize(meta:get_string("lc_guide"),true)
        check(guide.till and guide.plant and guide.water and guide.sleep and guide.harvest and guide.payment,"saved guide survived restart")
        check(not guide.ship and not guide.shop,"uncompleted milestones remain uncompleted")
        node(soil_pos,storage:get_string("expected_soil"))
        node(crop_pos,"air")
        core.log("action","LIFECRAFT_SMOKE_PERSISTENCE_PASS "..checked.." assertions")
    else
        farm_cycle()
        core.log("action","LIFECRAFT_SMOKE_PASS "..checked.." assertions")
    end
    core.request_shutdown("Life Craft smoke checks passed",false,0)
end
-- Luanti may cancel a block request while another emerge thread generates
-- its chunk. Request a single block at a time and retry only cancelled or
-- not-yet-loaded blocks. A generated but incorrect node always fails.
local function next_probe()
    local row=probes[index]
    if not row then finish(); return end
    local pos=row.pos
    local attempts=0
    local function request()
        attempts=attempts+1
        core.emerge_area(pos,pos,function(blockpos,action,remaining)
            check(action~=core.EMERGE_ERRORED,"map emergence error at "..core.pos_to_string(blockpos))
            if remaining~=0 then return end
            core.after(0.15,function()
                if action~=core.EMERGE_CANCELLED then
                    core.load_area(pos,pos)
                    local n=core.get_node_or_nil(pos)
                    if n and n.name~="ignore" then
                        node(pos,row.name)
                        core.log("action","LIFECRAFT_SMOKE probe "..index.."/"..#probes.." "..core.pos_to_string(pos).." "..row.name)
                        index=index+1
                        next_probe()
                        return
                    end
                end
                check(attempts<10,"map emergence unavailable at "..core.pos_to_string(pos).." action="..tostring(action))
                core.after(0.2,request)
            end)
        end)
    end
    request()
end
core.register_on_mods_loaded(function()
    core.after(0,function()
        registry()
        next_probe()
    end)
end)
