local L=lifecraft_life
local W=dofile(core.get_modpath("lifecraft_life").."/wildlife_rules.lua")
local M=lifecraft_world.layout
local D=dofile(core.get_modpath("lifecraft_world").."/resources.lua")
local prefix="lifecraft_life:wild_"
local sites=W.sites(M,D,lifecraft_world.exploration_sites)
local by_id={}
local active={}
for _,s in ipairs(sites) do by_id[s.id]=s end
L.wildlife={rules=W,sites=sites,active=active}
local function load(p)
    local raw=p:get_meta():get_string("lc_wildlife")
    return W.normalize(raw~="" and core.deserialize(raw,true) or nil)
end
function L.record_wildlife(p,kind,day,zone)
    local s=load(p)
    if not W.record(s,kind,day,zone) then return false end
    p:get_meta():set_string("lc_wildlife",core.serialize(s))
    core.chat_send_player(p:get_player_name(),"Wildlife journal: "..W.species[kind].label.." observed.")
    return true
end
local function texture(palette)
    local pixels={}
    for y=0,7 do for x=0,47 do
        local c=palette[math.floor(x/8)+1]
        pixels[#pixels+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(48,8,table.concat(pixels)))
end
local function clear(kind,q)
    if not W.habitat(kind,M.zone(q.x,q.z)) or q.y~=M.height(q.x,q.z)+1 then return false end
    local floor={x=q.x,y=q.y-1,z=q.z}
    local head={x=q.x,y=q.y+1,z=q.z}
    local a,b,c=core.get_node_or_nil(q),core.get_node_or_nil(floor),core.get_node_or_nil(head)
    if not a or not b or not c or c.name~="air" then return false end
    if b.name~="lifecraft_world:grass" and core.get_item_group(b.name,"lc_slope_grass")==0 then return false end
    if a.name~="air" and core.get_item_group(a.name,"lc_wild_vegetation")==0 then return false end
    return not core.is_protected(q,"") and not core.is_protected(floor,"")
end
L.wildlife.clear=clear
local function nearest(pos,players)
    local closest,distance=nil,math.huge
    for _,p in ipairs(players) do
        local q=p:get_pos()
        if q then
            local d=vector.distance(pos,q)
            if d<distance then closest,distance=p,d end
        end
    end
    return closest,distance
end
local function animation(self,mode)
    if self.animation~=mode then
        self.animation=mode
        self.object:set_animation(W.frames[mode],W.fps[mode],.12,true)
    end
end
local function stop(self)
    local v=self.object:get_velocity()
    self.object:set_velocity({x=0,y=v and v.y or 0,z=0})
    animation(self,"idle")
end
local function face(self,dx,dz)
    if dx~=0 or dz~=0 then self.object:set_yaw(core.dir_to_yaw({x=dx,y=0,z=dz})+math.pi) end
end
for _,id in ipairs(W.order) do
    local kind=id
    local d=W.species[kind]
    core.register_entity(prefix..kind,{
        initial_properties={physical=true,collide_with_objects=false,static_save=false,hp_max=20,
            visual="mesh",mesh="lc_"..kind..".b3d",textures={texture(d.palette)},visual_size={x=1,y=1,z=1},
            collisionbox={-d.scale[1],-.5,-d.scale[3],d.scale[1],d.height,d.scale[3]},
            selectionbox={-d.scale[1]-.1,-.5,-d.scale[3]-.1,d.scale[1]+.1,d.height+.12,d.scale[3]+.1},
            stepheight=1.05,pointable=true},
        on_activate=function(self,raw)
            local s=by_id[raw]
            if not s or s.kind~=kind or (active[raw] and active[raw]:get_pos()) then self.object:remove(); return end
            self.site=s
            self.kind=kind
            self.wait=math.random(1,3)
            self.decision=0
            self.flee_until=0
            active[raw]=self.object
            self.object:set_acceleration({x=0,y=-9.81,z=0})
            animation(self,"idle")
        end,
        on_deactivate=function(self)
            if self.site and active[self.site.id]==self.object then active[self.site.id]=nil end
        end,
        on_punch=function(self,p)
            -- Wildlife is observational in this version; punching only startles it.
            self.threat=p and p:get_pos() or nil
            self.flee_until=core.get_us_time()/1000000+4
            self.target=nil; self.decision=0; self.wait=0
            return true
        end,
        on_step=function(self,dt)
            if not self.site then return end
            local pos=self.object:get_pos()
            if not pos then return end
            local x,z=math.floor(pos.x+.5),math.floor(pos.z+.5)
            local ground={x=x,y=M.height(x,z)+1,z=z}
            if not W.habitat(kind,M.zone(x,z)) or not W.within(self.site.pos,ground)
                or pos.y<ground.y-2 then self.object:remove(); return end
            self.decision=self.decision-dt
            self.wait=math.max(0,self.wait-dt)
            if self.decision<=0 then
                self.decision=.22
                local p,distance=nearest(pos,core.get_connected_players())
                local sneaking=p and p:get_player_control().sneak
                local mode=W.behavior(kind,distance,sneaking,self.mode)
                local threat=p and p:get_pos()
                if self.flee_until>core.get_us_time()/1000000 and self.threat then mode="flee"; threat=self.threat end
                if mode~=self.mode then self.target=nil; self.wait=0; self.mode=mode end
                if mode=="watch" then
                    self.target=nil
                    if threat then face(self,threat.x-pos.x,threat.z-pos.z) end
                elseif not self.target and self.wait==0 then
                    local passable=function(q) return clear(kind,q) end
                    self.target=W.next_cell(M,kind,self.site.pos,ground,mode=="flee" and threat or nil,
                        passable,math.random(1,4))
                    if not self.target and mode=="flee" then
                        self.target=W.escape_cell(M,kind,self.site.pos,ground,threat,passable)
                    end
                    self.travel_time=0
                    if not self.target then self.wait=.6 end
                end
            end
            local q=self.target
            if not q then stop(self); return end
            local dx,dz=q.x-pos.x,q.z-pos.z
            local distance=math.sqrt(dx^2+dz^2)
            self.travel_time=(self.travel_time or 0)+dt
            if distance<.16 or self.travel_time>2.5 or not clear(kind,q) then
                self.target=nil
                self.wait=self.mode=="flee" and 0 or math.random(5,20)/10
                stop(self); return
            end
            local speed=math.min(self.mode=="flee" and d.run or d.walk,distance/math.max(.02,dt))
            local v=self.object:get_velocity()
            self.object:set_velocity({x=dx/distance*speed,y=v and v.y or 0,z=dz/distance*speed})
            face(self,dx,dz)
            animation(self,self.mode=="flee" and "run" or "walk")
        end,
    })
end
local function observe(p,obj,kind)
    local pos,q=p:get_pos(),obj:get_pos()
    if not pos or not q or not p:get_player_control().sneak or p:get_attach() or vector.distance(pos,q)>12 then return end
    local eye=vector.add(pos,{x=0,y=1.47,z=0})
    local target=vector.add(q,{x=0,y=W.species[kind].height*.4,z=0})
    local delta=vector.subtract(target,eye)
    local len=vector.length(delta)
    if len<.01 then return end
    local look=p:get_look_dir()
    local dot=(delta.x*look.x+delta.y*look.y+delta.z*look.z)/len
    if dot<.82 or not core.line_of_sight(eye,target) then return end
    L.record_wildlife(p,kind,L.day(),M.zone(math.floor(q.x+.5),math.floor(q.z+.5)))
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<2 then return end
    elapsed=0
    local players=core.get_connected_players()
    local weather=L.weather_rules.kind(L.day())
    local count=0
    for _,s in ipairs(sites) do
        local obj=active[s.id]
        local pos=obj and obj:get_pos()
        if pos then
            local _,distance=nearest(pos,players)
            -- Keep creatures visible until the player has left the vicinity,
            -- rather than disappearing in front of them at dusk or in a storm.
            if distance>52 or (not W.available(s.kind,L.minute(),weather) and distance>26) then
                obj:remove(); active[s.id]=nil
            else
                count=count+1
                for _,p in ipairs(players) do observe(p,obj,s.kind) end
            end
        else active[s.id]=nil end
    end
    if count>=W.max_active then return end
    for _,s in ipairs(sites) do
        if not active[s.id] and W.available(s.kind,L.minute(),weather) then
            local _,distance=nearest(s.pos,players)
            if distance>=14 and distance<=34 and clear(s.kind,s.pos) then
                core.add_entity(s.pos,prefix..s.kind,s.id)
                if active[s.id] then count=count+1 end
                if count>=W.max_active then break end
            end
        end
    end
end)
local form="lifecraft_life:wildlife"
function L.open_wildlife(p)
    local state=load(p)
    local f={"formspec_version[4]size[12,8.6]label[.5,.4;Wildlife journal]",
        "label[.5,1;Crouch and look at a nearby animal to record an observation.]"}
    local total=0
    for i,id in ipairs(W.order) do
        local d=W.species[id]
        local v=state[id]
        local y=1.65+(i-1)*1.7
        if v then total=total+1 end
        f[#f+1]="label[.5,"..y..";"..d.label.." | "..(v and "Observed" or "Unknown").."]"
        local detail=d.hint
        if v then
            local year,season,day=L.rules.date(v.day)
            detail="First sighting: "..L.rules.seasons[season].." "..day..", year "..year.." | "..v.zone
        end
        f[#f+1]="textarea[.5,"..(y+.36)..";11,.98;;;"..core.formspec_escape(detail).."]"
    end
    f[#f+1]="label[.5,6.95;Observed "..total.."/3 species]"
    f[#f+1]="button[.5,7.55;3.8,.65;journal;Exploration journal]"
    f[#f+1]="button_exit[8.5,7.55;3,.65;close;Close]"
    core.show_formspec(p:get_player_name(),form,table.concat(f))
end
core.register_chatcommand("wildlife",{description="Open wildlife observation journal",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Not connected." end
    L.open_wildlife(p); return true
end})
core.register_on_player_receive_fields(function(p,name,fields)
    if name~=form then return end
    if not fields.quit and fields.journal then L.open_exploration(p) end
    return true
end)
