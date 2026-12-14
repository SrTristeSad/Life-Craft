-- Deterministic decorative cover. It does not consume collectible resources.
local G={}
G.kinds={"grass_tuft","meadow_flower","fern","shrub","reed","dune_grass"}
G.labels={grass_tuft="Meadow grass",meadow_flower="Wildflowers",fern="Forest fern",shrub="Wild shrub",reed="Lakeside reeds",dune_grass="Dune grass"}
local known={}
for _,kind in ipairs(G.kinds) do known[kind]=true end
function G.name(kind,season)
    if not known[kind] or type(season)~="number" or season%1~=0 or season<1 or season>4 then return nil end
    return "cover_"..kind.."_"..season
end
function G.parse(name)
    local kind,season=name:match("^cover_([a-z_]+)_([1-4])$")
    if known[kind] then return kind,tonumber(season) end
end
function G.matches(a,b)
    local x,y=G.parse(a),G.parse(b)
    return x~=nil and x==y
end
function G.reserved_forage(M,x,z)
    local gx,gz=math.floor(x/8),math.floor(z/8)
    return x==gx*8+1+math.floor(M.hash(gx+35,gz-56)*6)
        and z==gz*8+1+math.floor(M.hash(gx-71,gz+13)*6)
end
-- Vary orientation without altering the original placement grid.
function G.rotation(M,x,z)
 return math.floor(M.hash(x+731,z-419)*4)%4
end
function G.habitat(M,x,z)
    -- Smooth coordinate-based patches, without random state or chunk seams.
    local a=math.sin(x/13+math.cos(z/21))
    local b=math.cos(z/17+math.sin(x/25))
    return (a+b+2)/4
end
-- Small ornamental beds away from buildings, roads and festival slots.
G.gardens={
    {x1=58,x2=63,z1=71,z2=74},
    {x1=79,x2=84,z1=72,z2=74},
    {x1=95,x2=98,z1=59,z2=62},
    {x1=105,x2=110,z1=59,z2=62},
}
function G.garden(M,x,z)
    if (M.revision or 1)<7 or M.zone(x,z)~="town" then return end
    for _,b in ipairs(G.gardens) do
        if x>=b.x1 and x<=b.x2 and z>=b.z1 and z<=b.z2 then
            -- Alternating flowers and low grass; keep a central walking strip.
            if (x==61 and z==73) or z==b.z1+1 or G.reserved_forage(M,x,z) then return end
            if (x+z)%3==0 then return "grass_tuft" end
            return "meadow_flower"
        end
    end
end
function G.make(M,D,sites,landmarks)
    local excluded={}
    local function protect(x,z,r)
        for dx=-r,r do for dz=-r,r do excluded[(x+dx)..":"..(z+dz)]=true end end
    end
    for _,s in ipairs(sites) do for _,d in ipairs(s.fixtures) do protect(d.x,d.z,2) end end
    for _,s in ipairs(landmarks) do
        for _,d in ipairs(s.cells) do protect(d.x,d.z,1) end
        for _,d in ipairs(s.walk) do protect(d.x,d.z,1) end
        if s.approach then protect(s.approach.x,s.approach.z,1) end
    end
    return function(x,z)
        local zone=M.zone(x,z)
        if zone=="town" then
            if not excluded[x..":"..z] then return G.garden(M,x,z) end
            return nil
        end
        if zone~="field" and zone~="forest" and zone~="lake_shore" and zone~="beach" then return nil end
        if excluded[x..":"..z] then return nil end
        local gx,gz=math.floor(x/3),math.floor(z/3)
        if x~=gx*3+math.floor(M.hash(gx+225,gz-17)*3)
            or z~=gz*3+math.floor(M.hash(gx-112,gz+94)*3) then return nil end
        local limit=zone=="forest" and .72 or zone=="field" and .58 or .46
        -- Broad habitat patches make meadows and forest floors less uniform.
        -- Keep the candidate grid and exclusions identical in legacy layouts.
        if (M.revision or 1)>=4 then
            local patch=G.habitat(M,x,z)
            if zone=="field" then limit=.36+.60*patch
            elseif zone=="forest" then limit=.62+.34*patch end
        end
        if M.hash(gx+811,gz-191)>limit or G.reserved_forage(M,x,z) or D.at(M,x,z) then return nil end
        for dx=-2,2 do for dz=-2,2 do
            if M.tree(x+dx,z+dz) then return nil end
        end end
        local roll=M.hash(gx-691,gz+315)
        if zone=="lake_shore" then return "reed" end
        if zone=="beach" then return M.height(x,z)>=2 and "dune_grass" or nil end
        if zone=="forest" then return roll<.50 and "fern" or roll<.78 and "shrub" or "grass_tuft" end
        if (M.revision or 1)>=4 then
            local patch=G.habitat(M,x,z)
            if patch>.65 then
                return roll<.30 and "grass_tuft" or roll<.92 and "meadow_flower" or "shrub"
            elseif patch<.35 then
                return roll<.70 and "grass_tuft" or roll<.83 and "meadow_flower" or "shrub"
            end
        end
        return roll<.47 and "grass_tuft" or roll<.82 and "meadow_flower" or "shrub"
    end
end
return G
