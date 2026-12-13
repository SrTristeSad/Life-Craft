local L=dofile("mods/lifecraft_world/lighting_rules.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
assert(L.target("town_lantern",389)=="town_lantern")
assert(L.target("town_lantern",390)=="town_lantern_off")
assert(L.target("town_lantern_off",1079)=="town_lantern_off")
assert(L.target("town_lantern_off",1080)=="town_lantern")
assert(L.target("town_lantern_off",1500)=="town_lantern")
assert(L.target("residence_lamp",419)=="residence_lamp")
assert(L.target("residence_lamp",420)=="residence_lamp_off")
assert(L.target("residence_lamp_off",1019)=="residence_lamp_off")
assert(L.target("residence_lamp_off",1020)=="residence_lamp")
assert(L.target("interior_lamp",600)==nil)
assert(L.matches("residence_lamp_off","residence_lamp") and not L.matches("interior_lamp","residence_lamp"))
local street,home=0,0
for _,d in ipairs(V.decor) do if d.node=="town_lantern" then street=street+1 end end
for _,d in ipairs(S.interiors) do if d.node=="residence_lamp" then home=home+1 end end
assert(street==12 and home==5)
print("Street and residential lighting schedule passed")
