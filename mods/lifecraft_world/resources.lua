-- Pure deterministic surface debris placement, independent of chunk generation order.
local D={}
function D.at(M,x,z)
    local zone=M.zone(x,z)
    if zone~="farm" and zone~="field" and zone~="forest" then return end
    -- Leave farmhouse, shipping box, spawn, and access paths clear.
    if zone=="farm" and (x< -105 or z<37) then return end
    local gx,gz=math.floor(x/4),math.floor(z/4)
    if x~=gx*4+math.floor(M.hash(gx+11,gz+17)*4) or z~=gz*4+math.floor(M.hash(gx-21,gz+32)*4) then return end
    local n=M.hash(gx+91,gz-83)
    if n>(zone=="farm" and 0.62 or 0.24) then return end
    for dz=-2,2 do for dx=-2,2 do
        if M.tree(x+dx,z+dz) then return end
    end end
    local t=M.hash(gx-137,gz+61)
    if zone~="farm" and t<0.08 then return "artifact_spot" end
    if t<0.30 then return "loose_rock"
    elseif t<0.60 then return "fallen_branch"
    elseif t<0.90 or zone=="farm" then return "weeds"
    else return "wild_herb" end
end
return D
