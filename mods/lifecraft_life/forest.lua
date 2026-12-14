local L=lifecraft_life
local F=L.forest_rules
local M=lifecraft_world.layout
local P="lifecraft_life:"
local W="lifecraft_world:"
local D=dofile(core.get_modpath("lifecraft_world").."/resources.lua")
local storage=core.get_mod_storage()
local raw=storage:get_string("lc_forage_due")
local due=raw~="" and core.deserialize(raw,true) or nil
if type(due)~="table" then due={} end
local function id(q) return q.x..":"..q.z end
local function tile(c)
 return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(c[1],c[2],c[3],255),64)))
end
local function sprite(c)
 local data={}
 for y=0,7 do for x=0,7 do
  local a=((x-3.5)^2+(y-3.5)^2<13) and 255 or 0
  data[#data+1]=string.char(c[1],c[2],c[3],a)
 end end
 return "[png:"..core.encode_base64(core.encode_png(8,8,table.concat(data)))
end
for key,d in pairs(F.goods) do
 core.register_craftitem(P..key,{description=d.label,inventory_image=sprite(d.color)})
end
local function allowed(p,pos,r)
 return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=r and not core.is_protected(pos,p:get_player_name())
end
local function spot(q)
 return q.y==M.height(q.x,q.z)+1 and F.spot(M,q.x,q.z) and not D.at(M,q.x,q.z)
end
local function collect(q,node,p,stack)
 if not allowed(p,q,5) or not spot(q) or not F.available(L.day(),due[id(q)] or 0) then return stack end
 local key=F.seasonal[L.season()]
 if node.name~=P.."forage_"..key then return stack end
 local count=L.has_profession(p,"foraging","gatherer") and math.random(5)==1 and 2 or 1
 -- Keep the result stable if the player's inventory cannot accept it.
 local meta=core.get_meta(q)
 if meta:get_int("yield")>0 then count=meta:get_int("yield") else meta:set_int("yield",count) end
 local item=ItemStack(P..key.." "..count)
 local inv=p:get_inventory()
 if not inv:room_for_item("main",item) then core.chat_send_player(p:get_player_name(),"Inventory full."); return stack end
 inv:add_item("main",item)
 due[id(q)]=L.day()+4
 storage:set_string("lc_forage_due",core.serialize(due))
 core.remove_node(q)
 L.add_xp(p,"foraging",10)
 return stack
end
for _,key in ipairs(F.seasonal) do
 local d=F.goods[key]
 core.register_node(P.."forage_"..key,{
  description=d.label,drawtype="plantlike",tiles={sprite(d.color)},paramtype="light",
  walkable=false,diggable=false,sunlight_propagates=true,groups={not_in_creative_inventory=1,lc_wild_forage=1},
  on_rightclick=collect,
 })
end
local function refresh(q,node)
 local key=F.seasonal[L.season()]
 if node.name~=P.."forage_"..key then core.set_node(q,{name=P.."forage_"..key}) end
end
core.register_abm({label="Seasonal wild plants",nodenames={"group:lc_wild_forage"},interval=10,chance=1,catch_up=false,action=refresh})
core.register_lbm({label="Seasonal wild plants",name=P.."forest_refresh",nodenames={"group:lc_wild_forage"},run_at_every_load=true,action=refresh})
local function candidates(p,visit)
 local pos=p:get_pos()
 if not pos or pos.y<0 then return end
 local gx,gz=math.floor(pos.x/8),math.floor(pos.z/8)
 for z=gz-3,gz+3 do for x=gx-3,gx+3 do
  local tx=x*8+1+math.floor(M.hash(x+35,z-56)*6)
  local tz=z*8+1+math.floor(M.hash(x-71,z+13)*6)
  local q={x=tx,y=M.height(tx,tz)+1,z=tz}
  if spot(q) and F.available(L.day(),due[id(q)] or 0) then visit(q) end
 end end
end
local elapsed=0
core.register_globalstep(function(dt)
 elapsed=elapsed+dt
 if elapsed<5 then return end
 elapsed=0
 local target=P.."forage_"..F.seasonal[L.season()]
 for _,p in ipairs(core.get_connected_players()) do
  candidates(p,function(q)
   local node=core.get_node_or_nil(q)
   local floor=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
   if node and node.name=="air" and floor and floor.name==W.."grass"
    and not core.is_protected(q,p:get_player_name()) and vector.distance(q,p:get_pos())>2 then
    core.set_node(q,{name=target})
   end
  end)
 end
end)
local sides={{x=1,z=0},{x=-1,z=0},{x=0,z=1},{x=0,z=-1}}
function L.tree_has_tapper(x,y,z)
 for _,v in ipairs(sides) do
  local q={x=x+v.x,y=y,z=z+v.z}
  local n=core.get_node_or_nil(q)
  if n and n.name==P.."tree_tapper" then
   local meta=core.get_meta(q)
   if meta:get_int("tx")==x and meta:get_int("tz")==z and meta:get_int("ty")==y then return true end
  end
 end
 return false
end
local function anchor(meta)
 return {x=meta:get_int("tx"),y=meta:get_int("ty"),z=meta:get_int("tz")}
end
local function source(meta)
 local q=anchor(meta)
 local n=core.get_node_or_nil(q)
 if not n or not lifecraft_world.visual.is_trunk(n.name) then return end
 return F.sap(F.tree_type(M,q.x,q.z))
end
local function status(pos)
 local m=core.get_meta(pos)
 local key=source(m)
 if not key then m:set_string("infotext","Tapper: tree missing")
 elseif L.day()>=m:get_int("due") then m:set_string("infotext","Tapper: "..F.goods[key].label.." ready")
 else m:set_string("infotext","Tapper: ready day "..m:get_int("due")) end
end
core.register_node(P.."tree_tapper",{
 description="Tree tapper",drawtype="nodebox",tiles={tile({156,109,61}),tile({156,165,174})},paramtype="light",
 node_box={type="fixed",fixed={{-0.3,-0.5,-0.3,0.3,0.12,0.3},{-0.09,0.12,-0.09,0.09,0.36,0.09}}},
 groups={dig_immediate=3,lc_tree_tapper=1},
 on_place=function(stack,p,pointed)
  if not pointed or pointed.type~="node" then return stack end
  local a,q=pointed.under,pointed.above
  if not allowed(p,q,5) or core.is_protected(a,p:get_player_name()) or not lifecraft_world.visual.is_trunk(core.get_node(a).name) then return stack end
  if a.y~=M.height(a.x,a.z)+1 or q.y~=a.y or math.abs(a.x-q.x)+math.abs(a.z-q.z)~=1 then return stack end
  local key,days=F.sap(F.tree_type(M,a.x,a.z))
  if not key or L.tree_has_tapper(a.x,a.y,a.z) or core.get_node(q).name~="air" then return stack end
  local floor=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
  if not floor or floor.name~=W.."grass" then return stack end
  core.set_node(q,{name=P.."tree_tapper"})
  local m=core.get_meta(q)
  m:set_string("owner",p:get_player_name())
  m:set_int("tx",a.x); m:set_int("ty",a.y); m:set_int("tz",a.z)
  m:set_int("due",L.day()+days)
  status(q)
  if not core.is_creative_enabled(p:get_player_name()) then stack:take_item(1) end
  return stack
 end,
 can_dig=function(pos,p) return allowed(p,pos,5) and core.get_meta(pos):get_string("owner")==p:get_player_name() end,
 on_rightclick=function(pos,node,p,stack)
  local m=core.get_meta(pos)
  if not allowed(p,pos,5) or m:get_string("owner")~=p:get_player_name() then return stack end
  local key,days=source(m)
  if key and L.day()>=m:get_int("due") and p:get_inventory():room_for_item("main",P..key) then
   p:get_inventory():add_item("main",P..key)
   m:set_int("due",L.day()+days)
   L.add_xp(p,"foraging",10)
  end
  status(pos)
  return stack
 end,
})
core.register_abm({label="Tree tapper status",nodenames={"group:lc_tree_tapper"},interval=10,chance=1,catch_up=false,action=status})
core.register_lbm({label="Tree tapper status",name=P.."tapper_load",nodenames={"group:lc_tree_tapper"},run_at_every_load=true,action=status})
core.register_chatcommand("forage",{description="Locate nearby seasonal forage (Tracker profession)",func=function(name)
 local p=core.get_player_by_name(name)
 if not p or not L.has_profession(p,"foraging","tracker") then return false,"Requires Tracker." end
 local best,dist
 candidates(p,function(q)
  local n=core.get_node_or_nil(q)
  local d=vector.distance(p:get_pos(),q)
  if n and n.name==P.."forage_"..F.seasonal[L.season()] and (not dist or d<dist) then best=q; dist=d end
 end)
 if not best then return false,"No nearby forage found." end
 return true,"Nearest forage: "..core.pos_to_string(best).." ("..math.floor(dist).." blocks)."
end})
