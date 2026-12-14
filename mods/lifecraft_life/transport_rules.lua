local T={}
T.order={"farm","town","coast","mine","north","east"}
T.stops={
 farm={label="Farm road",x=-100,z=26,fee=30},
 town={label="Town square road",x=70,z=36,fee=40},
 coast={label="Coastal road",x=0,z=-82,fee=60},
 mine={label="Mountain road",x=125,z=117,fee=60},
 north={label="Northern regional road",x=0,z=184,fee=80},
 east={label="Eastern regional road",x=184,z=0,fee=80},
}
T.home={x=-101,y=9,z=44}
T.radius=6
function T.position(M,id)
 local s=T.stops[id]
 if s then return {x=s.x,y=M.height(s.x,s.z)+1,z=s.z} end
end
function T.safe_surface(surface,name)
    if type(name)~="string" then return false end
    local short=name:match("^lifecraft_world:(.+)$")
    return short~=nil and surface.base(short)=="road"
end
function T.nearest(M,pos)
 if not pos then return end
 local best,dist
 for _,id in ipairs(T.order) do
  local q=T.position(M,id)
  local d=(q.x-pos.x)^2+(q.y-pos.y)^2+(q.z-pos.z)^2
  if d<=T.radius^2 and (not dist or d<dist) then best=id; dist=d end
 end
 return best
end
function T.new() return {visited={}} end
function T.visit(s,id)
 if not T.stops[id] or s.visited[id] then return false end
 s.visited[id]=true; return true
end
function T.fee(s,from,to,unlocked)
 if not T.stops[from] or not T.stops[to] or from==to or not s.visited[from] or not s.visited[to] or not unlocked then return end
 return T.stops[to].fee
end
function T.travel_open(minute) return minute>=360 and minute<1440 end
return T
