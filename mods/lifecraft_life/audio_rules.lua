local A={}
A.defaults={effects=80,ambience=60}
A.sounds={"step_soft","step_hard","wood","metal","water","bird","insect","rain","chicken","cow"}
A.known={}
for _,name in ipairs(A.sounds) do A.known[name]=true end
function A.volume(value,default)
    if value==nil or value=="" then return default end
    local n=tonumber(value)
    if not n or n~=n or n<0 or n>100 or n~=math.floor(n) then return nil end
    return n
end
function A.ambience(zone,weather,minute,outdoors,underground)
    if underground or not outdoors then return nil end
    if weather=="rain" or weather=="storm" then return "rain" end
    if zone=="sea" or zone=="beach" or zone=="lake" or zone=="lake_shore" then return "water" end
    if zone=="boundary" then return nil end
    if minute>=1140 or minute<420 then return "insect" end
    return "bird"
end
function A.footstep(name)
    if name=="lifecraft_world:planks" or name=="lifecraft_world:stone" or
        name=="lifecraft_world:stone_brick" or name=="lifecraft_world:mine_wall" then return "step_hard" end
    return "step_soft"
end
function A.step_progress(previous,dx,dz,grounded,attached)
    local d=math.sqrt(dx*dx+dz*dz)
    if not grounded or attached or d>3 then return 0,false end
    local total=previous+d
    if total>=0.85 then return total%0.85,true end
    return total,false
end
function A.animal(kind)
    if kind=="chicken" or kind=="cow" then return kind end
end
function A.work(id)
    return id=="bram" and "metal" or id=="ada" and "wood" or nil
end
return A
