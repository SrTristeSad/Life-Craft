-- All assets are original procedural Ogg Vorbis files in sounds/.
local L=lifecraft_life
local A=dofile(core.get_modpath("lifecraft_life").."/audio_rules.lua")
local M=lifecraft_world.layout
local states={}
local function volume(p,channel)
    return A.volume(p:get_meta():get_string("lc_audio_"..channel),A.defaults[channel]) or A.defaults[channel]
end
local function connected(p)
    return p and p:is_player() and core.get_player_by_name(p:get_player_name())==p
end
local function play(p,channel,name,gain,pos)
    if not connected(p) or not A.known[name] then return end
    local v=volume(p,channel)/100
    if v<=0 then return end
    local spec={name="lifecraft_"..name,gain=math.min(1,math.max(0,gain*v)),pitch=0.94+math.random()*0.12}
    local params={to_player=p:get_player_name()}
    if pos then params.pos=pos; params.max_hear_distance=24 end
    core.sound_play(spec,params,true)
end
function L.sound_effect(p,name,gain,pos)
    play(p,"effects",name,gain or 0.4,pos)
end
function L.sound_ambience(p,name,gain,pos)
    play(p,"ambience",name,gain or 0.2,pos)
end
local function stop_loop(s)
    if s.handle~=nil then core.sound_stop(s.handle); s.handle=nil end
    s.loop_gain=nil
end
local function outdoors(pos)
    if pos.y<0 then return false end
    local x,z=math.floor(pos.x+0.5),math.floor(pos.z+0.5)
    local y=math.floor(pos.y+0.5)
    for dy=2,12 do
        local n=core.get_node_or_nil({x=x,y=y+dy,z=z})
        if not n or n.name=="ignore" then return false end
        local def=core.registered_nodes[n.name]
        if def and def.walkable then return false end
    end
    return true
end
local function step(p,s,q)
    if not s.pos then s.pos=vector.new(q); return end
    local dx,dz=q.x-s.pos.x,q.z-s.pos.z
    local dy=q.y-s.pos.y
    s.pos=vector.new(q)
    local floor=core.get_node_or_nil(vector.round({x=q.x,y=q.y-0.25,z=q.z}))
    local def=floor and core.registered_nodes[floor.name]
    local grounded=def and def.walkable and math.abs(dy)<0.25
    local should
    s.distance,should=A.step_progress(s.distance or 0,dx,dz,grounded,p:get_attach()~=nil)
    if should then play(p,"effects",A.footstep(floor.name),0.25) end
end
local function background(p,s,q,dt)
    s.check=(s.check or 0)-dt
    if s.check>0 then return end
    s.check=1
    local zone=M.zone(math.floor(q.x+0.5),math.floor(q.z+0.5))
    local weather=L.weather_rules.kind(L.day())
    local desired=A.ambience(zone,weather,L.minute(),outdoors(q),lifecraft_world.mine.level_at(q)~=nil)
    local gain=volume(p,"ambience")/100
    if desired~=s.ambient then
        stop_loop(s)
        s.ambient=desired
        s.next_ambient=0
    end
    if desired=="rain" and gain>0 then
        local target=gain*(weather=="storm" and 0.28 or 0.18)
        if s.handle==nil or s.loop_gain~=target then
            stop_loop(s)
            s.handle=core.sound_play({name="lifecraft_rain",gain=target},
                {to_player=p:get_player_name(),loop=true},false)
            s.loop_gain=target
        end
    else
        stop_loop(s)
        s.next_ambient=(s.next_ambient or 0)-1
        if desired and desired~="rain" and gain>0 and s.next_ambient<=0 then
            play(p,"ambience",desired,desired=="water" and 0.16 or 0.20)
            s.next_ambient=math.random(5,12)
        end
    end
    -- Bound animal/work ambience to one nearby source per interval.
    s.next_activity=(s.next_activity or 0)-1
    if s.next_activity<=0 and gain>0 then
        s.next_activity=math.random(5,10)
        local best,sound,distance
        local function consider(obj,key)
            local pos=obj and obj:get_pos()
            if not key or not pos then return end
            local d=vector.distance(q,pos)
            if d<=14 and (not distance or d<distance) then best,sound,distance=pos,key,d end
        end
        if lifecraft_animals then
            for id,obj in pairs(lifecraft_animals.active) do
                local kind=id:match(":([a-z]+):%d+$")
                consider(obj,A.animal(kind))
            end
        end
        if lifecraft_npcs then
            for id,obj in pairs(lifecraft_npcs.active) do
                local ent=obj and obj:get_pos() and obj:get_luaentity()
                if ent and ent.status=="Working" then consider(obj,A.work(id)) end
            end
        end
        if sound then play(p,"ambience",sound,0.28,best) end
    end
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<0.12 then return end
    local tick=elapsed; elapsed=0
    for _,p in ipairs(core.get_connected_players()) do
        local name=p:get_player_name()
        local s=states[name] or {}
        states[name]=s
        local q=p:get_pos()
        if q then step(p,s,q); background(p,s,q,tick) end
    end
end)
core.register_on_leaveplayer(function(p)
    local name=p:get_player_name()
    if states[name] then stop_loop(states[name]); states[name]=nil end
end)
core.register_on_respawnplayer(function(p)
    local s=states[p:get_player_name()]
    if s then stop_loop(s); s.pos=nil; s.distance=0; s.check=0; s.ambient=nil end
end)
core.register_chatcommand("audio",{
    params="[effects|ambience] [0-100] | mute | reset",
    description="Set personal Life Craft audio volume",
    func=function(name,param)
        local p=core.get_player_by_name(name)
        if not p then return false,"Not connected." end
        local channel,value=param:match("^(%a+)%s+(%d+)$")
        local meta=p:get_meta()
        if param=="mute" or param=="reset" then
            for k,v in pairs(A.defaults) do meta:set_int("lc_audio_"..k,param=="mute" and 0 or v) end
        elseif param~="" then
            local n=A.defaults[channel] and A.volume(value,A.defaults[channel])
            if n==nil then return false,"Usage: /audio effects 0-100 | ambience 0-100 | mute | reset" end
            meta:set_int("lc_audio_"..channel,n)
        end
        local s=states[name]
        if s then stop_loop(s); s.check=0 end
        return true,"Effects: "..volume(p,"effects").."% | Ambience: "..volume(p,"ambience").."% | /audio effects 0-100 or /audio ambience 0-100"
    end,
})
