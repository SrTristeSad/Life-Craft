local L=lifecraft_life
local U=dofile(core.get_modpath("lifecraft_life").."/interface_rules.lua")
local M=lifecraft_world.layout
local R=L.rules
local T=L.transport_rules
local states={}
local bars={}
local function now() return core.get_us_time()/1000000 end
local function bar_texture(kind,step)
 local key=kind..":"..step
 if bars[key] then return bars[key] end
 local c=kind=="energy" and {116,188,89} or {207,82,77}
 local rows={}
 for y=0,11 do
  for x=0,175 do
   local a=(x<2 or x>=174 or y<2 or y>=10) and {59,53,44} or x-2<172*step/U.bar_steps and c or {54,58,54}
   rows[#rows+1]=string.char(a[1],a[2],a[3],255)
  end
 end
 bars[key]="[png:"..core.encode_base64(core.encode_png(176,12,table.concat(rows)))
 return bars[key]
end
local function text(p,y,color)
 return p:hud_add({hud_elem_type="text",position={x=1,y=0},offset={x=-16,y=y},alignment={x=-1,y=1},number=color,text="",scale={x=100,y=30}})
end
local function image(p,y,texture)
 return p:hud_add({hud_elem_type="image",position={x=1,y=0},offset={x=-16,y=y},alignment={x=-1,y=1},text=texture,scale={x=1,y=1}})
end
local function set(p,s,key,value)
 if s.values[key]~=value and s.ids[key] then
  p:hud_change(s.ids[key],"text",value)
  s.values[key]=value
 end
end
local function delete(p,s,key)
 if s.ids[key] then p:hud_remove(s.ids[key]); s.ids[key]=nil; s.values[key]=nil end
end
function L.notify(p,key,label,amount)
 if not p or not p:is_player() then return end
 local s=states[p:get_player_name()]
 if s then U.notice(s.queue,key,label,amount,now()) end
end
function L.init_hud(p)
 local name=p:get_player_name()
 if states[name] then return end
 local s={ids={},values={},queue={}}
 states[name]=s
 s.ids.date=text(p,8,0xF5E5C5)
 s.ids.clock=text(p,29,0xFFFFFF)
 s.ids.gold=text(p,50,0xF1CE76)
 s.ids.energy=text(p,73,0xDEF2D0)
 s.ids.energy_bar=image(p,96,bar_texture("energy",20))
 s.ids.zone=text(p,115,0xDBE5D6)
 s.ids.nav=text(p,137,0xECD494)
 for i=1,U.notice_limit do
  s.ids["notice"..i]=p:hud_add({hud_elem_type="text",position={x=0.5,y=0.17},
   offset={x=0,y=(i-1)*23},alignment={x=0,y=0},number=0xF6E5AB,text="",scale={x=100,y=30}})
 end
end
function L.refresh_interface(p)
 local s=states[p:get_player_name()]
 if not s then return end
 local y,season,day=R.date(L.day())
 set(p,s,"date",R.seasons[season].." "..day.." | Year "..y)
 set(p,s,"clock",R.time(L.minute()).."  |  "..L.weather_rules.labels[L.weather_rules.kind(L.day())])
 set(p,s,"gold",tostring(L.gold(p)).." G")
 local energy=L.energy(p)
 set(p,s,"energy","Energy "..energy.."/"..R.max_energy)
 set(p,s,"energy_bar",bar_texture("energy",U.bar(energy,R.max_energy)))
 local pos=p:get_pos()
 if pos then
  local floor=lifecraft_world.mine.level_at(pos)
  local zone=M.zone(math.floor(pos.x+0.5),math.floor(pos.z+0.5))
  set(p,s,"zone",floor and ("Mine - floor "..floor) or (U.labels[zone] or zone))
  if floor and lifecraft_mines and lifecraft_mines.health then
   if not s.ids.hp then
    s.ids.hp=text(p,159,0xF4C8BD)
    s.ids.hp_bar=image(p,182,bar_texture("health",20))
   end
   local hp,max=lifecraft_mines.health(p),lifecraft_mines.max_health(p)
   set(p,s,"hp","Health "..hp.."/"..max)
   set(p,s,"hp_bar",bar_texture("health",U.bar(hp,max)))
  else delete(p,s,"hp"); delete(p,s,"hp_bar") end
  local dest=T.stops[p:get_meta():get_string("lc_map_target")]
  local nav=""
  if dest and not floor then
   local dx,dz=dest.x-pos.x,dest.z-pos.z
   local dist=math.sqrt(dx*dx+dz*dz)
   nav=dist<=T.radius and ("Arrived: "..dest.label) or (dest.label.." | "..math.floor(dist+0.5).." m "..U.direction(dx,dz))
  end
  set(p,s,"nav",nav)
 end
 U.prune(s.queue,now())
 for i=1,U.notice_limit do set(p,s,"notice"..i,s.queue[i] and U.notice_text(s.queue[i]) or "") end
end
local elapsed=0
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<0.25 then return end
 elapsed=0
 for _,p in ipairs(core.get_connected_players()) do L.refresh_interface(p) end
end)
core.register_on_leaveplayer(function(p) states[p:get_player_name()]=nil end)
