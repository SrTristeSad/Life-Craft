local A=dofile("mods/lifecraft_npcs/activity_rules.lua")
local R=dofile("mods/lifecraft_npcs/rules.lua")
local frames={}
for _,v in pairs(A.frames) do for i=v.x,v.y do assert(not frames[i]); frames[i]=true end end
for i=1,140 do assert(frames[i]) end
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
 for _,name in ipairs({"torso","head","arm_l","arm_r","forearm_l","forearm_r","leg_l","leg_r","shin_l","shin_r","eye_l","eye_r","mouth"}) do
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
print("Five distinct cozy meshes, palette continuity and thirteen-joint rigs passed")

for _,id in ipairs(R.order) do
 local normal="lc_"..id..".b3d"
 for _,mode in ipairs({"idle","walk","talk","sit","sleep"}) do assert(A.mesh(id,mode)==normal) end
 do
  assert(A.mesh(id,"work")=="lc_"..id.."_work.b3d")
  local f=assert(io.open("mods/lifecraft_npcs/models/"..A.mesh(id,"work"),"rb"))
  local work=f:read("*a");f:close()
  local b=assert(io.open("mods/lifecraft_npcs/models/"..normal,"rb"))
  local plain=b:read("*a");b:close()
  assert(work:sub(1,4)=="BB3D" and #work>#plain and work:find("forearm_r",1,true))
 end
end
print("Five work-only accessory meshes preserve normal NPC models")

-- Read little-endian scale-key chunks directly; Lua 5.1 has no unpack.
local function u32(data,p)
 local a,b,c,d=data:byte(p,p+3)
 return a+b*256+c*65536+d*16777216
end
for _,id in ipairs(R.order) do
 for _,suffix in ipairs({"","_work","_meal"}) do
  local f=assert(io.open("mods/lifecraft_npcs/models/lc_"..id..suffix..".b3d","rb"))
  local data=f:read("*a");f:close()
  for _,name in ipairs({"eye_l","eye_r","mouth"}) do
   local pos=1
   local found
   while true do
    local p=data:find("NODE",pos,true)
    if not p then break end
    if data:sub(p+8,p+8+#name)==name..string.char(0) then found=p;break end
    pos=p+4
   end
   assert(found,id.." missing facial node "..name)
   local p=found+8+#name+1+40
   assert(data:sub(p,p+3)=="BONE")
   p=p+8+u32(data,p+4)
   assert(data:sub(p,p+3)=="KEYS" and u32(data,p+8)==2)
   assert(u32(data,p+4)==4+140*16)
   local changed=false
   for frame=1,140 do
    local k=p+12+(frame-1)*16
    assert(u32(data,k)==frame)
    local y=u32(data,k+8)
    if name=="mouth" and frame>=61 and frame<=80 then changed=changed or y>1065353216
    elseif name~="mouth" and frame<=20 then changed=changed or y<1065353216
    elseif name~="mouth" and frame>=101 and frame<=120 then assert(y>0 and y<1065353216)
    elseif name=="mouth" and frame>=121 then assert(y>=1065353216)
    else assert(y==1065353216) end
   end
   assert(changed,id.." facial animation is static")
  end
 end
end
print("Facial scale tracks verified on all fifteen animated models")

for _,id in ipairs(R.order) do
 local v=R.villagers[id]
 local _,state=R.destination(id,400,1,"sun")
 assert(A.meal_tables[id],id.." missing meal table")
 if A.meal_tables[id] then
  assert(state=="Eating breakfast")
  assert(A.mesh(id,"eat")=="lc_"..id.."_meal.b3d")
  local f=assert(io.open("mods/lifecraft_npcs/models/"..A.mesh(id,"eat"),"rb"))
  local data=f:read("*a");f:close()
  local b=assert(io.open("mods/lifecraft_npcs/models/"..A.mesh(id,"idle"),"rb"))
  local plain=b:read("*a");b:close()
  assert(data:sub(1,4)=="BB3D" and #data>#plain)
 else
  assert(state~="Eating breakfast" and A.mesh(id,"eat")==A.mesh(id,"idle"))
 end
 local _,working=R.destination(id,720,1,"sun")
 assert(working=="Working")
end
print("Breakfast schedule and meal models verified")
