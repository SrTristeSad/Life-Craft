-- Eight coordinated materials: leaf shadow/mid/light, stalk, two
-- petal colors, pollen/highlight and berry/seed head.
local P={}
local foliage={
 {{69,111,51},{111,155,73},{154,184,96},{77,116,53}},
 {{59,104,44},{96,145,60},{145,179,80},{70,108,48}},
 {{113,113,55},{151,144,69},{185,168,91},{119,112,54}},
 {{115,128,111},{151,163,139},{188,199,177},{133,144,116}},
}
local flowers={
 {{245,220,138},{247,237,216},{222,159,52},{248,208,104}},
 {{237,166,150},{245,216,144},{221,154,56},{247,197,92}},
 {{220,139,76},{235,194,110},{188,130,47},{228,171,75}},
 {{211,213,196},{231,234,220},{174,151,100},{209,193,148}},
}
local berries={{208,145,121},{181,82,68},{141,71,60},{150,133,105}}
local function mix(a,b,t)
 local v={}
 for i=1,3 do v[i]=math.floor(a[i]*(1-t)+b[i]*t+.5) end
 return v
end
function P.colors(kind,season)
 local c={}
 for i,v in ipairs(assert(foliage[season])) do
  if kind=="fern" then v=mix(v,{64,122,82},season==4 and .10 or .26)
  elseif kind=="dune_grass" then v=mix(v,{190,170,101},.47)
  elseif kind=="reed" then v=mix(v,{122,145,79},.24)
  elseif kind=="shrub" then v=mix(v,{48,99,63},season==4 and .10 or .20) end
  c[i]=v
 end
 for i,v in ipairs(flowers[season]) do c[4+i]=v end
 if kind=="shrub" then c[8]=berries[season]
 elseif kind=="reed" then c[7]={177,143,92}; c[8]={114,87,52} end
 return c
end
P.top={grass_tuft=-.15,dune_grass=-.08,meadow_flower=.025,fern=-.06,shrub=.065,reed=.34}
return P
