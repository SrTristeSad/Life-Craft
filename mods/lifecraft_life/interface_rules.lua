local U={}
U.bar_steps=20
function U.bar(value,max)
 if type(max)~="number" or max<=0 then return 0 end
 return math.floor(math.max(0,math.min(1,value/max))*U.bar_steps+0.5)
end
U.colors={
 farm={192,160,97},town={198,180,148},forest={77,123,73},field={146,175,98},
 beach={229,210,157},sea={88,145,177},lake={88,145,177},lake_shore={216,205,156},
 mountain={124,132,124},road={218,202,175},boundary={50,64,67},
}
U.labels={farm="Farm",town="Town",forest="Forest",field="Fields",beach="Beach",sea="Sea",lake="Lake",lake_shore="Lakeshore",mountain="Mountain",road="Road",boundary="Boundary"}
function U.project(M,x,z)
 local size=M.max-M.min+1
 return math.max(0,math.min(1,(x-M.min+0.5)/size)),math.max(0,math.min(1,(M.max-z+0.5)/size))
end
function U.sample(M,px,py,resolution)
 local size=M.max-M.min+1
 local x=math.min(M.max,M.min+math.floor((px+0.5)*size/resolution))
 local z=math.max(M.min,M.max-math.floor((py+0.5)*size/resolution))
 return x,z
end
function U.direction(dx,dz)
 if dx==0 and dz==0 then return "Here" end
 local ax,az=math.abs(dx),math.abs(dz)
 if ax<az*0.4142 then return dz>0 and "N" or "S" end
 if az<ax*0.4142 then return dx>0 and "E" or "W" end
 return (dz>0 and "N" or "S")..(dx>0 and "E" or "W")
end
U.notice_limit=3
U.notice_seconds=4
function U.prune(q,now)
 for i=#q,1,-1 do if q[i].expires<=now then table.remove(q,i) end end
end
function U.notice(q,key,label,amount,now)
 U.prune(q,now)
 for i=#q,1,-1 do
  local row=q[i]
  if row.key==key then
   if amount and row.amount and row.label==label then amount=amount+row.amount end
   table.remove(q,i)
   break
  end
 end
 table.insert(q,1,{key=key,label=label,amount=amount,expires=now+U.notice_seconds})
 while #q>U.notice_limit do table.remove(q) end
end
function U.notice_text(row)
 if row.amount then return row.label.." "..(row.amount>=0 and "+" or "")..row.amount end
 return row.label
end
function U.days_until(day,target)
 return (target-1-(day-1)%112)%112
end
return U
