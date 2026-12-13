local C={}
C.order={"coop","barn","house_upgrade","stable"}
C.projects={
    stable={label="Stable and horse",gold=10000,wood=150,stone=50,days=2},
    coop={label="Coop",gold=4000,wood=300,stone=100,days=2},
    barn={label="Barn",gold=6000,wood=350,stone=150,days=2},
    house_upgrade={label="Farmhouse extension",gold=10000,wood=450,stone=0,days=3},
}
function C.can_order(state,id,gold,wood,stone)
    local p=C.projects[id]
    if not p or state.done[id] or state.job then return false end
    return gold>=p.gold and wood>=p.wood and stone>=p.stone
end
function C.new() return {done={}} end
function C.start(state,id,day)
    if not C.projects[id] or state.done[id] or state.job then return false end
    state.job={id=id,due=day+C.projects[id].days}
    return true
end
function C.ready(state,day) return state.job and day>=state.job.due end
function C.finish(state)
    if not state.job then return false end
    state.done[state.job.id]=true
    state.job=nil
    return true
end
return C
