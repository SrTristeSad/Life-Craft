local C={}
C.birthdays={mira={1,12},bram={2,16},elin={3,9},ada={3,22},rowan={4,14}}
C.events={
 {id="seed_fair",season=1,day=13,label="Seed fair",item="turnip",reward=150},
 {id="summer_picnic",season=2,day=20,label="Summer picnic",item="tomato",reward=180},
 {id="harvest_fair",season=3,day=16,label="Harvest fair",item="pumpkin",reward=500},
 {id="winter_feast",season=4,day=25,label="Winter feast",item="carp",reward=150},
}
function C.date(day)
 local n=math.max(0,day-1)
 return math.floor(n/112)+1,math.floor(n/28)%4+1,n%28+1
end
function C.birthday(id,day)
 local b=C.birthdays[id]
 local _,s,d=C.date(day)
 return b and b[1]==s and b[2]==d or false
end
function C.event(day)
 local _,s,d=C.date(day)
 for _,e in ipairs(C.events) do if e.season==s and e.day==d then return e end end
end
function C.event_open(day,minute)
 return C.event(day) and minute>=600 and minute<1080
end
function C.can_join(state,day,minute)
 return C.event_open(day,minute) and state.last_event~=day
end
C.requests={
 {npc="mira",item="turnip",count=2,reward=150,season=1},
 {npc="mira",item="tomato",count=2,reward=240,season=2},
 {npc="rowan",item="pumpkin",count=1,reward=450,season=3},
 {npc="rowan",item="carp",count=2,reward=160,season=4},
 {npc="ada",item="wood",count=15,reward=180},
 {npc="bram",item="stone",count=10,reward=150},
 {npc="elin",item="herb",count=2,reward=150},
}
function C.offers(day)
 local week=math.floor((day-1)/7)
 local _,season=C.date(day)
 return {C.requests[season],C.requests[5+week%3]},week
end
function C.new() return {claimed={}} end
function C.expire(state,day)
 if state.active and day>state.active.due then state.active=nil; return true end
 return false
end
function C.accept(state,index,day)
 C.expire(state,day)
 local offers,week=C.offers(day)
 local r=offers[index]
 local key=week..":"..index
 if not r or state.active or state.claimed[key] then return false end
 state.active={key=key,npc=r.npc,item=r.item,count=r.count,reward=r.reward,due=day+2}
 state.claimed[key]=true
 -- Keep only recent offer IDs, to bound saved state.
 for k in pairs(state.claimed) do
  if (tonumber(k:match("^(%d+):")) or 0)<week-1 then state.claimed[k]=nil end
 end
 return true
end
function C.deliver(state,npc,day,available)
 C.expire(state,day)
 local r=state.active
 if not r or r.npc~=npc or available<r.count then return end
 state.active=nil
 return r
end
return C
