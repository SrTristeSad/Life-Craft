-- Declarative landmarks. Footprints include walls, not roof overhang.
-- All doors face south (toward the street), and have no blocking node yet.
local S={}
local path=core and core.get_modpath("lifecraft_world") or "mods/lifecraft_world"
local M=dofile(path.."/layout.lua")
-- Optional floor resolver for isolated geometry tests. Normal game loading
-- always uses the persisted world's plot elevation.
local floor_override=...
local function floor_at(x,z)
    local plot=M.plot_at(x,z)
    if not plot then return 8 end
    return (floor_override and floor_override(plot)) or M.plot_floor(plot)
end
function S.house_floor(h)
    return floor_at(h.x,h.z)
end
local function elevation(x,z,y)
    return y+floor_at(x,z)-8
end
local prefab=dofile((core and core.get_modpath("lifecraft_world") or "mods/lifecraft_world").."/farmhouse_prefab_layout.lua")
S.farmhouse_prefab=prefab
local town=dofile((core and core.get_modpath("lifecraft_world") or "mods/lifecraft_world").."/town_prefab_layout.lua")
S.town_prefab=town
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
-- Furniture is part of the shared landmark layout, not a separate overlay.
S.interiors={
    {house="general_store",x=27,y=9,z=43,node="shop_shelf"},
    {house="general_store",x=27,y=9,z=45,node="shop_shelf"},
    {house="general_store",x=36,y=9,z=45,node="shop_shelf"},
    {house="general_store",x=27,y=9,z=48,node="supply_crate"},
    {house="general_store",x=36,y=9,z=48,node="interior_lamp"},
    {house="blacksmith",x=51,y=9,z=46,node="smith_anvil"},
    {house="blacksmith",x=46,y=9,z=48,node="smith_forge"},
    {house="blacksmith",x=46,y=9,z=46,node="supply_crate"},
    {house="blacksmith",x=55,y=9,z=48,node="smith_rack"},
    {house="blacksmith",x=55,y=9,z=43,node="interior_lamp"},
    {house="clinic",x=82,y=9,z=44,node="clinic_cot"},
    {house="clinic",x=82,y=9,z=47,node="medicine_cabinet"},
    {house="clinic",x=88,y=9,z=47,node="clinic_desk"},
    {house="clinic",x=89,y=9,z=44,node="dining_chair"},
    {house="clinic",x=88,y=9,z=44,node="dining_table"},
    {house="clinic",x=90,y=9,z=48,node="interior_lamp"},
    {house="inn",x=109,y=9,z=47,node="inn_hearth"},
    {house="inn",x=113,y=9,z=49,node="pantry_shelf"},
    {house="inn",x=105,y=9,z=44,node="dining_table"},
    {house="inn",x=113,y=9,z=44,node="dining_table"},
    {house="inn",x=104,y=9,z=44,node="dining_chair"},
    {house="inn",x=114,y=9,z=44,node="dining_chair"},
    {house="inn",x=103,y=9,z=50,node="interior_lamp"},
    {house="carpentry",x=124,y=9,z=51,node="carpenter_bench"},
    {house="carpentry",x=119,y=9,z=48,node="carpenter_rack"},
    {house="carpentry",x=120,y=9,z=53,node="lumber_stack"},
    {house="carpentry",x=129,y=9,z=53,node="lumber_stack"},
    {house="carpentry",x=128,y=9,z=47,node="interior_lamp"},
    {house="carpentry",x=125,y=9,z=48,node="dining_table"},
    {house="carpentry",x=126,y=9,z=48,node="dining_chair"},
    {house="home_west",x=41,y=9,z=85,node="residence_bed_green"},
    {house="home_west",x=41,y=9,z=84,node="residence_bed_green_foot"},
    {house="home_west",x=37,y=9,z=84,node="residence_wardrobe"},
    {house="home_west",x=43,y=9,z=82,node="dining_table"},
    {house="home_west",x=44,y=9,z=82,node="dining_chair"},
    {house="home_west",x=45,y=9,z=85,node="residence_bookcase"},
    {house="home_west",x=37,y=9,z=81,node="residence_lamp"},
    {house="home_east",x=94,y=9,z=85,node="residence_bed_blue"},
    {house="home_east",x=94,y=9,z=84,node="residence_bed_blue_foot"},
    {house="home_east",x=89,y=9,z=84,node="residence_wardrobe"},
    {house="home_east",x=95,y=9,z=82,node="dining_table"},
    {house="home_east",x=96,y=9,z=82,node="dining_chair"},
    {house="home_east",x=97,y=9,z=85,node="residence_trunk"},
    {house="home_east",x=89,y=9,z=81,node="residence_lamp"},
    {house="clinic",x=85,y=9,z=48,node="residence_bed_green"},
    {house="clinic",x=85,y=9,z=47,node="residence_bed_green_foot"},
    {house="clinic",x=81,y=9,z=48,node="residence_wardrobe"},
    {house="clinic",x=84,y=9,z=48,node="residence_lamp"},
    {house="inn",x=104,y=9,z=49,node="residence_bed_blue"},
    {house="inn",x=104,y=9,z=48,node="residence_bed_blue_foot"},
    {house="inn",x=102,y=9,z=47,node="residence_wardrobe"},
    {house="inn",x=102,y=9,z=50,node="residence_lamp"},
    {house="carpentry",x=122,y=9,z=49,node="residence_bed_green"},
    {house="carpentry",x=122,y=9,z=48,node="residence_bed_green_foot"},
    {house="carpentry",x=119,y=9,z=46,node="residence_wardrobe"},
    {house="carpentry",x=120,y=9,z=46,node="residence_lamp"},
    {house="carpentry",x=123,y=9,z=49,node="residence_trunk"},
}
S.residences={
    mira={x=41,y=9,z=85,node="residence_bed_green"},
    bram={x=94,y=9,z=85,node="residence_bed_blue"},
    elin={x=85,y=9,z=48,node="residence_bed_green"},
    rowan={x=104,y=9,z=49,node="residence_bed_blue"},
    ada={x=122,y=9,z=49,node="residence_bed_green"},
}
S.workstations={
    mira={x=31,y=9,z=48,node="shop_counter"},
    bram={x=51,y=9,z=46,node="smith_anvil"},
    elin={x=88,y=9,z=47,node="clinic_desk"},
    rowan={x=109,y=9,z=47,node="inn_hearth"},
    ada={x=124,y=9,z=51,node="carpenter_bench"},
}
-- Fixture coordinates in the declarations are authored at the reference
-- floor of 8; translate them once for the active world.
local function place(d)
    d.y=elevation(d.x,d.z,d.y)
