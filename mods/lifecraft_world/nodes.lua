-- Original prototype textures generated from colors; no external assets.
local function rgba(hex)
    return string.char(tonumber(hex:sub(2,3),16),tonumber(hex:sub(4,5),16),
        tonumber(hex:sub(6,7),16),tonumber(hex:sub(8,9),16) or 255)
end
local function tex(color,detail,seed,top)
    local dots={}
    if detail then for i=0,11 do
        local x=(i*7+seed*3)%15
        local y=(i*i*3+i*5+seed)%15
        dots[y*16+x]=true
        dots[y*16+x+1]=true
    end end
    local data={}
    for y=0,15 do for x=0,15 do
        local c=(top and y<4 and top) or (dots[y*16+x] and detail) or color
        data[#data+1]=rgba(c)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(data)))
end
local dirt=tex("#986C49","#805638",1)
local grass=tex("#79A75A","#67944B",2)
local side=tex("#986C49","#805638",1,"#79A75A")
local function block(name, description, tiles, groups)
    core.register_node("lifecraft_world:"..name, {
        description=description, tiles=tiles, groups=groups,
    })
end
block("grass","Grass soil",{grass,dirt,side},{crumbly=2,soil=1})
block("dirt","Soil",{dirt},{crumbly=2,soil=1})
block("stone","Stone",{tex("#858984","#70766F",4)},{cracky=3})
block("sand","Sand",{tex("#E6CF99","#CBB780",5)},{crumbly=2})
block("road","Gravel path",{tex("#B9A58B","#998872",6)},{crumbly=2})
block("planks","Wooden planks",{tex("#BA9468","#99764E",11)},{choppy=2})
block("plaster","Cream plaster",{tex("#E7D9B5","#D4C29D",12)},{cracky=3})
block("stone_brick","Stone masonry",{tex("#999B91","#777C74",13)},{cracky=2})
block("roof_red","Terracotta roof",{tex("#A95743","#834133",14)},{cracky=3})
block("roof_dark","Slate roof",{tex("#566773","#414E59",15)},{cracky=3})
core.register_node("lifecraft_world:glass",{
    description="Window glass",drawtype="glasslike",tiles={tex("#B7D8DF70")},
    use_texture_alpha="blend",paramtype="light",sunlight_propagates=true,
    groups={cracky=3},
})
local bark=tex("#795336","#614127",7)
local rings=tex("#B38A58","#987044",8)
block("trunk","Tree trunk",{rings,rings,bark},{choppy=2,tree=1})
core.register_node("lifecraft_world:leaves",{
    description="Leaves", tiles={tex("#537C43","#68934F",9)},
    paramtype="light", groups={snappy=3,leaves=1}, sunlight_propagates=true,
})
local water=tex("#579EBDBB","#73B1C8BB",10)
core.register_node("lifecraft_world:water",{
    description="Sea water", drawtype="liquid", tiles={water},
    special_tiles={{name=water,backface_culling=false}},
    use_texture_alpha="blend", paramtype="light", sunlight_propagates=true,
    walkable=false, pointable=true, diggable=false, buildable_to=true,
    liquidtype="source", liquid_alternative_source="lifecraft_world:water",
    liquid_alternative_flowing="lifecraft_world:water_flowing",
    liquid_viscosity=1, liquid_renewable=false, drowning=1,
    groups={water=1,liquid=1},
    post_effect_color={a=85,r=35,g=95,b=135},
})
core.register_node("lifecraft_world:water_flowing",{
    description="Flowing sea water", drawtype="flowingliquid", tiles={water},
    special_tiles={{name=water,backface_culling=false},{name=water,backface_culling=true}},
    use_texture_alpha="blend", paramtype="light", paramtype2="flowingliquid",
    sunlight_propagates=true, walkable=false, pointable=true, diggable=false,
    buildable_to=true, liquidtype="flowing",
    liquid_alternative_source="lifecraft_world:water",
    liquid_alternative_flowing="lifecraft_world:water_flowing",
    liquid_viscosity=1, liquid_renewable=false, drowning=1,
    groups={water=1,liquid=1,not_in_creative_inventory=1},
})
core.register_node("lifecraft_world:boundary",{
    description="Regional boundary", drawtype="airlike", paramtype="light",
    sunlight_propagates=true, walkable=true, pointable=false, diggable=false,
    groups={not_in_creative_inventory=1},
})
core.register_alias("mapgen_singlenode","air")
core.register_alias("mapgen_stone","lifecraft_world:stone")
core.register_alias("mapgen_water_source","lifecraft_world:water")

-- Fixed interactive furniture; models use custom nodeboxes rather than full cubes.
local function station(name,label,id,boxes,tiles)
    core.register_node("lifecraft_world:"..name,{
        description=label,drawtype="nodebox",tiles=tiles,paramtype="light",
        node_box={type="fixed",fixed=boxes},
        selection_box={type="fixed",fixed={-0.5,-0.5,-0.5,0.5,0.5,0.5}},
        diggable=false,groups={not_in_creative_inventory=1},
        on_rightclick=function(pos,node,player,itemstack)
            if player and lifecraft_life and lifecraft_life.open_station then
                lifecraft_life.open_station(player,id)
            end
            return itemstack
        end,
    })
end
local wood=tex("#AD8454","#87613B",21)
local dark=tex("#735337","#513A29",22)
station("shop_counter","General store counter","shop",{
    {-0.5,-0.5,-0.35,0.5,0.25,0.35},{-0.5,0.25,-0.45,0.5,0.4,0.45},
},{wood,dark,wood})
station("shipping_box","Shipping box","shipping",{
    {-0.45,-0.5,-0.45,0.45,0.2,0.45},
    {-0.48,0.2,-0.48,0.48,0.35,0.48},
    {-0.34,0.35,-0.08,0.34,0.4,0.08},
},{dark,wood,wood})

-- Surface debris is separate from terrain and cannot be mined by hand.
local function debris(name,label,boxes,texture)
    core.register_node("lifecraft_world:"..name,{
        description=label,drawtype="nodebox",tiles={texture},
        paramtype="light",sunlight_propagates=true,walkable=false,diggable=false,
        node_box={type="fixed",fixed=boxes},
        selection_box={type="fixed",fixed={-0.45,-0.5,-0.45,0.45,0.25,0.45}},
        groups={not_in_creative_inventory=1,lc_debris=1},
        on_rightclick=function(pos,node,p,stack)
            if name=="wild_herb" and lifecraft_life and lifecraft_life.gather_herb then
                lifecraft_life.gather_herb(p,pos)
            end
            return stack
        end,
    })
end
debris("loose_rock","Loose rock",{{-0.32,-0.5,-0.28,0.28,-0.21,0.3},{-0.17,-0.21,-0.19,0.19,-0.09,0.19}},tex("#898D91","#696F73",31))
debris("fallen_branch","Fallen branch",{{-0.42,-0.5,-0.08,0.4,-0.35,0.08},{0.05,-0.5,0.03,0.18,-0.35,0.32}},bark)
debris("weeds","Weeds",{{-0.24,-0.5,-0.07,-0.15,-0.1,0.07},{-0.07,-0.5,-0.05,0.03,0.15,0.05},{0.13,-0.5,-0.14,0.22,-0.18,0.14}},tex("#5F963C","#7DAE4D",33))
debris("wild_herb","Wild herb",{{-0.06,-0.5,-0.06,0.06,0.15,0.06},{-0.3,-0.2,-0.08,0.3,-0.1,0.08},{-0.13,0.15,-0.13,0.13,0.23,0.13}},tex("#8ABF55","#E6CA6F",34))
-- Generated trunks are harvested through the axe, not native block digging.
core.override_item("lifecraft_world:trunk",{diggable=false})
core.override_item("lifecraft_world:leaves",{diggable=false})

core.register_node("lifecraft_world:livestock_counter",{
    description="Animal supplies",drawtype="nodebox",tiles={wood,dark,wood},paramtype="light",
    node_box={type="fixed",fixed={{-0.45,-0.5,-0.35,0.45,0.2,0.35},{-0.5,0.2,-0.45,0.5,0.4,0.45}}},
    diggable=false,groups={not_in_creative_inventory=1},
    on_rightclick=function(pos,node,p,stack)
        if p and lifecraft_animals then lifecraft_animals.show_shop(p) end
        return stack
    end,
})

-- Protected mine geometry and interactive travel markers.
local cave=tex("#565D65","#444950",38)
core.register_node("lifecraft_world:mine_wall",{description="Mine wall",tiles={cave},diggable=false,groups={not_in_creative_inventory=1}})
local function marker(name,label,color,kind)
    core.register_node("lifecraft_world:"..name,{
        description=label,drawtype="nodebox",tiles={tex(color,"#796D55",42)},
        node_box={type="fixed",fixed={{-0.46,-0.5,-0.46,0.46,-0.28,0.46},{-0.4,-0.28,-0.12,0.4,0.35,0.12}}},
        paramtype="light",sunlight_propagates=true,light_source=5,walkable=false,diggable=false,
        groups={not_in_creative_inventory=1},
        on_rightclick=function(pos,node,p,stack)
            if p and lifecraft_mines then lifecraft_mines.interact(p,pos,kind) end
            return stack
        end,
    })
end
marker("mine_entrance","Mine entrance","#D2A95E","entrance")
marker("mine_exit","Return to surface","#B5CC85","exit")
marker("mine_down","Descend stairs","#B28860","down")
marker("mine_lift","Mine elevator","#91B8CF","lift")
core.register_node("lifecraft_world:mine_lamp",{description="Mine lantern",drawtype="nodebox",
    tiles={tex("#F1D28B")},node_box={type="fixed",fixed={-0.16,-0.5,-0.16,0.16,0.05,0.16}},
    paramtype="light",sunlight_propagates=true,light_source=14,walkable=false,diggable=false,
    groups={not_in_creative_inventory=1}})
for key,color in pairs({rock="#81858B",coal="#292C31",copper="#BF784B",iron="#B4B8BD",gold="#DCB54C"}) do
    core.register_node("lifecraft_world:mine_"..key,{
        description=key:sub(1,1):upper()..key:sub(2).." deposit",drawtype="nodebox",
        tiles={tex("#696D73",color,45)},node_box={type="fixed",fixed={{-0.42,-0.5,-0.4,0.42,-0.08,0.4},{-0.25,-0.08,-0.25,0.25,0.19,0.25}}},
        paramtype="light",walkable=false,diggable=false,groups={not_in_creative_inventory=1,lc_mine_ore=1}
    })
end

core.register_node("lifecraft_world:smith_counter",{
    description="Blacksmith counter",drawtype="nodebox",tiles={tex("#8C9297"),dark,wood},
    node_box={type="fixed",fixed={{-0.45,-0.5,-0.4,0.45,0.12,0.4},{-0.5,0.12,-0.45,0.5,0.35,0.45}}},
    paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
    on_rightclick=function(q,node,p,stack)
        if p and lifecraft_life and lifecraft_life.show_smith then lifecraft_life.show_smith(p) end
        return stack
    end,
})

core.register_node("lifecraft_world:carpenter_counter",{
    description="Carpentry counter",drawtype="nodebox",tiles={wood,dark,wood},
    node_box={type="fixed",fixed={{-0.45,-0.5,-0.35,0.45,0.13,0.35},{-0.5,0.13,-0.45,0.5,0.35,0.45}}},
    paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
    on_rightclick=function(q,node,p,stack)
        if p and lifecraft_life and lifecraft_life.show_carpenter then lifecraft_life.show_carpenter(p) end
        return stack
    end,
})

core.register_node("lifecraft_world:restaurant_counter",{
 description="Restaurant counter",drawtype="nodebox",tiles={wood,dark,wood},
 node_box={type="fixed",fixed={{-0.48,-0.5,-0.4,0.48,0.15,0.4},{-0.5,0.15,-0.45,0.5,0.35,0.45}}},
 paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
 on_rightclick=function(q,node,p,stack)
  if p and lifecraft_life and lifecraft_life.show_restaurant then lifecraft_life.show_restaurant(p) end
  return stack
 end,
})

core.register_node("lifecraft_world:noticeboard",{
 description="Town calendar and requests",drawtype="nodebox",tiles={wood,wood,wood,wood,tex("#D9C8A1"),tex("#D9C8A1")},
 node_box={type="fixed",fixed={{-0.4,-0.5,-0.1,-0.27,0.45,0.1},{0.27,-0.5,-0.1,0.4,0.45,0.1},{-0.48,0.05,-0.14,0.48,0.85,0.14}}},
 selection_box={type="fixed",fixed={-0.48,-0.5,-0.14,0.48,0.85,0.14}},
 paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
 on_rightclick=function(pos,node,p,stack)
  if p and lifecraft_npcs and lifecraft_npcs.open_board then lifecraft_npcs.open_board(p) end
  return stack
 end,
})

-- Seasonal foliage uses the same collision and harvesting group as original leaves.
for _,v in ipairs({
    {"leaves_summer","#426F37","#659348"},
    {"leaves_autumn","#B9783E","#D9A453"},
    {"leaves_winter","#B3C2C7","#E1E7E7"},
}) do
    core.register_node("lifecraft_world:"..v[1],{
        description="Seasonal leaves",tiles={tex(v[2],v[3],9)},paramtype="light",
        groups={snappy=3,leaves=1,not_in_creative_inventory=1},sunlight_propagates=true,diggable=false,
        drop="lifecraft_world:leaves",
    })
end

core.register_node("lifecraft_world:community_counter",{
 description="Community collection desk",drawtype="nodebox",tiles={wood,dark,wood},
 node_box={type="fixed",fixed={{-0.45,-0.5,-0.38,0.45,0.2,0.38},{-0.5,0.2,-0.46,0.5,0.35,0.46}}},
 paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
 on_rightclick=function(pos,node,p,stack)
  if p and lifecraft_life and lifecraft_life.open_community then lifecraft_life.open_community(p) end
  return stack
 end,
})

core.register_node("lifecraft_world:museum_counter",{
 description="Museum donation desk",drawtype="nodebox",tiles={wood,dark,wood},
 node_box={type="fixed",fixed={{-0.45,-0.5,-0.38,0.45,0.2,0.38},{-0.5,0.2,-0.46,0.5,0.35,0.46}}},
 paramtype="light",diggable=false,groups={not_in_creative_inventory=1},
 on_rightclick=function(pos,node,p,stack)
  if p and lifecraft_life and lifecraft_life.open_museum then lifecraft_life.open_museum(p) end
  return stack
 end,
})
core.register_node("lifecraft_world:artifact_spot",{
 description="Artifact spot (use hoe)",drawtype="nodebox",tiles={tex("#9F784F","#D4B68B",53)},
 node_box={type="fixed",fixed={{-0.36,-0.5,-0.28,0.36,-0.38,0.28},{-0.18,-0.38,-0.16,0.18,-0.27,0.16}}},
 paramtype="light",walkable=false,diggable=false,groups={not_in_creative_inventory=1},
})

-- Distinct foliage silhouettes and palettes, while retaining the original leaf group.
local tree_palettes={
 oak={{"#76964B","#92AF60"},{"#507D40","#709E51"},{"#A9783E","#C89E52"},{"#A8B9B8","#DDE4DF"}},
 maple={{"#83B85B","#A5D079"},{"#518A48","#78AA55"},{"#BD5E38","#E49943"},{"#BAC9C8","#E5EAE4"}},
 pine={{"#466F55","#659275"},{"#3D694D","#59876B"},{"#496D4F","#668B69"},{"#547469","#B1CAC5"}},
}
for kind,palette in pairs(tree_palettes) do
    for season,pair in ipairs(palette) do
        core.register_node("lifecraft_world:leaves_"..kind.."_"..season,{
            description=kind.." foliage",tiles={tex(pair[1],pair[2],season+31)},
            paramtype="light",groups={leaves=1,snappy=3,not_in_creative_inventory=1},
            sunlight_propagates=true,diggable=false,drop="lifecraft_world:leaves",
        })
    end
end
local function patterned(colors,style)
    local data={}
    for y=0,31 do for x=0,31 do
        local index=1
        if style=="planks" then
            if y%8==0 or (x+math.floor(y/8)*11)%32==0 then index=2
            elseif (x*7+y*3)%19==0 then index=3 end
        elseif style=="brick" then
            if y%8==0 or (x+math.floor(y/8)*8)%16==0 then index=2
            elseif (x*5+y*7)%23==0 then index=3 end
        elseif style=="roof" then
            if y%8==0 or (x+math.floor(y/8)*4)%8==0 then index=2
            elseif y%8==1 then index=3 end
        elseif style=="bark" then
            if x%7==0 or (x*3+y)%29==0 then index=2 elseif x%7==1 then index=3 end
        end
        data[#data+1]=rgba(colors[index])
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,32,table.concat(data)))
end
core.override_item("lifecraft_world:planks",{tiles={patterned({"#B99465","#8E6A45","#D0AA78"},"planks")}})
core.override_item("lifecraft_world:stone_brick",{tiles={patterned({"#93978F","#6F746D","#ACAEA3"},"brick")}})
core.override_item("lifecraft_world:roof_red",{tiles={patterned({"#AD5841","#7F3C32","#CE7956"},"roof")}})
core.override_item("lifecraft_world:roof_dark",{tiles={patterned({"#566B78","#394C59","#788A90"},"roof")}})
core.override_item("lifecraft_world:trunk",{tiles={rings,rings,patterned({"#795336","#543A28","#99704B"},"bark")}})
local metal=tex("#51595B","#727C7C",51)
local light=tex("#F5D18B","#FFE5AC",52)
local flowers=tex("#67934D","#EAA069",53)
local function town_prop(name,label,tiles,boxes,light_level)
    core.register_node("lifecraft_world:"..name,{
        description=label,drawtype="nodebox",tiles=tiles,paramtype="light",
        node_box={type="fixed",fixed=boxes},selection_box={type="fixed",fixed=boxes},
        groups={not_in_creative_inventory=1},diggable=false,light_source=light_level or 0,
    })
