local L=lifecraft_life
local G=L.greenhouse_rules
local P="lifecraft_life:"
local W="lifecraft_world:"
local storage=core.get_mod_storage()
local h=G.plot
function L.greenhouse_unlocked() return L.community_restored("crops") end
function L.greenhouse_built() return storage:get_int("lc_greenhouse_built")==1 end
function L.in_greenhouse(pos) return L.greenhouse_built() and G.inside(pos) end
local function greenhouse_plan()
    local nodes={}
    for x=h.x,h.x+h.w-1 do for z=h.z,h.z+h.d-1 do
        local edge=x==h.x or x==h.x+h.w-1 or z==h.z or z==h.z+h.d-1
        local door=z==h.z and x==h.x+math.floor(h.w/2)
        if edge then
            for y=9,12 do
                if not (door and y<=10) then
                    nodes[#nodes+1]={pos={x=x,y=y,z=z},name=y==9 and W.."stone_brick" or W.."glass"}
                end
            end
        end
        nodes[#nodes+1]={pos={x=x,y=13,z=z},name=W.."glass"}
    end end
    return nodes
end
local plan=greenhouse_plan()
local last_notice={}
local function construct(p)
    if not L.greenhouse_unlocked() or L.greenhouse_built() then return end
    local q=p:get_pos()
    local center={x=h.x+6,y=9,z=h.z+5}
    if not q or vector.distance(q,center)>35 then return end
    local owner=L.community_restorer("crops")
    -- Do not overwrite existing player construction or crops. Existing natural debris
    -- must be cleared by the player; new mapgen reserves the plot.
    for x=h.x,h.x+h.w-1 do for z=h.z,h.z+h.d-1 do
        local floor=core.get_node_or_nil({x=x,y=8,z=z})
        if not floor or floor.name~="lifecraft_world:grass" and floor.name~="lifecraft_world:dirt" then return end
        for y=9,13 do
            local pos={x=x,y=y,z=z}
            local n=core.get_node_or_nil(pos)
            if not n or n.name~="air" or core.is_protected(pos,owner) then
                if n and n.name~="ignore" and last_notice[p:get_player_name()]~=L.day() then
                    last_notice[p:get_player_name()]=L.day()
                    core.chat_send_player(p:get_player_name(),"Clear the greenhouse plot at (-91,66) before restoration.")
                end
                return
            end
        end
    end end
    for _,other in ipairs(core.get_connected_players()) do
        local pos=other:get_pos()
        if pos and pos.x>=h.x-1 and pos.x<=h.x+h.w and pos.z>=h.z-1 and pos.z<=h.z+h.d and pos.y>=8 and pos.y<=14 then return end
    end
    local groups={}
    for _,v in ipairs(plan) do
        groups[v.name]=groups[v.name] or {}
        groups[v.name][#groups[v.name]+1]=v.pos
    end
    for name,positions in pairs(groups) do core.bulk_set_node(positions,{name=name}) end
    storage:set_int("lc_greenhouse_built",1)
    core.chat_send_all("The farm greenhouse has been restored!")
end
local function tile(r,g,b)
    return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(r,g,b,255),64)))
end
local wood=tile(174,124,62)
local gold=tile(225,172,48)
for _,key in ipairs(G.honey_order) do
    core.register_craftitem(P..key,{description=({honey="Honey",tulip_honey="Tulip honey",sunflower_honey="Sunflower honey"})[key],inventory_image=key=="tulip_honey" and tile(208,151,72) or gold})
end
local function flower(pos)
    local found
    local best=math.huge
    for dz=-3,3 do for dx=-3,3 do
        local d=dx*dx+dz*dz
        if d<=9 then
            local q={x=pos.x+dx,y=pos.y,z=pos.z+dz}
            local n=core.get_node_or_nil(q)
            local key=n and n.name:match("^lifecraft_life:([a-z]+)_4$")
            if key and G.flowers[key] and (d<best or d==best and key<found) then best=d; found=key end
        end
    end end
    return found
end
local function allowed(p,pos)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=5
        and lifecraft_world.layout.zone(pos.x,pos.z)=="farm" and not core.is_protected(pos,p:get_player_name())
end
local function refresh(pos)
    local m=core.get_meta(pos)
    local day=L.day()
    local start=m:get_int("started")
    if m:get_string("owner")=="" then return end
    -- Outside winter pauses new batches; finished honey is retained.
    local active=L.season()~=4 or L.in_greenhouse(pos)
    if start>0 and G.honey_ready(start,day) then
        m:set_string("infotext","Bee house: "..m:get_string("product").." ready")
        return true
    end
    if start==0 and active then
        m:set_int("started",day)
        m:set_string("product",G.honey(flower(pos)))
        start=day
    end
    m:set_string("infotext",start>0 and "Bee house: ready day "..(start+G.honey_days) or "Bee house: dormant")
    return false
end
core.register_node(P.."bee_house",{
    description="Bee house",drawtype="nodebox",tiles={wood,gold,wood},
    node_box={type="fixed",fixed={{-0.42,-0.5,-0.38,0.42,0.24,0.38},{-0.49,0.24,-0.43,0.49,0.36,0.43},{-0.12,-0.1,-0.42,0.12,0.02,-0.38}}},
    paramtype="light",groups={dig_immediate=3,lc_beehive=1},
    on_place=function(stack,p,pointed)
        if not pointed or pointed.type~="node" or not allowed(p,pointed.above) then return stack end
        return core.item_place_node(stack,p,pointed)
    end,
    after_place_node=function(pos,p)
        if p then core.get_meta(pos):set_string("owner",p:get_player_name()); refresh(pos) end
    end,
    on_rightclick=function(pos,node,p,stack)
        local m=core.get_meta(pos)
        if not allowed(p,pos) or m:get_string("owner")~=p:get_player_name() then return stack end
        if refresh(pos) then
            local product=m:get_string("product")
            if G.honey_prices[product] and p:get_inventory():room_for_item("main",P..product) then
                p:get_inventory():add_item("main",P..product)
                m:set_int("started",0); m:set_string("product","")
                L.add_xp(p,"farming",15); refresh(pos)
            end
        end
        return stack
    end,
    can_dig=function(pos,p)
        local m=core.get_meta(pos)
        return allowed(p,pos) and m:get_string("owner")==p:get_player_name() and not refresh(pos)
    end,
})
core.register_abm({label="Bee house production",nodenames={"group:lc_beehive"},interval=5,chance=1,catch_up=false,action=refresh})
core.register_lbm({label="Resume bee houses",name=P.."bee_load",nodenames={"group:lc_beehive"},run_at_every_load=true,action=refresh})
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<5 then return end
    elapsed=0
    if L.greenhouse_unlocked() and not L.greenhouse_built() then
        for _,p in ipairs(core.get_connected_players()) do construct(p) end
    end
end)
core.register_on_leaveplayer(function(p) last_notice[p:get_player_name()]=nil end)
