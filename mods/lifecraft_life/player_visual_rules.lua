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
P.eye_height=1.62
P.recovery_pitch=.30
-- Luanti offsets are in render units (ten per map node). The default
-- third-person view aims from higher up and farther behind the avatar.
-- Use absolute FOVs, not a multiplier of an unknown client setting.
P.cameras={
 first={mode="first",back={x=0,y=0,z=0},fov=78},
 third={mode="third",back={x=0,y=9,z=-4},fov=82},
 free={mode="any",back={x=0,y=9,z=-4},fov=82},
 farm={mode="third",back={x=0,y=15,z=-5},fov=86},
 shoulder={mode="third",back={x=4,y=5,z=-3},fov=78},
 close={mode="third",back={x=0,y=3,z=0},fov=72},
}
function P.camera_name(mode)
 return P.cameras[mode] and mode or P.default_camera
end
-- Keep an existing deliberate camera choice. A new save starts looking
-- slightly down rather than at the horizon; explicit reset does the same.
function P.camera_plan(mode,reset)
 local name=P.camera_name(reset and P.default_camera or mode)
 return P.cameras[name],name,(reset or mode=="") and P.recovery_pitch or nil
end
return P
