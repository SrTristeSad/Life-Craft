local T=dofile("mods/lifecraft_life/craft_transaction.lua")
local P="lifecraft_life:"
local p={x=0,y=9,z=0}
local order=T.ordered(p,{
    {x=4,y=9,z=0},{x=1,y=9,z=0},{x=-1,y=9,z=0},{x=1,y=9,z=0},
    {x=3,y=9,z=3},{x=0,y=14,z=0},{x=0,y=10,z=0},
})
assert(#order==4 and order[1].x==-1 and order[2].y==10 and order[3].x==1 and order[4].x==4)
local methods={}
local function copy(value)
    local name,count,tag
    if type(value)=="string" then name=value; count=value=="" and 0 or 1; tag=""
    else name,count,tag=value.name,value.count,value.tag end
    return setmetatable({name=name,count=count,tag=tag},{__index=methods})
end
function methods:get_name() return self.name end
function methods:get_count() return self.count end
function methods:get_stack_max() return self.name==P.."tool" and 1 or 99 end
function methods:is_empty() return self.count==0 end
function methods:set_count(n) self.count=n; if n==0 then self.name=""; self.tag="" end end
function methods:take_item(n) self:set_count(math.max(0,self.count-n)) end
function methods:add_item(other)
    local remainder=copy(other)
    if self:is_empty() then self.name,self.tag=other.name,other.tag end
    if self.name==other.name and self.tag==other.tag then
        local moved=math.min(self:get_stack_max()-self.count,other.count)
        self.count=self.count+moved
        remainder:take_item(moved)
    end
    return remainder
end
local function stack(name,n,tag) return copy({name=P..name,count=n,tag=tag or ""}) end
local recipe={ingredients={wood=3},output="wall",count=4}
local original={{stack("wood",2),copy("")},{stack("wood",8),stack("stone",4)},{stack("wood",20)}}
assert(T.counts(original).wood==30)
local lists,changed=T.plan(recipe,10,original,copy)
assert(lists and changed[1] and changed[2] and changed[3])
assert(lists[1][1]:get_name()==P.."wall" and lists[1][1]:get_count()==40)
assert(lists[2][1]:is_empty() and lists[2][2]:get_count()==4 and lists[3][1]:is_empty())
assert(original[1][1]:get_count()==2 and original[2][1]:get_count()==8 and original[3][1]:get_count()==20)
local a,b,err=T.plan(recipe,5,{{stack("stone",99)},{stack("wood",20)}},copy)
assert(not a and not b and err=="Inventory full.")
a,b,err=T.plan(recipe,10,{{copy("")},{stack("wood",29)}},copy)
assert(not a and not b and err=="Missing materials.")
local multi={{copy(""),copy(""),copy("")},{stack("wood",30)}}
a,b=T.plan({ingredients={wood=1},output="wall",count=20},10,multi,copy)
assert(a and a[1][1]:get_count()==99 and a[1][2]:get_count()==99 and a[1][3]:get_count()==2)
a,b,err=T.plan({ingredients={wood=1},output="tool",count=1},5,{{copy(""),copy("")},{stack("wood",5)}},copy)
assert(not a and err=="Inventory full.")
a,b=T.plan(recipe,1,{{stack("wood",3),stack("wall",2,"custom")},{stack("wood",10)}},copy)
assert(a and b[1] and not b[2] and a[1][2].tag=="custom" and a[1][2]:get_count()==2)
print("Craft transactions, source ordering, rollback, stack limits and metadata passed")
