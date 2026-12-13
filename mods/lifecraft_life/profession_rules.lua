-- Each skill has two level-5 choices, with two level-10 children each.
-- Effects marked future are reserved for systems not yet implemented.
local P={}
P.trees={
 farming={
  {id="rancher",name="Rancher",desc="Animal products +20% (future)",children={
   {id="coopmaster",name="Coopmaster",desc="Faster incubation (future)"},
   {id="shepherd",name="Shepherd",desc="Improved animal production (future)"}}},
  {id="tiller",name="Tiller",desc="Crop sale price +10%",children={
   {id="artisan",name="Artisan",desc="Processed goods +40% (future)"},
   {id="agriculturist",name="Agriculturist",desc="Crop growth 10% faster"}}}},
 mining={
  {id="miner",name="Miner",desc="One extra stone per loose rock (prototype)",children={
   {id="blacksmith",name="Blacksmith",desc="Metal bar value +50% (future)"},
   {id="prospector",name="Prospector",desc="More coal (future)"}}},
  {id="geologist",name="Geologist",desc="Chance of extra gems (future)",children={
   {id="excavator",name="Excavator",desc="More geodes (future)"},
   {id="gemologist",name="Gemologist",desc="Gem value +30% (future)"}}}},
 foraging={
  {id="forester",name="Forester",desc="Wood yield +25%",children={
   {id="lumberjack",name="Lumberjack",desc="Hardwood from trees (future)"},
   {id="tapper",name="Tapper",desc="Syrup value +25% (future)"}}},
  {id="gatherer",name="Gatherer",desc="20% chance of double wild herbs",children={
   {id="botanist",name="Botanist",desc="Highest forage quality (future)"},
   {id="tracker",name="Tracker",desc="Forage indicators (future)"}}}},
 fishing={
  {id="fisher",name="Fisher",desc="Fish value +25% (future)",children={
   {id="angler",name="Angler",desc="Fish value +50% (future)"},
   {id="pirate",name="Pirate",desc="More treasure (future)"}}},
  {id="trapper",name="Trapper",desc="Cheaper crab pots (future)",children={
   {id="mariner",name="Mariner",desc="No trash in crab pots (future)"},
   {id="luremaster",name="Luremaster",desc="Crab pots need no bait (future)"}}}},
 combat={
  {id="fighter",name="Fighter",desc="Damage +10% (future)",children={
   {id="brute",name="Brute",desc="Damage +15% (future)"},
   {id="defender",name="Defender",desc="Extra health (future)"}}},
  {id="scout",name="Scout",desc="Critical chance +50% (future)",children={
   {id="acrobat",name="Acrobat",desc="Faster special attacks (future)"},
   {id="desperado",name="Desperado",desc="Stronger critical hits (future)"}}}},
}
function P.options(skill,level,first,second)
    local tree=P.trees[skill]
    if not tree or level<5 then return nil end
    if not first or first=="" then return tree,5 end
    if level<10 or (second and second~="") then return nil end
    for _,p in ipairs(tree) do if p.id==first then return p.children,10 end end
end
function P.choose(skill,level,first,second,id)
    local options,tier=P.options(skill,level,first,second)
    for _,p in ipairs(options or {}) do if p.id==id then return tier end end
end
function P.name(skill,id)
    for _,p in ipairs(P.trees[skill] or {}) do
        if p.id==id then return p.name end
        for _,c in ipairs(p.children) do if c.id==id then return c.name end end
    end
    return "-"
end
function P.crop_price(base,tiller)
    return tiller and math.floor(base*110/100) or base
end
function P.crop_days(base,agriculturist)
    return agriculturist and math.max(1,base-math.ceil(base*0.10)) or base
end
return P
