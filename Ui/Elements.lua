local _, NS = ...
local Data = NS.Data
local Ui = NS.Ui
local SavedIndicators = HANDB.savedIndicators

function Ui.CreateDropdown(type)
    local newDropdown = Ui.DropdownSelectorPool:Acquire()
    newDropdown:Setup(type)
    return newDropdown
end

function Ui.CreateSlider(type)
    local newSlider = Ui.SliderPool:Acquire()
    newSlider:Setup(type)
    return newSlider
end

Ui.IndicatorControlFactories = {
    SpellIdInput = function(_, controlData, savedSettings)
        local control = Ui.SpellIdInputPool:Acquire()
        if savedSettings and savedSettings[controlData.setting] then
            control:SetSpellID(savedSettings[controlData.setting])
        end
        return control
    end,
    ColorPicker = function(_, controlData, savedSettings)
        local control = Ui.ColorPickerFramePool:Acquire()
        if savedSettings and savedSettings[controlData.setting] then
            local color = savedSettings[controlData.setting]
            control.Color:SetVertexColor(color.r, color.g, color.b, color.a)
        end
        return control
    end,
    Dropdown = function(_, controlData, savedSettings)
        local control = Ui.CreateDropdown(controlData.dropdownType)
        if savedSettings and savedSettings[controlData.setting] then
            control.selectedOption = savedSettings[controlData.setting]
            control:GenerateMenu()
        end
        return control
    end,
    Slider = function(_, controlData, savedSettings)
        local control = Ui.CreateSlider(controlData.sliderType)
        if savedSettings and savedSettings[controlData.setting] ~= nil then
            control:SetValue(savedSettings[controlData.setting])
        end
        return control
    end,
    Checkbox = function(_, controlData, savedSettings)
        local control = Ui.CheckboxPool:Acquire()
        control.setting = controlData.setting
        control.Text:SetText(controlData.text)
        if savedSettings and savedSettings[controlData.setting] ~= nil then
            control:SetChecked(savedSettings[controlData.setting])
        end
        return control
    end
}

--Create the options for a given indicator type. if saved settings is passed that data is used to init the control
function Ui.CreateIndicatorOptions(type, spec, savedSettings)
    local containerFrame = Ui.ContainerFramePool:Acquire()
    containerFrame.type = type
    containerFrame.savedSetting.spec = spec
    containerFrame.savedSetting.index = savedSettings.index

    local typeSettings = Data.indicatorTypes[type]
    if typeSettings and typeSettings.controls then
        for _, controlData in ipairs(typeSettings.controls) do
            local factory = Ui.IndicatorControlFactories[controlData.controlType]
            local control = factory(spec, controlData, savedSettings)

            if control then
                control.indicatorSetting = controlData.setting
                control.section = controlData.section
                table.insert(containerFrame.elements, control)
            end
        end
    end

    local deleteButton = Ui.DeleteIndicatorOptionsButtonPool:Acquire()
    deleteButton.parent = containerFrame
    containerFrame.deleteButton = deleteButton
    containerFrame:AnchorElements()

    containerFrame.LoadSavedSettings = function(self, saved)
        local data = saved or (self.savedSetting and self.savedSetting.spec and self.savedSetting.index and SavedIndicators[self.savedSetting.spec] and SavedIndicators[self.savedSetting.spec][self.savedSetting.index])
        if not data then return end
        self.isLoading = true
        for _, control in ipairs(self.elements) do
            local settingKey = control.indicatorSetting
            if control.type == 'SpellIdInput' and data[settingKey] then
                control:SetSpellID(data[settingKey])
            elseif control.type == 'ColorPicker' and data[settingKey] then
                local c = data[settingKey]
                control.Color:SetVertexColor(c.r, c.g, c.b, c.a)
            elseif control.type == 'Dropdown' and data[settingKey] then
                control.selectedOption = data[settingKey]
                control:GenerateMenu()
            elseif control.type == 'Slider' and data[settingKey] ~= nil then
                control:SetValue(data[settingKey])
            elseif control.type == 'Checkbox' and data[settingKey] ~= nil then
                control:SetChecked(data[settingKey])
            end
        end
        self.isLoading = false
        self:AnchorElements()
    end

    return containerFrame
end

