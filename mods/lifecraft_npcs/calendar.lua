local N=lifecraft_npcs
local R=N.rules
local C=R.calendar
local L=lifecraft_life
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local P="lifecraft_life:"
local form="lifecraft_npcs:calendar"
local sessions={}
local function save(p,state) p:get_meta():set_string("lc_requests",core.serialize(state)) end
local function load(p)
 local raw=p:get_meta():get_string("lc_requests")
 local s=raw~="" and core.deserialize(raw,true) or nil
 if type(s)~="table" or type(s.claimed)~="table" then s=C.new() end
 if C.expire(s,L.day()) then save(p,s) end
 return s
end
local function board_near(p)
 local q=S.stations.noticeboard
 local node=core.get_node_or_nil(q)
 return p:get_pos() and vector.distance(p:get_pos(),q)<=5 and node and node.name=="lifecraft_world:noticeboard"
end
local function variants(key)
 if L.rules.crops[key] then return {key,key.."_silver",key.."_gold"} end
 return {key}
end
local function inventory_plan(p,key,need)
 local list={}
 for i,s in ipairs(p:get_inventory():get_list("main") or {}) do list[i]=ItemStack(s) end
 for _,k in ipairs(variants(key)) do
  for _,s in ipairs(list) do
   if s:get_name()==P..k and need>0 then
    local take=math.min(need,s:get_count()); s:take_item(take); need=need-take
   end
  end
 end
 if need==0 then return list end
end
function N.has_request(p,id)
 local a=load(p).active
 return a and a.npc==id
end
function N.deliver_request(p,id)
 if not N.nearby(p,id) then return "Find the requester." end
 local s=load(p)
 local a=s.active
 if not a or a.npc~=id then return "No active request." end
 local list=inventory_plan(p,a.item,a.count)
 if not list then return "Missing requested items." end
 local result=C.deliver(s,id,L.day(),a.count)
 if not result then return "Request expired." end
 p:get_inventory():set_list("main",list)
 save(p,s)
 L.reward_gold(p,result.reward)
 N.add_friendship(p,id,100)
 return "Request completed! +"..result.reward.."g and 100 friendship."
end
local function date_text(day)
 local y,s,d=C.date(day)
 return L.rules.seasons[s].." "..d..", Year "..y
end
local function label(key)
 local def=core.registered_items[P..key]
 return def and def.description or key
