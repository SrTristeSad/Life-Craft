-- Private nonpersistent placement outline with HUD fallback for old engines.
local L=lifecraft_life
local B=L.building_rules
local P="lifecraft_life:"
local entity=P.."build_preview_marker"
local active={}
local textures={}
local function image(kind)
    if textures[kind] then return textures[kind] end
    local c=kind=="ok" and {104,222,130} or {240,98,88}
    local data={}
    for y=0,31 do for x=0,31 do
        local edge=x<=1 or x>=30 or y<=1 or y>=30
        data[#data+1]=string.char(c[1],c[2],c[3],edge and 230 or 25)
    end end
    textures[kind]="[png:"..core.encode_base64(core.encode_png(32,32,table.concat(data)))
    return textures[kind]
end
local function six(kind)
    local t=image(kind)
    return {t,t,t,t,t,t}
end
core.register_entity(entity,{
    initial_properties={physical=false,collide_with_objects=false,pointable=false,static_save=false,
        visual="cube",textures=six("ok"),visual_size={x=1.025,y=1.025,z=1.025},
        use_texture_alpha=true,glow=-1,is_visible=false},
    on_activate=function(self,name)
        self.owner=name
        if not core.get_player_by_name(name) or not self.object.set_observers then self.object:remove(); return end
        self.object:set_observers({[name]=true})
        self.object:set_properties({is_visible=true})
        self.object:set_armor_groups({immortal=1})
    end,
    on_step=function(self)
        if not self.owner or not core.get_player_by_name(self.owner) then self.object:remove() end
    end,
})
local function remove_marker(s)
    if s.marker and s.marker:get_pos() then s.marker:remove() end
    s.marker=nil; s.marker_key=nil
end
local function remove_waypoint(p,s)
    if s.waypoint then p:hud_remove(s.waypoint); s.waypoint=nil end
    s.waypoint_key=nil
end
local function clear(p)
    local name=p:get_player_name()
    local s=active[name]
    if not s then return end
    remove_marker(s)
    remove_waypoint(p,s)
    if s.status then p:hud_remove(s.status) end
    if s.help then p:hud_remove(s.help) end
    active[name]=nil
end
local function enabled(p)
    return p:get_meta():get_string("lc_build_preview")~="off"
end
local function rotation(p,argument)
    local meta=p:get_meta()
    if argument=="auto" then
        meta:set_string("lc_build_rotation","")
        return true,"Building rotation: automatic (look direction)."
    end
    local n
    if argument=="" then n=B.turn(meta:get_string("lc_build_rotation"),core.dir_to_facedir(p:get_look_dir()))
    else
        local deg=tonumber(argument)
        if deg~=0 and deg~=90 and deg~=180 and deg~=270 then return false,"Use /rotate [0|90|180|270|auto]." end
        n=deg/90
    end
    meta:set_string("lc_build_rotation",tostring(n))
    return true,"Building rotation: "..B.rotation_label(n,0).."."
end
core.register_chatcommand("rotate",{
    params="[0|90|180|270|auto]",description="Rotate the next building piece by 90 degrees or set an angle",
    func=function(name,param)
        local p=core.get_player_by_name(name)
        if not p then return false,"Not connected." end
        return rotation(p,param)
    end,
})
core.register_chatcommand("buildpreview",{
    params="[on|off]",description="Enable or disable personal building placement preview",
    func=function(name,param)
        local p=core.get_player_by_name(name)
        if not p then return false,"Not connected." end
        if param~="" and param~="on" and param~="off" then return false,"Use /buildpreview on or off." end
        if param~="" then p:get_meta():set_string("lc_build_preview",param) end
        if not enabled(p) then clear(p) end
        return true,"Building preview: "..(enabled(p) and "on" or "off").."."
    end,
})
local function aim(p)
    local q=p:get_pos()
    if not q then return nil end
    local eye=vector.add(q,{x=0,y=p:get_properties().eye_height or 1.47,z=0})
    local endpos=vector.add(eye,vector.multiply(p:get_look_dir(),5))
    -- Character-eye ray; not a recreation of the third-person client camera.
    for hit in core.raycast(eye,endpos,false,false) do
        if hit.type=="node" then return hit end
    end
end
local function marker(p,s,pos,ok,height)
    height=height or 1
    local center={x=pos.x,y=pos.y+(height-1)/2,z=pos.z}
    local kind=ok and "ok" or "blocked"
    local key=core.pos_to_string(pos)..":"..kind..":"..height
    if p.set_observers and not s.no_marker then
        if not s.marker or not s.marker:get_pos() then
            s.marker=core.add_entity(center,entity,p:get_player_name())
            if not s.marker or not s.marker:get_pos() then s.no_marker=true; s.marker=nil end
            s.marker_key=nil
        end
        if s.marker and s.marker_key~=key then
            s.marker:set_pos(center)
            s.marker:set_properties({textures=six(kind),visual_size={x=1.025,y=height+.025,z=1.025}})
            s.marker_key=key
        end
    end
    if s.waypoint_key~=key then
        remove_waypoint(p,s)
        s.waypoint=p:hud_add({hud_elem_type="waypoint",name=ok and "Place here" or "Blocked",
            text="",precision=0,number=ok and 0x68DE82 or 0xF06258,
            world_pos={x=pos.x,y=pos.y+.62+(height-1),z=pos.z},offset={x=0,y=0},alignment={x=0,y=0}})
        s.waypoint_key=key
    end
end
local function update(p)
    local name=p:get_player_name()
    local stack=p:get_wielded_item()
    local key=stack:get_name():match("^lifecraft_life:(.+)$")
    if not B.pieces[key] or not p:get_pos() or p:get_attach() then clear(p); return end
    local s=active[name]
    local controls=p:get_player_control()
    local chord=controls.sneak and controls.aux1
    if not s then s={chord=chord}; active[name]=s end
    if chord and not s.chord then
        local _,msg=rotation(p,"")
        if L.notify then L.notify(p,"building_rotation",msg) end
    end
    s.chord=chord
    if not enabled(p) then
        remove_marker(s); remove_waypoint(p,s)
        if s.status then p:hud_remove(s.status); s.status=nil end
        if s.help then p:hud_remove(s.help); s.help=nil end
        s.last_text=nil
        return
    end
    if not s.status then
        s.status=p:hud_add({hud_elem_type="text",position={x=.5,y=.76},offset={x=0,y=0},
            alignment={x=0,y=0},number=0xFFFFFF,text="",scale={x=100,y=25}})
        s.help=p:hud_add({hud_elem_type="text",position={x=.5,y=.76},offset={x=0,y=23},
            alignment={x=0,y=0},number=0xD9D7CA,text="Sneak + Aux1: rotate | Right-click: place | /rotate auto",
            scale={x=100,y=25}})
    end
    local pointed=aim(p)
    local ok,reason=L.check_build_placement(stack,p,pointed)
    local orient=L.build_rotation(p)
    local mode=p:get_meta():get_string("lc_build_rotation")=="" and "Auto" or "Locked"
    local label=B.pieces[key].label.." x"..stack:get_count().." | "..mode.." "..B.rotation_label(orient,0).." | "..reason
    if label~=s.last_text then
        p:hud_change(s.status,"text",label)
        p:hud_change(s.status,"number",ok and 0x68DE82 or 0xF49B8E)
        s.last_text=label
    end
    if pointed and pointed.above then marker(p,s,pointed.above,ok,B.pieces[key].height or 1)
    else remove_marker(s); remove_waypoint(p,s) end
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<.12 then return end
    elapsed=0
    for _,p in ipairs(core.get_connected_players()) do update(p) end
end)
core.register_on_leaveplayer(clear)
core.register_on_respawnplayer(function(p) clear(p) end)
