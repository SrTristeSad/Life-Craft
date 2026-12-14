local L=lifecraft_life
local P=dofile(core.get_modpath("lifecraft_life").."/player_visual_rules.lua")
L.player_visual_rules=P
local active={}
local fades={}
local function camera(p,mode,reset)
 local def,name,pitch=P.camera_plan(mode,reset)
 p:set_eye_offset(vector.zero(),def.back,def.back)
 if p.set_camera then p:set_camera({mode=def.mode}) end
 if p.set_fov then p:set_fov(def.fov,false,.2) end
 if pitch and p.set_look_vertical then p:set_look_vertical(pitch) end
 return name
end
function L.reset_view(p)
 if not p or not p:is_player() then return false end
 p:get_meta():set_string("lc_camera",P.default_camera)
 camera(p,P.default_camera,true)
 return true
end
local function clear_fade(p)
 local name=p:get_player_name()
 local fade=fades[name]
 if fade then p:hud_remove(fade.id); fades[name]=nil end
end
local function local_animations(p,mode)
 local F=P.frames
 if mode=="attached" then
  local none={x=0,y=0}
  p:set_local_animation(none,none,none,none,P.speed)
 elseif mode=="carry" then
  p:set_local_animation(F.carry,F.walk_carry,F.carry,F.walk_carry,P.speed)
 elseif mode=="tool" then
  p:set_local_animation(F.idle,F.walk,F.idle,F.walk,P.speed)
 else p:set_local_animation(F.idle,F.walk,F.dig,F.walk_dig,P.speed) end
end
function L.refresh_player_animation(p)
 local current=active[p:get_player_name()] or {state="idle",mode="normal"}
 local_animations(p,current.mode)
 p:set_animation(P.frames[current.state] or P.frames.idle,P.speed,0,true)
end
local function apply(p)
 clear_fade(p)
 p:set_properties({visual="mesh",mesh=L.player_mesh(p),textures={L.player_texture(p)},visual_size={x=1,y=1,z=1},eye_height=P.eye_height})
 local_animations(p,"normal")
 p:set_animation(P.frames.idle,P.speed,0,true)
 active[p:get_player_name()]={state="idle",mode="normal"}
 local mode=p:get_meta():get_string("lc_camera")
 camera(p,mode,false)
end
core.register_on_joinplayer(apply)
core.register_on_respawnplayer(apply)
core.register_on_leaveplayer(function(p)
 clear_fade(p)
 active[p:get_player_name()]=nil
end)
core.register_chatcommand("camera",{params="first | third | free | farm | shoulder | close",description="Set camera preference (C cycles views in free mode)",func=function(name,param)
 local p=core.get_player_by_name(name)
 if not p or not P.cameras[param] then return false,"Usage: /camera first | third | free | farm | shoulder | close" end
 p:get_meta():set_string("lc_camera",param)
 camera(p,param)
 if not p.set_camera then return true,"Camera offset set. Press your camera key (C by default) to select the view." end
 return true,"Camera: "..param
end})
-- Explicitly restore view without moving the player or changing inventory.
-- Useful if the camera is against terrain or a wall, or points at the sky.
core.register_chatcommand("view",{
 description="Restore the wide third-person camera and viewing angle",
 func=function(name,param)
  local p=core.get_player_by_name(name)
  if not p then return false,"Player not connected." end
  if param~="" then return false,"Usage: /view" end
  L.reset_view(p)
  return true,"View reset. /camera first for first person; /camera free to cycle with C."
 end,
})
-- A cosmetic morning reveal, invoked only after the existing sleep
-- transaction succeeds. No delayed day increment or persistent screen state.
local black="[png:"..core.encode_base64(core.encode_png(1,1,string.char(0,0,0,255)))
function L.sleep_transition(p)
 if not p or core.get_player_by_name(p:get_player_name())~=p then return false end
 clear_fade(p)
 local id=p:hud_add({hud_elem_type="image",position={x=.5,y=.5},alignment={x=0,y=0},
  text=black,scale={x=-100,y=-100},z_index=300})
 if not id then return false end
 fades[p:get_player_name()]={id=id,elapsed=0,alpha=255}
 return true
end
local elapsed=0
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<0.1 then return end
 local step=elapsed; elapsed=0
 for _,p in ipairs(core.get_connected_players()) do
  local name=p:get_player_name()
  local obj=p:get_attach()
  local ent=obj and obj:get_luaentity()
  local attached=obj and P.attachment(ent and ent.name) or nil
  local item=p:get_wielded_item():get_name()
  local carrying=not attached and P.carry(item,L.rules.crops)
  local tool=not attached and L.appearance_rules.tool(item)~=nil
  local mode=attached and "attached" or carrying and "carry" or tool and "tool" or "normal"
  local state=P.state(p:get_player_control(),p:get_velocity(),attached,carrying,tool)
  local old=active[name] or {}
  if mode~=old.mode then local_animations(p,mode) end
  if state~=old.state or mode~=old.mode then p:set_animation(P.frames[state],P.speed,.1,true) end
  active[name]={state=state,mode=mode}
  local fade=fades[name]
  if fade then
   fade.elapsed=fade.elapsed+step
   local alpha=P.fade_alpha(fade.elapsed)
   if alpha==0 then clear_fade(p)
   elseif alpha~=fade.alpha then
    p:hud_change(fade.id,"text",black.."^[opacity:"..alpha)
    fade.alpha=alpha
   end
  end
 end
end)
