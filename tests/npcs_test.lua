local N=dofile("mods/lifecraft_npcs/rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
for _,id in ipairs(N.order) do
    local v=N.villagers[id]
    assert(N.destination(id,360,1)==v.home)
    assert(N.destination(id,720,1)==v.work)
    assert(N.destination(id,1380,1)==v.home)
    for _,pos in ipairs({v.home,v.work,v.leisure}) do
        assert(M.height(pos.x,pos.z)==8)
        for _,h in ipairs(S.houses) do
            assert(not S.house_node(h,pos.x,9,pos.z),id.." blocked feet")
            assert(not S.house_node(h,pos.x,10,pos.z),id.." blocked head")
        end
        for _,s in pairs(S.stations) do assert(s.x~=pos.x or s.z~=pos.z) end
    end
end
local r=N.new_relation()
assert(N.talk(r,1) and r.points==20)
assert(not N.talk(r,1) and r.points==20)
assert(N.gift(r,"mira","turnip",1) and r.points==100)
assert(not N.gift(r,"mira","turnip",1))
assert(N.gift(r,"mira","stone",2) and r.points==80)
assert(not N.gift(r,"mira","turnip",3))
assert(N.gift(r,"mira","tomato",8) and r.points==160)
assert(not N.gift(r,"mira","axe",9))
r.points=2490
assert(N.talk(r,9) and N.hearts(r)==10)
print("NPC schedule and friendship checks passed")

local V=dofile("mods/lifecraft_npcs/visual_rules.lua")
local leather,sole,metal={},{},{}
for _,id in ipairs(N.order) do
 local npc=N.villagers[id]
 local palette=V.palette(id,npc)
 assert(#palette==16 and palette[1]==npc.skin and palette[2]==npc.shirt and palette[4]==npc.hair)
 for _,slot in ipairs({5,8,14}) do
  local set=slot==5 and leather or slot==8 and metal or sole
  local key=table.concat(palette[slot],",")
  assert(not set[key],id.." duplicate material finish")
  set[key]=true
 end
 for x=0,127 do for y=0,7 do
  local r,g,b,a=V.pixel(palette,x,y)
  local c=palette[math.floor(x/8)+1]
  assert(r==c[1] and g==c[2] and b==c[3] and a==255)
 end end
end
print("Five profession-specific clothing and material finishes preserve original character identities")
