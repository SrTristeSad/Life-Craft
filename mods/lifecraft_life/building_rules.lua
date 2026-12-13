-- Free-form construction is separate from the carpenter's permanent projects.
local B={}
B.order={"build_wall_wood","build_wall_stone","build_floor","build_pillar","build_window","build_roof","build_stairs","build_gate","build_lamp","build_path","build_roof_slope","build_roof_ridge","build_half_wall"}
B.pieces={
    build_wall_wood={label="Timber wall",skill="foraging",level=0,count=4,ingredients={wood=3},support=true},
    build_wall_stone={label="Stone wall",skill="mining",level=2,count=4,ingredients={stone=4},support=true},
    build_floor={label="Wooden floor block",skill="foraging",level=0,count=4,ingredients={wood=3},support=true},
    build_pillar={label="Timber post",skill="foraging",level=0,count=2,ingredients={wood=2},support=true},
    build_window={label="Latticed window",skill="foraging",level=1,count=2,ingredients={wood=3},support=true},
    build_roof={label="Roof panel",skill="foraging",level=1,count=4,ingredients={wood=3,stone=1},support=true},
    build_stairs={label="Wooden stairs",skill="foraging",level=0,count=2,ingredients={wood=3},support=true},
    build_gate={label="Hinged wooden gate",skill="foraging",level=0,count=1,ingredients={wood=4}},
    build_lamp={label="Outdoor lantern",skill="foraging",level=2,count=1,ingredients={wood=4,copper_bar=1}},
    build_path={label="Boardwalk",skill="foraging",level=0,count=4,ingredients={wood=2}},
    build_roof_slope={label="Sloping tile roof",skill="foraging",level=1,count=4,ingredients={wood=3,stone=2},support=true},
    build_roof_ridge={label="Roof ridge",skill="foraging",level=1,count=2,ingredients={wood=2,stone=1},support=true},
    build_half_wall={label="Half-height timber wall",skill="foraging",level=0,count=4,ingredients={wood=2},support=true},
}
B.open_gate="build_gate_open"
B.finishes={"natural","light","dark","sage","slate"}
B.finish_labels={natural="Natural",light="Pale / whitewashed",dark="Dark",sage="Sage green",slate="Slate blue"}
function B.finishable(id)
    return id==B.open_gate or (B.pieces[id]~=nil and id~="build_lamp")
end
function B.variant(id,finish)
    if not B.finishable(id) or not B.finish_labels[finish] then return nil end
    return finish=="natural" and id or id.."_finish_"..finish
end
function B.decode(id)
    if type(id)~="string" then return nil end
    if B.pieces[id] or id==B.open_gate then return id,"natural" end
    local base,finish=id:match("^(build_[a-z_]+)_finish_([a-z]+)$")
    if base and finish~="natural" and B.variant(base,finish)==id then return base,finish end
end
B.finish_recipe={id="finish_kit",label="Finishing kit",skill="foraging",level=0,
    output="finish_kit",count=8,ingredients={wood=1,fiber=2,stone=1},category="building"}
local function integer(v) return type(v)=="number" and v%1==0 end
local function inside(x,z,x1,z1,x2,z2) return x>=x1 and x<=x2 and z>=z1 and z<=z2 end
function B.site(M,S,pos)
    if not pos or not integer(pos.x) or not integer(pos.y) or not integer(pos.z) then return false end
    local x,y,z=pos.x,pos.y,pos.z
    if y<9 or y>18 or M.zone(x,z)~="farm" or S.reserved(x,z) then return false end
    local house=S.plot("farmhouse")
    if inside(x,z,house.x-2,house.z-2,house.x+house.w+1,house.z+house.d+1) then return false end
    -- Keep shipping access, spawn and animal grazing plots intact.
    if inside(x,z,-114,29,-108,35) or inside(x,z,-104,29,-96,35)
        or inside(x,z,-144,65,-134,79) or inside(x,z,-127,73,-111,86) then return false end
    return true
end
function B.adjacent(a,b)
    return a and b and math.abs(a.x-b.x)+math.abs(a.y-b.y)+math.abs(a.z-b.z)==1
end
function B.anchor(M,S,target,under,name,owner,player)
    if not B.site(M,S,target) or not B.adjacent(target,under) then return false end
    if name=="lifecraft_world:grass" then
        return under.x==target.x and under.z==target.z and under.y==8 and target.y==9
    end
    local key=B.decode(name:match("^lifecraft_life:(.+)$"))
    return key and B.pieces[key] and B.pieces[key].support and owner==player
        and player~="" and B.site(M,S,under) or false
end
-- Player-specific horizontal orientation, independent of item stacks.
B.directions={"+Z","+X","-Z","-X"}
function B.rotation(raw,automatic)
    local n=tonumber(raw)
    if n and n%1==0 and n>=0 and n<=3 then return n end
    return math.floor(tonumber(automatic) or 0)%4
end
function B.turn(raw,automatic)
    return (B.rotation(raw,automatic)+1)%4
end
function B.rotation_label(raw,automatic)
    local n=B.rotation(raw,automatic)
    return (n*90).." deg ("..B.directions[n+1]..")"
end
function B.recipe(id)
    local d=B.pieces[id]
    if not d then return nil end
    return {id=id,label=d.label,skill=d.skill,level=d.level,output=id,count=d.count,ingredients=d.ingredients,category="building"}
end
return B
