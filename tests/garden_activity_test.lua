local G=dofile("mods/lifecraft_life/garden_activity_rules.lua")
assert(G.used(23,1,1)==23 and G.used(23,1,2)==0)
assert(G.used(-2,1,1)==0 and G.used(80,1,1)==30)
assert(G.recovery(0,200,270)==3 and G.recovery(29,200,270)==1)
assert(G.recovery(30,200,270)==0 and G.recovery(0,269,270)==1)
assert(G.recovery(0,270,270)==0)
local used,energy=0,150
for i=1,100 do local v=G.recovery(used,energy,270); used=used+v; energy=energy+v end
assert(used==30 and energy==180)
assert(G.birds_available(360,"sun") and G.birds_available(1079,"sun"))
assert(not G.birds_available(1080,"sun") and not G.birds_available(1450,"sun"))
for _,weather in ipairs({"rain","storm","snow"}) do assert(not G.birds_available(720,weather)) end
assert(G.stand_control({up=true}) and G.stand_control({sneak=true}) and not G.stand_control({dig=true}))
local dirs={{x=0,z=1},{x=1,z=0},{x=0,z=-1},{x=-1,z=0}}
for _,d in ipairs(dirs) do
    local offsets=G.exit_offsets(d)
    assert(offsets[1][1]==-d.x and offsets[1][2]==-d.z)
    local seen={}
    for _,v in ipairs(offsets) do
        local key=v[1]..":"..v[2]
        assert(not seen[key] and math.max(math.abs(v[1]),math.abs(v[2]))>=1)
        seen[key]=true
    end
end
for _,kind in ipairs({"perch","fly"}) do
    local file=assert(io.open("mods/lifecraft_life/models/lc_garden_bird_"..kind..".obj","r"))
    local faces=0
    for line in file:lines() do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then assert(math.abs(tonumber(x))<=2.1 and tonumber(y)>=-.001 and tonumber(y)<=1.6 and math.abs(tonumber(z))<=1.8)
        elseif line:match("^f ") then faces=faces+1 end
    end
    file:close(); assert(faces>40 and faces<200)
end
print("Daily shared rest cap, safe exit offsets, bird schedules and original mesh bounds passed")
