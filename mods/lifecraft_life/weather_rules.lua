local W={}
W.labels={sun="Clear",rain="Rain",storm="Storm",snow="Snow"}
function W.season(day) return math.floor((math.max(1,day)-1)/28)%4+1 end
function W.kind(day)
    day=math.max(1,math.floor(day))
    local season=W.season(day)
    local date=(day-1)%28+1
    if day==1 or date==({13,20,16,25})[season] then return "sun" end
    local roll=((day*48271)%2147483647*16807)%2147483647/2147483647
    if season==4 then return roll<0.45 and "snow" or "sun" end
    local chance=({0.30,0.20,0.35})[season]
    if roll<chance then return season==2 and roll<0.07 and "storm" or "rain" end
    return "sun"
end
function W.waters(day)
    local kind=W.kind(day)
    return kind=="rain" or kind=="storm"
end
W.delays={artifact_spot=7,wild_herb=3,weeds=3,fallen_branch=5,loose_rock=7,tree=14,mine=3}
function W.due(kind,day) return day+assert(W.delays[kind]) end
return W
