-- Original character palettes; preserve the cast's established base colors.
local V={}
V.profiles={
    mira={pants={82,99,75},apron={229,216,177},accent={164,102,64},iris={91,118,72}},
    bram={pants={74,76,81},apron={92,63,45},accent={173,110,63},iris={105,73,49}},
    elin={pants={133,158,151},apron={232,233,212},accent={85,144,131},iris={94,135,152}},
    rowan={pants={69,75,95},apron={59,83,107},accent={171,88,66},iris={105,77,54}},
    ada={pants={66,95,108},apron={74,108,125},accent={209,168,87},iris={93,70,47}},
}
-- Material finishes per profession, independent of rig and UV slot count.
V.finishes={
    mira={leather={115,79,48},sole={62,48,38},metal={218,176,97},cloth={235,223,190}},
    bram={leather={72,53,40},sole={42,39,37},metal={170,165,148},cloth={96,69,49}},
    elin={leather={113,91,68},sole={78,73,64},metal={192,204,189},cloth={238,241,225}},
    rowan={leather={93,56,38},sole={52,40,35},metal={219,163,84},cloth={63,87,112}},
    ada={leather={126,83,46},sole={62,49,37},metal={194,176,129},cloth={76,110,132}},
}
local function mix(a,b,t)
    local c={}
    for i=1,3 do c[i]=math.floor(a[i]*(1-t)+b[i]*t+.5) end
    return c
end
function V.palette(id,v)
    local p=assert(V.profiles[id])
    local f=assert(V.finishes[id])
    return {v.skin,v.shirt,p.pants,v.hair,f.leather,{37,30,29},{245,236,213},f.metal,
        mix(v.skin,{206,112,107},.23),mix(v.shirt,{60,48,42},.25),mix(v.hair,{224,183,132},.23),
        f.cloth,p.accent,f.sole,p.iris,{255,251,238}}
end
-- Keep the UV sample at the centre of each swatch unchanged; optional
-- edge shading reduces bleeding between neighboring material slots.
function V.pixel(colors,x,y)
    local slot=math.floor(x/8)+1
    local c=assert(colors[slot])
    -- Extrude the nearest swatch color to its edge. No cross-slot mixing.
    return c[1],c[2],c[3],255
end
return V
