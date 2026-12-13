local L=lifecraft_life
local M=dofile(core.get_modpath("lifecraft_life").."/metal_rules.lua")
L.metal_rules=M
local P="lifecraft_life:"
local W="lifecraft_world:"
local furnace=P.."furnace"
local function texture(r,g,b)
    local data={}
    for y=0,15 do for x=0,15 do
        local k=(y%4==0 or (x+math.floor(y/4)*3)%8==0) and 0.75 or 1
        data[#data+1]=string.char(math.floor(r*k),math.floor(g*k),math.floor(b*k),255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(data)))
end
local colors={copper={189,114,67},iron={185,195,203},gold={231,181,56}}
for _,key in ipairs(M.order) do
    local c=colors[key]
    core.register_craftitem(P..key.."_bar",{description=key:sub(1,1):upper()..key:sub(2).." bar",inventory_image=texture(c[1],c[2],c[3])})
end
function L.tool_tier(stack)
    return M.tier(stack:get_meta():get_int("lc_tier"))
end
function L.tool_cost(p,skill,base,stack)
    return M.cost(L.skill_cost(p,skill,base),L.tool_tier(stack or p:get_wielded_item()))
end
local function near(p,q,r)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),q)<=r
end
local function take_copy(inv,requirements)
    local list={}
    for i,s in ipairs(inv:get_list("main") or {}) do list[i]=ItemStack(s) end
    for key,n in pairs(requirements) do
        for _,s in ipairs(list) do
            if s:get_name()==P..key and n>0 then local k=math.min(n,s:get_count()); s:take_item(k); n=n-k end
        end
        if n>0 then return end
    end
    return list
end
local function read(meta,key)
    local raw=meta:get_string(key)
    local value=raw~="" and core.deserialize(raw,true)
    return type(value)=="table" and value or nil
end
local function store(meta,key,value) meta:set_string(key,value and core.serialize(value) or "") end
local function place(stack,p,pointed)
    if not p or not pointed or pointed.type~="node" then return stack end
    local q=pointed.above
    if lifecraft_world.layout.zone(q.x,q.z)~="farm" then return stack end
    return core.item_place_node(stack,p,pointed)
end
local function owner(p,q)
    local node=core.get_node_or_nil(q)
    return near(p,q,4) and node and node.name==furnace and core.get_meta(q):get_string("owner")==p:get_player_name()