end
local street_lantern_boxes={
    {-0.2,-0.5,-0.2,0.2,-0.36,0.2},{-0.065,-0.36,-0.065,0.065,0.75,0.065},
    {-0.23,0.75,-0.23,0.23,0.85,0.23},{-0.17,0.85,-0.17,0.17,1.15,0.17},
    {-0.25,1.15,-0.25,0.25,1.25,0.25},
}
town_prop("town_lantern","Street lantern (lit)",{light,metal,metal},street_lantern_boxes,12)
town_prop("town_lantern_off","Street lantern (unlit)",{tex("#716E63","#8A8679",85),metal,metal},street_lantern_boxes,0)
town_prop("town_bench","Town bench",{wood,dark,wood},{
    {-0.43,-0.5,-0.26,-0.32,-0.06,0.26},{0.32,-0.5,-0.26,0.43,-0.06,0.26},
    {-0.49,-0.06,-0.28,0.49,0.07,0.28},{-0.43,0.07,0.19,-0.32,0.48,0.28},
    {0.32,0.07,0.19,0.43,0.48,0.28},{-0.49,0.28,0.19,0.49,0.45,0.3},
})
town_prop("town_planter","Flower planter",{flowers,wood,wood},{
    {-0.42,-0.5,-0.42,0.42,-0.12,0.42},{-0.34,-0.12,-0.34,0.34,0.07,0.34},
    {-0.16,0.07,-0.16,0.16,0.3,0.16},{-0.34,0.06,0.13,-0.17,0.23,0.32},
    {0.17,0.06,-0.32,0.34,0.23,-0.13},
})

