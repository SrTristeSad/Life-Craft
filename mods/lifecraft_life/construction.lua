local L=lifecraft_life
local C=dofile(core.get_modpath("lifecraft_life").."/construction_rules.lua")
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local W="lifecraft_world:"
local P="lifecraft_life:"
local storage=core.get_mod_storage()
local state=core.deserialize(storage:get_string("lc_construction"),true)
if type(state)~="table" or type(state.done)~="table" then state=C.new() end
local counter=S.stations.carpenter
local busy=false
local function save() storage:set_string("lc_construction",core.serialize(state)) end
local function near(p)
    local node=core.get_node_or_nil(counter)
    return p and p:get_pos() and vector.distance(p:get_pos(),counter)<=5 and node and node.name==W..counter.node
end
local function open() return L.minute()>=540 and L.minute()<1020 end
local function plan(id)
    local h=S.plot(id)
    local result={}
    for z=h.z-1,h.z+h.d do for x=h.x-1,h.x+h.w do for y=8,22 do
        local name=S.house_node(h,x,y,z)
        -- The old farmhouse roof already covers the connector.
        if name and not (id=="house_upgrade" and z==43) then
            result[#result+1]={pos={x=x,y=y,z=z},name=W..name,old=y==8 and W.."grass" or "air"}
        end
    end end end
    if id=="house_upgrade" then
        for x=-119,-117 do result[#result+1]={pos={x=x,y=8,z=43},name=W.."planks",old=W.."grass"} end
        for y=9,10 do
            result[#result+1]={pos={x=-118,y=y,z=42},name="air",old=W.."planks",
                old_alt=W..S.architecture_at(-118,y,42,"planks")}
        end
        for _,x in ipairs({-119,-117}) do for y=9,12 do
            result[#result+1]={pos={x=x,y=y,z=43},name=W.."planks",old="air"}
        end end
    end
    return result
end
local function bounds(id)
    local h=S.plot(id)
    return {x=h.x-1,y=8,z=id=="house_upgrade" and 42 or h.z-1},{x=h.x+h.w,y=22,z=h.z+h.d}
end
local function inspect(id,owner)
    local entries=plan(id)
    local all=true
    local clear=true
    for _,v in ipairs(entries) do
        local node=core.get_node_or_nil(v.pos)
        if not node or node.name=="ignore" then return nil,"Visit the building plot first." end
        if node.name~=v.name then
            all=false
            if (node.name~=v.old and node.name~=v.old_alt) or (owner and core.is_protected(v.pos,owner)) then clear=false end
        end
    end
    if all then return "built" end
    if not clear then return nil,"Plot blocked. Clear objects and restore the ground first." end
    -- Check interior too: a building must not enclose existing crops or machines.
    local h=S.plot(id)
    for z=h.z,h.z+h.d-1 do for x=h.x,h.x+h.w-1 do
        for y=9,12 do
            if not S.house_node(h,x,y,z) then
                local q={x=x,y=y,z=z}
                local node=core.get_node_or_nil(q)
                if not node or node.name~="air" or (owner and core.is_protected(q,owner)) then return nil,"Plot interior is blocked." end
            end
        end
    end end
    return "clear"
end
local function discover(id)
    if state.done[id] then return true end
    local a,b=bounds(id)
    core.load_area(a,b)
    if inspect(id)=="built" then state.done[id]=true; save(); return true end
    -- Existing shelters may have been decorated. Recognize their original floor/walls.
    if id~="house_upgrade" then
        local h=S.plot(id)
        local q=core.get_node_or_nil({x=h.x+2,y=8,z=h.z+2})
        local wall=core.get_node_or_nil({x=h.x,y=9,z=h.z+2})
        if q and wall and q.name==W.."planks" and wall.name==W..h.wall then
            state.done[id]=true; save(); return true
        end
    end
    return false
end
function L.building_owned(id)
    return C.projects[id] and discover(id) or false
end
local function count(inv,key)
    local n=0
    for _,s in ipairs(inv:get_list("main") or {}) do if s:get_name()==P..key then n=n+s:get_count() end end
    return n
end
local function copy_materials(inv,project)
    local list={}
    for i,s in ipairs(inv:get_list("main") or {}) do list[i]=ItemStack(s) end
    for _,key in ipairs({"wood","stone"}) do
        local need=project[key]
        for _,s in ipairs(list) do
            if s:get_name()==P..key and need>0 then local n=math.min(need,s:get_count()); s:take_item(n); need=need-n end
        end
        if need>0 then return end
    end
    return list
end
function L.show_carpenter(p,msg)
    if not near(p) then return end
    for _,id in ipairs(C.order) do discover(id) end
    local inv=p:get_inventory()
    local f={"formspec_version[4]size[12,8.8]label[0.5,0.4;Carpentry]",
        "label[0.5,0.9;Gold: "..L.gold(p).." | Wood: "..count(inv,"wood").." | Stone: "..count(inv,"stone").."]",
        "label[0.5,1.35;Open 09:00 - 17:00 | One construction at a time]"}
    for i,id in ipairs(C.order) do
        local project=C.projects[id]
        local y=2+(i-1)*1.1
        f[#f+1]="label[0.5,"..y..";"..project.label.."]"
        local line=state.done[id] and "Built" or project.gold.."g | "..project.wood.." wood | "..project.stone.." stone"
        if state.job and state.job.id==id then line="Under construction - due day "..state.job.due end
        f[#f+1]="label[0.5,"..(y+0.38)..";"..line.."]"
        if open() and not state.done[id] and not state.job then f[#f+1]="button[8.7,"..y..";2.8,0.75;buy_"..id..";Build]" end
    end
    if state.job and C.ready(state,L.day()) then f[#f+1]="label[0.5,6.75;Due: visit the farm plot to finish construction.]" end
    if msg then f[#f+1]="label[0.5,7.25;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[8.7,8;2.8,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),P.."carpentry",table.concat(f))
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=P.."carpentry" then return end
    if fields.quit or not near(p) then return true end
    if not open() then L.show_carpenter(p,"Closed."); return true end
    if busy or state.job then L.show_carpenter(p,"A project is already in progress."); return true end
    for _,id in ipairs(C.order) do if fields["buy_"..id] then
        if discover(id) then L.show_carpenter(p,"Already built."); return true end
        local project=C.projects[id]
        local inv=p:get_inventory()
        if not C.can_order(state,id,L.gold(p),count(inv,"wood"),count(inv,"stone")) then
            L.show_carpenter(p,"Not enough gold or materials."); return true
        end
        local a,b=bounds(id)
        core.load_area(a,b)
        local status,err=inspect(id,p:get_player_name())
        if status~="clear" then L.show_carpenter(p,err or "Already built."); return true end
        local list=copy_materials(inv,project)
        if not list or not L.pay_gold(p,project.gold) then L.show_carpenter(p,"Not enough resources."); return true end
        inv:set_list("main",list)
        C.start(state,id,L.day())
        state.job.owner=p:get_player_name()
        save()
        L.show_carpenter(p,"Construction ordered.")
        return true
    end end
    return true
end)
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<3 then return end
    elapsed=0
    if busy or not C.ready(state,L.day()) then return end
    local job=state.job
    local h=S.plot(job.id)
    local p=core.get_player_by_name(job.owner or "")
    if not p or not p:get_pos() or vector.distance(p:get_pos(),{x=h.x+h.w/2,y=9,z=h.z+h.d/2})>40 then return end
    local a,b=bounds(job.id)
    core.load_area(a,b)
    local status,err=inspect(job.id,job.owner)
    if not status then
        if state.blocked~=err then
            state.blocked=err; save(); core.chat_send_player(job.owner,"Construction paused: "..err)
        end
        return
    end
    -- Never build around a player standing inside the footprint.
    for _,other in ipairs(core.get_connected_players()) do
        local q=other:get_pos()
        if q and q.x>=a.x-1 and q.x<=b.x+1 and q.y>=a.y-1 and q.y<=b.y+1 and q.z>=a.z-1 and q.z<=b.z+1 then return end
    end
    busy=true
    if status=="clear" then
        local groups={}
        for _,v in ipairs(plan(job.id)) do
            groups[v.name]=groups[v.name] or {}
            groups[v.name][#groups[v.name]+1]=v.pos
        end
        for name,positions in pairs(groups) do core.bulk_set_node(positions,{name=name}) end
    end
    C.finish(state)
    state.blocked=nil
    save()
    busy=false
    core.chat_send_player(job.owner,C.projects[job.id].label.." completed!")
end)
function L.in_house_extension(pos)
    return state.done.house_upgrade and pos.x>=-123 and pos.x<=-113 and pos.z>=44 and pos.z<=51 and pos.y>=8 and pos.y<=14
end
