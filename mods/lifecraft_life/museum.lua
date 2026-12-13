local L=lifecraft_life
local M=dofile(core.get_modpath("lifecraft_life").."/museum_rules.lua")
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local P="lifecraft_life:"
local W="lifecraft_world:"
local station=S.stations.museum
local formname=P.."museum"
local sessions={}
local function load(p)
    local raw=p:get_meta():get_string("lc_museum")
    local s=raw~="" and core.deserialize(raw,true) or nil
    if type(s)~="table" or type(s.found)~="table" or type(s.donated)~="table" or type(s.claimed)~="table" then return M.new() end
    return s
end
local function save(p,s) p:get_meta():set_string("lc_museum",core.serialize(s)) end
local function near(p)
    local q=p:get_pos()
    local n=core.get_node_or_nil(station)
    return q and vector.distance(q,station)<=5 and n and n.name==W..station.node
end
local function icon(c)
    local pixels={}
    for y=0,7 do for x=0,7 do
        local d=(x-3.5)^2+(y-3.5)^2
        local a=d<14 and 255 or 0
        local shade=(x+y)%4==0 and 0.8 or 1
        pixels[#pixels+1]=string.char(math.floor(c[1]*shade),math.floor(c[2]*shade),math.floor(c[3]*shade),a)
    end end
    return "[png:"..core.encode_base64(core.encode_png(8,8,table.concat(pixels)))
end
for key,d in pairs(M.artifacts) do
    core.register_craftitem(P..key,{description=d.label,inventory_image=icon(d.color)})
end
local function label(key)
    local d=core.registered_items[P..key]
    return d and d.description or key
end
function L.discover_museum(p,key)
    if not M.valid(key) then return end
    local s=load(p)
    if M.discover(s,key) then
        save(p,s)
        core.chat_send_player(p:get_player_name(),"New museum discovery: "..label(key))
    end
end
function L.find_artifact(p,source,pos)
    local key=M.find(source,math.random())
    if not key then return end
    local inv=p:get_inventory()
    if inv:room_for_item("main",P..key) then
        inv:add_item("main",P..key)
        L.discover_museum(p,key)
    elseif pos then core.add_item(pos,P..key) end
end
function L.excavate(p,pos)
    if not p or not p:is_player() or not p:get_pos() or vector.distance(p:get_pos(),pos)>6
        or core.is_protected(pos,p:get_player_name()) or core.get_node(pos).name~=W.."artifact_spot" then return end
    local m=core.get_meta(pos)
    local key=m:get_string("artifact")
    if not M.artifacts[key] then key=M.find("dig",math.random()); m:set_string("artifact",key) end
    local inv=p:get_inventory()
    if not inv:room_for_item("main",P..key) then core.chat_send_player(p:get_player_name(),"Inventory full."); return end
    if not L.spend(p,L.skill_cost(p,"foraging",2)) then return end
    inv:add_item("main",P..key)
    L.discover_museum(p,key)
    core.remove_node(pos)
    if L.schedule_renewal then L.schedule_renewal("artifact_spot",pos,p:get_player_name()) end
    L.add_xp(p,"foraging",12)
end
local function scan(p,s)
    local changed=false
    for _,stack in ipairs(p:get_inventory():get_list("main") or {}) do
        local key=stack:get_name():match("^lifecraft_life:(.+)$")
        if key and M.discover(s,key) then changed=true end
    end
    if changed then save(p,s) end
end
local function show(p,page,msg,remote)
    if not remote and not near(p) then return end
    page=page==2 and 2 or 1
    local s=load(p)
    scan(p,s)
    local inv=p:get_inventory()
    local f={"formspec_version[4]size[12,9.2]label[0.5,0.4;Museum | Discovered "..M.count(s,"found").."/10 | Donated "..M.count(s,"donated").."/10]",
        "button[0.5,0.9;3,0.65;artifacts;Artifacts]button[3.7,0.9;3,0.65;gems;Gems]"}
    for i,key in ipairs(M.pages[page]) do
        local y=1.75+(i-1)*0.9
        local known=s.found[key]
        if known then
            f[#f+1]="item_image[0.5,"..y..";0.7,0.7;"..P..key.."]"
            f[#f+1]="label[1.4,"..(y+0.18)..";"..core.formspec_escape(label(key)).."]"
            local note=M.artifacts[key] and M.artifacts[key].note or "A mineral from the valley."
            f[#f+1]="label[1.4,"..(y+0.55)..";"..core.formspec_escape(note).."]"
        else f[#f+1]="label[1.4,"..(y+0.3)..";Undiscovered specimen]" end
        if s.donated[key] then f[#f+1]="label[9.1,"..(y+0.3)..";Donated]"
        elseif near(p) and inv:contains_item("main",P..key) then
            f[#f+1]="button[8.7,"..y..";2.7,0.7;donate_"..key..";Donate]"
        end
    end
    f[#f+1]="label[0.5,7.45;Milestones: 3 items = 300g | 6 = 750g | 10 = 2000g]"
    if msg then f[#f+1]="label[0.5,8;"..core.formspec_escape(msg).."]" end
    f[#f+1]="button_exit[8.7,8.35;2.7,0.65;close;Close]"
    sessions[p:get_player_name()]={page=page,remote=remote}
    core.show_formspec(p:get_player_name(),formname,table.concat(f))
end
function L.open_museum(p) show(p,1,nil,false) end
core.register_chatcommand("museum",{description="View discoveries and museum donations",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Not connected." end
    show(p,1,nil,true); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=formname then return end
    local name=p:get_player_name()
    local session=sessions[name]
    if fields.quit or not session then sessions[name]=nil; return true end
    if not session.remote and not near(p) then sessions[name]=nil; return true end
    if fields.artifacts or fields.gems then show(p,fields.gems and 2 or 1,nil,session.remote); return true end
    if not near(p) then return true end
    local s=load(p)
    for _,key in ipairs(M.pages[session.page]) do
        if fields["donate_"..key] then
            local inv=p:get_inventory()
            if not s.donated[key] and inv:contains_item("main",P..key) and inv:remove_item("main",P..key):get_count()==1 then
                M.donate(s,key)
                local gold=M.rewards(s)
                save(p,s)
                if gold>0 then L.reward_gold(p,gold) end
                show(p,session.page,"Donated "..label(key)..(gold>0 and " | Milestone +"..gold.."g" or ""),session.remote)
            else show(p,session.page,"Already donated or missing item.",session.remote) end
            return true
        end
    end
    return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
