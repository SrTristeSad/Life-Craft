local L=lifecraft_life
local path=core.get_modpath("lifecraft_life")
local C=dofile(path.."/community_rules.lua")
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local P="lifecraft_life:"
local W="lifecraft_world:"
local station=S.stations.community
local storage=core.get_mod_storage()
local raw=storage:get_string("lc_community_world")
local restored=raw~="" and core.deserialize(raw,true) or nil
if type(restored)~="table" then restored={} end
local sessions={}
local formname=P.."community"
local function read(p)
    local raw=p:get_meta():get_string("lc_community")
    local s=raw~="" and core.deserialize(raw,true) or nil
    if type(s)~="table" or type(s.donations)~="table" or type(s.claimed)~="table" then return C.new() end
    return s
end
local function save(p,s) p:get_meta():set_string("lc_community",core.serialize(s)) end
local function near(p)
    local q=p:get_pos()
    local n=core.get_node_or_nil(station)
    return q and vector.distance(q,station)<=5 and n and n.name==W..station.node
end
local function variants(key)
    if L.rules.crops[key] then return {key,key.."_silver",key.."_gold"} end
    return {key}
end
local function count(inv,key)
    local n=0
    local allowed={}
    for _,k in ipairs(variants(key)) do allowed[P..k]=true end
    for _,s in ipairs(inv:get_list("main") or {}) do
        if allowed[s:get_name()] then n=n+s:get_count() end
    end
    return n
end
local function plan(inv,key,need)
    local list={}
    for i,s in ipairs(inv:get_list("main") or {}) do list[i]=ItemStack(s) end
    for _,variant in ipairs(variants(key)) do
        for _,s in ipairs(list) do
            if need>0 and s:get_name()==P..variant then
                local n=math.min(need,s:get_count())
                s:take_item(n); need=need-n
            end
        end
    end
    if need==0 then return list end
end
local function label(key)
    local d=core.registered_items[P..key]
    return (d and d.description and d.description:match("[^\n]+")) or key
end
-- Restorations are shared cosmetic milestones; donations and payouts are individual.
local fixtures={
    crops={x=50,y=9,z=61},
    pantry={x=60,y=9,z=61},
    fish={x=50,y=9,z=66},
    forest={x=60,y=9,z=66},
    mines={x=55,y=9,z=68},
}
local function install(id)
    if not restored[id] then return end
    local q=fixtures[id]
    local n=core.get_node_or_nil(q)
    local below=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
    if not n or not below or n.name~="air" then return end
    if below.name~=W.."planks" and below.name~=W.."grass" then return end
    if core.is_protected(q,restored[id]) then return end
    for _,p in ipairs(core.get_connected_players()) do
        local pos=p:get_pos()
        if pos and vector.distance(pos,q)<1.5 then return end
    end
    core.set_node(q,{name=P.."community_"..id})
end
function L.community_restored(id) return restored[id]~=nil end
function L.community_restorer(id) return restored[id] end
local function mark(id,p)
    if not restored[id] then
        restored[id]=p:get_player_name()
        storage:set_string("lc_community_world",core.serialize(restored))
    end
    install(id)
end
local function tile(a,b,c)
    return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(a,b,c,255),64)))
end
local wood=tile(161,117,74)
local styles={
    crops={color=tile(111,159,76),label="Harvest display"},
    pantry={color=tile(223,188,108),label="Pantry display"},
    fish={color=tile(94,160,192),label="Aquatic display"},
    forest={color=tile(87,143,82),label="Forest display"},
    mines={color=tile(217,177,70),label="Mountain display"},
}
for _,id in ipairs(C.order) do
    local style=styles[id]
    core.register_node(P.."community_"..id,{
        description=style.label,drawtype="nodebox",tiles={style.color,wood,wood},
        node_box={type="fixed",fixed={{-0.42,-0.5,-0.42,0.42,-0.27,0.42},{-0.32,-0.27,-0.32,0.32,0.15,0.32},{-0.23,0.15,-0.23,0.23,0.35,0.23}}},
        paramtype="light",light_source=9,diggable=false,groups={not_in_creative_inventory=1},
    })
