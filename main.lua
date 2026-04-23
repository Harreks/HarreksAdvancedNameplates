local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core
local LAMB = NS.LibAdvancedMenuBuilder
local Version = NS.Version

local levelTracker = CreateFrame("Frame")
levelTracker:RegisterEvent("PLAYER_LEVEL_UP")
levelTracker:SetScript("OnEvent", function()
    Data.playerLevel = UnitLevel("player")
end)

local loadTracker = CreateFrame('Frame')
loadTracker:RegisterEvent('ADDON_LOADED')
loadTracker:SetScript('OnEvent', function(_, _, addonName)
    if addonName == 'HarreksAdvancedNameplates' then
        Data.playerLevel = UnitLevel("player")
        local settings = CopyTable(Data.settings)
        for _, setting in ipairs(settings) do
            setting.func = Core[setting.func]
            if setting.func and type(setting.func) == 'function' then
                setting.func(HANDB[setting.key])
            end
        end
        local HAUS = HarreksAdvancedUiSuite or {}
        local parent = HAUS and HAUS.settingsCategory or nil
        local category = LAMB.CreateOptionsPanel(settings, HANDB, 'Advanced Nameplates ' .. Version, 'vertical', parent)

        --If the container exists, register hanp as a component
        if HAUS and HAUS.RegisterComponent and type(HAUS.RegisterComponent) == 'function' then
            HAUS.RegisterComponent('HarreksAdvancedNameplates', Version, category.ID)
        end

        SLASH_HARREKSADVANCEDNAMEPLATES1 = "/hanp"
        SlashCmdList.HARREKSADVANCEDNAMEPLATES = function()
            if InCombatLockdown() then
                print('|cnNORMAL_FONT_COLOR:AdvancedNameplates:|r Settings can\'t be opened in combat.')
            else
                Settings.OpenToCategory(category.ID)
            end
        end
    end
end)