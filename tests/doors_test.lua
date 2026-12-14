local D=dofile("mods/lifecraft_world/door_rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local P=dofile("mods/lifecraft_npcs/route_rules.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local open=P.static_grid(M,S,V)
assert(#S.doors==10)
for _,d in ipairs(S.doors) do
    local h=assert(S.plot(d.house))
    assert(not h.purchased and not S.house_node(h,d.x,d.y,d.z))
    assert(not S.house_node(h,d.x,d.y+1,d.z))
    assert(S.house_node(h,d.x,d.y-1,d.z)=="planks")
    if h.x>=0 then assert(open(d.x,d.z)) end
end
for _,state in ipairs(D.states) do for _,half in ipairs(D.halves) do
    local a,b=D.decode(D.name(state,half)); assert(a==state and b==half)
end end
assert(not D.decode("door_invalid_lower"))
assert(D.next("opening",false)=="open")
assert(D.next("open",true)=="open")
assert(D.next("open",false)=="closing")
assert(D.next("closing",true)=="open")
assert(D.next("closing",false)=="closed")
local d=S.doors[1]
assert(D.occupied(d,d) and not D.occupied(d,{x=d.x+2,y=d.y,z=d.z}))
for y=9,10 do
    local count=0
    S.visit_doors({x=-192,y=y,z=-192},{x=191,y=y,z=191},function(x,yy,z,node)
        assert(yy==y and node==D.name("closed",y==9 and "lower" or "upper")); count=count+1
    end)
    assert(count==#S.doors)
end
for _,pose in ipairs({"closed","swing","open"}) do for _,half in ipairs(D.halves) do
    local file=assert(io.open("mods/lifecraft_world/models/lc_door_"..pose.."_"..half..".obj","r"))
    local faces=0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then assert(math.abs(tonumber(x))<=.501 and math.abs(tonumber(y))<=.501 and math.abs(tonumber(z))<=.501)
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close(); assert(faces>0)
end end
print("Ten entrances, paired doors, safe close, chunk boundaries and NPC routes passed")
