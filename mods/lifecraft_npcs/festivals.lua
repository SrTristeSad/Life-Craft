local N=lifecraft_npcs
local L=lifecraft_life
local C=N.rules.calendar
local F=N.festival_rules
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local sessions={}
local form="lifecraft_npcs:festival_challenge"
local function near(p)
    local q=p:get_pos()
    local board=S.stations.noticeboard
    local node=core.get_node_or_nil(board)
    return q and vector.distance(q,board)<=5 and node and node.name=="lifecraft_world:noticeboard"
end
local function active(day,minute)
    return C.event_open(day,minute) and C.event(day) or nil
end
function N.sync_festival_fixture(slot,day,minute)
    -- Accept only the four declarative positions. Never remove unrelated nodes.
    local valid=false
    for _,d in ipairs(F.slots) do
        if slot.x==d.x and slot.y==d.y and slot.z==d.z and slot.kind==d.kind then valid=true; break end
    end
    if not valid then return false end
    local node=core.get_node_or_nil(slot)
    if not node or node.name=="ignore" then return false end
    local desired=F.fixture_name(active(day,minute),slot)
    if node.name==desired then return false end
    local owned=core.get_item_group(node.name,"lc_festival_fixture")>0
        and core.get_meta(slot):get_string("lc_festival_fixture")=="generated"
    if owned then
        if core.is_protected(slot,"") then return false end
        core.remove_node(slot)
    elseif node.name~="air" then return false end
    if not desired then return owned end
    local floor={x=slot.x,y=slot.y-1,z=slot.z}
    local head={x=slot.x,y=slot.y+1,z=slot.z}
    local a,b=core.get_node_or_nil(floor),core.get_node_or_nil(head)
    if not a or (a.name~="lifecraft_world:grass" and a.name~="lifecraft_world:plaza_paving") or not b or b.name~="air"
        or core.is_protected(slot,"") or core.is_protected(floor,"") or core.is_protected(head,"")
        or #core.get_objects_inside_radius(slot,1.5)>0 then return false end
    core.set_node(slot,{name=desired})
    core.get_meta(slot):set_string("lc_festival_fixture","generated")
    return true
end
local function sync()
    for _,slot in ipairs(F.slots) do N.sync_festival_fixture(slot,L.day(),L.minute()) end
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<2 then return end
    elapsed=0
    sync()
end)
core.register_lbm({
    name="lifecraft_npcs:festival_cleanup_v1",label="Refresh temporary festival decorations",
    nodenames={"group:lc_festival_fixture"},run_at_every_load=true,
    action=function(pos)
        for _,slot in ipairs(F.slots) do
            if pos.x==slot.x and pos.y==slot.y and pos.z==slot.z then
                N.sync_festival_fixture(slot,L.day(),L.minute())
                return
            end
        end
    end,
})
local function load(p,day)
    local raw=p:get_meta():get_string("lc_festival_game")
    return F.normalize(raw~="" and core.deserialize(raw,true) or nil,day)
end
local function save(p,state)
    p:get_meta():set_string("lc_festival_game",core.serialize(state))
end
function N.festival_status(p,day)
    return load(p,day)
end
local function show(p,msg)
    local day=L.day()
    local event=active(day,L.minute())
    if not event or not near(p) then return false end
    local game=F.games[event.id]
    local s=load(p,day)
    local esc=core.formspec_escape
    local f={"formspec_version[4]size[12,8]",
        "label[0.5,0.4;"..esc(event.label.." - "..game.title).."]",
        "label[0.5,1;Score: "..s.score.."/3 | One challenge per festival day.]"}
    local q=F.question(s,game)
    if q then
        f[#f+1]="label[0.5,1.65;Round "..s.index.." of 3]"
        f[#f+1]="textarea[0.5,2;11,1.1;;;"..esc(q.text).."]"
        for i,choice in ipairs(q.choices) do
            f[#f+1]="button[0.5,"..(3.1+(i-1)*0.82)..";11,0.68;answer_"..s.index.."_"..i..";"..esc(choice).."]"
        end
    else
        f[#f+1]="label[0.5,2;Challenge complete: "..s.score.."/3 correct.]"
        f[#f+1]="label[0.5,2.6;Prize: "..F.prize[s.score+1].." G]"
        if not s.claimed then f[#f+1]="button[0.5,3.3;4,0.8;claim;Claim prize]"
        else f[#f+1]="label[0.5,3.5;Prize already claimed.]" end
    end
    if msg then f[#f+1]="textarea[0.5,5.65;11,1;;;"..esc(msg).."]" end
    f[#f+1]="button[0.5,7;3.5,0.7;back;Festival calendar]button_exit[8.5,7;3,0.7;close;Close]"
    sessions[p:get_player_name()]=day
    core.show_formspec(p:get_player_name(),form,table.concat(f))
    return true
end
N.open_festival_challenge=show
core.register_on_player_receive_fields(function(p,name,fields)
    if name~=form then return end
    local pname=p:get_player_name()
    local day=L.day()
    local event=active(day,L.minute())
    if fields.quit or not event or sessions[pname]~=day or not near(p) then sessions[pname]=nil; return true end
    if fields.back then
        sessions[pname]=nil
        N.open_festival_calendar(p)
        return true
    end
    local game=F.games[event.id]
    local s=load(p,day)
    local msg
    if fields.claim then
        local prize=F.claim(s)
        if prize~=nil then
            save(p,s)
            if prize>0 then L.reward_gold(p,prize) end
            msg="Festival prize claimed."
        end
    else
        -- Round number is embedded in each button so stale submissions
        -- cannot advance a new round accidentally.
        for i=1,3 do
            if fields["answer_"..s.index.."_"..i] then
                local correct,hint=F.answer(s,game,s.index,i)
                if correct~=nil then
                    save(p,s)
                    msg=(correct and "Correct! " or "Not quite. ")..hint
                end
                break
            end
        end
    end
    show(p,msg)
    return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
