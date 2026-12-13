local L={}
L.kinds={
    town_lantern={on="town_lantern",off="town_lantern_off",evening=1080,morning=390},
    residence_lamp={on="residence_lamp",off="residence_lamp_off",evening=1020,morning=420},
}
local by_name={}
for _,d in pairs(L.kinds) do by_name[d.on]=d; by_name[d.off]=d end
function L.target(name,minute)
    local d=by_name[name]
    if not d or type(minute)~="number" then return nil end
    minute=minute%1440
    return (minute>=d.evening or minute<d.morning) and d.on or d.off
end
function L.matches(name,canonical)
    local d=by_name[canonical]
    return d~=nil and (name==d.on or name==d.off)
end
return L
