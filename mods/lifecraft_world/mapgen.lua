local M=dofile(core.get_modpath("lifecraft_world").."/layout.lua")
local S=dofile(core.get_modpath("lifecraft_world").."/structures.lua")
local T=dofile(core.get_modpath("lifecraft_world").."/terrain_surface.lua")
local D=dofile(core.get_modpath("lifecraft_world").."/resources.lua")
local Mine=dofile(core.get_modpath("lifecraft_world").."/mine_layout.lua")
local V=dofile(core.get_modpath("lifecraft_world").."/visual_layout.lua")
local K=dofile(core.get_modpath("lifecraft_world").."/cache_layout.lua")
local sites=K.layout(M,D)
local B=dofile(core.get_modpath("lifecraft_world").."/landmark_layout.lua")
local landmarks=B.layout(M)
local G=dofile(core.get_modpath("lifecraft_world").."/vegetation_layout.lua")
local cover_at=G.make(M,D,sites,landmarks)
local Q=dofile(core.get_modpath("lifecraft_world").."/slope_rules.lua")
local slope_at=Q.make(M,S,T,D,G,cover_at,sites,landmarks,Mine)
local data,param2={},{}
local ids
local function get_ids()
    local t={air=core.get_content_id("air")}
    for _,name in ipairs({"grass","dirt","stone","sand","road","trunk","leaves","water","boundary","planks","plaster","stone_brick","roof_red","roof_dark","glass","shop_counter","shipping_box","livestock_counter","smith_counter","carpenter_counter","restaurant_counter","noticeboard","community_counter","museum_counter","farmhouse_bed","exploration_cache","cache_marker","ruin_stone","cave_floor","cave_crystal","artifact_spot","loose_rock","fallen_branch","weeds","wild_herb","mine_wall","mine_entrance","mine_exit","mine_lift","mine_down","mine_lamp","mine_rock","mine_coal","mine_copper","mine_iron","mine_gold"}) do
        t[name]=core.get_content_id("lifecraft_world:"..name)
    end
    for _,kind in ipairs({"oak","maple","pine"}) do
        for _,anchor in ipairs({false,true}) do
            local name=V.leaf(kind,1,anchor)
            t[name]=core.get_content_id("lifecraft_world:"..name)
        end
    end
    for _,name in ipairs(V.trunks) do t[name]=core.get_content_id("lifecraft_world:"..name) end
    for _,d in ipairs(V.decor) do t[d.node]=core.get_content_id("lifecraft_world:"..d.node) end
    for _,name in ipairs(T.variants) do t[name]=core.get_content_id("lifecraft_world:"..name) end
    for _,material in ipairs(Q.materials) do for mask=1,14 do
        local name=Q.name(material,mask)
        t[name]=core.get_content_id("lifecraft_world:"..name)
    end end
    t.door_closed_lower=core.get_content_id("lifecraft_world:door_closed_lower")
    t.door_closed_upper=core.get_content_id("lifecraft_world:door_closed_upper")
    for _,name in ipairs(S.architecture_names) do t[name]=core.get_content_id("lifecraft_world:"..name) end
    for _,d in ipairs(S.interiors) do t[d.node]=core.get_content_id("lifecraft_world:"..d.node) end
    for _,kind in ipairs(G.kinds) do
        local name=G.name(kind,1)
        t[name]=core.get_content_id("lifecraft_world:"..name)
    end
    return t
end
core.register_on_generated(function(vm,minp,maxp)
    ids=ids or get_ids()
    local a,b=vm:get_emerged_area()
    local area=VoxelArea:new{MinEdge=a,MaxEdge=b}
    vm:get_data(data)
    vm:get_param2_data(param2)
    for z=minp.z,maxp.z do
        for x=minp.x,maxp.x do
            local zone=M.zone(x,z)
            local h=M.height(x,z)
            local surface_name=T.surface(M,x,z,h,zone)
            local slope=h>=minp.y and h<=maxp.y and slope_at(x,z,h,surface_name)
            local surface=ids[slope or surface_name]
            local sandy=T.base(surface_name)=="sand"
            local i=area:index(x,minp.y,z)
            for y=minp.y,maxp.y do
                local id=ids.air
                if zone=="boundary" then id=ids.boundary
                elseif y < -40 then id=ids.boundary
                elseif y < h-3 then id=ids.stone
                elseif y < h then id=(sandy and ids.sand or ids.dirt)
                elseif y==h then id=surface
                elseif (zone=="sea" and y<=M.sea) or (zone=="lake" and y<=6) then id=ids.water end
                data[i]=id
                param2[i]=0
                i=i+area.ystride
            end
        end
    end
    -- Recreate trees from coordinate hash, including those crossing chunk borders.
    local function put(x,y,z,id,only_air,rotation)
        if x<minp.x or x>maxp.x or y<minp.y or y>maxp.y or z<minp.z or z>maxp.z then return end
        local i=area:index(x,y,z)
        if not only_air or data[i]==ids.air then data[i]=id; param2[i]=rotation or 0 end
    end
    if minp.y<=32 and maxp.y>=3 then
        for z=minp.z-2,maxp.z+2 do
            for x=minp.x-2,maxp.x+2 do
                local height=M.tree(x,z)
                if height then
                    local base=M.height(x,z)
                    for dy=1,height do put(x,base+dy,z,ids[V.trunk(dy,height)],true) end
                    local kind=V.species(M,x,z)
                    V.crown(kind,function(dx,dy,dz)
                        put(x+dx,base+height+dy,z+dz,ids[V.leaf(kind,1,V.anchor(dx,dy,dz))],true)
                    end)
                end
            end
        end
    end
    if minp.y<=42 and maxp.y>=3 then
        for z=minp.z,maxp.z do for x=minp.x,maxp.x do
            local kind=D.at(M,x,z)
            if kind and not S.reserved(x,z) then put(x,M.height(x,z)+1,z,ids[kind],true) end
        end end
    end
    S.visit(minp,maxp,function(x,y,z,node) put(x,y,z,ids[node],false) end)
    S.visit_doors(minp,maxp,function(x,y,z,node) put(x,y,z,ids[node],true) end)
    for _,d in ipairs(V.decor) do put(d.x,9,d.z,ids[d.node],true) end
    for _,site in ipairs(sites) do
        for _,d in ipairs(site.fixtures) do put(d.x,d.y,d.z,ids[d.node],true) end
    end
    B.visit(landmarks,minp,maxp,function(x,y,z,node,only_air)
        put(x,y,z,ids[node],only_air)
    end)
    if minp.y<=42 and maxp.y>=2 then
        for z=minp.z,maxp.z do for x=minp.x,maxp.x do
            local kind=cover_at(x,z)
            if kind then put(x,M.height(x,z)+1,z,ids[G.name(kind,1)],true,G.rotation(M,x,z)) end
        end end
    end
    if minp.x<=Mine.x2 and maxp.x>=Mine.x1 and minp.z<=Mine.z2 and maxp.z>=Mine.entrance.z then
        for z=math.max(minp.z,Mine.entrance.z),math.min(maxp.z,Mine.z2) do
            for x=math.max(minp.x,Mine.x1),math.min(maxp.x,Mine.x2) do
                for y=math.max(minp.y,Mine.floor_y(Mine.count)),math.min(maxp.y,9) do
                    local node=Mine.node(x,y,z)
                    if node then put(x,y,z,ids[node],false) end
                end
            end
        end
    end
    vm:set_data(data)
    vm:set_param2_data(param2)
    vm:calc_lighting()
    vm:update_liquids()
end)
