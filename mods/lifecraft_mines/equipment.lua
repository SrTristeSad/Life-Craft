local A=lifecraft_mines
local R=A.rules
local P="lifecraft_life:"
local function icon(color,ring)
    local data={}
    for y=0,7 do for x=0,7 do
        local d=(x-3.5)^2+(y-3.5)^2
        local c=ring and (d>=5 and d<=14 and color or {0,0,0,0}) or (d<=14 and color or {0,0,0,0})
        data[#data+1]=string.char(c[1],c[2],c[3],c[4] or 255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(8,8,table.concat(data)))
end
local colors={ruby_ring={214,70,80},emerald_ring={70,184,112},amethyst_ring={164,104,200}}
for id,d in pairs(R.rings) do
    local key=id
    core.register_craftitem(":"..P..key,{description=d.label,inventory_image=icon(colors[key],true),stack_max=1,
        on_use=function(stack,p)
            if not p or not p:is_player() then return stack end
            local m=p:get_meta()
            if m:get_string("lc_ring")~="" then
                core.chat_send_player(p:get_player_name(),"Unequip your current ring using /ring first.")
                return stack
            end
            m:set_string("lc_ring",key)
            stack:take_item(1)
            core.chat_send_player(p:get_player_name(),d.label.." equipped.")
            return stack
        end,
    })
end
core.register_chatcommand("ring",{description="Unequip your current ring",func=function(name)
    local p=core.get_player_by_name(name)
    if not p then return false,"Not connected." end
    local m=p:get_meta()
    local key=m:get_string("lc_ring")
    if not R.rings[key] then return false,"No ring equipped." end
    local inv=p:get_inventory()
    if not inv:room_for_item("main",P..key) then return false,"Inventory full." end
    inv:add_item("main",P..key)
    m:set_string("lc_ring","")
    m:set_int("lc_mine_hp",math.min(A.max_health(p),m:get_int("lc_mine_hp")))
    return true,"Ring unequipped."
end})
core.register_craftitem(":"..P.."geode",{description="Geode (use to open)",inventory_image=icon({131,116,146},false),
    on_use=function(stack,p)
        if not p or not p:is_player() then return stack end
        local inv=p:get_inventory()
        -- Require an empty/compatible slot before opening to avoid lost rewards.
        local key=R.open_geode(math.random())
        if not inv:room_for_item("main",P..key) then
            core.chat_send_player(p:get_player_name(),"Free an inventory slot first.")
            return stack
        end
        inv:add_item("main",P..key)
        stack:take_item(1)
        return stack
    end,
})
