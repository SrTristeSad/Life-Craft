-- Temporary non-diggable event displays. The original terrain remains intact.
local function tile(r,g,b,accent)
    local data={}
    for y=0,15 do for x=0,15 do
        local shade=accent and ((x+y)%8<2) and 24 or 0
        data[#data+1]=string.char(math.min(255,r+shade),math.min(255,g+shade),math.min(255,b+shade),255)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(data)))
end
local wood=tile(143,106,69,true)
local palettes={{129,170,103},{223,170,79},{186,100,64},{120,158,195}}
for i,c in ipairs(palettes) do
    local cloth=tile(c[1],c[2],c[3],true)
    local function register(kind,label,boxes)
        core.register_node("lifecraft_npcs:festival_"..kind.."_"..i,{
            description=label,drawtype="nodebox",tiles={cloth,wood,cloth},
            node_box={type="fixed",fixed=boxes},
            collision_box={type="fixed",fixed=boxes},
            selection_box={type="fixed",fixed=boxes},
            paramtype="light",diggable=false,drop="",
            groups={lc_festival_fixture=1,not_in_creative_inventory=1},
        })
    end
    register("stall","Festival display stall",{
        {-0.46,-0.5,-0.38,-0.32,1.28,-0.25},
        {0.32,-0.5,-0.38,0.46,1.28,-0.25},
        {-0.46,-0.5,0.25,-0.32,1.28,0.38},
        {0.32,-0.5,0.25,0.46,1.28,0.38},
        {-0.49,-0.08,-0.43,0.49,0.09,0.43},
        {-0.32,0.09,-0.22,-0.08,0.28,0.20},
        {0.06,0.09,-0.20,0.32,0.23,0.24},
        {-0.50,1.22,-0.50,0.50,1.37,0.50},
        {-0.50,1.10,-0.50,0.50,1.22,-0.38},
    })
    register("banner","Festival banner",{
        {-0.21,-0.5,-0.21,0.21,-0.35,0.21},
        {-0.055,-0.35,-0.055,0.055,1.29,0.055},
        {-0.39,1.20,-0.08,0.39,1.32,0.08},
        {-0.34,0.60,-0.045,0.34,1.20,0.045},
        {-0.23,0.43,-0.045,0.23,0.60,0.045},
    })
end
