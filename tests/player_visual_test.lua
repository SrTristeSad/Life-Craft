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
 assert(def.fov==nil or def.fov>=.8 and def.fov<=1.2)
end
assert(P.cameras.farm.mode=="third" and P.cameras.farm.back.y>P.cameras.third.back.y)
assert(P.cameras.shoulder.back.x~=0)
