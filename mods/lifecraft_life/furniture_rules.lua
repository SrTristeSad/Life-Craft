local F={}
F.order={"wooden_chair","wooden_table","bed","rug","floor_lamp","cabinet","storage_chest","storage_chest_large","workbench"}
F.items={
 wooden_chair={label="Wooden chair",level=0,ingredients={wood=12}},
 wooden_table={label="Wooden table",level=0,ingredients={wood=20}},
 bed={label="Bed",level=1,ingredients={wood=25,fiber=12}},
 rug={label="Woven rug",level=1,ingredients={fiber=15}},
 floor_lamp={label="Floor lamp",level=2,ingredients={wood=10,copper_bar=1}},
 cabinet={label="Wooden cabinet",level=2,ingredients={wood=30}},
 storage_chest={label="Wooden chest",level=0,ingredients={wood=20}},
 storage_chest_large={label="Reinforced chest",level=2,ingredients={wood=40,iron_bar=2}},
 workbench={label="Workbench",level=0,ingredients={wood=25,stone=5}},
}
F.cabinet_capacity=24
F.storage={
    cabinet={capacity=F.cabinet_capacity,outdoor=false},
    storage_chest={capacity=24,outdoor=true},
    storage_chest_large={capacity=48,outdoor=true},
}
F.storage_page_size=24
function F.storage_page(size,page)
    local count=math.max(1,math.floor(tonumber(size) or 1))
    local pages=math.ceil(count/F.storage_page_size)
    page=math.max(1,math.min(pages,math.floor(tonumber(page) or 1)))
    local offset=(page-1)*F.storage_page_size
    return page,pages,offset,math.ceil(math.min(F.storage_page_size,count-offset)/8)
end
-- Empty name restores the default label. The byte limit never truncates UTF-8.
function F.storage_name(raw)
    if type(raw)~="string" or raw:find("%c") then return nil end
    local value=raw:match("^%s*(.-)%s*$")
    if #value>48 then return nil end
    return value
end
function F.storage_floor(id,floor,house,owned_floor,ground)
    local def=F.storage[id]
    if not def then return false end
    if house and floor=="lifecraft_world:planks" then return true end
    if owned_floor then return true end
    return def.outdoor and ground and floor=="lifecraft_world:grass" or false
end
function F.outdoor_piece(id)
    return id=="workbench" or F.storage[id] and F.storage[id].outdoor or false
end
function F.outdoor_floor(id,floor,house,owned_floor,ground)
    if id~="workbench" then return F.storage_floor(id,floor,house,owned_floor,ground) end
    return (house and floor=="lifecraft_world:planks") or owned_floor
        or (ground and floor=="lifecraft_world:grass") or false
end
function F.backpack_grid(size)
    local n=math.max(1,math.floor(tonumber(size) or 1))
    return math.min(8,n),math.ceil(n/8)
end
-- A furnished starter room, with the central entrance-to-rear route clear.
F.starter={
    {x=-122,y=9,z=35,id="cabinet",rotation=3},
    {x=-115,y=9,z=38,id="wooden_table",rotation=0},
    {x=-116,y=9,z=38,id="wooden_chair",rotation=3},
    {x=-121,y=9,z=40,id="floor_lamp",rotation=0},
    {x=-118,y=9,z=37,id="rug",rotation=0},
}
function F.inside(pos,extension)
    if pos.y<9 or pos.y>12 then return false end
    if pos.x>=-123 and pos.x<=-113 and pos.z>=33 and pos.z<=41 then return true end
    return extension and pos.x>=-123 and pos.x<=-113 and pos.z>=45 and pos.z<=51 or false
end
return F
