-- Declarative landmarks. Footprints include walls, not roof overhang.
-- All doors face south (toward the street), and have no blocking node yet.
local S={}
S.starter_bed={x=-122,y=9,z=40,node="farmhouse_bed"}
S.stations={shop={x=31,y=9,z=48,node="shop_counter"},shipping={x=-111,y=9,z=32,node="shipping_box"},livestock={x=34,y=9,z=48,node="livestock_counter"},smith={x=52,y=9,z=48,node="smith_counter"},carpenter={x=125,y=9,z=53,node="carpenter_counter"},restaurant={x=110,y=9,z=50,node="restaurant_counter"},noticeboard={x=78,y=9,z=62,node="noticeboard"},community={x=55,y=9,z=65,node="community_counter"},museum={x=26,y=9,z=64,node="museum_counter"}}
S.houses={
    {id="stable",purchased=true,x=-105,z=40,w=9,d=9,wall="planks",roof="roof_dark"},
    {id="coop",purchased=true,x=-144,z=53,w=11,d=11,wall="planks",roof="roof_red"},
    {id="barn",purchased=true,x=-126,z=59,w=15,d=13,wall="planks",roof="roof_dark"},
    {id="farmhouse",x=-124,z=32,w=13,d=11,wall="planks",roof="roof_red"},
    {id="general_store",x=25,z=41,w=13,d=10,wall="plaster",roof="roof_red"},
    {id="blacksmith",x=45,z=41,w=12,d=10,wall="stone_brick",roof="roof_dark"},
    {id="clinic",x=80,z=41,w=12,d=10,wall="plaster",roof="roof_dark"},
    {id="inn",x=101,z=41,w=15,d=12,wall="planks",roof="roof_red"},
    {id="carpentry",x=118,z=45,w=13,d=11,wall="planks",roof="roof_dark"},
    {id="museum",x=19,z=58,w=15,d=12,wall="stone_brick",roof="roof_dark"},
    {id="community_center",x=48,z=58,w=15,d=12,wall="plaster",roof="roof_dark"},
    {id="home_west",x=36,z=80,w=11,d=7,wall="planks",roof="roof_dark"},
    {id="home_east",x=88,z=80,w=11,d=7,wall="plaster",roof="roof_red"},
}
-- All structures sit on the fixed flat surface at y=8.
function S.house_node(h,x,y,z)
    local dx,dz=x-h.x,z-h.z
    local center=math.floor(h.w/2)
    local roof_y=13+math.max(0,math.min(dx,h.w-1-dx))
    if dx>=-1 and dx<=h.w and dz>=-1 and dz<=h.d and y==roof_y then
        return h.roof
    end
    if dx<0 or dx>=h.w or dz<0 or dz>=h.d then return nil end
    if y==8 then return "planks" end
    if y>=9 and y<=12 then
        local edge=dx==0 or dx==h.w-1 or dz==0 or dz==h.d-1
        if not edge then return nil end
        if dz==0 and dx==center and y<=10 then return nil end
        if y==10 and ((dz==0 or dz==h.d-1) and (dx==2 or dx==h.w-3)
          or (dx==0 or dx==h.w-1) and dz==math.floor(h.d/2)) then return "glass" end
        if (dx==0 or dx==h.w-1) and (dz==0 or dz==h.d-1) then return "trunk" end
        return h.wall
    end
    if y>=13 and y<roof_y and (dz==0 or dz==h.d-1) then return h.wall end
end
function S.visit(minp,maxp,put,include_purchased)
    for _,h in ipairs(S.houses) do
        if (include_purchased or not h.purchased) and minp.x<=h.x+h.w and maxp.x>=h.x-1 and minp.z<=h.z+h.d and maxp.z>=h.z-1 then
            for z=math.max(minp.z,h.z-1),math.min(maxp.z,h.z+h.d) do
                for x=math.max(minp.x,h.x-1),math.min(maxp.x,h.x+h.w) do
                    for y=math.max(minp.y,8),math.min(maxp.y,22) do
                        local node=S.house_node(h,x,y,z)
                        if node then put(x,y,z,node) end
                    end
                end
            end
        end
    end
    local bed=S.starter_bed
    if bed.x>=minp.x and bed.x<=maxp.x and bed.y>=minp.y and bed.y<=maxp.y and bed.z>=minp.z and bed.z<=maxp.z then
        put(bed.x,bed.y,bed.z,bed.node)
    end
    for _,s in pairs(S.stations) do
        if s.x>=minp.x and s.x<=maxp.x and s.y>=minp.y and s.y<=maxp.y and s.z>=minp.z and s.z<=maxp.z then
            put(s.x,s.y,s.z,s.node)
        end
    end
end
function S.plot(id)
    for _,h in ipairs(S.houses) do if h.id==id then return h end end
    if id=="house_upgrade" then return {id=id,x=-124,z=44,w=13,d=9,wall="planks",roof="roof_red",purchased=true} end
end
function S.reserved(x,z)
    if x>=-92 and x<=-78 and z>=65 and z<=77 then return true end
    for _,id in ipairs({"coop","barn","house_upgrade","stable"}) do
        local h=S.plot(id)
        if x>=h.x-1 and x<=h.x+h.w and z>=h.z-1 and z<=h.z+h.d then return true end
    end
    return false
end
return S
