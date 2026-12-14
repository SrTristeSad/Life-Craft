-- Original character palettes; preserve the cast's established base colors.
local V={}
V.profiles={
    mira={pants={82,99,75},apron={229,216,177},accent={164,102,64},iris={91,118,72}},
    bram={pants={74,76,81},apron={92,63,45},accent={173,110,63},iris={105,73,49}},
    elin={pants={133,158,151},apron={232,233,212},accent={85,144,131},iris={94,135,152}},
    rowan={pants={69,75,95},apron={59,83,107},accent={171,88,66},iris={105,77,54}},
    ada={pants={66,95,108},apron={74,108,125},accent={209,168,87},iris={93,70,47}},
}
local function mix(a,b,t)
    local c={}
    for i=1,3 do c[i]=math.floor(a[i]*(1-t)+b[i]*t+.5) end
    return c
end
function V.palette(id,v)
    local p=assert(V.profiles[id])
    return {v.skin,v.shirt,p.pants,v.hair,{93,64,45},{37,30,29},{245,236,213},{212,165,78},
        mix(v.skin,{206,112,107},.23),mix(v.shirt,{60,48,42},.25),mix(v.hair,{224,183,132},.23),
        p.apron,p.accent,{55,48,42},p.iris,{255,251,238}}
end
return V
