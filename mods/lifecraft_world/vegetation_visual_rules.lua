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
-- Original artist palettes in spring; season-specific tints retain material order.
local imported={
 grass_tuft={mesh="lc_cc0_grass_tuft_short.obj",colors={{106,165,72},{79,138,60},{147,196,99}},leaves={true,true,true}},
 fern={mesh="lc_cc0_fern_small.obj",colors={{61,106,60},{85,141,69},{121,176,82}},leaves={true,true,true}},
 meadow_flower={mesh="lc_cc0_flowers_daisies.obj",colors={{106,165,72},{79,138,60},{242,201,76},{239,233,220}},leaves={true,true,false,false}},
 reed={mesh="lc_cc0_reeds.obj",colors={{79,138,60},{145,170,92},{123,80,52}},leaves={true,true,false}},
}
function P.mesh(kind)
 local d=imported[kind]
 return d and d.mesh or "lc_outdoor_"..kind..".obj"
end
function P.render_colors(kind,season)
 local d=imported[kind]
 if not d then return P.colors(kind,season) end
 local palette={}
 for i,c in ipairs(d.colors) do
  local target,amount
  if d.leaves[i] then
   if season==2 then target,amount={56,126,46},.13
   elseif season==3 then target,amount={180,149,72},.46
   elseif season==4 then target,amount={174,184,168},.60 end
  else
   if season==3 then target,amount={175,132,80},.19
   elseif season==4 then target,amount={191,188,172},.28 end
  end
  palette[i]=target and mix(c,target,amount) or {c[1],c[2],c[3]}
 end
 for i=#palette+1,8 do palette[i]=palette[i-1] end
 return palette
end
return P
