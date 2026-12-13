local path=core.get_modpath(core.get_current_modname())
lifecraft_life={rules=dofile(path.."/rules.lua")}
dofile(path.."/clock.lua")
dofile(path.."/skills.lua")
dofile(path.."/professions.lua")
dofile(path.."/farming.lua")
dofile(path.."/gathering.lua")
dofile(path.."/economy.lua")
dofile(path.."/crafting.lua")
