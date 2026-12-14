local A=dofile("mods/lifecraft_life/appearance_rules.lua")
local s=A.normalize({skin=999,hair=2,shirt="bad",trousers=1.5})
assert(s.skin==1 and s.hair==2 and s.shirt==1 and s.trousers==1)
assert(A.cycle(s,"skin",-1) and s.skin==#A.options.skin)
assert(A.cycle(s,"skin",1) and s.skin==1)
assert(not A.cycle(s,"invalid",1))
assert(#A.palette(s)==16)
assert(s.hairstyle==1 and s.outfit==1)
assert(A.mesh(s)=="lc_player.b3d")
local old=A.normalize({skin=4,shirt=5,hair=3,trousers=2})
assert(old.skin==4 and old.shirt==5 and old.hair==3 and old.trousers==2 and old.hairstyle==1 and old.outfit==1)
assert(A.cycle(old,"hairstyle",-1) and old.hairstyle==4)
assert(A.cycle(old,"outfit",1) and old.outfit==2 and A.mesh(old)=="lc_player_h4_o2.b3d")
assert(A.mesh({hairstyle=99,outfit=-1})=="lc_player.b3d")
assert(A.grip.bone=="forearm_r" and A.grip.offset.y-2.5==-4.8)
local colors=A.palette(old)
assert(colors[1]==A.options.skin[4] and colors[2]==A.options.shirt[5] and colors[3]==A.options.trousers[2] and colors[4]==A.options.hair[3])
for _,color in ipairs(colors) do
 assert(#color==3)
 for _,c in ipairs(color) do assert(c>=0 and c<=255 and c%1==0) end
end
assert(A.tool("lifecraft_life:iron_sword")=="sword")
assert(A.tool("lifecraft_life:watering_can")=="watering_can")
assert(not A.tool("lifecraft_life:wood"))
local kinds={}
for _,kind in pairs(A.tools) do kinds[kind]=true end
for kind in pairs(kinds) do
 local file=assert(io.open("mods/lifecraft_life/models/lc_tool_"..kind..".obj","r"))
 local data=file:read("*a"); file:close()
 assert(data:find("\nf ",1,true))
 local x,y,z=A.gesture(kind,0.5)
 assert(type(x)=="number" and type(y)=="number" and type(z)=="number")
 assert(A.action_time[kind] and A.action_time[kind]>0)
 for _,t in ipairs({0,1}) do
  local a,b,c=A.gesture(kind,t)
  assert(math.abs(a)+math.abs(b)+math.abs(c)<.000001)
 end
end
assert(A.metal("gold_sword",0)[1]==220 and A.metal("axe",1)[1]==195)
print("Appearance choices, tool models and gesture checks passed")

assert(A.grip.offset.z==.3 and A.grip.rotation.y==180)
