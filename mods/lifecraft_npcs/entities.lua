local N=lifecraft_npcs
local R=N.rules
local L=lifecraft_life
local entity="lifecraft_npcs:villager"
local textures={}
local function palette(v)
    local colors={v.skin,v.shirt,{58,66,78},v.hair,{53,42,33},{35,31,29},{242,236,211},{182,145,88}}
    local data={}
    for y=0,7 do for x=0,63 do
        local c=colors[math.floor(x/8)+1]
        data[#data+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(64,8,table.concat(data)))
end
for id,v in pairs(R.villagers) do textures[id]=palette(v) end
local function near(pos,radius)
    for _,p in ipairs(core.get_connected_players()) do
        local q=p:get_pos()
        if q and vector.distance(pos,q)<=radius then return true end
    end
    return false
end
local function passable(pos)
    local n=core.get_node_or_nil(pos)
    local floor=core.get_node_or_nil({x=pos.x,y=pos.y-1,z=pos.z})
    local head=core.get_node_or_nil({x=pos.x,y=pos.y+1,z=pos.z})
    if not n or not floor or not head then return false end
    local a,b,c=core.registered_nodes[n.name],core.registered_nodes[floor.name],core.registered_nodes[head.name]
    return a and b and c and n.name~="ignore" and floor.name~="ignore" and head.name~="ignore"
        and not a.walkable and b.walkable and not c.walkable
end
local function halt(obj)
    local vel=obj:get_velocity()
    obj:set_velocity({x=0,y=vel and vel.y or 0,z=0})
end
local function same(a,b)
    return a and b and a.x==b.x and a.y==b.y and a.z==b.z
end
core.register_entity(entity,{
    initial_properties={physical=true,collide_with_objects=false,collisionbox={-0.29,-0.5,-0.29,0.29,1.27,0.29},
        selectionbox={-0.42,-0.5,-0.36,0.42,1.27,0.36},visual="mesh",mesh="lc_villager.obj",
        textures={"blank.png"},visual_size={x=1,y=1,z=1},static_save=false,pointable=true,
        stepheight=0.6,automatic_face_movement_dir=0,automatic_face_movement_max_rotation_per_sec=360,
    },
    on_activate=function(self,id)
        local v=R.villagers[id]
        if not v or (N.active[id] and N.active[id]:get_pos()) then self.object:remove(); return end
        self.id=id
        N.active[id]=self.object
        self.object:set_properties({mesh="lc_"..id..".obj",textures={textures[id]},nametag=v.name,nametag_color="#F1E9D4"})
        self.object:set_acceleration({x=0,y=-9.81,z=0})
        self.repath=0
    end,
    on_deactivate=function(self)
        if self.id and N.active[self.id]==self.object then N.active[self.id]=nil end
    end,
    on_rightclick=function(self,p)
        if self.id and p and p:is_player() then N.talk(p,self.id) end
    end,
    on_step=function(self,dt)
        if not self.id then return end
        local pos=self.object:get_pos()
        if not pos then return end
        local target,state=R.destination(self.id,L.minute(),L.day())
        if not same(self.target,target) then
            self.target=target
            self.route=nil
            self.repath=0
            self.object:set_properties({nametag=R.villagers[self.id].name.." | "..state})
        end
        if vector.distance(pos,target)<0.4 then halt(self.object); return end
        self.repath=math.max(0,self.repath-dt)
        if self.repath==0 then
            self.repath=3
            local start=vector.round(pos)
            if passable(start) and passable(target) then
                self.route=core.find_path(start,target,96,1,1,"A*_noprefetch")
                self.index=2
            else self.route=nil end
        end
        local route=self.route
        if not route or not route[self.index] then halt(self.object); return end
        local q=route[self.index]
        local dx,dz=q.x-pos.x,q.z-pos.z
        local distance=math.sqrt(dx*dx+dz*dz)
        if distance<0.25 then
            self.index=self.index+1
            halt(self.object)
            return
        end
        local speed=math.min(2.4,distance/math.max(dt,0.03))
        local vel=self.object:get_velocity()
        self.object:set_velocity({x=dx/distance*speed,y=vel and vel.y or 0,z=dz/distance*speed})
    end,
})
-- The schedule is authoritative, not a persistent object. Unloaded villagers
-- are represented by their current destination and instantiated only nearby.
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<2 then return end
    elapsed=0
    for _,id in ipairs(R.order) do
        local obj=N.active[id]
        local pos=obj and obj:get_pos()
        if pos then
            if not near(pos,56) then obj:remove(); N.active[id]=nil end
        else
            N.active[id]=nil
            local target=R.destination(id,L.minute(),L.day())
            if near(target,40) and passable(target) then core.add_entity(target,entity,id) end
        end
    end
end)
