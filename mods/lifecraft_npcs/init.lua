local path=core.get_modpath(core.get_current_modname())
lifecraft_npcs={rules=dofile(path.."/rules.lua"),active={}}
lifecraft_npcs.activities=dofile(path.."/activity_rules.lua")
dofile(path.."/social.lua")
dofile(path.."/relationships.lua")
dofile(path.."/entities.lua")
dofile(path.."/calendar.lua")
dofile(path.."/encounters.lua")
