local P=dofile("mods/lifecraft_life/profession_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
for skill,tree in pairs(P.trees) do
 assert(#tree==2)
 assert(not P.options(skill,4,"",""))
 for _,branch in ipairs(tree) do
  assert(P.choose(skill,5,"","",branch.id)==5)
  assert(not P.choose(skill,5,branch.id,"",branch.children[1].id))
  assert(#branch.children==2)
  for _,child in ipairs(branch.children) do
   assert(P.choose(skill,10,branch.id,"",child.id)==10)
   assert(not P.choose(skill,10,branch.id,child.id,child.id))
   local other=tree[1].id==branch.id and tree[2] or tree[1]
   assert(not P.choose(skill,10,other.id,"",child.id))
  end
 end
end
assert(P.crop_price(35,true)==38 and P.crop_price(35,false)==35)
assert(P.crop_days(8,true)==7 and P.crop_days(1,true)==1)
assert(C.unlocked(C.recipes[1],0))
assert(not C.unlocked(C.recipes[2],0))
assert(C.has_materials(C.recipes[1],{wood=50}))
assert(not C.has_materials(C.recipes[1],{wood=49}))
print("Profession and crafting rules passed")
