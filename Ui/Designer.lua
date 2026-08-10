local _, NS = ...
local Data = NS.Data
local Ui = NS.Ui
local Util = NS.Util
local SavedIndicators = HANDB.savedIndicators
local Options = HANDB.options

--Get or Create the Designer Frame
function Ui.GetDesignerFrame()
    if not Ui.DesignerFrame then
        local designer = CreateFrame('Frame', 'HarreksAdvancedNameplatesDesigner', UIParent)
        Ui.DesignerFrame = designer

        --The preview is our top container
        local preview = CreateFrame('Frame', nil, designer)
        preview:SetPoint('TOPLEFT', designer, 'TOPLEFT')
        preview:SetPoint('TOPRIGHT', designer, 'TOPRIGHT', -10, 0)
        preview:SetHeight(140)
        designer.Preview = preview

        --A mock enemy nameplate (name + health bar) to preview indicators on
        local exampleFrame = CreateFrame('Frame', nil, designer)
        exampleFrame:SetSize(110, 12)
        exampleFrame:SetScale(2)
        exampleFrame:SetPoint('TOP', preview, 'TOP', 0, -40)

        local healthBar = CreateFrame('StatusBar', nil, exampleFrame)
        healthBar:SetAllPoints(exampleFrame)
        healthBar:SetStatusBarTexture("Interface\\RaidFrame\\Raid-Bar-Hp-Fill")
        healthBar:SetStatusBarColor(1, 0, 0)
        healthBar:SetMinMaxValues(0, 1)
        healthBar:SetValue(1)
        healthBar.bg = healthBar:CreateTexture(nil, 'BORDER')
        healthBar.bg:SetAllPoints(healthBar)
        healthBar.bg:SetColorTexture(0.1, 0.1, 0.1)
        exampleFrame.healthBar = healthBar

        local disclaimer = exampleFrame:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        disclaimer:SetPoint('TOP', exampleFrame, 'BOTTOM', 0, -8)
        disclaimer:SetWidth(250)
        disclaimer:SetScale(0.55)
        disclaimer:SetJustifyH('CENTER')
        disclaimer:SetWordWrap(true)
        disclaimer:SetText('*Indicator size in the preview might not match real nameplates exactly')
        exampleFrame.Disclaimer = disclaimer
        preview.Frame = exampleFrame

        --Preview has a name
        local name = exampleFrame:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        name:SetPoint('BOTTOM', exampleFrame, 'TOP', 0, 3)
        name:SetText('Training Dummy')
        exampleFrame.Name = name

        --The config is the bottom container where we design our indicators
        local config = CreateFrame('Frame', nil, designer)
        config:SetPoint('TOPLEFT', preview, 'BOTTOMLEFT')
        config:SetPoint('TOPRIGHT', preview, 'BOTTOMRIGHT')
        config:SetHeight(80)
        designer.Config = config

        --First we make the spec selector
        local specText = config:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        specText:SetPoint('TOPLEFT', config, 'TOPLEFT')
        specText:SetText('Currently Editing: ')
        config.SpecText = specText

        local specSelector = CreateFrame('Frame', nil, config)
        specSelector:SetPoint('LEFT', specText, 'RIGHT', 10, 0)
        specSelector:SetSize(1, 1)
        config.SpecSelector = specSelector

        local specDropdown = CreateFrame('DropdownButton', nil, config, 'WowStyle1DropdownTemplate')
        specDropdown:SetPoint('LEFT', specSelector, 'RIGHT')
        specDropdown:SetWidth(220)
        specDropdown:SetupMenu(function(_, root)
            root:CreateTitle('Pick Specialization')
            local sortedSpecs = {}
            for specID in pairs(Data.specDisplay) do table.insert(sortedSpecs, specID) end
            table.sort(sortedSpecs, function(a, b)
                return Data.specDisplay[a].display < Data.specDisplay[b].display
            end)
            for _, specID in ipairs(sortedSpecs) do
                local specData = Data.specDisplay[specID]
                root:CreateRadio(
                    specData.display,
                    function() return Options.editingSpec == specID end,
                    function()
                        Options.editingSpec = specID
                        designer.RefreshScrollBox()
                        designer.RefreshPreview()
                    end
                )
            end
        end)
        specSelector.Dropdown = specDropdown

        --Now we make the buttons to add indicators
        local indicatorText = config:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        indicatorText:SetPoint('TOPLEFT', specText, 'BOTTOMLEFT', 0, -25)
        indicatorText:SetText('New Indicator: ')
        config.IndicatorsText = indicatorText

        local typeDropdown = CreateFrame('DropdownButton', nil, config, "WowStyle1DropdownTemplate")
        typeDropdown:SetPoint('TOPLEFT', specDropdown, 'BOTTOMLEFT', 0, -15)
        typeDropdown:SetWidth(120)
        typeDropdown:SetupMenu(function(owner, root)
            for key, data in pairs(Data.indicatorTypes) do
                root:CreateRadio(
                    data.display,
                    function() return Data.selectedType and Data.selectedType == key end,
                    function() Data.selectedType = key end
                )
            end
        end)
        config.TypeDropdown = typeDropdown

        local createButton = CreateFrame('Button', nil, config, 'UIPanelButtonTemplate')
        createButton:SetSize(80, 22)
        createButton:SetText('Create')
        createButton:SetPoint('LEFT', typeDropdown, 'RIGHT', 3, 0)
        createButton:SetScript('OnClick', function()
            if Data.selectedType and Options.editingSpec then
                if not SavedIndicators[Options.editingSpec] then
                    SavedIndicators[Options.editingSpec] = {}
                end
                table.insert(SavedIndicators[Options.editingSpec], Util.GetDefaultSettingsForIndicator(Data.selectedType))
                designer.RefreshScrollBox()
                designer:RefreshPreview()
            end
        end)
        config.CreateButton = createButton

        --Now we make the import/export buttons on the other side
        local importButton = CreateFrame('Button', nil, config, 'UIPanelButtonTemplate')
        importButton:SetSize(150, 25)
        importButton:SetText('Import Indicators')
        importButton:SetPoint('TOPRIGHT', config, 'TOPRIGHT')
        importButton:SetScript('OnClick', function()
            Util.DisplayEncodingPopup('import')
        end)
        config.importButton = importButton

        local exportButton = CreateFrame('Button', nil, config, 'UIPanelButtonTemplate')
        exportButton:SetSize(150, 25)
        exportButton:SetText('Export Indicators')
        exportButton:SetPoint('TOPRIGHT', importButton, 'BOTTOMRIGHT', 0, -8)
        exportButton:SetScript('OnClick', function()
            local encodedIndicators = Util.EncodeIndicators(Options.editingSpec)
            if encodedIndicators then
                Util.DisplayEncodingPopup('export', encodedIndicators)
            end
        end)
        config.exportButton = exportButton

        --The final part of the designer is a scroll box that shows the options for the currently selected spec
        local indicatorScroll = CreateFrame('Frame', nil, designer, 'WowScrollBoxList')
        indicatorScroll:SetPoint('TOPRIGHT', config, 'BOTTOMRIGHT', -5, 0)
        indicatorScroll:SetPoint('BOTTOMLEFT', designer, 'BOTTOMLEFT')
        designer.IndicatorScroll = indicatorScroll

        local scrollBar = CreateFrame('EventFrame', nil, designer, 'MinimalScrollBar')
        scrollBar:SetPoint('TOPLEFT', indicatorScroll, 'TOPRIGHT', 3, 0)
        scrollBar:SetPoint('BOTTOMLEFT', indicatorScroll, 'BOTTOMRIGHT', 3, 0)
        scrollBar:SetHideIfUnscrollable(true)

        local DataProvider = CreateDataProvider()
        local ScrollView = CreateScrollBoxListLinearView()
        ScrollView:SetElementExtent(110)

        ScrollView:SetElementInitializer('Frame', function(frame, data)
            if not frame.optFrame then
                frame.optFrame = Ui.CreateIndicatorOptions(data.Type, Options.editingSpec, data)
            end

            frame.optFrame:SetParent(frame)
            frame.optFrame:ClearAllPoints()
            frame.optFrame:SetAllPoints(frame)
            frame.optFrame:Show()

            frame.optFrame.savedSetting.spec = Options.editingSpec
            frame.optFrame.savedSetting.index = data.index
            frame.optFrame:LoadSavedSettings()
            frame.optFrame:SetupText(data.index)
        end)

        ScrollView:SetElementResetter(function(frame)
            if frame.optFrame then
                frame.optFrame:Release()
                frame.optFrame = nil
            end
        end)

        ScrollUtil.InitScrollBoxListWithScrollBar(indicatorScroll, scrollBar, ScrollView)
        ScrollView:SetDataProvider(DataProvider)

        designer.RefreshScrollBox = function()
            local spec = Options.editingSpec
            DataProvider:Flush()

            if SavedIndicators and spec and SavedIndicators[spec] then
                for index, savedSetting in ipairs(SavedIndicators[spec]) do
                    local settingsData = CopyTable(savedSetting)
                    settingsData.index = index
                    DataProvider:Insert(settingsData)
                end
            end
        end

        designer.RefreshPreview = function()
            if preview.Overlay then
                for _, btn in ipairs(preview.Overlay.buttons) do
                    btn:Hide()
                end
            else
                preview.Overlay = { buttons = {} }
            end

            local indicators = Options.editingSpec and SavedIndicators[Options.editingSpec]
            if indicators then
                for i, indicatorData in ipairs(indicators) do
                    local btn = preview.Overlay.buttons[i]
                    if not btn then
                        btn = CreateFrame("Button", nil, exampleFrame)
                        --Stub binders for preview
                        btn.SetDurationCooldown = function(self, cd)
                            cd:SetCooldown(GetTime(), 30)
                        end
                        btn.SetApplicationCount = function(self, text)
                            text:SetText("5")
                        end
                        btn.SetIcon = function(self, tex)
                            if not tex then return end
                            local spellTexture = indicatorData.SpellID and C_Spell.GetSpellTexture(indicatorData.SpellID)
                            if spellTexture then
                                tex:SetTexture(spellTexture)
                            elseif indicatorData.Type == 'square' and indicatorData.Color then
                                tex:SetColorTexture(indicatorData.Color.r, indicatorData.Color.g, indicatorData.Color.b, indicatorData.Color.a)
                            end
                        end
                        btn.SetAuraBorder = function() end
                        preview.Overlay.buttons[i] = btn
                    else
                        for _, r in ipairs({btn:GetRegions()}) do
                            r:Hide()
                            r:SetParent(nil)
                        end
                        for _, c in ipairs({btn:GetChildren()}) do
                            c:Hide()
                            c:SetParent(nil)
                        end
                    end

                    btn:ClearAllPoints()
                    Ui.SetupIndicatorFrame(btn, indicatorData, exampleFrame.healthBar:GetStatusBarTexture())
                    btn:Show()
                end
                for i = #indicators + 1, #preview.Overlay.buttons do
                    preview.Overlay.buttons[i]:Hide()
                end
            end
        end

        designer.RefreshScrollBox()
        designer.RefreshPreview()
    end
    return Ui.DesignerFrame
end
