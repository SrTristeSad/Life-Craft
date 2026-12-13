local L=lifecraft_life
local R=L.rules
local F=L.farm_rules
local prefix="lifecraft_life:"
local dry,wet=prefix.."tilled",prefix.."watered"
local function above(p) return {x=p.x,y=p.y+1,z=p.z} end
local function below(p) return {x=p.x,y=p.y-1,z=p.z} end
-- Small original pixel sprites, generated as PNG textures once at load.
local function sprite(rows,palette)
    local pixels={}
    for _,row in ipairs(rows) do
        for i=1,#row do
            local c=palette[row:sub(i,i)] or {0,0,0,0}
            pixels[#pixels+1]=string.char(c[1],c[2],c[3],c[4] or 255)
        end
    end
    return "[png:"..core.encode_base64(core.encode_png(#rows[1],#rows,table.concat(pixels)))
end
local greens={g={60,129,58},l={112,180,72},b={126,81,45},s={178,185,191},w={83,158,197}}
local stages={
    {"........","........","........","........","........","..g..l..","...gl...","...gg..."},
    {"........","........","........","..l..g..","..llgg..","...gg...","..lggl..","...gg..."},
    {"........","..l.....","..ll.g..",".gllgg..",".ggggl..","..gggg..","..lggl..","...gg..."},
    {"........","..l..g..","..llgg..",".gggggg.","..gffg..",".gffffg.","..ffff..","...gg..."},
}
local function croptex(c,i)
    local p={}
    for k,v in pairs(greens) do p[k]=v end
    p.f={tonumber(c.color:sub(2,3),16),tonumber(c.color:sub(4,5),16),tonumber(c.color:sub(6,7),16)}
    if c.flower and i==4 then return sprite({"..fff...","..ffff..","..fff...","...g....","..gggl..","...gg...","...g....","...g...."},p) end
    return sprite(stages[i],p)
end
local function soiltex(base,line)
    local pixels={}
    for y=0,15 do for x=0,15 do
        local c=(y%4==0 or (x+y*3)%13==0) and line or base
        pixels[#pixels+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(pixels)))
end
local function soil_can_dig(pos,p)
    local n=core.get_node_or_nil(above(pos))
    return n~=nil and n.name~="ignore" and core.get_item_group(n.name,"lc_crop")==0
end
core.register_node(dry,{description="Tilled soil",tiles={soiltex({137,88,55},{103,60,37})},groups={crumbly=2,lc_soil=1},drop="lifecraft_world:dirt",can_dig=soil_can_dig})
core.register_node(wet,{description="Watered soil",tiles={soiltex({91,63,46},{64,45,33})},groups={crumbly=2,lc_soil=1},drop="lifecraft_world:dirt",can_dig=soil_can_dig})
local function allowed(p,player)
    return p and player and player:is_player() and player:get_pos()
        and vector.distance(p,player:get_pos())<=6 and not core.is_protected(p,player:get_player_name())
end
local function farm(p)
    return lifecraft_world.layout.zone(p.x,p.z)=="farm"
end
local function crop_name(key,stage) return prefix..key.."_"..stage end
local function read_crop(pos)
    local node=core.get_node_or_nil(pos)
    if not node then return end
    local def=core.registered_nodes[node.name]
    if def and def._lc_crop then return def._lc_crop,node end
end
local function status(pos)
    local key,node=read_crop(pos)
    if not node then
        local n=core.get_node_or_nil(pos)
        if n and n.name==prefix.."withered" then
            local m=core.get_meta(pos)
            local text="Withered crop | Use scythe to clear"
            if m:get_string("infotext")~=text then m:set_string("infotext",text) end
            return text
        end
        return
    end
    local meta=core.get_meta(pos)
    local soil=core.get_meta(below(pos))
    local target=meta:get_int("lc_target_days")
    if target<=0 then target=R.crops[key].days end
    local text=F.crop_status(R.crops[key].label,meta:get_int("progress"),target,
        soil:get_int("lc_watered")==L.day(),soil:get_int("lc_fertilizer")==1)
    if meta:get_string("infotext")~=text then meta:set_string("infotext",text) end
    return text
end
local function outdoors(pos)
    -- Do not water under roofs; an unloaded overhead column is not proof of open sky.
    for y=pos.y+2,math.max(pos.y+2,24) do
        local n=core.get_node_or_nil({x=pos.x,y=y,z=pos.z})
        if not n or n.name~="air" then return false end
    end
    return true
end
local function greenhouse(pos)
    return L.in_greenhouse and L.in_greenhouse(pos) or false
end
local function update_crop(pos)
    local key,node=read_crop(pos)
    if not key then return end
    local soil=below(pos)
    local sn=core.get_node_or_nil(soil)
    if not sn then return end
    if sn.name~=wet and sn.name~=dry then core.remove_node(pos); return end
    local c=R.crops[key]
    local meta=core.get_meta(pos)
    local target=meta:get_int("lc_target_days")
    if target>0 then c={days=target,season=c.season} end
    local water=core.get_meta(soil):get_int("lc_watered")
    local sheltered=greenhouse(soil)
    local rain=not sheltered and outdoors(soil) and L.weather_rules.waters or nil
    local progress,processed,alive=R.advance(c,meta:get_int("progress"),meta:get_int("processed"),water,L.day(),rain,sheltered)
    if not alive then
        core.swap_node(pos,{name=prefix.."withered"})
        status(pos)
        return
    end
    meta:set_int("progress",progress)
    meta:set_int("processed",processed)
    local name=crop_name(key,R.stage(c,progress))
    if name~=node.name then core.swap_node(pos,{name=name}) end
    return key,progress,c.days
end
local function update_soil(pos)
    local node=core.get_node_or_nil(pos)
    if not node or (node.name~=dry and node.name~=wet) then return end
    update_crop(above(pos))
    local meta=core.get_meta(pos)
    if not greenhouse(pos) and L.weather_rules.waters(L.day()) and outdoors(pos) then
        if node.name~=wet then core.swap_node(pos,{name=wet}) end
        meta:set_int("lc_watered",L.day())
    elseif node.name==wet and meta:get_int("lc_watered")~=L.day() then
        core.swap_node(pos,{name=dry})
    end
    status(above(pos))
end
L.update_farm_soil=update_soil
function L.irrigate(pos,owner)
    if not farm(pos) or core.is_protected(pos,owner) or core.is_protected(above(pos),owner) then return end
    local n=core.get_node_or_nil(pos)
    if not n or (n.name~=dry and n.name~=wet) then return end
    update_soil(pos)
    if core.get_node(pos).name==dry then
        core.swap_node(pos,{name=wet})
        core.get_meta(pos):set_int("lc_watered",L.day())
    end
    status(above(pos))
end
local function harvest(pos,node,player,itemstack)
    if not allowed(pos,player) or not allowed(below(pos),player) then return itemstack end
    local key,progress,target=update_crop(pos)
    if not key or progress<target then
        local text=status(pos)
        if text and L.notify then L.notify(player,"crop_status",text) end
        return itemstack
    end
    local inv=player:get_inventory()
    local soil=core.get_meta(below(pos))
    local meta=core.get_meta(pos)
    local quality=meta:get_string("lc_harvest_quality")
    if quality=="" then
        quality=F.quality(L.skill_level(player,"farming"),soil:get_int("lc_fertilizer")==1,math.random())
        meta:set_string("lc_harvest_quality",quality)
    end
    local product=prefix..F.item(key,quality)
    if not inv:room_for_item("main",product) then
        core.chat_send_player(player:get_player_name(),"Inventory full.")
        return itemstack
    end
    inv:add_item("main",product)
    if L.sound_effect then L.sound_effect(player,"step_soft",0.42,pos) end
    if L.guide_mark then L.guide_mark(player,"harvest") end
    local regrow=F.regrow(R.crops[key])
    if regrow then
        meta:set_int("lc_target_days",regrow)
        meta:set_int("progress",0)
        meta:set_int("processed",L.day())
        meta:set_string("lc_harvest_quality","")
        core.swap_node(pos,{name=crop_name(key,2)})
        status(pos)
    else core.remove_node(pos) end
    L.add_xp(player,"farming",({turnip=8,potato=14,tomato=10,pumpkin=31,tulip=12,sunflower=18,blueberry=15,cranberry=18})[key] or 5)
    return itemstack
end
local function plant(key,stack,player,pointed)
    if not pointed or pointed.type~="node" then return stack end
    local p=pointed.under
    local q=above(p)
    if not allowed(p,player) or not allowed(q,player) or not farm(p) then return stack end
    update_soil(p)
    local soil=core.get_node(p).name
    if soil~=dry and soil~=wet then return stack end
    if core.get_node(q).name~="air" then return stack end
    local c=R.crops[key]
    if not L.greenhouse_rules.can_plant(c,L.season(),greenhouse(p)) then
        core.chat_send_player(player:get_player_name(),"This crop grows in "..R.seasons[c.season]..".")
        return stack
    end
    core.set_node(q,{name=crop_name(key,1)})
    local m=core.get_meta(q)
    m:set_int("processed",L.day())
    m:set_int("progress",0)
    m:set_int("lc_target_days",L.profession_rules.crop_days(c.days,L.has_profession(player,"farming","agriculturist")))
    stack:take_item(1)
    if L.sound_effect then L.sound_effect(player,"step_soft",0.32,q) end
    if L.guide_mark then L.guide_mark(player,"plant") end
    status(q)
    return stack
end
core.register_node(prefix.."withered",{
    description="Withered crop",drawtype="plantlike",tiles={sprite(stages[3],{g={118,96,56},l={160,133,73}})},
    paramtype="light",sunlight_propagates=true,walkable=false,diggable=false,groups={lc_crop=1},drop="",
})
-- Crop destruction is an intentional scythe action, never ordinary digging.
function L.clear_crop(p,pos)
    if not allowed(pos,p) or not allowed(below(pos),p) or not farm(pos) then return false end
    local n=core.get_node_or_nil(pos)
    if not n or core.get_item_group(n.name,"lc_crop")==0 then return false end
    local dead=n.name==prefix.."withered"
    if not dead and not p:get_player_control().sneak then
        if L.notify then L.notify(p,"clear_crop","Hold sneak and use the scythe to remove a living crop.") end
        return false
    end
    core.remove_node(pos)
    if L.sound_effect then L.sound_effect(p,"step_soft",0.42,pos) end
    if L.play_tool_action then L.play_tool_action(p,"scythe") end
    return true
end
for key,c in pairs(R.crops) do
    local k=key
    core.register_craftitem(prefix..key,{description=c.label,inventory_image=croptex(c,4)})
    for _,q in ipairs({"silver","gold"}) do
        core.register_craftitem(prefix..F.item(key,q),{description=c.label.." ("..q..")",inventory_image=croptex(c,4).."^[colorize:"..(q=="gold" and "#F0C34C" or "#C4D6E0")..":65"})
    end
    core.register_craftitem(prefix..key.."_seed",{
        description=c.label.." seeds ("..R.seasons[c.season]..")",inventory_image=sprite({"........","........","..bb....","..bb.bb.",".....bb.","...bb...","...bb...","........"},greens),
        on_place=function(stack,p,pointed) return plant(k,stack,p,pointed) end,
    })
    for stage=1,4 do
        core.register_node(crop_name(key,stage),{
            description=c.label.." ("..stage.."/4)",drawtype="plantlike",tiles={croptex(c,stage)},
            inventory_image=croptex(c,stage),paramtype="light",sunlight_propagates=true,walkable=false,
            selection_box={type="fixed",fixed={-0.35,-0.5,-0.35,0.35,0.35,0.35}},
            diggable=false,groups={lc_crop=1,not_in_creative_inventory=1},drop="",
            _lc_crop=key,on_rightclick=harvest,
        })
    end
end
core.register_abm({label="Daily farming",nodenames={"group:lc_soil"},interval=5,chance=1,catch_up=false,
    action=function(pos) update_soil(pos) end})
core.register_lbm({label="Load farm progress",name=prefix.."daily_load",nodenames={"group:lc_soil"},run_at_every_load=true,
    action=function(pos) update_soil(pos) end})
local function hoe(stack,p,pointed)
    if not pointed or pointed.type~="node" then return stack end
    local pos=pointed.under
    if core.get_node(pos).name=="lifecraft_world:artifact_spot" and L.excavate then L.excavate(p,pos); return stack end
    if not allowed(pos,p) or not allowed(above(pos),p) or not farm(pos) then return stack end
    local n=core.get_node(pos).name
    if (n=="lifecraft_world:grass" or n=="lifecraft_world:dirt") and core.get_node(above(pos)).name=="air" and L.spend(p,L.tool_cost(p,"farming",2,stack)) then
        core.set_node(pos,{name=dry})
        if L.sound_effect then L.sound_effect(p,"wood",0.34,pos) end
        if L.play_tool_action then L.play_tool_action(p,"hoe") end
        if L.guide_mark then L.guide_mark(p,"till") end
    end
    return stack
end
local function water(stack,p,pointed)
    if not pointed or pointed.type~="node" then return stack end
    local pos=pointed.under
    if read_crop(pos) or core.get_node(pos).name==prefix.."withered" then pos=below(pos) end
    if not allowed(pos,p) or not allowed(above(pos),p) or not farm(pos) then return stack end
    update_soil(pos)
    local n=core.get_node(pos).name
    if n==dry and L.spend(p,L.tool_cost(p,"farming",2,stack)) then
        core.swap_node(pos,{name=wet})
        core.get_meta(pos):set_int("lc_watered",L.day())
        if L.sound_effect then L.sound_effect(p,"water",0.45,pos) end
        if L.play_tool_action then L.play_tool_action(p,"watering_can") end
        if L.guide_mark then L.guide_mark(p,"water") end
    end
    status(above(pos))
    return stack
end
core.register_tool(prefix.."hoe",{description="Hoe",inventory_image=sprite({"..ssss..","..s.b...","....b...","...b....","...b....","..b.....","..b.....",".b......"},greens),on_use=hoe,on_place=hoe})
core.register_tool(prefix.."watering_can",{description="Watering can",inventory_image=sprite({"........","....ss..","...s..s.",".wwwwws.",".wwwww..",".wwwww..",".wwwww..","........"},greens),on_use=water,on_place=water})
core.register_on_newplayer(function(p)
    local inv=p:get_inventory()
    inv:set_size("main",12)
    for _,item in ipairs({"hoe","watering_can","turnip_seed 15"}) do inv:add_item("main",prefix..item) end
end)
