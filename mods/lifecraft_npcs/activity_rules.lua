local A={}
A.frames={idle={x=1,y=20},walk={x=21,y=40},work={x=41,y=60},talk={x=61,y=80},sit={x=81,y=100}}
A.speed={idle=12,walk=30,work=24,talk=20,sit=12}
A.social_duration=5
A.social_radius=6.5
-- Separate work mesh only while the occupational animation plays.
function A.mesh(id,mode)
    local suffix=mode=="work" and "_work" or ""
    return "lc_"..id..suffix..".b3d"
end
-- Each plaza bench has a distinct reserved approach, never a path through furniture.
A.benches={mira={x=64,y=9,z=62},bram={x=64,y=9,z=65},
    elin={x=84,y=9,z=63},ada={x=84,y=9,z=66}}
function A.seat(id,state,target,leisure)
    local b=A.benches[id]
    if not b or state~="Relaxing" or target.x~=leisure.x or target.z~=leisure.z then return end
    return b,{x=b.x,y=b.y,z=b.z-1}
end
function A.animation(status)
    if status=="Walking" then return "walk" end
    if status=="Working" then return "work" end
    if status=="Talking" or (type(status)=="string" and status:match("^Chatting with ")) then return "talk" end
    return "idle"
end
function A.social(status)
    return status=="Relaxing" or status=="Morning walk" or status=="At the festival"
end
function A.key(a,b)
    if type(a)~="string" or type(b)~="string" or a==b then return end
    if b<a then a,b=b,a end
    return a..":"..b
end
function A.can_meet(memory,a,b,day,status_a,status_b,distance)
    local k=A.key(a,b)
    return k and A.social(status_a) and A.social(status_b) and distance<=A.social_radius
        and (not memory[k] or memory[k].day~=day) or false
end
function A.record(memory,a,b,day)
    local k=A.key(a,b)
    if not k or (memory[k] and memory[k].day==day) then return false end
    memory[k]={day=day,count=(memory[k] and memory[k].count or 0)+1}
    return true
end
return A
