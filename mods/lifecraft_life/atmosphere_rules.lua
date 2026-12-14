-- Pure presentation presets. None changes time, weather, or simulation.
local A={}
A.profiles={
    low={saturation=1,shadow=0,bloom=0,cloud_thickness=0,particles=.45},
    normal={saturation=1.04,shadow=.34,bloom=.035,cloud_thickness=10,particles=1},
    high={saturation=1.08,shadow=.48,bloom=.055,cloud_thickness=16,particles=1},
}
A.weather={
    sun={density=.30,cloud="#FFF0DDE5",ambient="#A8AFC7",fog="#00000000",distance=-1},
    rain={density=.78,cloud="#AEBBC8EF",ambient="#747D8C",fog="#00000000",distance=100},
    storm={density=.94,cloud="#8994A7F5",ambient="#555E75",fog="#00000000",distance=72},
    snow={density=.70,cloud="#DDE5ECEF",ambient="#A1ACBB",fog="#00000000",distance=96},
}
local skies={
    {day_sky="#83BDE3",day_horizon="#DCE6DE",dawn_sky="#C69BA7",dawn_horizon="#F3C38D"},
    {day_sky="#78B8E0",day_horizon="#D9E7D9",dawn_sky="#D99B9D",dawn_horizon="#F6CA91"},
    {day_sky="#8BAFCF",day_horizon="#E3D8BE",dawn_sky="#C49392",dawn_horizon="#EDBA83"},
    {day_sky="#A4C4D9",day_horizon="#E3E9ED",dawn_sky="#B6A3BA",dawn_horizon="#E4BCC0"},
}
function A.profile(name)
    if name=="off" or A.profiles[name] then return name end
    return "normal"
end
function A.scene(profile,season,weather,underground)
    profile=A.profile(profile)
    if profile=="off" then return nil end
    local p=A.profiles[profile]
    local w=A.weather[weather] or A.weather.sun
    local base=skies[season] or skies[1]
    local colors={
        day_sky=base.day_sky,day_horizon=base.day_horizon,
        dawn_sky=base.dawn_sky,dawn_horizon=base.dawn_horizon,
        night_sky="#28385C",night_horizon="#435478",indoors="#626872",
        fog_sun_tint="#E5B681",fog_moon_tint="#8298BD",fog_tint_type="custom",
    }
    if weather~="sun" and A.weather[weather] then
        colors.day_sky=weather=="storm" and "#8999AB" or "#B3C5D0"
        colors.day_horizon=weather=="storm" and "#ABB4C1" or "#D3DDE0"
        colors.dawn_sky="#AFA4B3"; colors.dawn_horizon="#C7BDB9"
    end
    local shadow=underground and 0 or p.shadow*(weather=="sun" and 1 or .35)
    return {
        sky={type="regular",clouds=not underground,sky_color=colors,
            fog={fog_distance=underground and -1 or w.distance,fog_start=underground and -1 or w.distance<0 and -1 or .62,fog_color=w.fog}},
        cloud={density=w.density,color=w.cloud,ambient=w.ambient,height=92,thickness=p.cloud_thickness,speed={x=1.2,z=-.5}},
        sun={visible=weather=="sun" and not underground,scale=1.08,sunrise_visible=weather=="sun" and not underground},
        moon={visible=weather=="sun" and not underground,scale=.92},
        stars={visible=weather=="sun" and not underground,count=650,star_color="#E7EBFF9C",scale=.85,star_seed=31415},
        lighting={saturation=p.saturation,shadows={intensity=shadow,tint={r=45,g=51,b=71}},bloom={intensity=underground and 0 or p.bloom},
            volumetric_light={strength=0}},
    }
end
function A.particle_factor(profile)
    local p=A.profiles[A.profile(profile)]
    return p and p.particles or 1
end
return A
