local M=dofile(core.get_modpath("lifecraft_world").."/layout.lua")
local data={}
local ids
local function get_ids()
    local t={air=core.get_content_id("air")}
    for _,name in ipairs({"grass","dirt","stone","sand","road","trunk","leaves","water","boundary"}) do
        t[name]=core.get_content_id("lifecraft_world:"..name)
    end
    return t
end
core.register_on_generated(function(vm,minp,maxp)
    ids=ids or get_ids()
    local a,b=vm:get_emerged_area()
    local area=VoxelArea:new{MinEdge=a,MaxEdge=b}
    vm:get_data(data)
    for z=minp.z,maxp.z do
        for x=minp.x,maxp.x do
            local zone=M.zone(x,z)
            local h=M.height(x,z)
            local surface=ids.grass
            if zone=="sea" or zone=="beach" then surface=ids.sand
            elseif zone=="road" then surface=ids.road end
            local i=area:index(x,minp.y,z)
            for y=minp.y,maxp.y do
                local id=ids.air
                if zone=="boundary" then id=ids.boundary
                elseif y < -40 then id=ids.boundary
                elseif y < h-3 then id=ids.stone
                elseif y < h then id=(surface==ids.sand and ids.sand or ids.dirt)
                elseif y==h then id=surface
                elseif y<=M.sea and zone=="sea" then id=ids.water end
                data[i]=id
                i=i+area.ystride
            end
        end
    end
    -- Recreate trees from coordinate hash, including those crossing chunk borders.
    local function put(x,y,z,id,only_air)
        if x<minp.x or x>maxp.x or y<minp.y or y>maxp.y or z<minp.z or z>maxp.z then return end
        local i=area:index(x,y,z)
        if not only_air or data[i]==ids.air then data[i]=id end
    end
    if minp.y<=32 and maxp.y>=3 then
        for z=minp.z-2,maxp.z+2 do
            for x=minp.x-2,maxp.x+2 do
                local height=M.tree(x,z)
                if height then
                    local base=M.height(x,z)
                    for dy=1,height do put(x,base+dy,z,ids.trunk,true) end
                    for dy=-1,2 do
                        local r=dy==2 and 1 or 2
                        for dz=-r,r do for dx=-r,r do
                            if math.abs(dx)+math.abs(dz)<=r+1 then
                                put(x+dx,base+height+dy,z+dz,ids.leaves,true)
                            end
                        end end
                    end
                end
            end
        end
    end
    vm:set_data(data)
    vm:calc_lighting()
    vm:update_liquids()
end)
