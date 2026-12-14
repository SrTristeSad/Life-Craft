local L=lifecraft_life
local A=dofile(core.get_modpath("lifecraft_life").."/appearance_rules.lua")
L.appearance_rules=A
local formname="lifecraft_life:appearance"
local function load(p)
 local raw=p:get_meta():get_string("lc_appearance")
 return A.normalize(raw~="" and core.deserialize(raw,true) or nil)
end
local function texture(colors)
 local row={}
 for _,c in ipairs(colors) do row[#row+1]=string.rep(string.char(c[1],c[2],c[3],255),8) end
 return "[png:"..core.encode_base64(core.encode_png(#colors*8,8,string.rep(table.concat(row),8)))
end
L.palette_texture=texture
function L.player_texture(p) return texture(A.palette(load(p))) end
function L.player_mesh(p) return A.mesh(load(p)) end
local function apply(p,s)
 s=A.normalize(s)
 local mesh=A.mesh(s)
 local old=p:get_properties()
 local changed=not old or old.mesh~=mesh
 p:get_meta():set_string("lc_appearance",core.serialize(s))
 if changed then
  if L.refresh_held_visual then L.refresh_held_visual(p) end
  p:set_properties({mesh=mesh,textures={texture(A.palette(s))}})
  if L.refresh_player_animation then L.refresh_player_animation(p) end
 else
  p:set_properties({textures={texture(A.palette(s))}})
 end
end
local function show(p)
 local s=load(p)
 local f={"formspec_version[4]size[11.5,9]label[0.5,0.4;Character appearance]",
  "model[0.5,1;4.5,6.9;preview;"..A.mesh(s)..";"..core.formspec_escape(texture(A.palette(s)))..";0,180;false;true;1,20;30]"}
 local labels={skin="Skin tone",shirt="Shirt color",hair="Hair color",trousers="Trousers",hairstyle="Hair style",outfit="Clothing"}
 for i,key in ipairs(A.order) do
  local y=1.12+(i-1)*1.08
  local option=A.options[key][s[key]]
  local label=labels[key].." "..s[key].."/"..#A.options[key]
  if type(option)=="table" then
   local color=string.format("#%02x%02x%02x",option[1],option[2],option[3])
   f[#f+1]="label[5.25,"..y..";"..label.."]box[9.9,"..(y-0.18)..";0.65,0.45;"..color.."]"
  else
   f[#f+1]="label[5.25,"..y..";"..label.." - "..core.formspec_escape(option).."]"
  end
  f[#f+1]="button[5.25,"..(y+.28)..";1.45,.64;prev_"..key..";<]button[6.90,"..(y+.28)..";1.45,.64;next_"..key..";>]"
 end
 f[#f+1]="label[.65,8.08;Drag the preview to rotate.]button[5.25,7.9;2.3,.7;reset;Reset]button_exit[8.65,7.9;2.3,.7;close;Done]"
 core.show_formspec(p:get_player_name(),formname,table.concat(f))
end
core.register_chatcommand("appearance",{description="Customize your character",func=function(name)
 local p=core.get_player_by_name(name)
 if not p then return false,"Not connected." end
 show(p); return true
end})
core.register_on_player_receive_fields(function(p,form,fields)
 if form=="" and fields.lc_appearance then show(p); return true end
 if form~=formname then return end
 if fields.quit then return true end
 local s=load(p)
 if fields.reset then apply(p,A.normalize(nil)); show(p); return true end
 for _,key in ipairs(A.order) do
  if fields["prev_"..key] or fields["next_"..key] then
   A.cycle(s,key,fields["prev_"..key] and -1 or 1)
   apply(p,s); show(p); return true
  end
 end
 return true
end)
