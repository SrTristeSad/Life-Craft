local L=lifecraft_life
local A=dofile(core.get_modpath("lifecraft_life").."/artisan_rules.lua")
local P="lifecraft_life:"
local formname=P.."artisan"
local sessions={}
local function texture(rows,colors)
    local data={}
    for _,row in ipairs(rows) do
        for i=1,#row do
            local c=colors[row:sub(i,i)] or {0,0,0,0}
            data[#data+1]=string.char(c[1],c[2],c[3],c[4] or 255)
        end
    end
    return "[png:"..core.encode_base64(core.encode_png(#rows[1],#rows,table.concat(data)))
end
local function tile(a,b)
    return texture({"aaaaaaaa","aaaaaaaa","bbbbbbbb","aaaaaaaa","aaaaaaaa","bbbbbbbb","aaaaaaaa","aaaaaaaa"},{a=a,b=b})
end
local jar={"..ssss..","..ssss..",".sccccs.",".sccccs.",".sccccs.",".sccccs.",".sccccs.","..ssss.."}
local cheese={"........","......cc","....cccc","..cccccc",".ccccccc",".ccdcccc",".ccccdcc","........"}
local fabric={"........",".cccccc.",".ccccdc.",".cccdcc.",".ccdcc..",".cdccc..",".ccccc..","........"}
local bottle={"...ss...","...ss...","...cc...","..cccc..","..cccc..","..cccc..","..cccc..","...cc..."}
local function product_sprite(key)
    if key=="cheese" or key=="goat_cheese" then return cheese end
    if key=="cloth" then return fabric end
    if key:match("_oil$") or key:match("_juice$") or key=="apple_cider" then return bottle end
    if key=="maple_candy" then return {"........","...cc...","..cccc..",".cccccc.","..cccc..","...cc...","........","........"} end
    return jar
end
for _,key in ipairs(A.product_order) do
    local product=A.products[key]
    core.register_craftitem(P..key,{
        description=product.label,
        inventory_image=texture(product_sprite(key),{s={165,181,175},c=product.color,d={166,118,48}}),
    })
end
local wood=tile({151,106,62},{117,79,44})
local metal=tile({159,170,175},{110,121,127})
local ceramic=tile({166,107,75},{131,80,55})
local boxes={
    loom={{-0.44,-0.5,-0.35,-0.31,0.46,0.35},{0.31,-0.5,-0.35,0.44,0.46,0.35},{-0.44,0.34,-0.35,0.44,0.46,0.35},{-0.44,-0.19,-0.35,0.44,-0.07,0.35},{-0.30,0.02,-0.23,0.30,0.31,0.23}},
    oil_maker={{-0.43,-0.5,-0.38,0.43,-0.12,0.38},{-0.34,-0.12,-0.30,0.34,0.21,0.30},{-0.09,0.21,-0.09,0.09,0.46,0.09},{-0.30,0.35,-0.07,0.30,0.43,0.07},{-0.08,-0.04,-0.49,0.08,0.08,-0.30}},
    keg={{-0.36,-0.5,-0.36,0.36,0.42,0.36},{-0.43,-0.34,-0.43,0.43,-0.22,0.43},{-0.43,0.17,-0.43,0.43,0.29,0.43},{-0.09,-0.10,-0.49,0.09,0.03,-0.34},{-0.12,0.42,-0.12,0.12,0.49,0.12}},
    mayonnaise_machine={{-0.43,-0.5,-0.38,0.43,0.13,0.38},{-0.3,0.13,-0.27,0.3,0.35,0.27},{-0.08,0.35,-0.08,0.08,0.48,0.08}},
    cheese_press={{-0.46,-0.5,-0.4,0.46,-0.27,0.4},{-0.4,-0.27,-0.3,-0.3,0.45,0.3},{0.3,-0.27,-0.3,0.4,0.45,0.3},{-0.45,0.33,-0.35,0.45,0.45,0.35},{-0.24,-0.27,-0.24,0.24,0.04,0.24},{-0.07,0.04,-0.07,0.07,0.33,0.07}},
    preserves_jar={{-0.34,-0.5,-0.34,0.34,0.19,0.34},{-0.26,0.19,-0.26,0.26,0.29,0.26},{-0.3,0.29,-0.3,0.3,0.38,0.3}},
}
local function now() return L.metal_rules.stamp(L.day(),L.minute()) end
local function read(meta)
    local raw=meta:get_string("lc_job")
    local job=raw~="" and core.deserialize(raw,true) or nil
    return type(job)=="table" and job or nil
end
local function save(meta,job)
    meta:set_string("lc_job",job and core.serialize(job) or "")
end
local function read_queue(meta)
    local head=read(meta)
    local raw=meta:get_string("lc_queue")
    local tail=raw~="" and core.deserialize(raw,true) or {}
    local jobs={}
    if head then jobs[1]=head end
    if type(tail)=="table" then
        for _,job in ipairs(tail) do jobs[#jobs+1]=job end
    end
    return jobs
end
local function save_queue(meta,jobs)
    save(meta,jobs[1])
    local tail={}
    for j=2,#jobs do tail[#tail+1]=jobs[j] end
    meta:set_string("lc_queue",#tail>0 and core.serialize(tail) or "")
end
local function refresh_machine(pos,key)
    local meta=core.get_meta(pos)
    local jobs=read_queue(meta)
    local ready,working=A.queue_state(key,jobs,now())
    local state=working and "Processing" or ready>0 and "Ready" or "Idle"
    meta:set_string("infotext",A.machines[key].label.." | "..state.." | "..ready.." ready / "..#jobs.." queued")
    if working then
        core.add_particle({pos={x=pos.x,y=pos.y+0.52,z=pos.z},velocity={x=0,y=0.28,z=0},
            expirationtime=1.2,size=2,texture=texture({"..ss..",".ssss.","ssssss",".ssss.","..ss.."},{s={240,223,166,190}})})
    end
    return working~=nil
end
local function access(p,pos)
    if not p or not p:is_player() or not p:get_pos() or vector.distance(p:get_pos(),pos)>4 then return end
    local node=core.get_node_or_nil(pos)
    local key=node and node.name:match("^lifecraft_life:(.+)$")
    if not key or not A.machines[key] then return end
    if core.is_protected(pos,p:get_player_name()) or core.get_meta(pos):get_string("owner")~=p:get_player_name() then return end
    return key
end
local function matches(stack,key)
    local name=stack:get_name()
    if name==P..key then return true end
    return (L.rules.crops[key] or key=="egg" or key=="milk" or key=="goat_milk" or key=="wool" or key=="truffle") and (name==P..key.."_silver" or name==P..key.."_gold")
end
local function count(inv,key)
    local total=0
    for _,s in ipairs(inv:get_list("main") or {}) do if matches(s,key) then total=total+s:get_count() end end
    return total
end
local function show(p,pos,msg,input_page)
    local key=access(p,pos)
    if not key then return end
    local def=A.machines[key]
    local jobs=read_queue(core.get_meta(pos))
    local inv=p:get_inventory()
    local ready,working=A.queue_state(key,jobs,now())
    local height=10.6
    local pages=math.max(1,math.ceil(#def.inputs/5))
    input_page=math.max(1,math.min(pages,input_page or 1))
    local form={"formspec_version[4]size[11,"..height.."]label[0.5,0.4;"..def.label.."]"}
    form[#form+1]="label[0.5,0.95;Queue: "..#jobs.."/"..A.queue_capacity.." | Ready: "..ready.."]"
    if working then
        local progress=A.progress(key,working,now())
        local recipe=A.recipe(key,working.input)
        if recipe then form[#form+1]="label[0.5,1.45;Processing "..A.products[recipe.output].label.." | "..math.max(0,working.finish-now()).." min]" end
        form[#form+1]="box[0.5,1.8;8,0.3;#333333]"
        if progress>0 then form[#form+1]="box[0.5,1.8;"..(8*progress)..",0.3;#73ad69]" end
        form[#form+1]="label[8.8,1.95;"..math.floor(progress*100).."%]"
    end
    for j,job in ipairs(jobs) do
        local recipe=A.recipe(key,job.input)
        local label=recipe and A.products[recipe.output].label or "Unknown job"
        local status=A.result(key,job,now()) and "ready" or job==working and "processing" or "waiting"
        form[#form+1]="label[0.5,"..(2.25+(j-1)*0.35)..";"..j..". "..label.." - "..status.."]"
    end
    if ready>0 then form[#form+1]="button[7.6,2.3;2.9,0.7;collect;Collect 1]" end
    form[#form+1]="button[7.6,3.15;2.9,0.7;refresh;Refresh]"
    for j=(input_page-1)*5+1,math.min(input_page*5,#def.inputs) do
        local input=def.inputs[j]
        local recipe=A.recipe(key,input)
        local y=4.15+((j-1)%5)*0.92
        form[#form+1]="item_image[0.5,"..y..";0.7,0.7;"..P..input.."]"
        form[#form+1]="label[1.4,"..(y+0.2)..";"..A.products[recipe.output].label.." | Input: "..count(inv,input).."]"
        if #jobs<A.queue_capacity then
            form[#form+1]="button[7.6,"..y..";2.9,0.7;start_"..input..";Queue 1]"
        end
    end
    if pages>1 then form[#form+1]="button[0.5,9.65;3.5,0.7;input_next;Recipes "..input_page.."/"..pages.."]" end
    if msg then form[#form+1]="label[0.5,"..(height-1.35)..";"..core.formspec_escape(msg).."]" end
    form[#form+1]="button_exit[7.6,"..(height-0.95)..";2.9,0.7;close;Close]"
    sessions[p:get_player_name()]={pos=vector.new(pos),key=key,input_page=input_page}
    core.show_formspec(p:get_player_name(),formname,table.concat(form))
end
for _,machine in ipairs(A.machine_order) do
    local key=machine
    local palette=texture({"aaaaaaaabbbbbbbbccccccccdddddddd"},{a={151,106,62},b={159,170,175},c={239,210,139},d={166,107,75}})
    core.register_node(P..key,{
        description=A.machines[key].label,drawtype="mesh",mesh="lc_artisan_"..key..".obj",visual_scale=0.1,tiles={palette},paramtype="light",paramtype2="facedir",
        collision_box={type="fixed",fixed=boxes[key]},selection_box={type="fixed",fixed={-.5,-.5,-.5,.5,.5,.5}},groups={dig_immediate=3},
        on_timer=function(pos) return refresh_machine(pos,key) end,
        on_place=function(stack,p,pointed)
            if not p or not pointed or pointed.type~="node" then return stack end
            local pos=pointed.above
            if lifecraft_world.layout.zone(pos.x,pos.z)~="farm" then return stack end
            return core.item_place_node(stack,p,pointed,core.dir_to_facedir(p:get_look_dir()))
        end,
        after_place_node=function(pos,p)
            if p then core.get_meta(pos):set_string("owner",p:get_player_name()) end
            refresh_machine(pos,key)
        end,
        can_dig=function(pos,p) return access(p,pos)==key and #read_queue(core.get_meta(pos))==0 end,
        on_rightclick=function(pos,node,p,stack) show(p,pos); return stack end,
    })
end
core.register_on_player_receive_fields(function(p,form,fields)
    if form~=formname then return end
    local name=p:get_player_name()
    local s=sessions[name]
    if fields.quit or not s or access(p,s.pos)~=s.key then sessions[name]=nil; return true end
    if fields.input_next then show(p,s.pos,nil,(s.input_page or 1)%math.max(1,math.ceil(#A.machines[s.key].inputs/5))+1); return true end
    local meta=core.get_meta(s.pos)
    local jobs=read_queue(meta)
    local job=jobs[1]
    local inv=p:get_inventory()
    local msg="Choose a recipe."
    if job and fields.collect then
        local out=A.result(s.key,job,now())
        if not out then msg="Not ready."
        elseif not inv:room_for_item("main",P..out) then msg="Inventory full."
        else
            local leftover=inv:add_item("main",P..out)
            if leftover:is_empty() then table.remove(jobs,1); save_queue(meta,jobs); L.add_xp(p,"farming",5); msg="Product collected."
            else msg="Inventory full." end
        end
    elseif #jobs<A.queue_capacity then
        for _,input in ipairs(A.machines[s.key].inputs) do
            if fields["start_"..input] then
                if count(inv,input)>0 and A.enqueue(s.key,jobs,input,now()) then
                    local source=P..input
                    if not inv:contains_item("main",source) then
                        source=P..input.."_silver"
                        if not inv:contains_item("main",source) then source=P..input.."_gold" end
                    end
                    local removed=inv:remove_item("main",source)
                    if removed:get_count()==1 then save_queue(meta,jobs); msg="Added to production queue."
                    else msg="Missing ingredient." end
                else msg="Missing ingredient." end
                break
            end
        end
    end
    if refresh_machine(s.pos,s.key) then core.get_node_timer(s.pos):start(2) else core.get_node_timer(s.pos):stop() end
    show(p,s.pos,msg,s.input_page)
    return true
end)
core.register_on_leaveplayer(function(p) sessions[p:get_player_name()]=nil end)

local machine_nodes={}
for _,key in ipairs(A.machine_order) do machine_nodes[#machine_nodes+1]=P..key end
core.register_lbm({label="Resume artisan visual indicators",name=P.."artisan_visual_resume",nodenames=machine_nodes,run_at_every_load=true,action=function(pos,node)
    local key=node.name:sub(#P+1)
    if refresh_machine(pos,key) then core.get_node_timer(pos):start(2) end
end})
