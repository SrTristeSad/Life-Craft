-- Hand-authored architectural finish, separate from generated mesh data.
-- Material slots and UV boundaries are preserved.
local F={}
F.accents={
 general_store={[1]={240,222,190},[2]={209,188,153},[3]={45,88,108},[4]={90,148,164},[10]={45,82,107}},
 blacksmith={[1]={146,148,137},[2]={112,117,109},[10]={50,55,58}},
 inn={[1]={198,151,102},[2]={164,113,71},[3]={103,58,36},[4]={154,100,57},[10]={111,59,44}},
 clinic={[1]={235,239,222},[2]={205,218,204},[3]={48,115,108},[4]={110,174,158},[10]={69,141,126}},
 carpentry={[1]={204,161,105},[2]={165,119,74},[3]={101,61,35},[4]={150,103,62},[10]={139,100,60}},
 museum={[1]={218,207,183},[2]={182,175,153},[3]={113,106,89},[4]={233,222,197},[10]={80,105,124}},
 community_center={[1]={239,219,181},[2]={205,179,142},[3]={65,96,67},[4]={126,157,106},[10]={92,132,86}},
 home_west={[1]={157,181,143},[2]={123,151,117},[3]={78,105,72},[10]={77,125,151}},
 home_east={[1]={243,222,183},[2]={213,184,140},[3]={120,76,56},[10]={155,86,91}},
}
function F.color(profile,slot,original)
 local c=F.accents[profile] and F.accents[profile][slot] or original
 return {c[1],c[2],c[3]}
end
function F.pixel(profile,slot,original,x,y)
 local c=F.color(profile,slot,original)
 -- Fine shading across each material strip, avoiding hard UV seams.
 local shade=0
 if slot==1 or slot==2 or slot==3 or slot==4 or slot==5 or slot==6 or slot==7 or slot==8 or slot==9 then
  shade=({0,2,1,0,-2,-1,1,0})[y]
  if x==2 then shade=shade+1 elseif x==3 then shade=shade-1 end
 end
 for i=1,3 do c[i]=math.max(0,math.min(255,c[i]+shade)) end
 return c
end
return F
