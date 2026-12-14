local A={}
A.order={"skin","shirt","hair","trousers","hairstyle","outfit"}
A.options={
 skin={{225,178,135},{246,211,174},{164,111,78},{100,68,49}},
 shirt={{79,132,92},{160,68,63},{73,110,171},{196,153,72},{143,91,158}},
 hair={{92,63,43},{38,30,28},{188,146,77},{155,69,39}},
 trousers={{70,87,118},{84,73,61},{71,108,98}},
 hairstyle={"Short","Swept","Bob","Ponytail"},
 outfit={"Overalls","Work jacket"},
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
 local value=A.normalize(s)[key]
 s[key]=((value-1+delta)%#A.options[key])+1
 return true
end
function A.mesh(s)
 s=A.normalize(s)
 if s.hairstyle==1 and s.outfit==1 then return "lc_player.b3d" end
 return "lc_player_h"..s.hairstyle.."_o"..s.outfit..".b3d"
end
local function mix(a,b,t)
 local c={}
 for i=1,3 do c[i]=math.floor(a[i]*(1-t)+b[i]*t+.5) end
 return c
end
function A.palette(s)
 s=A.normalize(s)
 local skin,shirt,pants,hair=A.options.skin[s.skin],A.options.shirt[s.shirt],A.options.trousers[s.trousers],A.options.hair[s.hair]
 return {skin,shirt,pants,hair,{111,77,48},{38,38,34},{239,227,198},{197,141,72},
  mix(skin,{206,112,107},.23),mix(shirt,{60,48,42},.25),mix(hair,{224,183,132},.23),
  mix(shirt,{60,48,42},.32),mix(pants,{229,213,174},.28),{55,48,42},{104,120,87},{255,251,238}}
end
-- The elbow is 2.5 model units below the unchanged upper-arm pivot.
-- This keeps the grip at the old position in rest pose.
A.grip={bone="forearm_r",offset={x=0,y=-2.3,z=.3},rotation={x=0,y=180,z=0}}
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
-- Radian rotations for ObjectRef:set_bone_override. Actions are finite
-- gestures, not indefinitely repeating while a mouse button is held.
A.action_time={axe=.62,pickaxe=.58,hoe=.56,watering_can=.72,scythe=.48,sword=.46,rod=.7}
function A.gesture(kind,t)
 t=math.max(0,math.min(1,t))
 local arc=math.sin(math.pi*t)
 local wind=math.sin(2*math.pi*t)
 if kind=="axe" or kind=="pickaxe" then return 1.65*arc-.85*wind,0,0 end
 if kind=="hoe" then return 1.2*arc-.38*wind,0,.08*arc end
 if kind=="watering_can" then return 1.05*arc,0,-.24*arc end
 if kind=="scythe" then return .8*arc,.90*wind,.12*arc end
 if kind=="sword" then return 1.12*arc,.95*wind,.25*arc end
 if kind=="rod" then return 1.35*arc-.65*wind,0,0 end
end
return A
