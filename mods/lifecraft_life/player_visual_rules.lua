local P={}
P.frames={idle={x=1,y=20},walk={x=21,y=40},dig={x=41,y=60},walk_dig={x=61,y=80},ride={x=81,y=100}}
P.speed=30
function P.state(controls,velocity,attached)
 if attached then return "ride" end
 local moving=(controls.up or controls.down or controls.left or controls.right) and velocity and (velocity.x^2+velocity.z^2)>0.025
 local dig=controls.dig or controls.LMB or controls.place or controls.RMB
 if moving then return dig and "walk_dig" or "walk" end
 return dig and "dig" or "idle"
end
P.cameras={first={mode="first",back={x=0,y=0,z=0}},third={mode="third",back={x=0,y=8,z=3}},free={mode="any",back={x=0,y=8,z=3}}}
return P
