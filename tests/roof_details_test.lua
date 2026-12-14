local S=dofile("mods/lifecraft_world/structures.lua")
local raised=assert(loadfile("mods/lifecraft_world/structures.lua"))(function(plot) return plot=="town" and 12 or 8 end)
assert(#S.roof_details==5 and #raised.roof_details==5)
local seen={}
for i,d in ipairs(S.roof_details) do
 local h=assert(S.plot(d.house))
 assert(not seen[d.house]);seen[d.house]=true
 assert(S.house_node(h,d.x,d.y-1,d.z)==h.roof,"chimney without ridge support")
 assert(not S.house_node(h,d.x,d.y,d.z),"chimney overlaps structural roof")
 local e=raised.roof_details[i]
 assert(e.house==d.house and e.x==d.x and e.z==d.z and e.node==d.node)
 assert(e.y==d.y+(h.x>=0 and 4 or 0))
 local hits=0
 S.visit_roof_details(d,d,function(x,y,z,node)
  assert(x==d.x and y==d.y and z==d.z and node==d.node)
  hits=hits+1
 end)
 assert(hits==1)
 local below={x=d.x,y=d.y-1,z=d.z}
 S.visit_roof_details(below,below,function() error("chimney leaked into roof chunk") end)
end
for _,name in ipairs({"chimney_brick","chimney_stone"}) do
 local f=assert(io.open("mods/lifecraft_world/models/lc_cc0_"..name..".obj","r"))
 local verts,faces=0,0
 for l in f:lines() do
  local x,y,z=l:match("^v (%S+) (%S+) (%S+)$")
  if x then
   verts=verts+1
   assert(math.abs(tonumber(x))<=.331 and math.abs(tonumber(z))<=.331 and tonumber(y)>=-.651 and tonumber(y)<=1.001)
  elseif l:match("^f ") then faces=faces+1
   for a,b in l:gmatch("(%d+)/(%d+)") do assert(tonumber(a)<=verts and tonumber(b)>=1 and tonumber(b)<=4) end
  end
 end
 f:close();assert(verts>0 and faces>0)
end
print("Five CC0 rooftop chimneys, chunk bounds, source palettes and raised town positions passed")
