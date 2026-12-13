-- A separate vertical stack of sealed rooms within the finite region.
local M={count=15,x1=111,x2=139,z1=127,z2=155,entrance={x=125,y=9,z=122}}
function M.floor_y(level) return -12-(level-1)*12 end
function M.spawn(level) return {x=125,y=M.floor_y(level)+1,z=130} end
function M.exit(level) return {x=123,y=M.floor_y(level)+1,z=130} end
function M.down(level) return {x=125,y=M.floor_y(level)+1,z=152} end
function M.lift(level) return {x=127,y=M.floor_y(level)+1,z=130} end
function M.level_at(p)
    if not p or p.x<M.x1 or p.x>M.x2 or p.z<M.z1 or p.z>M.z2 then return end
    local level=math.floor((-12-p.y+6)/12)+1
    if level>=1 and level<=M.count and p.y>=M.floor_y(level) and p.y<=M.floor_y(level)+6 then return level end
    -- At the bottom of a room the above rounding can refer to the room above.
    for i=1,M.count do if p.y>=M.floor_y(i) and p.y<=M.floor_y(i)+6 then return i end end
end
function M.checkpoint(level) return level==1 or level%5==0 end
function M.enemy(level) return {x=125,y=M.floor_y(level)+1,z=143} end
function M.ore(level,x,z)
    if x<114 or x>136 or z<134 or z>149 or (x>=123 and x<=127) then return end
    local n=(x*83+z*137+level*191)%101
    if n<5 then return "mine_coal" end
    if n<15 then return level>=10 and "mine_gold" or level>=5 and "mine_iron" or "mine_copper" end
    if n<26 then return "mine_rock" end
end
function M.node(x,y,z)
    if x==M.entrance.x and y==M.entrance.y and z==M.entrance.z then return "mine_entrance" end
    if x<M.x1 or x>M.x2 or z<M.z1 or z>M.z2 or y> -6 or y<M.floor_y(M.count) then return end
    local level=M.level_at({x=x,y=y,z=z})
    if not level then return end
    local dy=y-M.floor_y(level)
    if dy==0 or dy==6 or x==M.x1 or x==M.x2 or z==M.z1 or z==M.z2 then return "mine_wall" end
    if dy==1 then
        if x==123 and z==130 then return "mine_exit" end
        if x==127 and z==130 and M.checkpoint(level) then return "mine_lift" end
        if x==125 and z==152 and level<M.count then return "mine_down" end
        local ore=M.ore(level,x,z)
        if ore then return ore end
    end
    if dy==4 and (x==113 or x==137) and (z==134 or z==143 or z==151) then return "mine_lamp" end
    return "air"
end
return M
