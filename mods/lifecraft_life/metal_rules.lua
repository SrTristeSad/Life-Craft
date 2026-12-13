local M={}
M.order={"copper","iron","gold"}
M.metals={copper={minutes=30,price=60,fee=2000},iron={minutes=120,price=120,fee=5000},gold={minutes=300,price=250,fee=10000}}
M.tools={"axe","pickaxe","hoe","watering_can"}
M.labels={axe="Axe",pickaxe="Pickaxe",hoe="Hoe",watering_can="Watering can"}
function M.tier(n) return math.max(0,math.min(3,math.floor(tonumber(n) or 0))) end
function M.next_upgrade(tier)
    local metal=M.order[M.tier(tier)+1]
    if metal then return metal,M.metals[metal].fee end
end
function M.cost(base,tier) return math.max(1,base-M.tier(tier)) end
function M.yield(base,tier) return base+math.floor((M.tier(tier)+1)/2) end
function M.stamp(day,minute) return (day-1)*1200+minute-360 end
function M.finish(day,minute,metal)
    return M.stamp(day,minute)+M.metals[metal].minutes
end
function M.ready(job,day,minute)
    return job and M.stamp(day,minute)>=job.finish
end
function M.upgrade_ready(job,day) return job and day>=job.due end
return M
