local W=dofile("mods/lifecraft_life/wildlife_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local D=dofile("mods/lifecraft_world/resources.lua")
local K=dofile("mods/lifecraft_world/cache_layout.lua")
local B=dofile("mods/lifecraft_world/landmark_layout.lua")
local landmarks=K.layout(M,D)
for _,s in ipairs(B.layout(M)) do landmarks[#landmarks+1]=s end
local a,b=W.sites(M,D,landmarks),W.sites(M,D,landmarks)
assert(#a==#b and #a>10)
local counts,seen={rabbit=0,deer=0,fox=0},{}
for i,s in ipairs(a) do
    assert(s.id==b[i].id and s.pos.x==b[i].pos.x and s.pos.z==b[i].pos.z and s.kind==b[i].kind)
    assert(not seen[s.id]); seen[s.id]=true
    counts[s.kind]=counts[s.kind]+1
    assert(W.habitat(s.kind,M.zone(s.pos.x,s.pos.z)))
    assert(s.pos.y==M.height(s.pos.x,s.pos.z)+1 and not D.at(M,s.pos.x,s.pos.z))
    for _,v in ipairs(landmarks) do assert((s.pos.x-v.pos.x)^2+(s.pos.z-v.pos.z)^2>=18^2) end
    assert(not W.next_cell(M,s.kind,s.pos,s.pos,nil,function() return false end,1))
end
for _,id in ipairs(W.order) do
    assert(counts[id]>0 and not W.available(id,700,"storm"))
    local file=assert(io.open("mods/lifecraft_life/models/lc_"..id..".b3d","rb"))
    local data=file:read("*a"); file:close()
    assert(data:sub(1,4)=="BB3D" and data:find("front_l",1,true) and data:find("ANIM",1,true))
end
assert(W.available("rabbit",600,"sun") and not W.available("rabbit",600,"snow"))
assert(W.available("deer",600,"snow") and not W.available("deer",1320,"sun"))
assert(W.available("fox",1140,"sun") and W.available("fox",1500,"sun") and not W.available("fox",720,"sun"))
assert(W.behavior("deer",5,false)=="flee" and W.behavior("deer",5,true)=="watch")
assert(W.behavior("rabbit",20,false)=="roam")
local s={}
assert(W.record(s,"rabbit",4,"field") and not W.record(s,"rabbit",8,"field"))
assert(not W.record(s,"deer",4,"farm"))
assert(W.record(s,"fox",8,"forest"))
local state=W.normalize(s)
assert(state.rabbit.day==4 and state.fox.zone=="forest" and not state.deer)
assert(not W.habitat("fox","town") and not W.habitat("rabbit","farm"))
print("Deterministic wildlife habitats, schedules, avoidance and observation ledger passed: "..#a.." sites")
