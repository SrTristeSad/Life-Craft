local X={}
function X.normalize(raw,sites)
    local state={}
    if type(raw)~="table" then return state end
    for _,s in ipairs(sites) do
        local value=raw[s.id]
        if value=="found" or value=="claimed" then state[s.id]=value end
    end
    return state
end
function X.discover(state,id)
    if state[id] then return false end
    state[id]="found"
    return true
end
function X.claim(state,id)
    if state[id]~="found" then return false end
    state[id]="claimed"
    return true
end
function X.count(state,sites)
    local found,claimed=0,0
    for _,s in ipairs(sites) do
        if state[s.id] then found=found+1 end
        if state[s.id]=="claimed" then claimed=claimed+1 end
    end
    return found,claimed
end
-- Plan all rewards on copies before any changes to the real inventory.
-- Sort keys so placement is deterministic, even across Lua hash iteration.
function X.plan(list,loot,stack_ctor)
    local out={}
    for i,s in ipairs(list) do out[i]=stack_ctor(s) end
    local keys={}
    for key in pairs(loot) do keys[#keys+1]=key end
    table.sort(keys)
    for _,key in ipairs(keys) do
        local remaining=stack_ctor("lifecraft_life:"..key.." "..loot[key])
        for _,stack in ipairs(out) do
            if stack:get_name()==remaining:get_name() and not remaining:is_empty() then remaining=stack:add_item(remaining) end
        end
        for _,stack in ipairs(out) do
            if remaining:is_empty() then break end
            if stack:is_empty() then remaining=stack:add_item(remaining) end
        end
        if not remaining:is_empty() then return nil end
    end
    return out
end
return X
