local path=core.get_modpath(core.get_current_modname())
local M=dofile(path.."/layout.lua")
dofile(path.."/nodes.lua")
dofile(path.."/slope_nodes.lua")
dofile(path.."/farmhouse_prefab_nodes.lua")
dofile(path.."/town_prefab_nodes.lua")
local Mine=dofile(path.."/mine_layout.lua")
lifecraft_world={layout=M,mine=Mine,visual=dofile(path.."/visual_layout.lua")}
core.set_mapgen_setting("mg_name","singlenode",true)
core.set_mapgen_setting("mapgen_limit","256",true)
core.register_mapgen_script(path.."/mapgen.lua")
local function spawn(player)
    player:set_pos(M.spawn)
    -- Start in the open farm forecourt, looking north toward the farmhouse.
    player:set_look_horizontal(0)
    player:set_look_vertical(.30)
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
local function any_near(players,pos,r)
    for _,p in ipairs(players) do
        local q=p:get_pos()
        if q and vector.distance(q,pos)<r then return true end
    end
    return false
end
core.register_globalstep(function(dt)
    decor_elapsed=decor_elapsed+dt
    if decor_elapsed<5 then return end
    decor_elapsed=0
    local players=core.get_connected_players()
    if #players==0 then return end
    -- Check proximity to each fixture, including outlying streets and homes.
    for _,d in ipairs(V.decor) do
        local pos={x=d.x,y=9,z=d.z}
        if any_near(players,pos,40) and not any_near(players,pos,2) then
            local node=core.get_node_or_nil(pos)
            local below={x=d.x,y=8,z=d.z}
            local above={x=d.x,y=10,z=d.z}
            local floor=core.get_node_or_nil(below)
            local head=core.get_node_or_nil(above)
            if node and node.name=="air" and floor and floor.name=="lifecraft_world:grass"
                and head and head.name=="air" and not core.is_protected(pos,"")
                and not core.is_protected(below,"") and not core.is_protected(above,"")
                and #core.get_objects_inside_radius(pos,1.5)==0 then
                core.set_node(pos,{name="lifecraft_world:"..d.node})
                if lifecraft_life and lifecraft_life.minute and lifecraft_world.refresh_light then
                    lifecraft_world.refresh_light(pos,lifecraft_life.minute())
                end
            end
        end
    end
end)

-- Upgrade generated buildings without replacing occupied nodes, floor or saves.
local S=dofile(path.."/structures.lua")
local T=dofile(path.."/terrain_surface.lua")
dofile(path.."/doors.lua")(S)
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

dofile(path.."/lighting.lua")

-- Existing worlds receive the same landmarks only on intact, empty terrain.
local K=dofile(path.."/cache_layout.lua")
local D=dofile(path.."/resources.lua")
lifecraft_world.caches=K.layout(M,D)
local fixtures_by_pos={}
local function cache_key(p) return p.x..":"..p.y..":"..p.z end
for _,site in ipairs(lifecraft_world.caches) do
    for _,d in ipairs(site.fixtures) do fixtures_by_pos[cache_key(d)]=d end
