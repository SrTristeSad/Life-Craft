local A=dofile("mods/lifecraft_npcs/activity_rules.lua")
local R=dofile("mods/lifecraft_npcs/rules.lua")
local frames={}
for _,v in pairs(A.frames) do for i=v.x,v.y do assert(not frames[i]); frames[i]=true end end
for i=1,80 do assert(frames[i]) end
assert(A.animation("Walking")=="walk" and A.animation("Working")=="work")
assert(A.animation("Chatting with Mira")=="talk" and A.animation("Talking")=="talk")
assert(A.animation("Waiting for terrain")=="idle")
local m={}
assert(A.can_meet(m,"mira","bram",1,"Relaxing","At the festival",5))
assert(not A.can_meet(m,"mira","bram",1,"Working","Relaxing",1))
assert(not A.can_meet(m,"mira","bram",1,"Relaxing","Relaxing",7))
assert(not A.can_meet(m,"mira","mira",1,"Relaxing","Relaxing",0))
assert(A.record(m,"mira","bram",1))
assert(not A.record(m,"bram","mira",1))
assert(not A.can_meet(m,"bram","mira",1,"Relaxing","Relaxing",3))
assert(A.can_meet(m,"bram","mira",2,"Relaxing","Relaxing",3))
assert(A.record(m,"bram","mira",2) and m["bram:mira"].count==2)
for _,id in ipairs(R.order) do
 local file=assert(io.open("mods/lifecraft_npcs/models/lc_"..id..".b3d","rb"))
 local data=file:read("*a"); file:close()
 assert(data:sub(1,4)=="BB3D" and data:find("ANIM",1,true) and data:find("arm_r",1,true))
end
print("Villager animation ranges and bounded social encounters passed")
