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
local function apply(p,s)
 s=A.normalize(s)
 p:get_meta():set_string("lc_appearance",core.serialize(s))
 p:set_properties({textures={texture(A.palette(s))}})
end
local function show(p)
 local s=load(p)
 local f={"formspec_version[4]size[11,7]label[0.5,0.4;Character appearance]",
  "model[0.6,1;4.4,5;preview;lc_player.b3d;"..core.formspec_escape(texture(A.palette(s)))..";0,180;false;true;1,20;30]"}
 local labels={skin="Skin tone",shirt="Shirt",hair="Hair color",trousers="Trousers"}
 for i,key in ipairs(A.order) do
  local y=1.2+(i-1)*1.05
  local c=A.options[key][s[key]]
  local color=string.format("#%02x%02x%02x",c[1],c[2],c[3])
  f[#f+1]="label[5.1,"..y..";"..labels[key].." "..s[key].."/"..#A.options[key].."]box[8.8,"..(y-0.12)..";0.6,0.5;"..color.."]"
  f[#f+1]="button[5.1,"..(y+0.28)..";1.3,0.6;prev_"..key..";<]button[6.6,"..(y+0.28)..";1.3,0.6;next_"..key..";>]"
 end
 f[#f+1]="button[5.1,5.65;2.4,0.7;reset;Reset]button_exit[8,6.1;2.4,0.65;close;Done]"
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
