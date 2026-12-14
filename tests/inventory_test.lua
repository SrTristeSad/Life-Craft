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
function methods:get_count() return self.count end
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

-- The mock uses the same stack compatibility contract as ItemStack.
local function empty(n)
    local a={}
    for j=1,n do a[j]=copy("") end
    return a
end
local function stack(name,count,meta)
    return copy({name=name,count=count,meta=meta or ""})
end
local bag,box=empty(12),empty(3)
bag[1]=stack("wood",30)
bag[9]=stack("wood",50)
bag[10]=stack("stone",20)
bag[11]=stack("axe",1,"gold")
box[1]=stack("wood",80)
box[2]=stack("axe",1,"iron")
local a,b,n=I.transfer(bag,box,copy,8,0,true)
assert(n==19 and b[1].count==99 and a[9].count==31)
assert(a[1].count==30 and a[10].count==20 and a[11].meta=="gold" and b[3]:is_empty())
assert(bag[9].count==50 and box[1].count==80)
a,b,n=I.transfer(a,b,copy,8,0,false)
assert(n==31 and b[3].name=="wood" and b[3].count==31)
assert(a[9]:is_empty() and a[10].count==20 and a[11].meta=="gold" and b[2].meta=="iron")
local dst=empty(10)
dst[1]=stack("wood",1)
a,b,n=I.transfer(b,dst,copy,0,8,false)
assert(n==100 and b[1].count==1 and b[9].count==99 and b[10].name=="axe" and b[10].meta=="iron")
assert(a[3].count==31 and a[1]:is_empty() and a[2]:is_empty())
local sorted=I.organize({stack("wood",12),stack("wood",24),stack("axe",1,"gold")},copy,0)
assert(sorted[1].meta=="gold" and sorted[2].count==36 and sorted[3]:is_empty())
assert(I.category("lifecraft_life:axe","tool",{}, {})==1)
assert(I.category("lifecraft_life:turnip_seed","craft",{}, {})==2)
assert(I.category("lifecraft_life:turnip_gold","craft",{turnip=true},{})==3)
assert(I.category("lifecraft_life:wood","craft",{}, {})==4)
assert(I.category("lifecraft_life:cheese","craft",{}, {cheese={sale=230}})==5)
assert(I.category("lifecraft_life:build_door","craft",{}, {})==6)
print("Storage transfers, partial capacity, protected hotbar, metadata and categories passed")

assert(F.storage.cabinet.capacity==24 and F.storage.storage_chest.capacity==24 and F.storage.storage_chest_large.capacity==48)
local page,pages,offset,rows=F.storage_page(48,2)
assert(page==2 and pages==2 and offset==24 and rows==3)
page,pages,offset,rows=F.storage_page(24,99)
assert(page==1 and pages==1 and offset==0 and rows==3)
assert(F.storage_name("  Summer seeds  ")=="Summer seeds")
assert(F.storage_name("Seeds; [summer]")=="Seeds; [summer]")
assert(F.storage_name("")=="" and F.storage_name("  ")=="")
assert(not F.storage_name(string.rep("x",49)) and not F.storage_name("bad\nname"))
assert(F.storage_floor("storage_chest","lifecraft_world:grass",false,false,true))
assert(not F.storage_floor("cabinet","lifecraft_world:grass",false,false,true))
assert(not F.storage_floor("storage_chest","lifecraft_world:grass",false,false,false))
assert(F.storage_floor("storage_chest_large","lifecraft_life:build_floor",false,true,false))
assert(not F.storage_floor("storage_chest","lifecraft_life:build_floor",false,false,false))
print("Storage recipes, capacities, pagination, names and placement passed")
