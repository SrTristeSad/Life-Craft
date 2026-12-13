local W=dofile("mods/lifecraft_life/wildlife_rules.lua")
local home={x=0,y=9,z=0}
local threat={x=-2,y=9,z=0}
local M={zone=function() return "field" end,height=function() return 8 end}
local cells={["-1:0"]=true,["-1:1"]=true,["-1:2"]=true,["0:2"]=true}
local function passable(q) return cells[q.x..":"..q.z] end
assert(not W.next_cell(M,"rabbit",home,home,threat,passable,1))
local q=assert(W.escape_cell(M,"rabbit",home,home,threat,passable))
assert(q.x==-1 and q.z==0)
assert(not W.escape_cell(M,"rabbit",home,home,threat,function() return false end))
assert(W.behavior("rabbit",5,false,"flee")=="flee")
assert(W.behavior("rabbit",8.1,false,"watch")=="watch")
assert(W.behavior("rabbit",9,false,"watch")=="roam")
print("Wildlife escape detours and stable alert transitions passed")
