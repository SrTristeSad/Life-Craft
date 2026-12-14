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
 for _,name in ipairs({"torso","head","arm_l","arm_r","forearm_l","forearm_r","leg_l","leg_r","shin_l","shin_r"}) do
    assert(data:find(name..string.char(0),1,true),id.." missing joint "..name)
 end
end
print("Villager animation ranges and bounded social encounters passed")

local V=dofile("mods/lifecraft_npcs/visual_rules.lua")
local seen={}
for _,id in ipairs(R.order) do
    local colors=V.palette(id,R.villagers[id])
    assert(#colors==16 and colors[1]==R.villagers[id].skin and colors[2]==R.villagers[id].shirt and colors[4]==R.villagers[id].hair)
    for _,color in ipairs(colors) do
        assert(#color==3)
        for _,channel in ipairs(color) do assert(channel>=0 and channel<=255 and channel%1==0) end
    end
    local file=assert(io.open("mods/lifecraft_npcs/models/lc_"..id..".obj","r"))
    local n,faces,uvs=0,0,0
    local low,high=100,-100
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            x,y,z=tonumber(x),tonumber(y),tonumber(z)
            assert(math.abs(x)<=4.1 and y>=-5.001 and y<=12.70 and math.abs(z)<=3.5,id.." model bounds")
            low=math.min(low,y); high=math.max(high,y); n=n+1
        elseif line:match("^vt ") then uvs=uvs+1
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close()
    assert(uvs==16 and n>500 and faces>600 and low==-5 and high>11)
    assert(not seen[n..":"..faces],id.." duplicate silhouette")
    seen[n..":"..faces]=true
end
print("Five distinct cozy meshes, palette continuity and ten-joint rigs passed")

for _,id in ipairs(R.order) do
 local normal="lc_"..id..".b3d"
 for _,mode in ipairs({"idle","walk","talk"}) do assert(A.mesh(id,mode)==normal) end
 if id=="bram" or id=="ada" then
  assert(A.mesh(id,"work")=="lc_"..id.."_work.b3d")
  local f=assert(io.open("mods/lifecraft_npcs/models/"..A.mesh(id,"work"),"rb"))
  local work=f:read("*a");f:close()
  local b=assert(io.open("mods/lifecraft_npcs/models/"..normal,"rb"))
  local plain=b:read("*a");b:close()
  assert(work:sub(1,4)=="BB3D" and #work>#plain and work:find("forearm_r",1,true))
 else assert(A.mesh(id,"work")==normal) end
end
print("Work-only hammer and saw meshes preserve normal NPC models")
