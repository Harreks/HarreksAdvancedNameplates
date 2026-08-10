local _, NS = ...
local Data = NS.Data
local Ui = NS.Ui
local Util = NS.Util

Ui.CriteriaFramePool = CreateFramePool('Frame', nil, nil,
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.text:SetText("")
    end, false,
    function(frame)
        frame:SetSize(40, 20)
        frame.text = frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        frame.text:SetPoint('TOPRIGHT', frame, 'TOPRIGHT', 0, 0)
        frame.text:SetJustifyH('RIGHT')
        frame.text:SetTextColor(1, 1, 1)
    end
)

--Container frame is a holder for indicator option elements
Ui.ContainerFramePool = CreateFramePool('Frame', nil, 'InsetFrameTemplate3',
    function(_, frame)
        frame:ReleaseElements()
        frame:ClearAllPoints()
        frame:Hide()
        frame.type = nil
        frame.savedSetting.spec = nil
        frame.savedSetting.index = nil
    end, false,
    function(frame)
        frame.elements = {}
        frame.sections = {
            buttons = {},
            elements = {}
        }
        frame.deleteButton = nil
        frame.savedSetting = { spec = nil, index = nil }
        frame.index = nil
        frame.text = frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
        frame.text:SetPoint('TOPLEFT', frame, 'TOPLEFT', 10, -10)
        frame.text:SetScale(1.3)
        frame.type = nil
        frame.SetupText = function(self, index)
            self.index = index
            local dataTable = HANDB.savedIndicators[self.savedSetting.spec] and HANDB.savedIndicators[self.savedSetting.spec][self.savedSetting.index]
            local spellName = dataTable and dataTable.SpellID and C_Spell.GetSpellName(dataTable.SpellID)
            if self.type then
                local text = index .. '. ' .. Data.indicatorTypes[self.type].display
                if spellName then
                    text = text .. ' - '
                    local texture = dataTable.SpellID and C_Spell.GetSpellTexture(dataTable.SpellID)
                    if texture then
                        text = text .. '|T' .. texture .. ':16|t '
                    end
                    text = text .. spellName
                end
                self.text:SetText(text)
            end
        end
        frame.ClearSections = function(self)
            for _, button in ipairs(self.sections.buttons) do
                button:Release()
            end
            for _, section in pairs(self.sections.elements) do
                if section.container then
                    section.container:Release()
                end
            end
            wipe(self.sections.buttons)
            wipe(self.sections.elements)
        end
        frame.DisplaySection = function(self, section)
            Data.optionSections[self.savedSetting.spec] = Data.optionSections[self.savedSetting.spec] or {}
            Data.optionSections[self.savedSetting.spec][self.savedSetting.index] = section
            for _, element in ipairs(self.elements) do
                if section == element.section then
                    element:Show()
                else
                    element:Hide()
                end
            end
        end
        frame.AnchorElements = function(self)
            self:ClearSections()
            local sectionElements = self.sections.elements
            local activeSection
            if Data.optionSections[self.savedSetting.spec] and Data.optionSections[self.savedSetting.spec][self.savedSetting.index] then
                activeSection = Data.optionSections[self.savedSetting.spec][self.savedSetting.index]
            else
                if not Data.optionSections[self.savedSetting.spec] then Data.optionSections[self.savedSetting.spec] = {} end
                activeSection = self.elements[1].section
                Data.optionSections[self.savedSetting.spec][self.savedSetting.index] = activeSection
            end

            for _, element in ipairs(self.elements) do
                element:ClearAllPoints()
                element:SetParent(self)
                local parent, point, rel, xOff, yOff
                local currentSection = element.section
                --If the section of the current control doesn't exist, initialize it
                if not sectionElements[currentSection] then
                    local sectionContainer = Ui.ControlSectionContainerPool:Acquire()
                    sectionContainer:AttachToParent(self)
                    sectionElements[currentSection] = {
                        container = sectionContainer,
                        elements = {}
                    }
                    local sectionButton = Ui.ControlSectionButtonPool:Acquire()
                    sectionButton:Initialize(self, currentSection)
                    table.insert(self.sections.buttons, sectionButton)

                    parent = sectionContainer
                    point = 'LEFT'
                    rel = 'LEFT'
                    xOff = 13
                    yOff = 5
                    table.insert(sectionElements[currentSection].elements, element)
                else
                    local currentSectionElements = sectionElements[currentSection].elements
                    parent = currentSectionElements[#currentSectionElements]
                    point = 'LEFT'
                    rel = 'RIGHT'
                    xOff = 10
                    yOff = 0
                    if currentSectionElements[#currentSectionElements].type == 'Checkbox' then
                        local offset = currentSectionElements[#currentSectionElements].Text:GetStringWidth()
                        xOff = offset
                    end
                    table.insert(sectionElements[currentSection].elements, element)
                end

                element:SetPoint(point, parent, rel, xOff, yOff)
                element:SetShown(activeSection == currentSection and true or false)
            end
            for index, button in ipairs(self.sections.buttons) do
                if index == 1 then
                    button:SetPoint('LEFT', self, 'LEFT', 10, 10)
                else
                    button:SetPoint('LEFT', self.sections.buttons[index - 1], 'RIGHT')
                end
                button:Show()
            end
            self.deleteButton:ClearAllPoints()
            self.deleteButton:SetParent(self)
            self.deleteButton:SetPoint('TOPRIGHT', self, 'TOPRIGHT', -2, -2)
        end
        frame.ReleaseElements = function(self)
            for i = #self.elements, 1, -1 do
                local element = self.elements[i]
                element:Release()
                self.elements[i] = nil
            end
            if self.deleteButton then
                self.deleteButton:Release()
                self.deleteButton = nil
            end
            wipe(self.elements)
            self:ClearSections()
        end
        frame.Release = function(self)
            Ui.ContainerFramePool:Release(self)
        end

        --We update the saved data on the container when the children change
        frame.UpdateOptionsData = function(self)
            if self.isLoading then return end
            local savedSetting = self.savedSetting
            local SavedIndicators = HANDB.savedIndicators
            if savedSetting.spec and savedSetting.index and SavedIndicators[savedSetting.spec] and SavedIndicators[savedSetting.spec][savedSetting.index] then
                local dataTable = SavedIndicators[savedSetting.spec][savedSetting.index]
                wipe(dataTable)
                dataTable.Type = self.type

                for _, control in ipairs(self.elements) do
                    local settingKey = control.indicatorSetting
                    if settingKey then
                        dataTable[settingKey] = control:GetValue()
                    end
                end
                if self.index then
                    self:SetupText(self.index)
                end
                local designer = Ui.GetDesignerFrame()
                designer.RefreshPreview()
                Util.RefreshDebuffTracking()
            end
        end
        frame.DeleteOption = function(self)
            local spec = self.savedSetting.spec
            local index = self.savedSetting.index
            self.savedSetting.spec, self.savedSetting.index = nil, nil
            if spec and index then
                table.remove(HANDB.savedIndicators[spec], index)
            end
            local designer = Ui.GetDesignerFrame()
            designer:RefreshScrollBox()
            designer:RefreshPreview()
        end
    end
)

--Empty container for the indicator controls of one section
Ui.ControlSectionContainerPool = CreateFramePool('Frame', nil, nil,
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.section = nil
    end, false,
    function(frame)
        frame.AttachToParent = function(self, parent)
            self:SetParent(parent)
            self:SetPoint('TOPLEFT', parent, 'LEFT')
            self:SetPoint('BOTTOMRIGHT', parent, 'BOTTOMRIGHT')
        end
        frame.Release = function(self)
            Ui.ControlSectionContainerPool:Release(self)
        end
    end
)

--Buttons to swap between the control sections
Ui.ControlSectionButtonPool = CreateFramePool('Button', nil, 'UIPanelButtonTemplate',
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame.section = ''
        frame:SetText('')
        frame:SetParent()
    end, false,
    function(frame)
        frame:SetSize(100, 25)
        frame.section = ''
        frame.Initialize = function(self, parent, text)
            self:SetParent(parent)
            self:SetText(text)
            frame.section = text
        end
        frame:SetScript('OnClick', function(self)
            local parent = self:GetParent()
            if parent then
                parent:DisplaySection(self.section)
            end
        end)
        frame.Release = function(self)
            Ui.ControlSectionButtonPool:Release(self)
        end
    end
)

--Color picker pool
Ui.ColorPickerFramePool = CreateFramePool('Button', nil, 'ColorSwatchTemplate',
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.indicatorSetting = nil
        frame.section = nil
        frame.Color:SetVertexColor(1, 0, 0, 1)
    end, false,
    function(frame)
        frame.type = 'ColorPicker'
        frame.Color:SetVertexColor(1, 0, 0, 1)
        frame.OnColorChanged = function()
            local newR, newG, newB = ColorPickerFrame:GetColorRGB()
            local newA = ColorPickerFrame:GetColorAlpha();
            frame.Color:SetVertexColor(newR, newG, newB, newA)
            local parent = frame:GetParent()
            if parent then
                parent:UpdateOptionsData()
            end
        end
        frame.GetValue = function(self)
            local r, g, b, a = self.Color:GetVertexColor()
            return { r = r, g = g, b = b, a = a }
        end
        frame.OnCancel = function()
            local newR, newG, newB, newA = ColorPickerFrame:GetPreviousValues();
            frame.Color:SetVertexColor(newR, newG, newB, newA)
        end
        frame:SetScript('OnClick', function(self)
            local r, g, b, a = self.Color:GetVertexColor()
            ColorPickerFrame:SetupColorPickerAndShow({
                swatchFunc = self.OnColorChanged,
                opacityFunc = self.OnColorChanged,
                cancelFunc = self.OnCancel,
                hasOpacity = true,
                opacity = a,
                r = r,
                g = g,
                b = b,
            })
        end)
        frame.Release = function(self)
            Ui.ColorPickerFramePool:Release(self)
        end
    end
)

--Spell ID/name input pool - resolves via C_Spell.GetSpellInfo instead of a hardcoded per-spec spell list
Ui.SpellIdInputPool = CreateFramePool('Frame', nil, nil,
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.indicatorSetting = nil
        frame.section = nil
        frame.spellID = nil
        frame.icon:SetTexture(nil)
        frame.input:SetText('')
    end, false,
    function(frame)
        frame.type = 'SpellIdInput'
        frame:SetSize(160, 24)
        frame.spellID = nil

        local icon = frame:CreateTexture(nil, 'ARTWORK')
        icon:SetSize(20, 20)
        icon:SetPoint('LEFT', frame, 'LEFT')
        frame.icon = icon

        local input = CreateFrame('EditBox', nil, frame, 'InputBoxTemplate')
        input:SetSize(110, 20)
        input:SetAutoFocus(false)
        input:SetPoint('LEFT', icon, 'RIGHT', 8, 0)
        frame.input = input

        frame.SetSpellID = function(self, spellID)
            self.spellID = spellID
            local spellInfo = spellID and C_Spell.GetSpellInfo(spellID)
            if spellInfo then
                self.input:SetText(spellInfo.name)
                self.icon:SetTexture(spellInfo.iconID)
            else
                self.input:SetText('')
                self.icon:SetTexture(nil)
            end
        end

        frame.Resolve = function(self)
            local text = self.input:GetText()
            local spellInfo = text ~= '' and C_Spell.GetSpellInfo(text)
            if spellInfo then
                self.spellID = spellInfo.spellID
                self.icon:SetTexture(spellInfo.iconID)
                self.input:SetText(spellInfo.name)
            else
                self.spellID = nil
                self.icon:SetTexture(nil)
            end
            local parent = self:GetParent()
            if parent then
                parent:UpdateOptionsData()
            end
        end

        input:SetScript('OnEnterPressed', function(editBox)
            editBox:ClearFocus()
            frame:Resolve()
        end)
        input:SetScript('OnEscapePressed', function(editBox)
            editBox:ClearFocus()
        end)
        input:SetScript('OnEditFocusLost', function()
            frame:Resolve()
        end)

        frame.GetValue = function(self)
            return self.spellID
        end
        frame.Release = function(self)
            Ui.SpellIdInputPool:Release(self)
        end
    end
)

Ui.DropdownSelectorPool = CreateFramePool('DropdownButton', nil, "WowStyle1DropdownTemplate",
    function(_, frame)
        frame.selectedOption = nil
        frame.allOptions = {}
        frame.dropdownType = nil
        frame.indicatorSetting = nil
        frame.section = nil
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame:CloseMenu()
        frame:GenerateMenu()
    end, false,
    function(frame)
        frame.type = 'Dropdown'
        frame.dropdownType = nil
        frame:SetWidth(150)
        frame.selectedOption = nil
        frame:SetupMenu(function(owner, root)
            if frame.dropdownType then
                local frameTypeData = Data.dropdownOptions[frame.dropdownType]
                root:CreateTitle(frameTypeData.text)
                local options = frameTypeData.options
                if not frame.selectedOption then frame.selectedOption = frameTypeData.default end
                for _, option in ipairs(options) do
                    root:CreateRadio(
                        option,
                        function() return frame.selectedOption and frame.selectedOption == option end,
                        function()
                            frame.selectedOption = option
                            local parent = frame:GetParent()
                            if parent then
                                parent:UpdateOptionsData()
                            end
                        end
                    )
                end
            end
        end)
        frame.GetValue = function(self)
            return self.selectedOption
        end
        frame.Setup = function(self, type)
            self.dropdownType = type
            self:GenerateMenu()
        end
        frame.Release = function(self)
            Ui.DropdownSelectorPool:Release(self)
        end
    end
)

Ui.DeleteIndicatorOptionsButtonPool = CreateFramePool('Button', nil, 'UIPanelButtonTemplate',
    function(_, frame)
        frame.parent = nil
    end, false,
    function(frame)
        frame:SetSize(30, 30)
        frame:SetText(' X ')
        frame:SetScript('OnClick', function(self)
            if self.parent then
                self.parent:DeleteOption()
            end
        end)
        frame.Release = function(self)
            Ui.DeleteIndicatorOptionsButtonPool:Release(self)
        end
    end
)

Ui.SliderPool = CreateFramePool('Slider', nil, 'MinimalSliderWithSteppersTemplate',
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.Slider:SetValue(0)
        frame.indicatorSetting = nil
        frame.section = nil
        frame.Text:SetText()
    end, false,
    function(frame)
        frame.type = 'Slider'
        frame.sliderType = nil
        frame:SetSize(150, 30)
        frame.formatters = {}
        frame.formatters[MinimalSliderWithSteppersMixin.Label.Top] = CreateMinimalSliderFormatter(
            MinimalSliderWithSteppersMixin.Label.Top,
            function(value) return Util.FormatForDisplay(value) end
        )
        frame.MaxText:Show()
        frame.MinText:Show()
        frame.Text = frame:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
        frame.Text:SetPoint('CENTER', frame, 'BOTTOM', 0, -3)
        frame.Text:SetJustifyH('CENTER')
        frame:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
            local parent = frame:GetParent()
            if parent and parent.UpdateOptionsData then
                parent:UpdateOptionsData()
            end
        end, frame)
        frame.Setup = function(self, type)
            self.sliderType = type
            local typeData = Data.sliderPresets[type]
            local steps = (typeData.max - typeData.min) / typeData.step
            self:Init(typeData.default, typeData.min, typeData.max, steps, self.formatters)
            self.MaxText:SetText(typeData.max)
            self.MinText:SetText(typeData.min)
            self.Text:SetText(typeData.text)
        end
        frame.GetValue = function(self)
            return self.Slider:GetValue()
        end
        frame.Release = function(self)
            Ui.SliderPool:Release(self)
        end
    end
)

Ui.CheckboxPool = CreateFramePool('CheckButton', nil, 'InterfaceOptionsCheckButtonTemplate',
    function(_, frame)
        frame:Hide()
        frame:ClearAllPoints()
        frame:SetParent()
        frame.setting = nil
        frame.indicatorSetting = nil
        frame.section = nil
        frame.Text:SetText("")
    end, false,
    function(frame)
        frame.type = 'Checkbox'
        frame.setting = nil
        frame:SetScale(1.2)
        frame:SetScript('OnClick', function(self)
            local parent = self:GetParent()
            if parent then
                parent:UpdateOptionsData()
            end
        end)
        frame.GetValue = function(self)
            return self:GetChecked()
        end
        frame.Release = function(self)
            Ui.CheckboxPool:Release(self)
        end
    end
)