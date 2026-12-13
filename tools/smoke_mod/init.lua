-- Never loaded in a normal game. Copied into a disposable game by smoke.sh.
local L=lifecraft_life
local W="lifecraft_world:"
local P="lifecraft_life:"
local M=lifecraft_world.layout
local Mine=lifecraft_world.mine
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local E=dofile(core.get_modpath("lifecraft_life").."/economy_rules.lua")
local C=dofile(core.get_modpath("lifecraft_life").."/craft_rules.lua")
local checked=0
local function check(ok,msg)
    assert(ok,"LIFECRAFT_SMOKE: "..msg)
    checked=checked+1
end
local function node(pos,name)
    local n=core.get_node(pos).name
    check(n==name,core.pos_to_string(pos).." expected "..name..", got "..n)
end
local function item(key)
    check(core.registered_items[P..key]~=nil,"unregistered item "..key)
end
local function registry()
    for key,d in pairs(E.prices) do
        item(key)
        if d.seed then item(key.."_seed") end
    end
    for _,r in ipairs(C.recipes) do
        item(r.output)
        for key in pairs(r.ingredients) do item(key) end
    end
    for _,s in pairs(S.stations) do check(core.registered_nodes[W..s.node]~=nil,"unregistered station "..s.node) end
    for _,name in ipairs({"map","travel","horse","museum","appearance","camera","calendar","skills","sleep","ring","guide"}) do
        check(core.registered_chatcommands[name]~=nil,"unregistered command "..name)
    end
    check(core.registered_nodes[W.."water"].pointable,"water must be selectable with a liquid-pointing tool")
    core.log("action","LIFECRAFT_SMOKE registry passed")
end
local function farm_cycle()
    local soil={x=-96,y=8,z=33}
    local crop={x=-96,y=9,z=33}
    local farm_pos={x=-95,y=9,z=33}
    local sleep_pos={x=-118,y=9,z=36}
    local meta=core.get_meta({x=-97,y=8,z=33})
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
    -- An out-of-range call must not change the selected plot.
    pos=sleep_pos
    local other={x=-94,y=8,z=33}
    core.registered_items[P.."hoe"].on_use(ItemStack(P.."hoe"),p,{type="node",under=other,above=vector.add(other,{x=0,y=1,z=0})})
    node(other,W.."grass")
    for d=1,4 do
        pos=farm_pos
        core.registered_items[P.."watering_can"].on_use(ItemStack(P.."watering_can"),p,pointed)
        check(core.get_meta(soil):get_int("lc_watered")==L.day(),"daily watering")
        pos=sleep_pos
        check(L.sleep(p),"advance day at farmhouse")
        L.update_farm_soil(soil)
    end
    pos=farm_pos
    node(crop,P.."turnip_4")
    core.registered_nodes[P.."turnip_4"].on_rightclick(crop,core.get_node(crop),p,ItemStack(""))
    node(crop,"air")
    local count=0
    for _,key in ipairs({"turnip","turnip_silver","turnip_gold"}) do
        for _,stack in ipairs(inv:get_list("main")) do if stack:get_name()==P..key then count=count+stack:get_count() end end
    end
    check(count==1,"harvest produces exactly one crop")
    check(L.skill_xp(p,"farming")>0,"harvest awards farming XP")
    local guide=core.deserialize(meta:get_string("lc_guide"),true)
    check(guide and guide.till and guide.plant and guide.water and guide.sleep and guide.harvest,"guide tracks actual farming callbacks")
    check(not guide.ship and not guide.payment and not guide.shop,"guide does not award unrelated progress")
    core.remove_detached_inventory("lifecraft_smoke_inventory")
    core.log("action","LIFECRAFT_SMOKE farm cycle passed")
end
local probes={}
local function add(pos,name)
    probes[#probes+1]={pos=pos,name=name}
end
add({x=M.spawn.x,y=M.spawn.y-1,z=M.spawn.z},W.."grass")
add(M.spawn,"air")
add({x=-96,y=8,z=33},W.."grass")
add({x=-118,y=8,z=36},W.."planks")
for _,s in pairs(S.stations) do add({x=s.x,y=s.y,z=s.z},W..s.node) end
add(Mine.entrance,W.."mine_entrance")
for _,level in ipairs({1,5,10,15}) do
    local p=Mine.spawn(level)
    add(p,"air")
    add({x=p.x,y=p.y-1,z=p.z},W.."mine_wall")
    add(Mine.lift(level),W.."mine_lift")
end
local lake={x=-66,y=6,z=126}
add(lake,W.."water")
local index=1
local function finish()
    local ray=core.raycast({x=-66,y=8,z=126},{x=-66,y=4,z=126},false,true)
    local hit=ray:next()
    check(hit and hit.type=="node" and core.get_item_group(core.get_node(hit.under).name,"water")>0,"liquid raycast")
    farm_cycle()
    core.log("action","LIFECRAFT_SMOKE_PASS "..checked.." assertions")
    core.request_shutdown("Life Craft smoke checks passed",false,0)
end
local function next_probe()
    local row=probes[index]
    if not row then finish(); return end
    local pos=row.pos
    local a=vector.subtract(pos,1)
    local b=vector.add(pos,1)
    core.emerge_area(a,b,function(_,action,remaining)
        check(action~=core.EMERGE_CANCELLED and action~=core.EMERGE_ERRORED,"map emergence failed")
        if remaining==0 then
            core.after(0,function()
                core.load_area(a,b)
                node(pos,row.name)
                index=index+1
                next_probe()
            end)
        end
    end)
end
core.register_on_mods_loaded(function()
    core.after(0,function()
        registry()
        next_probe()
    end)
end)
