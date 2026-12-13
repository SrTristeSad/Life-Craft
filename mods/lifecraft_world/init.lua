local path=core.get_modpath(core.get_current_modname())
local M=dofile(path.."/layout.lua")
dofile(path.."/nodes.lua")
local Mine=dofile(path.."/mine_layout.lua")
lifecraft_world={layout=M,mine=Mine,visual=dofile(path.."/visual_layout.lua")}
core.set_mapgen_setting("mg_name","singlenode",true)
core.set_mapgen_setting("mapgen_limit","256",true)
core.register_mapgen_script(path.."/mapgen.lua")
local function spawn(player)
    player:set_pos(M.spawn)
end
core.register_on_newplayer(spawn)
core.register_on_respawnplayer(function(player)
    spawn(player)
    return true
end)
local last={}
local timer=0
local labels={farm="Farm",town="Town",forest="Forest",field="Fields",
    beach="Beach",sea="Sea",lake="Lake",lake_shore="Lake shore",mountain="Mountain",road="Road",boundary="Regional boundary"}
core.register_globalstep(function(dt)
    timer=timer+dt
    if timer<0.5 then return end
    timer=0
    for _,p in ipairs(core.get_connected_players()) do
        local name=p:get_player_name()
        local pos=p:get_pos()
        if pos then
            if pos.x<M.min or pos.x>M.max or pos.z<M.min or pos.z>M.max or (pos.y < -45 and not Mine.level_at(pos)) then
                spawn(p)
                pos=M.spawn
            end
            local x,z=math.floor(pos.x+0.5),math.floor(pos.z+0.5)
            local floor=Mine.level_at(pos)
            local zone=floor and ("mine_"..floor) or M.zone(x,z)
            local exit=not floor and M.exit(x,z)
            local key=exit and ("exit_"..exit) or zone
            if last[name]~=key then
                last[name]=key
                if exit then
                    core.chat_send_player(name,"Regional road ("..exit.."): transport stop nearby. Use /travel to check routes.")
                elseif floor then
                    core.chat_send_player(name,"Mine floor "..floor)
                elseif labels[zone] then
                    core.chat_send_player(name,"Area: "..labels[zone])
                end
            end
        end
    end
end)
core.register_on_leaveplayer(function(p) last[p:get_player_name()]=nil end)
core.register_chatcommand("region",{
    description="Show current region and coordinates",
    func=function(name)
        local p=core.get_player_by_name(name)
        if not p then return false,"Player not connected" end
        local pos=p:get_pos()
        local x,z=math.floor(pos.x+0.5),math.floor(pos.z+0.5)
        return true,string.format("%s | X=%d Z=%d",labels[M.zone(x,z)] or "Unknown",x,z)
    end,
})

local V=lifecraft_world.visual
local decor_elapsed=0
core.register_globalstep(function(dt)
    decor_elapsed=decor_elapsed+dt
    if decor_elapsed<5 then return end
    decor_elapsed=0
    for _,p in ipairs(core.get_connected_players()) do
        local q=p:get_pos()
        if q and vector.distance(q,{x=74,y=9,z=64})<40 then
            for _,d in ipairs(V.decor) do
                local pos={x=d.x,y=9,z=d.z}
                local node=core.get_node_or_nil(pos)
                local floor=core.get_node_or_nil({x=d.x,y=8,z=d.z})
                local head=core.get_node_or_nil({x=d.x,y=10,z=d.z})
                if node and node.name=="air" and floor and floor.name=="lifecraft_world:grass"
                    and head and head.name=="air" and not core.is_protected(pos,p:get_player_name()) then
                    local clear=true
                    for _,other in ipairs(core.get_connected_players()) do
                        if other:get_pos() and vector.distance(other:get_pos(),pos)<2 then clear=false; break end
                    end
                    if clear then core.set_node(pos,{name="lifecraft_world:"..d.node}) end
                end
            end
            break
        end
    end
end)

-- Upgrade generated buildings without replacing occupied nodes, floor or saves.
local S=dofile(path.."/structures.lua")
local fixtures={}
local function fixture_key(x,y,z) return x..":"..y..":"..z end
for _,d in ipairs(S.interiors) do fixtures[fixture_key(d.x,d.y,d.z)]=d end
function lifecraft_world.install_interior(pos)
    local d=fixtures[fixture_key(pos.x,pos.y,pos.z)]
    if not d then return false end
    local below={x=d.x,y=d.y-1,z=d.z}
    local above={x=d.x,y=d.y+1,z=d.z}
    local foot=core.get_node_or_nil(pos)
    local floor=core.get_node_or_nil(below)
    local head=core.get_node_or_nil(above)
    if not foot or foot.name~="air" or not floor or floor.name~="lifecraft_world:planks"
        or not head or head.name~="air" then return false end
    if core.is_protected(pos,"") or core.is_protected(below,"") or core.is_protected(above,"") then return false end
    if #core.get_objects_inside_radius(pos,1.5)>0 then return false end
    core.set_node(pos,{name="lifecraft_world:"..d.node})
    return true
end
core.register_lbm({
    name="lifecraft_world:profession_interiors_v1",label="Install professional furniture in free interior spaces",
    nodenames={"lifecraft_world:planks"},run_at_every_load=true,
    action=function(pos)
        local key=fixture_key(pos.x,pos.y+1,pos.z)
        if fixtures[key] then
            lifecraft_world.install_interior({x=pos.x,y=pos.y+1,z=pos.z})
        end
    end,
})
