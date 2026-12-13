-- Crossed-plane sprites authored procedurally, with transparent backgrounds.
local G=dofile(core.get_modpath("lifecraft_world").."/vegetation_layout.lua")
local prefix="lifecraft_world:"
local palettes={
    {{71,119,52},{111,165,74},{161,193,101},{243,206,95},{248,224,177}},
    {{66,113,48},{99,151,59},{150,179,82},{239,164,90},{248,207,131}},
    {{117,101,49},{153,133,63},{188,161,82},{209,126,58},{232,182,106}},
    {{116,128,115},{151,165,145},{190,205,188},{214,228,222},{235,241,237}},
}
local function make_texture(kind,season)
    local pixels,c={},palettes[season]
    local function pixel(x,y,col)
        if x>=0 and x<16 and y>=0 and y<16 then pixels[y*16+x]=c[col] end
    end
    local function line(x1,y1,x2,y2,col)
        local steps=math.max(math.abs(x2-x1),math.abs(y2-y1))
        if steps==0 then pixel(x1,y1,col); return end
        for i=0,steps do pixel(math.floor(x1+(x2-x1)*i/steps+.5),math.floor(y1+(y2-y1)*i/steps+.5),col) end
    end
    local function oval(cx,cy,rx,ry,col)
        for y=cy-ry,cy+ry do for x=cx-rx,cx+rx do
            if ((x-cx)/rx)^2+((y-cy)/ry)^2<=1 then pixel(x,y,col) end
        end end
    end
    if kind=="shrub" then
        line(7,15,7,6,1); line(9,15,11,8,1)
        oval(5,11,4,3,1); oval(10,10,5,4,2); oval(7,7,4,4,2)
        oval(4,8,2,2,3); oval(10,6,3,2,3); oval(11,12,3,2,1)
        if season==2 or season==3 then pixel(4,9,4);pixel(11,7,4);pixel(9,11,4) end
        if season==4 then line(3,6,10,4,5);line(10,6,14,8,5) end
    elseif kind=="fern" then
        for _,side in ipairs({-1,1}) do
            line(8,15,8+side*5,4,1)
            for j=0,3 do
                local x,y=8+side*(j+1),13-j*2
                line(x,y,x+side*3,y-1,2); line(x,y,x-side*2,y-2,3)
            end
        end
        line(8,15,8,3,2); line(8,9,6,6,3);line(8,7,10,4,3)
    elseif kind=="meadow_flower" then
        for _,s in ipairs({{4,6},{8,3},{12,8}}) do
            local x,y=s[1],s[2]
            line(8,15,x,y,2); line(x,12,x-2,10,3)
            if season~=4 then
                pixel(x-1,y,4);pixel(x+1,y,4);pixel(x,y-1,4);pixel(x,y+1,4);pixel(x,y,5)
            else pixel(x,y,3) end
        end
    else
        local tall=kind=="reed"
        for _,s in ipairs({{3,5},{6,2},{10,4},{13,7},{8,0}}) do
            local x,y=s[1],s[2]+(tall and 0 or 4)
            line(8,15,x,y,kind=="dune_grass" and 3 or 2)
            line(7,14,x-1,y+2,1)
            if tall then line(x,y,x,y+2,4) end
        end
    end
    local rgba={}
    for y=0,15 do for x=0,15 do
        local v=pixels[y*16+x]
        rgba[#rgba+1]=v and string.char(v[1],v[2],v[3],255) or string.char(0,0,0,0)
    end end
    return "[png:"..core.encode_base64(core.encode_png(16,16,table.concat(rgba)))
end
local function mesh_palette(colors)
    local data={}
    for y=1,8 do for i=1,8 do
        local c=colors[i] or colors[#colors]
        for x=1,4 do data[#data+1]=string.char(c[1],c[2],c[3],255) end
    end end
    return "[png:"..core.encode_base64(core.encode_png(32,8,table.concat(data)))
end
for _,kind in ipairs(G.kinds) do for season=1,4 do
    local tex=make_texture(kind,season)
    core.register_node(prefix..G.name(kind,season),{
        description=G.labels[kind],drawtype="mesh",mesh="lc_outdoor_"..kind..".obj",tiles={{name=mesh_palette(palettes[season]),backface_culling=false}},
        inventory_image=tex,visual_scale=1,
        use_texture_alpha="clip",paramtype="light",sunlight_propagates=true,
        walkable=false,buildable_to=true,diggable=true,pointable=true,drop="",
        groups={dig_immediate=3,lc_wild_vegetation=1,not_in_creative_inventory=1},
        selection_box={type="fixed",fixed={-.36,-.5,-.36,.36,kind=="reed" and .6 or .32,.36}},
    })
end end
