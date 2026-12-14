local I=dofile("mods/lifecraft_life/tool_icon_rules.lua")
local seen={}
for id,d in pairs(I.specs) do
 local f=assert(io.open("mods/lifecraft_life/models/lc_tool_"..d[1]..".obj","r"))
 local source=f:read("*a");f:close()
 local raw,count=I.render(source,d[2])
 assert(raw and #raw==96*96*4 and count>=120,id)
 assert(raw:byte(4)==0,id.." missing transparent background")
 assert(not seen[raw],id.." duplicate render");seen[raw]=true
end
assert(not I.render("",{0,0,0}))
print("12 antialiased original tool mesh renders passed")
