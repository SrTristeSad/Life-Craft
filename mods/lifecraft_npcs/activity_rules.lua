local A={}
local M=dofile((core and core.get_modpath("lifecraft_world") or "mods/lifecraft_world").."/layout.lua")
local floor_override=...
local town_y=(floor_override or M.plot_floor("town"))+1
A.frames={idle={x=1,y=20},walk={x=21,y=40},work={x=41,y=60},talk={x=61,y=80},sit={x=81,y=100},sleep={x=101,y=120},eat={x=121,y=140}}
A.speed={idle=12,walk=30,work=24,talk=20,sit=12,sleep=10,eat=12}
A.social_duration=5
A.social_radius=6.5
-- Separate work mesh only while the occupational animation plays.
function A.mesh(id,mode)
    local suffix=mode=="work" and "_work" or (mode=="eat" and A.meal_tables[id] and "_meal" or "")
    return "lc_"..id..suffix..".b3d"
end
-- Each plaza bench has a distinct reserved approach, never a path through furniture.
A.benches={mira={x=64,y=town_y,z=62},bram={x=64,y=town_y,z=65},
    elin={x=84,y=town_y,z=63},ada={x=84,y=town_y,z=66}}
-- Reserved indoor chairs for all five residents.
A.chairs={mira={x=44,y=town_y,z=82},bram={x=96,y=town_y,z=82},
    elin={x=89,y=town_y,z=44},rowan={x=104,y=town_y,z=44},ada={x=126,y=town_y,z=48}}
A.meal_tables={mira={x=43,y=town_y,z=82},bram={x=95,y=town_y,z=82},rowan={x=105,y=town_y,z=44},elin={x=88,y=town_y,z=44},ada={x=125,y=town_y,z=48}}
function A.seat(id,state,target,leisure,home)
    local b,kind
    if state=="Relaxing" and target.x==leisure.x and target.z==leisure.z then
        b,kind=A.benches[id],"town_bench"
    elseif home and (state=="Staying indoors" or state=="Resting indoors" or (state=="Eating breakfast" and A.meal_tables[id]))
        and target.x==home.x and target.z==home.z then
        b,kind=A.chairs[id],"dining_chair"
    end
    if not b then return end
    return b,{x=b.x,y=b.y,z=b.z-1},kind
end
function A.seat_position(b,kind)
    -- Chair surface is 0.06 node units lower than the public bench.
    return {x=b.x,y=b.y+(kind=="dining_chair" and -.04 or .02),z=b.z-.08}
end
-- Home is an existing free cell beside the personal bed.
-- Only the nighttime schedule can select a bed.
function A.sleep(state,target,home,bed)
    if state~="At home" or not bed or target.x~=home.x or target.z~=home.z then return end
    if math.abs(home.x-bed.x)~=1 or home.z~=bed.z or home.y~=bed.y then return end
    return bed,home,bed.node
end
function A.sleep_position(b)
    -- Head towards the positive-Z pillow; keep the back above the mattress.
    return {x=b.x,y=b.y+.24,z=b.z-.94}
end
function A.animation(status)
    if status=="Walking" then return "walk" end
    if status=="Working" then return "work" end
    if status=="Talking" or (type(status)=="string" and status:match("^Chatting with ")) then return "talk" end
    return "idle"
end
function A.social(status)
    return status=="Relaxing" or status=="Morning walk" or status=="At the festival"
end
function A.key(a,b)
    if type(a)~="string" or type(b)~="string" or a==b then return end
    if b<a then a,b=b,a end
    return a..":"..b
end
function A.can_meet(memory,a,b,day,status_a,status_b,distance)
    local k=A.key(a,b)
    return k and A.social(status_a) and A.social(status_b) and distance<=A.social_radius
        and (not memory[k] or memory[k].day~=day) or false
end
function A.record(memory,a,b,day)
    local k=A.key(a,b)
    if not k or (memory[k] and memory[k].day==day) then return false end
    memory[k]={day=day,count=(memory[k] and memory[k].count or 0)+1}
    return true
end
return A
