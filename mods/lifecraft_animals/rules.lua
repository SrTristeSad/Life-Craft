local A={}
A.species={
    chicken={label="Chicken",price=800,maturity=3,product="egg",capacity=4,interval=1,gestation=3},
    cow={label="Cow",price=1500,maturity=5,product="milk",capacity=4,interval=1,gestation=5},
    sheep={label="Sheep",price=2500,maturity=6,product="wool",capacity=4,interval=3,gestation=5},
    goat={label="Goat",price=2200,maturity=5,product="goat_milk",capacity=4,interval=2,gestation=5},
    pig={label="Pig",price=4000,maturity=8,product="truffle",capacity=4,interval=1,gestation=6,pasture_only=true},
}
A.order={"chicken","cow","sheep","goat","pig"}
A.hay_price=100
A.hay_pack=10
function A.new(kind,slot,day)
    assert(A.species[kind] and slot>=1 and slot<=A.species[kind].capacity)
    return {kind=kind,slot=slot,born=day,processed=day,fed=0,petted=0,friendship=0,ready=0,last_product=0,grazed=0}
end
function A.age(a,day) return math.max(0,day-a.born) end
function A.visual_scale(a,day)
    local progress=math.min(1,A.age(a,day)/A.species[a.kind].maturity)
    return 0.58+0.42*progress
end
function A.activity(minute,feeding)
    if feeding and feeding>0 then return "eat" end
    if minute>=1200 or minute<360 then return "rest" end
    return "roam"
end
function A.product_quality(a,day)
    if a.fed~=day or a.watered~=day then return "normal" end
    if a.friendship>=800 and a.petted==day then return "gold" end
    if a.friendship>=400 then return "silver" end
    return "normal"
end
function A.product_item(a)
    local key=A.species[a.kind].product
    local q=a.ready_quality
    return (q=="silver" or q=="gold") and key.."_"..q or key
end
function A.advance(a,day)
    if day<=a.processed then return end
    local elapsed=day-a.processed
    local fed=a.fed>=a.processed and a.fed<day
    local kind=A.species[a.kind]
    if fed and A.age(a,a.fed+1)>=kind.maturity and a.ready<1
        and a.fed+1-(a.last_product or 0)>=kind.interval
        and (not kind.pasture_only or a.grazed==a.fed) then
        a.ready=1
        a.ready_quality=A.product_quality(a,a.fed)
        a.last_product=a.fed+1
    end
    local hungry=elapsed-(fed and 1 or 0)
    a.friendship=math.max(0,a.friendship-hungry*10)
    a.processed=day
end
function A.feed(a,day,pasture)
    A.advance(a,day)
    if a.fed==day then return false end
    a.fed=day
    if pasture then a.grazed=day end
    a.friendship=math.min(1000,a.friendship+(pasture and 10 or 5))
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
    for _,a in ipairs(herd) do
        if a.kind==kind then
            used[a.slot]=true
            if a.birth_slot then used[a.birth_slot]=true end
        end
    end
    for i=1,A.species[kind].capacity do if not used[i] then return i end end
end
function A.breed(herd,a,day)
    local species=A.species[a.kind]
    if a.birth_day or a.friendship<200 or a.fed~=day or A.age(a,day)<species.maturity then return false end
    local slot=A.slot(herd,a.kind)
    if not slot then return false end
    for _,b in ipairs(herd) do
        if b~=a and b.kind==a.kind and not b.birth_day and (b.breed_cooldown or 0)<=day
            and b.friendship>=200 and b.fed==day and A.age(b,day)>=species.maturity then
            if (a.breed_cooldown or 0)>day then return false end
            a.birth_slot=slot
            a.birth_day=day+species.gestation
            a.breed_cooldown=a.birth_day+3
            b.breed_cooldown=a.birth_day+3
            return true
        end
    end
    return false
end
function A.births(herd,day)
    local babies={}
    for _,a in ipairs(herd) do
        if a.birth_day and day>=a.birth_day then
            babies[#babies+1]=A.new(a.kind,a.birth_slot,a.birth_day)
            A.advance(babies[#babies],day)
            a.birth_day=nil; a.birth_slot=nil
        end
    end
    for _,b in ipairs(babies) do herd[#herd+1]=b end
    return #babies
end
local positions={
    chicken={{-141,56},{-138,56},{-141,59},{-138,59}},
    cow={{-122,62},{-119,62},{-122,65},{-119,65}},
    sheep={{-124,62},{-116,62},{-124,65},{-116,65}},
    goat={{-124,68},{-121,68},{-124,70},{-121,70}},
    pig={{-117,68},{-114,68},{-117,70},{-114,70}},
}
function A.position(kind,slot)
    local p=positions[kind][slot]
    return {x=p[1],y=9,z=p[2]}
end
function A.pasture(pos,kind)
    if pos.y~=9 then return false end
    if kind=="chicken" then return pos.x>=-143 and pos.x<=-135 and pos.z>=66 and pos.z<=78 end
    return pos.x>=-126 and pos.x<=-112 and pos.z>=74 and pos.z<=85
end
-- Bounded four-neighbour search; all visited cells must be loaded and safe.
function A.route(from,to,allowed,limit)
    if from.y~=to.y or not allowed(from) or not allowed(to) then return nil end
    local function key(p) return p.x..":"..p.z end
    local queue={from}
    local seen={[key(from)]=true}
    local prev={}
    local head=1
    while head<=#queue and head<=(limit or 512) do
        local p=queue[head]; head=head+1
        if key(p)==key(to) then
            local path={}
            while prev[key(p)] do table.insert(path,1,p); p=prev[key(p)] end
            return path
        end
        for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
            local q={x=p.x+d[1],y=p.y,z=p.z+d[2]}
            local k=key(q)
            if not seen[k] and allowed(q) and #queue<(limit or 512) then
                seen[k]=true; prev[k]=p; queue[#queue+1]=q
            end
        end
    end
end
A.trough_capacity=20
function A.trough_fill(stock,count)
    return math.max(0,math.min(count,A.trough_capacity-stock))
end
function A.can_auto_feed(animal,day,minute)
    return animal.fed~=day and minute>=360 and minute<1080
end
A.water_capacity=10
function A.can_drink(animal,day,minute)
    return animal.watered~=day and minute>=360 and minute<1080
end
function A.drink(animal,day,minute)
    if not A.can_drink(animal,day,minute) then return false end
    animal.watered=day
    return true
end
function A.water_stock(stored,filled)
    if not filled then return 0 end
    if stored==nil then return A.water_capacity end
    return math.max(0,math.min(A.water_capacity,stored))
end
return A
