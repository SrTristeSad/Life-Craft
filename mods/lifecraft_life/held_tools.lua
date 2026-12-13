local L=lifecraft_life
local A=L.appearance_rules
local entity="lifecraft_life:held_tool_visual"
local active={}
local elapsed=0
local function remove(name)
 local s=active[name]
 if s and s.object and s.object:get_pos() then s.object:remove() end
 active[name]=nil
end
core.register_entity(entity,{
 initial_properties={physical=false,collide_with_objects=false,pointable=false,static_save=false,visual="mesh",
  mesh="lc_tool_axe.obj",textures={"lc_player.png"},visual_size={x=1,y=1,z=1}},
 on_activate=function(self,raw)
  self.owner=raw
  if raw=="" or not core.get_player_by_name(raw) then self.object:remove() end
 end,
 on_step=function(self)
  if not self.owner then return end
  local p=core.get_player_by_name(self.owner)
  if not p or self.object:get_attach()~=p then self.object:remove() end
 end,
})
local function update(p,dt)
 local name=p:get_player_name()
 local stack=p:get_wielded_item()
 local kind,key=A.tool(stack:get_name())
 local tier=L.tool_tier and L.tool_tier(stack) or 0
 local signature=kind and key..":"..tier or ""
 local s=active[name]
 if not kind then
  if s then
   if s.gesture and p.set_bone_override then p:set_bone_override("arm_r") end
   remove(name)
  end
  return
 end
 if not s or not s.object or not s.object:get_pos() or s.signature~=signature then
  if s and s.gesture and p.set_bone_override then p:set_bone_override("arm_r") end
  remove(name)
  local obj=core.add_entity(p:get_pos(),entity,name)
  if not obj then return end
  local metal=A.metal(key,tier)
  local colors={{124,83,47},metal,{66,74,80},{189,154,87}}
  obj:set_properties({mesh="lc_tool_"..kind..".obj",textures={L.palette_texture(colors)}})
  obj:set_attach(p,"arm_r",{x=0,y=-4.8,z=-0.3},{x=0,y=0,z=0},false)
  s={object=obj,signature=signature,phase=0}
  active[name]=s
 end
 local controls=p:get_player_control()
 local using=(controls.dig or controls.LMB or controls.place or controls.RMB) and not p:get_attach()
 if using and p.set_bone_override then
  s.phase=(s.phase+dt*1.8)%1
  local x,y,z=A.gesture(kind,s.phase)
  p:set_bone_override("arm_r",{rotation={vec={x=x,y=y,z=z},absolute=true,interpolation=0.08}})
  s.gesture=true
 elseif s.gesture then
  if p.set_bone_override then p:set_bone_override("arm_r") end
  s.gesture=false; s.phase=0
 end
end
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<0.1 then return end
 local step=elapsed; elapsed=0
 for _,p in ipairs(core.get_connected_players()) do update(p,step) end
end)
core.register_on_leaveplayer(function(p) remove(p:get_player_name()) end)
core.register_on_respawnplayer(function(p)
 remove(p:get_player_name())
 if p.set_bone_override then p:set_bone_override("arm_r") end
end)
