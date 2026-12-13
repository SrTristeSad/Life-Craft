-- Original visual assets; no gameplay values or item IDs live here.
local V={}
V.order={"turnip","potato","tomato","pumpkin","tulip","sunflower","blueberry","cranberry"}
local colors={
    turnip={{232,213,185},{253,239,212},{177,149,165},{214,157,192}},
    potato={{183,146,90},{220,183,113},{112,153,70},{216,192,235}},
    tomato={{198,55,44},{235,90,64},{126,163,72},{239,205,89}},
    pumpkin={{222,121,40},{247,164,55},{103,153,58},{244,198,76}},
    tulip={{204,76,121},{241,126,160},{115,157,73},{210,96,143}},
    sunflower={{243,194,46},{255,223,83},{113,150,61},{245,216,93}},
    blueberry={{77,96,177},{139,158,219},{115,160,77},{236,227,209}},
    cranberry={{170,42,66},{219,81,104},{120,157,69},{234,198,206}},
    apple={{191,54,49},{240,104,79},{108,153,66},{240,225,207}},
    withered={{139,111,65},{164,142,87},{117,103,64},{141,120,74}},
}
local textures,icons={},{}
local function png(w,h,data)
    return "[png:"..core.encode_base64(core.encode_png(w,h,table.concat(data)))
end
function V.texture(key)
    if textures[key] then return textures[key] end
    local c=assert(colors[key])
    local foliage=key=="withered" and {{123,101,58},{109,90,51},{154,131,69},{175,149,83}}
        or {{79,122,52},{56,103,51},{87,157,66},{131,184,78}}
    local palette={foliage[1],foliage[2],foliage[3],foliage[4],c[1],c[2],c[3],c[4],{114,82,43},{115,77,46}}
    local pixels={}
    for y=0,7 do for x=0,79 do
        local p=palette[math.floor(x/8)+1]
        pixels[#pixels+1]=string.char(p[1],p[2],p[3],255)
    end end
    textures[key]=png(80,8,pixels)
    return textures[key]
end
function V.mesh(key,stage)
    return "lc_crop_"..key..(stage and "_"..stage or "")..".obj"
end
-- Original 24x24 icons with natural product colors and quality corner marks.
function V.icon(key,quality,seed)
    quality=quality or "normal"
    local cache=key..":"..quality..":"..tostring(seed==true)
    if icons[cache] then return icons[cache] end
    local c=assert(colors[key])
    local p={}
    local green,darkgreen,brown={81,151,69},{52,108,53},{114,80,44}
    local function set(x,y,col)
        if x>=0 and x<24 and y>=0 and y<24 then p[y*24+x]=col end
    end
    local function ellipse(cx,cy,rx,ry,col)
        for y=math.floor(cy-ry),math.ceil(cy+ry) do for x=math.floor(cx-rx),math.ceil(cx+rx) do
            if ((x-cx)/rx)^2+((y-cy)/ry)^2<=1 then set(x,y,col) end
        end end
    end
    local function line(x1,y1,x2,y2,col)
        local n=math.max(math.abs(x2-x1),math.abs(y2-y1))
        if n==0 then set(x1,y1,col); return end
        for i=0,n do set(math.floor(x1+(x2-x1)*i/n+.5),math.floor(y1+(y2-y1)*i/n+.5),col) end
    end
    local function rect(x1,y1,x2,y2,col)
        for y=y1,y2 do for x=x1,x2 do set(x,y,col) end end
    end
    local function shine(x,y,rx,ry) ellipse(x,y,rx,ry,c[2]) end
    if seed then
        rect(5,3,18,21,{113,83,54});rect(6,4,17,20,{219,192,146})
        rect(7,5,16,7,c[1]);ellipse(10,13,2.4,3,brown);ellipse(14,15,2.1,2.8,brown);rect(7,18,16,19,c[2])
    elseif key=="turnip" then
        ellipse(12,14,7,6,c[1]);shine(9,12,3,2);line(12,19,12,22,c[1])
        ellipse(9,5,2.6,4,green);ellipse(15,5,2.6,4,darkgreen);line(12,9,9,3,green);line(12,9,15,3,green)
    elseif key=="potato" then
        ellipse(11,13,8,6,c[1]);ellipse(15,16,5,3,c[1]);shine(8,10,3,2)
        for _,q in ipairs({{7,13},{12,16},{15,10}}) do set(q[1],q[2],brown) end
    elseif key=="pumpkin" then
        ellipse(12,14,9,7,c[1]);ellipse(12,14,5,7,c[2]);ellipse(12,14,3,7,c[1])
        line(7,9,7,19,c[2]);line(17,9,17,19,c[2]);rect(11,4,13,8,brown);ellipse(16,5,4,1.6,green)
    elseif key=="tomato" or key=="apple" then
        ellipse(9,13,5.8,7,c[1]);ellipse(15,13,5.8,7,c[1]);ellipse(12,16,7,4,c[1]);shine(8,10,2,3)
        if key=="tomato" then
            for _,q in ipairs({{6,7},{18,7},{9,11},{15,11}}) do line(12,7,q[1],q[2],darkgreen) end
        else line(12,8,13,3,brown);ellipse(16,5,4,2,green) end
    elseif key=="tulip" then
        line(12,9,12,22,green);ellipse(9,16,2,5,green);ellipse(15,17,2,4,darkgreen)
        ellipse(12,7,6,5,c[1]);ellipse(8,5,2.4,4,c[2]);ellipse(15,5,3,4,c[1]);ellipse(12,7,2.4,4,c[2])
    elseif key=="sunflower" then
        line(12,11,12,22,green);ellipse(8,17,4,2,green);ellipse(16,19,4,2,darkgreen)
        for i=0,9 do local a=i*math.pi/5;ellipse(12+5.5*math.cos(a),9+5.5*math.sin(a),2.6,2.6,c[1]) end
        ellipse(12,9,4,4,brown);ellipse(11,8,2,2,{157,116,54})
    else
        line(12,4,8,16,green);ellipse(15,5,4,2,green)
        for _,q in ipairs({{8,10},{15,10},{11,15},{17,16},{6,17}}) do
            ellipse(q[1],q[2],3.6,3.4,c[1]);ellipse(q[1]-1,q[2]-1,1.3,1.1,c[2])
        end
    end
    if not seed and (quality=="silver" or quality=="gold") then
        local col=quality=="gold" and {249,204,67} or {199,219,232}
        ellipse(19,19,4.5,4.5,{68,66,58})
        line(19,16,19,22,col);line(16,19,22,19,col);ellipse(19,19,1.8,1.8,col)
    end
    local data={}
    for y=0,23 do for x=0,23 do
        local a=p[y*24+x]
        data[#data+1]=a and string.char(a[1],a[2],a[3],255) or string.char(0,0,0,0)
    end end
    icons[cache]=png(24,24,data)
    return icons[cache]
end
return V
