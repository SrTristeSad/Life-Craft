local V=dofile("mods/lifecraft_life/crop_visuals.lua")
local R=dofile("mods/lifecraft_life/rules.lua")
local function inspect(id,stage,max_y)
    local name=V.mesh(id,stage)
    local file=assert(io.open("mods/lifecraft_life/models/"..name,"r"))
    local vertices,faces,uvs,normals,min_y,top=0,0,0,0,math.huge,-math.huge
    local content=file:read("*a"); file:close()
    for line in content:gmatch("[^\n]+") do
        local x,y,z=line:match("^v (%S+) (%S+) (%S+)$")
        if x then
            x,y,z=tonumber(x),tonumber(y),tonumber(z)
            assert(math.abs(x)<=.50001 and math.abs(z)<=.50001 and y>=-.50001 and y<=max_y+.00001,name.." bounds")
            min_y=math.min(min_y,y); top=math.max(top,y); vertices=vertices+1
        elseif line:match("^vt ") then uvs=uvs+1
        elseif line:match("^vn ") then normals=normals+1
        elseif line:match("^f ") then
            faces=faces+1
            local count=0
            for vi,ti,ni in line:gmatch("(%d+)/(%d+)/(%d+)") do
                count=count+1
                assert(tonumber(vi)>=1 and tonumber(vi)<=vertices and tonumber(ti)>=1 and tonumber(ti)<=10
                    and tonumber(ni)>=1 and tonumber(ni)<=normals)
            end
            assert(count==3)
        end
    end
    assert(vertices>=8 and faces>=20 and faces<=800 and uvs==10)
    assert(math.abs(min_y+.5)<.001,name.." anchored to soil")
    return content:match("\n(.*)$"),top,faces
end
local seen={}
for _,id in ipairs(V.order) do
    assert(R.crops[id] and not seen[id]); seen[id]=true
    local previous,first_height
    for stage=1,4 do
        local s,top=inspect(id,stage,.5)
        assert(s~=previous,id.." distinct stages")
        if stage==1 then first_height=top end
        if stage==4 then assert(top>first_height,id.." taller when mature") end
        previous=s
    end
end
for id in pairs(R.crops) do assert(seen[id]) end
inspect("withered",nil,.5)
inspect("apple_sapling",nil,.5)
local plain=inspect("apple_tree",nil,1.45)
local ripe=inspect("apple_tree_ripe",nil,1.45)
assert(ripe~=plain)
print("32 crop stages, withered crop and three apple tree meshes validated")
