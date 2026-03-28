--Initialize tables
local addonName, NS = ...
NS.Data = {}
NS.Util = {}
NS.Core = {}
NS.Version = C_AddOns.GetAddOnMetadata(addonName, 'Version')

--Initialize saved variables
HANDB = HANDB or {}
if HANDB.version ~= NS.Version then
    HANDB.version = NS.Version
end

print('|cnNORMAL_FONT_COLOR:AdvancedNameplates|r v' .. HANDB.version .. ' by Harrek. use |cnNORMAL_FONT_COLOR:/han|r to open the settings.')