-- Short-lived seat and bird entities; only the daily rest ledger is saved.
local L=lifecraft_life
local G=dofile(core.get_modpath("lifecraft_life").."/garden_activity_rules.lua")
local P="lifecraft_life:"
local seat_name,bird_name=P.."garden_seat",P.."garden_bird"
local bench,bath=P.."garden_bench",P.."garden_birdbath"
local chair=P.."wooden_chair"
local function seat_access(pos,p,node)
    return node==bench and L.can_dig_building(pos,p)
        or node==chair and L.owns_furniture and L.owns_furniture(pos,p) or false
end
local function seat_node(pos)
    local n=core.get_node_or_nil(pos)
    return n and (n.name==bench or n.name==chair) and n or nil
end
local seats,birds={},{}
L.garden_activity={rules=G,seats=seats,birds=birds}
local function key(pos) return core.pos_to_string(vector.round(pos)) end
local function exact(pos,name)
    local node=core.get_node_or_nil(pos)
    return node and node.name==name and node or nil
end
local function air(pos)
    local n=core.get_node_or_nil(pos)
    return n and n.name=="air"
end
local function say(p,msg)
    if L.notify then L.notify(p,"garden_rest",msg) end
    if core.get_player_by_name(p:get_player_name())==p then core.chat_send_player(p:get_player_name(),msg) end
end
function L.garden_recovery(p,day)
    local meta=p:get_meta()
    local used=G.used(meta:get_int("lc_bench_energy"),meta:get_int("lc_bench_day"),day)
    local amount=G.recovery(used,L.energy(p),L.rules.max_energy)
    if amount<=0 then return 0,G.daily_limit-used end
    local gained=L.restore_energy(p,amount)
    meta:set_int("lc_bench_day",day)
    meta:set_int("lc_bench_energy",used+gained)
    return gained,G.daily_limit-used-gained
end
local function exit_cell(pos,dir,name)
    for _,o in ipairs(G.exit_offsets(dir)) do
        local q={x=pos.x+o[1],y=pos.y,z=pos.z+o[2]}
        local floor={x=q.x,y=q.y-1,z=q.z}
        local n=core.get_node_or_nil(floor)
        local base=n and L.building_rules.decode(n.name:match("^lifecraft_life:(.+)$"))
        if n and (n.name=="lifecraft_world:grass" or n.name=="lifecraft_world:planks" or base=="build_floor")
            and air(q) and air({x=q.x,y=q.y+1,z=q.z})
            and not core.is_protected(q,name) and not core.is_protected(floor,name) then
            local free=true
            for _,obj in ipairs(core.get_objects_inside_radius(q,.65)) do
                local ent=obj:get_luaentity()
                if (obj:is_player() and obj:get_player_name()~=name) or
                    (ent and obj:get_properties().physical) then free=false; break end
            end
            if free then return {x=q.x,y=q.y-.45,z=q.z} end
        end
    end
end
function L.garden_bench_busy(pos)
    local obj=seats[key(pos)]
    return obj and obj:get_pos()~=nil or false
end
local function finish_seat(self,p,forced)
    if p and p:get_attach()==self.object then
        local dest=exit_cell(self.pos,self.dir,self.owner)
        if not dest and not forced then
            if not self.warned then say(p,"The seat exit is blocked."); self.warned=true end
            return false
        end
        p:set_detach()
        p:set_pos(dest or lifecraft_world.layout.spawn)
    end
    if seats[self.key]==self.object then seats[self.key]=nil end
    self.object:remove()
    return true