-- Fixed starter furniture: the existing craftable bed remains available.
core.register_node("lifecraft_world:farmhouse_bed",{
    description="Farmhouse bed",drawtype="nodebox",
    tiles={tex("#A95449","#CB7966",62),wood,tex("#B88962","#966E4B",63)},
    paramtype="light",groups={not_in_creative_inventory=1},diggable=false,
    node_box={type="fixed",fixed={
        {-0.43,-0.5,-0.46,0.43,-0.26,0.46},
        {-0.42,-0.26,-0.45,0.42,-0.08,0.36},
        {-0.43,-0.26,0.36,0.43,0.38,0.46},
        {-0.30,-0.08,0.12,0.30,0.04,0.34},
    }},
    on_rightclick=function(pos,node,p,stack)
        if lifecraft_life and lifecraft_life.open_sleep then lifecraft_life.open_sleep(p,pos) end
        return stack
    end,
})

-- Original, fixed professional furniture. No player inventory is stored here.
dofile(core.get_modpath("lifecraft_world").."/interior_nodes.lua")(tex,wood,dark,metal,light)

-- Exploration landmarks: fixed shared nodes, loot is tracked per player.
core.register_node("lifecraft_world:exploration_cache",{
    description="Hidden supply chest",drawtype="nodebox",
    tiles={tex("#BA9160","#D2AD78",91),dark,wood},paramtype="light",
    groups={not_in_creative_inventory=1},diggable=false,drop="",
    node_box={type="fixed",fixed={
        {-0.43,-0.5,-0.34,0.43,-0.06,0.34},
        {-0.45,-0.06,-0.36,0.45,0.12,0.36},
        {-0.35,0.12,-0.31,0.35,0.23,0.31},
        {-0.34,-0.5,-0.37,-0.24,0.19,0.37},
        {0.24,-0.5,-0.37,0.34,0.19,0.37},
        {-0.09,-0.10,-0.39,0.09,0.06,-0.34},
    }},
    on_rightclick=function(pos,node,p,stack)
        if lifecraft_life and lifecraft_life.claim_cache then
            local msg=lifecraft_life.claim_cache(p,pos)
            if msg and p and p:is_player() then core.chat_send_player(p:get_player_name(),msg) end
        end
        return stack
    end,
})
core.register_node("lifecraft_world:cache_marker",{
    description="Weathered stone",drawtype="nodebox",
    tiles={tex("#91998A","#657B60",92)},paramtype="light",
    groups={not_in_creative_inventory=1},diggable=false,drop="",
    node_box={type="fixed",fixed={
        {-0.39,-0.5,-0.31,0.37,-0.16,0.34},
        {-0.27,-0.16,-0.24,0.29,0.34,0.27},
        {-0.16,0.34,-0.13,0.22,0.55,0.16},
    }},
})

