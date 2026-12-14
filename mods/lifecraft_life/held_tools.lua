-- Cosmetic held objects; authoritative tools and inventory remain unchanged.
local L=lifecraft_life
local A=L.appearance_rules
local P=L.player_visual_rules
local entity="lifecraft_life:held_tool_visual"
local active,actions={},{}
local elapsed=0
local function remove(name,p)
 local s=active[name]
 if s then
  if s.gesture and p and p.set_bone_override then p:set_bone_override("arm_r") end
  if s.object and s.object:get_pos() then s.object:remove() end
 end
 active[name]=nil
end
function L.play_tool_action(p,expected)
 if not p or core.get_player_by_name(p:get_player_name())~=p or p:get_attach() then return false end
 local stack=p:get_wielded_item()
 local kind,key=A.tool(stack:get_name())
 if not kind or (expected and expected~=kind) or not A.action_time[kind] then return false end
 actions[p:get_player_name()]={kind=kind,key=key,start=core.get_us_time()/1000000}
 return true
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
  if not p or p:get_attach() or self.object:get_attach()~=p then self.object:remove() end
 end,
})
local function update(p)
 local name=p:get_player_name()
 if p:get_attach() then remove(name,p); actions[name]=nil; return end
 local stack=p:get_wielded_item()
 local item=stack:get_name()
 local kind,key=A.tool(item)
 local carry=not kind and P.carry(item,L.rules.crops) and core.registered_items[item]~=nil
 local tier=kind and L.tool_tier and L.tool_tier(stack) or 0
 local signature=kind and ("tool:"..key..":"..tier) or carry and ("carry:"..item) or nil
 local s=active[name]
 if not signature then remove(name,p); actions[name]=nil; return end
 if not s or not s.object or not s.object:get_pos() or s.signature~=signature then
  remove(name,p)
  local obj=core.add_entity(p:get_pos(),entity,name)
  if not obj or not obj:get_pos() then return end
  if kind then
   local colors={{124,83,47},A.metal(key,tier),{66,74,80},{189,154,87}}
   obj:set_properties({mesh="lc_tool_"..kind..".obj",textures={L.palette_texture(colors)}})
   obj:set_attach(p,A.grip.bone,A.grip.offset,A.grip.rotation,false)
  else
   obj:set_properties({visual="wielditem",wield_item=item,textures={item},visual_size={x=.23,y=.23,z=.23}})
   obj:set_attach(p,"torso",{x=0,y=1.8,z=4.65},{x=0,y=180,z=0},false)
  end
  s={object=obj,signature=signature}
  active[name]=s
 end
 local action=actions[name]
 local phase=action and kind and action.key==key and (core.get_us_time()/1000000-action.start)/A.action_time[kind]
 if phase and phase<1 and p.set_bone_override then
  local x,y,z=A.gesture(kind,phase)
  p:set_bone_override("arm_r",{rotation={vec={x=-x,y=y,z=-z},absolute=true,interpolation=.06}})
  s.gesture=true
 else
  actions[name]=nil
  if s.gesture then
   if p.set_bone_override then p:set_bone_override("arm_r") end
   s.gesture=false
  end
 end
end
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<.075 then return end
 elapsed=0
 for _,p in ipairs(core.get_connected_players()) do update(p) end
end)
local function cleanup(p)
 local name=p:get_player_name()
 remove(name,p); actions[name]=nil
end
L.refresh_held_visual=cleanup
core.register_on_leaveplayer(cleanup)
core.register_on_respawnplayer(cleanup)
