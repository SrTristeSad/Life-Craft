-- A stored revision is authoritative for every existing versioned world.
-- An unversioned world can explicitly select legacy geometry before loading.
local R={latest=10}
function R.valid(value)
    return type(value)=="number" and value%1==0 and value>=1 and value<=R.latest
end
function R.choose(stored,legacy)
    if R.valid(stored) then return stored end
    if legacy or (stored~=nil and stored~=0) then return 1 end
    return R.latest
end
return R
