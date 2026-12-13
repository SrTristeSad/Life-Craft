-- All coordinates are in nodes; +Z is north.
-- Pure functions shared by the mapgen thread, gameplay and tests.
local M = {min = -192, max = 191, sea = 0, spawn = {x = -100, y = 9, z = 32}}
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function inside(x,z,x1,z1,x2,z2)
    return x >= x1 and x <= x2 and z >= z1 and z <= z2
end
function M.hash(x,z)
    local n = (x * 73856093 + z * 19349663) % 2147483647
    return ((n % 65521) * 48271) % 2147483647 / 2147483647
end
function M.coast(x)
    return -110 + math.floor(5 * math.sin(x / 31) + 3 * math.sin(x / 13))
end
function M.road(x,z)
    return (math.abs(z) <= 2 and x >= -145)
        or (math.abs(x) <= 2 and z >= -85)
        or (math.abs(x+100) <= 1 and z >= 0 and z <= 14)
        or (math.abs(x-70) <= 2 and z >= 0 and z <= 34)
end
function M.zone(x,z)
    if not inside(x,z,M.min,M.min,M.max,M.max) then return "boundary" end
    local coast = M.coast(x)
    if z < coast then return "sea" end
    if z < coast + 15 then return "beach" end
    if M.road(x,z) then return "road" end
    if inside(x,z,-151,14,-46,87) then return "farm" end
    if inside(x,z,15,14,133,86) then return "town" end
    if z >= 98 or (x <= -157 and z >= -65) then return "forest" end
    return "field"
end
function M.height(x,z)
    local zone = M.zone(x,z)
    local coast = M.coast(x)
    if zone == "boundary" then return 8 end
    if zone == "sea" then return math.max(-20, math.floor((z-coast)/4)) end
    if zone == "beach" then return math.floor((z-coast)/3) end
    if zone == "farm" or zone == "town" then return 8 end
    if zone == "road" then
        return math.floor(clamp((z-coast)/4, 1, 8))
    end
    -- Smooth hills; flatten near important plots and transport corridors.
    local hills = 8 + 3 * math.sin(x/22) + 3 * math.cos(z/26)
        + 1.5 * math.sin((x+z)/11)
    if zone == "forest" then hills = hills + 4 end
    local function rectdist(x1,z1,x2,z2)
        return math.max(0,x1-x,x-x2,z1-z,z-z2)
    end
    local d = math.min(rectdist(-151,14,-46,87),rectdist(15,14,133,86),
        rectdist(-145,-2,191,2),rectdist(-2,-85,2,191),
        rectdist(-101,0,-99,14),rectdist(68,0,72,34))
    local blend = clamp(d/14,0,1)
    local base = clamp((z-coast)/4,1,8)
    local h = base + (hills-8)*blend
    local shoreblend = clamp((z-coast-15)/18,0,1)
    h = (z-coast)/4 * (1-shoreblend) + h*shoreblend
    return math.floor(clamp(h,2,22)+0.5)
end
function M.tree(x,z)
    local zone = M.zone(x,z)
    if zone ~= "forest" and zone ~= "field" then return nil end
    -- One candidate per 7x7 cell; no overlaps or trees on roads.
    local gx,gz = math.floor(x/7),math.floor(z/7)
    local tx = gx*7+2+math.floor(M.hash(gx,gz)*3)
    local tz = gz*7+2+math.floor(M.hash(gx+73,gz-41)*3)
    if x ~= tx or z ~= tz then return nil end
    if M.hash(gx-31,gz+59) > (zone=="forest" and 0.84 or 0.12) then return nil end
    for dz=-2,2 do
        for dx=-2,2 do
            local q=M.zone(x+dx,z+dz)
            if q~="forest" and q~="field" then return nil end
        end
    end
    return 4+math.floor(M.hash(x+91,z)*3)
end
function M.exit(x,z)
    if x >= 186 and math.abs(z)<=3 then return "east" end
    if z >= 186 and math.abs(x)<=3 then return "north" end
end
return M
