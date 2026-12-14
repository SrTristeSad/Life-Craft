-- Craftable doors reuse the fixed town door geometry and state rules.
-- Unlike public doors they remain open until their owner closes them.
local L=lifecraft_life
local D=dofile(core.get_modpath("lifecraft_world").."/door_rules.lua")
local P="lifecraft_life:"
local item=P.."build_door"
local function name(state,half) return P.."build_"..D.name(state,half) end
local function decode(n)
    local suffix=n and n:match("^lifecraft_life:build_(door_.+)$")
    return D.decode(suffix)
end
local function pair(pos)
    local n=core.get_node_or_nil(pos)
    if not n then return end
    local state,half=decode(n.name)
    if not state then return end
    local lower=D.lower(pos,half)
    local upper=D.upper(lower)
    local a,b=core.get_node_or_nil(lower),core.get_node_or_nil(upper)
    if not a or not b or a.name~=name(state,"lower") or b.name~=name(state,"upper")
        or a.param2~=b.param2 then return end
    local owner=core.get_meta(lower):get_string("owner")
    if owner=="" or core.get_meta(upper):get_string("owner")~=owner then return end
    return state,lower,upper,owner,a.param2
end
local function access(p,lower,upper,owner)
    return p and p:is_player() and p:get_pos() and p:get_player_name()==owner
        and vector.distance(p:get_pos(),lower)<=6
        and L.is_build_site(lower) and L.is_build_site(upper)
        and not core.is_protected(lower,owner) and not core.is_protected(upper,owner)
end
local function occupied(lower)
    for _,obj in ipairs(core.get_objects_inside_radius({x=lower.x,y=lower.y+.4,z=lower.z},2.5)) do
        local e=obj:get_luaentity()
        if (not e or (e.name~=P.."build_preview_marker" and e.name~=P.."garden_bird"))
            and D.occupied(lower,obj:get_pos()) then return true end
    end
    return false
end
local function change(lower,upper,state,rotation,delay)
    core.swap_node(upper,{name=name(state,"upper"),param2=rotation})
    core.swap_node(lower,{name=name(state,"lower"),param2=rotation})
    local t=core.get_node_timer(lower)
    if delay then t:start(delay) else t:stop() end
end
function L.place_custom_door(stack,p,pos)
    -- Recheck the entire footprint even when called outside the normal preview.
    local floor={x=pos.x,y=pos.y-1,z=pos.z}
    if stack:get_name()~=item or not L.check_build_placement(stack,p,{type="node",under=floor,above=pos}) then return stack end
    local upper=D.upper(pos)
    local rotation=L.build_rotation(p)
    local owner=p:get_player_name()
    core.set_node(pos,{name=name("closed","lower"),param2=rotation})
    core.set_node(upper,{name=name("closed","upper"),param2=rotation})
    core.get_meta(pos):set_string("owner",owner)
    core.get_meta(upper):set_string("owner",owner)
    stack:take_item(1)
    if L.sound_effect then L.sound_effect(p,"wood",.28,pos) end
    return stack
end
function L.toggle_custom_door(pos,p)
    local state,lower,upper,owner,rotation=pair(pos)
    if not state or not access(p,lower,upper,owner) then return false end
    if state=="closed" or state=="closing" then
        change(lower,upper,"opening",rotation,.15)
    elseif state=="open" then
        if occupied(lower) then return false end
        change(lower,upper,"closing",rotation,.15)
    else return false end
    if L.sound_effect then L.sound_effect(p,"wood",.22,lower) end
    return true
end
local function timer(pos)
    local state,lower,upper,owner,rotation=pair(pos)
    if not state then
        local other=core.get_node_or_nil(D.upper(pos))
        return not other or other.name=="ignore"
    end
    if state~="opening" and state~="closing" then return false end
    -- Finish opening even if protection changed; never close onto an occupant.
    local blocked=occupied(lower) or core.is_protected(lower,owner) or core.is_protected(upper,owner)
    local next_state=D.next(state,blocked)
    change(lower,upper,next_state,rotation,nil)
    return false
end
local function can_dig(pos,p)
    local state,lower,upper,owner=pair(pos)
    return state~=nil and access(p,lower,upper,owner)
end
function L.remove_custom_door(pos,p)
    local state,lower,upper,owner=pair(pos)
    if not state or not access(p,lower,upper,owner) then return false end
    local inv=p:get_inventory()
    if not inv or not inv:room_for_item("main",item) then
        if L.notify then L.notify(p,"building_invalid","Inventory full.") end
        return false
    end
    -- Both halves are removed in one callback. Only one item is recovered.
    core.get_node_timer(lower):stop()
    core.remove_node(upper)
    core.remove_node(lower)
    inv:add_item("main",item)
    return true
end
local colors={{154,105,63},{111,74,43},{190,142,86},{219,179,78}}
local data={}
for y=1,8 do for _,c in ipairs(colors) do for x=1,4 do
    data[#data+1]=string.char(c[1],c[2],c[3],255)
end end end
local palette="[png:"..core.encode_base64(core.encode_png(16,8,table.concat(data)))
local icon={}
for y=0,15 do for x=0,15 do
    local c
    if x>=3 and x<=12 and y>=1 and y<=14 then
        c=(x==3 or x==12 or y==1 or y==14 or y==7) and colors[2] or (x==10 and y==9) and colors[4] or colors[x%2==0 and 1 or 3]
    end
    icon[#icon+1]=c and string.char(c[1],c[2],c[3],255) or string.char(0,0,0,0)
end end
core.register_craftitem(item,{
    description="Wooden door",inventory_image="[png:"..core.encode_base64(core.encode_png(16,16,table.concat(icon))),
    range=5,on_place=L.place_building_piece,
})
for _,state in ipairs(D.states) do for _,half in ipairs(D.halves) do
    local pose=state=="closed" and "closed" or state=="open" and "open" or "swing"
    local box=state=="closed" and {-.5,-.5,-.48,.5,.5,-.38}
        or state=="open" and {-.49,-.5,-.49,-.36,.5,.49} or {-.5,-.5,-.5,.3,.5,.3}
    core.register_node(name(state,half),{
        description="Wooden door",drawtype="mesh",mesh="lc_door_"..pose.."_"..half..".obj",tiles={palette},
        paramtype="light",paramtype2="facedir",sunlight_propagates=state~="closed",
        walkable=state=="closed",buildable_to=false,diggable=true,
        selection_box={type="fixed",fixed=box},collision_box={type="fixed",fixed=box},
        groups={dig_immediate=3,lc_custom_door=1,not_in_creative_inventory=1},
        drop="",node_dig_prediction="",node_placement_prediction="",
        can_dig=can_dig,on_dig=function(pos,node,p) L.remove_custom_door(pos,p) end,
        on_rightclick=function(pos,node,p,stack) L.toggle_custom_door(pos,p); return stack end,
        on_timer=half=="lower" and timer or nil,
    })
end end
core.register_lbm({
    name=P.."resume_custom_doors_v1",label="Resume interrupted owned door transitions",
    nodenames={name("opening","lower"),name("closing","lower"),name("opening","upper"),name("closing","upper")},
    run_at_every_load=true,
    action=function(pos,node)
        local state,half=decode(node.name)
        local lower=D.lower(pos,half)
        local n=core.get_node_or_nil(lower)
        if n and n.name==name(state,"lower") then
            local t=core.get_node_timer(lower)
            if not t:is_started() then t:start(.15) end
        end
    end,
})