-- Ancient masonry and natural cave floor use original procedural textures.
core.register_node("lifecraft_world:ruin_stone",{
    description="Weathered ruin masonry",tiles={tex("#90978A","#657360",96)},
    groups={not_in_creative_inventory=1},diggable=false,drop="",
})
core.register_node("lifecraft_world:cave_floor",{
    description="Natural cave stone",tiles={tex("#777E83","#626A70",97)},
    groups={not_in_creative_inventory=1},diggable=false,drop="",
})
core.register_node("lifecraft_world:cave_crystal",{
    description="Glowing cave crystals",drawtype="nodebox",
    tiles={tex("#85B1B4","#B6D9D3",98)},paramtype="light",light_source=10,
    groups={not_in_creative_inventory=1},diggable=false,drop="",walkable=false,
    node_box={type="fixed",fixed={
        {-0.22,-0.5,-0.22,0.02,0.27,0.02},
        {0.07,-0.5,-0.08,0.30,0.08,0.15},
        {-0.08,-0.5,0.10,0.12,0.16,0.32},
    }},
})

dofile(core.get_modpath("lifecraft_world").."/vegetation_nodes.lua")

-- Town-specific architecture. Full-cube collision is retained for roofs and
-- wall trim; door openings stay empty so existing NPC navigation is unchanged.
for _,color in ipairs({"roof_red","roof_dark"}) do
    local original=core.registered_nodes["lifecraft_world:"..color]
    for _,shape in ipairs({"rise","fall","ridge","eave"}) do
        core.register_node("lifecraft_world:"..color.."_"..shape,{
            description=original.description.." ("..shape..")",drawtype="mesh",
            mesh="lc_town_roof_"..shape..".obj",tiles=original.tiles,
            paramtype="light",walkable=true,diggable=false,
            groups={not_in_creative_inventory=1},
        })
    end
