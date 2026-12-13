local I=dofile("mods/lifecraft_life/inventory_rules.lua")
local F=dofile("mods/lifecraft_life/furniture_rules.lua")
local C=dofile("mods/lifecraft_life/craft_rules.lua")
assert(I.next_upgrade(12).size==24 and I.next_upgrade(24).size==40 and not I.next_upgrade(40))
assert(I.next_upgrade(12).price==2000 and I.next_upgrade(24).price==10000)
assert(I.size(40,12)==40 and I.size(24,60)==60)
assert(I.rows(12)==1 and I.rows(24)==2 and I.rows(40)==4)
local methods={}
local function copy(x)
    if x=="" then x={name="",count=0,meta=""} end
    return setmetatable({name=x.name,count=x.count,meta=x.meta},{__index=methods})
end
function methods:is_empty() return self.count==0 end
function methods:get_name() return self.name end
function methods:to_string() return self.name..":"..self.meta..":"..self.count end
function methods:add_item(other)
    local rem=copy(other)
    if self.name==rem.name and self.meta==rem.meta then
        local n=math.min(99-self.count,rem.count)
        self.count=self.count+n; rem.count=rem.count-n
    end
    return rem
end
local a={}
for i=1,16 do a[i]=copy("") end
a[1]=copy({name="axe",count=1,meta="gold"})
a[4]=copy({name="stone",count=10,meta=""})
a[9]=copy({name="wood",count=60,meta=""})
a[10]=copy({name="wood",count=50,meta=""})
a[11]=copy({name="axe",count=1,meta="iron"})
a[12]=copy({name="axe",count=1,meta="copper"})
local b=I.organize(a,copy)
for i=1,8 do assert(a[i]:to_string()==b[i]:to_string()) end
assert(b[9].name=="axe" and b[9].meta=="copper")
assert(b[10].name=="axe" and b[10].meta=="iron")
assert(b[11].name=="wood" and b[11].count==99 and b[12].count==11)
assert(a[9].count==60 and a[10].count==50)
assert(F.inside({x=-120,y=9,z=36},false))
assert(not F.inside({x=-120,y=9,z=49},false))
assert(F.inside({x=-120,y=9,z=49},true))
assert(not F.inside({x=0,y=9,z=0},true))
for _,key in ipairs(F.order) do
    local found
    for _,r in ipairs(C.recipes) do if r.id==key then found=r end end
    assert(found and found.output==key and found.level==F.items[key].level)
end
print("Backpack, inventory sorting and furniture rules passed")
