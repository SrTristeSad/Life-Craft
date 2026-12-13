local L=lifecraft_life
local G=dofile(core.get_modpath("lifecraft_life").."/guide_rules.lua")
local formname="lifecraft_life:guide"
local function load(p)
 local raw=p:get_meta():get_string("lc_guide")
 return G.normalize(raw~="" and core.deserialize(raw,true) or nil)
end
function L.guide_mark(p,id)
 local s=load(p)
 if not G.mark(s,id) then return false end
 local meta=p:get_meta()
 meta:set_string("lc_guide",core.serialize(s))
 local done,total=G.progress(s)
 if meta:get_int("lc_guide_active")==1 and L.notify then
  L.notify(p,"guide",done==total and "First steps complete!" or ("First steps: "..done.."/"..total))
 end
 return true
end
local function show(p)
 local s=load(p)
 local done,total,next_step=G.progress(s)
 local active=p:get_meta():get_int("lc_guide_active")==1
 local f={"formspec_version[4]size[13,11]",
  "label[0.5,0.35;Welcome to Life Craft - First steps]",
  "label[0.5,0.9;"..done.."/"..total.." completed | Optional guide - play at your own pace]",
  "box[0.5,1.25;12,0.15;#424A40]"}
 if done>0 then f[#f+1]="box[0.5,1.25;"..(12*done/total)..",0.15;#78AC59]" end
 for i,step in ipairs(G.steps) do
  local y=1.65+(i-1)*0.93
  local status=s[step.id] and "[Done] " or (next_step==step and "[Next] " or "[ ] ")
  f[#f+1]="label[0.5,"..y..";"..core.formspec_escape(status..step.label).."]"
  f[#f+1]="label[0.8,"..(y+0.38)..";"..core.formspec_escape(step.hint).."]"
 end
 f[#f+1]="button[0.5,9.5;4.4,0.7;toggle;"..(active and "Disable guide notifications" or "Enable guide notifications").."]"
 f[#f+1]="button[5.2,9.5;3,0.7;map;Open map]"
 f[#f+1]="button_exit[9.4,9.5;3.1,0.7;close;Close]"
 core.show_formspec(p:get_player_name(),formname,table.concat(f))
end
core.register_on_newplayer(function(p)
 p:get_meta():set_int("lc_guide_active",1)
 p:get_meta():set_int("lc_guide_welcome",1)
end)
core.register_on_joinplayer(function(p)
 local m=p:get_meta()
 if m:get_int("lc_guide_welcome")==1 then
  m:set_int("lc_guide_welcome",0)
  core.chat_send_player(p:get_player_name(),"Welcome to Life Craft! Open Guide in your backpack or type /guide for optional first steps.")
 end
end)
core.register_chatcommand("guide",{description="Open the optional first steps guide",func=function(name)
 local p=core.get_player_by_name(name)
 if not p then return false,"Not connected." end
 show(p); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
 if form=="" and fields.lc_guide then show(p); return true end
 if form~=formname then return end
 if fields.quit then return true end
 if fields.toggle then
  local m=p:get_meta()
  m:set_int("lc_guide_active",1-math.min(1,math.max(0,m:get_int("lc_guide_active"))))
  show(p)
 elseif fields.map then L.open_map(p) end
 return true
end)