end
local tick=0
core.register_globalstep(function(dt)
    tick=tick+dt
    if tick<5 then return end
    tick=0
    for _,p in ipairs(core.get_connected_players()) do
        local q=p:get_pos()
        if q and vector.distance(q,station)<30 then
            for _,id in ipairs(C.order) do install(id) end
            break
        end
    end
end)
local function show(p,id,msg,remote)
    if not remote and not near(p) then return end
    if not C.collections[id] then id=C.order[1] end
    local s=read(p)
    local def=C.collections[id]
    local inv=p:get_inventory()
    local f={"formspec_version[4]size[13,9]label[0.5,0.4;Community center | "..C.completed(s).." / "..#C.order.." collections]"}
    for i,key in ipairs(C.order) do
        local x=0.5+(i-1)*2.45
        local title=({"Crops","Pantry","Fish","Forest","Mines"})[i]
        f[#f+1]="button["..x..",0.95;2.3,0.7;tab_"..key..";"..title..(C.complete(s,key) and " *" or "").."]"
    end
    f[#f+1]="label[0.5,1.95;"..def.label.." | Reward: "..def.reward.."g]"
    for i,row in ipairs(def.items) do
        local key,required=row[1],row[2]
        local remaining=C.remaining(s,id,key)
        local owned=count(inv,key)
        local y=2.5+(i-1)*0.75
        f[#f+1]="item_image[0.5,"..y..";0.65,0.65;"..P..key.."]"
        f[#f+1]="label[1.3,"..(y+0.3)..";"..core.formspec_escape(label(key)).." | "..(required-remaining).."/"..required.." | Bag: "..owned.."]"
        if remaining>0 and owned>0 and near(p) then
            f[#f+1]="button[8.2,"..y..";1.8,0.65;one_"..key..";Give 1]button[10.2,"..y..";2.2,0.65;all_"..key..";Give needed]"
        end
    end
    if s.finished then f[#f+1]="label[0.5,7.4;All collections completed!]"
    else f[#f+1]="label[0.5,7.4;Finish all five collections for a 3000g bonus.]" end
    if msg then f[#f+1]="label[0.5,7.95;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[10,8.15;2.4,0.7;close;Close]"
    sessions[p:get_player_name()]={id=id,remote=remote}
    core.show_formspec(p:get_player_name(),formname,table.concat(f))
end
function L.open_community(p) show(p,C.order[1],nil,false) end
core.register_chatcommand("community",{description="View community collection progress",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Not connected." end
    show(p,C.order[1],nil,true); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=formname then return end
    local name=p:get_player_name()
    local session=sessions[name]
    if fields.quit or not session then sessions[name]=nil; return true end
    if not session.remote and not near(p) then sessions[name]=nil; return true end
    for _,id in ipairs(C.order) do
        if fields["tab_"..id] then show(p,id,nil,session.remote); return true end
    end
    if not near(p) then return true end
    local s=read(p)
    local id=session.id
    local inv=p:get_inventory()
    for _,row in ipairs(C.collections[id].items) do
        local key=row[1]
        if fields["one_"..key] or fields["all_"..key] then
            local requested=fields["one_"..key] and 1 or count(inv,key)
            local n=math.min(requested,count(inv,key),C.remaining(s,id,key))
            local list=n>0 and plan(inv,key,n)
            if not list then show(p,id,"Nothing to donate.",session.remote); return true end
            if C.donate(s,id,key,n)~=n then return true end
            local reward=C.claim(s,id)
            inv:set_list("main",list)
            save(p,s)
            if reward>0 then
                L.reward_gold(p,reward)
                mark(id,p)
                show(p,id,"Collection completed! +"..reward.."g",session.remote)
            else show(p,id,"Donated "..n.." item(s).",session.remote) end
            return true
        end
    end
    return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
