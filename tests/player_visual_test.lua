local P=dofile("mods/lifecraft_life/player_visual_rules.lua")
assert(P.state({}, {x=0,z=0}, false)=="idle")
assert(P.state({up=true}, {x=1,z=0}, false)=="walk")
assert(P.state({up=true}, {x=0,z=0}, false)=="idle")
assert(P.state({dig=true}, {x=0,z=0}, false)=="dig")
assert(P.state({up=true,RMB=true}, {x=1,z=0}, false)=="walk_dig")
assert(P.state({up=true}, {x=1,z=0}, true)=="ride")
local frames={}
for _,v in pairs(P.frames) do for i=v.x,v.y do assert(not frames[i]);frames[i]=true end end
for i=1,100 do assert(frames[i]) end
local model=assert(io.open("mods/lifecraft_life/models/lc_player.b3d","rb"))
assert(model:read(4)=="BB3D"); model:close()
assert(P.cameras.free.mode=="any" and P.cameras.third.mode=="third")
print("Player movement states, animation ranges and model header passed")