end
for _,d in ipairs(S.interiors) do place(d) end
for _,d in pairs(S.residences) do place(d) end
for _,d in pairs(S.workstations) do place(d) end
for _,d in pairs(S.stations) do place(d) end
place(S.starter_bed)
-- Prefab templates are authored at y=8, independent of world elevation.
function S.house_node(h,x,y,z)
    y=y-S.house_floor(h)+8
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
-- Fixed structures retain logical geometry; the farmhouse and town use baked visual sections.
S.architecture_names={}
for _,color in ipairs({"roof_red","roof_dark"}) do
    for _,shape in ipairs({"rise","fall","ridge","eave"}) do
        S.architecture_names[#S.architecture_names+1]=color.."_"..shape
    end
end
for _,wall in ipairs({"planks","plaster","stone_brick"}) do
    for _,piece in ipairs({"jamb_left","jamb_right","lintel"}) do
        S.architecture_names[#S.architecture_names+1]=wall.."_"..piece
    end
end
for _,name in ipairs(prefab.names) do S.architecture_names[#S.architecture_names+1]=name end
for _,name in ipairs(town.names) do S.architecture_names[#S.architecture_names+1]=name end
function S.legacy_architecture(h,x,y,z,node)
    if not node or h.x<0 or h.purchased then return node end
    y=y-S.house_floor(h)+8
    local dx,dz=x-h.x,z-h.z
    if node==h.roof then
        local shape
        if dx<0 or dx>=h.w then shape="eave"
        elseif h.w%2==1 and dx==math.floor(h.w/2) then shape="ridge"
        elseif dx<h.w/2 then shape="rise" else shape="fall" end
        return node.."_"..shape
    end
    if node==h.wall and dz==0 then
        local center=math.floor(h.w/2)
        if y>=9 and y<=10 and dx==center-1 then return node.."_jamb_left" end
        if y>=9 and y<=10 and dx==center+1 then return node.."_jamb_right" end
        if y==11 and math.abs(dx-center)<=1 then return node.."_lintel" end
    end
    return node
end
function S.architecture(h,x,y,z,node)
    if not node then return nil end
    local template_y=y-S.house_floor(h)+8
    if h.id=="farmhouse" then return prefab.variant(x-h.x,template_y,z-h.z,node) end
    if town.cells[h.id] then return town.variant(h.id,x-h.x,template_y,z-h.z,node) end
    return S.legacy_architecture(h,x,y,z,node)
end
-- Only original or exact previous-generation visual nodes are eligible.
function S.town_upgrade_at(x,y,z,current)
    for _,h in ipairs(S.houses) do
        if town.cells[h.id] and x>=h.x-1 and x<=h.x+h.w and z>=h.z-1 and z<=h.z+h.d then
            local base=S.house_node(h,x,y,z)
            if base and (current==base or current==S.legacy_architecture(h,x,y,z,base)) then
                local target=S.architecture(h,x,y,z,base)
                if target~=current and town.defs[target] then return target end
            end
        end
    end
end
function S.architecture_at(x,y,z,node)
    for _,h in ipairs(S.houses) do
        if (h.x>=0 or h.id=="farmhouse") and not h.purchased and x>=h.x-1 and x<=h.x+h.w and z>=h.z-1 and z<=h.z+h.d then
            if S.house_node(h,x,y,z)==node then return S.architecture(h,x,y,z,node) end
        end
    end
    return node
end
-- Rooftop details are anchored directly above the actual ridge cell.
-- Their vertical coordinates follow the persisted building floor.
S.roof_details={}
local chimney_by_house={
    farmhouse="chimney_brick",inn="chimney_brick",
    blacksmith="chimney_stone",home_west="chimney_stone",
    home_east="chimney_brick",
}
for _,h in ipairs(S.houses) do
    local kind=chimney_by_house[h.id]
    if kind and not h.purchased then
        local dx=math.floor(h.w/2)
        local y=S.house_floor(h)+5+math.min(dx,h.w-1-dx)
        S.roof_details[#S.roof_details+1]={house=h.id,x=h.x+dx,y=y+1,z=h.z+h.d-3,node=kind}
    end
end
function S.visit_roof_details(minp,maxp,put)
    for _,d in ipairs(S.roof_details) do
        if d.x>=minp.x and d.x<=maxp.x and d.y>=minp.y and d.y<=maxp.y and d.z>=minp.z and d.z<=maxp.z then
            put(d.x,d.y,d.z,d.node)
        end
    end
end
-- Door overlay is separate from logical building geometry and NPC route grids.
S.doors={}
for _,h in ipairs(S.houses) do
    if not h.purchased then
        S.doors[#S.doors+1]={x=h.x+math.floor(h.w/2),y=S.house_floor(h)+1,z=h.z,house=h.id,wall=h.wall}
    end
end
function S.visit_doors(minp,maxp,put)
    for _,d in ipairs(S.doors) do
        if d.x>=minp.x and d.x<=maxp.x and d.z>=minp.z and d.z<=maxp.z then
            if d.y>=minp.y and d.y<=maxp.y then put(d.x,d.y,d.z,"door_closed_lower") end
            if d.y+1>=minp.y and d.y+1<=maxp.y then put(d.x,d.y+1,d.z,"door_closed_upper") end
        end
    end
end
function S.visit(minp,maxp,put,include_purchased)
    for _,h in ipairs(S.houses) do
        if (include_purchased or not h.purchased) and minp.x<=h.x+h.w and maxp.x>=h.x-1 and minp.z<=h.z+h.d and maxp.z>=h.z-1 then
            for z=math.max(minp.z,h.z-1),math.min(maxp.z,h.z+h.d) do
                for x=math.max(minp.x,h.x-1),math.min(maxp.x,h.x+h.w) do
                    local floor=S.house_floor(h)
                    for y=math.max(minp.y,floor),math.min(maxp.y,floor+14) do
                        local node=S.house_node(h,x,y,z)
                        if node then put(x,y,z,S.architecture(h,x,y,z,node)) end
                    end
                end
            end
        end
    end
    for _,d in ipairs(S.interiors) do
        if d.x>=minp.x and d.x<=maxp.x and d.y>=minp.y and d.y<=maxp.y and d.z>=minp.z and d.z<=maxp.z then
            put(d.x,d.y,d.z,d.node)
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
