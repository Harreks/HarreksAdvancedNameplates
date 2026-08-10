local _, NS = ...
local Data = NS.Data

--Display-only spec/class data for the designer, built at runtime from C_SpecializationInfo (no hardcoded aura lists needed)
Data.specDisplay = {}
Data.playerSpec = nil

--Tracks which nameplate unit frames currently have a debuff-tracking AuraContainer so we can tear it down on NAME_PLATE_UNIT_REMOVED
Data.debuffTrackedFrames = {}

--Remembers which control section tab was last active per spec/indicator index
Data.optionSections = {}

--This has all the data for the indicators the debuff designer supports
Data.indicatorTypes = {
    icon = {
        display = 'Icon',
        sections = {
            'Icon',
            'Position',
            'Text'
        },
        controls = {
            { controlType = 'SpellIdInput', setting = 'SpellID', section = 'Icon' },
            { controlType = 'Dropdown', dropdownType = 'iconPosition', setting = 'Position', section = 'Position', default = 'CENTER' },
            { controlType = 'Slider', sliderType = 'iconSize', setting = 'iconSize', section = 'Icon', default = 25 },
            { controlType = 'Slider', sliderType = 'textSize', setting = 'textSize', section = 'Text', default = 1 },
            { controlType = 'Slider', sliderType = 'xOffset', setting = 'xOffset', section = 'Position', default = 0 },
            { controlType = 'Slider', sliderType = 'yOffset', setting = 'yOffset', section = 'Position', default = 0 },
            { controlType = 'ColorPicker', setting = 'textColor', section = 'Text', default = { r = 1, g = 1, b = 1, a = 1 } },
            { controlType = 'Checkbox', setting = 'showText', text = 'Show Text', section = 'Text', default = true },
            { controlType = 'Checkbox', setting = 'showStacks', text = 'Show Stacks', section = 'Text', default = false }
        }
    },
    square = {
        display = 'Square',
        sections = {
            'Icon',
            'Position',
            'Text'
        },
        controls = {
            { controlType = 'SpellIdInput', setting = 'SpellID', section = 'Icon' },
            { controlType = 'Dropdown', dropdownType = 'iconPosition', setting = 'Position', section = 'Position', default = 'CENTER' },
            { controlType = 'Slider', sliderType = 'iconSize', setting = 'iconSize', section = 'Icon', default = 25 },
            { controlType = 'Slider', sliderType = 'textSize', setting = 'textSize', section = 'Text', default = 1 },
            { controlType = 'Slider', sliderType = 'xOffset', setting = 'xOffset', section = 'Position', default = 0 },
            { controlType = 'Slider', sliderType = 'yOffset', setting = 'yOffset', section = 'Position', default = 0 },
            { controlType = 'ColorPicker', setting = 'Color', section = 'Icon', default = { r = 1, g = 0, b = 0, a = 1 } },
            { controlType = 'ColorPicker', setting = 'textColor', section = 'Text', default = { r = 1, g = 1, b = 1, a = 1 } },
            { controlType = 'Checkbox', setting = 'showCooldown', text = 'Show Cooldown', section = 'Text', default = false },
            { controlType = 'Checkbox', setting = 'showText', text = 'Show Text', section = 'Text', default = false },
            { controlType = 'Checkbox', setting = 'showStacks', text = 'Show Stacks', section = 'Text', default = false }
        }
    },
    border = {
        display = 'Border',
        sections = {
            'Display'
        },
        controls = {
            { controlType = 'SpellIdInput', setting = 'SpellID', section = 'Display' },
            { controlType = 'ColorPicker', setting = 'Color', section = 'Display', default = { r = 1, g = 0, b = 0, a = 1 } },
            { controlType = 'Slider', sliderType = 'borderWidth', setting = 'borderWidth', section = 'Display', default = 3 }
        }
    },
    healthColor = {
        display = 'Health Bar Color',
        sections = {
            'Display'
        },
        controls = {
            { controlType = 'SpellIdInput', setting = 'SpellID', section = 'Display' },
            { controlType = 'ColorPicker', setting = 'Color', section = 'Display', default = { r = 1, g = 0, b = 0, a = 1 } }
        }
    }
}

--Different types of dropdown controls
Data.dropdownOptions = {
    iconPosition = {
        text = 'Select Icon Position',
        default = 'CENTER',
        options = { 'TOPLEFT', 'TOP', 'TOPRIGHT', 'LEFT', 'CENTER', 'RIGHT', 'BOTTOMLEFT', 'BOTTOM', 'BOTTOMRIGHT' }
    }
}

--Presets default values for the different types of sliders
Data.sliderPresets = {
    iconSize = {
        text = 'Size',
        decimals = 0,
        default = 25,
        min = 10,
        max = 50,
        step = 1
    },
    xOffset = {
        text = 'X Offset',
        decimals = 0,
        default = 0,
        min = -50,
        max = 50,
        step = 1
    },
    yOffset = {
        text = 'Y Offset',
        decimals = 0,
        default = 0,
        min = -50,
        max = 50,
        step = 1
    },
    textSize = {
        text = 'Text Scale',
        decimals = 1,
        default = 1,
        min = 0.5,
        max = 3,
        step = 0.1
    },
    borderWidth = {
        text = 'Border Width',
        decimals = 0,
        default = 3,
        min = 1,
        max = 10,
        step = 1
    }
}
