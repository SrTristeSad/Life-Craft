local A={}
A.species={
    chicken={label="Chicken",price=800,maturity=3,product="egg",capacity=4},
    cow={label="Cow",price=1500,maturity=5,product="milk",capacity=4},
}
A.order={"chicken","cow"}
A.hay_price=100
A.hay_pack=10
function A.new(kind,slot,day)
    assert(A.species[kind] and slot>=1 and slot<=A.species[kind].capacity)
    return {kind=kind,slot=slot,born=day,processed=day,fed=0,petted=0,friendship=0,ready=0}
end
function A.age(a,day) return math.max(0,day-a.born) end
function A.advance(a,day)
    if day<=a.processed then return end
    local elapsed=day-a.processed
    local fed=a.fed>=a.processed and a.fed<day
    local kind=A.species[a.kind]
    if fed and A.age(a,a.fed+1)>=kind.maturity then
        a.ready=math.min(1,a.ready+1)
    end
    local hungry=elapsed-(fed and 1 or 0)
    a.friendship=math.max(0,a.friendship-hungry*10)
    a.processed=day
end
function A.feed(a,day)
    A.advance(a,day)
    if a.fed==day then return false end
    a.fed=day
    a.friendship=math.min(1000,a.friendship+5)
    return true
end
function A.pet(a,day)
    A.advance(a,day)
    if a.petted==day then return false end
    a.petted=day
    a.friendship=math.min(1000,a.friendship+15)
    return true
end
function A.slot(herd,kind)
    local used={}
    for _,a in ipairs(herd) do if a.kind==kind then used[a.slot]=true end end
    for i=1,A.species[kind].capacity do if not used[i] then return i end end
end
function A.position(kind,slot)
    local x,z
    if kind=="chicken" then x,z=-141,56 else x,z=-122,62 end
    return {x=x+((slot-1)%2)*3,y=9,z=z+math.floor((slot-1)/2)*3}
end
return A
