local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core
local Ui = NS.Ui
local LAMB = NS.LibAdvancedMenuBuilder
local Version = NS.Version

local levelTracker = CreateFrame("Frame")
levelTracker:RegisterEvent("PLAYER_LEVEL_UP")
levelTracker:SetScript("OnEvent", function()
    Data.playerLevel = UnitLevel("player")
end)

--Debuff tracking needs to react to spec changes, and to retry registrations deferred due to combat lockdown
local specTracker = CreateFrame('Frame')
specTracker:RegisterEvent('ACTIVE_PLAYER_SPECIALIZATION_CHANGED')
specTracker:RegisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
specTracker:RegisterEvent('PLAYER_REGEN_ENABLED')
specTracker:SetScript('OnEvent', function(_, event)
    if event == 'PLAYER_REGEN_ENABLED' then
        if Data.pendingDebuffRefresh then
            Data.pendingDebuffRefresh = nil
            Util.RefreshDebuffTracking()
        end
    else
        Util.RefreshDebuffTracking()
    end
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

        Util.NormalizeSavedIndicators()
        Util.BuildSpecDisplayList()
        Util.UpdatePlayerSpec()
        local Options = HANDB.options
        if not Options.editingSpec or not Data.specDisplay[Options.editingSpec] then
            Options.editingSpec = Data.playerSpec
        end

        --local designer = Ui.GetDesignerFrame()
        --local designerCategory = LAMB.CreateOptionsPanel(designer, nil, 'Debuff Designer', 'canvas', category)

        --If the container exists, register hanp as a component
        if HAUS and HAUS.RegisterComponent and type(HAUS.RegisterComponent) == 'function' then
            HAUS.RegisterComponent('HarreksAdvancedNameplates', Version, category.ID)
        end

        SLASH_HARREKSADVANCEDNAMEPLATES1 = "/hanp"
        SlashCmdList.HARREKSADVANCEDNAMEPLATES = function(msg)
            if InCombatLockdown() then
                print('|cnNORMAL_FONT_COLOR:AdvancedNameplates:|r Settings can\'t be opened in combat.')
            else
                if msg == 'des' then
                    Settings.OpenToCategory(designerCategory.ID)
                else
                    Settings.OpenToCategory(category.ID)
                end
            end
        end
    end
end)