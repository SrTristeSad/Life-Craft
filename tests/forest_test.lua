local F=dofile("mods/lifecraft_life/forest_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local E=dofile("mods/lifecraft_life/economy_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
local types={}
local spots=0
for z=M.min,M.max do for x=M.min,M.max do
 local t=F.tree_type(M,x,z)
 if t then types[t]=true end
 if F.spot(M,x,z) then
  assert(M.zone(x,z)=="forest" or M.zone(x,z)=="field")
  assert(not M.tree(x,z))
  spots=spots+1
 end
end end
assert(types.oak and types.maple and types.pine and spots>0)
assert(F.hardwood("oak",false)==2 and F.hardwood("oak",true)==4 and F.hardwood("pine",true)==1)
assert(F.sap("oak")==nil)
local k,d=F.sap("maple"); assert(k=="maple_syrup" and d==5)
k,d=F.sap("pine"); assert(k=="pine_resin" and d==3)
assert(F.available(5,5) and not F.available(4,5))
for key,def in pairs(F.goods) do assert(E.prices[key].sale==def.price) end
assert(F.price("wild_berry",true,false)==120 and F.price("maple_syrup",false,true)==250)
local found
for _,r in ipairs(C.recipes) do if r.id=="tree_tapper" then found=r end end
assert(found and found.level==3 and found.ingredients.copper_bar==2)
print("Seasonal forage, tree types, hardwood and tapper checks passed")
