local L=lifecraft_life
local P=dofile(core.get_modpath("lifecraft_life").."/profession_rules.lua")
L.profession_rules=P
function L.professions(p,skill)
    local m=p:get_meta()
    return m:get_string("lc_prof5_"..skill),m:get_string("lc_prof10_"..skill)
end
function L.has_profession(p,skill,id)
    local a,b=L.professions(p,skill)
    return a==id or b==id
end
function L.choose_profession(p,skill,id)
    local a,b=L.professions(p,skill)
    local tier=P.choose(skill,L.skill_level(p,skill),a,b,id)
    if not tier then return false end
    p:get_meta():set_string("lc_prof"..tier.."_"..skill,id)
    return true
end
local function show(p,skill)
    if not L.skill_rules.labels[skill] then return end
    local a,b=L.professions(p,skill)
    local choices,tier=P.options(skill,L.skill_level(p,skill),a,b)
    local form={"formspec_version[4]size[11,5.4]",
        "label[0.5,0.4;"..L.skill_rules.labels[skill].." professions]",
        "label[0.5,0.95;Level 5: "..P.name(skill,a).." | Level 10: "..P.name(skill,b).."]"}
    if choices then
        form[#form+1]="label[0.5,1.45;Choose one level "..tier.." profession. This choice is permanent for now.]"
        for i,c in ipairs(choices) do
            local y=2+(i-1)*1.1
            form[#form+1]="label[0.5,"..y..";"..core.formspec_escape(c.desc).."]"
            form[#form+1]="button[7.5,"..(y-0.2)..";3,0.7;choose_"..c.id..";"..c.name.."]"
        end
    else form[#form+1]="label[0.5,2;No new profession available.]" end
    form[#form+1]="button[0.5,4.3;2.5,0.75;back;Skills]"
    form[#form+1]="button_exit[8,4.3;2.5,0.75;close;Close]"
    core.show_formspec(p:get_player_name(),"lifecraft_life:profession:"..skill,table.concat(form))
end
core.register_on_player_receive_fields(function(p,form,fields)
    local skill=form:match("^lifecraft_life:profession:([a-z]+)$")
    if not skill or not L.skill_rules.labels[skill] then return end
    if fields.quit then return true end
    if fields.back then L.show_skills(p); return true end
    for key in pairs(fields) do
        local id=key:match("^choose_([a-z]+)$")
        if id then
            if L.choose_profession(p,skill,id) then
                core.chat_send_player(p:get_player_name(),"Profession selected: "..P.name(skill,id))
            end
            break
        end
    end
    show(p,skill)
    return true
end)
core.register_on_player_receive_fields(function(p,form,fields)
    if form~="lifecraft_life:skills" or fields.quit then return end
    for _,skill in ipairs(L.skill_rules.order) do
        if fields["prof_"..skill] then show(p,skill); return true end
    end
end)
