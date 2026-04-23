--Initialize tables
local addonName, NS = ...
NS.Data = {}
NS.Util = {}
NS.Core = {}
NS.Ui = {}
NS.Version = C_AddOns.GetAddOnMetadata(addonName, 'Version')

--Initialize saved variables
HANDB = HANDB or {}
if HANDB.version ~= NS.Version then
    HANDB.version = NS.Version
end

--[[
TODO:
- Add hit-rec editing options
- Add bright on purgeable setting
- change background color to something not transparent
]]