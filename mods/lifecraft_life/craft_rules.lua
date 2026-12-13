-- No native crafting recipes: all recipes go through the server-side unlock check.
local C={}
C.recipes={
 {id="chest",label="Chest",skill="foraging",level=0,output="chest",count=1,ingredients={wood=50}},
 {id="field_snack",label="Field snack",skill="foraging",level=1,output="field_snack",count=1,ingredients={herb=2}},
 {id="torch",label="Torch",skill="mining",level=1,output="torch",count=2,ingredients={wood=1,fiber=2}},
 {id="furnace",label="Furnace",skill="mining",level=1,output="furnace",count=1,ingredients={stone=25,copper_ore=20}},
 {id="gravel_path",label="Gravel path",skill="mining",level=2,output="path",count=4,ingredients={stone=2}},
}
function C.unlocked(recipe,level) return level>=recipe.level end
function C.has_materials(recipe,counts)
    for item,n in pairs(recipe.ingredients) do if (counts[item] or 0)<n then return false end end
    return true
end
return C
