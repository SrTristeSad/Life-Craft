local L=lifecraft_life
local F=dofile(core.get_modpath("lifecraft_life").."/fishing_rules.lua")
local P="lifecraft_life:"
local W="lifecraft_world:"
local sessions={}
local rod=P.."fishing_rod"
local function rod_key(stack) return stack:get_name():match("^lifecraft_life:(.+)$") end
local function sprite(rows,colors)
    local data={}
    for _,row in ipairs(rows) do for x=1,#row do
        local c=colors[row:sub(x,x)] or {0,0,0,0}
        data[#data+1]=string.char(c[1],c[2],c[3],c[4] or 255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(#rows[1],#rows,table.concat(data)))
end
for _,key in ipairs(F.order) do
    local fish=F.fish[key]
    core.register_craftitem(P..key,{description=fish.label,inventory_image=sprite({
        "........","....c...","...cc..c",".cccc.cc","sccccccc",".cccc.cc","...cc..c","........"
    },{c=fish.color,s={40,46,50}})})
end
local function message(p,msg)
    core.chat_send_player(p:get_player_name(),msg)
end
local function clear(p,msg)
    local name=p:get_player_name()
    local s=sessions[name]
    if s then
        if s.hud then p:hud_remove(s.hud) end
        sessions[name]=nil
    end
    if msg then message(p,msg) end
end
local function water_at(pos)
    local n=core.get_node_or_nil(pos)
    if not n or (n.name~=W.."water" and n.name~=W.."water_flowing") then return end
    local zone=lifecraft_world.layout.zone(pos.x,pos.z)
    if zone=="lake" or zone=="sea" then return zone end
end
local function valid(p,s)
    local pos=p:get_pos()
    return pos and rod_key(p:get_wielded_item())==s.rod
        and vector.distance(pos,s.origin)<=2
        and vector.distance(pos,s.water)<=F.rods[s.rod].range+1
        and water_at(s.water)==s.kind
end
local function display(p,s,text)
    if not s.hud then
        s.hud=p:hud_add({hud_elem_type="text",position={x=0.5,y=0.72},alignment={x=0,y=0},
            offset={x=0,y=0},number=0xFFFFFF,text=text,scale={x=100,y=30}})
    else p:hud_change(s.hud,"text",text) end
end
local function target(s)
    s.target=0.24+math.random()*0.52
    s.elapsed=0
    s.cooldown=0.35
end
local function bar(s)
    local chars={}
    local marker=F.marker(s.elapsed,F.fish[s.fish].difficulty)
    for i=0,30 do
        local x=i/30
        if math.abs(x-marker)<=1/60 then chars[#chars+1]="|"
        elseif F.hit(x,s.target,s.width) then chars[#chars+1]="="
        else chars[#chars+1]="-" end
    end
    return "["..table.concat(chars).."]"
end
local function landed(p,s)
    local inv=p:get_inventory()
    local fish=F.fish[s.fish]
    local stack=ItemStack(P..s.fish)
    if not inv:room_for_item("main",stack) then clear(p,"Inventory full; fish released."); return end
    inv:add_item("main",stack)
    L.add_xp(p,"fishing",fish.xp)
    local key,count=F.treasure(math.random(),L.has_profession(p,"fishing","pirate"))
    if key then
        local treasure=ItemStack(P..key.." "..count)
        if inv:room_for_item("main",treasure) then inv:add_item("main",treasure); message(p,"Found treasure: "..count.." "..key..".") end
    end
    if L.find_artifact then L.find_artifact(p,"fish",p:get_pos()) end
    clear(p,"Caught "..fish.label.."! +"..fish.xp.." fishing XP.")
end
local function use(stack,p,pointed)
    if not p or not p:is_player() then return stack end
    local name=p:get_player_name()
    local s=sessions[name]
    if s then
        if not valid(p,s) then clear(p,"Fishing cancelled."); return stack end
        if s.phase=="waiting" then clear(p,"Reeled in too early."); return stack end
        if s.phase=="bite" then
            s.phase="reeling"; s.hits=0; s.misses=0
            s.width=F.width(L.skill_level(p,"fishing"),F.fish[s.fish].difficulty,F.rods[s.rod].bonus)
            target(s)
            display(p,s,"Reel when | crosses =\n"..bar(s))
            return stack
        end
        if s.cooldown>0 then return stack end
        local result=F.strike(s,F.hit(F.marker(s.elapsed,F.fish[s.fish].difficulty),s.target,s.width))
        if result=="caught" then landed(p,s)
        elseif result=="escaped" then clear(p,"The fish escaped.")
        else target(s) end
        return stack
    end
    local key=rod_key(stack)
    local def=F.rods[key]
    local pos=p:get_pos()
    if not def or not pos then return stack end
    local q=pointed and pointed.type=="node" and pointed.under or nil
    -- Liquids may not be returned by the standard pointed thing; raycast with liquids enabled.
    if not q or not water_at(q) then
        local eye=vector.add(pos,{x=0,y=1.47,z=0})
        local ray=core.raycast(eye,vector.add(eye,vector.multiply(p:get_look_dir(),def.range)),false,true)
        local hit=ray:next()
        q=hit and hit.type=="node" and hit.under or nil
    end
    if not q or vector.distance(pos,q)>def.range then return stack end
    local kind=water_at(q)
    if not kind then message(p,"Cast into the lake or sea."); return stack end
    local feet=core.get_node_or_nil(vector.round(pos))
    if feet and core.get_item_group(feet.name,"water")>0 then message(p,"Fish from the shore."); return stack end
    local available=F.available(kind,L.season(),L.minute())
    if #available==0 then message(p,"No fish are biting at this time."); return stack end
    if not L.spend(p,L.skill_cost(p,"fishing",4)) then return stack end
    local bait=false
    if def.bait then bait=p:get_inventory():remove_item("main",P.."bait"):get_count()==1 end
    s={origin=vector.new(pos),water=vector.new(q),kind=kind,fish=available[math.random(#available)],rod=key,
        phase="waiting",elapsed=0,wait=F.wait(math.random(25,60)/10,key,bait),hud=nil}
    sessions[name]=s
    if L.sound_effect then L.sound_effect(p,"water",0.5,q) end
    if L.play_tool_action then L.play_tool_action(p,"rod") end
    display(p,s,"Fishing... wait for a bite.")
    return stack
end
for key,def in pairs(F.rods) do
local color=key=="copper_rod" and {194,113,68} or key=="iron_rod" and {147,166,178} or {145,95,51}
core.register_tool(P..key,{
    description=def.label,inventory_image=sprite({
        ".....bb.","....b.s.","...b..s.","..b...s.",".b....s.","b.....s.","......r.","......r."
    },{b=color,s={199,207,212},r={197,67,58}}),
    range=def.range,liquids_pointable=true,on_use=use,on_place=use,
})
end
core.register_craftitem(P.."bait",{description="Fishing bait",inventory_image=sprite({"........","........","...rr...","..r..r..","..r..r..","...rr...","....r...","........"},{r={189,101,76}})})
local refresh=0
core.register_globalstep(function(dt)
    refresh=refresh+dt
    local redraw=refresh>=0.10
    if redraw then refresh=0 end
    for name,s in pairs(sessions) do
        local p=core.get_player_by_name(name)
        if not p then sessions[name]=nil
        elseif not valid(p,s) then clear(p,"Fishing cancelled.")
        else
            s.elapsed=s.elapsed+dt
            if s.phase=="waiting" and s.elapsed>=s.wait then
                s.phase="bite"; s.elapsed=0
                if L.sound_effect then L.sound_effect(p,"water",0.45,s.water) end
                display(p,s,"BITE! Click the rod now!")
            elseif s.phase=="bite" and s.elapsed>2.5 then clear(p,"Missed the bite.")
            elseif s.phase=="reeling" then
                s.cooldown=math.max(0,s.cooldown-dt)
                if s.elapsed>7 then
                    local result=F.strike(s,false)
                    if result=="escaped" then clear(p,"The fish escaped.") else target(s) end
                elseif redraw then
                    display(p,s,"Reel when | crosses =   "..s.hits.."/3   Misses "..s.misses.."/2\n"..bar(s))
                end
            end
        end
    end
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
core.register_on_joinplayer(function(p)
    local m=p:get_meta()
    local inv=p:get_inventory()
    if m:get_int("lc_granted_fishing_rod")==1 then return end
    if inv:contains_item("main",rod) then m:set_int("lc_granted_fishing_rod",1)
    elseif inv:room_for_item("main",rod) then
        inv:add_item("main",rod); m:set_int("lc_granted_fishing_rod",1)
    else message(p,"Free an inventory slot and rejoin to receive your fishing rod.") end
end)
