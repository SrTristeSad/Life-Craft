-- Finite, deterministic habitats. No wildlife spawns in farms, towns or mines.
local W={}
W.order={"rabbit","deer","fox"}
W.species={
    rabbit={label="Wild rabbit",walk=1.5,run=3.6,alert=4.5,scale={.24,.80,.38},height=.33,
        habitat="Fields",hint="Look for rabbits in open fields during daylight.",
        palette={{153,124,99},{238,227,208},{199,142,141},{45,40,38},{116,90,71},{210,199,183}}},
    deer={label="Deer",walk=1.65,run=4.6,alert=7.0,scale={.28,1.35,.46},height=1.12,
        habitat="Forest",hint="Approach forest clearings quietly during daylight.",
        palette={{161,112,68},{223,192,141},{158,112,100},{47,39,35},{108,70,46},{211,161,102}}},
    fox={label="Fox",walk=1.75,run=4.1,alert=5.5,scale={.23,.38,.53},height=.32,
        habitat="Fields and forest",hint="Look for foxes at dawn, dusk or during the night.",
        palette={{196,98,47},{237,225,202},{152,99,94},{43,37,36},{148,65,33},{222,147,73}}},
}
W.frames={idle={x=1,y=20},walk={x=21,y=40},run={x=41,y=60}}
W.fps={idle=15,walk=24,run=32}
W.max_active=12
W.radius=9
function W.habitat(kind,zone)
    return (kind=="rabbit" and zone=="field") or (kind=="deer" and zone=="forest")
        or (kind=="fox" and (zone=="forest" or zone=="field")) or false
end
function W.available(kind,minute,weather)
    if weather=="storm" then return false end
    local t=minute%1440
    if kind=="rabbit" then return weather~="snow" and t>=360 and t<1200 end
    if kind=="deer" then return t>=360 and t<1140 end
    if kind=="fox" then return t<480 or t>=1080 end
    return false
end
function W.alert(kind,sneak)
    return W.species[kind].alert*(sneak and .48 or 1)
end
function W.behavior(kind,distance,sneak,previous)
    local alert=W.alert(kind,sneak)
    if distance<=alert or (previous=="flee" and distance<=alert+1.2) then return "flee" end
    if distance<=alert+3 or (previous=="watch" and distance<=alert+4) then return "watch" end
    return "roam"
end
local function flat_clear(M,D,kind,x,z)
    if x<M.min+5 or x>M.max-5 or z<M.min+5 or z>M.max-5
        or not W.habitat(kind,M.zone(x,z)) or D.at(M,x,z) then return false end
    local h=M.height(x,z)
    for dx=-1,1 do for dz=-1,1 do
        if not W.habitat(kind,M.zone(x+dx,z+dz)) or M.tree(x+dx,z+dz)
            or math.abs(M.height(x+dx,z+dz)-h)>1 then return false end
    end end
    return true
end
function W.sites(M,D,landmarks)
    local out={}
    for gz=-7,7 do for gx=-7,7 do
        local x,z=gx*24+math.floor(M.hash(gx+53,gz-27)*9)-4,
            gz*24+math.floor(M.hash(gx-31,gz+62)*9)-4
        local zone=M.zone(x,z)
        local roll=M.hash(gx-109,gz+83)
        local kind
        if roll<.42 then
            local fox=M.hash(gx+149,gz-17)<.33
            if zone=="field" then kind=fox and "fox" or "rabbit"
            elseif zone=="forest" then kind=fox and "fox" or "deer" end
        end
        if kind then
            local best,score
            for dz=-4,4 do for dx=-4,4 do
                local cx,cz=x+dx,z+dz
                if flat_clear(M,D,kind,cx,cz) then
                    local clear=true
                    for _,s in ipairs(landmarks or {}) do
                        local p=s.pos
                        if (cx-p.x)^2+(cz-p.z)^2<18^2 then clear=false; break end
                    end
                    local d=dx^2+dz^2
                    if clear and (not score or d<score) then best={x=cx,y=M.height(cx,cz)+1,z=cz}; score=d end
                end
            end end
            if best then out[#out+1]={id=gx..":"..gz,kind=kind,pos=best} end
        end
    end end
    return out
end
function W.within(home,q)
    return (home.x-q.x)^2+(home.z-q.z)^2<=W.radius^2
end
local offsets={{1,0},{0,1},{-1,0},{0,-1}}
function W.next_cell(M,kind,home,pos,threat,passable,start)
    local best,best_score
    local current=threat and ((pos.x-threat.x)^2+(pos.z-threat.z)^2)
    for i=0,3 do
        local d=offsets[((start or 1)+i-1)%4+1]
        local x,z=pos.x+d[1],pos.z+d[2]
        local q={x=x,y=M.height(x,z)+1,z=z}
        if W.within(home,q) and W.habitat(kind,M.zone(x,z)) and math.abs(q.y-pos.y)<=1 and passable(q) then
            if not threat then return q end
            local score=(x-threat.x)^2+(z-threat.z)^2
            if score>current and (not best_score or score>best_score) then best=q; best_score=score end
        end
    end
    return best
end
-- Bounded local search: an animal can step sideways or briefly toward
-- the threat to reach a safer cell around an obstacle.
function W.escape_cell(M,kind,home,pos,threat,passable)
    if not threat then return nil end
    local function distance(q) return (q.x-threat.x)^2+(q.z-threat.z)^2 end
    local current=distance(pos)
    local queue,seen={{pos=pos,depth=0}},{}
    seen[pos.x..":"..pos.z]=true
    local best,best_score
    local index=1
    while index<=#queue do
        local row=queue[index]; index=index+1
        if row.depth<4 then
            for _,d in ipairs(offsets) do
                local x,z=row.pos.x+d[1],row.pos.z+d[2]
                local key=x..":"..z
                if not seen[key] then
                    local q={x=x,y=M.height(x,z)+1,z=z}
                    if W.within(home,q) and W.habitat(kind,M.zone(x,z))
                        and math.abs(q.y-row.pos.y)<=1 and passable(q) then
                        seen[key]=true
                        local first=row.first or q
                        queue[#queue+1]={pos=q,depth=row.depth+1,first=first}
                        local score=distance(q)
                        if score>current and (not best_score or score>best_score) then
                            best,best_score=first,score
                        end
                    end
                end
            end
        end
    end
    return best
end
function W.normalize(raw)
    local s={}
    if type(raw)~="table" then return s end
    for _,id in ipairs(W.order) do
        local v=raw[id]
        if type(v)=="table" and type(v.day)=="number" and v.day>=1 and v.day%1==0 and W.habitat(id,v.zone) then
            s[id]={day=v.day,zone=v.zone}
        end
    end
    return s
end
function W.record(state,kind,day,zone)
    if state[kind] or not W.habitat(kind,zone) or type(day)~="number" or day<1 or day%1~=0 then return false end
    state[kind]={day=day,zone=zone}
    return true
end
return W