end
core.register_entity(seat_name,{
    initial_properties={physical=false,collide_with_objects=false,pointable=false,static_save=false,
        visual="sprite",is_visible=false},
    on_activate=function(self,raw)
        local data=core.deserialize(raw,true)
        if type(data)~="table" or type(data.owner)~="string" or type(data.pos)~="table" then self.object:remove(); return end
        local n=seat_node(data.pos)
        local p=core.get_player_by_name(data.owner)
        if not n or not p or p:get_attach() or not seat_access(data.pos,p,n.name)
            or L.garden_bench_busy(data.pos) then self.object:remove(); return end
        self.owner=data.owner; self.pos=data.pos; self.key=key(data.pos); self.seat_node=n.name
        self.dir=core.facedir_to_dir(n.param2)
        self.elapsed=0; self.age=0
        seats[self.key]=self.object
        self.object:set_yaw(core.dir_to_yaw(self.dir))
        self.object:set_armor_groups({immortal=1})
    end,
    on_step=function(self,dt)
        if not self.owner then return end
        local p=core.get_player_by_name(self.owner)
        if not p or p:get_attach()~=self.object then finish_seat(self,p,true); return end
        if not exact(self.pos,self.seat_node) or core.get_meta(self.pos):get_string("owner")~=self.owner then
            finish_seat(self,p,true); return
        end
        self.age=self.age+dt
        if self.age>.4 and G.stand_control(p:get_player_control()) then finish_seat(self,p,false); return end
        self.elapsed=self.elapsed+dt
        if self.elapsed>=G.rest_interval then
            -- Do not grant a large recovery burst after a server stall.
            self.elapsed=self.elapsed%G.rest_interval
            local gained,left=L.garden_recovery(p,L.day())
            if gained>0 and L.notify then L.notify(p,"garden_recovery","Rested",gained) end
            if left==0 and not self.limit_notice then
                self.limit_notice=true; say(p,"Daily seating recovery complete. You can still sit.")
            end
        end
    end,
    on_deactivate=function(self)
        if not self.owner then return end
        local p=core.get_player_by_name(self.owner)
        if p and p:get_attach()==self.object then
            p:set_detach()
            p:set_pos(exit_cell(self.pos,self.dir,self.owner) or lifecraft_world.layout.spawn)
        end
        if seats[self.key]==self.object then seats[self.key]=nil end
    end,
})
local function use_seat(p,pos,expected)
    if not p or not p:is_player() or not p:get_pos() or vector.distance(p:get_pos(),pos)>3.5 then return false end
    local node=seat_node(pos)
    if not node or node.name~=expected or not seat_access(pos,p,node.name) then return false end
    local attached=p:get_attach()
    if attached then
        local e=attached:get_luaentity()
        if e and e.name==seat_name and e.key==key(pos) then return finish_seat(e,p,false) end
        return false
    end
    if L.garden_bench_busy(pos) then return false end
    if not exit_cell(pos,core.facedir_to_dir(node.param2),p:get_player_name()) then say(p,"Leave space beside the seat."); return false end
    if not air({x=pos.x,y=pos.y+1,z=pos.z}) then say(p,"There is not enough headroom."); return false end
    local obj=core.add_entity(pos,seat_name,core.serialize({owner=p:get_player_name(),pos=pos}))
    if not obj or not obj:get_pos() or seats[key(pos)]~=obj then return false end
    -- player_visual selects the dedicated articulated sitting pose.
    p:set_attach(obj,"",{x=0,y=expected==chair and -7.1 or -8.2,z=-1.0},{x=0,y=0,z=0})
    say(p,"Resting. Move, jump or sneak to stand. Up to 30 energy per day across all seats.")
    return true
end
function L.use_garden_bench(p,pos) return use_seat(p,pos,bench) end
function L.use_furniture_chair(p,pos) return use_seat(p,pos,chair) end
local function leave_seat(p)
    local obj=p:get_attach()
    local e=obj and obj:get_luaentity()
    if e and e.name==seat_name then finish_seat(e,p,true) end
