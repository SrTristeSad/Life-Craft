-- Rest is shared across all benches, not a refill for every individual object.
local G={daily_limit=30,rest_amount=3,rest_interval=2,bird_limit=6}
function G.used(raw,saved_day,day)
    if saved_day~=day then return 0 end
    return math.max(0,math.min(G.daily_limit,math.floor(tonumber(raw) or 0)))
end
function G.recovery(used,energy,maximum)
    return math.max(0,math.min(G.rest_amount,G.daily_limit-used,maximum-energy))
end
function G.birds_available(minute,weather)
    local m=minute%1440
    return weather=="sun" and m>=360 and m<1080
end
function G.stand_control(controls)
    return controls.sneak or controls.jump or controls.up or controls.down or controls.left or controls.right or false
end
-- Prefer the open side (opposite the backrest), then either end of the bench.
function G.exit_offsets(dir)
    local x,z=dir.x,dir.z
    local out={{-x,-z},{-z,x},{z,-x},{x,z}}
    for r=2,3 do
        for dz=-r,r do for dx=-r,r do
            if math.max(math.abs(dx),math.abs(dz))==r then out[#out+1]={dx,dz} end
        end end
    end
    return out
end
return G
