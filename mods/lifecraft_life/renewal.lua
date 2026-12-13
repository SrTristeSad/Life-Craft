local L=lifecraft_life
local W=L.weather_rules
local M=lifecraft_world.layout
local Mine=lifecraft_world.mine
local worldpath=core.get_modpath("lifecraft_world")
local D=dofile(worldpath.."/resources.lua")
local S=dofile(worldpath.."/structures.lua")
local storage=core.get_mod_storage()
local raw=storage:get_string("lc_renewal")
local pending=raw~="" and core.deserialize(raw,true) or nil
if type(pending)~="table" then pending={} end
local prefix="lifecraft_world:"
local function id(p) return p.x..":"..p.y..":"..p.z end
local function save() storage:set_string("lc_renewal",core.serialize(pending)) end
local function natural(kind,pos,name)
    if kind=="mine" then return Mine.level_at(pos) and prefix..(Mine.node(pos.x,pos.y,pos.z) or "")==name end
    local zone=M.zone(pos.x,pos.z)
    if zone~="forest" and zone~="field" then return false end
    if S.reserved(pos.x,pos.z) or pos.y~=M.height(pos.x,pos.z)+1 then return false end
    if kind=="tree" then return M.tree(pos.x,pos.z)~=nil end
    return D.at(M,pos.x,pos.z)==kind
end
function L.schedule_renewal(kind,pos,owner,name)
    if not W.delays[kind] or not natural(kind,pos,name) then return end
    pending[id(pos)]={kind=kind,pos=vector.new(pos),owner=owner,name=name,due=W.due(kind,L.day())}
    save()
end
local function safe(pos,owner)
    local n=core.get_node_or_nil(pos)
    return n and n.name=="air" and not core.is_protected(pos,owner)
end
local function near_players(pos,radius,players)
    for _,p in ipairs(players) do
        local q=p:get_pos()
        if q and vector.distance(q,pos)<=radius then return true end
    end
    return false
end
local function regrow(job,players)
    local p=job.pos
    if not natural(job.kind,p,job.name) then return true end
    if not near_players(p,45,players) or near_players(p,5,players) then return false end
    local floor=core.get_node_or_nil({x=p.x,y=p.y-1,z=p.z})
    if not floor or floor.name~=(job.kind=="mine" and prefix.."mine_wall" or prefix.."grass") then return false end
    if job.kind=="tree" then
        local h=M.tree(p.x,p.z)
        local nodes={}
        for dy=0,h-1 do nodes[id({x=p.x,y=p.y+dy,z=p.z})]={pos={x=p.x,y=p.y+dy,z=p.z},name=prefix.."trunk"} end
        local leaf=({prefix.."leaves",prefix.."leaves_summer",prefix.."leaves_autumn",prefix.."leaves_winter"})[L.season()]
        for dy=-1,2 do
            local r=dy==2 and 1 or 2
            for dz=-r,r do for dx=-r,r do
                if math.abs(dx)+math.abs(dz)<=r+1 then
                    local q={x=p.x+dx,y=p.y+h-1+dy,z=p.z+dz}
                    local k=id(q)
                    if not nodes[k] then nodes[k]={pos=q,name=leaf} end
                end
            end end
        end
        for _,v in pairs(nodes) do if not safe(v.pos,job.owner) then return false end end
        for _,v in pairs(nodes) do core.set_node(v.pos,{name=v.name}) end
        return true
    end
    if not safe(p,job.owner) then return false end
    core.set_node(p,{name=job.kind=="mine" and job.name or prefix..job.kind})
    return true
end
local elapsed=0
core.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<5 then return end
    elapsed=0
    local players=core.get_connected_players()
    if #players==0 then return end
    local changed=false
    local processed=0
    for k,job in pairs(pending) do
        if job.due<=L.day() and regrow(job,players) then
            pending[k]=nil; changed=true; processed=processed+1
            if processed>=32 then break end
        end
    end
    if changed then save() end
end)
