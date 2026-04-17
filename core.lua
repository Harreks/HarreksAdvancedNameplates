local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core

function Core.NameOnlyFriendlyNameplates(value)
    if not InCombatLockdown() then
        Util.EnableFriendlyNameplates()
        C_CVar.SetCVar('nameplateShowOnlyNameForFriendlyPlayerUnits', value and 1 or 0)
    end
end

function Core.ClassColoredFriendlyNameplates(value)
    if not InCombatLockdown() then
        Util.EnableFriendlyNameplates()
        C_CVar.SetCVar('nameplateUseClassColorForFriendlyPlayerUnitNames', value and 1 or 0)
    end
end

function Core.RemoveRealmFriendlyNameplates(value)
    if value then
        Util.EnableFriendlyNameplates()
        TextureLoadingGroupMixin.RemoveTexture({ textures = NamePlateFriendlyFrameOptions }, "updateNameUsesGetUnitName")
    end
end

function Core.ColorNameplates(value)
    if value then
        if not Core.nameplatePainter then
            Core.nameplatePainter = CreateFrame("Frame");
            Core.nameplatePainter:SetScript("OnEvent", function(_, event, unit)
                if event == "NAME_PLATE_UNIT_ADDED" then
                    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
                    if nameplate and Util.IsValidFrameForRecoloring(nameplate.UnitFrame) then
                        local color = Util.GetNameplateColorForUnit(unit)
                        Data.unitColorMap[unit] = color
                        Util.ColorNameplateHealthBar(nameplate.UnitFrame.healthBar, color)
                    end
                elseif event == "NAME_PLATE_UNIT_REMOVED" then
                    if Data.unitColorMap[unit] ~= nil then
                        Data.unitColorMap[unit] = nil
                    end
                end
            end)
        end
        Core.nameplatePainter:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        Core.nameplatePainter:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        Util.ColorAllNameplates()
    else
        if Core.nameplatePainter then
            Core.nameplatePainter:UnregisterAllEvents()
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