local B=dofile("mods/lifecraft_world/landmark_layout.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local K=dofile("mods/lifecraft_world/cache_layout.lua")
local sites=B.layout(M)
local r,c=sites[1],sites[2]
assert(#sites==2 and #r.cells>=20 and #c.cells>=200)
assert(M.zone(r.pos.x,r.pos.z)=="field" and M.zone(c.pos.x,c.pos.z)=="mountain")
local occupied={}
local function key(d) return d.x..":"..d.y..":"..d.z end
for _,s in ipairs(K.layout(M,D)) do for _,d in ipairs(s.fixtures) do occupied[key(d)]=true end end
for _,s in ipairs(sites) do
    assert(B.node(s,s.pos.x,s.pos.y,s.pos.z)=="exploration_cache")
    for _,d in ipairs(s.cells) do
        assert(not occupied[key(d)],"overlapping landmark")
        occupied[key(d)]=true
        assert(M.zone(d.x,d.z)==s.zone and not M.road(d.x,d.z))
        if s==r then
            assert(d.y>M.height(d.x,d.z) and not D.at(M,d.x,d.z))
            for dz=-2,2 do for dx=-2,2 do assert(not M.tree(d.x+dx,d.z+dz)) end end
        else
            assert(d.x>139 and d.y>-40 and d.y<=M.height(d.x,d.z)+3)
        end
    end
    for i,p in ipairs(s.walk) do
        local name=B.node(s,p.x,p.y,p.z)
        assert(name==nil or name=="air")
        if s==c then
            assert(B.node(s,p.x,p.y-1,p.z)=="cave_floor")
            assert(B.node(s,p.x,p.y+1,p.z)=="air")
            assert(B.node(s,p.x,p.y+2,p.z)=="air")
        else assert(p.y==M.height(p.x,p.z)+1) end
        if i>1 then
            local prev=s.walk[i-1]
            assert(math.abs(p.x-prev.x)+math.abs(p.z-prev.z)==1 and math.abs(p.y-prev.y)<=1)
        end
    end
    local last=s.walk[#s.walk]
    assert(math.abs(last.x-s.pos.x)+math.abs(last.z-s.pos.z)==1 and last.y==s.pos.y)
end
assert(math.abs(c.approach.y-c.entrance.y)<=1)
for dz=10,15 do for dx=-3,3 do
    local x,z=c.entrance.x+dx,c.entrance.z+dz
    assert(M.height(x,z)>=c.floor_y+7,"chamber must have natural rock above it")
end end
local count=0
B.visit(sites,{x=-192,y=-40,z=-192},{x=191,y=60,z=191},function(x,y,z,node,only_air)
    count=count+1
    assert(occupied[x..":"..y..":"..z])
end)
assert(count==#r.cells+#c.cells)
print("Two landmarks, physical cave access, clearance and non-overlapping mapgen passed")
