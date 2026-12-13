-- Scheduled lighting only changes the on/off variant of existing fixed lamps.
local W=lifecraft_world
local R=dofile(core.get_modpath("lifecraft_world").."/lighting_rules.lua")
local prefix="lifecraft_world:"
W.lighting_rules=R
function W.refresh_light(pos,minute)
    local node=core.get_node_or_nil(pos)
    if not node then return false end
    local short=node.name:match("^lifecraft_world:(.+)$")
    if not short then return false end
    local target=R.target(short,minute)
    if not target or target==short then return false end
    core.swap_node(pos,{name=prefix..target,param2=node.param2})
    return true
end
local names={}
for _,d in pairs(R.kinds) do
    names[#names+1]=prefix..d.on
    names[#names+1]=prefix..d.off
end
local function sync(pos)
    local L=lifecraft_life
    if L and L.minute then W.refresh_light(pos,L.minute()) end
end
core.register_abm({
    label="Town day/night lamps",nodenames=names,interval=2,chance=1,catch_up=false,
    action=sync,
})
core.register_lbm({
    name=prefix.."sync_lamps_v1",label="Synchronize loaded town lamps",
    nodenames=names,run_at_every_load=true,action=sync,
})
