local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core

local levelTracker = CreateFrame("Frame")
levelTracker:RegisterEvent("PLAYER_LEVEL_UP")
levelTracker:SetScript("OnEvent", function()
    Data.playerLevel = UnitLevel("player")
end)

local loginTracker = CreateFrame('Frame')
loginTracker:RegisterEvent('PLAYER_LOGIN')
loginTracker:SetScript('OnEvent', function()
    Data.playerLevel = UnitLevel("player")
    local settings = CopyTable(Data.settings)
    for _, setting in ipairs(settings) do
        setting.func = Core[setting.func]
        if setting.func and type(setting.func) == 'function' then
            setting.func(HANDB[setting.key])
        end
    end
    local HaUI = HarreksAdvancedUI or {}
    local LAMB = NS.LibAdvancedMenuBuilder
    local category = LAMB.CreateOptionsPanel(settings, HANDB, 'Advanced Nameplates', 'vertical', HaUI.settingsCategory)
    SLASH_HARREKSADVANCEDNAMEPLATES1 = "/han"
    SlashCmdList.HARREKSADVANCEDNAMEPLATES = function()
        if InCombatLockdown() then
            print('|cnNORMAL_FONT_COLOR:AdvancedNameplates:|r Settings can\'t be opened in combat.')
        else
            Settings.OpenToCategory(category.ID)
        end
    end
end)