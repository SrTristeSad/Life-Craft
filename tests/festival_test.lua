local F=dofile("mods/lifecraft_npcs/festival_rules.lua")
local C=dofile("mods/lifecraft_npcs/calendar_rules.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local S=dofile("mods/lifecraft_world/structures.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local R=dofile("mods/lifecraft_npcs/rules.lua")
local P=dofile("mods/lifecraft_npcs/route_rules.lua")
local static=P.static_grid(M,S,V)
local occupied={}
for _,d in ipairs(F.slots) do
    assert(M.zone(d.x,d.z)=="town" and M.height(d.x,d.z)==8 and static(d.x,d.z))
    local k=d.x..":"..d.z
    assert(not occupied[k]); occupied[k]=true
    for _,id in ipairs(R.order) do
        local q=R.festival_spots[id]
        assert(q.x~=d.x or q.z~=d.z)
    end
end
local function open(x,z) return static(x,z) and not occupied[x..":"..z] end
for _,id in ipairs(R.order) do
    assert(P.path(R.villagers[id].home,R.festival_spots[id],open,M.road),id.." festival route")
end
for _,event in ipairs(C.events) do
    local day=(event.season-1)*28+event.day
    local game=assert(F.games[event.id])
    assert(#game.questions==3 and game.theme==event.season)
    local state=F.new(day)
    assert(not F.claim(state))
    for i,q in ipairs(game.questions) do
        assert(not F.answer(state,game,i,4))
        assert(F.answer(state,game,i,q.answer))
        assert(F.answer(state,game,i,q.answer)==nil)
        state=F.normalize(state,day)
    end
    assert(state.score==3 and F.claim(state)==100 and F.claim(state)==nil)
    assert(F.normalize(state,day+112).index==1)
    for _,d in ipairs(F.slots) do
        assert(F.fixture_name(event,d)=="lifecraft_npcs:festival_"..d.kind.."_"..event.season)
        assert(F.fixture_name(nil,d)==nil)
    end
end
local game=F.games.seed_fair
local state=F.new(13)
local correct,hint=F.answer(state,game,1,1)
assert(correct==false and type(hint)=="string" and state.index==2 and state.score==0)
assert(F.answer(state,game,2,1) and F.answer(state,game,3,3))
assert(F.claim(state)==50)
assert(F.normalize({day=13,index=2,score=5},13).index==1)
print("Four festival challenges, annual reset, single prizes and plaza access passed")