end
local function show(p,page,msg,remote)
 local near=board_near(p)
 if not remote and not near then return end
 local state=load(p)
 local esc=core.formspec_escape
 local f={"formspec_version[4]size[12,9]label[0.5,0.4;"..date_text(L.day()).."]",
  "button[0.5,0.9;3,0.7;cal;Calendar]button[3.7,0.9;3,0.7;journal;Requests]button[6.9,0.9;3,0.7;festival;Festival]"}
 if page=="cal" then
  local _,season,today=C.date(L.day())
  for i,name in ipairs({"Mon","Tue","Wed","Thu","Fri","Sat","Sun"}) do f[#f+1]="label["..(0.62+(i-1)*1.55)..",1.67;"..name.."]" end
  for d=1,28 do
   local x=0.5+((d-1)%7)*1.55
   local y=2.05+math.floor((d-1)/7)*1.25
   local title=""
   for _,id in ipairs(R.order) do
    local b=C.birthdays[id]
    if b[1]==season and b[2]==d then title=R.villagers[id].name end
   end
   for _,e in ipairs(C.events) do
    if e.season==season and e.day==d then title=e.label end
   end
   f[#f+1]="box["..x..","..y..";1.42,1.15;"..(today==d and "#597F4B" or "#484D4A").."]"
   f[#f+1]="label["..(x+0.12)..","..(y+0.25)..";"..d.."]"
   if title~="" then f[#f+1]="textarea["..(x+0.05)..","..(y+0.4)..";1.35,0.85;;;"..esc(title).."]" end
  end
  f[#f+1]="label[0.5,7.2;Birthdays: gifts have an 8x friendship effect.]"
  local next_event
  local best=113
  local current=(L.day()-1)%112+1
  for _,e in ipairs(C.events) do
   local target=(e.season-1)*28+e.day
   local delta=(target-current)%112
   if delta<best then best=delta; next_event=e end
  end
  if next_event then f[#f+1]="label[0.5,7.65;Next festival: "..esc(next_event.label).." | "..(best==0 and "Today" or best.." days").."]" end
 elseif page=="journal" then
  if state.active then
   local a=state.active
   f[#f+1]="label[0.5,1.95;Active request: "..R.villagers[a.npc].name.."]"
   f[#f+1]="label[0.5,2.5;Deliver "..a.count.." x "..esc(label(a.item)).." by "..date_text(a.due).."]"
   f[#f+1]="label[0.5,3.05;Reward: "..a.reward.."g and 100 friendship.]"
   f[#f+1]="label[0.5,3.6;Talk to the requester to deliver the items.]"
   f[#f+1]="button[0.5,4.2;3,0.7;abandon;Abandon]"
  else
   local offers,week=C.offers(L.day())
   f[#f+1]="label[0.5,1.95;Weekly requests - accept one at the town noticeboard.]"
   for i,a in ipairs(offers) do
    local y=2.6+(i-1)*1.6
    f[#f+1]="label[0.5,"..y..";"..R.villagers[a.npc].name.." needs "..a.count.." x "..esc(label(a.item)).."]"
    f[#f+1]="label[0.5,"..(y+0.5)..";Reward: "..a.reward.."g | 2 days to deliver]"
    if near and not state.claimed[week..":"..i] then
     f[#f+1]="button[8.5,"..y..";2.8,0.75;accept_"..i..";Accept]"
    elseif state.claimed[week..":"..i] then f[#f+1]="label[8.5,"..y..";Already accepted]" end
   end
  end
 else
  local e=C.event(L.day())
  if e then
   f[#f+1]="label[0.5,2;"..e.label.." | 10:00 - 18:00]"
   f[#f+1]="label[0.5,2.6;Bring 1 "..esc(label(e.item)).." to the town noticeboard.]"
   f[#f+1]="label[0.5,3.2;Reward: "..e.reward.."g and 40 friendship with every villager.]"
   if state.last_event==L.day() then f[#f+1]="label[0.5,4;Participated today.]"
   elseif near and C.event_open(L.day(),L.minute()) then f[#f+1]="button[0.5,4;4,0.8;join_event;Contribute and celebrate]"
   else f[#f+1]="label[0.5,4;Visit the plaza during event hours.]" end
   local game=N.festival_rules and N.festival_rules.games[e.id]
   if game then
    local progress=N.festival_status(p,L.day())
    f[#f+1]="label[0.5,5.15;"..esc(game.title).." | 3 rounds | Up to 100 G]"
    f[#f+1]="label[0.5,5.65;Optional challenge: "..(progress.claimed and "Prize claimed" or ((progress.index-1).."/3 answered")).."]"
    if near and C.event_open(L.day(),L.minute()) then
     f[#f+1]="button[0.5,6.15;5.2,0.75;play_challenge;Open festival challenge]"
    end
   end
  else f[#f+1]="label[0.5,2;No festival today. Check the calendar.]"
  end
 end
 if msg then f[#f+1]="label[0.5,8;"..esc(msg).."]" end
 f[#f+1]="button_exit[8.5,8.25;2.8,0.65;close;Close]"
 sessions[p:get_player_name()]={page=page,remote=remote}
 core.show_formspec(p:get_player_name(),form,table.concat(f))
end
function N.open_board(p) show(p,"cal",nil,false) end
function N.open_festival_calendar(p) show(p,"festival",nil,false) end
core.register_chatcommand("calendar",{description="Open calendar and request journal",func=function(name)
 local p=core.get_player_by_name(name)
 if not p then return false,"Not connected." end
 show(p,"cal",nil,true); return true
end})
core.register_on_player_receive_fields(function(p,name,fields)
 if name=="" and fields.lc_calendar then show(p,"cal",nil,true); return true end
 if name~=form then return end
 local s=sessions[p:get_player_name()]
 if fields.quit or not s then sessions[p:get_player_name()]=nil; return true end
 if not s.remote and not board_near(p) then sessions[p:get_player_name()]=nil; return true end
 if fields.cal or fields.journal or fields.festival then
  show(p,fields.cal and "cal" or fields.journal and "journal" or "festival",nil,s.remote); return true
 end
 local state=load(p)
 local msg
 if s.page=="journal" then
  if fields.abandon and state.active then state.active=nil; save(p,state); msg="Request abandoned."
  elseif board_near(p) then
   for i=1,2 do if fields["accept_"..i] then
    if C.accept(state,i,L.day()) then save(p,state); msg="Request accepted." else msg="Request unavailable." end
    break
   end end
  end
 elseif s.page=="festival" and fields.play_challenge and board_near(p) then
  if N.open_festival_challenge and N.open_festival_challenge(p) then return true end
  msg="Festival challenge unavailable."
 elseif s.page=="festival" and fields.join_event and board_near(p) then
  if C.can_join(state,L.day(),L.minute()) then
   local e=C.event(L.day())
   local list=inventory_plan(p,e.item,1)
   if list then
    p:get_inventory():set_list("main",list)
    state.last_event=L.day(); save(p,state)
    L.reward_gold(p,e.reward)
    for _,id in ipairs(R.order) do N.add_friendship(p,id,40) end
    msg="Thank you for joining the celebration!"
   else msg="Bring the requested contribution." end
  else msg="Festival unavailable." end
 end
 show(p,s.page,msg,s.remote); return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
