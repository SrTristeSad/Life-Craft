local root="mods/lifecraft_world/"
local M=dofile(root.."layout.lua")
local S=dofile(root.."structures.lua")
local T=dofile(root.."terrain_surface.lua")
local D=dofile(root.."resources.lua")
local G=dofile(root.."vegetation_layout.lua")
local K=dofile(root.."cache_layout.lua")
local B=dofile(root.."landmark_layout.lua")
local Mine=dofile(root.."mine_layout.lua")
local Q=dofile(root.."slope_rules.lua")
local sites,landmarks=K.layout(M,D),B.layout(M)
local cover=G.make(M,D,sites,landmarks)
local slope_at=Q.make(M,S,T,D,G,cover,sites,landmarks,Mine)
for mask=1,14 do
    local corners=Q.corners(mask)
    assert(Q.height(mask,0,0)==corners[1])
    assert(Q.height(mask,1,0)==corners[2])
    assert(Q.height(mask,1,1)==corners[3])
    assert(Q.height(mask,0,1)==corners[4])
    local boxes=Q.boxes(mask)
    assert(#boxes>=1 and #boxes<=16)
    -- The collision envelope must always support the visual plane,
    -- with at most half a node of vertical approximation.
    for ix=0,39 do for iz=0,39 do
        local x,z=(ix+.5)/40,(iz+.5)/40
        local visible=Q.height(mask,x,z)
        local physical=0
        for _,b in ipairs(boxes) do
            assert(b[1]>=-.5 and b[2]==-.5 and b[3]>=-.5 and b[4]<=.5 and b[5]<=.5 and b[6]<=.5)
            if x-.5>=b[1] and x-.5<=b[4] and z-.5>=b[3] and z-.5<=b[6] then physical=math.max(physical,b[5]+.5) end
        end
        assert(physical+1e-7>=visible and physical-visible<=.500001,"collision envelope")
    end end
    local file=assert(io.open(root.."models/lc_terrain_slope_"..mask..".obj","r"))
    local vertices,faces=0,0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            x,y,z=tonumber(x),tonumber(y),tonumber(z)
            assert(math.abs(x)<=.5 and math.abs(y)<=.5 and math.abs(z)<=.5)
            vertices=vertices+1
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(vertices>=9 and faces>=8)
    for _,material in ipairs(Q.materials) do
        local name=Q.name(material,mask)
        local a,b=Q.parse(name)
        assert(a==material and b==mask and Q.base(name)==material)
    end
end
assert(not Q.name("grass",0) and not Q.name("grass",15) and not Q.parse("grass"))
local counts,grid={},{}
for z=M.min,M.max do for x=M.min,M.max do
    local h=M.height(x,z)
    local base=T.surface(M,x,z,h)
    local name=slope_at(x,z,h,base)
    if name then
        local material,mask=Q.parse(name)
        local zone=M.zone(x,z)
        assert(material==base and (zone=="field" or zone=="forest" or zone=="mountain"))
        assert(not D.at(M,x,z) and not G.reserved_forage(M,x,z) and not cover(x,z) and not S.reserved(x,z))
        for dz=-1,1 do for dx=-1,1 do assert(not M.tree(x+dx,z+dz)) end end
        counts[material]=(counts[material] or 0)+1
        grid[x..":"..z]={h=h,mask=mask}
    end
end end
assert((counts.grass or 0)>100 and (counts.stone or 0)>100)
local seams=0
for z=M.min,M.max do for x=M.min,M.max do
    local a=grid[x..":"..z]
    if a then
        local b=grid[(x+1)..":"..z]
        if b then
            for j=0,4 do
                assert(math.abs(a.h+Q.height(a.mask,1,j/4)-b.h-Q.height(b.mask,0,j/4))<1e-7,"east seam")
            end
            seams=seams+1
        end
        b=grid[x..":"..(z+1)]
        if b then
            for j=0,4 do
                assert(math.abs(a.h+Q.height(a.mask,j/4,1)-b.h-Q.height(b.mask,j/4,0))<1e-7,"south seam")
            end
            seams=seams+1
        end
    end
end end
assert(seams>100)
for _,s in ipairs(sites) do for _,p in ipairs(s.fixtures) do assert(not slope_at(p.x,p.z)) end end
for _,s in ipairs(landmarks) do for _,p in ipairs(s.cells) do assert(not slope_at(p.x,p.z)) end end
assert(not slope_at(M.spawn.x,M.spawn.z) and not slope_at(Mine.entrance.x,Mine.entrance.z))
print("Natural terrain: "..counts.grass.." grassy and "..counts.stone.." rocky slopes; "..seams.." continuous mesh edges")
