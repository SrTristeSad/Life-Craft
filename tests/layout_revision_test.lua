local R=dofile("mods/lifecraft_world/layout_revision.lua")
assert(R.latest==10)
for n=1,10 do assert(R.valid(n) and R.choose(n,false)==n and R.choose(n,true)==n) end
assert(R.choose(0,false)==10 and R.choose(nil,false)==10)
assert(R.choose(0,true)==1 and R.choose(nil,true)==1)
for _,n in ipairs({-1,11,1.5,"10"}) do assert(not R.valid(n) and R.choose(n,false)==1) end
print("Fresh-world revision 10, stored revisions 1 through 10 and explicit legacy recovery passed")
