local L=lifecraft_life
local A=dofile(core.get_modpath("lifecraft_life").."/atmosphere_rules.lua")
L.atmosphere_rules=A
local active={}
local function preference(p)
    return A.profile(p:get_meta():get_string("lc_atmosphere"))
end
function L.atmosphere_profile(p) return preference(p) end
local function update(p)
    local pos=p:get_pos()
    if not pos then return end
    local name=p:get_player_name()
    local profile=preference(p)
    local season=L.season()
    local weather=L.weather_rules.kind(L.day())
    local underground=lifecraft_world.mine.level_at(pos)~=nil or pos.y<0
    local key=profile..":"..season..":"..weather..":"..tostring(underground)
    if active[name]==key then return end
    if profile=="off" then
        if active[name] then
            p:set_sky()
            if p.set_clouds then p:set_clouds() end
            if p.set_sun then p:set_sun() end
            if p.set_moon then p:set_moon() end
            if p.set_stars then p:set_stars() end
            if p.set_lighting then p:set_lighting(nil) end
        end
    else
        local d=A.scene(profile,season,weather,underground)
        if p.set_sun then
            p:set_sky(d.sky)
            p:set_sun(d.sun)
            p:set_moon(d.moon)
            p:set_stars(d.stars)
            p:set_clouds(d.cloud)
        end
        if p.set_lighting then p:set_lighting(d.lighting) end
    end
    active[name]=key
end
core.register_on_joinplayer(update)
core.register_on_leaveplayer(function(p) active[p:get_player_name()]=nil end)
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<1 then return end
    elapsed=0
    for _,p in ipairs(core.get_connected_players()) do update(p) end
end)
core.register_chatcommand("atmosphere",{
    params="low | normal | high | off",
    description="Set personal sky, weather and lighting presentation",
    func=function(name,param)
        local p=core.get_player_by_name(name)
        if not p then return false,"Player not connected." end
        if param=="" then return true,"Atmosphere: "..preference(p).." | low, normal, high, off" end
        if param~="off" and not A.profiles[param] then return false,"Usage: /atmosphere low | normal | high | off" end
        p:get_meta():set_string("lc_atmosphere",param)
        update(p)
        return true,"Atmosphere: "..param..". Shadows and bloom require enabled client effects."
    end,
})
