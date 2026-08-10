local _, NS = ...
local Data = NS.Data
local Util = NS.Util
local Core = NS.Core

Data.settings = {
    {
        key = 'friendlyNameplatesHeader',
        type = 'header',
        text = 'Friendly Nameplates'
    },
    {
        key = 'nameOnlyFriendlyNameplates',
        type = 'checkbox',
        text = 'Name Only',
        default = true,
        tooltip = 'Changes friendly nameplates to Show only the player name.',
        func = 'NameOnlyFriendlyNameplates'
    },
    {
        key = 'classColoredFriendlyNameplates',
        type = 'checkbox',
        text = 'Class Colored',
        default = true,
        tooltip = 'Colors the names on the friendly nameplates by class.',
        func = 'ClassColoredFriendlyNameplates'
    },
    {
        key = 'removeRealmFriendlyNameplates',
        type = 'checkbox',
        text = 'Remove Realm',
        default = true,
        tooltip = 'Removes the realm name from the friendly player nameplates. Changing this option might require a reload.',
        func = 'RemoveRealmFriendlyNameplates'
    },
    {
        key = 'enemyNameplatesHeader',
        type = 'header',
        text = 'Enemy Nameplates'
    },
    {
        key = 'showCriteriaProgress',
        type = 'checkbox',
        text = 'Show Mythic+ Progress',
        default = true,
        tooltip = 'Shows the mythic+ criteria progress on the top right of the nameplate.',
        func = 'ShowCriteriaProgress'
    },
    {
        key = 'colorNameplates',
        type = 'checkbox',
        text = 'Color Enemy Nameplates',
        default = true,
        tooltip = 'Color the enemy nameplates according to mob classification.',
        func = 'ColorNameplates'
    },
    {
        key = 'nameplateBossColor',
        type = 'color',
        text = 'Boss Color',
        default = 'FFFF0000',
        tooltip = 'Nameplate color for boss units.',
        parent = 'colorNameplates'
    },
    {
        key = 'nameplateMinibossColor',
        type = 'color',
        text = 'Miniboss Color',
        default = 'FFFF8000',
        tooltip = 'Nameplate color for miniboss units.',
        parent = 'colorNameplates'
    },
    {
        key = 'nameplateCasterColor',
        type = 'color',
        text = 'Caster Color',
        default = 'FF0000FF',
        tooltip = 'Nameplate color for caster units.',
        parent = 'colorNameplates'
    },
    {
        key = 'nameplateMeleeColor',
        type = 'color',
        text = 'Melee Color',
        default = 'FFFF0000',
        tooltip = 'Nameplate color for melee units.',
        parent = 'colorNameplates'
    },
    --[[
    {
        key = 'debuffTrackingHeader',
        type = 'header',
        text = 'Debuff Tracking'
    },
    {
        key = 'enableDebuffTracking',
        type = 'checkbox',
        text = 'Track Your Debuffs',
        default = false,
        tooltip = 'Shows custom indicators for your own debuffs on enemy nameplates. Configure indicators in the Debuff Designer tab.',
        func = 'ToggleDebuffTracking'
    }
    ]]
}

Data.playerLevel = 0
Data.unitColorMap = {}
Data.unitCriteriaMap = {}