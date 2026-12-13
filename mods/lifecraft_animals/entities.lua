local M=lifecraft_animals
local A=M.rules
local prefix="lifecraft_animals:"
function M.feedback(p,kind,slot)
    local obj=M.active[p:get_player_name()..":"..kind..":"..slot]
    local ent=obj and obj:get_luaentity()
    if ent then ent.feeding=4; ent.target=nil; ent.path=nil; ent.feeder=nil end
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
    local head=core.get_node_or_nil({x=q.x,y=q.y+1,z=q.z})
    return n and floor and head and head.name=="air" and (n.name=="air" or n.name=="lifecraft_life:pasture_grass" or n.name=="lifecraft_life:pasture_gate_open") and (floor.name=="lifecraft_world:planks" or floor.name=="lifecraft_world:grass")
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
            visual="mesh",mesh="lc_"..kind..".b3d",textures={textures[kind]},visual_size={x=1,y=1,z=1},pointable=true,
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
            self.pose=nil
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
            self.drinking=math.max(0,(self.drinking or 0)-dt)
            local activity=A.activity(lifecraft_life.minute(),math.max(self.feeding,self.drinking))
            local shelter=A.position(kind,self.slot)
            local function allowed(q)
                if q.y~=9 or not clear(q) then return false end
                if kind=="chicken" then return q.x>=-145 and q.x<=-133 and q.z>=53 and q.z<=78 end
                return q.x>=-128 and q.x<=-110 and q.z>=59 and q.z<=85
            end
            local cell={x=math.floor(pos.x+0.5),y=9,z=math.floor(pos.z+0.5)}
            if not self.zone_home or vector.distance(self.zone_home,home)>0.1 then
                self.zone_home=vector.new(home)
                self.destination=nil; self.path=nil; self.target=nil; self.feeder=nil; self.wait=0
            end
            local returning=vector.distance(cell,home)>2 and
                (not A.pasture(cell,kind) or not A.pasture(home,kind))
            if self.feeder and not (self.water_goal and self.thirsty or not self.water_goal and self.hungry) then self.feeder=nil; self.path=nil; self.target=nil end
            if self.feeder and vector.distance(pos,self.feeder)<=1.6 then
                local player=core.get_player_by_name(self.owner)
                if player then
                    if self.water_goal then
                        if M.consume_water(player,kind,self.slot,self.feeder) then self.thirsty=false; activity="eat" end
                    elseif M.consume_feeder(player,kind,self.slot,self.feeder) then
                        self.hungry=false; activity="eat"
                    end
                end
                self.feeder=nil; self.path=nil; self.target=nil; self.wait=2
            end
            local vx,vz=0,0
            if activity=="eat" then
                self.path=nil; self.target=nil; self.destination=nil
            elseif activity=="roam" or returning then
                if not self.path and self.wait<=0 then
                    local goal=home
                    if not returning and A.pasture(home,kind) then
                        local q={x=cell.x+math.random(-4,4),y=9,z=cell.z+math.random(-4,4)}
                        if A.pasture(q,kind) and allowed(q) then goal=q end
                    elseif not returning then
                        local q={x=shelter.x+math.random(-1,1),y=9,z=shelter.z+math.random(-1,1)}
                        if allowed(q) then goal=q end
                    end
                    if (self.hungry or self.thirsty) and activity=="roam" and not returning then
                        self.water_goal=false
                        if self.hungry then self.feeder,self.path=M.find_feeder(self.owner,cell,allowed,false) end
                        if not self.path and self.thirsty then
                            self.water_goal=true
                            self.feeder,self.path=M.find_feeder(self.owner,cell,allowed,true)
                        end
                    end
                    if not self.path then self.path=A.route(cell,goal,allowed,512) end
                    self.destination=goal
                    self.wait=math.random(2,5)
                end
                if self.path then
                    local target=self.path[1]
                    if target and math.sqrt((target.x-pos.x)^2+(target.z-pos.z)^2)<0.13 then
                        table.remove(self.path,1); target=self.path[1]
                    end
                    if target and allowed(target) then
                        local dx,dz=target.x-pos.x,target.z-pos.z
                        local length=math.sqrt(dx*dx+dz*dz)
                        local speed=(kind=="chicken" and 0.95 or 0.65)*(0.75+0.25*(self.scale or 1))
                        if length>0.01 then
                            speed=math.min(speed,length/math.max(dt,0.01))
                            vx,vz=dx/length*speed,dz/length*speed
                            self.object:set_yaw(core.dir_to_yaw({x=vx,y=0,z=vz})+math.pi)
                        end
                        self.target=target
                    else
                        self.path=nil; self.target=nil; self.destination=nil; self.feeder=nil
                        self.wait=math.random(2,5)
                    end
                end
            else
                self.path=nil; self.target=nil; self.destination=nil
            end
            self.object:set_velocity({x=vx,y=velocity.y,z=vz})
            if vx~=0 or vz~=0 then activity="roam" end
            local pose=activity=="roam" and (self.target and "walk" or "idle") or activity
            if pose~=self.pose then
                self.pose=pose
                local ranges={idle={x=1,y=20},walk={x=21,y=40},eat={x=41,y=60},rest={x=61,y=80}}
                local speed=pose=="walk" and 24 or pose=="eat" and 18 or 10
                self.object:set_animation(ranges[pose],speed,0,true)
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
                    ent.hungry=A.can_auto_feed(a,lifecraft_life.day(),lifecraft_life.minute())
                    ent.thirsty=A.can_drink(a,lifecraft_life.day(),lifecraft_life.minute())
                    ent:update_growth(A.visual_scale(a,lifecraft_life.day()))
                end
            end
        end
    end
    for id,obj in pairs(M.active) do
        if not wanted[id] then obj:remove(); M.active[id]=nil end
    end
end)
