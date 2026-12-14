-- Visual surface classification; terrain height, region and water IDs are unchanged.
local T={}
T.variants={"sand_wet","sand_pebbles","road_rural","road_paved","plaza_paving"}
function T.base(name)
    if name=="sand_wet" or name=="sand_pebbles" then return "sand" end
    if name=="road_rural" or name=="road_paved" then return "road" end
    if name=="plaza_paving" then return "grass" end
    return name
end
function T.surface(M,x,z,h,zone)
    zone=zone or M.zone(x,z)
    h=h or M.height(x,z)
    if zone=="sea" or zone=="lake" then return "sand" end
    if zone=="beach" then
        local distance=z-M.coast(x)
        if distance<=3 then return "sand_wet" end
        if distance<=8 and M.hash(x+153,z-279)<.38 then return "sand_pebbles" end
        return "sand"
    end
    if zone=="lake_shore" then
        local d=M.lake_distance(x,z)
        if d<=1.055 then return "sand_wet" end
        if d<=1.11 and M.hash(x-157,z+201)<.55 then return "sand_pebbles" end
        return "sand"
    end
    if zone=="town" and (M.revision or 1)>=6 then
        -- Public square and its east/west entrance, without changing height.
        -- Leave landscaped corners and existing planter beds green.
        if x>=74 and x<=82 and z>=58 and z<=70 then
            return "plaza_paving"
        end
        if x>=64 and x<=73 and z>=63 and z<=64 then
            return "plaza_paving"
        end
    end
    if zone=="road" then
        if (M.revision or 1)>=5 then
            if x>=15 and x<=133 and z>=14 and z<=86 then return "road_paved" end
            if x<15 and z>=0 and z<=87 then return "road_rural" end
        end
        return "road"
    end
    if zone=="mountain" and h>=19 then return "stone" end
    return "grass"
end
return T
