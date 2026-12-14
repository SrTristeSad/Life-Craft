local F={}
F.order={"wooden_chair","wooden_table","bed","rug","floor_lamp","cabinet"}
F.items={
 wooden_chair={label="Wooden chair",level=0,ingredients={wood=12}},
 wooden_table={label="Wooden table",level=0,ingredients={wood=20}},
 bed={label="Bed",level=1,ingredients={wood=25,fiber=12}},
 rug={label="Woven rug",level=1,ingredients={fiber=15}},
 floor_lamp={label="Floor lamp",level=2,ingredients={wood=10,copper_bar=1}},
 cabinet={label="Wooden cabinet",level=2,ingredients={wood=30}},
}
F.cabinet_capacity=24
function F.backpack_grid(size)
    local n=math.max(1,math.floor(tonumber(size) or 1))
    return math.min(8,n),math.ceil(n/8)
end
function F.inside(pos,extension)
    if pos.y<9 or pos.y>12 then return false end
    if pos.x>=-123 and pos.x<=-113 and pos.z>=33 and pos.z<=41 then return true end
    return extension and pos.x>=-123 and pos.x<=-113 and pos.z>=45 and pos.z<=51 or false
end
return F
