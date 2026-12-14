local D={}
D.states={"closed","opening","open","closing"}
D.halves={"lower","upper"}
function D.name(state,half) return "door_"..state.."_"..half end
function D.decode(name)
    if type(name)~="string" then return end
    local state,half=name:match("^door_([a-z]+)_([a-z]+)$")
    if half~="lower" and half~="upper" then return end
    for _,v in ipairs(D.states) do if state==v then return state,half end end
end
function D.lower(pos,half)
    return {x=pos.x,y=pos.y-(half=="upper" and 1 or 0),z=pos.z}
end
function D.upper(pos) return {x=pos.x,y=pos.y+1,z=pos.z} end
function D.occupied(pos,q)
    return q and math.abs(q.x-pos.x)<=.95 and math.abs(q.z-pos.z)<=1.05
        and q.y>=pos.y-1.2 and q.y<=pos.y+2
end
function D.next(state,occupied)
    if state=="opening" then return "open",5 end
    if state=="open" then
        if occupied then return "open",1 end
        return "closing",.15
    end
    if state=="closing" then
        if occupied then return "open",1 end
        return "closed",nil
    end
    return "closed",nil
end
return D
