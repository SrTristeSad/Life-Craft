local A=dofile("mods/lifecraft_life/atmosphere_rules.lua")
assert(A.profile("")=="normal" and A.profile("unknown")=="normal" and A.profile("off")=="off")
assert(A.scene("off",1,"sun",false)==nil)
local clear=A.scene("normal",1,"sun",false)
local storm=A.scene("normal",1,"storm",false)
assert(clear.sky.sky_color.day_sky~=storm.sky.sky_color.day_sky)
assert(clear.cloud.density<storm.cloud.density)
assert(clear.sun.visible and not storm.sun.visible)
assert(storm.sky.fog.fog_distance==72 and clear.sky.fog.fog_distance==-1)
assert(storm.lighting.shadows.intensity<clear.lighting.shadows.intensity)
assert(A.scene("high",1,"sun",true).lighting.shadows.intensity==0)
assert(not A.scene("high",1,"sun",true).sky.clouds)
assert(A.scene("low",1,"sun",false).cloud.thickness==0)
assert(A.particle_factor("low")<A.particle_factor("normal"))
assert(A.scene("normal",1,"sun",false).sky.sky_color.day_sky~=A.scene("normal",4,"sun",false).sky.sky_color.day_sky)
for _,profile in ipairs({"low","normal","high"}) do
 for season=1,4 do for _,weather in ipairs({"sun","rain","storm","snow"}) do
  local d=A.scene(profile,season,weather,false)
  assert(d.lighting.shadows.intensity>=0 and d.lighting.shadows.intensity<=1)
  assert(d.cloud.density>=0 and d.cloud.density<=1)
 end end
end
print("Atmosphere profiles, seasonal sky, weather and underground presentation passed")
