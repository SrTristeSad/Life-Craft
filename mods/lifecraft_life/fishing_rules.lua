-- Pure fishing rules shared by the runtime and tests.
local F={}
F.order={"carp","perch","trout","sardine","tuna","flounder","catfish","pike","salmon","eel","red_snapper","halibut"}
F.fish={
    carp={label="Carp",water="lake",seasons={1,2,3,4},start=360,finish=1560,price=30,xp=12,difficulty=1,color={183,147,74}},
    perch={label="Perch",water="lake",seasons={4},start=360,finish=1560,price=55,xp=16,difficulty=2,color={125,166,76}},
    trout={label="Rainbow trout",water="lake",seasons={2},start=360,finish=1140,price=65,xp=20,difficulty=3,color={133,175,163}},
    sardine={label="Sardine",water="sea",seasons={1,3,4},start=360,finish=1140,price=40,xp=14,difficulty=1,color={155,191,214}},
    tuna={label="Tuna",water="sea",seasons={2,4},start=360,finish=1140,price=100,xp=25,difficulty=4,color={76,123,166}},
    flounder={label="Flounder",water="sea",seasons={1,2},start=360,finish=1200,price=100,xp=22,difficulty=3,color={176,139,91}},
    catfish={label="Catfish",water="lake",seasons={1,3},start=360,finish=1440,price=200,xp=32,difficulty=5,color={102,123,102}},
    pike={label="Pike",water="lake",seasons={2,4},start=360,finish=1200,price=100,xp=24,difficulty=4,color={98,146,92}},
    salmon={label="Salmon",water="lake",seasons={3},start=360,finish=1140,price=125,xp=26,difficulty=4,color={216,131,116}},
    eel={label="Eel",water="sea",seasons={2,3},start=960,finish=1560,price=185,xp=30,difficulty=5,color={117,113,81}},
    red_snapper={label="Red snapper",water="sea",seasons={2,3},start=360,finish=1140,price=90,xp=21,difficulty=3,color={201,95,79}},
    halibut={label="Halibut",water="sea",seasons={1,2,4},start=360,finish=1200,price=110,xp=25,difficulty=4,color={134,122,96}},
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
function F.width(level,difficulty,bonus)
    return math.max(0.12,math.min(0.48,0.30+level*0.012-difficulty*0.028+(bonus or 0)))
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
F.rods={
    fishing_rod={label="Fishing rod",range=12,bonus=0,bait=false,wait=1},
    copper_rod={label="Copper fishing rod",range=15,bonus=0.04,bait=true,wait=0.9},
    iron_rod={label="Iron fishing rod",range=18,bonus=0.08,bait=true,wait=0.8},
}
function F.wait(seconds,key,bait)
    return math.max(0.8,seconds*F.rods[key].wait*(bait and F.rods[key].bait and 0.5 or 1))
end
function F.treasure(roll,pirate)
    if roll>=(pirate and 0.20 or 0.05) then return end
    local bucket=roll/(pirate and 0.20 or 0.05)
    if bucket<0.20 then return "gold_ore",2
    elseif bucket<0.50 then return "copper_ore",3
    else return "stone",3 end
end
F.trap_order={"crayfish","snail","crab","shrimp","lobster"}
F.trap_goods={
    crayfish={label="Crayfish",price=75,color={197,98,62}},
    snail={label="Snail",price=65,color={152,122,75}},
    crab={label="Crab",price=100,color={212,90,65}},
    shrimp={label="Shrimp",price=60,color={228,145,131}},
    lobster={label="Lobster",price=150,color={177,65,51}},
}
function F.trap_catch(water,roll,mariner)
    if water~="lake" and water~="sea" then return end
    if not mariner and roll<0.2 then return "water_debris" end
    local n=mariner and roll or (roll-0.2)/0.8
    if water=="lake" then return n<0.5 and "crayfish" or "snail" end
    return n<0.4 and "shrimp" or n<0.8 and "crab" or "lobster"
end
function F.trap_ready(day,due) return due>0 and day>=due end
return F
