local path=core.get_modpath(core.get_current_modname())
local L=lifecraft_life
local M=lifecraft_world.mine
local R=dofile(path.."/rules.lua")
local A={layout=M,rules=R,active={}}
lifecraft_mines=A
local P="lifecraft_life:"
local W="lifecraft_world:"
local function msg(p,s) core.chat_send_player(p:get_player_name(),s) end
local function texture(r,g,b)
    return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(r,g,b,255),64)))
end
for key,def in pairs({coal={"Coal",45,48,53},copper_ore={"Copper ore",185,112,72},iron_ore={"Iron ore",166,175,181},gold_ore={"Gold ore",222,183,61},slime_gel={"Slime gel",91,163,78},bat_wing={"Bat wing",106,86,125},guardian_shard={"Guardian shard",135,150,167},quartz={"Quartz",225,219,210},amethyst={"Amethyst",156,91,195},ruby={"Ruby",205,54,65},emerald={"Emerald",65,177,113}}) do
    core.register_craftitem(":"..P..key,{description=def[1],inventory_image=texture(def[2],def[3],def[4])})
end
local function near(p,pos,r)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=r
end
local pending={}
local function travel(p,level,source)
    local name=p:get_player_name()
    if pending[name] then return end
    local target=level==0 and {x=125,y=9,z=120} or M.spawn(level)
    pending[name]=true
    local minp=vector.subtract(target,2)
    local maxp=vector.add(target,2)
    core.emerge_area(minp,maxp,function(_,_,remaining)
        if remaining~=0 then return end
        pending[name]=nil
        local player=core.get_player_by_name(name)
        if not player or not near(player,source,5) then return end
        local feet=core.get_node_or_nil(target)
        local floor=core.get_node_or_nil({x=target.x,y=target.y-1,z=target.z})
        local head=core.get_node_or_nil({x=target.x,y=target.y+1,z=target.z})
        if not feet or not floor or not head or feet.name~="air" or head.name~="air"
            or (level>0 and floor.name~=W.."mine_wall") then
            msg(player,"Mine not generated here. Create a new world to explore all floors."); return
        end
        player:set_pos(target)
        if level>0 then
            local m=player:get_meta()
            m:set_int("lc_mine_depth",math.max(level,m:get_int("lc_mine_depth")))
            msg(player,"Mine floor "..level.." / "..M.count)
        else msg(player,"Returned to the surface.") end
    end)
