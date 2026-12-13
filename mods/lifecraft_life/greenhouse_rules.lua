local G={}
G.plot={x=-91,z=66,w=13,d=11}
G.flowers={tulip=true,sunflower=true}
G.honey_order={"honey","tulip_honey","sunflower_honey"}
G.honey_prices={honey=100,tulip_honey=160,sunflower_honey=200}
G.honey_days=4
function G.inside(pos)
    local h=G.plot
    return pos.x>h.x and pos.x<h.x+h.w-1 and pos.z>h.z and pos.z<h.z+h.d-1 and pos.y>=8 and pos.y<=10
end
function G.can_plant(crop,season,greenhouse) return greenhouse or crop.season==season end
function G.honey(flower)
    return G.flowers[flower] and flower.."_honey" or "honey"
end
function G.honey_ready(start,day) return start>0 and day>=start+G.honey_days end
return G