end
local wall_colors={planks={"#B99465","#8E6A45"},plaster={"#E7D9B5","#D4C29D"},stone_brick={"#93978F","#6F746D"}}
local function frame_texture(colors,piece)
    local data={}
    for y=0,31 do for x=0,31 do
        local trim=(piece=="lintel" and y>=23) or (piece=="jamb_left" and x>=25) or (piece=="jamb_right" and x<=6)
        local seam=(x*5+y*3)%29==0
        data[#data+1]=rgba(trim and (seam and "#65462E" or "#9C6D42") or (seam and colors[2] or colors[1]))
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,32,table.concat(data)))
end
for wall,colors in pairs(wall_colors) do
    local original=core.registered_nodes["lifecraft_world:"..wall]
    for _,piece in ipairs({"jamb_left","jamb_right","lintel"}) do
        local base=original.tiles[1]
        local front=frame_texture(colors,piece)
        core.register_node("lifecraft_world:"..wall.."_"..piece,{
            description=original.description.." door trim",
            tiles={base,base,base,base,front,front},
            groups={not_in_creative_inventory=1},diggable=false,
        })
    end
end
-- Layered timber frame and four translucent panes. Keep the original
-- glass node, collision and sunlight behavior for existing worlds.
local function window_texture()
    local data={}
    for y=0,31 do for x=0,31 do
        local edge=math.min(x,y,31-x,31-y)
        local mullion=math.min(math.abs(x-15),math.abs(x-16),math.abs(y-15),math.abs(y-16))
        local color
        if edge==0 then color="#59412EFF"
        elseif edge==1 then color="#C19A68FF"
        elseif edge<=3 then color="#94663FFF"
        elseif edge==4 then color="#654A35FF"
        elseif mullion==0 then color="#A47A50FF"
        elseif mullion==1 then color="#76553BFF"
        else
            local px=(x-5)%16
            local py=(y-5)%16
            if px+py==7 or px+py==8 then color="#E0F1F49A"
            elseif y<15 then color="#B5D7E06B"
            else color="#89B4C374" end
        end
        data[#data+1]=rgba(color)
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,32,table.concat(data)))
end
core.override_item("lifecraft_world:glass",{drawtype="glasslike",tiles={window_texture()},use_texture_alpha="blend"})

