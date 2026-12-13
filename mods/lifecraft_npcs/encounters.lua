-- Small social encounters. A bounded pair ledger records meetings actually started.
-- No simulated trading, friendship changes, or off-screen conversations.
local N=lifecraft_npcs
local L=lifecraft_life
local R=N.rules
local A=N.activities
local storage=core.get_mod_storage()
local raw=storage:get_string("lc_encounters")
local memory=raw~="" and core.deserialize(raw,true) or {}
if type(memory)~="table" then memory={} end
local active={}
local function now() return core.get_us_time()/1000000 end
local function entity(id)
    local obj=N.active[id]
    return obj and obj:get_pos() and obj:get_luaentity()
end
function N.end_encounter(id)
    local meeting=active[id]
    if not meeting then return end
    active[meeting.a]=nil
    active[meeting.b]=nil
end
function N.encounter_partner(id)
    local meeting=active[id]
    if not meeting then return end
    local other=id==meeting.a and meeting.b or meeting.a
    local a,b=entity(id),entity(other)
    local _,sa=R.destination(id,L.minute(),L.day(),L.weather_rules.kind(L.day()))
    local _,sb=R.destination(other,L.minute(),L.day(),L.weather_rules.kind(L.day()))
    if now()>=meeting.until_time or not a or not b or not A.social(sa) or not A.social(sb)
        or next(a.talkers or {}) or next(b.talkers or {})
        or vector.distance(a.object:get_pos(),b.object:get_pos())>A.social_radius+0.5 then
        N.end_encounter(id)
        return
    end
    return other,b.object:get_pos()
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<1 then return end
    elapsed=0
    for _,id in ipairs(R.order) do if active[id] then N.encounter_partner(id) end end
    for i,a in ipairs(R.order) do
        local ea=entity(a)
        if ea and not active[a] and not next(ea.talkers or {}) and A.social(ea.status) then
            for j=i+1,#R.order do
                local b=R.order[j]
                local eb=entity(b)
                if eb and not active[b] and not next(eb.talkers or {}) and A.social(eb.status) then
                    local pa,pb=ea.object:get_pos(),eb.object:get_pos()
                    local distance=vector.distance(pa,pb)
                    if A.can_meet(memory,a,b,L.day(),ea.status,eb.status,distance) then
                        -- Require an unobstructed line of sight; do not chat through walls.
                        local visible=core.line_of_sight(vector.add(pa,{x=0,y=0.7,z=0}),vector.add(pb,{x=0,y=0.7,z=0}))
                        if visible and A.record(memory,a,b,L.day()) then
                            local meeting={a=a,b=b,until_time=now()+A.social_duration}
                            active[a]=meeting; active[b]=meeting
                            storage:set_string("lc_encounters",core.serialize(memory))
                            break
                        end
                    end
                end
            end
        end
    end
end)
