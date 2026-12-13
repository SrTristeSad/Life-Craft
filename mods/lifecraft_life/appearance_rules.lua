local A={}
A.order={"skin","shirt","hair","trousers"}
A.options={
 skin={{225,178,135},{246,211,174},{164,111,78},{100,68,49}},
 shirt={{79,132,92},{160,68,63},{73,110,171},{196,153,72},{143,91,158}},
 hair={{92,63,43},{38,30,28},{188,146,77},{155,69,39}},
 trousers={{70,87,118},{84,73,61},{71,108,98}},
}
function A.normalize(s)
 local result={}
 for _,key in ipairs(A.order) do
  local v=type(s)=="table" and tonumber(s[key]) or nil
  result[key]=v and v==math.floor(v) and v>=1 and v<=#A.options[key] and v or 1
 end
 return result
end
function A.cycle(s,key,delta)
 if not A.options[key] or (delta~=1 and delta~=-1) then return false end
 s[key]=((s[key]-1+delta)%#A.options[key])+1
 return true
end
function A.palette(s)
 s=A.normalize(s)
 return {A.options.skin[s.skin],A.options.shirt[s.shirt],A.options.trousers[s.trousers],A.options.hair[s.hair],{111,77,48},{38,38,34},{239,227,198},{197,141,72}}
end
A.tools={
 axe="axe",pickaxe="pickaxe",hoe="hoe",watering_can="watering_can",scythe="scythe",
 rusty_sword="sword",copper_sword="sword",iron_sword="sword",gold_sword="sword",
 fishing_rod="rod",copper_rod="rod",iron_rod="rod",
}
function A.tool(name)
 if type(name)~="string" then return end
 local key=name:match("^lifecraft_life:(.+)$")
 return key and A.tools[key],key
end
function A.metal(key,tier)
 if key=="gold_sword" or tier==3 then return {220,175,65} end
 if key=="iron_sword" or key=="iron_rod" or tier==2 then return {170,185,196} end
 if key=="copper_sword" or key=="copper_rod" or tier==1 then return {195,116,74} end
 return {133,144,150}
end
function A.gesture(kind,t)
 local wave=math.cos(t*2*math.pi)
 if kind=="axe" or kind=="pickaxe" then return -0.9+0.95*wave,0,0 end
 if kind=="hoe" then return -0.55+0.55*wave,0,0.1 end
 if kind=="watering_can" then return -0.85+0.12*wave,0,0.2 end
 if kind=="scythe" then return -0.6,0.65*wave,0.2 end
 if kind=="sword" then return -0.7+0.4*wave,0.7*wave,0.3 end
 if kind=="rod" then return -0.4+0.5*wave,0,0 end
end
return A
