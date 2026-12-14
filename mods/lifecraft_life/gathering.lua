local L=lifecraft_life
local M=lifecraft_world.layout
local W="lifecraft_world:"
local P="lifecraft_life:"
local V=lifecraft_world.visual
local function icon(rows)
    local colors={b={128,82,43,255},s={171,185,189,255},g={78,143,65,255},f={215,191,98,255}}
    local data={}
    for _,row in ipairs(rows) do for i=1,#row do
        local c=colors[row:sub(i,i)] or {0,0,0,0}
        data[#data+1]=string.char(c[1],c[2],c[3],c[4])
    end end
    return "[png:"..core.encode_base64(core.encode_png(8,8,table.concat(data)))
end
local icons={
    wood={"........","........",".bbbb...","..bbbbb.","...bbbb.","....bbb.","........","........"},
    stone={"........","........","...ss...","..ssss..",".ssssss.",".ssssss.","..ssss..","........"},
    fiber={"........","..g..g..","..g.g...","...gg...","...gg...","..gg....","..gg....","........"},
    herb={"........","...ff...","...gg...","..gggg..",".gggggg.","...gg...","...gg...","........"},
    axe={"..sss...","..ssss..","...bss..","...b....","..b.....","..b.....",".b......","........"},
    pickaxe={"..ssss..",".ssb.ss.","...b....","..b.....","..b.....",".b......",".b......","........"},
    scythe={"..ssss..",".ss.....",".s.b....","...b....","..b.....","..b.....",".b......","........"},
}
for _,item in ipairs({"wood","stone","fiber","herb"}) do
    core.register_craftitem(P..item,{description=({wood="Wood",stone="Stone",fiber="Fiber",herb="Wild herb"})[item],inventory_image=icon(icons[item])})
end
local function valid(p,pos)
    if not p or not p:is_player() or not pos then return false end
    local q=p:get_pos()
    if not q then return false end
    local dx,dy,dz=q.x-pos.x,q.y-pos.y,q.z-pos.z
    return dx*dx+dy*dy+dz*dz<=36 and not core.is_protected(pos,p:get_player_name())
end
local function reward(p,key,count,skill,xp,cost)
    if key=="wood" and L.has_profession(p,"foraging","forester") then count=math.ceil(count*1.25) end
    if key=="stone" and L.has_profession(p,"mining","miner") then count=count+1 end
    if key=="herb" and L.has_profession(p,"foraging","gatherer") and math.random(5)==1 then count=count*2 end
    local inv=p:get_inventory()
    local stack=ItemStack(P..key.." "..count)
    if not inv:room_for_item("main",stack) then
        core.chat_send_player(p:get_player_name(),"Inventory full.")
        return false
    end
    if cost>0 and not L.spend(p,L.tool_cost(p,skill,cost,p:get_wielded_item())) then return false end
    inv:add_item("main",stack)
    L.add_xp(p,skill,xp)
    return true
end
local function collect(p,pos,expected,item,count,skill,xp,cost)
    if not valid(p,pos) or core.get_node(pos).name~=W..expected then return end
    if reward(p,item,count,skill,xp,cost) then
        core.remove_node(pos)
        if L.sound_effect then L.sound_effect(p,item=="wood" and "wood" or item=="stone" and "metal" or "step_soft",0.45,pos) end
        if L.play_tool_action then L.play_tool_action(p) end
        if L.schedule_renewal then L.schedule_renewal(expected,pos,p:get_player_name()) end
        if L.find_artifact and M.zone(pos.x,pos.z)~="farm" then L.find_artifact(p,"gather",pos) end
    end
end
function L.gather_herb(p,pos)
    collect(p,pos,"wild_herb","herb",1,"foraging",7,0)
end
local function chop_tree(p,pos)
    if not valid(p,pos) or not V.is_trunk(core.get_node(pos).name) then return end
    local h=M.tree(pos.x,pos.z)
    if not h then return end -- not a procedural tree
    local y=M.height(pos.x,pos.z)
    if pos.y<=y or pos.y>y+h then return end
    if L.tree_has_tapper and L.tree_has_tapper(pos.x,y+1,pos.z) then core.chat_send_player(p:get_player_name(),"Remove the tapper before chopping this tree."); return end
    local nodes={}
    local trunks=0
    for dy=1,h do
        local q={x=pos.x,y=y+dy,z=pos.z}
        local n=core.get_node_or_nil(q)
        if not n or n.name=="ignore" or core.is_protected(q,p:get_player_name()) then return end
        if V.is_trunk(n.name) then nodes[#nodes+1]=q; trunks=trunks+1 end
    end
    if trunks==0 then return end
    local V=lifecraft_world.visual
    local kind=V.species(M,pos.x,pos.z)
    local seen={}
    local function collect_leaf(dx,dy,dz)
        local key=dx..":"..dy..":"..dz
        if seen[key] then return end
        seen[key]=true
        local q={x=pos.x+dx,y=y+h+dy,z=pos.z+dz}
        local n=core.get_node_or_nil(q)
        if n and core.get_item_group(n.name,"leaves")>0 and not core.is_protected(q,p:get_player_name()) then nodes[#nodes+1]=q end
    end
    V.crown(kind,collect_leaf)
    V.crown(kind,collect_leaf,true)
    if reward(p,"wood",trunks*2,"foraging",12,6) then
        local extra=L.forest_rules.hardwood(L.forest_rules.tree_type(M,pos.x,pos.z),L.has_profession(p,"foraging","lumberjack"))
        if extra>0 then
            local leftover=p:get_inventory():add_item("main",ItemStack(P.."hardwood "..extra))
            if not leftover:is_empty() then core.add_item(pos,leftover) end
        end
        for _,q in ipairs(nodes) do core.remove_node(q) end
        if L.sound_effect then L.sound_effect(p,"wood",0.65,pos) end
        if L.play_tool_action then L.play_tool_action(p,"axe") end
        if L.schedule_renewal then L.schedule_renewal("tree",{x=pos.x,y=y+1,z=pos.z},p:get_player_name()) end
    end
end
local function action(tool,stack,p,pointed)
    if not pointed or pointed.type~="node" then return stack end
    local pos=pointed.under
    if not valid(p,pos) then return stack end
    local name=core.get_node(pos).name
    if tool=="axe" then
        if V.is_trunk(name) then chop_tree(p,pos)
        elseif name==W.."fallen_branch" then collect(p,pos,"fallen_branch","wood",2,"foraging",3,2) end
    elseif tool=="pickaxe" then
        if core.get_item_group(name,"lc_mine_ore")>0 and lifecraft_mines then
            lifecraft_mines.mine(p,pos,name); return stack
        end
        collect(p,pos,"loose_rock","stone",2,"mining",5,3)
    elseif tool=="scythe" then
        if core.get_item_group(name,"lc_wild_vegetation")>0 then
            core.remove_node(pos)
            if L.sound_effect then L.sound_effect(p,"step_soft",0.22,pos) end
            if L.play_tool_action then L.play_tool_action(p,"scythe") end
        elseif core.get_item_group(name,"lc_crop")>0 and L.clear_crop then L.clear_crop(p,pos)
        elseif name==W.."weeds" then collect(p,pos,"weeds","fiber",2,"foraging",2,0)
        elseif name==W.."wild_herb" then L.gather_herb(p,pos) end
    end
    return stack
end
for _,tool in ipairs({"axe","pickaxe","scythe"}) do
    local key=tool
    local function use(stack,p,pointed) return action(key,stack,p,pointed) end
    core.register_tool(P..key,{description=key:sub(1,1):upper()..key:sub(2),inventory_image=icon(icons[key]),on_use=use,on_place=use})
end
-- One-time starter grants, retry only missing grants when space is available.
local function starter(p)
    local inv=p:get_inventory()
    local m=p:get_meta()
    for _,key in ipairs({"axe","pickaxe","scythe"}) do
        local flag="lc_granted_"..key
        if m:get_int(flag)==0 then
            if inv:contains_item("main",P..key) then m:set_int(flag,1)
            elseif inv:room_for_item("main",P..key) then
                inv:add_item("main",P..key); m:set_int(flag,1)
            else
                core.chat_send_player(p:get_player_name(),"Make inventory space and rejoin to receive your "..key..".")
            end
        end
    end
end
core.register_on_joinplayer(starter)
