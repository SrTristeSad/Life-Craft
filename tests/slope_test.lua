local Q=dofile("mods/lifecraft_world/slope_rules.lua")
for _,material in ipairs(Q.materials) do
 for mask=1,14 do
  local a,b=Q.parse(Q.name(material,mask))
  assert(a==material and b==mask)
 end
end
local f=assert(io.open("mods/lifecraft_world/mapgen.lua","r"))
local s=f:read("*a");f:close()
assert(not s:find("slope_at",1,true))
assert(s:find("local surface=ids[surface_name]",1,true))
print("Natural terrain generates full blocks; all 28 legacy slope IDs remain decodable")
