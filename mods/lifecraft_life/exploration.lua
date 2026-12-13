local L=lifecraft_life
local sites=lifecraft_world.exploration_sites or lifecraft_world.caches
local X=dofile(core.get_modpath("lifecraft_life").."/exploration_rules.lua")
local form="lifecraft_life:exploration"
local function load(p)
    local raw=p:get_meta():get_string("lc_exploration")
    return X.normalize(raw~="" and core.deserialize(raw,true) or nil,sites)
end
local function save(p,state)
    p:get_meta():set_string("lc_exploration",core.serialize(state))
end
function L.claim_cache(p,pos)
    if not p or not p:is_player() or not p:get_pos() or vector.distance(p:get_pos(),pos)>4 then return "Move closer to the chest." end
    local site
    for _,s in ipairs(sites) do
        if pos.x==s.pos.x and pos.y==s.pos.y and pos.z==s.pos.z then site=s; break end
    end
    if not site then return "This is not a registered exploration cache." end
    local node=core.get_node_or_nil(pos)
    if not node or node.name~="lifecraft_world:exploration_cache" or core.is_protected(pos,p:get_player_name()) then return "Chest unavailable." end
    local state=load(p)
    if X.discover(state,site.id) then save(p,state) end
    if state[site.id]=="claimed" then return "You already recovered this cache." end
    local inv=p:get_inventory()
    local plan=X.plan(inv:get_list("main") or {},site.loot,ItemStack)
    if not plan then return "Cache discovered! Free inventory space and return for the supplies." end
    if not X.claim(state,site.id) then return "Cache unavailable." end
    inv:set_list("main",plan)
    save(p,state)
    L.reward_gold(p,site.gold)
    L.add_xp(p,"foraging",20)
    if L.discover_museum then
        for key in pairs(site.loot) do L.discover_museum(p,key) end
    end
    if L.sound_effect then L.sound_effect(p,"wood",0.5,pos) end
    return site.label.." recovered! +"..site.gold.." G, supplies and 20 foraging XP."
end
local function show(p,page)
    local pages=math.max(1,math.ceil(#sites/6))
    page=math.max(1,math.min(pages,tonumber(page) or 1))
    local state=load(p)
    local found,claimed=X.count(state,sites)
    local esc=core.formspec_escape
    local f={"formspec_version[4]size[13,11]",
        "label[0.5,0.4;Exploration journal]",
        "button[9.35,0.2;3.15,0.65;wildlife;Wildlife]",
        "label[0.5,0.95;Discovered: "..found.."/"..#sites.." | Recovered: "..claimed.."/"..#sites.."]"}
    for i=(page-1)*6+1,math.min(page*6,#sites) do
        local s=sites[i]
        local y=1.55+((i-1)%6)*1.36
        local status=state[s.id]=="claimed" and "Recovered" or state[s.id]=="found" and "Discovered" or "Unknown"
        f[#f+1]="label[0.5,"..y..";"..esc(s.label.." | "..status).."]"
        local detail=state[s.id] and ("X: "..s.pos.x.."  Z: "..s.pos.z.." | "..s.gold.." G + supplies") or s.clue
        f[#f+1]="textarea[0.55,"..(y+0.35)..";12,0.91;;;"..esc(detail).."]"
    end
    f[#f+1]="button[0.5,10.05;3,0.65;map;Regional map]"
    f[#f+1]="label[5.4,10.36;Page "..page.."/"..pages.."]"
    if page>1 then f[#f+1]="button[3.65,10.05;1.5,0.65;page_"..(page-1)..";Prev]" end
    if page<pages then f[#f+1]="button[7.55,10.05;1.5,0.65;page_"..(page+1)..";Next]" end
    f[#f+1]="button_exit[9.5,10.05;3,0.65;close;Close]"
    core.show_formspec(p:get_player_name(),form,table.concat(f))
end
L.open_exploration=show
core.register_chatcommand("explore",{
    description="Open the exploration journal",
    func=function(name)
        local p=core.get_player_by_name(name)
        if not p then return false,"Not connected." end
        show(p); return true
    end,
})
core.register_on_player_receive_fields(function(p,name,fields)
    if name~=form then return end
    if fields.quit then return true end
    if fields.map then L.open_map(p); return true end
    if fields.wildlife and L.open_wildlife then L.open_wildlife(p); return true end
    for page=1,math.ceil(#sites/6) do
        if fields["page_"..page] then show(p,page); return true end
    end
    return true
end)
