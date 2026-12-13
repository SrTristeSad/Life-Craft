local I={hotbar=8,base=12,tiers={{size=24,price=2000,label="Large backpack"},{size=40,price=10000,label="Deluxe backpack"}}}
function I.next_upgrade(size)
    for _,tier in ipairs(I.tiers) do if size<tier.size then return tier end end
end
function I.size(saved,actual)
    return math.max(I.base,math.floor(tonumber(saved) or 0),math.floor(tonumber(actual) or 0))
end
function I.rows(size)
    return math.ceil(math.max(0,size-I.hotbar)/8)
end
-- Work on copies; leave the hotbar exactly as it was. Stack:add_item
-- checks name, wear and metadata, so upgraded tools are never merged/lost.
function I.organize(list,copy)
    local result={}
    local items={}
    for i=1,#list do
        if i<=I.hotbar then result[i]=copy(list[i])
        elseif not list[i]:is_empty() then items[#items+1]=copy(list[i]) end
    end
    table.sort(items,function(a,b)
        if a:get_name()~=b:get_name() then return a:get_name()<b:get_name() end
        return a:to_string()<b:to_string()
    end)
    local packed={}
    for _,stack in ipairs(items) do
        for _,existing in ipairs(packed) do
            if existing:get_name()==stack:get_name() then stack=existing:add_item(stack) end
            if stack:is_empty() then break end
        end
        if not stack:is_empty() then packed[#packed+1]=stack end
    end
    if #packed>#list-I.hotbar then return nil end
    for i=I.hotbar+1,#list do result[i]=packed[i-I.hotbar] or copy("") end
    return result
end
return I
