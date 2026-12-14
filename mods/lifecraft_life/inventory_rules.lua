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
function I.organize(list,copy,protected,rank)
    protected=math.max(0,math.min(#list,math.floor(tonumber(protected) or I.hotbar)))
    local result={}
    local items={}
    for i=1,#list do
        if i<=protected then result[i]=copy(list[i])
        elseif not list[i]:is_empty() then items[#items+1]=copy(list[i]) end
    end
    table.sort(items,function(a,b)
        if rank then
            local ra,rb=rank(a:get_name()),rank(b:get_name())
            if ra~=rb then return ra<rb end
        end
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
    if #packed>#list-protected then return nil end
    for i=protected+1,#list do result[i]=packed[i-protected] or copy("") end
    return result
end
-- Keep related items together without changing their wear, quality or metadata.
local materials={wood=true,hardwood=true,stone=true,coal=true,fiber=true,herb=true,
    copper_ore=true,iron_ore=true,gold_ore=true,copper_bar=true,iron_bar=true,gold_bar=true,
    quartz=true,amethyst=true,ruby=true,emerald=true,bat_wing=true,guardian_shard=true}
function I.category(name,kind,crops,sale)
    local key=type(name)=="string" and name:match("^lifecraft_life:(.+)$")
    if kind=="tool" then return 1 end
    if not key then return 7 end
    if key:match("_seed$") or key=="apple_seedling" then return 2 end
    local base=key:match("^(.-)_silver$") or key:match("^(.-)_gold$") or key
    if crops and crops[base] then return 3 end
    if materials[key] then return 4 end
    if sale and sale[key] then return 5 end
    if kind=="node" or key:match("^build_") or key:match("^garden_") then return 6 end
    return 7
end
-- Copy both inventories first. Merge using ItemStack:add_item, not names
-- alone: incompatible wear/metadata remain distinct. Never overwrite a
-- remainder or move anything in the protected source/destination slots.
function I.transfer(source,target,copy,source_protected,target_protected,matching_only)
    local a,b={},{}
    for j=1,#source do a[j]=copy(source[j]) end
    for j=1,#target do b[j]=copy(target[j]) end
    local start_a=math.max(0,math.min(#a,math.floor(tonumber(source_protected) or 0)))+1
    local start_b=math.max(0,math.min(#b,math.floor(tonumber(target_protected) or 0)))+1
    local moved=0
    for j=start_a,#a do
        local stack=a[j]
        local original=stack:get_count()
        if not stack:is_empty() then
            for k=start_b,#b do
                if not b[k]:is_empty() and b[k]:get_name()==stack:get_name() then
                    stack=b[k]:add_item(stack)
                end
                if stack:is_empty() then break end
            end
            if not matching_only and not stack:is_empty() then
                for k=start_b,#b do
                    if b[k]:is_empty() then
                        b[k]=copy(stack)
                        stack=copy("")
                        break
                    end
                end
            end
            a[j]=stack
            moved=moved+original-stack:get_count()
        end
    end
    return a,b,moved
end
return I
