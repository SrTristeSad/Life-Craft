-- Pure workbench source ordering and all-or-nothing inventory planning.
local T={radius=4}
local P="lifecraft_life:"
function T.ordered(center,candidates)
    local result,seen={},{}
    for _,q in ipairs(candidates) do
        local dx,dy,dz=q.x-center.x,q.y-center.y,q.z-center.z
        local dist=dx*dx+dy*dy+dz*dz
        local key=q.x..":"..q.y..":"..q.z
        if dist<=T.radius*T.radius and not seen[key] then
            seen[key]=true
            result[#result+1]={x=q.x,y=q.y,z=q.z,distance=dist}
        end
    end
    table.sort(result,function(a,b)
        if a.distance~=b.distance then return a.distance<b.distance end
        if a.x~=b.x then return a.x<b.x end
        if a.y~=b.y then return a.y<b.y end
        return a.z<b.z
    end)
    return result
end
function T.counts(lists)
    local out={}
    for _,list in ipairs(lists) do
        for _,stack in ipairs(list) do
            local key=stack:get_name():match("^lifecraft_life:(.+)$")
            if key and not stack:is_empty() then out[key]=(out[key] or 0)+stack:get_count() end
        end
    end
    return out
end
-- List 1 is the backpack and sole destination for results. Other lists are
-- ordered nearby storage. Plan only on copies, returning no changes on failure.
function T.plan(recipe,batch,original,copy)
    if batch~=1 and batch~=5 and batch~=10 then return nil,nil,"Invalid batch." end
    local lists,changed={},{}
    for index,source in ipairs(original) do
        lists[index]={}
        for slot,stack in ipairs(source) do lists[index][slot]=copy(stack) end
    end
    if not lists[1] then return nil,nil,"Inventory unavailable." end
    for key,quantity in pairs(recipe.ingredients) do
        local need=quantity*batch
        for index,list in ipairs(lists) do
            for _,stack in ipairs(list) do
                if stack:get_name()==P..key and not stack:is_empty() and need>0 then
                    local n=math.min(need,stack:get_count())
                    stack:take_item(n)
                    need=need-n
                    changed[index]=true
                end
                if need==0 then break end
            end
            if need==0 then break end
        end
        if need>0 then return nil,nil,"Missing materials." end
    end
    local bag=lists[1]
    local remaining=recipe.count*batch
    while remaining>0 do
        local result=copy(P..recipe.output)
        local chunk=math.min(remaining,result:get_stack_max())
        if chunk<=0 then return nil,nil,"Recipe unavailable." end
        result:set_count(chunk)
        for _,stack in ipairs(bag) do
            if stack:get_name()==result:get_name() then result=stack:add_item(result) end
            if result:is_empty() then break end
        end
        if not result:is_empty() then
            for _,stack in ipairs(bag) do
                if stack:is_empty() then result=stack:add_item(result) end
                if result:is_empty() then break end
            end
        end
        if not result:is_empty() then return nil,nil,"Inventory full." end
        remaining=remaining-chunk
    end
    changed[1]=true
    return lists,changed
end
return T
