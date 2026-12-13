local M={}
M.pages={
 {"ancient_coin","pottery_shard","stone_tablet","old_brooch","fossil","carved_bone"},
 {"quartz","amethyst","ruby","emerald"},
}
M.artifacts={
 ancient_coin={label="Ancient coin",color={190,158,77},note="A worn coin from an earlier settlement."},
 pottery_shard={label="Pottery shard",color={177,106,69},note="A fragment of a decorated clay vessel."},
 stone_tablet={label="Stone tablet",color={127,144,151},note="Its markings are too weathered to read."},
 old_brooch={label="Old brooch",color={184,127,168},note="A small ornament with a tarnished clasp."},
 fossil={label="Fossil",color={210,194,159},note="A trace of life from before the valley."},
 carved_bone={label="Carved bone",color={226,218,190},note="A carefully shaped piece of bone."},
}
M.gems={quartz=true,amethyst=true,ruby=true,emerald=true}
M.thresholds={{count=3,gold=300},{count=6,gold=750},{count=10,gold=2000}}
function M.valid(key) return M.artifacts[key]~=nil or M.gems[key]==true end
function M.new() return {found={},donated={},claimed={}} end
function M.discover(s,key)
    if not M.valid(key) or s.found[key] then return false end
    s.found[key]=true
    return true
end
function M.count(s,field)
    local n=0
    for _,page in ipairs(M.pages) do for _,key in ipairs(page) do
        if s[field][key] then n=n+1 end
    end end
    return n
end
function M.donate(s,key)
    if not M.valid(key) or s.donated[key] then return false end
    M.discover(s,key)
    s.donated[key]=true
    return true
end
function M.rewards(s)
    local gold=0
    local n=M.count(s,"donated")
    for _,r in ipairs(M.thresholds) do
        local k=tostring(r.count)
        if n>=r.count and not s.claimed[k] then
            s.claimed[k]=true; gold=gold+r.gold
        end
    end
    return gold
end
local pools={dig={"ancient_coin","pottery_shard","old_brooch","carved_bone"},mine={"stone_tablet","fossil","carved_bone"},fish={"ancient_coin","old_brooch","pottery_shard"},gather={"pottery_shard","ancient_coin","carved_bone"}}
function M.find(source,roll)
    local pool=pools[source]
    local chance=({dig=1,mine=0.04,fish=0.05,gather=0.025})[source]
    if not pool or roll<0 or roll>=chance then return end
    return pool[math.min(#pool,math.floor(roll/chance*#pool)+1)]
end
return M
