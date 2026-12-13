local L=lifecraft_life
local F=dofile(core.get_modpath("lifecraft_life").."/fishing_rules.lua")
local P="lifecraft_life:"
local W="lifecraft_world:"
local function texture(c)
    return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(c[1],c[2],c[3],255),64)))
end
for _,key in ipairs(F.trap_order) do
    local d=F.trap_goods[key]
    core.register_craftitem(P..key,{description=d.label,inventory_image=texture(d.color)})
end
core.register_craftitem(P.."water_debris",{description="Water debris",inventory_image=texture({117,110,95})})
local function water(pos)
    local q={x=pos.x,y=pos.y-1,z=pos.z}
    local n=core.get_node_or_nil(q)
    if not n or (n.name~=W.."water" and n.name~=W.."water_flowing") then return end
    local zone=lifecraft_world.layout.zone(q.x,q.z)
    if zone=="lake" or zone=="sea" then return zone end
end
local function access(p,pos)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=6
        and not core.is_protected(pos,p:get_player_name())
        and core.get_meta(pos):get_string("owner")==p:get_player_name()
end
local function update(pos)
    local m=core.get_meta(pos)
    local due=m:get_int("due")
    if due==0 then m:set_string("infotext","Crab pot: needs bait")
    elseif F.trap_ready(L.day(),due) then m:set_string("infotext","Crab pot: catch ready")
    else m:set_string("infotext","Crab pot: ready day "..due) end
end
local function start(pos,p)
    local kind=water(pos)
    if not kind then return false end
    local m=core.get_meta(pos)
    if m:get_int("due")>0 then return false end
    if not L.has_profession(p,"fishing","luremaster") then
        if p:get_inventory():remove_item("main",P.."bait"):get_count()~=1 then
            core.chat_send_player(p:get_player_name(),"You need fishing bait.")
            return false
        end
    end
    m:set_string("catch",F.trap_catch(kind,math.random(),L.has_profession(p,"fishing","mariner")))
    m:set_int("due",L.day()+1)
    update(pos)
    return true
end
core.register_node(P.."crab_pot",{
    description="Crab pot",drawtype="nodebox",tiles={texture({139,107,67}),texture({105,82,56})},
    node_box={type="fixed",fixed={{-0.43,-0.5,-0.43,0.43,-0.41,0.43},{-0.43,-0.41,-0.43,-0.34,-0.05,0.43},{0.34,-0.41,-0.43,0.43,-0.05,0.43},{-0.34,-0.41,-0.43,0.34,-0.05,-0.34},{-0.34,-0.41,0.34,0.34,-0.05,0.43},{-0.43,-0.05,-0.43,0.43,0.03,0.43}}},
    paramtype="light",walkable=false,liquids_pointable=true,groups={dig_immediate=3,lc_crab_pot=1},
    on_place=function(stack,p,pointed)
        if not p or not p:is_player() or not pointed or pointed.type~="node" then return stack end
        local q=pointed.above
        if not q or not p:get_pos() or vector.distance(p:get_pos(),q)>6 or not water(q)
            or core.is_protected(q,p:get_player_name()) or core.get_node(q).name~="air" then return stack end
        local below={x=q.x,y=q.y-1,z=q.z}
        if core.is_protected(below,p:get_player_name()) then return stack end
        core.set_node(q,{name=P.."crab_pot"})
        core.get_meta(q):set_string("owner",p:get_player_name())
        update(q)
        if not core.is_creative_enabled(p:get_player_name()) then stack:take_item(1) end
        return stack
    end,
    can_dig=function(pos,p) return access(p,pos) and core.get_meta(pos):get_int("due")==0 end,
    on_rightclick=function(pos,node,p,stack)
        if not access(p,pos) then return stack end
        local m=core.get_meta(pos)
        local due=m:get_int("due")
        if due==0 then start(pos,p)
        elseif F.trap_ready(L.day(),due) then
            local key=m:get_string("catch")
            if (F.trap_goods[key] or key=="water_debris") and p:get_inventory():room_for_item("main",P..key) then
                p:get_inventory():add_item("main",P..key)
                m:set_int("due",0); m:set_string("catch","")
                L.add_xp(p,"fishing",8)
                update(pos)
                if L.has_profession(p,"fishing","luremaster") then start(pos,p) end
            else core.chat_send_player(p:get_player_name(),"Inventory full.") end
        else update(pos) end
        return stack
    end,
})
core.register_abm({label="Crab pot status",nodenames={"group:lc_crab_pot"},interval=5,chance=1,catch_up=false,action=update})
core.register_lbm({label="Resume crab pots",name=P.."crab_pot_load",nodenames={"group:lc_crab_pot"},run_at_every_load=true,action=update})
