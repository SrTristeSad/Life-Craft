local L=lifecraft_life
local U=dofile(core.get_modpath("lifecraft_life").."/interface_rules.lua")
local M=lifecraft_world.layout
local T=L.transport_rules
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local formname="lifecraft_life:regional_map"
local map_texture
local function map()
 if map_texture then return map_texture end
 local data={}
 local res=192
 for py=0,res-1 do for px=0,res-1 do
  local x,z=U.sample(M,px,py,res)
  local zone=M.zone(x,z)
  local c=U.colors[zone]
  if zone~="sea" and zone~="lake" then
   for _,h in ipairs(S.houses) do
    if not h.purchased and x>=h.x and x<h.x+h.w and z>=h.z and z<h.z+h.d then c={140,91,69}; break end
   end
  end
  data[#data+1]=string.char(c[1],c[2],c[3],255)
 end end
 map_texture="[png:"..core.encode_base64(core.encode_png(res,res,table.concat(data)))
 return map_texture
end
local function position(x,z)
 local a,b=U.project(M,x,z)
 return 0.45+a*8.4,1.05+b*8.4
end
local function marker(f,x,z,size,color,hint)
 local a,b=position(x,z)
 local s=string.format("%.3f,%.3f;%.3f,%.3f;",a-size/2,b-size/2,size,size)
 f[#f+1]="box["..s..color.."]"
 if hint then f[#f+1]="tooltip["..s..core.formspec_escape(hint).."]" end
end
local function show(p)
 local q=p:get_pos()
 if not q then return end
 local target=p:get_meta():get_string("lc_map_target")
 local raw=p:get_meta():get_string("lc_transport")
 local s=raw~="" and core.deserialize(raw,true) or nil
 local visited=type(s)=="table" and type(s.visited)=="table" and s.visited or {}
 local f={"formspec_version[4]size[15,10.6]label[0.45,0.4;Regional map - North is up]",
  "image[0.45,1.05;8.4,8.4;"..core.formspec_escape(map()).."]",
  "label[9.2,0.4;Choose a navigation target]",
  "label[9.2,0.85;Gold = visited | Grey = unvisited]"}
 for i,id in ipairs(T.order) do
  local d=T.stops[id]
  local y=1.35+(i-1)*0.82
  local color=target==id and "#F4E97B" or visited[id] and "#E1AE5A" or "#93999A"
  marker(f,d.x,d.z,0.21,color,d.label)
  f[#f+1]="box[9.2,"..(y+0.16)..";0.24,0.24;"..color.."]"
  f[#f+1]="button[9.65,"..y..";4.85,0.68;target_"..id..";"..core.formspec_escape(d.label).."]"
 end
 if lifecraft_world.mine.level_at(q) then
  marker(f,125,122,0.27,"#FFFFFF","Mine entrance (you are underground)")
 else marker(f,q.x,q.z,0.27,"#FFFFFF","You are here") end
 f[#f+1]="label[0.45,9.7;White: player | Brown: buildings | Beige: roads | Blue: water]"
 f[#f+1]="label[9.2,6.45;"..core.formspec_escape(string.format("X: %d   Z: %d",math.floor(q.x+0.5),math.floor(q.z+0.5))).."]"
 f[#f+1]="label[9.2,6.9;"..core.formspec_escape(T.stops[target] and ("Target: "..T.stops[target].label) or "No target selected").."]"
 f[#f+1]="button[9.2,7.4;2.6,0.7;clear;Clear target]button[12,7.4;2.5,0.7;refresh;Refresh]"
 f[#f+1]="button[9.2,9.5;2.6,0.7;explore;Journal]"
 f[#f+1]="button_exit[12,9.5;2.5,0.7;close;Close]"
 f[#f+1]="label[9.2,8.5;Navigation only. Use /travel at a stop.]"
 core.show_formspec(p:get_player_name(),formname,table.concat(f))
end
function L.open_map(p) show(p) end
core.register_chatcommand("map",{description="Open the regional map",func=function(name)
 local p=core.get_player_by_name(name)
 if not p then return false,"Not connected." end
 show(p); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
 if form=="" and fields.lc_map then show(p); return true end
 if form~=formname then return end
 if fields.quit then return true end
 if fields.explore and L.open_exploration then L.open_exploration(p); return true end
 if fields.clear then p:get_meta():set_string("lc_map_target",""); show(p); return true end
 for _,id in ipairs(T.order) do
  if fields["target_"..id] then p:get_meta():set_string("lc_map_target",id); show(p); return true end
 end
 if fields.refresh then show(p) end
 return true
end)
