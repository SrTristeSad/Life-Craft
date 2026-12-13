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
    walkable=false, pointable=false, diggable=false, buildable_to=true,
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
    sunlight_propagates=true, walkable=false, pointable=false, diggable=false,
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
