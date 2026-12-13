local N=lifecraft_npcs
local R=N.rules
local L=lifecraft_life
local prefix="lifecraft_npcs:"
local function relation(p,id)
    local raw=p:get_meta():get_string("lc_relation_"..id)
    local r=raw~="" and core.deserialize(raw,true) or nil
    return type(r)=="table" and r or R.new_relation()
end
local function save(p,id,r)
    p:get_meta():set_string("lc_relation_"..id,core.serialize(r))
end
N.get_relation=relation
function N.add_friendship(p,id,amount)
    if not R.villagers[id] then return end
    local r=relation(p,id)
    r.met=true
    r.points=math.max(0,math.min(2500,r.points+amount))
    save(p,id,r)
end
local function nearby(p,id)
    local obj=N.active[id]
    local a,b=p:get_pos(),obj and obj:get_pos()
    if not a or not b then return false end
    return vector.distance(a,b)<=4
end
N.nearby=nearby
local function show(p,id,msg)
    if not nearby(p,id) then return end
    if N.hold then N.hold(id,p) end
    local v=R.villagers[id]
    local r=relation(p,id)
    local dialogue=not r.met and v.intro or v.lines[(L.day()-1)%#v.lines+1]
    if N.relationship_dialogue and r.met then dialogue=N.relationship_dialogue(p,id,r,dialogue) end
    if R.calendar.birthday(id,L.day()) then dialogue="It is my birthday today! "..dialogue end
    if R.talk(r,L.day()) then save(p,id,r) end
    local esc=core.formspec_escape
    local stack=p:get_wielded_item()
    local item=stack:get_name():match("^lifecraft_life:(.+)$")
    local gift=item and R.gift_value(id,item)
    local form={"formspec_version[4]size[10.5,7.8]",
        "label[0.5,0.4;"..esc(v.name.." - "..v.job).."]",
        "label[0.5,0.95;Friendship: "..R.hearts(r).." / 10 hearts]",
        "box[0.5,1.35;9.5,0.2;#665B51]"}
    if r.points>0 then form[#form+1]="box[0.5,1.35;"..(9.5*r.points/2500)..",0.2;#C46C76]" end
    form[#form+1]="textarea[0.5,1.9;9.5,1.65;;;"..esc(msg or dialogue).."]"
    if gift then form[#form+1]="button[0.5,4;3.5,0.75;gift;"..esc("Give "..(stack:get_description():match("[^\n]+") or item)).."]"
    else form[#form+1]="label[0.5,4;Hold a crop or resource to give a gift.]" end
    if id=="mira" then form[#form+1]="button[4.3,4;2.5,0.75;shop;Shop]" end
    if id=="bram" then form[#form+1]="button[4.3,4;2.5,0.75;smith;Upgrades]" end
    if id=="ada" then form[#form+1]="button[4.3,4;2.5,0.75;build;Build]" end
    if id=="rowan" then form[#form+1]="button[4.3,4;2.5,0.75;food;Food]" end
    if N.has_request and N.has_request(p,id) then form[#form+1]="button[0.5,5;4.1,0.75;deliver;Deliver request]" end
    if N.relationship_button then form[#form+1]=N.relationship_button(p,id,r) end
    form[#form+1]="button_exit[7.3,6.9;2.5,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),prefix.."talk:"..id,table.concat(form))
end
N.talk=show
core.register_on_player_receive_fields(function(p,form,fields)
    local id=form:match("^lifecraft_npcs:talk:([a-z]+)$")
    if not id or not R.villagers[id] then return end
    if fields.quit or not nearby(p,id) then
        if N.release then N.release(id,p) end
        return true
    end
    if N.hold then N.hold(id,p) end
    if fields.shop and id=="mira" then L.open_station(p,"shop"); return true end
    if fields.smith and id=="bram" then L.show_smith(p); return true end
    if fields.build and id=="ada" then L.show_carpenter(p); return true end
    if fields.food and id=="rowan" then L.show_restaurant(p); return true end
    if fields.deliver and N.deliver_request then show(p,id,N.deliver_request(p,id)); return true end
    if fields.relationship and N.open_relationship then N.open_relationship(p,id); return true end
    if fields.gift then
        local stack=p:get_wielded_item()
        local item=stack:get_name():match("^lifecraft_life:(.+)$")
        if not item or stack:is_empty() then show(p,id,"Hold a gift first."); return true end
        local r=relation(p,id)
        local ok,msg=R.gift(r,id,item,L.day())
        if ok then
            stack:take_item(1)
            p:set_wielded_item(stack)
            save(p,id,r)
        end
        show(p,id,msg)
    end
    return true
end)
local function show_social(p)
    local f={"formspec_version[4]size[11.5,10]label[0.5,0.4;Villagers]"}
    for i,id in ipairs(R.order) do
        local r=relation(p,id)
        local v=R.villagers[id]
        local y=0.9+(i-1)*1.57
        f[#f+1]="label[0.5,"..y..";"..(r.met and v.name.." - "..v.job..(N.relationship_status and N.relationship_status(p,id) or "") or "Unknown villager").."]"
        f[#f+1]="label[7.1,"..y..";"..R.hearts(r).." / 10 hearts]"
        if r.met and N.location then
            local q,state,place,loaded=N.location(id)
            if q then
                local location=(loaded and "Seen: " or "Schedule: ")..state.." | "..place..
                    " ("..math.floor(q.x+0.5)..", "..math.floor(q.z+0.5)..")"
                f[#f+1]="label[0.5,"..(y+0.77)..";"..core.formspec_escape(location).."]"
            end
        end
        f[#f+1]="box[0.5,"..(y+0.4)..";9,0.17;#665B51]"
        if r.points>0 then f[#f+1]="box[0.5,"..(y+0.4)..";"..(9*r.points/2500)..",0.17;#C46C76]" end
    end
    f[#f+1]="button_exit[8.3,8.9;2.5,0.65;close;Close]"
    core.show_formspec(p:get_player_name(),prefix.."social",table.concat(f))
end
core.register_chatcommand("social",{description="View villager friendships",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Player not connected." end
    show_social(p); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
    if form=="" and fields.lc_social then show_social(p); return true end
end)
