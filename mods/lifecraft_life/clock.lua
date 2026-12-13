local L=lifecraft_life
local R=L.rules
local storage=core.get_mod_storage()
local day=math.max(1,storage:get_int("day"))
local minute=storage:get_string("minute")=="" and 360 or storage:get_int("minute")
if minute<360 or minute>=1560 then minute=360 end
local accumulator=0
local hud={}
local function sync()
    storage:set_int("day",day)
    storage:set_int("minute",minute)
    core.set_timeofday((minute%1440)/1440)
end
function L.day() return day end
function L.minute() return minute end
function L.season() local _,s=R.date(day); return s end
function L.energy(p)
    local m=p:get_meta()
    if m:get_string("lc_energy")=="" then m:set_int("lc_energy",R.max_energy) end
    return m:get_int("lc_energy")
end
local function refresh(p)
    local id=hud[p:get_player_name()]
    if not id then return end
    local y,s,d=R.date(day)
    p:hud_change(id,"text",string.format("%s %d | Year %d | %s | %s\nEnergy: %d / %d | Gold: %d",
        R.seasons[s],d,y,R.time(minute),L.weather_rules.labels[L.weather_rules.kind(day)],L.energy(p),R.max_energy,L.gold and L.gold(p) or 0))
end
L.refresh_hud=refresh
function L.spend(p,n)
    local energy=L.energy(p)
    if energy<n then
        core.chat_send_player(p:get_player_name(),"Too tired. Rest at the farmhouse.")
        return false
    end
    p:get_meta():set_int("lc_energy",energy-n)
    refresh(p)
    return true
end
function L.restore_energy(p,amount)
    local before=L.energy(p)
    local after=math.min(R.max_energy,before+math.max(0,amount))
    p:get_meta():set_int("lc_energy",after)
    refresh(p)
    return after-before
end
local function restore(p)
    p:get_meta():set_int("lc_energy",R.max_energy)
    p:get_meta():set_int("lc_rest_day",day)
end
local function newday()
    for _,p in ipairs(core.get_connected_players()) do
        restore(p)
        refresh(p)
    end
end
function L.sleep(p)
    local pos=p:get_pos()
    if not pos or (not (pos.x>=-124 and pos.x<=-112 and pos.z>=32 and pos.z<=42 and pos.y>=8 and pos.y<=14) and not (L.in_house_extension and L.in_house_extension(pos))) then
        return false,"Sleep inside your farmhouse."
    end
    if #core.get_connected_players()>1 then return false,"Shared-world sleep is not implemented; wait for dawn." end
    day=day+1
    minute=360
    accumulator=0
    sync()
    newday()
    return true,"A new day begins."
end
sync()
core.register_globalstep(function(dt)
    if #core.get_connected_players()==0 then return end
    accumulator=accumulator+dt
    while accumulator>=R.step_seconds do
        accumulator=accumulator-R.step_seconds
        local rolled
        day,minute,rolled=R.tick(day,minute)
        sync()
        if rolled then newday() end
        for _,p in ipairs(core.get_connected_players()) do refresh(p) end
    end
end)
core.register_on_joinplayer(function(p)
    if p:get_meta():get_int("lc_rest_day")<day then restore(p) end
    hud[p:get_player_name()]=p:hud_add({
        hud_elem_type="text",position={x=1,y=0},alignment={x=-1,y=1},
        offset={x=-20,y=20},number=0xFFFFFF,text="",scale={x=100,y=40},
    })
    refresh(p)
end)
core.register_on_leaveplayer(function(p) hud[p:get_player_name()]=nil end)
core.register_chatcommand("sleep",{
    description="Sleep in the farmhouse and advance to the next day",
    func=function(name)
        local p=core.get_player_by_name(name)
        if not p then return false,"Player not found" end
        return L.sleep(p)
    end,
})
