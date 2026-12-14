-- No native crafting recipes: all recipes go through the server-side unlock check.
local C={}
local A=dofile((core and core.get_modpath("lifecraft_life") or "mods/lifecraft_life").."/artisan_rules.lua")
C.recipes={
 {id="chest",label="Chest",skill="foraging",level=0,output="chest",count=1,ingredients={wood=50}},
 {id="field_snack",label="Field snack",skill="foraging",level=1,output="field_snack",count=1,ingredients={herb=2}},
 {id="torch",label="Torch",skill="mining",level=1,output="torch",count=2,ingredients={wood=1,fiber=2}},
 {id="furnace",label="Furnace",skill="mining",level=1,output="furnace",count=1,ingredients={stone=25,copper_ore=20}},
 {id="gravel_path",label="Gravel path",skill="mining",level=2,output="path",count=4,ingredients={stone=2}},
}
for _,key in ipairs(A.machine_order) do
    local m=A.machines[key]
    C.recipes[#C.recipes+1]={id=key,label=m.label,skill="farming",level=m.level,output=key,count=1,ingredients=m.ingredients}
end
C.recipes[#C.recipes+1]={id="fertilizer",label="Basic fertilizer",skill="farming",level=1,output="fertilizer",count=2,ingredients={fiber=2}}
C.recipes[#C.recipes+1]={id="sprinkler",label="Sprinkler",skill="farming",level=2,output="sprinkler",count=1,ingredients={copper_bar=1,iron_bar=1}}
C.recipes[#C.recipes+1]={id="quality_sprinkler",label="Quality sprinkler",skill="farming",level=6,output="quality_sprinkler",count=1,ingredients={iron_bar=1,gold_bar=1}}
local F=dofile((core and core.get_modpath("lifecraft_life") or "mods/lifecraft_life").."/furniture_rules.lua")
for _,key in ipairs(F.order) do
    local item=F.items[key]
    C.recipes[#C.recipes+1]={id=key,label=item.label,skill="foraging",level=item.level,output=key,count=1,ingredients=item.ingredients}
end
C.recipes[#C.recipes+1]={id="bee_house",label="Bee house",skill="farming",level=3,output="bee_house",count=1,ingredients={wood=40,coal=8,iron_bar=1}}
C.recipes[#C.recipes+1]={id="pasture_grass",label="Pasture grass",skill="farming",level=1,output="pasture_grass",count=3,ingredients={fiber=2}}
C.recipes[#C.recipes+1]={id="fence",label="Wooden fence",skill="foraging",level=0,output="fence",count=2,ingredients={wood=2}}
C.recipes[#C.recipes+1]={id="pasture_gate",label="Pasture gate",skill="foraging",level=0,output="pasture_gate",count=1,ingredients={wood=4},category="building"}
C.recipes[#C.recipes+1]={id="hay_trough",label="Hay trough",skill="farming",level=1,output="hay_trough",count=1,ingredients={wood=15},category="building"}
C.recipes[#C.recipes+1]={id="water_trough",label="Water trough",skill="farming",level=1,output="water_trough",count=1,ingredients={stone=12,wood=4},category="building"}
C.recipes[#C.recipes+1]={id="bait",label="Fishing bait",skill="fishing",level=1,output="bait",count=5,ingredients={fiber=2}}
C.recipes[#C.recipes+1]={id="copper_rod",label="Copper fishing rod",skill="fishing",level=2,output="copper_rod",count=1,ingredients={wood=20,copper_bar=2}}
C.recipes[#C.recipes+1]={id="iron_rod",label="Iron fishing rod",skill="fishing",level=5,output="iron_rod",count=1,ingredients={wood=25,iron_bar=3}}
C.recipes[#C.recipes+1]={id="crab_pot",label="Crab pot",skill="fishing",level=3,output="crab_pot",count=1,ingredients={wood=40,iron_bar=3}}
C.recipes[#C.recipes+1]={id="copper_sword",label="Copper sword",skill="combat",level=2,output="copper_sword",count=1,ingredients={wood=5,copper_bar=3}}
C.recipes[#C.recipes+1]={id="iron_sword",label="Iron sword",skill="combat",level=4,output="iron_sword",count=1,ingredients={wood=5,iron_bar=4}}
C.recipes[#C.recipes+1]={id="gold_sword",label="Gold sword",skill="combat",level=7,output="gold_sword",count=1,ingredients={wood=5,gold_bar=5}}
C.recipes[#C.recipes+1]={id="ruby_ring",label="Ruby ring",skill="combat",level=5,output="ruby_ring",count=1,ingredients={gold_bar=1,ruby=1}}
C.recipes[#C.recipes+1]={id="emerald_ring",label="Emerald ring",skill="combat",level=6,output="emerald_ring",count=1,ingredients={gold_bar=1,emerald=1}}
C.recipes[#C.recipes+1]={id="amethyst_ring",label="Amethyst ring",skill="combat",level=3,output="amethyst_ring",count=1,ingredients={copper_bar=2,amethyst=1}}
C.recipes[#C.recipes+1]={id="tree_tapper",label="Tree tapper",skill="foraging",level=3,output="tree_tapper",count=1,ingredients={wood=40,copper_bar=2}}
local B=dofile((core and core.get_modpath("lifecraft_life") or "mods/lifecraft_life").."/building_rules.lua")
for _,id in ipairs(B.order) do C.recipes[#C.recipes+1]=B.recipe(id) end
C.recipes[#C.recipes+1]=B.finish_recipe
-- Preserve /build's established broad list while adding narrower categories.
C.categories={
    {id="all",label="All"},{id="farming",label="Farming"},
    {id="machines",label="Machines"},{id="building",label="Building"},
    {id="furniture",label="Furniture"},{id="garden",label="Garden"},
    {id="fishing",label="Fishing"},{id="combat",label="Combat"},
    {id="utility",label="Supplies"},
}
C.category_labels={}
for _,d in ipairs(C.categories) do C.category_labels[d.id]=d.label end
local building_legacy={fence=true,gravel_path=true,torch=true}
for _,id in ipairs(F.order) do building_legacy[id]=true end
local farming={fertilizer=true,sprinkler=true,quality_sprinkler=true,
    pasture_grass=true,fence=true,pasture_gate=true,hay_trough=true,water_trough=true}
local machinery={furnace=true,bee_house=true,tree_tapper=true}
for _,id in ipairs(A.machine_order) do machinery[id]=true end
function C.category(recipe)
    local id=recipe.id
    if F.items[id] or id=="chest" then return "furniture" end
    if recipe.category=="garden" then return "garden" end
    if machinery[id] then return "machines" end
    if farming[id] then return "farming" end
    if recipe.skill=="fishing" then return "fishing" end
    if recipe.skill=="combat" then return "combat" end
    if recipe.category=="building" or building_legacy[id] then return "building" end
    return "utility"
end
function C.list(category)
    if not C.category_labels[category] or category=="all" then return C.recipes end
    local list={}
    for _,recipe in ipairs(C.recipes) do
        if C.category(recipe)==category or (category=="building" and
            (recipe.category=="building" or recipe.category=="garden" or building_legacy[recipe.id])) then
            list[#list+1]=recipe
        end
    end
    return list
end
function C.batch_valid(n)
    return n==1 or n==5 or n==10
end
function C.find(id)
    for _,r in ipairs(C.recipes) do if r.id==id then return r end end
end
function C.effective(recipe,trapper)
    if recipe.id~="crab_pot" or not trapper then return recipe end
    local r={}
    for k,v in pairs(recipe) do r[k]=v end
    r.ingredients={wood=25,copper_bar=2}
    return r
end
function C.unlocked(recipe,level) return level>=recipe.level end
function C.has_materials(recipe,counts,batch)
    batch=batch or 1
    if not C.batch_valid(batch) then return false end
    for item,n in pairs(recipe.ingredients) do if (counts[item] or 0)<n*batch then return false end end
    return true
end
return C
