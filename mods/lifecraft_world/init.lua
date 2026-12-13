local path=core.get_modpath(core.get_current_modname())
local M=dofile(path.."/layout.lua")
dofile(path.."/nodes.lua")
local Mine=dofile(path.."/mine_layout.lua")
lifecraft_world={layout=M,mine=Mine}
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
