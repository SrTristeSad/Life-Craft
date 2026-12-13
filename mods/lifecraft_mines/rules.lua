local R={}
R.ores={mine_rock={item="stone",count=2,xp=5},mine_coal={item="coal",count=2,xp=8},mine_copper={item="copper_ore",count=2,xp=10},mine_iron={item="iron_ore",count=2,xp=14},mine_gold={item="gold_ore",count=2,xp=20}}
function R.damage(base,fighter,brute,scout,desperado,roll)
    local damage=base*(brute and 1.15 or fighter and 1.10 or 1)
    if roll<(scout and 0.075 or 0.05) then damage=damage*(desperado and 3 or 2) end
    return math.max(1,math.floor(damage+0.5))
end
function R.health(defender) return defender and 125 or 100 end
function R.checkpoint(level) return level>=5 and math.floor(level/5)*5 or 1 end
return R
