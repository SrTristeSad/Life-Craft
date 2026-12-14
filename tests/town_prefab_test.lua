local S=dofile("mods/lifecraft_world/structures.lua")
local M=dofile("mods/lifecraft_world/layout.lua")
local T=S.town_prefab
local R=dofile("mods/lifecraft_npcs/route_rules.lua")
local V=dofile("mods/lifecraft_world/visual_layout.lua")
local open=R.static_grid(M,S,V)
local count=0
local used={}
for _,id in ipairs({"general_store","blacksmith","inn","clinic","carpentry","museum","community_center","home_west","home_east"}) do
    local h=S.plot(id)
    local center=h.x+math.floor(h.w/2)
    local cells=0
    for z=h.z-1,h.z+h.d do for x=h.x-1,h.x+h.w do for y=9,22 do
        local base=S.house_node(h,x,y,z)
        local target=S.architecture(h,x,y,z,base)
        if base==h.wall or base=="trunk" or base==h.roof then
            local d=assert(T.defs[target],id.." missing shell")
            assert(d.profile==id and d.base==base)
            assert(S.town_upgrade_at(x,y,z,base)==target)
            assert(S.town_upgrade_at(x,y,z,d.old)==target)
            assert(not S.town_upgrade_at(x,y,z,target))
            assert(not S.town_upgrade_at(x,y,z,"air"))
            assert(not S.town_upgrade_at(x,y,z,"wooden_chair"))
            used[target]=true; cells=cells+1
        else
            assert(target==base,"opening or floor altered")
        end
    end end end
    local declared=0
    for _ in pairs(T.cells[id]) do declared=declared+1 end
    assert(cells==declared and cells>200,id.." coverage")
    assert(open(center,h.z) and open(center,h.z+1),"entrance blocked")
    count=count+cells
end
local meshes={}
for _,name in ipairs(T.names) do
    local d=T.defs[name]
    assert(used[name],name.." unused")
    if not meshes[d.model] then
        local file=assert(io.open("mods/lifecraft_world/models/lc_"..d.model..".obj","r"))
        local vertices,faces=0,0
        for line in file:lines() do
            local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
            if x then
                x,y,z=tonumber(x),tonumber(y),tonumber(z)
                assert(math.abs(x)<=.50001 and y>=-.701 and y<=.50001 and z>=-1.08001 and z<=.50001)
                vertices=vertices+1
            elseif line:match("^f ") then faces=faces+1 end
        end
        file:close(); assert(vertices>0 and faces>0)
        meshes[d.model]=true
    end
end
for _,h in ipairs(S.houses) do if h.x>=0 and not h.purchased then assert(T.cells[h.id],h.id.." missing prefab") end end
print("Nine town prefabs, bounded geometry, legacy migration and preserved entrances passed: "..count.." cells")

local F=dofile("mods/lifecraft_world/town_finish_rules.lua")
local signatures={}
for profile,colors in pairs(T.palettes) do
 assert(F.accents[profile],profile.." missing finish")
 local sig={}
 for slot,original in ipairs(colors) do
  local before=table.concat(original,",")
  for y=1,8 do for x=1,4 do
   local c=F.pixel(profile,slot,original,x,y)
   for _,v in ipairs(c) do assert(v>=0 and v<=255 and v%1==0) end
   sig[#sig+1]=table.concat(c,",")
  end end
  assert(table.concat(original,",")==before)
 end
 local key=table.concat(sig,";")
 assert(not signatures[key])
 signatures[key]=true
end
print("Nine distinct architectural finishes preserve generated mesh UVs and source palettes")

for _,model in ipairs({"town_section_016","town_section_090","town_civic_section_015","town_civic_section_102","town_civic_section_161"}) do
 local f=assert(io.open("mods/lifecraft_world/models/lc_"..model..".obj","r"))
 local vertices,extended,faces=0,0,0
 local marker=false
 for line in f:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   vertices=vertices+1
   if tonumber(z)<-.6 then extended=extended+1 end
  elseif line=="# Facade ledge v1" then marker=true
  elseif marker and line:match("^f ") then
   faces=faces+1
   for index in line:gmatch("(%d+)/%d+/%d+") do assert(tonumber(index)<=vertices) end
  end
 end
 f:close()
 assert(marker and extended>=8 and faces==24,model)
end
print("Extended window ledges preserve stable prefab IDs")

local ridges={}
for _,d in pairs(T.defs) do
 if d.old:match("_ridge$") then ridges[d.model]=true end
end
local checked=0
for model in pairs(ridges) do
 local f=assert(io.open("mods/lifecraft_world/models/lc_"..model..".obj","r"))
 local marker,faces,verts=false,0,0
 local front,back=0,0
 for line in f:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then
   verts=verts+1
   if tonumber(y)>.001 then
    if tonumber(z)==-.5 then front=front+1 elseif tonumber(z)==.5 then back=back+1 end
   end
  elseif line=="# Ridge cap v1" then marker=true
  elseif marker and line:match("^f ") then
   faces=faces+1
   for idx in line:gmatch("(%d+)/%d+/%d+") do assert(tonumber(idx)<=verts) end
  end
 end
 f:close()
 assert(marker and faces==16 and front==3 and back==3,model)
 checked=checked+1
end
assert(checked==10)
print("Continuous ridge caps preserve stable mesh IDs and matching boundaries")

local lintels={}
for _,d in pairs(T.defs) do
 if d.old:match("_lintel$") then lintels[d.model]=true end
end
local lintel_count=0
for model in pairs(lintels) do
 local f=assert(io.open("mods/lifecraft_world/models/lc_"..model..".obj","r"))
 local marker,faces,verts=false,0,0
 local points={}
 for line in f:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then verts=verts+1;points[verts]={tonumber(x),tonumber(y),tonumber(z)}
  elseif line=="# Entrance cornice v1" then marker=true
  elseif marker and line:match("^f ") then
   faces=faces+1
   for idx in line:gmatch("(%d+)/%d+/%d+") do
    local p=assert(points[tonumber(idx)])
    assert(p[2]>=.12 and p[2]<=.35 and p[3]>=-.66 and p[3]<=-.41)
   end
  end
 end
 f:close()
 assert(marker and faces==36,model)
 lintel_count=lintel_count+1
end
assert(lintel_count==9)
print("Nine doorway cornices preserve openings and stable prefab IDs")

for _,model in ipairs({"town_section_019","town_section_021","town_section_024","town_section_026","town_civic_section_022","town_civic_section_025","town_civic_section_033","town_civic_section_214","town_civic_section_215"}) do
 local f=assert(io.open("mods/lifecraft_world/models/lc_"..model..".obj","r"))
 local marker,ended,faces=false,false,0
 local points={}
 for line in f:lines() do
  local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
  if x then points[#points+1]={tonumber(x),tonumber(y),tonumber(z)}
  elseif line=="# Canopy support v1" then marker=true
  elseif line=="# End canopy support" then ended=true
  elseif marker and not ended and line:match("^f ") then
   faces=faces+1
   for idx in line:gmatch("(%d+)/%d+/%d+") do
    local p=assert(points[tonumber(idx)])
    assert(math.abs(p[1])<=.5 and p[2]>=-.48 and p[2]<=0 and p[3]>=-1.08 and p[3]<=-.42)
   end
  end
 end
 f:close()
 assert(marker and ended and faces==36,model)
end
print("Nine reinforced canopy meshes preserve existing entrance clearance")
