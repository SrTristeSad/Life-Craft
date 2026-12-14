local C=dofile("mods/lifecraft_life/craft_rules.lua")
local F=dofile("mods/lifecraft_life/furniture_rules.lua")
local seen={}
for _,r in ipairs(C.recipes) do
    assert(not seen[r.id]); seen[r.id]=true
    assert(C.find(r.id)==r and C.category_labels[C.category(r)])
    local match=false
    for _,other in ipairs(C.list(C.category(r))) do if other.id==r.id then match=true end end
    assert(match,r.id.." missing from category")
end
for _,d in ipairs(C.categories) do
    assert(#C.list(d.id)>0,d.id.." empty")
    local ids={}
    for _,r in ipairs(C.list(d.id)) do assert(not ids[r.id]); ids[r.id]=true end
end
assert(C.category(C.find("workbench"))=="furniture")
assert(C.category(C.find("furnace"))=="machines")
assert(C.category(C.find("sprinkler"))=="farming")
assert(C.category(C.find("bait"))=="fishing")
assert(C.category(C.find("copper_sword"))=="combat")
assert(C.category(C.find("garden_bench"))=="garden")
assert(C.batch_valid(1) and C.batch_valid(5) and C.batch_valid(10))
assert(not C.batch_valid(0) and not C.batch_valid(2) and not C.batch_valid("5"))
local bench=C.find("workbench")
assert(bench.count==1 and bench.level==0 and bench.ingredients.wood==25 and bench.ingredients.stone==5)
assert(C.has_materials(bench,{wood=25,stone=5},1))
assert(not C.has_materials(bench,{wood=25,stone=5},5))
assert(C.has_materials(bench,{wood=125,stone=25},5))
assert(not C.has_materials(bench,{wood=125,stone=25},0))
assert(F.outdoor_piece("workbench") and not F.outdoor_piece("cabinet"))
assert(F.outdoor_floor("workbench","lifecraft_world:grass",false,false,true))
assert(not F.outdoor_floor("workbench","lifecraft_world:grass",false,false,false))
assert(F.outdoor_floor("workbench","lifecraft_life:build_floor",false,true,false))
print("Workbench recipe, categories, batch sizes and placement passed")
