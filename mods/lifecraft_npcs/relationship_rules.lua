local R={}
R.thresholds={2,4,6}
R.eligible={mira=true,bram=true,elin=true,rowan=true,ada=true}
function R.new() return {events={},status="single"} end
function R.next_event(s,id,hearts)
    local completed=s.events[id] or {}
    for _,h in ipairs(R.thresholds) do
        if not completed[tostring(h)] then
            if hearts>=h then return h end
            return
        end
    end
end
function R.complete(s,id,hearts,event,choice)
    if (choice~=1 and choice~=2) or R.next_event(s,id,hearts)~=event then return false end
    s.events[id]=s.events[id] or {}
    s.events[id][tostring(event)]=choice
    return true
end
function R.can_date(s,id,hearts)
    local completed=s.events[id] or {}
    return R.eligible[id] and s.status=="single" and hearts>=8 and completed["6"]~=nil
end
function R.date(s,id,hearts)
    if not R.can_date(s,id,hearts) then return false end
    s.partner=id
    s.status="dating"
    return true
end
function R.can_propose(s,id,hearts,house)
    return s.status=="dating" and s.partner==id and hearts>=10 and house==true
end
function R.propose(s,id,hearts,house,day)
    if not R.can_propose(s,id,hearts,house) then return false end
    s.status="engaged"
    s.wedding_day=day+3
    return true
end
function R.wedding_ready(s,day)
    return s.status=="engaged" and day>=s.wedding_day
end
function R.marry(s,day)
    if not R.wedding_ready(s,day) then return false end
    s.status="married"
    s.married_day=day
    s.wedding_day=nil
    return true
end
function R.breakup(s,id)
    if s.partner~=id or (s.status~="dating" and s.status~="engaged") then return false end
    s.partner=nil
    s.status="single"
    s.wedding_day=nil
    return true
end
return R
