-- Four seasonal knowledge challenges. All questions refer to Life Craft's
-- established game rules. Progress is bounded to the most recent festival.
local F={}
local M=dofile((core and core.get_modpath("lifecraft_world") or "mods/lifecraft_world").."/layout.lua")
local floor_override=...
local town_y=(floor_override or M.plot_floor("town"))+1
F.slots={
    {x=75,y=town_y,z=62,kind="stall"},
    {x=81,y=town_y,z=62,kind="stall"},
    {x=75,y=town_y,z=68,kind="banner"},
    {x=81,y=town_y,z=68,kind="banner"},
}
F.prize={0,25,50,100}
F.games={
    seed_fair={title="Seed selection",theme=1,questions={
        {text="Which crop grows outdoors in spring?",choices={"Tomato","Turnip","Pumpkin"},answer=2,hint="Turnips grow in spring."},
        {text="How many watered growth days does a basic turnip need?",choices={"4","6","8"},answer=1,hint="A basic turnip takes four watered growth days."},
        {text="Which crop grows back after harvesting?",choices={"Potato","Tulip","Tomato"},answer=3,hint="Tomatoes regrow after harvesting."},
    }},
    summer_picnic={title="Picnic kitchen",theme=2,questions={
        {text="Which two ingredients make vegetable soup?",choices={"Turnip and potato","Egg and cheese","Apple and milk"},answer=1,hint="Soup uses turnip and potato."},
        {text="What is added to carp to make grilled fish?",choices={"Stone","Wild herb","Wool"},answer=2,hint="Grilled fish uses a wild herb."},
        {text="Which ingredient goes with egg in a cheese omelette?",choices={"Honey","Apple","Cheese"},answer=3,hint="A cheese omelette uses egg and cheese."},
    }},
    harvest_fair={title="Harvest judging",theme=3,questions={
        {text="Which basic crop has the highest base sale price?",choices={"Turnip","Pumpkin","Potato"},answer=2,hint="A basic pumpkin sells for 320 G."},
        {text="Which grade is worth more than silver?",choices={"Normal","Neither","Gold"},answer=3,hint="Gold quality has the highest crop grade."},
        {text="Which machine turns crops into preserves?",choices={"Preserves jar","Loom","Oil maker"},answer=1,hint="The preserves jar processes crops into preserves."},
    }},
    winter_feast={title="Winter fishing knowledge",theme=4,questions={
        {text="Which fish is found in the lake all year?",choices={"Carp","Salmon","Rainbow trout"},answer=1,hint="Carp are available in all four seasons."},
        {text="Which of these lake fish is available in winter?",choices={"Rainbow trout","Catfish","Perch"},answer=3,hint="Perch are winter lake fish."},
        {text="Where can you catch tuna in winter?",choices={"Lake","Sea","Both"},answer=2,hint="Tuna are sea fish."},
    }},
}
function F.new(day) return {day=day,index=1,score=0,claimed=false} end
function F.normalize(raw,day)
    if type(raw)~="table" or raw.day~=day then return F.new(day) end
    local index=tonumber(raw.index)
    local score=tonumber(raw.score)
    if not index or index%1~=0 or index<1 or index>4 or not score or score%1~=0 or score<0 or score>index-1 then return F.new(day) end
    return {day=day,index=index,score=score,claimed=raw.claimed==true}
end
function F.question(state,game)
    return not state.claimed and game and game.questions[state.index] or nil
end
function F.answer(state,game,index,choice)
    local q=F.question(state,game)
    if not q or index~=state.index or type(choice)~="number" or choice%1~=0 or choice<1 or choice>#q.choices then return nil end
    local correct=choice==q.answer
    if correct then state.score=state.score+1 end
    state.index=state.index+1
    return correct,q.hint
end
function F.claim(state)
    if state.claimed or state.index~=4 then return nil end
    state.claimed=true
    return F.prize[state.score+1]
end
function F.fixture_name(event,slot)
    local game=event and F.games[event.id]
    if not game then return nil end
    return "lifecraft_npcs:festival_"..slot.kind.."_"..game.theme
end
return F