end
local sessions={}
local function show(p,q,msg)
    if not owner(p,q) then return end
    local meta=core.get_meta(q)
    local job=read(meta,"job")
    local form={"formspec_version[4]size[10,5.6]label[0.5,0.4;Furnace]"}
    if job then
        if M.ready(job,L.day(),L.minute()) then
            form[#form+1]="label[0.5,1.2;Ready: "..job.metal.." bar]button[0.5,2;3,0.75;collect;Collect]"
        else
            local remaining=job.finish-M.stamp(L.day(),L.minute())
            form[#form+1]="label[0.5,1.2;Smelting "..job.metal.." | "..remaining.." game minutes remaining]"
        end
    else
        for i,key in ipairs(M.order) do
            local y=1+(i-1)*0.9
            form[#form+1]="label[0.5,"..(y+0.3)..";5 "..key.." ore + 1 coal]"
            form[#form+1]="button[6.5,"..y..";2.8,0.7;smelt_"..key..";Smelt]"
        end
    end
    if msg then form[#form+1]="label[0.5,4.1;"..core.formspec_escape(msg).."]" end
    form[#form+1]="button_exit[6.5,4.65;2.8,0.7;close;Close]"
    sessions[p:get_player_name()]=vector.new(q)
    core.show_formspec(p:get_player_name(),P.."furnace",table.concat(form))
end
local brick=texture(102,104,105)
local front=texture(100,65,42)
core.register_node(furnace,{
    description="Furnace",drawtype="nodebox",tiles={brick,brick,brick,brick,brick,front},
    node_box={type="fixed",fixed={{-0.45,-0.5,-0.45,0.45,0.27,0.45},{-0.31,0.27,-0.31,0.31,0.45,0.31}}},
    paramtype="light",groups={dig_immediate=3},on_place=place,
    after_place_node=function(q,p) if p then core.get_meta(q):set_string("owner",p:get_player_name()) end end,
    can_dig=function(q,p) return owner(p,q) and not read(core.get_meta(q),"job") end,
    on_rightclick=function(q,node,p,stack) show(p,q); return stack end,
})
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=P.."furnace" then return end
    local name=p:get_player_name()
    local q=sessions[name]
    if fields.quit or not q or not owner(p,q) then sessions[name]=nil; return true end
    local meta=core.get_meta(q)
    local job=read(meta,"job")
    local inv=p:get_inventory()
    local msg="Select a recipe."
    if fields.collect and job then
        if not M.ready(job,L.day(),L.minute()) then msg="Still smelting."
        elseif not inv:room_for_item("main",P..job.metal.."_bar") then msg="Inventory full."
        else inv:add_item("main",P..job.metal.."_bar"); store(meta,"job",nil); msg="Bar collected." end
    elseif not job then
        for _,key in ipairs(M.order) do
            if fields["smelt_"..key] then
                local list=take_copy(inv,{[key.."_ore"]=5,coal=1})
                if list then
                    inv:set_list("main",list)
                    store(meta,"job",{metal=key,finish=M.finish(L.day(),L.minute(),key)})
                    msg="Smelting started."
                else msg="Not enough ore or coal." end
                break
            end
        end
    end
    show(p,q,msg); return true
end)
local smith={x=52,y=9,z=48}
local function smith_near(p)
    local node=core.get_node_or_nil(smith)
    return near(p,smith,5) and node and node.name==W.."smith_counter"
end
local function open() return L.minute()>=540 and L.minute()<1020 end
local function get_tool(inv,key)
    for i,stack in ipairs(inv:get_list("main") or {}) do
        if stack:get_name()==P..key then return i,stack end
    end
end
function L.show_smith(p,msg)
    if not smith_near(p) then return end
    local job=read(p:get_meta(),"lc_upgrade")
    local inv=p:get_inventory()
    local form={"formspec_version[4]size[11,7]label[0.5,0.4;Bram - Blacksmith]",
        "label[0.5,0.9;Gold: "..L.gold(p).." | Open 09:00 - 17:00]"}
    if job then
        form[#form+1]="label[0.5,1.7;"..M.labels[job.tool].." | Ready on day "..job.due.."]"
        if open() and M.upgrade_ready(job,L.day()) then form[#form+1]="button[0.5,2.3;3.5,0.75;collect;Collect tool]" end
    else
        for i,key in ipairs(M.tools) do
            local _,stack=get_tool(inv,key)
            local metal,fee
            if stack then metal,fee=M.next_upgrade(L.tool_tier(stack)) end
            local y=1.5+(i-1)*0.9
            local status=not stack and "Not in backpack" or not metal and "Maximum tier" or metal.." | 5 bars + "..fee.."g"
            form[#form+1]="label[0.5,"..(y+0.3)..";"..M.labels[key].." - "..status.."]"
            if open() and metal then form[#form+1]="button[7.8,"..y..";2.7,0.7;upgrade_"..key..";Upgrade]" end
        end
    end
    if msg then form[#form+1]="label[0.5,5.45;"..core.formspec_escape(msg).."]" end
    form[#form+1]="button_exit[7.8,6;2.7,0.7;close;Close]"
    core.show_formspec(p:get_player_name(),P.."smith",table.concat(form))
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=P.."smith" then return end
    if fields.quit or not smith_near(p) then return true end
    if not open() then L.show_smith(p,"The smithy is closed."); return true end
    local meta=p:get_meta()
    local job=read(meta,"lc_upgrade")
    local inv=p:get_inventory()
    local msg="Select a tool."
    if job and fields.collect then
        if not M.upgrade_ready(job,L.day()) then msg="Not ready."
        else
            local stack=ItemStack(job.stack)
            local sm=stack:get_meta()
            sm:set_int("lc_tier",job.tier)
            sm:set_string("description",M.order[job.tier]:gsub("^%l",string.upper).." "..M.labels[job.tool])
            if not inv:room_for_item("main",stack) then msg="Inventory full."
            else inv:add_item("main",stack); store(meta,"lc_upgrade",nil); msg="Improved tool collected." end
        end
    elseif not job then
        for _,key in ipairs(M.tools) do if fields["upgrade_"..key] then
            local index,stack=get_tool(inv,key)
            local metal,fee
            if stack then metal,fee=M.next_upgrade(L.tool_tier(stack)) end
            local list=metal and take_copy(inv,{[metal.."_bar"]=5})
            if not metal then msg="No eligible tool."
            elseif not list then msg="You need five bars."
            elseif not L.pay_gold(p,fee) then msg="Not enough gold."
            else
                list[index]=ItemStack("")
                inv:set_list("main",list)
                store(meta,"lc_upgrade",{tool=key,stack=stack:to_string(),tier=L.tool_tier(stack)+1,due=L.day()+2})
                msg="Upgrade started. Return in two days."
            end
            break
        end end
    end
    L.show_smith(p,msg); return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)
