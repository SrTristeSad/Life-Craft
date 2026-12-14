-- Shared canopy geometry. Legacy leaves are still recognized for harvesting.
local V={}
function V.species(M,x,z)
    local n=M.hash(x+173,z-91)
    return n<0.25 and "oak" or n<0.65 and "maple" or "pine"
end
function V.leaf(kind,season,anchor)
    if anchor then return "crown_"..kind.."_"..season end
    return "leaves_"..kind.."_"..season
end
V.trunks={"tree_trunk_base","tree_trunk_middle","tree_trunk_top"}
function V.trunk(dy,height)
    return V.trunks[dy==1 and 1 or dy==height and 3 or 2]
end
function V.is_trunk(name)
    return name=="lifecraft_world:trunk" or name=="lifecraft_world:tree_trunk_base"
        or name=="lifecraft_world:tree_trunk_middle" or name=="lifecraft_world:tree_trunk_top"
end
function V.anchor(dx,dy,dz) return dx==0 and dy==1 and dz==0 end
function V.trunk_at(M,x,y,z)
    local h=M.tree(x,z)
    if not h then return end
    local dy=y-M.height(x,z)
    if dy>=1 and dy<=h then return V.trunk(dy,h) end
end
function V.crown_at(M,x,y,z)
    -- Existing leaf cells (including old saves) identify their original tree.
    -- Only the central anchor renders the whole crown.
    for dz=-2,2 do for dx=-2,2 do
        local tx,tz=x+dx,z+dz
        local h=M.tree(tx,tz)
        if h then
            local dy=y-M.height(tx,tz)-h
            if dy>=-3 and dy<=2 then
                local kind=V.species(M,tx,tz)
                local hit=false
                local function visit(a,b,c)
                    if a==-dx and b==dy and c==-dz then hit=true end
                end
                V.crown(kind,visit)
                if not hit then V.crown(kind,visit,true) end
                if hit then return kind,V.anchor(-dx,dy,-dz) end
            end
        end
    end end
end
function V.crown(kind,visit,legacy)
    local min=legacy and -1 or kind=="pine" and -3 or -1
    for dy=min,2 do
        local r
        if legacy then r=dy==2 and 1 or 2
        elseif kind=="pine" then r=dy<=-2 and 2 or dy<=0 and 1 or 0
        elseif kind=="maple" then r=dy==-1 and 1 or dy<=1 and 2 or 1
        else r=dy==2 and 1 or 2 end
        for dz=-r,r do for dx=-r,r do
            if math.abs(dx)+math.abs(dz)<=r+1 then visit(dx,dy,dz) end
        end end
    end
end
function V.owner(M,x,y,z)
    local best,dist
    for dz=-2,2 do for dx=-2,2 do
        local tx,tz=x+dx,z+dz
        local h=M.tree(tx,tz)
        if h then
            local dy=y-M.height(tx,tz)-h
            if dy>=-3 and dy<=2 then
                local d=dx*dx+dz*dz
                if not dist or d<dist then best=V.species(M,tx,tz); dist=d end
            end
        end
    end end
    return best or "oak"
end
V.decor={
    {x=66,z=58,node="town_lantern"},{x=74,z=58,node="town_lantern"},
    {x=66,z=69,node="town_lantern"},{x=74,z=69,node="town_lantern"},
    {x=64,z=62,node="town_bench"},{x=64,z=65,node="town_bench"},
    {x=84,z=63,node="town_bench"},{x=84,z=66,node="town_bench"},
    {x=67,z=61,node="town_planter"},{x=73,z=61,node="town_planter"},
    {x=67,z=67,node="town_planter"},{x=73,z=67,node="town_planter"},
    {x=83,z=59,node="town_planter"},{x=83,z=70,node="town_planter"},
    {x=28,z=39,node="town_lantern"},
    {x=48,z=39,node="town_lantern"},
    {x=82,z=39,node="town_lantern"},
    {x=104,z=39,node="town_lantern"},
    {x=121,z=43,node="town_lantern"},
    {x=39,z=78,node="town_lantern"},
    {x=91,z=78,node="town_lantern"},
    {x=53,z=56,node="town_lantern"},
}
-- Shared by generation and restoration of urban decorations.
function V.decor_pos(M,d)
    return {x=d.x,y=M.plot_floor("town")+1,z=d.z}
end
return V
