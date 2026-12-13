-- Independent experience tracks, shared thresholds.
local S={order={"farming","mining","foraging","fishing","combat"},
    labels={farming="Farming",mining="Mining",foraging="Foraging",fishing="Fishing",combat="Combat"},
    thresholds={0,100,380,770,1300,2150,3300,4800,6900,10000,15000}}
function S.level(xp)
    local level=0
    for i=2,#S.thresholds do
        if xp<S.thresholds[i] then break end
        level=i-1
    end
    return level
end
function S.add(xp,amount)
    return math.min(S.thresholds[11],math.max(0,math.floor(xp))+math.max(0,math.floor(amount)))
end
function S.cost(base,level)
    return math.max(1,base-math.floor(level/3))
end
return S
