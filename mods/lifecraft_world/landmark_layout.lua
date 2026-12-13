-- Small handcrafted landmarks integrated into the existing finite terrain.
-- Cave geometry is generated only with new mapblocks; never carve old saves.
local B={}
local function key(x,y,z) return x..":"..y..":"..z end
local function create(id,label,clue,gold,loot)
    return {id=id,label=label,clue=clue,gold=gold,loot=loot,cells={},by_pos={},walk={}}
end
local function put(s,x,y,z,node)
    local k=key(x,y,z)
    local old=s.by_pos[k]
    if old then old.node=node; return end
    local d={x=x,y=y,z=z,node=node}
    s.cells[#s.cells+1]=d
    s.by_pos[k]=d
end
function B.layout(M)
    local r=create("stone_ruin","Forgotten stone ruin",
        "Explore the low hills southeast of town; look for a broken stone enclosure.",180,{ancient_coin=1,stone=12})
    local x,z=34,-57
    local h=M.height(x,z)
    r.entrance={x=x,y=h+1,z=z-4}
    r.pos={x=x,y=h+1,z=z+2}
    r.zone="field"
    for dx=-3,3 do for dz=-3,3 do
        local edge=math.abs(dx)==3 or math.abs(dz)==3
        local gap=dx==0 and math.abs(dz)==3
        local fallen=(dx==-3 and dz==0) or (dx==3 and dz==1)
        if edge and not gap and not fallen then
            put(r,x+dx,h+1,z+dz,"ruin_stone")
            if math.abs(dx)==3 and math.abs(dz)==3 then
                put(r,x+dx,h+2,z+dz,"ruin_stone")
                if dx==dz then put(r,x+dx,h+3,z+dz,"ruin_stone") end
            end
        end
    end end
    put(r,r.pos.x,r.pos.y,r.pos.z,"exploration_cache")
    r.walk={{x=x,y=h+1,z=z-4},{x=x,y=h+1,z=z-3},{x=x,y=h+1,z=z-2},{x=x,y=h+1,z=z-1},
        {x=x,y=h+1,z=z},{x=x,y=h+1,z=z+1}}
    local cave=create("mountain_grotto","Mountain grotto",
        "Search the eastern mountain slope beyond the mine. A narrow descent leads under the rock.",280,{amethyst=1,coal=5})
    x,z=182,129
    local base=M.height(x,z-1)
    for dx=-1,1 do base=math.min(base,M.height(x+dx,z-1),M.height(x+dx,z)) end
    cave.zone="mountain"
    cave.entrance={x=x,y=base+1,z=z}
    cave.approach={x=x,y=M.height(x,z-1)+1,z=z-1}
    cave.floor_y=base-5
    cave.chamber={x=x,y=cave.floor_y+1,z=z+12}
    cave.pos={x=x,y=cave.floor_y+1,z=z+14}
    local function column(cx,cz,floor)
        -- Natural ceiling and side walls are retained wherever terrain covers
        -- the three-node-high passage. No floating roof over the entrance.
        put(cave,cx,floor,cz,"cave_floor")
        for dy=1,3 do put(cave,cx,floor+dy,cz,"air") end
    end
    for i=0,9 do
        local floor=base-math.floor(i/2)
        for dx=-1,1 do column(x+dx,z+i,floor) end
        cave.walk[#cave.walk+1]={x=x,y=floor+1,z=z+i}
    end
    for dz=10,15 do
        for dx=-3,3 do column(x+dx,z+dz,cave.floor_y) end
        if dz<14 then cave.walk[#cave.walk+1]={x=x,y=cave.floor_y+1,z=z+dz} end
    end
    put(cave,x-3,cave.floor_y+2,z+11,"cave_crystal")
    put(cave,x+3,cave.floor_y+2,z+14,"cave_crystal")
    put(cave,cave.pos.x,cave.pos.y,cave.pos.z,"exploration_cache")
    return {r,cave}
end
function B.node(site,x,y,z)
    local d=site.by_pos[key(x,y,z)]
    return d and d.node
end
function B.visit(sites,minp,maxp,put_node)
    for _,site in ipairs(sites) do
        for _,d in ipairs(site.cells) do
            if d.x>=minp.x and d.x<=maxp.x and d.y>=minp.y and d.y<=maxp.y and d.z>=minp.z and d.z<=maxp.z then
                put_node(d.x,d.y,d.z,d.node,site.id=="stone_ruin")
            end
        end
    end
end
return B
