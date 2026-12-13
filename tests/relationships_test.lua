local R=dofile("mods/lifecraft_npcs/relationship_rules.lua")
local D=dofile("mods/lifecraft_npcs/relationship_data.lua")
local N=dofile("mods/lifecraft_npcs/rules.lua")
for _,id in ipairs(N.order) do
    assert(R.eligible[id] and D[id])
    for _,h in ipairs(R.thresholds) do
        local e=D[id].events[h]
        assert(e and #e.choices==2 and #e.replies==2 and e.replies[1]~=e.replies[2])
    end
end
local s=R.new()
assert(not R.next_event(s,"mira",1))
assert(R.next_event(s,"mira",10)==2)
assert(not R.complete(s,"mira",10,6,1))
assert(R.complete(s,"mira",2,2,1))
assert(not R.complete(s,"mira",2,2,1))
assert(R.complete(s,"mira",4,4,2))
assert(not R.can_date(s,"mira",8))
assert(R.complete(s,"mira",6,6,1))
assert(not R.date(s,"mira",7) and R.date(s,"mira",8))
assert(not R.date(s,"bram",10))
assert(not R.propose(s,"bram",10,true,1))
assert(not R.propose(s,"mira",10,false,1))
assert(R.propose(s,"mira",10,true,1))
assert(not R.marry(s,3) and R.marry(s,4))
assert(not R.marry(s,4) and not R.breakup(s,"mira"))
local t=R.new()
for _,h in ipairs(R.thresholds) do assert(R.complete(t,"ada",h,h,2)) end
assert(R.date(t,"ada",8) and R.propose(t,"ada",10,true,10))
assert(R.breakup(t,"ada") and not R.wedding_ready(t,20))
assert(t.events.ada["6"]==2 and R.can_date(t,"ada",10))
print("Heart events and relationship transitions passed")