end
local lifts={}
local function show_lift(p,pos)
    local max=R.checkpoint(p:get_meta():get_int("lc_mine_depth"))
    local form={"formspec_version[4]size[8,5.5]label[0.5,0.4;Mine elevator]"}
    for i,level in ipairs({1,5,10,15}) do
        local y=0.9+(i-1)*0.8
        if level<=max then form[#form+1]="button[0.5,"..y..";3,0.65;floor_"..level..";Floor "..level.."]"
        else form[#form+1]="label[0.6,"..(y+0.3)..";Floor "..level.." - locked]" end
    end
    form[#form+1]="button[4.2,0.9;3,0.65;floor_0;Surface]button_exit[4.2,4.3;3,0.65;close;Close]"
    lifts[p:get_player_name()]=vector.new(pos)
    core.show_formspec(p:get_player_name(),"lifecraft_mines:lift",table.concat(form))
end
function A.interact(p,pos,kind)
    if not near(p,pos,4) then return end
    if kind=="entrance" and vector.equals(pos,M.entrance) then show_lift(p,pos); return end
    local level=M.level_at(pos)
    if not level then return end
    if kind=="exit" then travel(p,0,pos)
    elseif kind=="down" and level<M.count then travel(p,level+1,pos)
    elseif kind=="lift" and M.checkpoint(level) then show_lift(p,pos) end
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~="lifecraft_mines:lift" then return end
    local name=p:get_player_name()
    local pos=lifts[name]
    if fields.quit or not pos or not near(p,pos,4) then lifts[name]=nil; return true end
    local n=core.get_node_or_nil(pos)
    if not n or (n.name~=W.."mine_lift" and n.name~=W.."mine_entrance") then lifts[name]=nil; return true end
    for _,level in ipairs({0,1,5,10,15}) do
        if fields["floor_"..level] then
            if level<=R.checkpoint(p:get_meta():get_int("lc_mine_depth")) then
                lifts[name]=nil
                core.close_formspec(name,form)
                travel(p,level,pos)
            end
            break
        end
    end
    return true
end)
core.register_on_leaveplayer(function(p) local n=p:get_player_name(); lifts[n]=nil; pending[n]=nil end)
function A.mine(p,pos,name)
    local ore=R.ores[name:sub(#W+1)]
    if not ore or not near(p,pos,6) or not M.level_at(pos) or core.get_node(pos).name~=name
        or core.is_protected(pos,p:get_player_name()) then return end
    local count=L.metal_rules.yield(ore.count,L.tool_tier(p:get_wielded_item()))+(L.has_profession(p,"mining","miner") and 1 or 0)
    if ore.item=="coal" and L.has_profession(p,"mining","prospector") then count=count+1 end
    local inv=p:get_inventory()
    local stack=ItemStack(P..ore.item.." "..count)
    if not inv:room_for_item("main",stack) then msg(p,"Inventory full."); return end
    if not L.spend(p,L.tool_cost(p,"mining",4,p:get_wielded_item())) then return end
    inv:add_item("main",stack)
    local function bonus(key)
        if not key then return end
        if inv:room_for_item("main",P..key) then inv:add_item("main",P..key); if L.discover_museum then L.discover_museum(p,key) end
        else core.add_item(pos,P..key) end
    end
    bonus(R.gem(M.level_at(pos),math.random(),L.has_profession(p,"mining","geologist")))
    if R.geode(math.random(),L.has_profession(p,"mining","excavator")) then bonus("geode") end
    if L.find_artifact then L.find_artifact(p,"mine",pos) end
    core.remove_node(pos)
    if L.schedule_renewal then L.schedule_renewal("mine",pos,p:get_player_name(),name) end
    L.add_xp(p,"mining",ore.xp)
end
-- Custom health only applies inside mines; native damage remains disabled.
function A.max_health(p) return R.health(L.has_profession(p,"combat","defender"))+R.ring_bonus(p:get_meta():get_string("lc_ring"),"health") end
function A.health(p)
    local m=p:get_meta()
    if m:get_string("lc_mine_hp")=="" or m:get_int("lc_mine_hp_day")~=L.day() then
        m:set_int("lc_mine_hp",A.max_health(p))
        m:set_int("lc_mine_hp_day",L.day())
    end
    return math.min(A.max_health(p),m:get_int("lc_mine_hp"))
end
function A.heal(p,n)
    if not p or not p:get_pos() or not M.level_at(p:get_pos()) then return 0 end
    local before=A.health(p)
    local after=math.min(A.max_health(p),before+math.max(0,math.floor(n)))
    p:get_meta():set_int("lc_mine_hp",after)
    return after-before
end
function A.hurt(p,n)
    if not M.level_at(p:get_pos()) then return end
    local hp=A.health(p)-math.max(1,n-R.ring_bonus(p:get_meta():get_string("lc_ring"),"defense"))
    if hp<=0 then
        p:get_meta():set_int("lc_mine_hp",A.max_health(p))
        p:set_pos(lifecraft_world.layout.spawn)
        msg(p,"You fainted in the mine and were brought back to the farm.")
    else p:get_meta():set_int("lc_mine_hp",hp) end
end
local hud={}
core.register_globalstep(function(dt)
    for _,p in ipairs(core.get_connected_players()) do
        local name=p:get_player_name()
        local floor=M.level_at(p:get_pos())
        if floor then
            local text="Mine "..floor.." | Health "..A.health(p).."/"..A.max_health(p)
            if not hud[name] then hud[name]=p:hud_add({hud_elem_type="text",position={x=0.5,y=0.08},alignment={x=0,y=0},number=0xFFB3AA,text=text})
            else p:hud_change(hud[name],"text",text) end
        elseif hud[name] then p:hud_remove(hud[name]); hud[name]=nil end
    end
end)
core.register_on_leaveplayer(function(p) hud[p:get_player_name()]=nil end)
dofile(path.."/equipment.lua")
dofile(path.."/combat.lua")
