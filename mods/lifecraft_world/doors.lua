return function(S)
local W=lifecraft_world
local D=dofile(core.get_modpath("lifecraft_world").."/door_rules.lua")
local prefix="lifecraft_world:"
local function state_at(pos)
    local node=core.get_node_or_nil(pos)
    if not node then return end
    local state,half=D.decode(node.name:match("^lifecraft_world:(.+)$"))
    if not state then return end
    local lower=D.lower(pos,half)
    local upper=D.upper(lower)
    local a,b=core.get_node_or_nil(lower),core.get_node_or_nil(upper)
    if not a or not b or a.name~=prefix..D.name(state,"lower") or b.name~=prefix..D.name(state,"upper") then return end
    return state,lower,upper
end
local function allowed(lower,upper,name)
    return not core.is_protected(lower,name or "") and not core.is_protected(upper,name or "")
end
local function occupied(lower)
    for _,obj in ipairs(core.get_objects_inside_radius({x=lower.x,y=lower.y+.4,z=lower.z},2.5)) do
        if D.occupied(lower,obj:get_pos()) then return true end
    end
    return false
end
local function set_state(lower,upper,state,timeout)
    core.swap_node(upper,{name=prefix..D.name(state,"upper")})
    core.swap_node(lower,{name=prefix..D.name(state,"lower")})
    local timer=core.get_node_timer(lower)
    if timeout then timer:start(timeout) else timer:stop() end
end
local function timer(pos)
    local state,lower,upper=state_at(pos)
    if not state or state=="closed" then return false end
    if not allowed(lower,upper,"") then
        if state=="opening" or state=="closing" then set_state(lower,upper,"open",nil) end
        return false
    end
    local next_state,timeout=D.next(state,occupied(lower))
    set_state(lower,upper,next_state,timeout)
    return false
end
function W.door_can_pass(pos)
    local state,lower,upper=state_at(pos)
    return state~=nil and (state~="closed" or allowed(lower,upper,""))
end
function W.open_door_for_npc(pos)
    local state,lower,upper=state_at(pos)
    if not state then return false end
    if not allowed(lower,upper,"") then return state~="closed" end
    if state=="closed" or state=="closing" then set_state(lower,upper,"opening",.15)
    elseif state=="open" then core.get_node_timer(lower):start(5) end
    return true
end
local function click(pos,node,p,stack)
    if not p or not p:is_player() or not p:get_pos() or vector.distance(p:get_pos(),pos)>4 then return stack end
    local state,lower,upper=state_at(pos)
    if not state or not allowed(lower,upper,p:get_player_name()) then return stack end
    if state=="closed" or state=="closing" then set_state(lower,upper,"opening",.15)
    elseif not occupied(lower) then set_state(lower,upper,"closing",.15)
    else core.chat_send_player(p:get_player_name(),"Doorway occupied.") end
    return stack
end
local colors={{154,105,63},{111,74,43},{190,142,86},{219,179,78}}
local pixels={}
for y=1,8 do for _,c in ipairs(colors) do for x=1,4 do pixels[#pixels+1]=string.char(c[1],c[2],c[3],255) end end end
local palette="[png:"..core.encode_base64(core.encode_png(16,8,table.concat(pixels)))
for _,state in ipairs(D.states) do for _,half in ipairs(D.halves) do
    local pose=state=="closed" and "closed" or state=="open" and "open" or "swing"
    local box=state=="closed" and {-.5,-.5,-.48,.5,.5,-.38}
        or state=="open" and {-.49,-.5,-.49,-.36,.5,.49} or {-.5,-.5,-.5,.3,.5,.3}
    core.register_node(prefix..D.name(state,half),{
        description="Wooden door",drawtype="mesh",mesh="lc_door_"..pose.."_"..half..".obj",
        tiles={palette},paramtype="light",sunlight_propagates=state~="closed",
        walkable=state=="closed",diggable=false,buildable_to=false,
        selection_box={type="fixed",fixed=box},collision_box={type="fixed",fixed=box},
        groups={not_in_creative_inventory=1,lc_fixed_door=1},
        on_rightclick=click,on_timer=half=="lower" and timer or nil,
    })
end end
core.register_lbm({
    name=prefix.."resume_fixed_doors_v1",label="Resume fixed door timers",
    nodenames={prefix.."door_opening_lower",prefix.."door_open_lower",prefix.."door_closing_lower"},
    run_at_every_load=true,
    action=function(pos)
        local state,lower=state_at(pos)
        if state then
            local t=core.get_node_timer(lower)
            if not t:is_started() then t:start(state=="open" and 5 or .15) end
        end
    end,
})
-- Migrate only intact, unprotected, empty original entrances.
local function intact(d)
    local lower={x=d.x,y=d.y,z=d.z}
    local upper=D.upper(lower)
    local floor={x=d.x,y=d.y-1,z=d.z}
    local top={x=d.x,y=d.y+2,z=d.z}
    local function is(q,base)
        local n=core.get_node_or_nil(q)
        return n and (n.name==prefix..base or n.name==prefix..S.architecture_at(q.x,q.y,q.z,base))
    end
    local a,b=core.get_node_or_nil(lower),core.get_node_or_nil(upper)
    if not a or not b or a.name~="air" or b.name~="air" or not is(floor,"planks") or not is(top,d.wall) then return end
    for _,dx in ipairs({-1,1}) do for dy=0,1 do
        if not is({x=d.x+dx,y=d.y+dy,z=d.z},d.wall) then return end
    end end
    if not allowed(lower,upper,"") or core.is_protected(floor,"") or occupied(lower) then return end
    core.set_node(lower,{name=prefix.."door_closed_lower"})
    core.set_node(upper,{name=prefix.."door_closed_upper"})
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<4 then return end
    elapsed=0
    local players=core.get_connected_players()
    for _,d in ipairs(S.doors) do for _,p in ipairs(players) do
        local q=p:get_pos()
        if q and vector.distance(q,d)<28 then intact(d); break end
    end end
end)
end
