local L=lifecraft_life
local P=dofile(core.get_modpath("lifecraft_life").."/player_visual_rules.lua")
local active={}
local function camera(p,mode)
 local def=P.cameras[mode] or P.cameras.free
 p:set_eye_offset(vector.zero(),def.back,{x=0,y=0,z=0})
 if p.set_camera then p:set_camera({mode=def.mode}) end
end
local function apply(p)
 p:set_properties({visual="mesh",mesh="lc_player.b3d",textures={L.player_texture(p)},visual_size={x=1,y=1,z=1},eye_height=1.47})
 p:set_local_animation(P.frames.idle,P.frames.walk,P.frames.dig,P.frames.walk_dig,P.speed)
 p:set_animation(P.frames.idle,P.speed,0,true)
 active[p:get_player_name()]="idle"
 local mode=p:get_meta():get_string("lc_camera")
 camera(p,mode~="" and mode or "free")
end
core.register_on_joinplayer(apply)
core.register_on_respawnplayer(function(p) apply(p) end)
core.register_on_leaveplayer(function(p) active[p:get_player_name()]=nil end)
core.register_chatcommand("camera",{params="first | third | free",description="Set camera preference (F7 cycles views in free mode)",func=function(name,param)
 local p=core.get_player_by_name(name)
 if not p or not P.cameras[param] then return false,"Usage: /camera first | third | free" end
 p:get_meta():set_string("lc_camera",param)
 camera(p,param)
 if not p.set_camera then return true,"Camera offset set. Press F7 to select the view." end
 return true,"Camera: "..param
end})
local elapsed=0
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<0.1 then return end
 elapsed=0
 for _,p in ipairs(core.get_connected_players()) do
  local name=p:get_player_name()
  local state=P.state(p:get_player_control(),p:get_velocity(),p:get_attach()~=nil)
  if state~=active[name] then
   active[name]=state
   if state=="ride" then
    local none={x=0,y=0}
    p:set_local_animation(none,none,none,none,P.speed)
   else
    p:set_local_animation(P.frames.idle,P.frames.walk,P.frames.dig,P.frames.walk_dig,P.speed)
   end
   p:set_animation(P.frames[state],P.speed,0.1,true)
  end
 end
end)