-- Outdoor mesh palettes use node units, independent of entity model scaling.
local function mesh_palette(colors)
    local data={}
    for y=1,8 do for i=1,8 do
        local c=colors[i] or colors[#colors]
        for x=1,4 do data[#data+1]=string.char(c[1],c[2],c[3],255) end
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end

local function rgb(hex)
    return {tonumber(hex:sub(2,3),16),tonumber(hex:sub(4,5),16),tonumber(hex:sub(6,7),16)}
end
-- One visible whole-tree canopy; surrounding leaf cells retain the leaf
-- group for harvesting/renewal, but do not obstruct a player's view or movement.
local bark_colors={{118,83,53},{145,105,66},{91,65,45}}
-- Imported upper portions retain the original artist geometry; the existing
-- interactive trunk cells remain the lower portion and harvesting authority.
local cc0_crowns={
    oak={mesh="lc_cc0_oak_small.obj",wood=2,colors={{92,65,48},{122,86,60},{61,106,60},{85,141,69},{121,176,82},{162,201,103}}},
    pine={mesh="lc_cc0_pine_small.obj",wood=0,colors={{44,86,70},{59,113,86},{86,144,106}}},
}
local function canopy_palette(kind,season,a,b,dark)
    local d=cc0_crowns[kind]
    if not d then return "lc_nature_"..kind..".obj",{dark,a,b,bark_colors[1],bark_colors[2],bark_colors[3]} end
    local colors={}
    for i,c in ipairs(d.colors) do
        local target,weight
        if i>d.wood and season>1 then
            target=i==#d.colors and b or a
            weight=season==2 and .20 or season==3 and .70 or .65
        end
        local color={}
        for j=1,3 do color[j]=target and math.floor(c[j]*(1-weight)+target[j]*weight+.5) or c[j] end
        colors[i]=color
    end
    return d.mesh,colors
end
for kind,seasons in pairs(tree_palettes) do
    for season,pair in ipairs(seasons) do
        local a,b=rgb(pair[1]),rgb(pair[2])
        local dark={math.floor(a[1]*.83),math.floor(a[2]*.83),math.floor(a[3]*.83)}
        local filler="lifecraft_world:leaves_"..kind.."_"..season
        core.override_item(filler,{
            drawtype="airlike",walkable=false,pointable=false,buildable_to=false,
            sunlight_propagates=true,
        })
        local mesh,colors=canopy_palette(kind,season,a,b,dark)
        core.register_node("lifecraft_world:crown_"..kind.."_"..season,{
            description=kind.." canopy",drawtype="mesh",mesh=mesh,
            visual_scale=1,tiles={{name=mesh_palette(colors),backface_culling=false}},
            paramtype="light",sunlight_propagates=true,walkable=false,pointable=false,
            diggable=false,groups={leaves=1,snappy=3,not_in_creative_inventory=1},
        })
    end
end
-- Structural timbers retain their previous cube appearance; natural trees
-- use separate tapered sections, preserving the natural trunk group.
for _,part in ipairs({"base","middle","top"}) do
    local box=part=="base" and {-.39,-.5,-.39,.39,.5,.39} or {-.25,-.5,-.25,.25,.5,.25}
    core.register_node("lifecraft_world:tree_trunk_"..part,{
        description="Tree trunk",drawtype="mesh",mesh="lc_nature_trunk_"..part..".obj",
        tiles={{name=mesh_palette({bark_colors[1],bark_colors[1],bark_colors[1],bark_colors[1],bark_colors[2],bark_colors[3]}),backface_culling=false}},
        paramtype="light",walkable=true,collision_box={type="fixed",fixed=box},
        selection_box={type="fixed",fixed=box},diggable=false,
        groups={choppy=2,tree=1,not_in_creative_inventory=1},
    })
end
core.override_item("lifecraft_world:loose_rock",{
    drawtype="mesh",mesh="lc_cc0_rock_small.obj",
    tiles={{name=mesh_palette({{143,139,132},{109,106,103},{178,173,164}}),backface_culling=false}},
    visual_scale=1,
})
-- Adapted CC0 props, retaining the existing node IDs and interactions.
local prop_palettes={
    town_lantern={"street_lamp",{{168,163,154},{255,210,122},{62,63,69},{106,108,116}}},
    town_lantern_off={"street_lamp",{{168,163,154},{105,101,88},{62,63,69},{106,108,116}}},
    town_bench={"bench",{{168,122,79},{196,154,104},{62,63,69}}},
    town_planter={"planter_flowers",{{168,163,154},{189,184,174},{135,104,63},{94,158,69},{69,122,52},{216,80,74},{240,200,80},{229,143,176}}},
}
for name,d in pairs(prop_palettes) do
    local old=core.registered_nodes["lifecraft_world:"..name]
    core.override_item("lifecraft_world:"..name,{drawtype="mesh",mesh="lc_cc0_"..d[1]..".obj",tiles={mesh_palette(d[2])},
        visual_scale=1,collision_box=old.node_box,selection_box=old.selection_box})
end
-- CC0 rooftop details are separate from the structural roof cells.
for _,d in ipairs({
    {"chimney_brick",{{189,184,174},{176,90,68},{143,70,54},{74,68,64}}},
    {"chimney_stone",{{168,163,154},{189,184,174},{133,128,122},{74,68,64}}},
}) do
    local box={type="fixed",fixed={-.33,-.5,-.33,.33,1,.33}}
    core.register_node("lifecraft_world:"..d[1],{
        description=d[1]=="chimney_brick" and "Brick chimney" or "Stone chimney",
        drawtype="mesh",mesh="lc_cc0_"..d[1]..".obj",visual_scale=1,
        tiles={{name=mesh_palette(d[2]),backface_culling=false}},
        paramtype="light",walkable=true,diggable=false,
        collision_box=box,selection_box=box,
        groups={not_in_creative_inventory=1,lc_roof_detail=1},
    })
end
local function gravel_texture()
    local colors={"#B9A58B","#B2A089","#C5B49B","#A8957D"}
    local data={}
    for y=0,31 do for x=0,31 do
        local gx,gy=math.floor(x/3),math.floor(y/2)
        local h=(gx*73+gy*151+gx*gy*7)%37
        local index=h<4 and 4 or h<11 and 3 or h<20 and 2 or 1
        data[#data+1]=rgba(colors[index])
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,32,table.concat(data)))
end
core.override_item("lifecraft_world:road",{tiles={gravel_texture()}})
-- Flat, walkable road surfaces. Both variants drop the original gravel node.
local function path_texture(paved,plaza)
    local data={}
    for y=0,63 do for x=0,63 do
        local c
        if paved then
            local row=math.floor(y/16)
            local u=(x+(row%2)*16)%32
            local v=y%16
            local shade=(math.floor((x+(row%2)*16)/32)*7+row*11)%3
            if plaza then
                local a,b=x%16,y%16
                c=(a==0 or b==0) and "#928674" or (a==1 or b==1) and "#E1D5BB" or (math.floor(x/16)+math.floor(y/16))%2==0 and "#C8B99D" or "#B9AB90"
            elseif u==0 or v==0 then c="#777B74"
            elseif u==1 or v==1 then c="#B8B9AA"
            else c=({"#A3A79D","#989D94","#ADB0A5"})[shade+1] end
        else
            local noise=math.sin(x*math.pi/8)*math.cos(y*math.pi/16)
            local speck=(x*37+y*53+x*y*3)%97
            c=speck<4 and "#A88C67" or noise>.35 and "#C1A17A" or noise<-.35 and "#B49670" or "#BCA07A"
        end
        data[#data+1]=rgba(c)
    end end
    return "[png:"..core.encode_base64(core.encode_png(64,64,table.concat(data)))
end
for _,v in ipairs({{"road_rural","Packed earth path",false},{"road_paved","Town cobblestone",true}}) do
    core.register_node("lifecraft_world:"..v[1],{
        description=v[2],tiles={path_texture(v[3])},groups={crumbly=2,not_in_creative_inventory=1},
        drop="lifecraft_world:road",
    })
end

-- Original seamless surface textures and animated water. Water source/flow
-- names, collision, drowning, and liquid behavior remain unchanged.
-- Low-contrast continuous periodic surface noise: no 2x2 pixel patches.
local function smooth_surface(base,amplitude,edge)
    local data={}
    local tau=math.pi*2
    for y=0,63 do for x=0,63 do
        local u,v=x/64*tau,y/64*tau
        local noise=.43*math.sin(2*u+v)+.25*math.cos(u-3*v)+.19*math.sin(5*u+3*v)+.13*math.cos(9*u-7*v)
        local c=base
        if edge then
            local f=10+2.4*math.sin(u*2)+1.2*math.cos(u*5)
            local a=math.max(0,math.min(1,(f-y+1)/3))
            c={}
            for i=1,3 do c[i]=base[i]*(1-a)+edge[i]*a end
        end
        local rgb={}
        for i=1,3 do rgb[i]=math.floor(math.max(0,math.min(255,c[i]+noise*amplitude))+.5) end
        data[#data+1]=string.char(rgb[1],rgb[2],rgb[3],255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(64,64,table.concat(data)))
end
local palettes={grass={117,163,81},dirt={151,111,76},sand={227,205,153},
    sand_wet={194,175,130},sand_pebbles={216,195,145},stone={133,138,132}}
local function natural_texture(kind) return smooth_surface(palettes[kind],kind=="grass" and 8 or 10) end
local grass_top=natural_texture("grass")
local soil_top=natural_texture("dirt")
core.override_item("lifecraft_world:grass",{tiles={grass_top,soil_top,smooth_surface(palettes.dirt,9,palettes.grass)}})
core.override_item("lifecraft_world:dirt",{tiles={soil_top}})
core.override_item("lifecraft_world:stone",{tiles={natural_texture("stone")}})
core.override_item("lifecraft_world:sand",{tiles={natural_texture("sand")}})
for _,variant in ipairs({"sand_wet","sand_pebbles"}) do
    core.register_node("lifecraft_world:"..variant,{
        description=variant=="sand_wet" and "Wet sand" or "Pebbly sand",
        tiles={natural_texture(variant)},groups={crumbly=2,not_in_creative_inventory=1},
        drop="lifecraft_world:sand",
    })
end
core.register_node("lifecraft_world:plaza_paving",{
    description="Town square sandstone tiles",
    tiles={path_texture(true,true)},groups={crumbly=2,not_in_creative_inventory=1},
    drop="lifecraft_world:road",
})
local function water_animation()
    local data={}
    for frame=0,7 do
        local phase=frame*math.pi/4
        for y=0,31 do for x=0,31 do
            local a=2*math.pi*x/32
            local b=2*math.pi*y/32
            local wave=math.sin(a*2+b+phase)*.55+math.sin(b*2-a-phase)*.35
            local gleam=math.sin(a+b*2+phase)*.5+math.sin(a*3-b-phase)*.5
            local color
            if wave>.67 then color="#82C0D2B5"
            elseif gleam>.86 then color="#A0D0DBB8"
            elseif wave<-.52 then color="#498AAEB5"
            else color="#5A9EBDB5" end
            data[#data+1]=rgba(color)
        end end
    end
    return "[png:"..core.encode_base64(core.encode_png(32,256,table.concat(data)))
end
local wave_texture=water_animation()
local function water_tile(cull)
    return {name=wave_texture,backface_culling=cull,animation={type="vertical_frames",aspect_w=32,aspect_h=32,length=3.2}}
end
core.override_item("lifecraft_world:water",{tiles={water_tile(false)},special_tiles={water_tile(false)}})
core.override_item("lifecraft_world:water_flowing",{tiles={water_tile(false)},special_tiles={water_tile(false),water_tile(true)}})
