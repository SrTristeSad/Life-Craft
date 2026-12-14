local P={}
P.frames={idle={x=1,y=20},walk={x=21,y=40},dig={x=41,y=60},walk_dig={x=61,y=80},ride={x=81,y=100},
 sit={x=101,y=120},carry={x=121,y=140},walk_carry={x=141,y=160}}
P.speed=30
P.resources={wood=true,hardwood=true,stone=true,coal=true,fiber=true,herb=true,apple=true}
function P.carry(name,crops)
 if type(name)~="string" then return false end
 local key=name:match("^lifecraft_life:(.+)$")
 if not key then return false end
 if P.resources[key] then return true end
 local base=key:match("^([a-z]+)_silver$") or key:match("^([a-z]+)_gold$") or key
 return crops and crops[base]~=nil or false
end
function P.attachment(entity)
 return entity=="lifecraft_life:garden_seat" and "sit" or "ride"
end
function P.state(controls,velocity,attached,carrying,tool)
 if attached then return attached=="sit" and "sit" or "ride" end
 local moving=(controls.up or controls.down or controls.left or controls.right) and velocity and (velocity.x^2+velocity.z^2)>0.025
 if carrying then return moving and "walk_carry" or "carry" end
 local dig=not tool and (controls.dig or controls.LMB or controls.place or controls.RMB)
 if moving then return dig and "walk_dig" or "walk" end
 return dig and "dig" or "idle"
end
function P.fade_alpha(elapsed)
 return math.floor(255*math.max(0,1-math.max(0,elapsed)/1.2)+.5)
end
P.default_camera="third"
P.cameras={
 first={mode="first",back={x=0,y=0,z=0}},
 third={mode="third",back={x=0,y=5,z=1}},
 free={mode="any",back={x=0,y=5,z=1}},
 farm={mode="third",back={x=0,y=15,z=5},fov=1.12},
 shoulder={mode="third",back={x=6,y=4,z=0},fov=.96},
 close={mode="third",back={x=0,y=3,z=-4},fov=.90},
}
return P
