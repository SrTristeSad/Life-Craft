local R={seasons={"Spring","Summer","Autumn","Winter"},max_energy=270,step_seconds=7}
R.crops={
    turnip={label="Turnip",days=4,season=1,color="#F1D8C5"},
    potato={label="Potato",days=6,season=1,color="#C6A46D"},
    tomato={label="Tomato",days=5,regrow=3,season=2,color="#D84E3D"},
    tulip={label="Tulip",days=6,season=1,color="#DC6590",flower=true},
    sunflower={label="Sunflower",days=8,season=2,color="#F1CA49",flower=true},
    blueberry={label="Blueberry",days=8,regrow=4,season=2,color="#5B76BC"},
    cranberry={label="Cranberry",days=7,regrow=5,season=3,color="#A92C47"},
    pumpkin={label="Pumpkin",days=8,season=3,color="#E69432"},
}
function R.date(day)
    local n=math.max(0,day-1)
    return math.floor(n/112)+1,math.floor(n/28)%4+1,n%28+1
end
function R.time(minute)
    local m=minute%1440
    return string.format("%02d:%02d",math.floor(m/60),m%60)
end
function R.tick(day,minute)
    minute=minute+10
    if minute>=1560 then return day+1,360,true end
    return day,minute,false
end
-- Only a watered previous day can contribute one growth day.
-- No phantom growth from time spent unloaded or multiple visits.
function R.advance(crop,progress,processed,watered,day,rained,greenhouse)
    local _,season=R.date(day)
    if not greenhouse and (season~=crop.season or (processed>0 and math.floor((processed-1)/28)~=math.floor((day-1)/28))) then return progress,day,false end
    if day>processed then
        for d=math.max(1,processed),day-1 do
            if progress>=crop.days then break end
            if watered==d or (rained and rained(d)) then progress=math.min(crop.days,progress+1) end
        end
        processed=day
    end
    return progress,processed,true
end
function R.stage(crop,progress)
    if progress>=crop.days then return 4 end
    return math.min(3,1+math.floor(3*progress/crop.days))
end
return R
