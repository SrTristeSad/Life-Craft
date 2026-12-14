local L=lifecraft_life
local W=L.weather_rules
local prefix="lifecraft_world:"
local V=lifecraft_world.visual
local M=lifecraft_world.layout
local function update_leaf(pos,node)
    local kind=node.name:match("^lifecraft_world:leaves_([a-z]+)_%d$")
    if not kind then kind=V.owner(M,pos.x,pos.y,pos.z) end
    local target=prefix..V.leaf(kind,L.season())
    if node.name~=target then core.swap_node(pos,{name=target,param2=node.param2}) end
end
core.register_abm({label="Seasonal foliage",nodenames={"group:leaves"},interval=15,chance=3,catch_up=false,action=update_leaf})
core.register_lbm({label="Refresh seasonal foliage",name="lifecraft_life:seasonal_foliage",nodenames={"group:leaves"},run_at_every_load=true,action=update_leaf})
local function texture(r,g,b,a)
    return "[png:"..core.encode_base64(core.encode_png(2,2,string.rep(string.char(r,g,b,a),4)))
end
local rain=texture(158,194,219,170)
local snow=texture(245,249,255,235)
local elapsed=0
local function open_sky(pos)
    local y=math.floor(pos.y+0.5)
    for k=y+2,math.max(y+2,45) do
        local n=core.get_node_or_nil({x=math.floor(pos.x+0.5),y=k,z=math.floor(pos.z+0.5)})
        if not n or n.name~="air" then return false end
    end
    return true
end
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<0.8 then return end
    elapsed=0
    local kind=W.kind(L.day())
    if kind=="sun" then return end
    for _,p in ipairs(core.get_connected_players()) do
        local q=p:get_pos()
        if q and q.y>=0 and open_sky(q) then
            local falling=kind=="snow"
            local factor=L.atmosphere_rules and L.atmosphere_profile and L.atmosphere_rules.particle_factor(L.atmosphere_profile(p)) or 1
            core.add_particlespawner({
                amount=math.max(1,math.floor((falling and 28 or kind=="storm" and 100 or 65)*factor)),time=0.8,
                minpos={x=q.x-7,y=q.y+5,z=q.z-7},maxpos={x=q.x+7,y=q.y+9,z=q.z+7},
                minvel={x=-0.5,y=falling and -2 or -12,z=-0.5},maxvel={x=0.5,y=falling and -0.8 or -8,z=0.5},
                minacc={x=0,y=0,z=0},maxacc={x=0,y=0,z=0},
                minexptime=0.5,maxexptime=falling and 4 or 1.4,minsize=falling and 1 or 0.8,maxsize=falling and 2 or 1.5,
                collisiondetection=true,collision_removal=true,vertical=not falling,
                texture=falling and snow or rain,playername=p:get_player_name(),
            })
        end
    end
end)
core.register_chatcommand("weather",{description="Show today's weather and tomorrow's forecast",func=function()
    return true,"Today: "..W.labels[W.kind(L.day())].." | Tomorrow: "..W.labels[W.kind(L.day()+1)]
end})
