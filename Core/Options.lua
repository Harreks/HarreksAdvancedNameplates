local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core
local Ui = NS.Ui

function Core.NameOnlyFriendlyNameplates(value)
    if not InCombatLockdown() then
        if value then Util.EnableFriendlyNameplates() end
        C_CVar.SetCVar('nameplateShowOnlyNameForFriendlyPlayerUnits', value and 1 or 0)
    end
end

function Core.ClassColoredFriendlyNameplates(value)
    if not InCombatLockdown() then
        if value then Util.EnableFriendlyNameplates() end
        C_CVar.SetCVar('nameplateUseClassColorForFriendlyPlayerUnitNames', value and 1 or 0)
    end
end

function Core.RemoveRealmFriendlyNameplates(value)
    if value then
        Util.EnableFriendlyNameplates()
        TextureLoadingGroupMixin.RemoveTexture({ textures = NamePlateFriendlyFrameOptions }, "updateNameUsesGetUnitName")
    end
end

function Core.HandleNameplateColorAdded(unit)
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if nameplate and Util.IsValidFrameForRecoloring(nameplate.UnitFrame) then
        local color = Util.GetNameplateColorForUnit(unit)
        Data.unitColorMap[unit] = color
        Util.ColorNameplateHealthBar(nameplate.UnitFrame.healthBar, color)
    end
end

function Core.HandleNameplateColorRemoved(unit)
    if Data.unitColorMap[unit] ~= nil then
        Data.unitColorMap[unit] = nil
    end
end

function Core.ColorNameplates(value)
    if value then
        Util.SetupEventTracker()
        Util.ColorAllNameplates()
    end
end

function Core.HandleCriteriaProgressAdded(unit)
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)

    if nameplate then
        local _, _, progressStr = C_ScenarioInfo.GetUnitCriteriaProgressValues(unit)
        if progressStr then
            local frame = Ui.CriteriaFramePool:Acquire()
            frame.text:SetText(string.format("%s%%", progressStr))
            frame:SetParent(nameplate.UnitFrame)
            frame:SetPoint("TOPRIGHT", nameplate.UnitFrame, "TOPRIGHT", -5, -5)
            frame:Show()
            Data.unitCriteriaMap[unit] = frame
        end
    end
end

function Core.HandleCriteriaProgressRemoved(unit)
    if Data.unitCriteriaMap[unit] then
        Ui.CriteriaFramePool:Release(Data.unitCriteriaMap[unit])
        Data.unitCriteriaMap[unit] = nil
    end
end

function Core.ShowCriteriaProgress(value)
    if value then
        Util.SetupEventTracker()
        local nameplates = C_NamePlate.GetNamePlates()
        for _, nameplate in ipairs(nameplates) do
            Core.HandleCriteriaProgressAdded(nameplate.unitToken)
        end
    else
        for _, frame in pairs(Data.unitCriteriaMap) do
            Ui.CriteriaFramePool:Release(frame)
        end
        wipe(Data.unitCriteriaMap)
    end
end

function Core.HandleDebuffTrackingAdded(unit)
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if nameplate then
        Core.RegisterEngine(nameplate.UnitFrame, unit)
    end
end

function Core.HandleDebuffTrackingRemoved(unit)
    Core.UnregisterEngineForUnit(unit)
end

function Core.ToggleDebuffTracking(value)
    if value then
        Util.SetupEventTracker()
        local nameplates = C_NamePlate.GetNamePlates()
        for _, nameplate in ipairs(nameplates) do
            Core.RegisterEngine(nameplate.UnitFrame, nameplate.unitToken)
        end
    else
        for unit in pairs(Data.debuffTrackedFrames) do
            Core.UnregisterEngineForUnit(unit)
        end
    end
end

hooksecurefunc("CompactUnitFrame_UpdateHealthColor", function(frame)
    if frame.unit and Data.unitColorMap[frame.unit] then
        local nameplate = C_NamePlate.GetNamePlateForUnit(frame.unit)
        if nameplate and Util.IsValidFrameForRecoloring(nameplate.UnitFrame) then
            Util.ColorNameplateHealthBar(frame.healthBar, Data.unitColorMap[frame.unit])
        end
    end
end)