local R={}
R.ores={mine_rock={item="stone",count=2,xp=5},mine_coal={item="coal",count=2,xp=8},mine_copper={item="copper_ore",count=2,xp=10},mine_iron={item="iron_ore",count=2,xp=14},mine_gold={item="gold_ore",count=2,xp=20}}
function R.damage(base,fighter,brute,scout,desperado,roll)
    local damage=base*(brute and 1.15 or fighter and 1.10 or 1)
    if roll<(scout and 0.075 or 0.05) then damage=damage*(desperado and 3 or 2) end
    return math.max(1,math.floor(damage+0.5))
end
function R.health(defender) return defender and 125 or 100 end
function R.checkpoint(level) return level>=5 and math.floor(level/5)*5 or 1 end
R.weapons={
 rusty_sword={label="Rusty sword",damage=12,cooldown=0.6},
 copper_sword={label="Copper sword",damage=20,cooldown=0.55},
 iron_sword={label="Iron sword",damage=32,cooldown=0.5},
 gold_sword={label="Gold sword",damage=46,cooldown=0.5},
}
R.enemies={
 slime={label="Slime",hp=25,scale=3,speed=1.8,damage=6,loot="slime_gel",xp=12},
 bat={label="Cave bat",hp=24,scale=3,speed=3.1,damage=8,loot="bat_wing",xp=16},
 guardian={label="Stone guardian",hp=55,scale=5,speed=1.1,damage=14,loot="guardian_shard",xp=25},
}
function R.enemy(level)
    if level<=5 then return "slime" elseif level<=10 then return "bat" else return "guardian" end
end
R.gems={quartz=25,amethyst=100,ruby=200,emerald=250}
R.gem_order={"quartz","amethyst","ruby","emerald"}
function R.gem(level,roll,geologist)
    if roll>=(geologist and 0.20 or 0.10) then return end
    return R.gem_order[math.min(4,math.floor((level-1)/4)+1)]
end
function R.geode(roll,excavator) return roll<(excavator and 0.24 or 0.12) end
function R.open_geode(roll)
    return roll<0.45 and "quartz" or roll<0.75 and "amethyst" or roll<0.93 and "ruby" or "emerald"
end
function R.gem_price(key,gemologist)
    return math.floor(R.gems[key]*(gemologist and 130 or 100)/100)
end
R.rings={ruby_ring={label="Ruby ring",damage=4},emerald_ring={label="Emerald ring",health=15},amethyst_ring={label="Amethyst ring",defense=3}}
function R.ring_bonus(key,stat) return (R.rings[key] and R.rings[key][stat]) or 0 end
return R
