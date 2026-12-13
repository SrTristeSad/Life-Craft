local L=lifecraft_life
local T=L.transport_rules
local M=lifecraft_world.layout
local entity="lifecraft_life:horse"
local active={}
local function message(p,s) core.chat_send_player(p:get_player_name(),s) end
local function ground(q)
 local n=core.get_node_or_nil(q)
 local head=core.get_node_or_nil({x=q.x,y=q.y+1,z=q.z})
 local floor=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
 if not n or not head or not floor or n.name~="air" or head.name~="air" then return false end
 local def=core.registered_nodes[floor.name]
 return def and def.walkable and (not def.liquidtype or def.liquidtype=="none")
end
local function safe_pos(q)
 return q and q.x>=M.min+2 and q.x<=M.max-2 and q.z>=M.min+2 and q.z<=M.max-2 and q.y>=1 and not lifecraft_world.mine.level_at(q)
end
local function dismount(self,p)
 if p and p:get_attach()==self.object then
  local q=self.object:get_pos()
  p:set_detach()
  if q then
   local pos=vector.round(q)
   for _,o in ipairs({{2,0},{-2,0},{0,2},{0,-2},{1,0},{-1,0}}) do
    local v={x=pos.x+o[1],y=pos.y,z=pos.z+o[2]}
    if safe_pos(v) and ground(v) then p:set_pos(v); break end
   end
  end
 end
 self.rider=nil
end
local function texture()
 local data={}
 local cols={{145,91,52},{77,49,32},{202,167,119},{38,32,28}}
 for y=0,7 do for x=0,31 do
  local c=cols[math.floor(x/8)+1]
  data[#data+1]=string.char(c[1],c[2],c[3],255)
 end end
 return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end
local tex=texture()
core.register_entity(entity,{
 initial_properties={physical=true,collide_with_objects=false,static_save=false,visual="mesh",mesh="lc_horse.obj",textures={tex},
  visual_size={x=1,y=1,z=1},collisionbox={-0.45,-0.5,-0.65,0.45,1.0,0.65},selectionbox={-0.55,-0.5,-0.8,0.55,1.3,0.8},stepheight=1.05,pointable=true},
 on_activate=function(self,raw)
  self.owner=raw
  if raw=="" or (active[raw] and active[raw]:get_pos()) then self.object:remove(); return end
  active[raw]=self.object
  self.object:set_acceleration({x=0,y=-9.81,z=0})
  self.object:set_properties({nametag=raw.."'s horse"})
 end,
 on_rightclick=function(self,p)
  if not p or not p:is_player() or p:get_player_name()~=self.owner then return end
  if self.rider then dismount(self,p); return end
  if p:get_attach() or not safe_pos(self.object:get_pos()) then return end
  self.rider=p:get_player_name()
  p:set_attach(self.object,"",{x=0,y=8,z=0},{x=0,y=0,z=0})
  message(p,"Mounted. Move with your usual controls; sneak to dismount.")
 end,
 on_step=function(self,dt)
  local q=self.object:get_pos()
  if not q then return end
  local p=core.get_player_by_name(self.owner)
  if not p then self.object:remove(); return end
  if not safe_pos(q) then
   dismount(self,p)
   self.object:remove()
   message(p,"Horse returned to the stable. Use /horse near the stable.")
   return
  end
  if not self.rider then
   local v=self.object:get_velocity()
   self.object:set_velocity({x=0,y=v.y,z=0})
   if vector.distance(p:get_pos(),q)>80 then self.object:remove() end
   return
  end
  if p:get_attach()~=self.object then self.rider=nil; return end
  local keys=p:get_player_control()
  if keys.sneak then dismount(self,p); return end
  local look=p:get_look_horizontal()
  local forward=(keys.up and 1 or 0)-(keys.down and 1 or 0)
  local side=(keys.right and 1 or 0)-(keys.left and 1 or 0)
  local len=math.max(1,math.sqrt(forward^2+side^2))
  local dx=(-math.sin(look)*forward+math.cos(look)*side)/len
  local dz=(math.cos(look)*forward+math.sin(look)*side)/len
  local speed=keys.aux1 and 8 or 5.5
  local nextpos={x=q.x+dx,y=q.y,z=q.z+dz}
  local zone=M.zone(math.floor(nextpos.x+0.5),math.floor(nextpos.z+0.5))
  if zone=="sea" or zone=="lake" or not safe_pos(nextpos) then dx=0; dz=0 end
  local v=self.object:get_velocity()
  self.object:set_yaw(look+math.pi)
  self.object:set_velocity({x=dx*speed,y=v.y,z=dz*speed})
 end,
 on_deactivate=function(self)
  local p=self.owner and core.get_player_by_name(self.owner)
  if p then dismount(self,p) end
  if self.owner and active[self.owner]==self.object then active[self.owner]=nil end
 end,
})
core.register_chatcommand("horse",{description="Bring your horse out of the completed stable",func=function(name)
 local p=core.get_player_by_name(name)
 if not p or not p:get_pos() then return false,"Not connected." end
 if not L.building_owned("stable") then return false,"Order the stable at the carpentry first." end
 if vector.distance(p:get_pos(),T.home)>10 then return false,"Visit the stable at (-101,44) to call your horse." end
 local obj=active[name]
 if obj and obj:get_pos() then
  local e=obj:get_luaentity()
  if e and e.rider then return false,"Dismount first." end
 end
 if not ground(T.home) then return false,"Stable space is obstructed." end
 if obj and obj:get_pos() then obj:remove() end
 local spawned=core.add_entity(T.home,entity,name)
 return spawned~=nil,spawned and "Horse ready at the stable." or "Could not summon horse."
end})
core.register_on_leaveplayer(function(p)
 local name=p:get_player_name()
 local obj=active[name]
 if obj then
  local e=obj:get_luaentity()
  if e then dismount(e,p) end
  obj:remove(); active[name]=nil
 end
end)
