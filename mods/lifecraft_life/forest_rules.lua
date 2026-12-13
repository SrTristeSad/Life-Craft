local F={}
F.seasonal={"wild_leek","wild_berry","forest_mushroom","winter_root"}
F.goods={
 wild_leek={label="Wild leek",price=60,color={124,186,92}},
 wild_berry={label="Wild berry",price=80,color={192,70,118}},
 forest_mushroom={label="Forest mushroom",price=110,color={178,113,71}},
 winter_root={label="Winter root",price=70,color={220,195,148}},
 hardwood={label="Hardwood",price=40,color={123,78,45}},
 maple_syrup={label="Maple syrup",price=200,color={199,128,42}},
 pine_resin={label="Pine resin",price=100,color={226,178,62}},
}
F.pages={{"wild_leek","wild_berry","forest_mushroom","winter_root","hardwood"},{"maple_syrup","pine_resin"}}
function F.tree_type(M,x,z)
 if not M.tree(x,z) then return end
 local n=M.hash(x+173,z-91)
 return n<0.25 and "oak" or n<0.65 and "maple" or "pine"
end
function F.hardwood(kind,lumberjack)
 if kind=="oak" then return lumberjack and 4 or 2 end
 return lumberjack and 1 or 0
end
function F.sap(kind)
 if kind=="maple" then return "maple_syrup",5 end
 if kind=="pine" then return "pine_resin",3 end
end
function F.spot(M,x,z)
 local zone=M.zone(x,z)
 if zone~="forest" and zone~="field" then return false end
 local gx,gz=math.floor(x/8),math.floor(z/8)
 if x~=gx*8+1+math.floor(M.hash(gx+35,gz-56)*6) or z~=gz*8+1+math.floor(M.hash(gx-71,gz+13)*6) then return false end
 if M.hash(gx+83,gz-32)>(zone=="forest" and 0.65 or 0.22) then return false end
 for dz=-2,2 do for dx=-2,2 do if M.tree(x+dx,z+dz) then return false end end end
 return true
end
function F.available(day,dueday) return day>=dueday end
function F.price(key,botanist,tapper)
 local base=F.goods[key].price
 if key=="maple_syrup" or key=="pine_resin" then return math.floor(base*(tapper and 125 or 100)/100) end
 for _,k in ipairs(F.seasonal) do if key==k then return math.floor(base*(botanist and 150 or 100)/100) end end
 return base
end
return F
