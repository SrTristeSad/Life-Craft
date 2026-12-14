-- Continuous natural terrain on the existing integer-height world.
-- Four low-corner bits: NW, NE, SE, SW. The center is their mean.
-- Only the surface cell changes; the underlying column is never carved.
local Q={}
Q.materials={"grass","stone"}
Q.resolution=4
local eligible={field=true,forest=true,mountain=true}
local corners={{-1,-1},{1,-1},{1,1},{-1,1}}
function Q.corners(mask)
    local a={}
    for i=1,4 do a[i]=math.floor(mask/2^(i-1))%2==1 and 0 or 1 end
    return a
end
function Q.mask(M,x,z,h)
    h=h or M.height(x,z)
    if not eligible[M.zone(x,z)] then return end
    -- Leave a flat margin around roads, towns, fields owned by the player,
    -- beaches and abrupt cliffs. No change to the logical height map.
    local heights={}
    for dz=-1,1 do
        heights[dz]={}
        for dx=-1,1 do
            if not eligible[M.zone(x+dx,z+dz)] then return end
            local height=M.height(x+dx,z+dz)
            if math.abs(height-h)>1 then return end
            heights[dz][dx]=height
        end
    end
    local mask=0
    for i,d in ipairs(corners) do
        if math.min(heights[0][d[1]],heights[d[2]][0],heights[d[2]][d[1]])<h then
            mask=mask+2^(i-1)
        end
    end
    if mask>0 and mask<15 then return mask end
end
function Q.name(material,mask)
    if (material=="grass" or material=="stone") and mask and mask>=1 and mask<=14 and mask%1==0 then
        return "slope_"..material.."_"..mask
    end
end
function Q.parse(name)
    if type(name)~="string" then return end
    local material,mask=name:match("^slope_([a-z]+)_(%d+)$")
    mask=tonumber(mask)
    if Q.name(material,mask)==name then return material,mask end
end
function Q.base(name)
    return Q.parse(name) or name
end
-- Height of the triangular fan, in [0,1] relative to the node bottom.
function Q.height(mask,x,z)
    local a=Q.corners(mask)
    local nw,ne,se,sw=a[1],a[2],a[3],a[4]
    local center=(nw+ne+se+sw)/4
    if z<=x and z<=1-x then
        return nw+(ne-nw)*x+(2*center-nw-ne)*z
    elseif x>=z and x>=1-z then
        return ne+(se-ne)*z+(2*center-ne-se)*(1-x)
    elseif z>=x and z>=1-x then
        return sw+(se-sw)*x+(2*center-sw-se)*(1-z)
    end
    return nw+(sw-nw)*z+(2*center-nw-sw)*x
end
function Q.boxes(mask)
    local boxes={}
    local n=Q.resolution
    for z=0,n-1 do
        local current
        for x=0,n-1 do
            local top=0
            -- The fan's internal diagonals follow the square grid; maxima
            -- at corners suffice for this conservative collision envelope.
            for dz=0,1 do for dx=0,1 do
                top=math.max(top,Q.height(mask,(x+dx)/n,(z+dz)/n))
            end end
            if top>0 then
                if current and current[5]==top-.5 then
                    current[4]=(x+1)/n-.5
                else
                    current={x/n-.5,-.5,z/n-.5,(x+1)/n-.5,top-.5,(z+1)/n-.5}
                    boxes[#boxes+1]=current
                end
            else current=nil end
        end
    end
    return boxes
end
-- The same classifier is used by map generation and old-world migration.
function Q.make(M,S,T,D,G,cover_at,sites,landmarks,Mine)
    local excluded={}
    local function reserve(p,r)
        for dz=-r,r do for dx=-r,r do
            excluded[(p.x+dx)..":"..(p.z+dz)]=true
        end end
    end
    for _,s in ipairs(sites) do
        reserve(s.pos,2)
        for _,d in ipairs(s.fixtures) do reserve(d,2) end
    end
    for _,s in ipairs(landmarks) do
        for _,d in ipairs(s.cells) do reserve(d,2) end
        for _,d in ipairs(s.walk) do reserve(d,2) end
        if s.entrance then reserve(s.entrance,2) end
        if s.approach then reserve(s.approach,2) end
    end
    reserve(Mine.entrance,3)
    return function(x,z,h,material)
        h=h or M.height(x,z)
        material=material or T.surface(M,x,z,h)
        if material~="grass" and material~="stone" then return end
        local mask=Q.mask(M,x,z,h)
        if not mask then return end
        if excluded[x..":"..z] or S.reserved(x,z)
            or D.at(M,x,z) or G.reserved_forage(M,x,z) or cover_at(x,z) then return end
        -- Retain exact original flat grass below trees and adjacent tappers.
        for dz=-1,1 do for dx=-1,1 do
            if M.tree(x+dx,z+dz) then return end
        end end
        return Q.name(material,mask)
    end
end
return Q
