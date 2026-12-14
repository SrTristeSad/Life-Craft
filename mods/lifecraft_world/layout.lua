-- All coordinates are in nodes; +Z is north.
-- Pure functions shared by the mapgen thread, gameplay and tests.
local M = {min = -192, max = 191, sea = 0, spawn = {x = -118, y = 9, z = 24}}
-- Persist a layout revision per world; the server publishes it to all
-- mapgen threads before loading this module. Standalone tests use revision 8.
M.revision=core and core.ipc_get and core.ipc_get("lifecraft_world:layout_revision") or 8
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
    -- Direct farm-to-town lane, three blocks wide; preserve the old
    -- regional roads, town destinations and transport-stop coordinates.
    if M.revision>=2 and ((math.abs(z-28)<=1 and x>=-99 and x<=24)
        or (math.abs(x-24)<=1 and z>=28 and z<=36)) then return true end
    return (math.abs(z) <= 2 and x >= -145)
        or (math.abs(x) <= 2 and z >= -85)
        or (math.abs(x+100) <= 1 and z >= 0 and z <= 14)
        or (math.abs(x-70) <= 2 and z >= 0 and z <= 82)
        or (math.abs(z-36) <= 2 and x >= 18 and x <= 122)
        or (math.abs(z-76) <= 1 and x >= 28 and x <= 116)
        or (math.abs(z-103) <= 1 and x >= 0 and x <= 125)
        or (math.abs(x-125) <= 1 and z >= 103 and z <= 122)
        or (math.abs(x+100) <= 1 and z >= 14 and z <= 28)
        or (math.abs(z-28) <= 1 and x >= -125 and x <= -99)
end
function M.lake_distance(x,z)
    return math.sqrt(((x+66)/23)^2 + ((z-126)/18)^2)
end
function M.zone(x,z)
    if not inside(x,z,M.min,M.min,M.max,M.max) then return "boundary" end
    local coast = M.coast(x)
    if z < coast then return "sea" end
    if z < coast + 15 then return "beach" end
    if M.road(x,z) then return "road" end
    if M.lake_distance(x,z) <= 1 then return "lake" end
    if M.lake_distance(x,z) <= 1.15 then return "lake_shore" end
    if inside(x,z,-151,14,-46,87) then return "farm" end
    if inside(x,z,15,14,133,86) then return "town" end
    if x >= 105 and z >= 120 then return "mountain" end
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
    if zone == "lake" then return math.floor(5 - (1-M.lake_distance(x,z))*8) end
    if zone == "lake_shore" then return 6 end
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
        rectdist(-101,0,-99,28),rectdist(68,0,72,82),
        rectdist(18,34,122,38),rectdist(28,75,116,77),
        rectdist(0,102,125,104),rectdist(124,103,126,122),rectdist(-125,27,-99,29))
    if M.revision>=2 then
        d=math.min(d,rectdist(-99,27,24,29),rectdist(23,28,25,36))
    end
    local blend = clamp(d/14,0,1)
    local base = clamp((z-coast)/4,1,8)
    local h = base + (hills-8)*blend
    if M.revision==2 then
        -- Broad, stepped natural shelves around the farm and the new lane.
        -- Keep all fixed building floors at y=8, and avoid deep bowls or
        -- isolated tall knolls around the starting region.
        local farmdist=rectdist(-151,14,-46,87)
        local lanedist=math.min(rectdist(-99,27,24,29),rectdist(23,28,25,36))
        local edge=math.min(farmdist,lanedist)
        if edge<38 then
            local t=clamp(edge/38,0,1)
            t=t*t*(3-2*t)
            local regional=clamp(h,6,12)
            h=8+(regional-8)*t
        end
    end
    if M.revision>=3 then
        -- Keep fixed building floors and roads at their original elevation.
        -- Natural shelves between the farm and town rise gradually away
        -- from each occupied plot and the direct travel corridor.
        local farmdist=rectdist(-151,14,-46,87)
        local towndist=rectdist(15,14,133,86)
        local lanedist=math.min(rectdist(-125,27,24,29),rectdist(23,28,25,36))
        local function smooth(t)
            t=clamp(t,0,1)
            return t*t*(3-2*t)
        end
        local weight=math.min(smooth(farmdist/20),smooth(towndist/20),smooth(lanedist/12))
        if weight<1 then
            local regional=clamp(h,5,15)
            h=base+(regional-base)*weight
        end
    end
    if M.revision>=8 and zone=="field" and x>=-44 and x<=-4 and z>=32 and z<=87 then
        -- A low, broad ridge in the vacant corridor between the two plots.
        -- Every edge falls back into the original terrain before reaching
        -- a road, building foundation, or fixed gameplay destination.
        local function ease(t)
            t=clamp(t,0,1)
            return t*t*(3-2*t)
        end
        local envelope=ease(math.min(x+44,-4-x)/13)*ease(math.min(z-32,87-z)/13)
        local crest=8+6*envelope
        h=math.max(h,crest)
    end
    if zone == "mountain" then
        local rise = clamp(math.min(x-105,z-120)/32,0,1)
        h = h + 23*rise*blend
    end
    local lakeblend=clamp((M.lake_distance(x,z)-1.15)/0.6,0,1)
    h=6+(h-6)*lakeblend
    local shoreblend = clamp((z-coast-15)/18,0,1)
    h = (z-coast)/4 * (1-shoreblend) + h*shoreblend
    return math.floor(clamp(h,2,40)+0.5)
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
