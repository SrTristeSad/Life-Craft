local P=dofile("mods/lifecraft_life/player_visual_rules.lua")
assert(P.state({}, {x=0,z=0}, false)=="idle")
assert(P.state({up=true}, {x=1,z=0}, false)=="walk")
assert(P.state({up=true}, {x=0,z=0}, false)=="idle")
assert(P.state({dig=true}, {x=0,z=0}, false)=="dig")
assert(P.state({up=true,RMB=true}, {x=1,z=0}, false)=="walk_dig")
assert(P.state({up=true}, {x=1,z=0}, true)=="ride")
local frames={}
for _,v in pairs(P.frames) do for i=v.x,v.y do assert(not frames[i]);frames[i]=true end end
for i=1,160 do assert(frames[i]) end
assert(P.attachment("lifecraft_life:garden_seat")=="sit")
assert(P.attachment("lifecraft_life:horse")=="ride")
assert(P.state({up=true},{x=1,z=0},"sit",true,true)=="sit")
assert(P.state({},{x=0,z=0},false,true,false)=="carry")
assert(P.state({up=true},{x=1,z=0},false,true,false)=="walk_carry")
assert(P.state({dig=true},{x=0,z=0},false,false,true)=="idle")
assert(P.state({up=true,dig=true},{x=1,z=0},false,false,true)=="walk")
assert(P.carry("lifecraft_life:wood",{}) and not P.carry("lifecraft_life:axe",{}))
assert(P.carry("lifecraft_life:turnip_gold",{turnip={}}))
assert(not P.carry("lifecraft_life:turnip_seed",{turnip={}}))
assert(not P.carry("other:wood",{}))
assert(P.fade_alpha(0)==255 and P.fade_alpha(.6)==128 and P.fade_alpha(1.2)==0)
local model=assert(io.open("mods/lifecraft_life/models/lc_player.b3d","rb"))
local data=model:read("*a"); model:close()
assert(data:sub(1,4)=="BB3D" and data:find("shin_l",1,true) and data:find("shin_r",1,true))
-- Verify the model's ANIM chunk actually declares the new final frame.
local function i32(pos)
 local a,b,c,d=data:byte(pos,pos+3)
 return a+b*256+c*65536+d*16777216
end
local anim=assert(data:find("ANIM",1,true))
assert(i32(anim+4)==12 and i32(anim+12)==160)
assert(P.cameras.free.mode=="any" and P.cameras.third.mode=="third")
print("Player movement states, animation ranges and model header passed")

for _,def in pairs(P.cameras) do
 assert(math.abs(def.back.x)<=10 and def.back.y>=-10 and def.back.y<=15 and math.abs(def.back.z)<=5)
 assert(def.fov>=70 and def.fov<=86)
end
assert(P.cameras.farm.mode=="third" and P.cameras.farm.back.y>P.cameras.third.back.y)
assert(P.cameras.shoulder.back.x~=0)

-- All visual variants must share the entire existing animation contract,
-- including the child forearm tool joint and original torso attachment.
local A=dofile("mods/lifecraft_life/appearance_rules.lua")
local seen={}
local function int32(s,p)
 local a,b,c,d=s:byte(p,p+3)
 return a+b*256+c*65536+d*16777216
end
for hairstyle=1,#A.options.hairstyle do
 for outfit=1,#A.options.outfit do
  local mesh=A.mesh({hairstyle=hairstyle,outfit=outfit})
  assert(not seen[mesh]); seen[mesh]=true
  local file=assert(io.open("mods/lifecraft_life/models/"..mesh,"rb"))
  local b=file:read("*a"); file:close()
  assert(b:sub(1,4)=="BB3D" and int32(b,5)==#b-8)
  local anim=assert(b:find("ANIM",1,true))
  assert(int32(b,anim+4)==12 and int32(b,anim+12)==160)
  for _,joint in ipairs({"torso","head","arm_l","arm_r","forearm_l","forearm_r","leg_l","leg_r","shin_l","shin_r"}) do
   assert(b:find(joint..string.char(0),1,true),mesh.." missing "..joint)
  end
 end
end
local mesh=assert(io.open("mods/lifecraft_life/models/lc_player.obj","r"))
local n,faces,uvs=0,0,0
local floor=100
for line in mesh:lines() do
 local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
 if x then
  x,y,z=tonumber(x),tonumber(y),tonumber(z)
  assert(math.abs(x)<=3.65 and y>=0 and y<=17.8 and math.abs(z)<=3)
  floor=math.min(floor,y); n=n+1
 elseif line:match("^f ") then faces=faces+1
 elseif line:match("^vt ") then uvs=uvs+1 end
end
mesh:close()
assert(floor==0 and n>1000 and faces>1000 and uvs==16)
print("Eight avatar variants, preserved animations, grip joint and dimensions passed")

assert(P.eye_height>1.5 and P.eye_height<1.78)
assert(P.cameras.third.back.y>=8 and P.cameras.third.back.z<0)
local camera,mode,pitch=P.camera_plan("",false)
assert(camera.mode=="third" and mode=="third" and pitch==P.recovery_pitch and pitch>0)
camera,mode,pitch=P.camera_plan("first",false)
assert(camera.mode=="first" and mode=="first" and pitch==nil)
camera,mode,pitch=P.camera_plan("first",true)
assert(camera.mode=="third" and mode=="third" and pitch==P.recovery_pitch)
assert(P.camera_name("invalid")=="third")
print("Wide camera presets and explicit non-teleporting view reset passed")

-- Front-facing iris vertices must now be on positive Z in the authored
-- player coordinates. Validate the actual generated geometry.
local file=assert(io.open("mods/lifecraft_life/models/lc_player.obj","r"))
local vertices,eyes={},0
for line in file:lines() do
 local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
 if x then vertices[#vertices+1]={tonumber(x),tonumber(y),tonumber(z)}
 elseif line:sub(1,2)=="f " then
  for index,uv in line:gmatch("(%d+)/(%d+)/%d+") do
   if tonumber(uv)==15 then
    assert(vertices[tonumber(index)][3]>1.3,"player iris must face forward")
    eyes=eyes+1
   end
  end
 end
end
file:close()
assert(eyes>0)
print("Player orientation corrected in generated model")
