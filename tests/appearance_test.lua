local A=dofile("mods/lifecraft_life/appearance_rules.lua")
local s=A.normalize({skin=999,hair=2,shirt="bad",trousers=1.5})
assert(s.skin==1 and s.hair==2 and s.shirt==1 and s.trousers==1)
assert(A.cycle(s,"skin",-1) and s.skin==#A.options.skin)
assert(A.cycle(s,"skin",1) and s.skin==1)
assert(not A.cycle(s,"invalid",1))
assert(#A.palette(s)==8)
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