end
function lifecraft_world.install_cache_fixture(pos)
    local d=fixtures_by_pos[cache_key(pos)]
    if not d then return false end
    local floor={x=d.x,y=d.y-1,z=d.z}
    local head={x=d.x,y=d.y+1,z=d.z}
    local a,b,c=core.get_node_or_nil(pos),core.get_node_or_nil(floor),core.get_node_or_nil(head)
    if not a or a.name~="air" or not b or T.base(b.name:sub(#"lifecraft_world:"+1))~=K.floor(M,d)
        or not c or c.name~="air" then return false end
    if core.is_protected(pos,"") or core.is_protected(floor,"") or core.is_protected(head,"")
        or #core.get_objects_inside_radius(pos,1.5)>0 then return false end
    core.set_node(pos,{name="lifecraft_world:"..d.node})
    return true
end
local cache_elapsed=0
core.register_globalstep(function(dt)
    cache_elapsed=cache_elapsed+dt
    if cache_elapsed<5 then return end
    cache_elapsed=0
    local players=core.get_connected_players()
    for _,site in ipairs(lifecraft_world.caches) do
        if any_near(players,site.pos,36) then
            for _,d in ipairs(site.fixtures) do
                if not any_near(players,d,2) then lifecraft_world.install_cache_fixture(d) end
            end
        end
    end
end)

local B=dofile(path.."/landmark_layout.lua")
lifecraft_world.landmarks=B.layout(M)
-- Do not append to the existing surface cache migration list: these features
-- require coherent new terrain, and old generated mapblocks must remain intact.
lifecraft_world.exploration_sites={}
for _,site in ipairs(lifecraft_world.caches) do
    lifecraft_world.exploration_sites[#lifecraft_world.exploration_sites+1]=site
end
for _,site in ipairs(lifecraft_world.landmarks) do
    lifecraft_world.exploration_sites[#lifecraft_world.exploration_sites+1]=site
end

-- New blocks receive decorative cover; cleared vegetation does not respawn.
local G=dofile(path.."/vegetation_layout.lua")
lifecraft_world.vegetation={rules=G,at=G.make(M,D,lifecraft_world.caches,lifecraft_world.landmarks)}
local Q=dofile(path.."/slope_rules.lua")
lifecraft_world.slope_rules=Q
lifecraft_world.slope_at=Q.make(M,S,T,D,G,lifecraft_world.vegetation.at,
    lifecraft_world.caches,lifecraft_world.landmarks,Mine)
-- Only retrofit an intact, empty and unprotected natural surface.
-- The surrounding loaded columns must still match the original height map.
function lifecraft_world.upgrade_slope_cell(pos)
    if pos.y<2 or pos.y>40 then return false end
    local n=core.get_node_or_nil(pos)
    if not n then return false end
    local base=n.name:match("^lifecraft_world:(.+)$")
    if base~="grass" and base~="stone" then return false end
    local h=M.height(pos.x,pos.z)
    if pos.y~=h or T.surface(M,pos.x,pos.z,h)~=base then return false end
    local target=lifecraft_world.slope_at(pos.x,pos.z,h,base)
    if not target then return false end
    local above={x=pos.x,y=pos.y+1,z=pos.z}
    local air=core.get_node_or_nil(above)
    if not air or air.name~="air" or core.is_protected(pos,"") or core.is_protected(above,"") then return false end
    for dz=-1,1 do for dx=-1,1 do
        if dx~=0 or dz~=0 then
            local x,z=pos.x+dx,pos.z+dz
            local y=M.height(x,z)
            local q={x=x,y=y,z=z}
            local floor=core.get_node_or_nil(q)
            local head=core.get_node_or_nil({x=x,y=y+1,z=z})
            local short=floor and floor.name:match("^lifecraft_world:(.+)$")
            if not short or Q.base(short)~=T.surface(M,x,z,y) or not head
                or head.name=="ignore" or core.is_protected(q,"") then return false end
        end
    end end
    for _,obj in ipairs(core.get_objects_inside_radius(above,1.2)) do
        local props=obj:get_properties()
        if obj:is_player() or props and props.physical then return false end
    end
    core.swap_node(pos,{name="lifecraft_world:"..target,param2=n.param2})
    return true
end
core.register_lbm({
    name="lifecraft_world:natural_slopes_v1",label="Smooth intact natural hillsides",
    nodenames={"lifecraft_world:grass","lifecraft_world:stone"},run_at_every_load=false,
    action=lifecraft_world.upgrade_slope_cell,
})
function lifecraft_world.refresh_vegetation(pos,season)
    local n=core.get_node_or_nil(pos)
    if not n then return false end
    local short=n.name:match("^lifecraft_world:(.+)$")
    local kind=short and G.parse(short)
    local target=kind and G.name(kind,season)
    if not target or short==target then return false end
    core.swap_node(pos,{name="lifecraft_world:"..target,param2=n.param2})
    return true
end
-- Rotate intact original cover, never restore removed plants.
function lifecraft_world.upgrade_cover_rotation(pos)
 local n=core.get_node_or_nil(pos)
 if not n or core.is_protected(pos,"") then return false end
 local short=n.name:match("^lifecraft_world:(.+)$")
 local kind=short and G.parse(short)
 if not kind or lifecraft_world.vegetation.at(pos.x,pos.z)~=kind
     or pos.y~=M.height(pos.x,pos.z)+1 then return false end
 local rotation=G.rotation(M,pos.x,pos.z)
 if n.param2==rotation then return false end
 core.swap_node(pos,{name=n.name,param1=n.param1,param2=rotation})
 return true
end
core.register_lbm({name="lifecraft_world:sculpted_cover_v1",label="Rotate intact decorative vegetation",
 nodenames={"group:lc_wild_vegetation"},run_at_every_load=false,action=lifecraft_world.upgrade_cover_rotation})
local function refresh_vegetation(pos)
    if lifecraft_life and lifecraft_life.season then lifecraft_world.refresh_vegetation(pos,lifecraft_life.season()) end
end
core.register_abm({label="Seasonal ground cover",nodenames={"group:lc_wild_vegetation"},
    interval=10,chance=2,catch_up=false,action=refresh_vegetation})
core.register_lbm({name="lifecraft_world:seasonal_cover_v1",label="Refresh loaded ground cover",
    nodenames={"group:lc_wild_vegetation"},run_at_every_load=true,action=refresh_vegetation})

-- Migrate only original town roof/wall nodes at their declared positions.
-- Preserve protected positions and do not place anything in existing air.
core.register_lbm({
    name="lifecraft_world:town_architecture_v1",label="Update intact town roof and doorway finishes",
    nodenames={"lifecraft_world:roof_red","lifecraft_world:roof_dark","lifecraft_world:planks","lifecraft_world:plaster","lifecraft_world:stone_brick"},
    run_at_every_load=false,
    action=function(pos,node)
        if core.is_protected(pos,"") then return end
        local short=node.name:sub(#"lifecraft_world:"+1)
        local target=S.architecture_at(pos.x,pos.y,pos.z,short)
        if target~=short then core.swap_node(pos,{name="lifecraft_world:"..target,param2=node.param2}) end
    end,
})

-- Existing coast/lake terrain is upgraded only where original sand remains
-- at the declared surface. No new blocks are placed; protected nodes stay intact.
core.register_lbm({
    name="lifecraft_world:shore_surface_v1",label="Update original shoreline surface",
    nodenames={"lifecraft_world:sand"},run_at_every_load=false,
    action=function(pos,node)
        local zone=M.zone(pos.x,pos.z)
        if zone~="beach" and zone~="lake_shore" then return end
        if pos.y~=M.height(pos.x,pos.z) or core.is_protected(pos,"") then return end
        local target=T.surface(M,pos.x,pos.z,pos.y,zone)
        if T.base(target)=="sand" and target~="sand" then
            core.swap_node(pos,{name="lifecraft_world:"..target,param2=node.param2})
        end
    end,
})

-- Retrofit only an original matching architectural node, never air, glass,
-- furnishings, player-built pieces, or protected positions.
function lifecraft_world.upgrade_farmhouse_cell(pos)
    local h=S.plot("farmhouse")
    if pos.x<h.x-1 or pos.x>h.x+h.w or pos.z<h.z-1 or pos.z>h.z+h.d then return false end
    local node=core.get_node_or_nil(pos)
    if not node or core.is_protected(pos,"") then return false end
    local base=node.name:match("^lifecraft_world:(.+)$")
    if not base or S.house_node(h,pos.x,pos.y,pos.z)~=base then return false end
    local target=S.architecture(h,pos.x,pos.y,pos.z,base)
    if target==base then return false end
    core.swap_node(pos,{name="lifecraft_world:"..target,param2=node.param2})
    return true
end
core.register_lbm({
    name="lifecraft_world:farmhouse_prefab_v1",label="Upgrade original farmhouse architecture",
    nodenames={"lifecraft_world:planks","lifecraft_world:trunk","lifecraft_world:roof_red"},
    run_at_every_load=false,action=lifecraft_world.upgrade_farmhouse_cell,
})

-- Upgrade loaded commercial facades without changing air, furniture, doors,
-- windows, protected cells, or player-built nodes.
function lifecraft_world.upgrade_town_prefab_cell(pos)
    local n=core.get_node_or_nil(pos)
    if not n or core.is_protected(pos,"") then return false end
    local base=n.name:match("^lifecraft_world:(.+)$")
    local target=base and S.town_upgrade_at(pos.x,pos.y,pos.z,base)
    if not target then return false end
    core.swap_node(pos,{name="lifecraft_world:"..target,param2=n.param2})
    return true
end
local town_migration_nodes={"lifecraft_world:trunk"}
local town_migration_seen={trunk=true}
for _,d in pairs(S.town_prefab.defs) do
    for _,name in ipairs({d.base,d.old}) do
        if not town_migration_seen[name] then
            town_migration_seen[name]=true
            town_migration_nodes[#town_migration_nodes+1]="lifecraft_world:"..name
        end
    end
end
core.register_lbm({
    name="lifecraft_world:town_prefabs_v2",label="Upgrade intact town architecture",
    nodenames=town_migration_nodes,run_at_every_load=false,action=lifecraft_world.upgrade_town_prefab_cell,
})

-- Migrate only a matching natural trunk, never a structural timber.
core.register_lbm({
    name="lifecraft_world:organic_trunk_v1",label="Upgrade natural tree trunks",
    nodenames={"lifecraft_world:trunk"},run_at_every_load=false,
    action=function(pos,node)
        local target=lifecraft_world.visual.trunk_at(M,pos.x,pos.y,pos.z)
        if target and not core.is_protected(pos,"") then
            core.swap_node(pos,{name="lifecraft_world:"..target,param2=node.param2})
        end
    end,
})
