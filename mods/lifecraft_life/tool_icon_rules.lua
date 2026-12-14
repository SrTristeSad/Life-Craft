-- Orthographic software rasterizer for actual OBJ tool meshes.
-- Only initialization uses it; no rendering work is done in globalsteps.
local I={}
I.specs={
 axe={"axe",{171,184,190}},pickaxe={"pickaxe",{171,184,190}},hoe={"hoe",{171,184,190}},
 watering_can={"watering_can",{107,166,190}},scythe={"scythe",{171,184,190}},
 fishing_rod={"rod",{145,95,51}},copper_rod={"rod",{195,116,74}},iron_rod={"rod",{170,185,196}},
 rusty_sword={"sword",{133,144,150}},copper_sword={"sword",{195,116,74}},
 iron_sword={"sword",{170,185,196}},gold_sword={"sword",{220,175,65}},
}
I.size=96
local function unit(x,y,z)
 local n=math.sqrt(x*x+y*y+z*z)
 if n<.0000001 then return 0,0,0 end
 return x/n,y/n,z/n
end
function I.render(source,metal)
 local verts,faces={},{}
 for line in source:gmatch("[^\r\n]+") do
  local x,y,z=line:match("^v%s+(%S+)%s+(%S+)%s+(%S+)$")
  if x then
   x,y,z=tonumber(x),tonumber(y),tonumber(z)
   local yaw,pitch,roll=.48,.30,-.60
   local a,b=x*math.cos(yaw)+z*math.sin(yaw),-x*math.sin(yaw)+z*math.cos(yaw)
   local c,d=y*math.cos(pitch)-b*math.sin(pitch),y*math.sin(pitch)+b*math.cos(pitch)
   verts[#verts+1]={a*math.cos(roll)-c*math.sin(roll),a*math.sin(roll)+c*math.cos(roll),d}
  elseif line:sub(1,2)=="f " then
   local f,cols={},{}
   for a,b in line:gmatch("(%d+)/(%d+)") do f[#f+1]=tonumber(a); cols[#cols+1]=tonumber(b) end
   if #f==3 then faces[#faces+1]={f[1],f[2],f[3],cols[1]} end
  end
 end
 if #verts<3 or #faces<1 then return end
 local xmin,ymin,xmax,ymax=math.huge,math.huge,-math.huge,-math.huge
 for _,v in ipairs(verts) do xmin=math.min(xmin,v[1]); xmax=math.max(xmax,v[1]); ymin=math.min(ymin,v[2]); ymax=math.max(ymax,v[2]) end
 local ss=2
 local N=I.size*ss
 local scale=(N-22)/math.max(xmax-xmin,ymax-ymin,.001)
 local p={}
 for k,v in ipairs(verts) do p[k]={(v[1]-(xmin+xmax)/2)*scale+N/2,(-(v[2]-(ymin+ymax)/2))*scale+N/2,v[3]} end
 local depths,pixels={},{}
 local palette={{149,99,56},metal,{68,76,81},{194,155,88}}
 local lx,ly,lz=unit(-.45,.76,.55)
 local function edge(a,b,x,y) return (b[1]-a[1])*(y-a[2])-(b[2]-a[2])*(x-a[1]) end
 for _,f in ipairs(faces) do
  local a,b,c=p[f[1]],p[f[2]],p[f[3]]
  if not a or not b or not c then return end
  local A,B,C=verts[f[1]],verts[f[2]],verts[f[3]]
  local ux,uy,uz=B[1]-A[1],B[2]-A[2],B[3]-A[3]
  local vx,vy,vz=C[1]-A[1],C[2]-A[2],C[3]-A[3]
  local nx,ny,nz=unit(uy*vz-uz*vy,uz*vx-ux*vz,ux*vy-uy*vx)
  local shade=.68+.42*math.max(0,nx*lx+ny*ly+nz*lz)+.10*math.max(0,nz)
  local color=palette[f[4]] or palette[1]
  local rgb={}
  for k=1,3 do rgb[k]=math.min(255,math.floor(color[k]*shade+.5)) end
  local area=edge(a,b,c[1],c[2])
  if math.abs(area)>.000001 then
   for y=math.max(0,math.floor(math.min(a[2],b[2],c[2]))),math.min(N-1,math.ceil(math.max(a[2],b[2],c[2]))) do
    for x=math.max(0,math.floor(math.min(a[1],b[1],c[1]))),math.min(N-1,math.ceil(math.max(a[1],b[1],c[1]))) do
     local wa,wb=edge(b,c,x+.5,y+.5)/area,edge(c,a,x+.5,y+.5)/area
     local wc=1-wa-wb
     if math.min(wa,wb,wc)>=-.00001 then
      local z=wa*a[3]+wb*b[3]+wc*c[3]
      local k=y*N+x
      if not depths[k] or z>=depths[k] then depths[k]=z; pixels[k]=rgb end
     end
    end
   end
  end
 end
 local out,coverage={},0
 for y=0,I.size-1 do for x=0,I.size-1 do
  local rr,gg,bb,n=0,0,0,0
  for j=0,ss-1 do for i=0,ss-1 do
   local c=pixels[(y*ss+j)*N+x*ss+i]
   if c then rr=rr+c[1];gg=gg+c[2];bb=bb+c[3];n=n+1 end
  end end
  if n>0 then
   coverage=coverage+1
   out[#out+1]=string.char(math.floor(rr/n+.5),math.floor(gg/n+.5),math.floor(bb/n+.5),math.floor(n*255/(ss*ss)+.5))
  else out[#out+1]=string.char(0,0,0,0) end
 end end
 if coverage<120 or coverage>I.size*I.size*.85 then return end
 return table.concat(out),coverage
end
return I
