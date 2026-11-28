std = "lua51"
max_line_length = false

globals = {
    "MageTools",
    "MageToolsDB",
    "SLASH_MAGETOOLS1",
    "SLASH_MAGETOOLS2",
    "SlashCmdList",
    "BINDING_HEADER_MAGETOOLS",
    "BINDING_NAME_MAGETOOLS_POPUP",
    "MageTools_TogglePopup",
    "SLASH_MAGETOOLSAPI1",
}

read_globals = {
    -- WoW Frame API
    "CreateFrame",
    "UIParent",
    "UISpecialFrames",
    "GameTooltip",
    "InterfaceOptionsFrame_OpenToCategory",
    "InterfaceOptions_AddCategory",
    "SecureHandlerWrapScript",
    "SecureHandlerSetFrameRef",
    "RegisterAttributeDriver",
    "SetOverrideBindingClick",
    "ClearOverrideBindings",
    "hooksecurefunc",
    "BackdropTemplateMixin",

    -- WoW Unit API
    "UnitClass",
    "UnitFactionGroup",
    "UnitName",

    -- WoW Game State
    "GetTime",
    "GetCursorPosition",
    "GetSpellInfo",
    "GetSpellBookItemName",
    "GetSpellBookItemInfo",
    "IsSpellKnown",
    "GetItemIcon",
    "GetItemCount",
    "GetNumGroupMembers",
    "InCombatLockdown",
    "BOOKTYPE_SPELL",
    "NUM_BAG_SLOTS",

    -- WoW Container API
    "C_Container",
    "DeleteCursorItem",

    -- WoW Forever (retail-based) APIs
    "C_ChatInfo",
    "C_Item",
    "C_Spell",
    "C_SpellBook",
    "Enum",
    "GetBuildInfo",
    "IsInInstance",
    "issecretvalue",

    -- WoW Chat/Trade API
    "SendChatMessage",
    "ClickTradeButton",
    "ERR_TRADE_COMPLETE",

    -- WoW Timer API
    "C_Timer",

    -- WoW Constants
    "RAID_CLASS_COLORS",

    -- WoW Input API
    "IsShiftKeyDown",
    "IsControlKeyDown",
    "IsAltKeyDown",

    -- WoW Settings API
    "Settings",

    -- WoW Named Frames (created by CreateFrame with global names)
    "MageToolsHUD",
    "MageToolsPopup",
    "MageToolsOptions",
    "MageToolsTour",
    "MageToolsTourWelcome",
    "MageToolsConjureSession",

    -- Lua globals (WoW extensions)
    "strsplit",
    "strlower",
    "strfind",
    "strtrim",
    "tinsert",
    "tremove",
    "wipe",
    "format",

    -- Libraries
    "LibStub",

    -- Sound
    "PlaySound",
    "SOUNDKIT",
}

ignore = {
    "211",  -- Unused local variable
    "212",  -- Unused argument
    "213",  -- Unused loop variable
    "311",  -- Value assigned to variable is unused
    "412",  -- Redefining local variable
    "421",  -- Shadowing local variable
    "431",  -- Shadowing upvalue
    "432",  -- Shadowing upvalue argument
    "611",  -- Line contains only whitespace
}

-- The Forever compatibility layer recreates TBC globals the client lacks
files["Compat_Forever.lua"] = {
    globals = { "GetSpellInfo", "GetItemIcon", "SendChatMessage" },
}

files["tests/**/*.lua"] = {
    std = "+busted",
    globals = { "_G", "MageToolsDB", "StubObject" },
}

exclude_files = {
    ".luarocks",
    "lua_modules",
}
