local M=lifecraft_animals
local A=M.rules
local prefix="lifecraft_animals:"
function M.feedback(p,kind,slot)
    local obj=M.active[p:get_player_name()..":"..kind..":"..slot]
    local ent=obj and obj:get_luaentity()
    if ent then ent.feeding=4; ent.target=nil end
end
local palettes={
    chicken={{240,230,204},{207,72,45},{224,165,54},{47,41,36}},
    cow={{237,224,206},{94,65,49},{183,126,105},{47,41,36}},
    sheep={{238,232,210},{126,104,83},{219,203,179},{47,41,36}},
    goat={{209,202,183},{129,105,77},{226,217,193},{47,41,36}},
    pig={{227,157,149},{184,107,108},{241,184,178},{47,41,36}},
}
local function texture(kind)
    local data={}
    for y=0,7 do for x=0,31 do
        local c=palettes[kind][math.floor(x/8)+1]
        data[#data+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end
local textures={}
for _,kind in ipairs(A.order) do textures[kind]=texture(kind) end
local function clear(q)
    local n=core.get_node_or_nil(q)
    local floor=core.get_node_or_nil({x=q.x,y=q.y-1,z=q.z})
    return n and floor and n.name=="air" and (floor.name=="lifecraft_world:planks" or floor.name=="lifecraft_world:grass")
end
for _,species in ipairs(A.order) do
    local kind=species
    local cow=kind~="chicken"
    local function size_animal(self,scale)
        if self.scale==scale then return end
        self.scale=scale
        local box=cow and {-0.55,-0.5,-0.4,0.55,0.8,0.4} or {-0.22,-0.5,-0.22,0.22,0.15,0.22}
        local selection=cow and {-0.65,-0.5,-0.5,0.65,0.9,0.5} or {-0.3,-0.5,-0.3,0.3,0.3,0.3}
        for i=1,6 do box[i]=box[i]*scale; selection[i]=selection[i]*scale end
        self.object:set_properties({visual_size={x=scale,y=scale,z=scale},collisionbox=box,selectionbox=selection})
    end
    core.register_entity(prefix..kind,{
        initial_properties={physical=true,collide_with_objects=false,static_save=false,
            collisionbox=cow and {-0.55,-0.5,-0.4,0.55,0.8,0.4} or {-0.22,-0.5,-0.22,0.22,0.15,0.22},
            selectionbox=cow and {-0.65,-0.5,-0.5,0.65,0.9,0.5} or {-0.3,-0.5,-0.3,0.3,0.3,0.3},
            visual="mesh",mesh="lc_"..kind..".obj",textures={textures[kind]},visual_size={x=1,y=1,z=1},pointable=true,
        },
        on_activate=function(self,raw)
            local info=core.deserialize(raw,true)
            if not info or not info.owner or not info.slot then self.object:remove(); return end
            self.owner=info.owner
            self.slot=info.slot
            self.id=info.owner..":"..kind..":"..info.slot
            if M.active[self.id] and M.active[self.id]:get_pos() then self.object:remove(); return end
            M.active[self.id]=self.object
            self.object:set_acceleration({x=0,y=-9.81,z=0})
            self.object:set_properties({nametag=A.species[kind].label.." "..info.slot})
            self.wait=math.random(2,5)
            self.pose="idle"
            self.pose_time=0
            size_animal(self,info.scale or 1)
        end,
        update_growth=size_animal,
        on_deactivate=function(self)
            if self.id and M.active[self.id]==self.object then M.active[self.id]=nil end
        end,
        on_rightclick=function(self,p)
            if p and p:is_player() and p:get_player_name()==self.owner then M.show_animal(p,kind,self.slot) end
        end,
        on_step=function(self,dt)
            if not self.owner then return end
            self.wait=self.wait-dt
            local pos=self.object:get_pos()
            if not pos then return end
            local home=self.home or A.position(kind,self.slot)
            local velocity=self.object:get_velocity()
            self.feeding=math.max(0,(self.feeding or 0)-dt)
            local activity=A.activity(lifecraft_life.minute(),self.feeding)
            if vector.distance(pos,home)>1.7 then
                self.target=nil
                self.object:set_velocity({x=0,y=velocity.y,z=0})
                if clear(home) then self.object:set_pos(home) end
            elseif activity~="roam" then
                self.target=nil
                self.wait=math.max(self.wait,1)
                self.object:set_velocity({x=0,y=velocity.y,z=0})
            else
                if self.target and vector.distance({x=pos.x,y=home.y,z=pos.z},self.target)<0.16 then
                    self.target=nil
                    self.wait=math.random(2,5)
                end
                if not self.target and self.wait<=0 then
                    self.wait=math.random(2,5)
                    local angle=math.random()*math.pi*2
                    local target={x=home.x+math.cos(angle),y=home.y,z=home.z+math.sin(angle)}
                    if clear(vector.round(target)) then self.target=target end
                end
                local vx,vz=0,0
                if self.target then
                    local dx,dz=self.target.x-pos.x,self.target.z-pos.z
                    local length=math.sqrt(dx*dx+dz*dz)
                    local speed=(kind=="chicken" and 0.95 or 0.65)*(0.75+0.25*(self.scale or 1))
                    if length>0.01 then
                        vx,vz=dx/length*speed,dz/length*speed
                        self.object:set_yaw(core.dir_to_yaw({x=vx,y=0,z=vz})+math.pi)
                        local ahead=vector.round({x=pos.x+vx*0.4,y=home.y,z=pos.z+vz*0.4})
                        if not clear(ahead) then self.target=nil; vx,vz=0,0 end
                    end
                end
                self.object:set_velocity({x=vx,y=velocity.y,z=vz})
                if self.target and self.wait<=-3 then self.target=nil; self.wait=math.random(2,5) end
            end
            local moving=self.target~=nil
            self.pose_time=self.pose_time+dt
            local pose=self.pose
            if activity=="rest" then pose="rest"; self.pose_time=0
            elseif activity=="eat" then
                if self.pose_time>=0.45 or (pose~="eat_a" and pose~="eat_b") then
                    pose=pose=="eat_a" and "eat_b" or "eat_a"; self.pose_time=0
                end
            elseif not moving then pose="idle"; self.pose_time=0
            elseif self.pose_time>=0.22 or (pose~="walk_a" and pose~="walk_b") then
                pose=pose=="walk_a" and "walk_b" or "walk_a"
                self.pose_time=0
            end
            if pose~=self.pose then
                self.pose=pose
                self.object:set_properties({mesh="lc_"..kind..(pose=="idle" and "" or "_"..pose)..".obj"})
            end
        end,
    })
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<2 then return end
    elapsed=0
    local wanted={}
    for _,p in ipairs(core.get_connected_players()) do
        local pos=p:get_pos()
        if pos and vector.distance(pos,{x=-132,y=9,z=62})<50 then
            for _,a in ipairs(M.load(p)) do
                local q=A.position(a.kind,a.slot)
                if a.grazed==lifecraft_life.day() and a.pasture_pos and lifecraft_life.minute()<1080 and clear(a.pasture_pos) then q=a.pasture_pos end
                local id=p:get_player_name()..":"..a.kind..":"..a.slot
                wanted[id]=true
                if (not M.active[id] or not M.active[id]:get_pos()) and clear(q) then
                    M.active[id]=nil
                    core.add_entity(q,prefix..a.kind,core.serialize({owner=p:get_player_name(),slot=a.slot,scale=A.visual_scale(a,lifecraft_life.day())}))
                end
                local obj=M.active[id]
                local ent=obj and obj:get_luaentity()
                if ent then
                    ent.home=q
                    ent:update_growth(A.visual_scale(a,lifecraft_life.day()))
                end
            end
        end
    end
    for id,obj in pairs(M.active) do
        if not wanted[id] then obj:remove(); M.active[id]=nil end
    end
end)
