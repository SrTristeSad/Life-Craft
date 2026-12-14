local C={}
C.order={"crops","pantry","fish","forest","mines"}
C.collections={
    crops={label="Seasonal harvest",reward=800,items={{"turnip",3},{"potato",3},{"tomato",3},{"pumpkin",2}}},
    pantry={label="Farm pantry",reward=1000,items={{"egg",3},{"milk",3},{"mayonnaise",1},{"cheese",1},{"apple",2}}},
    fish={label="Waters of the valley",reward=1000,items={{"carp",1},{"perch",1},{"trout",1},{"sardine",1},{"tuna",1},{"flounder",1}}},
    forest={label="Forest supplies",reward=600,items={{"wood",30},{"stone",20},{"fiber",10},{"herb",5}}},
    mines={label="Mountain treasures",reward=1200,items={{"coal",5},{"copper_bar",2},{"iron_bar",2},{"gold_bar",2},{"slime_gel",3}}},
}
C.final_reward=3000
function C.fixtures(floor)
    local y=floor+1
    return {
        crops={x=50,y=y,z=61},
        pantry={x=60,y=y,z=61},
        fish={x=50,y=y,z=66},
        forest={x=60,y=y,z=66},
        mines={x=55,y=y,z=68},
    }
end
function C.new() return {donations={},claimed={},finished=false} end
function C.required(id,key)
    local def=C.collections[id]
    if def then for _,row in ipairs(def.items) do if row[1]==key then return row[2] end end end
end
function C.remaining(s,id,key)
    local required=C.required(id,key)
    if not required then return 0 end
    return math.max(0,required-((s.donations[id] or {})[key] or 0))
end
function C.complete(s,id)
    local def=C.collections[id]
    if not def then return false end
    for _,row in ipairs(def.items) do if C.remaining(s,id,row[1])>0 then return false end end
    return true
end
function C.completed(s)
    local total=0
    for _,id in ipairs(C.order) do if C.complete(s,id) then total=total+1 end end
    return total
end
function C.donate(s,id,key,available)
    if type(available)~="number" or available~=math.floor(available) or available<=0 then return 0 end
    local count=math.min(available,C.remaining(s,id,key))
    if count<=0 then return 0 end
    s.donations[id]=s.donations[id] or {}
    s.donations[id][key]=(s.donations[id][key] or 0)+count
    return count
end
function C.claim(s,id)
    if s.claimed[id] or not C.complete(s,id) then return 0 end
    s.claimed[id]=true
    local reward=C.collections[id].reward
    if C.completed(s)==#C.order and not s.finished then
        s.finished=true
        reward=reward+C.final_reward
    end
    return reward
end
return C
