local path=core.get_modpath(core.get_current_modname())
lifecraft_npcs={rules=dofile(path.."/rules.lua"),active={}}
dofile(path.."/social.lua")
dofile(path.."/relationships.lua")
dofile(path.."/entities.lua")
dofile(path.."/calendar.lua")
