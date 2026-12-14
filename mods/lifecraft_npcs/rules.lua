local N={}
local M=dofile((core and core.get_modpath("lifecraft_world") or "mods/lifecraft_world").."/layout.lua")
local floor_override=...
local town_y=(floor_override or M.plot_floor("town"))+1
local C=dofile((core and core.get_modpath("lifecraft_npcs") or "mods/lifecraft_npcs").."/calendar_rules.lua")
N.calendar=C
local function at(x,z) return {x=x,y=town_y,z=z} end
N.villagers={
    mira={name="Mira",job="Shopkeeper",shirt={88,143,95},hair={104,61,37},skin={233,183,140},
        home=at(42,85),work=at(31,49),leisure=at(65,60),
        intro="Welcome to town! I sell seeds at the general store.",
        lines={"A good harvest starts with good seeds.","The shop is open from nine to five.","Have you explored the forest yet?"},
        loved={turnip=true,tomato=true},disliked={stone=true}},
    bram={name="Bram",job="Blacksmith",shirt={126,78,55},hair={62,46,38},skin={194,137,99},
        home=at(93,85),work=at(51,47),leisure=at(72,60),
        intro="New farmer? I am Bram, the village blacksmith.",
        lines={"Good tools make hard work easier.","The mountain has plenty of stone.","I prefer a quiet evening after work."},
        loved={stone=true},disliked={fiber=true}},
    elin={name="Elin",job="Healer",shirt={225,224,200},hair={183,125,59},skin={241,203,164},
        home=at(86,48),work=at(88,46),leisure=at(78,60),
        intro="I look after the villagers. Remember to take breaks.",
        lines={"Do not forget to rest.","Wild herbs can be quite useful.","The lake is peaceful in the afternoon."},
        loved={herb=true},disliked={stone=true}},
    ada={name="Ada",job="Carpenter",shirt={178,123,75},hair={82,47,31},skin={220,161,115},
        home=at(121,49),work=at(124,52),leisure=at(83,61),
        intro="I build houses and animal shelters. Bring me wood and stone.",
        lines={"A solid foundation matters.","Keep your building plots clear.","There is always room to improve a farm."},
        loved={wood=true},disliked={fiber=true}},
    rowan={name="Rowan",job="Innkeeper",shirt={83,111,163},hair={81,52,36},skin={170,116,86},
        home=at(105,49),work=at(109,46),leisure=at(76,57),
        intro="Welcome! I run the inn. Come by after a long day.",
        lines={"There is always a story at the inn.","The beach is lovely this time of year.","Fresh vegetables are a cook's best friend."},
        loved={potato=true,pumpkin=true},disliked={stone=true}},
}
N.order={"mira","bram","elin","rowan","ada"}
-- Separate destinations from friendship state. Weather never changes shop hours.
N.places={
    mira={home="West residence",work="General store",leisure="Town plaza",alternate=at(61,73),alt_name="Northern walk"},
    bram={home="East residence",work="Smithy",leisure="Town plaza",alternate=at(75,73),alt_name="Northern walk"},
    elin={home="Clinic residence",work="Clinic",leisure="Town plaza",alternate=at(94,56),alt_name="Clinic garden"},
    rowan={home="Inn residence",work="Inn",leisure="Town plaza",alternate=at(100,57),alt_name="Inn garden"},
    ada={home="Workshop residence",work="Carpentry",leisure="Town plaza",alternate=at(115,62),alt_name="Workshop yard"},
}
N.festival_spots={mira=at(76,63),bram=at(78,63),elin=at(80,63),rowan=at(76,66),ada=at(80,66)}
function N.destination(id,minute,day,weather)
    local v,places=N.villagers[id],N.places[id]
    if not v then return end
    if C.event_open(day,minute) then return N.festival_spots[id],"At the festival","Festival plaza" end
    local start=id=="rowan" and 660 or 540
    local finish=id=="rowan" and 1260 or 1020
    local sheltered=weather=="rain" or weather=="storm" or weather=="snow"
    if minute>=start and minute<finish then return v.work,"Working",places.work end
    if minute>=start-45 and minute<start then return v.work,"Going to work",places.work end
    if minute>=finish and minute<1320 then
        if sheltered then return v.home,"Resting indoors",places.home end
        if (day%2==0) or id=="rowan" then return places.alternate,"Relaxing",places.alt_name end
        return v.leisure,"Relaxing",places.leisure
    end
    -- A short meal before the morning walk; no changes to working hours.
    if minute>=390 and minute<420 then
        return v.home,"Eating breakfast",places.home
    end
    if minute>=420 and minute<start-45 then
        if sheltered then return v.home,"Staying indoors",places.home end
        if day%2==0 then return places.alternate,"Morning walk",places.alt_name end
        return v.leisure,"Morning walk",places.leisure
    end
    return v.home,"At home",places.home
end
function N.new_relation() return {points=0,talk_day=0,gift_day=0,gift_week=-1,gifts=0,met=false} end
function N.talk(r,day)
    if r.talk_day==day then return false end
    r.talk_day=day
    r.met=true
    r.points=math.min(2500,r.points+20)
    return true
end
function N.gift_value(id,item)
    local v=N.villagers[id]
    if not v then return end
    item=item:gsub("_silver$",""):gsub("_gold$","")
    if v.loved[item] then return 80,"Loved" end
    if v.disliked[item] then return -20,"Disliked" end
    if ({turnip=true,potato=true,tomato=true,pumpkin=true,herb=true,wood=true,stone=true,fiber=true,field_snack=true,apple=true,egg=true,milk=true,cheese=true,mayonnaise=true,carp=true})[item] then return 25,"Liked" end
end
function N.gift(r,id,item,day)
    if r.gift_day==day then return false,"One gift per day." end
    local week=math.floor((day-1)/7)
    local count=r.gift_week==week and r.gifts or 0
    local birthday=C.birthday(id,day)
    if count>=2 and not birthday then return false,"Two gifts per week." end
    local value,reaction=N.gift_value(id,item)
    if not value then return false,"That item cannot be gifted." end
    r.gift_week=week
    r.gifts=count+(birthday and 0 or 1)
    r.gift_day=day
    r.met=true
    if birthday then value=value*8; reaction=reaction.." - birthday bonus!" end
    r.points=math.max(0,math.min(2500,r.points+value))
    return true,reaction
end
function N.hearts(r) return math.floor(r.points/250) end
return N
