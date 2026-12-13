local B=dofile("mods/lifecraft_life/building_rules.lua")
assert(B.rotation("",3)==3 and B.rotation("auto",2)==2)
assert(B.rotation("0",3)==0 and B.rotation("1",0)==1 and B.rotation("3",0)==3)
assert(B.rotation("9",2)==2 and B.rotation("1.2",3)==3)
assert(B.rotation("-1",1)==1 and B.rotation("broken",0)==0)
assert(B.turn("3",0)==0 and B.turn("",1)==2)
for i=0,3 do assert(B.rotation_label(tostring(i),0):find(tostring(i*90).." deg",1,true)) end
print("Automatic and locked rotations and wraparound passed")
