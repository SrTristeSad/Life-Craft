local A=dofile("mods/lifecraft_animals/rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
for _,kind in ipairs(A.order) do
    local herd={}
    for i=1,4 do
        assert(A.slot(herd,kind)==i)
        local p=A.position(kind,i)
        assert(M.zone(p.x,p.z)=="farm" and M.height(p.x,p.z)==8)
        local floor
        for _,h in ipairs(S.houses) do
            if S.house_node(h,p.x,8,p.z)=="planks" then floor=true end
            assert(not S.house_node(h,p.x,9,p.z))
        end
        assert(floor)
        herd[i]=A.new(kind,i,1)
    end
    assert(not A.slot(herd,kind))
end
local a=A.new("chicken",1,1)
assert(A.feed(a,1) and not A.feed(a,1))
assert(A.pet(a,1) and not A.pet(a,1))
A.advance(a,2); assert(a.ready==0 and a.friendship==20)
A.feed(a,2); A.advance(a,3); assert(a.ready==0)
A.feed(a,3); A.advance(a,4); assert(a.ready==1)
A.advance(a,4); assert(a.ready==1)
a.ready=0
A.advance(a,8); assert(a.ready==0 and a.friendship==0)
local b=A.new("cow",1,1)
A.advance(b,6); assert(b.ready==0)
A.feed(b,6); A.advance(b,7); assert(b.ready==1)
local ledger=E.new()
assert(not E.purchase(ledger,"egg",1))
assert(E.ship(ledger,"egg",2,1,60))
assert(E.ship(ledger,"milk",1,1,150))
assert(E.settle(ledger,2)==270)
print("Livestock and shipping rules passed")

for _,kind in ipairs(A.order) do
    local baby=A.new(kind,1,10)
    local maturity=A.species[kind].maturity
    assert(math.abs(A.visual_scale(baby,10)-0.58)<0.00001)
    assert(A.visual_scale(baby,9)==A.visual_scale(baby,10))
    for age=1,maturity do
        assert(A.visual_scale(baby,10+age)>A.visual_scale(baby,9+age))
    end
    assert(A.visual_scale(baby,10+maturity)==1)
    assert(A.visual_scale(baby,100)==1)
end

assert(A.activity(359,0)=="rest")
assert(A.activity(360,0)=="roam")
assert(A.activity(1199,0)=="roam")
assert(A.activity(1200,0)=="rest")
assert(A.activity(1200,4)=="eat")
for _,kind in ipairs(A.order) do
    for _,pose in ipairs({"eat_a","eat_b","rest"}) do
        local f=assert(io.open("mods/lifecraft_animals/models/lc_"..kind.."_"..pose..".obj","r"))
        local mesh=f:read("*a"); f:close()
        assert(mesh:match("\nv ") and mesh:match("\nf "))
    end
end

for _,kind in ipairs(A.order) do
    local f=assert(io.open("mods/lifecraft_animals/models/lc_"..kind..".b3d","rb"))
    local data=f:read("*a"); f:close()
    assert(data:sub(1,4)=="BB3D" and data:find("ANIM",1,true) and data:find("BONE",1,true) and data:find("KEYS",1,true))
end

local function safe(p) return p.x>=0 and p.x<=4 and p.z>=0 and p.z<=4 and not (p.x==2 and p.z<4) end
local route=A.route({x=0,y=9,z=0},{x=4,y=9,z=0},safe,64)
assert(route and #route==12)
local prev={x=0,y=9,z=0}
for _,p in ipairs(route) do assert(safe(p) and math.abs(p.x-prev.x)+math.abs(p.z-prev.z)==1); prev=p end
assert(not A.route({x=0,y=9,z=0},{x=2,y=9,z=0},safe,64))
assert(not A.route({x=0,y=9,z=0},{x=4,y=9,z=0},safe,2))

assert(A.trough_fill(0,25)==20)
assert(A.trough_fill(19,5)==1)
assert(A.trough_fill(20,5)==0)

local hungry=A.new("cow",1,1)
assert(A.can_auto_feed(hungry,1,360))
assert(not A.can_auto_feed(hungry,1,1080))
assert(A.feed(hungry,1))
assert(not A.can_auto_feed(hungry,1,600))
assert(A.can_auto_feed(hungry,2,600))

local thirsty=A.new("cow",1,1)
assert(A.can_drink(thirsty,1,360))
assert(not A.drink(thirsty,1,1080))
assert(A.drink(thirsty,1,600))
assert(not A.drink(thirsty,1,601))
assert(A.drink(thirsty,2,600))
assert(A.water_stock(nil,true)==10)
assert(A.water_stock(0,true)==0)
assert(A.water_stock(20,true)==10)
assert(A.water_stock(5,false)==0)

local cared=A.new("cow",1,1)
cared.friendship=800; cared.fed=6; cared.watered=6; cared.petted=6
assert(A.product_quality(cared,6)=="gold")
A.advance(cared,7)
assert(cared.ready==1 and A.product_item(cared)=="milk_gold")
cared.friendship=0
assert(A.product_item(cared)=="milk_gold")
local older=A.new("cow",1,1); older.ready=1
assert(A.product_item(older)=="milk")
assert(E.prices.milk_silver.sale==156 and E.prices.milk_gold.sale==187)
