local A=lifecraft_mines
local L=lifecraft_life
local M=A.layout
local R=A.rules
local P="lifecraft_life:"
local storage=core.get_mod_storage()
local weapon=P.."rusty_sword"
local last={}
local function png(rows)
    local colors={s={177,190,199,255},b={124,81,49,255},g={222,176,83,255}}
    local data={}
    for _,row in ipairs(rows) do for i=1,#row do
        local c=colors[row:sub(i,i)] or {0,0,0,0}
        data[#data+1]=string.char(c[1],c[2],c[3],c[4])
    end end
    return "[png:"..core.encode_base64(core.encode_png(8,8,table.concat(data)))
end
local function attack(stack,p,pointed)
    if not p or not p:is_player() or not pointed or pointed.type~="object" then return stack end
    local obj=pointed.ref
    local e=obj and obj:get_luaentity()
    local pos=obj and obj:get_pos()
    if not e or not R.enemies[e.kind] or not pos or not p:get_pos() then return stack end
    if M.level_at(p:get_pos())~=e.level or vector.distance(p:get_pos(),pos)>4 then return stack end
    local name=p:get_player_name()
    local now=core.get_us_time()/1000000
    local key=stack:get_name():match("^lifecraft_life:(.+)$")
    local w=R.weapons[key]
    if not w then return stack end
    if last[name] and now-last[name]<w.cooldown then return stack end
    last[name]=now
    local damage=R.damage(w.damage+R.ring_bonus(p:get_meta():get_string("lc_ring"),"damage"),L.has_profession(p,"combat","fighter"),L.has_profession(p,"combat","brute"),
        L.has_profession(p,"combat","scout"),L.has_profession(p,"combat","desperado"),math.random())
    e.health=e.health-damage
    if L.sound_effect then L.sound_effect(p,"metal",0.45,pos) end
    if L.play_tool_action then L.play_tool_action(p,"sword") end
    if e.health<=0 then
        storage:set_int("defeated_"..e.level,L.day())
        local enemy=R.enemies[e.kind]
        L.add_xp(p,"combat",enemy.xp+e.level)
        local inv=p:get_inventory()
        if inv:room_for_item("main",P..enemy.loot) then inv:add_item("main",P..enemy.loot)
        else core.add_item(pos,P..enemy.loot) end
        obj:remove()
    else obj:set_properties({nametag=R.enemies[e.kind].label.." "..e.health.." HP"}) end
    return stack
end
for key,w in pairs(R.weapons) do
core.register_tool(":"..P..key,{description=w.label.." ("..w.damage.." damage)",inventory_image=png({"......ss",".....sss","....sss.","...sss..","g.sss...","bggs....",".bg.....","b......."}),range=4,on_use=attack})
end
core.register_on_joinplayer(function(p)
    local m=p:get_meta()
    local inv=p:get_inventory()
    if m:get_int("lc_granted_sword")==1 then return end
    if inv:contains_item("main",weapon) then m:set_int("lc_granted_sword",1)
    elseif inv:room_for_item("main",weapon) then inv:add_item("main",weapon); m:set_int("lc_granted_sword",1)
    else core.chat_send_player(p:get_player_name(),"Free a slot and rejoin to receive your sword.") end
end)
core.register_on_leaveplayer(function(p) last[p:get_player_name()]=nil end)
local colors={slime={88,164,80},bat={106,76,126},guardian={122,139,151}}
for id,d in pairs(R.enemies) do
local kind=id
local color=colors[kind]
local tex="[png:"..core.encode_base64(core.encode_png(8,8,string.rep(string.char(color[1],color[2],color[3],255),64)))
core.register_entity("lifecraft_mines:"..kind,{
    initial_properties={physical=true,collide_with_objects=false,static_save=false,visual="cube",
        textures={tex,tex,tex,tex,tex,tex},visual_size=kind=="bat" and {x=1.15,y=0.35,z=0.5} or kind=="guardian" and {x=1.15,y=1.4,z=1.15} or {x=0.8,y=0.65,z=0.8},
        collisionbox={-0.4,-0.5,-0.4,0.4,0.15,0.4},pointable=true,stepheight=0.5},
    on_activate=function(self,raw)
        self.level=tonumber(raw)
        if not self.level or self.level<1 or self.level>M.count or (A.active[self.level] and A.active[self.level]:get_pos()) then self.object:remove(); return end
        A.active[self.level]=self.object
        self.kind=kind
        self.health=d.hp+self.level*d.scale
        self.cooldown=0
        self.object:set_acceleration({x=0,y=kind=="bat" and 0 or -9.81,z=0})
        self.object:set_properties({nametag=d.label.." "..self.health.." HP"})
    end,
    on_deactivate=function(self) if self.level and A.active[self.level]==self.object then A.active[self.level]=nil end end,
    on_step=function(self,dt)
        if not self.health then return end
        local pos=self.object:get_pos()
        if not pos then return end
        self.cooldown=math.max(0,self.cooldown-dt)
        local target,best=nil,14
        for _,p in ipairs(core.get_connected_players()) do
            local q=p:get_pos()
            if q and M.level_at(q)==self.level then
                local dist=vector.distance(q,pos)
                if dist<best then target,best=p,dist end
            end
        end
        local vel=self.object:get_velocity()
        if target and best>1.2 then
            local q=target:get_pos()
            local dx,dz=q.x-pos.x,q.z-pos.z
            local len=math.sqrt(dx*dx+dz*dz)
            if len>0.1 then self.object:set_velocity({x=dx/len*d.speed,y=kind=="bat" and math.max(-1,math.min(1,q.y+0.4-pos.y)) or vel.y,z=dz/len*d.speed}) end
        else
            self.object:set_velocity({x=0,y=vel.y,z=0})
            if target and self.cooldown==0 then self.cooldown=1.5; A.hurt(target,d.damage+math.floor(self.level/3)) end
        end
    end,
})
end
local timer=0
core.register_globalstep(function(dt)
    timer=timer+dt
    if timer<2 then return end
    timer=0
    local occupied={}
    for _,p in ipairs(core.get_connected_players()) do
        local level=M.level_at(p:get_pos())
        if level then occupied[level]=true end
    end
    for level,obj in pairs(A.active) do if not occupied[level] then obj:remove(); A.active[level]=nil end end
    for level in pairs(occupied) do
        if storage:get_int("defeated_"..level)~=L.day() and (not A.active[level] or not A.active[level]:get_pos()) then
            local pos=M.enemy(level)
            local n=core.get_node_or_nil(pos)
            if n and n.name=="air" then A.active[level]=nil; core.add_entity(pos,"lifecraft_mines:"..R.enemy(level),tostring(level)) end
        end
    end
end)
