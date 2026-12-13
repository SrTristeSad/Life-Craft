local W=dofile("mods/lifecraft_life/weather_rules.lua")
local R=dofile("mods/lifecraft_life/rules.lua")
assert(W.kind(1)=="sun")
assert(W.kind(13)=="sun" and W.kind(48)=="sun" and W.kind(72)=="sun" and W.kind(109)=="sun")
local kinds={}
for day=1,1120 do
    local kind=W.kind(day)
    assert(W.labels[kind] and kind==W.kind(day))
    if W.season(day)==4 then assert(kind=="sun" or kind=="snow") end
    kinds[kind]=true
end
for _,kind in ipairs({"sun","rain","storm","snow"}) do assert(kinds[kind]) end
local crop=R.crops.turnip
local p,d,alive=R.advance(crop,0,1,2,4,function(day) return day==2 or day==3 end)
assert(p==2 and d==4 and alive)
p,d,alive=R.advance(crop,p,d,2,4,function() return true end)
assert(p==2 and alive)
p,d,alive=R.advance(crop,0,1,0,113,function() return true end)
assert(not alive)
assert(W.due("tree",4)==18 and W.due("mine",4)==7)
print("Weather, rainfall and renewal rules passed")
