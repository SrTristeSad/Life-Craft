local L=lifecraft_life
local M=lifecraft_world.layout
local Surface=dofile(core.get_modpath("lifecraft_world").."/terrain_surface.lua")
local T=dofile(core.get_modpath("lifecraft_life").."/transport_rules.lua")
L.transport_rules=T
local sessions={}
local pending={}
local formname="lifecraft_life:transport"
local function load(p)
 local raw=p:get_meta():get_string("lc_transport")
 local s=raw~="" and core.deserialize(raw,true) or nil
 if type(s)~="table" or type(s.visited)~="table" then return T.new() end
 return s
end
local function save(p,s) p:get_meta():set_string("lc_transport",core.serialize(s)) end
local function unlock()
 return L.community_restored and L.community_restored("forest")
end
local function current(p)
 local pos=p:get_pos()
 if not pos or lifecraft_world.mine.level_at(pos) then return end
 return T.nearest(M,pos)
end
local function discover(p)
 local id=current(p)
 if not id then return end
 local s=load(p)
 if T.visit(s,id) then
  save(p,s); core.chat_send_player(p:get_player_name(),"Transport stop discovered: "..T.stops[id].label)
  if L.notify then L.notify(p,"stop","Discovered: "..T.stops[id].label) end
 end
 return id,s
end
local function show(p,msg)
 local id,s=discover(p)
 s=s or load(p)
 local f={"formspec_version[4]size[11,8.8]label[0.5,0.4;Regional transport]",
  "label[0.5,0.95;"..(id and ("Current: "..T.stops[id].label) or "Visit a transport stop to depart.").."]",
  "label[0.5,1.45;"..(unlock() and "Service open 06:00 - midnight" or "Complete Forest supplies at the community center to unlock service.").."]"}
 for i,key in ipairs(T.order) do
  local q=T.position(M,key)
  local y=2+(i-1)*0.83
  f[#f+1]="label[0.5,"..y..";"..T.stops[key].label.." ("..q.x..", "..q.z..") - "..(s.visited[key] and "Discovered" or "Not visited").."]"
  local fee=T.fee(s,id,key,unlock())
  if fee and T.travel_open(L.minute()) then f[#f+1]="button[7.5,"..(y-0.2)..";3,0.65;go_"..key..";Travel "..fee.."g]" end
 end
 if msg then f[#f+1]="label[0.5,7.35;"..core.formspec_escape(msg).."]" end
 f[#f+1]="button_exit[7.8,7.85;2.7,0.7;close;Close]"
 sessions[p:get_player_name()]=id or false
 core.show_formspec(p:get_player_name(),formname,table.concat(f))
end
function L.open_transport(p) show(p) end
local function safe(q)
 local a=core.get_node_or_nil(q)
 local b=core.get_node_or_nil({x=q.x,y=q.y+1,z=q.z})
 local c=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
 return a and b and c and a.name=="air" and b.name=="air" and T.safe_surface(Surface,c.name)
end
local function depart(p,from,to)
 local name=p:get_player_name()
 if pending[name] then return end
 local fee=T.fee(load(p),from,to,unlock())
 if not fee or current(p)~=from or not T.travel_open(L.minute()) then return end
 if p:get_attach() then show(p,"Dismount before traveling."); return end
 if L.gold(p)<fee then show(p,"Not enough gold."); return end
 local target=T.position(M,to)
 local job={from=from,to=to}
 pending[name]=job
 core.emerge_area(vector.subtract(target,3),vector.add(target,3),function(_,_,remaining)
  if remaining~=0 or pending[name]~=job then return end
  pending[name]=nil
  local player=core.get_player_by_name(name)
  if not player or current(player)~=from or player:get_attach() or not T.travel_open(L.minute()) then return end
  local cost=T.fee(load(player),from,to,unlock())
  if not cost then return end
  local landing
  for _,o in ipairs({{0,0},{1,0},{-1,0},{0,1},{0,-1}}) do
   local x,z=target.x+o[1],target.z+o[2]
   local q={x=x,y=M.height(x,z)+1,z=z}
   if safe(q) then landing=q; break end
  end
  if not landing then show(player,"Destination obstructed. No fare charged."); return end
  if not L.pay_gold(player,cost) then show(player,"Not enough gold."); return end
  sessions[name]=nil
  core.close_formspec(name,formname)
  player:set_pos(landing)
  core.chat_send_player(name,"Arrived: "..T.stops[to].label)
 end)
end
core.register_chatcommand("travel",{description="List regional transport stops",func=function(name)
 local p=core.get_player_by_name(name)
 if not p then return false,"Not connected." end
 show(p); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
 if form~=formname then return end
 local name=p:get_player_name()
 local from=sessions[name]
 if fields.quit then sessions[name]=nil; return true end
 if not from or current(p)~=from then return true end
 for _,id in ipairs(T.order) do if fields["go_"..id] then depart(p,from,id); break end end
 return true
end)
core.register_on_leaveplayer(function(p)
 local name=p:get_player_name()
 sessions[name]=nil; pending[name]=nil
end)
local elapsed=0
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<1 then return end
 elapsed=0
 for _,p in ipairs(core.get_connected_players()) do discover(p) end
end)
