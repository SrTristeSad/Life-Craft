local L=lifecraft_life
local C=dofile(core.get_modpath("lifecraft_life").."/cooking_rules.lua")
local P="lifecraft_life:"
local W="lifecraft_world:"
local kitchen={x=-116,y=9,z=50}
local counter={x=110,y=9,z=50}
local function near(p,q)
 return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),q)<=5
end
local function valid(p,mode)
 local q=mode=="kitchen" and kitchen or counter
 local node=core.get_node_or_nil(q)
 if not near(p,q) or not node then return false end
 if mode=="kitchen" then
  return node.name==P.."stove" and L.building_owned("house_upgrade") and not core.is_protected(q,p:get_player_name())
 end
 return node.name==W.."restaurant_counter"
end
local function sprite(color)
 local data={}
 for y=0,7 do for x=0,7 do
  local c
  if (x-3.5)^2+(y-3.5)^2<8 then c=color
  elseif (x-3.5)^2+(y-3.5)^2<15 then c={221,225,216} end
  c=c or {0,0,0,0}
  data[#data+1]=string.char(c[1],c[2],c[3],c[4] or 255)
 end end
 return "[png:"..core.encode_base64(core.encode_png(8,8,table.concat(data)))
end
local function eat(key,stack,p)
 if not p or not p:is_player() then return stack end
 local r=C.recipes[key]
 local energy=L.restore_energy(p,r.energy)
 local hp=lifecraft_mines and lifecraft_mines.heal and lifecraft_mines.heal(p,r.health) or 0
 if energy>0 or hp>0 then
  stack:take_item(1)
  core.chat_send_player(p:get_player_name(),"Restored "..energy.." energy and "..hp.." mine health.")
 end
 return stack
end
for _,id in ipairs(C.order) do
 local key=id
 local r=C.recipes[key]
 core.register_craftitem(P..key,{description=r.label.." (+"..r.energy.." energy, +"..r.health.." health)",inventory_image=sprite(r.color),
  on_use=function(stack,p) return eat(key,stack,p) end})
end
local function tile(r,g,b)
 return "[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(r,g,b,255),64)))
end
local function furniture_palette()
    local colors={{172,123,75},{112,76,47},{172,83,72},{226,218,192},{216,174,76},{126,132,135},{78,88,92},{43,49,51}}
    local data={}
    for y=1,8 do for _,color in ipairs(colors) do for x=1,4 do data[#data+1]=string.char(color[1],color[2],color[3],255) end end end
    return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end
core.register_node(P.."stove",{
 description="Kitchen stove",drawtype="mesh",mesh="lc_furniture_stove.obj",visual_scale=0.1,tiles={furniture_palette()},
 collision_box={type="fixed",fixed={{-0.48,-0.5,-0.45,0.48,0.35,0.45},{-0.46,0.35,0.32,0.46,0.48,0.45}}},
 selection_box={type="fixed",fixed={-0.48,-0.5,-0.48,0.48,0.48,0.48}},
 paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
 on_rightclick=function(pos,node,p,stack) L.show_kitchen(p); return stack end,
})
-- Install only on the existing extension floor, without replacing possessions.
local function install()
 if not L.building_owned("house_upgrade") then return end
 local floor=core.get_node_or_nil({x=kitchen.x,y=kitchen.y-1,z=kitchen.z})
 local q=core.get_node_or_nil(kitchen)
 if floor and floor.name==W.."planks" and q and q.name=="air" then core.set_node(kitchen,{name=P.."stove"}) end
end
local tick=0
core.register_globalstep(function(dt)
 tick=tick+dt
 if tick<3 then return end
 tick=0
 for _,p in ipairs(core.get_connected_players()) do
  if near(p,kitchen) then install(); break end
 end
end)
local function inventory_counts(inv)
 local counts={}
 for _,s in ipairs(inv:get_list("main") or {}) do
  local key=s:get_name():match("^lifecraft_life:(.+)$")
  if key then counts[key]=(counts[key] or 0)+s:get_count() end
 end
 return counts
end
local function cook(p,key)
 local r=C.recipes[key]
 if not C.unlocked(key,L.skill_level(p,"farming")) then return "Recipe locked." end
 local inv=p:get_inventory()
 if not C.has_materials(key,inventory_counts(inv),L.rules.crops) then return "Missing ingredients." end
 local list={}
 for i,s in ipairs(inv:get_list("main") or {}) do list[i]=ItemStack(s) end
 for item,need in pairs(r.ingredients) do
  for _,source in ipairs(C.sources(item,L.rules.crops)) do
   for _,s in ipairs(list) do
    if s:get_name()==P..source and need>0 then
     local take=math.min(need,s:get_count()); s:take_item(take); need=need-take
    end
   end
  end
  if need>0 then return "Missing ingredients." end
 end
 local result=ItemStack(P..key)
 for _,s in ipairs(list) do
  if s:get_name()==result:get_name() or s:is_empty() then result=s:add_item(result) end
  if result:is_empty() then break end
 end
 if not result:is_empty() then return "Inventory full." end
 inv:set_list("main",list)
 return "Prepared "..r.label.."."
end
local function buy(p,key)
 if not C.open(L.minute()) then return "Restaurant closed." end
 local r=C.recipes[key]
 local inv=p:get_inventory()
 if not inv:room_for_item("main",P..key) then return "Inventory full." end
 if not L.pay_gold(p,r.price) then return "Not enough gold." end
 inv:add_item("main",P..key)
 return "Purchased "..r.label.."."
end
local sessions={}
local function show(p,mode,msg,page)
 if not valid(p,mode) then return end
 local inv=p:get_inventory()
 local pages=math.ceil(#C.order/5)
 page=math.max(1,math.min(pages,page or 1))
 sessions[p:get_player_name()]={mode=mode,page=page}
 local counts=inventory_counts(inv)
 local f={"formspec_version[4]size[12,8.8]label[0.5,0.4;"..(mode=="kitchen" and "Kitchen" or "Rowan - Restaurant").."]"}
 if mode=="restaurant" then
  f[#f+1]="label[0.5,0.9;Open 11:00 - 21:00 | Gold: "..L.gold(p).."]"
 else f[#f+1]="label[0.5,0.9;Recipes unlock with farming level.]" end
 for i=(page-1)*5+1,math.min(page*5,#C.order) do
  local key=C.order[i]
  local r=C.recipes[key]
  local y=1.35+((i-1)%5)*1.2
  f[#f+1]="item_image[0.5,"..y..";0.85,0.85;"..P..key.."]"
  f[#f+1]="label[1.5,"..(y+0.15)..";"..r.label.." | +"..r.energy.." energy | +"..r.health.." health]"
  local info={}
  if mode=="kitchen" then
   for ingredient,need in pairs(r.ingredients) do
    local total=0
    for _,source in ipairs(C.sources(ingredient,L.rules.crops)) do total=total+(counts[source] or 0) end
    info[#info+1]=ingredient.." "..total.."/"..need
   end
   table.sort(info)
   f[#f+1]="label[1.5,"..(y+0.55)..";"..core.formspec_escape(table.concat(info," | ")).."]"
   if C.unlocked(key,L.skill_level(p,"farming")) then f[#f+1]="button[8.6,"..y..";2.8,0.75;make_"..key..";Cook]"
   else f[#f+1]="label[8.6,"..(y+0.3)..";Farming Lv "..r.level.."]" end
  else
   f[#f+1]="label[1.5,"..(y+0.55)..";"..r.price.."g]"
   if C.open(L.minute()) then f[#f+1]="button[8.6,"..y..";2.8,0.75;make_"..key..";Buy]" end
  end
 end
 if msg then f[#f+1]="label[0.5,7.6;"..core.formspec_escape(msg).."]" end
 f[#f+1]="button[0.5,8.05;3.2,0.65;next;Recipes "..page.."/"..pages.."]"
 f[#f+1]="button_exit[8.6,8.05;2.8,0.65;close;Close]"
 core.show_formspec(p:get_player_name(),P.."cooking:"..mode,table.concat(f))
end
function L.show_kitchen(p) show(p,"kitchen") end
function L.show_restaurant(p) show(p,"restaurant") end
core.register_on_player_receive_fields(function(p,form,fields)
 local mode=form:match("^lifecraft_life:cooking:([a-z]+)$")
 if mode~="kitchen" and mode~="restaurant" then return end
 local name=p:get_player_name()
 local session=sessions[name]
 if fields.quit or not valid(p,mode) then sessions[name]=nil; return true end
 if not session or session.mode~=mode then return true end
 if fields.next then show(p,mode,nil,session.page%math.ceil(#C.order/5)+1); return true end
 for j=(session.page-1)*5+1,math.min(session.page*5,#C.order) do
  local key=C.order[j]
  if fields["make_"..key] then
   local msg=mode=="kitchen" and cook(p,key) or buy(p,key)
   show(p,mode,msg,session.page); return true
  end
 end
 return true
end)

core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
