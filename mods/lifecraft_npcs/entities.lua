local N=lifecraft_npcs
local R=N.rules
local A=N.activities
local L=lifecraft_life
local P=dofile(core.get_modpath("lifecraft_npcs").."/route_rules.lua")
local M=lifecraft_world.layout
local town_floor=M.plot_floor("town")
local town_y=town_floor+1
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local static_open=P.static_grid(M,S,lifecraft_world.visual)
local entity="lifecraft_npcs:villager"
local textures={}
local V=dofile(core.get_modpath("lifecraft_npcs").."/visual_rules.lua")
N.visual_rules=V
local function palette(id,v)
    local colors=V.palette(id,v)
    local data={}
    for y=0,7 do for x=0,127 do
        data[#data+1]=string.char(V.pixel(colors,x,y))
    end end
    return "[png:"..core.encode_base64(core.encode_png(128,8,table.concat(data)))
end
for id,v in pairs(R.villagers) do textures[id]=palette(id,v) end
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
    if not n or not floor or not head or n.name=="ignore" or floor.name=="ignore" or head.name=="ignore" then return nil end
    local a,b,c=core.registered_nodes[n.name],core.registered_nodes[floor.name],core.registered_nodes[head.name]
    return not not (a and b and c and not a.walkable and b.walkable and not c.walkable
        and (not a.liquidtype or a.liquidtype=="none") and (not c.liquidtype or c.liquidtype=="none"))
end
local function planned_open(x,z)
    if not static_open(x,z) then return false end
    local q={x=x,y=town_y,z=z}
    if lifecraft_world.door_can_pass and lifecraft_world.door_can_pass(q) then return true end
    local live=passable(q)
    return live~=false -- plan through unloaded cells; movement requires loaded cells
end
function N.plan_route(start,target)
    return P.path(start,target,planned_open,M.road,town_floor)
end
local function destination(id)
    return R.destination(id,L.minute(),L.day(),L.weather_rules.kind(L.day()))
end
function N.location(id)
    local target,state,place=destination(id)
    local obj=N.active[id]
    local q=obj and obj:get_pos()
    local e=q and obj:get_luaentity()
    if e then return q,e.status or state,place,true end
    return target,state,place,false
end
function N.hold(id,p)
    local obj=N.active[id]
    local q=obj and obj:get_pos()
    if not q or not p:get_pos() or vector.distance(q,p:get_pos())>4 then return end
    local e=obj:get_luaentity()
    if e then
        if N.end_encounter then N.end_encounter(id) end
        e.talkers=e.talkers or {}
        e.talkers[p:get_player_name()]=core.get_us_time()/1000000+25
    end
end
function N.release(id,p)
    local obj=N.active[id]
    local e=obj and obj:get_pos() and obj:get_luaentity()
    if e and e.talkers then e.talkers[p:get_player_name()]=nil end
end
local function talking(self,pos)
    local t=core.get_us_time()/1000000
    local any=false
    for name,expires in pairs(self.talkers or {}) do
        local p=core.get_player_by_name(name)
        local q=p and p:get_pos()
        if expires<=t or not q or vector.distance(pos,q)>4.5 then self.talkers[name]=nil
        else any=true end
    end
    return any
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
        selectionbox={-0.42,-0.5,-0.36,0.42,1.27,0.36},visual="mesh",mesh="lc_mira.b3d",
        textures={"blank.png"},visual_size={x=1,y=1,z=1},static_save=false,pointable=true,
        stepheight=0.6,automatic_face_movement_dir=0,automatic_face_movement_max_rotation_per_sec=360,
    },
    on_activate=function(self,id)
        local v=R.villagers[id]
        if not v or (N.active[id] and N.active[id]:get_pos()) then self.object:remove(); return end
        self.id=id
        N.active[id]=self.object
        self.mesh=A.mesh(id,"idle")
        self.object:set_properties({mesh=self.mesh,textures={textures[id]},nametag=v.name,nametag_color="#F1E9D4"})
        self.object:set_acceleration({x=0,y=-9.81,z=0})
        self.repath=0
        self.stuck=0
        self.talkers={}
        self.animation="idle"
        self.object:set_animation(A.frames.idle,A.speed.idle,0,true)
    end,
    on_deactivate=function(self)
        if self.id and N.active[self.id]==self.object then
            if N.end_encounter then N.end_encounter(self.id) end
            N.active[self.id]=nil
        end
    end,
    on_rightclick=function(self,p)
        if self.id and p and p:is_player() then N.talk(p,self.id) end
    end,
    on_step=function(self,dt)
        if not self.id then return end
        local pos=self.object:get_pos()
        if not pos then return end
        local target,state=destination(self.id)
        local v=R.villagers[self.id]
        local bench,approach,kind=A.seat(self.id,state,target,v.leisure,v.home)
        local furniture_mode=state=="Eating breakfast" and "eat" or "sit"
        if not bench then
            bench,approach,kind=A.sleep(state,target,v.home,S.residences[self.id])
            if bench then furniture_mode="sleep" end
        end
        local function usable()
            if not bench or passable(approach)~=true then return false end
            local n=core.get_node_or_nil(bench)
            local above=core.get_node_or_nil({x=bench.x,y=bench.y+1,z=bench.z})
            if not n or n.name~="lifecraft_world:"..kind or not above or above.name~="air" then return false end
            if furniture_mode=="eat" then
                local table_pos=A.meal_tables[self.id]
                local table_node=table_pos and core.get_node_or_nil(table_pos)
                if not table_node or table_node.name~="lifecraft_world:dining_table" then return false end
            end
            if furniture_mode=="sleep" then
                local foot=core.get_node_or_nil({x=bench.x,y=bench.y,z=bench.z-1})
                local clear=core.get_node_or_nil({x=bench.x,y=bench.y+1,z=bench.z-1})
                return foot and foot.name=="lifecraft_world:"..kind.."_foot" and clear and clear.name=="air"
            end
            return true
        end
        local in_talk=talking(self,pos)
        local partner,other
        if N.encounter_partner then partner,other=N.encounter_partner(self.id) end
        local want_seat=not in_talk and not partner and usable()
        if self.seated and (not want_seat or not same(self.seated,bench) or self.furniture_mode~=furniture_mode) then
            local b=self.seated
            local exit=self.furniture_exit or {x=b.x,y=b.y,z=b.z-1}
            -- Do not restore collisions inside furniture; find a clear exit.
            if not static_open(exit.x,exit.z) or passable(exit)~=true then
                for _,d in ipairs({{1,0},{-1,0},{0,1}}) do
                    local q={x=b.x+d[1],y=b.y,z=b.z+d[2]}
                    if static_open(q.x,q.z) and passable(q)==true then exit=q;break end
                end
            end
            if not static_open(exit.x,exit.z) or passable(exit)~=true then return end
            self.object:set_pos(exit)
            self.object:set_rotation({x=0,y=0,z=0})
            self.object:set_properties({physical=true})
            self.object:set_acceleration({x=0,y=-9.81,z=0})
            self.seated=nil
            self.furniture_mode=nil
            self.furniture_exit=nil
            self.route=nil
            self.repath=0
            self.last_pos=nil
            pos=exit
        end
        if want_seat then target=approach
        elseif state=="Eating breakfast" then state="Staying indoors" end
        if not same(self.target,target) then
            self.target=target
            self.route=nil
            self.repath=0
            self.stuck=0
        end
        local function mark(label,override)
            if self.status~=label then
                self.status=label
                self.object:set_properties({nametag=R.villagers[self.id].name.." | "..label})
            end
            local mode=override or A.animation(label)
            if self.animation~=mode then
                self.animation=mode
                local mesh=A.mesh(self.id,mode)
                if mesh~=self.mesh then
                    self.mesh=mesh
                    self.object:set_properties({mesh=mesh})
                end
                self.object:set_animation(A.frames[mode],A.speed[mode],0.12,true)
            end
        end
        if in_talk then mark("Talking"); halt(self.object); self.last_pos=nil; return end
        if partner and other then
            mark("Chatting with "..R.villagers[partner].name)
            halt(self.object)
            local direction={x=other.x-pos.x,y=0,z=other.z-pos.z}
            if direction.x~=0 or direction.z~=0 then self.object:set_yaw(core.dir_to_yaw(direction)) end
            self.last_pos=nil
            return
        end
        if self.seated then
            mark(state,furniture_mode)
            return
        end
        if want_seat and vector.distance(pos,approach)<0.4 then
            self.object:set_velocity({x=0,y=0,z=0})
            self.object:set_acceleration({x=0,y=0,z=0})
            self.object:set_properties({physical=false})
            if furniture_mode=="sleep" then
                self.object:set_pos(A.sleep_position(bench))
                self.object:set_rotation({x=math.pi/2,y=0,z=0})
            else
                self.object:set_pos(A.seat_position(bench,kind))
                self.object:set_yaw(core.dir_to_yaw({x=0,y=0,z=-1}))
            end
            self.seated=bench
            self.furniture_mode=furniture_mode
            self.furniture_exit=approach
            self.route=nil
            self.last_pos=nil
            mark(state,furniture_mode)
            return
        end
        if vector.distance(pos,target)<0.4 then
            if self.status~=state then
                local fixture=state=="Working" and S.workstations[self.id] or
                    ((state=="At home" or state=="Staying indoors" or state=="Resting indoors") and S.residences[self.id])
                local node=fixture and core.get_node_or_nil(fixture)
                if node and node.name=="lifecraft_world:"..fixture.node then
                    local direction={x=fixture.x-pos.x,y=0,z=fixture.z-pos.z}
                    if direction.x~=0 or direction.z~=0 then self.object:set_yaw(core.dir_to_yaw(direction)) end
                end
            end
            mark(state); halt(self.object); self.route=nil; self.last_pos=nil; self.stuck=0; return
        end
        self.repath=math.max(0,self.repath-dt)
        if self.last_pos and self.route then
            local dx,dz=pos.x-self.last_pos.x,pos.z-self.last_pos.z
            self.stuck=(dx*dx+dz*dz)<0.0025 and self.stuck+dt or 0
            if self.stuck>1.8 then self.route=nil; self.stuck=0; self.repath=0 end
        end
        self.last_pos=vector.new(pos)
        -- Hold a valid route until the destination changes or movement is blocked.
        if not self.route and self.repath==0 then
            self.repath=2
            local start=vector.round(pos)
            if start.y==town_y and passable(start)==true then
                self.route=N.plan_route(start,target)
                self.index=2
            end
        end
        local route=self.route
        if not route then mark("Waiting for route"); halt(self.object); return end
        local q=route[self.index]
        while q and math.sqrt((q.x-pos.x)^2+(q.z-pos.z)^2)<0.22 do
            self.index=self.index+1
            q=route[self.index]
        end
        if not q then self.route=nil; halt(self.object); return end
        if lifecraft_world.open_door_for_npc and vector.distance(pos,q)<=1.6 then
            lifecraft_world.open_door_for_npc(q)
        end
        local clear=passable(q)
        if clear~=true then
            mark(clear==nil and "Waiting for terrain" or "Waiting for route")
            halt(self.object)
            if clear==false then self.route=nil; self.repath=0.5 end
            return
        end
        mark("Walking")
        local dx,dz=q.x-pos.x,q.z-pos.z
        local distance=math.sqrt(dx*dx+dz*dz)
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
            local target=destination(id)
            if near(target,40) and passable(target) then core.add_entity(target,entity,id) end
        end
    end
end)
