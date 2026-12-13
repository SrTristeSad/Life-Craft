-- Pure fishing rules shared by the runtime and tests.
local F={}
F.order={"carp","perch","trout","sardine","tuna","flounder"}
F.fish={
    carp={label="Carp",water="lake",seasons={1,2,3,4},start=360,finish=1560,price=30,xp=12,difficulty=1,color={183,147,74}},
    perch={label="Perch",water="lake",seasons={4},start=360,finish=1560,price=55,xp=16,difficulty=2,color={125,166,76}},
    trout={label="Rainbow trout",water="lake",seasons={2},start=360,finish=1140,price=65,xp=20,difficulty=3,color={133,175,163}},
    sardine={label="Sardine",water="sea",seasons={1,3,4},start=360,finish=1140,price=40,xp=14,difficulty=1,color={155,191,214}},
    tuna={label="Tuna",water="sea",seasons={2,4},start=360,finish=1140,price=100,xp=25,difficulty=4,color={76,123,166}},
    flounder={label="Flounder",water="sea",seasons={1,2},start=360,finish=1200,price=100,xp=22,difficulty=3,color={176,139,91}},
}
function F.available(water,season,minute)
    local out={}
    for _,key in ipairs(F.order) do
        local fish=F.fish[key]
        if fish.water==water and minute>=fish.start and minute<fish.finish then
            for _,s in ipairs(fish.seasons) do
                if s==season then out[#out+1]=key; break end
            end
        end
    end
    return out
end
function F.price(base,fisher,angler)
    return math.floor(base*(angler and 150 or fisher and 125 or 100)/100)
end
function F.width(level,difficulty)
    return math.max(0.12,math.min(0.38,0.30+level*0.012-difficulty*0.028))
end
function F.marker(elapsed,difficulty)
    local phase=(math.max(0,elapsed)*(0.6+difficulty*0.12))%2
    return phase<=1 and phase or 2-phase
end
function F.hit(marker,target,width)
    return math.abs(marker-target)<=width/2
end
function F.strike(state,hit)
    if hit then state.hits=state.hits+1 else state.misses=state.misses+1 end
    if state.hits>=3 then return "caught" end
    if state.misses>=2 then return "escaped" end
    return "continue"
end
return F
