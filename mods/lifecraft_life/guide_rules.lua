local G={}
G.steps={
 {id="till",label="Prepare the soil",hint="Equip the hoe and click a clear patch of grass or dirt on the farm."},
 {id="plant",label="Plant your first seed",hint="Select turnip seeds and right-click the tilled soil."},
 {id="water",label="Water a plot",hint="Use the watering can on dry tilled soil or its crop."},
 {id="sleep",label="Rest in the farmhouse",hint="Right-click the bed inside your farmhouse and confirm, or type /sleep."},
 {id="harvest",label="Harvest a crop",hint="Water turnips daily. After four growth days, right-click the mature crop."},
 {id="ship",label="Ship your first crop",hint="Use the shipping box next to the farmhouse and choose Ship 1 or Ship all."},
 {id="payment",label="Receive shipment earnings",hint="Shipment income is paid the next game morning."},
 {id="shop",label="Buy new seeds in town",hint="Visit Mira's general store between 09:00 and 17:00. Use Map to find town."},
}
local valid={}
for _,s in ipairs(G.steps) do valid[s.id]=true end
function G.normalize(raw)
 local t={}
 if type(raw)=="table" then for k,v in pairs(raw) do if valid[k] and v==true then t[k]=true end end end
 return t
end
function G.mark(state,id)
 if not valid[id] or state[id] then return false end
 state[id]=true
 return true
end
function G.progress(state)
 local done,next_step=0,nil
 for _,s in ipairs(G.steps) do
  if state[s.id] then done=done+1
  elseif not next_step then next_step=s end
 end
 return done,#G.steps,next_step
end
return G
