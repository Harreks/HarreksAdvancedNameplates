local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core
local Ui = NS.Ui

--Function to format decimals out for display (used by the designer's sliders)
local LAMB = NS.LibAdvancedMenuBuilder
Util.FormatForDisplay = LAMB.FormatForDisplay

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
                if HANDB['enableDebuffTracking'] then
                    Core.HandleDebuffTrackingAdded(unit)
                end
            elseif event == "NAME_PLATE_UNIT_REMOVED" then
                if HANDB['colorNameplates'] then
                    Core.HandleNameplateColorRemoved(unit)
                end
                if HANDB['showCriteriaProgress'] then
                    Core.HandleCriteriaProgressRemoved(unit)
                end
                if HANDB['enableDebuffTracking'] then
                    Core.HandleDebuffTrackingRemoved(unit)
                end
            end
        end)
    end
end

function Util.EnableFriendlyNameplates()
    C_CVar.SetCVar('UnitNameFriendlyPlayerName', 1)
    C_CVar.SetCVar('nameplateShowFriendlyPlayers', 1)
end

function Util.UpdatePlayerSpec()
    local specIndex = C_SpecializationInfo.GetSpecialization()
    if specIndex and specIndex > 0 then
        Data.playerSpec = C_SpecializationInfo.GetSpecializationInfo(specIndex)
    else
        Data.playerSpec = nil
    end
end

--Builds the full class/spec display list once (not just the player's own spec) so any spec's indicators can be edited
function Util.BuildSpecDisplayList()
    if next(Data.specDisplay) then return end
    for classIndex = 1, GetNumClasses() do
        local _, classFile, classID = GetClassInfo(classIndex)
        if classID then
            local numSpecs = C_SpecializationInfo.GetNumSpecializationsForClassID(classID)
            for specIndex = 1, numSpecs do
                local specID, specName = GetSpecializationInfoForClassID(classID, specIndex)
                if specID then
                    Data.specDisplay[specID] = { display = specName, class = classFile }
                end
            end
        end
    end
end

--Re-registers debuff tracking on all currently visible nameplates (spec change, settings change, designer edit, etc.)
function Util.RefreshDebuffTracking()
    Util.UpdatePlayerSpec()
    if HANDB['enableDebuffTracking'] then
        local nameplates = C_NamePlate.GetNamePlates()
        for _, nameplate in ipairs(nameplates) do
            Core.RegisterEngine(nameplate.UnitFrame, nameplate.unitToken)
        end
    end
    if Ui.DesignerFrame then
        Ui.DesignerFrame.RefreshPreview()
    end
end

function Util.NormalizeSavedIndicators()
    local SavedIndicators = HANDB.savedIndicators
    if not SavedIndicators or type(SavedIndicators) ~= 'table' then
        return
    end

    for _, indicators in pairs(SavedIndicators) do
        if type(indicators) == 'table' then
            for _, indicatorData in ipairs(indicators) do
                if type(indicatorData) == 'table' and indicatorData.Type then
                    local typeData = Data.indicatorTypes[indicatorData.Type]
                    if typeData and typeData.controls then
                        local defaultKeys = { SpellID = true }
                        for _, control in ipairs(typeData.controls) do
                            if control.setting and control.default ~= nil then
                                defaultKeys[control.setting] = true
                                if indicatorData[control.setting] == nil then
                                    if type(control.default) == 'table' then
                                        indicatorData[control.setting] = CopyTable(control.default)
                                    else
                                        indicatorData[control.setting] = control.default
                                    end
                                end
                            end
                        end

                        for key in pairs(indicatorData) do
                            if key ~= 'Type' and not defaultKeys[key] then
                                indicatorData[key] = nil
                            end
                        end
                    end
                end
            end
        end
    end
end

function Util.GetDefaultSettingsForIndicator(indicatorType)
    local data = { Type = indicatorType }
    local typeData = Data.indicatorTypes[indicatorType]
    if typeData and typeData.controls then
        for _, control in ipairs(typeData.controls) do
            if control.setting and control.default ~= nil then
                if type(control.default) == 'table' then
                    data[control.setting] = CopyTable(control.default)
                else
                    data[control.setting] = control.default
                end
            end
        end
    end
    return data
end

function Util.EncodeIndicators(spec)
    local indicators = spec and HANDB.savedIndicators[spec]
    if indicators then
        local dataToExport = {
            spec = spec,
            indicators = indicators
        }
        local jsonData = C_EncodingUtil.SerializeJSON(dataToExport)
        local compressedJson = C_EncodingUtil.CompressString(jsonData, Enum.CompressionMethod.Gzip)
        return C_EncodingUtil.EncodeBase64(compressedJson)
    end
end

function Util.DecodeIndicators(text)
    local compressedJson = C_EncodingUtil.DecodeBase64(text)
    if compressedJson then
        local success, jsonData = pcall(C_EncodingUtil.DecompressString, compressedJson, Enum.CompressionMethod.Gzip)
        if success then
            local importedData = C_EncodingUtil.DeserializeJSON(jsonData)
            if importedData and importedData.spec and importedData.indicators then
                Util.DisplayEncodingPopup('confirm', importedData)
            end
        else
            print('|cnNORMAL_FONT_COLOR:AdvancedNameplates:|r Error importing indicators.')
        end
    end
end

--Popups for the export/import/confirm flow around indicator sharing
function Util.DisplayEncodingPopup(kind, content)
    if kind == 'export' then
        if not StaticPopupDialogs['HANP_EXPORT'] then
            StaticPopupDialogs['HANP_EXPORT'] = {
                text = 'Export Indicators',
                button1 = CLOSE,
                hasEditBox = true,
                editBoxWidth = 250,
                OnShow = function(self, data)
                    self.EditBox:SetText(data)
                    C_Timer.After(0.05, function()
                        self.EditBox:HighlightText()
                        self.EditBox:SetFocus()
                    end)
                end
            }
        end
        StaticPopup_Show('HANP_EXPORT', nil, nil, content)
    elseif kind == 'import' then
        if not StaticPopupDialogs['HANP_IMPORT'] then
            StaticPopupDialogs['HANP_IMPORT'] = {
                text = 'Import Indicators',
                button1 = 'Import',
                button2 = CLOSE,
                hasEditBox = true,
                editBoxWidth = 250,
                OnAccept = function(self)
                    Util.DecodeIndicators(self.EditBox:GetText())
                end
            }
        end
        StaticPopup_Show('HANP_IMPORT')
    elseif kind == 'confirm' then
        if not StaticPopupDialogs['HANP_CONFIRM'] then
            StaticPopupDialogs['HANP_CONFIRM'] = {
                text = '',
                button1 = ACCEPT,
                button2 = CLOSE,
                OnAccept = function(_, data)
                    HANDB.savedIndicators[data.spec] = data.indicators
                    local designer = Ui.GetDesignerFrame()
                    designer.RefreshScrollBox()
                    designer.RefreshPreview()
                end
            }
        end
        if content.spec and content.indicators then
            local specData = Data.specDisplay[content.spec]
            local titleText
            if specData then
                local hexColor = select(4, GetClassColor(specData.class))
                titleText = 'Importing for |c' .. hexColor .. specData.display .. '|r\n'
            else
                titleText = 'Importing indicators\n'
            end
            titleText = titleText .. 'Importing these indicators will replace the ones currently existing'
            StaticPopup_Show('HANP_CONFIRM', titleText, nil, content)
        end
    end
end