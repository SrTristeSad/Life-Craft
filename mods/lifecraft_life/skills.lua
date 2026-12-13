local L=lifecraft_life
local S=dofile(core.get_modpath("lifecraft_life").."/skill_rules.lua")
L.skill_rules=S
function L.skill_xp(p,key)
    if not S.labels[key] then return 0 end
    return math.max(0,p:get_meta():get_int("lc_xp_"..key))
end
function L.skill_level(p,key) return S.level(L.skill_xp(p,key)) end
function L.skill_cost(p,key,base) return S.cost(base,L.skill_level(p,key)) end
function L.add_xp(p,key,amount)
    if not S.labels[key] or type(amount)~="number" or amount<=0 then return end
    local xp=L.skill_xp(p,key)
    local next_xp=S.add(xp,amount)
    p:get_meta():set_int("lc_xp_"..key,next_xp)
    if next_xp>xp and L.notify then L.notify(p,"xp_"..key,S.labels[key].." XP",next_xp-xp) end
    local old,new=S.level(xp),S.level(next_xp)
    if new>old then
        core.chat_send_player(p:get_player_name(),S.labels[key].." reached level "..new.."!")
        if L.notify then L.notify(p,"level_"..key,S.labels[key].." reached level "..new.."!") end
        if (old<5 and new>=5) or (old<10 and new>=10) then
            core.chat_send_player(p:get_player_name(),"A profession choice is available in Skills.")
        end
    end
end
function L.show_skills(p)
    local form={"formspec_version[4]size[11,7.1]label[0.5,0.4;Skills]"}
    for i,key in ipairs(S.order) do
        local y=0.85+(i-1)*1.05
        local xp=L.skill_xp(p,key)
        local lv=S.level(xp)
        local low=S.thresholds[lv+1]
        local high=S.thresholds[lv+2] or low
        local fraction=lv==10 and 1 or math.max(0,math.min(1,(xp-low)/(high-low)))
        form[#form+1]="label[0.5,"..y..";"..S.labels[key].."  |  Level "..lv.." / 10]"
        form[#form+1]="label[5.6,"..y..";"..xp.." / "..high.." XP]"
        form[#form+1]="button[8.2,"..(y-0.18)..";2.3,0.55;prof_"..key..";Professions]"
        form[#form+1]="box[0.5,"..(y+0.4)..";10,0.18;#4B5148]"
        if fraction>0 then form[#form+1]="box[0.5,"..(y+0.4)..";"..(10*fraction)..",0.18;#83B65E]" end
    end
    form[#form+1]="button_exit[8.5,6.2;2,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),"lifecraft_life:skills",table.concat(form))
end
core.register_chatcommand("skills",{description="View skill progress",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Player not connected." end
    L.show_skills(p)
    return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
    if form=="" and fields.lc_skills then L.show_skills(p); return true end
end)
