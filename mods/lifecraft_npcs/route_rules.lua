-- Bounded four-neighbour A* on the town's configured elevation. No diagonal corner cutting.
local P={}
P.bounds={x1=15,x2=133,z1=14,z2=86}
local B=P.bounds
local width=B.x2-B.x1+1
local function key(x,z) return (z-B.z1)*width+x-B.x1+1 end
local function cell(k) return B.x1+(k-1)%width,B.z1+math.floor((k-1)/width) end
function P.inside(x,z) return x>=B.x1 and x<=B.x2 and z>=B.z1 and z<=B.z2 end
function P.static_grid(M,S,V)
    local blocked={}
    local floor=M.plot_floor("town")
    for z=B.z1,B.z2 do for x=B.x1,B.x2 do
        if M.height(x,z)~=floor then blocked[key(x,z)]=true end
    end end
    S.visit({x=B.x1,y=floor+1,z=B.z1},{x=B.x2,y=floor+2,z=B.z2},function(x,y,z)
        blocked[key(x,z)]=true
    end)
    for _,d in ipairs(V.decor) do blocked[key(d.x,d.z)]=true end
    return function(x,z) return P.inside(x,z) and not blocked[key(x,z)] end
end
local function push(h,v)
    local i=#h+1
    while i>1 do
        local p=math.floor(i/2)
        if h[p].f<=v.f then break end
        h[i]=h[p]; i=p
    end
    h[i]=v
end
local function pop(h)
    local first=h[1]
    local last=table.remove(h)
    if #h==0 then return first end
    local i=1
    while i*2<=#h do
        local c=i*2
        if c+1<=#h and h[c+1].f<h[c].f then c=c+1 end
        if h[c].f>=last.f then break end
        h[i]=h[c]; i=c
    end
    h[i]=last
    return first
end
function P.path(start,goal,open,road,floor)
    -- Legacy callers default to the reference floor; game callers pass
    -- the actual plot elevation. Never accept different-level endpoints.
    local y=(floor or 8)+1
    if not start or not goal or start.y~=y or goal.y~=y or
        not P.inside(start.x,start.z) or not P.inside(goal.x,goal.z) or not open(goal.x,goal.z) then return end
    local sk,gk=key(start.x,start.z),key(goal.x,goal.z)
    local heap,dist,parents,closed,cache={},{[sk]=0},{},{},{}
    local function h(x,z) return (math.abs(x-goal.x)+math.abs(z-goal.z))*10 end
    push(heap,{k=sk,g=0,f=h(start.x,start.z)})
    local visited=0
    while #heap>0 do
        local entry=pop(heap)
        if not closed[entry.k] and dist[entry.k]==entry.g then
            closed[entry.k]=true; visited=visited+1
            if visited>width*(B.z2-B.z1+1) then return end
            if entry.k==gk then
                local reversed,k={},gk
                while k do
                    local x,z=cell(k)
                    reversed[#reversed+1]={x=x,y=y,z=z}
                    k=parents[k]
                end
                local path={}
                for i=#reversed,1,-1 do path[#path+1]=reversed[i] end
                return path
            end
            local x,z=cell(entry.k)
            for _,o in ipairs({{1,0},{0,1},{-1,0},{0,-1}}) do
                local nx,nz=x+o[1],z+o[2]
                if P.inside(nx,nz) then
                    local nk=key(nx,nz)
                    if not closed[nk] then
                        if cache[nk]==nil then cache[nk]=not not open(nx,nz) end
                        if cache[nk] then
                            local cost=entry.g+(road and road(nx,nz) and 10 or 12)
                            if not dist[nk] or cost<dist[nk] then
                                dist[nk]=cost; parents[nk]=entry.k
                                push(heap,{k=nk,g=cost,f=cost+h(nx,nz)})
                            end
                        end
                    end
                end
            end
        end
    end
end
return P
