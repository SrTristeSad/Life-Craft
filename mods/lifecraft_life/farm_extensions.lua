local L=lifecraft_life
local F=L.farm_rules
local P="lifecraft_life:"
local W="lifecraft_world:"
local function tex(a,b)
    local data={}
    for y=0,15 do for x=0,15 do
        local c=(x+y*3)%7==0 and b or a
        data[#data+1]=string.char(c[1],c[2],c[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(data)))
end
local function allowed(p,pos)
    return p and p:is_player() and p:get_pos() and vector.distance(p:get_pos(),pos)<=6
        and lifecraft_world.layout.zone(pos.x,pos.z)=="farm" and not core.is_protected(pos,p:get_player_name())
end
local function above(p) return {x=p.x,y=p.y+1,z=p.z} end
core.register_craftitem(P.."fertilizer",{
    description="Basic fertilizer",inventory_image=tex({144,110,61},{201,174,111}),
    on_place=function(stack,p,pointed)
        if not pointed or pointed.type~="node" then return stack end
        local q=pointed.under
        if not allowed(p,q) or not allowed(p,above(q)) then return stack end
        local n=core.get_node(q)
        if core.get_item_group(n.name,"lc_soil")==0 or core.get_node(above(q)).name~="air" then return stack end
        local m=core.get_meta(q)
        if m:get_int("lc_fertilizer")==0 then
            m:set_int("lc_fertilizer",1); stack:take_item(1)
        end
        return stack
    end,
})
local function irrigate(pos)
    local n=core.get_node_or_nil(pos)
    local key=n and n.name:match("^lifecraft_life:(.+)$")
    if not key or not F.sprinklers[key] then return end
    local owner=core.get_meta(pos):get_string("owner")
    if owner=="" then return end
    for dz=-1,1 do for dx=-1,1 do
        if F.covers(key,dx,dz) then L.irrigate({x=pos.x+dx,y=pos.y-1,z=pos.z+dz},owner) end
    end end
end
for key in pairs(F.sprinklers) do
    local kind=key
    core.register_node(P..kind,{
        description=kind=="sprinkler" and "Sprinkler (4 tiles)" or "Quality sprinkler (8 tiles)",
        drawtype="nodebox",tiles={tex({150,169,176},{74,100,114})},
        node_box={type="fixed",fixed={{-0.25,-0.5,-0.25,0.25,-0.35,0.25},{-0.07,-0.35,-0.07,0.07,0.3,0.07},{-0.32,0.24,-0.08,0.32,0.34,0.08},{-0.08,0.24,-0.32,0.08,0.34,0.32}}},
        paramtype="light",walkable=false,groups={dig_immediate=3,lc_sprinkler=1},
        on_place=function(stack,p,pointed)
            if not pointed or pointed.type~="node" or not allowed(p,pointed.above) then return stack end
            return core.item_place_node(stack,p,pointed)
        end,
        after_place_node=function(pos,p)
            if p then core.get_meta(pos):set_string("owner",p:get_player_name()); irrigate(pos) end
        end,
        can_dig=function(pos,p) return allowed(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name() end,
    })
end
-- Loaded sprinklers check frequently; each soil update is idempotent within a day.
core.register_abm({label="Automatic irrigation",nodenames={"group:lc_sprinkler"},interval=3,chance=1,catch_up=false,action=irrigate})
core.register_lbm({label="Resume irrigation",name=P.."sprinkler_load",nodenames={"group:lc_sprinkler"},run_at_every_load=true,action=irrigate})
local bark=tex({116,78,43},{79,53,32})
local green=tex({79,142,65},{118,172,79})
local apples=tex({79,142,65},{192,55,45})
core.register_craftitem(P.."apple",{description="Apple",inventory_image=tex({193,58,48},{237,125,68})})
local function update_tree(pos)
    local n=core.get_node_or_nil(pos)
    if not n or (n.name~=P.."apple_sapling" and n.name~=P.."apple_tree" and n.name~=P.."apple_tree_ripe") then return end
    local m=core.get_meta(pos)
    local planted=m:get_int("planted")
    if planted<=0 or L.day()-planted<F.apple.days then return end
    local ready=F.apple_ready(planted,m:get_int("picked"),L.day(),L.season())
    local target=P..(ready and "apple_tree_ripe" or "apple_tree")
    if n.name~=target then core.swap_node(pos,{name=target}) end
    return ready
end
local function tree_click(pos,node,p,stack)
    if not allowed(p,pos) or core.get_meta(pos):get_string("owner")~=p:get_player_name() then return stack end
    if update_tree(pos) then
        local inv=p:get_inventory()
        if inv:room_for_item("main",P.."apple") then
            inv:add_item("main",P.."apple")
            core.get_meta(pos):set_int("picked",L.day())
            L.add_xp(p,"farming",12)
            update_tree(pos)
        end
    end
    return stack
end
for _,key in ipairs({"apple_sapling","apple_tree","apple_tree_ripe"}) do
    local young=key=="apple_sapling"
    core.register_node(P..key,{
        description=young and "Apple sapling" or "Apple tree",
        drawtype="nodebox",tiles={key=="apple_tree_ripe" and apples or green,bark,green},
        node_box={type="fixed",fixed=young and {{-0.06,-0.5,-0.06,0.06,0.15,0.06},{-0.2,-0.08,-0.17,0.2,0.2,0.17}} or {{-0.13,-0.5,-0.13,0.13,0.7,0.13},{-0.43,0.22,-0.43,0.43,1.05,0.43},{-0.31,1.05,-0.31,0.31,1.43,0.31}}},
        selection_box={type="fixed",fixed={-0.45,-0.5,-0.45,0.45,young and 0.3 or 1.45,0.45}},
        paramtype="light",walkable=false,groups={dig_immediate=3,lc_fruit_tree=1,not_in_creative_inventory=1},drop="",
        on_rightclick=tree_click,
        can_dig=function(pos,p) return allowed(p,pos) and core.get_meta(pos):get_string("owner")==p:get_player_name() end,
    })
end
core.register_craftitem(P.."apple_seedling",{
    description="Apple tree seedling",inventory_image=green,
    on_place=function(stack,p,pointed)
        if not pointed or pointed.type~="node" then return stack end
        local q=pointed.above
        if not allowed(p,q) or not allowed(p,pointed.under) or core.get_node(pointed.under).name~=W.."grass" then return stack end
        if core.get_node(q).name~="air" or core.get_node(above(q)).name~="air" then return stack end
        for dz=-1,1 do for dx=-1,1 do
            local n=core.get_node_or_nil({x=q.x+dx,y=q.y,z=q.z+dz})
            if not n or core.get_item_group(n.name,"lc_fruit_tree")>0 then return stack end
        end end
        core.set_node(q,{name=P.."apple_sapling"})
        local m=core.get_meta(q)
        m:set_string("owner",p:get_player_name()); m:set_int("planted",L.day())
        stack:take_item(1); return stack
    end,
})
core.register_abm({label="Fruit trees",nodenames={"group:lc_fruit_tree"},interval=5,chance=1,catch_up=false,action=update_tree})
core.register_lbm({label="Resume fruit trees",name=P.."fruit_load",nodenames={"group:lc_fruit_tree"},run_at_every_load=true,action=update_tree})