--Builds the actual visual indicator on a real AuraContainer button (or a stubbed preview button in the designer)
function Ui.SetupIndicatorFrame(btn, indicatorData, healthTexture)
    local size = indicatorData.iconSize or 25
    local pos = indicatorData.Position or 'CENTER'
    local xOff = indicatorData.xOffset or 0
    local yOff = indicatorData.yOffset or 0

    if indicatorData.Type == 'icon' then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(btn)

        local spellTexture = indicatorData.SpellID and C_Spell.GetSpellTexture(indicatorData.SpellID)
        if spellTexture then
            icon:SetTexture(spellTexture)
        end
        btn:SetIcon(icon)

        local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
        cd:SetAllPoints(btn)
        cd:SetReverse(true)
        cd:SetHideCountdownNumbers(not indicatorData.showText or indicatorData.showStacks)
        btn:SetDurationCooldown(cd)

        local text = cd:CreateFontString(nil, "OVERLAY")
        text:SetFont('Fonts\\FRIZQT__.TTF', indicatorData.textSize or 16, 'OUTLINE')
        text:SetShadowColor(0, 0, 0, 1)
        text:SetShadowOffset(1, -1)
        text:SetPoint("CENTER")
        if indicatorData.showStacks then
            btn:SetApplicationCount(text)
        end

        if indicatorData.textColor then
            local cooldownText = cd:GetCountdownFontString()
            if cooldownText then
                cooldownText:SetTextColor(indicatorData.textColor.r, indicatorData.textColor.g, indicatorData.textColor.b, indicatorData.textColor.a)
            end
        end

        btn:SetSize(size, size)
        btn:SetPoint(pos, btn:GetParent(), pos, xOff, yOff)
    elseif indicatorData.Type == 'square' then
        local square = btn:CreateTexture(nil, "OVERLAY")
        square:SetAllPoints(btn)
        square:SetDrawLayer("OVERLAY")
        local color = indicatorData.Color or { r = 1, g = 0, b = 0, a = 1 }
        square:SetColorTexture(color.r, color.g, color.b, color.a)
        square:SetBlendMode('BLEND')
        square:Show()

        if indicatorData.showCooldown then
            local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
            cd:SetAllPoints(btn)
            cd:SetReverse(true)
            cd:SetHideCountdownNumbers(not indicatorData.showText or indicatorData.showStacks)
            btn:SetDurationCooldown(cd)

            if indicatorData.textColor then
                local cooldownText = cd:GetCountdownFontString()
                if cooldownText then
                    cooldownText:SetTextColor(indicatorData.textColor.r, indicatorData.textColor.g, indicatorData.textColor.b, indicatorData.textColor.a)
                end
            end
        end

        local text = btn:CreateFontString(nil, "OVERLAY")
        text:SetFont('Fonts\\FRIZQT__.TTF', indicatorData.textSize or 16, 'OUTLINE')
        text:SetShadowColor(0, 0, 0, 1)
        text:SetShadowOffset(1, -1)
        text:SetPoint("CENTER")
        if indicatorData.showStacks then
            btn:SetApplicationCount(text)
        end

        btn:SetSize(size, size)
        btn:SetPoint(pos, btn:GetParent(), pos, xOff, yOff)
    elseif indicatorData.Type == 'healthColor' then
        if healthTexture then
            local color = indicatorData.Color or { r = 1, g = 0, b = 0, a = 1 }
            btn:SetAllPoints(btn:GetParent())
            --Blizzard toggles btn's visibility for us; the tint just rides along
            local tint = btn:CreateTexture(nil, 'ARTWORK')
            tint:SetAllPoints(healthTexture)
            tint:SetColorTexture(color.r, color.g, color.b, color.a)
        end
    elseif indicatorData.Type == 'border' then
        local borderWidth = indicatorData.borderWidth or 3
        local borderColor = indicatorData.Color or { r = 1, g = 0, b = 0, a = 1 }
        local host = btn:GetParent() or UIParent

        local borderFrame = CreateFrame('Frame', nil, btn)
        borderFrame:SetAllPoints(btn)
        borderFrame:SetFrameLevel(btn:GetFrameLevel() + 10)

        local topBorder = borderFrame:CreateTexture(nil, 'OVERLAY')
        topBorder:SetColorTexture(borderColor.r, borderColor.g, borderColor.b, borderColor.a)
        topBorder:SetPoint('TOPLEFT', btn, 'TOPLEFT')
        topBorder:SetPoint('TOPRIGHT', btn, 'TOPRIGHT')
        topBorder:SetHeight(borderWidth)

        local rightBorder = borderFrame:CreateTexture(nil, 'OVERLAY')
        rightBorder:SetColorTexture(borderColor.r, borderColor.g, borderColor.b, borderColor.a)
        rightBorder:SetPoint('TOPRIGHT', btn, 'TOPRIGHT')
        rightBorder:SetPoint('BOTTOMRIGHT', btn, 'BOTTOMRIGHT')
        rightBorder:SetWidth(borderWidth)

        local bottomBorder = borderFrame:CreateTexture(nil, 'OVERLAY')
        bottomBorder:SetColorTexture(borderColor.r, borderColor.g, borderColor.b, borderColor.a)
        bottomBorder:SetPoint('BOTTOMLEFT', btn, 'BOTTOMLEFT')
        bottomBorder:SetPoint('BOTTOMRIGHT', btn, 'BOTTOMRIGHT')
        bottomBorder:SetHeight(borderWidth)

        local leftBorder = borderFrame:CreateTexture(nil, 'OVERLAY')
        leftBorder:SetColorTexture(borderColor.r, borderColor.g, borderColor.b, borderColor.a)
        leftBorder:SetPoint('TOPLEFT', btn, 'TOPLEFT')
        leftBorder:SetPoint('BOTTOMLEFT', btn, 'BOTTOMLEFT')
        leftBorder:SetWidth(borderWidth)

        btn:SetPoint('TOPLEFT', host, 'TOPLEFT', 0, 0)
        btn:SetPoint('BOTTOMRIGHT', host, 'BOTTOMRIGHT', 0, 0)
    end
end
