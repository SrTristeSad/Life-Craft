local F={}
F.qualities={"normal","silver","gold"}
F.multiplier={normal=100,silver=125,gold=150}
function F.quality(level,fertilizer,roll)
    level=math.max(0,math.min(10,level))
    local bonus=fertilizer and 0.12 or 0
    local gold=0.02+level*0.018+bonus
    local silver=0.10+level*0.025+bonus
    if roll<gold then return "gold" end
    if roll<gold+silver then return "silver" end
    return "normal"
end
function F.price(base,quality) return math.floor(base*(F.multiplier[quality] or 100)/100) end
function F.item(key,quality) return quality=="normal" and key or key.."_"..quality end
function F.split(key)
    local crop,q=key:match("^([a-z]+)_([a-z]+)$")
    if q=="silver" or q=="gold" then return crop,q end
    return key,"normal"
end
F.sprinklers={
    sprinkler={radius=1,cross=true},
    quality_sprinkler={radius=1,cross=false},
}
function F.covers(key,dx,dz)
    local s=F.sprinklers[key]
    if not s or (dx==0 and dz==0) then return false end
    if s.cross then return math.abs(dx)+math.abs(dz)==1 end
    return math.max(math.abs(dx),math.abs(dz))<=s.radius
end
function F.regrow(crop) return crop.regrow or nil end
F.apple={days=28,season=3,price=100,seed_price=2000}
function F.apple_ready(planted,last,day,season)
    return planted>0 and day-planted>=F.apple.days and season==F.apple.season and last~=day
end
function F.crop_status(label,progress,target,watered,fertilized)
    local remaining=math.max(0,target-progress)
    local status=remaining==0 and "Ready to harvest" or (remaining.." growth day"..(remaining==1 and "" or "s").." remaining")
    return label.." | "..status.." | "..(watered and "Watered today" or "Dry today")..(fertilized and " | Fertilized" or "")
end
return F
