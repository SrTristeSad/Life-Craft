local M=dofile("mods/lifecraft_world/mine_layout.lua")
local R=dofile("mods/lifecraft_mines/rules.lua")
local W=dofile("mods/lifecraft_world/layout.lua")
assert(W.height(M.entrance.x,M.entrance.z)==8)
assert(M.node(125,9,122)=="mine_entrance")
local counts={}
for level=1,M.count do
    local s=M.spawn(level)
    assert(M.level_at(s)==level)
    assert(M.node(s.x,s.y,s.z)=="air")
    assert(M.node(s.x,s.y+1,s.z)=="air")
    assert(M.node(s.x,s.y-1,s.z)=="mine_wall")
    local q=M.exit(level); assert(M.node(q.x,q.y,q.z)=="mine_exit")
    q=M.down(level); assert(M.node(q.x,q.y,q.z)==(level<M.count and "mine_down" or "air"))
    q=M.lift(level); assert(M.node(q.x,q.y,q.z)==(M.checkpoint(level) and "mine_lift" or "air"))
    for z=M.z1,M.z2 do for x=M.x1,M.x2 do
        local n=M.node(x,s.y,z)
        if R.ores[n] then counts[n]=(counts[n] or 0)+1 end
    end end
end
for key in pairs(R.ores) do assert((counts[key] or 0)>0,key) end
assert(not M.level_at({x=0,y=-100,z=0}))
assert(R.checkpoint(4)==1 and R.checkpoint(9)==5 and R.checkpoint(15)==15)
assert(R.damage(12,false,false,false,false,0.5)==12)
assert(R.damage(12,true,true,false,false,0.5)==14)
assert(R.damage(12,false,false,true,true,0.06)==36)
assert(R.health(true)==125)
print("Mine layout and combat rules passed")