end
core.register_on_leaveplayer(leave_seat)
core.register_on_respawnplayer(leave_seat)
-- Birds use a folded-wing perch mesh and an open-wing departure mesh.
local function bird_texture()
    local c={{151,111,76},{215,183,132},{94,74,63},{224,176,69},{31,30,30},{240,226,196}}
    local data={}
    for y=0,7 do for x=0,47 do
        local v=c[math.floor(x/8)+1]
        data[#data+1]=string.char(v[1],v[2],v[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(48,8,table.concat(data)))
end
local tex=bird_texture()
local function count_birds()
    local count=0
    for k,obj in pairs(birds) do
        if obj:get_pos() then count=count+1 else birds[k]=nil end
    end
    return count
end
local function close_player(pos,maxdist)
    local best,distance
    for _,p in ipairs(core.get_connected_players()) do
        local q=p:get_pos()
        local d=q and vector.distance(q,pos)
        if d and d<=maxdist and (not distance or d<distance) then best,distance=p,d end
    end
    return best,distance
end
local function bath_clear(pos)
    if not exact(pos,bath) or core.get_meta(pos):get_string("owner")=="" then return false end
    for dy=1,3 do if not air({x=pos.x,y=pos.y+dy,z=pos.z}) then return false end end
    return true
end
function L.garden_bird_spawn(pos,minute,weather)
    if not G.birds_available(minute,weather) or not bath_clear(pos)
        or (birds[key(pos)] and birds[key(pos)]:get_pos()) or count_birds()>=G.bird_limit then return nil end
    return core.add_entity({x=pos.x,y=pos.y+.28,z=pos.z},bird_name,core.serialize(pos))
end
core.register_entity(bird_name,{
    initial_properties={physical=false,collide_with_objects=false,pointable=false,static_save=false,
        visual="mesh",mesh="lc_garden_bird_perch.obj",textures={tex},visual_size={x=1,y=1,z=1}},
    on_activate=function(self,raw)
        local pos=core.deserialize(raw,true)
        if type(pos)~="table" or not bath_clear(pos) then self.object:remove(); return end
        self.pos=pos; self.key=key(pos)
        if (birds[self.key] and birds[self.key]:get_pos()) or count_birds()>=G.bird_limit then self.object:remove(); return end
        birds[self.key]=self.object
        self.remaining=math.random(10,16)
        self.phase="perch"; self.call=2; self.turn=1
        self.object:set_yaw(math.random()*math.pi*2)
        self.object:set_armor_groups({immortal=1})
    end,
    on_step=function(self,dt)
        if not self.pos then return end
        local q=self.object:get_pos()
        if not q or not bath_clear(self.pos) then self.object:remove(); return end
        local p,distance=close_player(q,32)
        if not p then self.object:remove(); return end
        if self.phase=="perch" then
            self.remaining=self.remaining-dt
            self.call=self.call-dt
            self.turn=self.turn-dt
            if self.turn<=0 then self.object:set_yaw(math.random()*math.pi*2); self.turn=math.random(2,4) end
            if self.call<=0 then
                if L.sound_ambience then
                    for _,listener in ipairs(core.get_connected_players()) do
                        local lp=listener:get_pos()
                        if lp and vector.distance(lp,q)<=12 then L.sound_ambience(listener,"bird",.19,q) end
                    end
                end
                self.call=math.random(5,9)
            end
            if self.remaining<=0 or distance<2.3 or not G.birds_available(L.minute(),L.weather_rules.kind(L.day())) then
                self.phase="depart"; self.flight=0
                self.object:set_properties({mesh="lc_garden_bird_fly.obj"})
            end
        else
            self.flight=self.flight+dt
            if self.flight>=1.3 then self.object:remove(); return end
            local height=.28+self.flight*1.9
            local nextpos={x=self.pos.x,y=self.pos.y+height,z=self.pos.z}
            if height>.55 and not air(vector.round(nextpos)) then self.object:remove(); return end
            self.object:set_pos(nextpos)
        end
    end,
    on_deactivate=function(self)
        if self.key and birds[self.key]==self.object then birds[self.key]=nil end
    end,
})
core.register_abm({label="Garden bird visits",nodenames={bath},interval=12,chance=3,catch_up=false,
    action=function(pos)
        local p,d=close_player(pos,24)
        if p and d>=4 then L.garden_bird_spawn(pos,L.minute(),L.weather_rules.kind(L.day())) end
    end})
