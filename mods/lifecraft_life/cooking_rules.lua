local C={}
C.order={"fried_egg","vegetable_soup","grilled_fish","cheese_omelette","apple_pie"}
C.recipes={
 fried_egg={label="Fried egg",level=0,ingredients={egg=1},energy=50,health=20,price=120,color={238,210,98}},
 vegetable_soup={label="Vegetable soup",level=1,ingredients={turnip=1,potato=1},energy=90,health=35,price=220,color={198,147,78}},
 grilled_fish={label="Grilled fish",level=2,ingredients={carp=1,herb=1},energy=75,health=40,price=200,color={182,124,75}},
 cheese_omelette={label="Cheese omelette",level=4,ingredients={egg=1,cheese=1},energy=150,health=60,price=420,color={231,174,62}},
 apple_pie={label="Apple pie",level=5,ingredients={apple=1,milk=1},energy=120,health=50,price=350,color={189,119,54}},
}
C.order[#C.order+1]="berry_yogurt"
C.recipes.berry_yogurt={label="Berry yogurt",level=2,ingredients={milk=1,blueberry=1},energy=85,health=25,price=260,color={168,121,169}}
C.order[#C.order+1]="mushroom_soup"
C.recipes.mushroom_soup={label="Mushroom soup",level=3,ingredients={forest_mushroom=1,milk=1},energy=110,health=45,price=320,color={180,150,110}}
C.order[#C.order+1]="pumpkin_soup"
C.recipes.pumpkin_soup={label="Pumpkin soup",level=4,ingredients={pumpkin=1,milk=1},energy=180,health=70,price=600,color={232,151,56}}
C.order[#C.order+1]="cheese_potatoes"
C.recipes.cheese_potatoes={label="Cheesy potatoes",level=4,ingredients={potato=1,cheese=1},energy=145,health=55,price=440,color={226,188,86}}
C.order[#C.order+1]="jam_pancakes"
C.recipes.jam_pancakes={label="Jam pancakes",level=5,ingredients={egg=1,blueberry_jam=1},energy=135,health=50,price=390,color={155,95,144}}
C.order[#C.order+1]="maple_omelette"
C.recipes.maple_omelette={label="Maple omelette",level=6,ingredients={egg=1,maple_syrup=1},energy=155,health=65,price=430,color={213,146,67}}
local graded={egg=true,milk=true,goat_milk=true,wool=true,truffle=true}
function C.unlocked(key,level) return C.recipes[key] and level>=C.recipes[key].level end
function C.restore(current,max,amount)
 return math.max(0,math.min(max-current,amount))
end
function C.sources(key,crops)
 if crops[key] or graded[key] then return {key,key.."_silver",key.."_gold"} end
 return {key}
end
function C.has_materials(key,counts,crops)
 local r=C.recipes[key]
 if not r then return false end
 for item,need in pairs(r.ingredients) do
  local total=0
  for _,source in ipairs(C.sources(item,crops)) do total=total+(counts[source] or 0) end
  if total<need then return false end
 end
 return true
end
function C.open(minute) return minute>=660 and minute<1260 end
return C
