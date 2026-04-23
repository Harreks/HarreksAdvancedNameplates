local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core

function Util.GetNameplateColorForUnit(unit)
    local color = 'FFFF0000'
    local level = UnitEffectiveLevel(unit)
    if level == Data.playerLevel + 2 then
        color = HANDB['nameplateBossColor']
    elseif level == Data.playerLevel + 1 then
        color = HANDB['nameplateMinibossColor']
    elseif level == Data.playerLevel then
        local class = UnitClassBase(unit)
        if class == "PALADIN" then
            color = HANDB['nameplateCasterColor']
        else
            color = HANDB['nameplateMeleeColor']
        end
    end
    return color
end

function Util.IsValidFrameForRecoloring(unitFrame)
    if
        unitFrame and
        HANDB['colorNameplates'] and
        not unitFrame:IsFriend() and
        not unitFrame:IsPlayer() and
        UnitClassification(unitFrame.unit) == "elite"
    then
        return true
    else
        return false
    end
end

function Util.ColorNameplateHealthBar(healthBar, color)
    local colorObject = CreateColorFromHexString(color)
    if colorObject then
        local colorR, colorG, colorB, colorA= colorObject:GetRGBA()
        healthBar:SetStatusBarColor(colorR, colorG, colorB, colorA)
    end
end

function Util.ColorAllNameplates()
    local nameplates = C_NamePlate.GetNamePlates()
    for _, nameplate in ipairs(nameplates) do
        if Util.IsValidFrameForRecoloring(nameplate.UnitFrame) then
            local unit = nameplate.unitToken
            local color = Util.GetNameplateColorForUnit(unit)
            Data.unitColorMap[unit] = color
            Util.ColorNameplateHealthBar(nameplate.UnitFrame.healthBar, Data.unitColorMap[unit])
        end
    end
end

function Util.SetupEventTracker()
    if not Util.eventTracker then
        Util.eventTracker = CreateFrame("Frame")
        Util.eventTracker:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        Util.eventTracker:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        Util.eventTracker:SetScript("OnEvent", function(_, event, unit)
            if event == "NAME_PLATE_UNIT_ADDED" then
                if HANDB['colorNameplates'] then
                    Core.HandleNameplateColorAdded(unit)
                end
                if HANDB['showCriteriaProgress'] then
                    Core.HandleCriteriaProgressAdded(unit)
                end
            elseif event == "NAME_PLATE_UNIT_REMOVED" then
                if HANDB['colorNameplates'] then
                    Core.HandleNameplateColorRemoved(unit)
                end
                if HANDB['showCriteriaProgress'] then
                    Core.HandleCriteriaProgressRemoved(unit)
                end
            end
        end)
    end
end

function Util.EnableFriendlyNameplates()
    C_CVar.SetCVar('UnitNameFriendlyPlayerName', 1)
    C_CVar.SetCVar('nameplateShowFriendlyPlayers', 1)
end