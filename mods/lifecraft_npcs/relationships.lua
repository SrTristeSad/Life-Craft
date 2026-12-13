local N=lifecraft_npcs
local L=lifecraft_life
local path=core.get_modpath("lifecraft_npcs")
local R=dofile(path.."/relationship_rules.lua")
local D=dofile(path.."/relationship_data.lua")
local prefix="lifecraft_npcs:relationship:"
local sessions={}
local function load(p)
    local raw=p:get_meta():get_string("lc_romance")
    local state=raw~="" and core.deserialize(raw,true) or nil
    if type(state)~="table" or type(state.events)~="table" then return R.new() end
    return state
end
local function save(p,s)
    p:get_meta():set_string("lc_romance",core.serialize(s))
end
local function hearts(p,id) return N.rules.hearts(N.get_relation(p,id)) end
function N.relationship_status(p,id)
    local s=load(p)
    if s.partner~=id then return "" end
    return " | "..s.status:gsub("^%l",string.upper)
end
function N.relationship_dialogue(p,id,r,fallback)
    local d=D[id]
    if not d then return fallback end
    local s=load(p)
    if s.partner==id then
        if s.status=="married" then return d.married end
        if s.status=="engaged" then return "Our wedding is getting closer. "..d.dating end
        if s.status=="dating" then return d.dating end
    end
    local h=N.rules.hearts(r)
    if h>=6 then return d.close elseif h>=2 then return d.friendly end
    return fallback
end
function N.relationship_button(p,id,r)
    local s=load(p)
    if R.next_event(s,id,N.rules.hearts(r)) then
        return "button[0.5,6;4.5,0.75;relationship;Heart event available]"
    end
    return "button[0.5,6;4.5,0.75;relationship;Relationship]"
end
local function show(p,id,msg,confirm)
    if not N.nearby(p,id) or not D[id] then return end
    local s=load(p)
    local h=hearts(p,id)
    local event=R.next_event(s,id,h)
    local f={"formspec_version[4]size[11,8]label[0.5,0.4;"..N.rules.villagers[id].name.." | "..h.." / 10 hearts]"}
    local esc=core.formspec_escape
    if msg then f[#f+1]="textarea[0.5,0.95;10,1.35;;;"..esc(msg).."]" end
    if event then
        local d=D[id].events[event]
        f[#f+1]="label[0.5,2.4;"..event.."-heart event]"
        f[#f+1]="textarea[0.5,2.9;10,1.5;;;"..esc(d.scene).."]"
        for i=1,2 do f[#f+1]="button[0.5,"..(4.6+(i-1)*0.9)..";10,0.75;choice_"..i..";"..esc(d.choices[i]).."]" end
    elseif s.partner==id then
        f[#f+1]="label[0.5,2.4;Status: "..s.status.."]"
        if s.status=="dating" then
            if h>=10 then
                f[#f+1]="label[0.5,3;Proposal requires a completed farmhouse extension.]"
                f[#f+1]="button[0.5,3.6;4.5,0.75;propose;Ask to marry]"
            else f[#f+1]="label[0.5,3;Reach 10 hearts to propose.]" end
        elseif s.status=="engaged" then
            f[#f+1]="label[0.5,3;Wedding from day "..s.wedding_day.."]"
            if R.wedding_ready(s,L.day()) then f[#f+1]="button[0.5,3.6;4.5,0.75;wed;Celebrate wedding]" end
        elseif s.status=="married" then
            f[#f+1]="label[0.5,3;Married since day "..s.married_day.."]"
        end
        if s.status=="dating" or s.status=="engaged" then
            if confirm=="breakup" then
                f[#f+1]="label[0.5,5;End this relationship? Friendship will decrease by 250.]"
                f[#f+1]="button[0.5,5.6;4.5,0.75;confirm_breakup;End relationship]"
            else f[#f+1]="button[0.5,5.6;4.5,0.75;breakup;Break up]" end
        end
    elseif R.can_date(s,id,h) then
        f[#f+1]="label[0.5,2.4;You have grown close. Dating is optional.]"
        f[#f+1]="button[0.5,3.2;5,0.75;date;Ask to date]"
    elseif s.status~="single" then
        f[#f+1]="label[0.5,2.4;You already have a partner.]"
    else
        f[#f+1]="label[0.5,2.4;Dating requires 8 hearts and the 6-heart event.]"
    end
    f[#f+1]="button[0.5,7;3.5,0.65;back;Back to conversation]button_exit[7.7,7;2.8,0.65;close;Close]"
    sessions[p:get_player_name()]={id=id,event=event,confirm=confirm}
    core.show_formspec(p:get_player_name(),prefix..id,table.concat(f))
end
N.open_relationship=show
core.register_on_player_receive_fields(function(p,form,fields)
    local id=form:match("^lifecraft_npcs:relationship:([a-z]+)$")
    if not id or not D[id] then return end
    local name=p:get_player_name()
    local session=sessions[name]
    if fields.quit or not session or session.id~=id or not N.nearby(p,id) then sessions[name]=nil; return true end
    if fields.back then sessions[name]=nil; N.talk(p,id); return true end
    local s=load(p)
    local h=hearts(p,id)
    local msg="No change."
    if fields.choice_1 or fields.choice_2 then
        local choice=fields.choice_1 and 1 or 2
        if session.event and R.complete(s,id,h,session.event,choice) then
            save(p,s)
            N.add_friendship(p,id,choice==1 and 50 or 25)
            msg=D[id].events[session.event].replies[choice]
        end
    elseif fields.date and R.date(s,id,h) then
        save(p,s)
        msg="I would like that. Let's see where this takes us."
    elseif fields.propose then
        local house=L.building_owned and L.building_owned("house_upgrade")==true
        if R.propose(s,id,h,house,L.day()) then save(p,s); msg="Yes! Let's celebrate in three days."
        else msg="We need ten hearts and a completed farmhouse extension." end
    elseif fields.wed and s.partner==id and R.marry(s,L.day()) then
        save(p,s)
        N.add_friendship(p,id,100)
        msg="Today we celebrate our marriage. I am glad we chose each other."
    elseif fields.breakup and s.partner==id then show(p,id,nil,"breakup"); return true
    elseif fields.confirm_breakup and session.confirm=="breakup" and R.breakup(s,id) then
        save(p,s); N.add_friendship(p,id,-250); msg="I understand. I need a little time."
    end
    show(p,id,msg)
    return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
