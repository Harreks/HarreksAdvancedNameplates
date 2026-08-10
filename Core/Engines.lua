local _, NS = ...
local Data = NS.Data
local Ui = NS.Ui
local Core = NS.Core

function Core.RegisterEngine(unitFrame, unit)
    if not unitFrame or not unit then return end

    --Creating/enabling an AuraContainer in combat is a hard client error, so defer until PLAYER_REGEN_ENABLED
    if InCombatLockdown() then
        Data.pendingDebuffRefresh = true
        return
    end

    Core.UnregisterEngine(unitFrame)

    local specIndicators = Data.playerSpec and HANDB.savedIndicators[Data.playerSpec]
    if not specIndicators or #specIndicators == 0 then return end

    local container = CreateFrame("AuraContainer", nil, unitFrame, "CustomAuraContainerTemplate")
    container:SetAllPoints(unitFrame)
    container:SetUnit(unit)

    local healthTexture = unitFrame.healthBar and unitFrame.healthBar:GetStatusBarTexture()
    for i, indicator in ipairs(specIndicators) do
        if indicator.SpellID then
            container:AddAuraSlot("slot_" .. i, "PLAYER|HARMFUL", {
                candidateFilters = {
                    includeSpellIDs = {
                        [indicator.SpellID] = true
                    }
                },
                initializeFrame = function(btn)
                    Ui.SetupIndicatorFrame(btn, indicator, healthTexture)
                end
            })
        end
    end

    container:SetEnabled(true)
    unitFrame.hanpContainer = container
    Data.debuffTrackedFrames[unit] = unitFrame
end

function Core.UnregisterEngine(unitFrame)
    if unitFrame and unitFrame.hanpContainer then
        unitFrame.hanpContainer:SetEnabled(false)
        unitFrame.hanpContainer:Hide()
        unitFrame.hanpContainer = nil
    end
end

--Nameplate unit frames are pooled/reused by Blizzard and already have their unit token cleared
--by the time NAME_PLATE_UNIT_REMOVED reaches us, so we look the frame up from our own cache instead
function Core.UnregisterEngineForUnit(unit)
    local unitFrame = Data.debuffTrackedFrames[unit]
    if unitFrame then
        Core.UnregisterEngine(unitFrame)
        Data.debuffTrackedFrames[unit] = nil
    end
end
