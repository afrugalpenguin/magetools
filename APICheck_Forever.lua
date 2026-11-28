--[[
    MageTools - Forever API probe (/mgtapi)
    Reports what the Forever client offers and hides from addons, so the port can be checked
    in game. Results print to chat and are saved in MageToolsDB.apiReport.
    Loaded only by MageTools_Camelot.toc.
]]

local MT = MageTools
local APICheck = {}
MT.APICheck = APICheck

-- Spells the popup looks up by name
local BOOK_SPELLS = {
    "Conjure Food", "Conjure Water", "Ritual of Refreshment",
    "Conjure Mana Ruby", "Conjure Mana Citrine", "Conjure Mana Jade", "Conjure Mana Agate",
    "Arcane Intellect", "Arcane Brilliance", "Frost Armor", "Ice Armor", "Mage Armor",
}

local last = { whisper = "none seen" }

local function pack(...)
    return { n = select("#", ...), ... }
end

-- "secret" for protected values; booleans and numbers show their value; tables list their fields
function APICheck:Describe(value, nested)
    if issecretvalue and issecretvalue(value) then return "secret" end
    local kind = type(value)
    if kind == "boolean" or kind == "number" then return kind .. ":" .. tostring(value) end
    if kind ~= "table" or nested then return kind end
    local parts = {}
    for k, v in pairs(value) do
        parts[#parts + 1] = tostring(k) .. "=" .. self:Describe(v, true)
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ",") .. "}"
end

-- Describe each value in a vararg list, keeping nils in position
function APICheck:DescribeValues(...)
    local n = select("#", ...)
    if n == 0 then return "(no returns)" end
    local parts = {}
    for i = 1, n do
        local ok, desc = pcall(self.Describe, self, (select(i, ...)))
        parts[#parts + 1] = ok and desc or "undescribable"
    end
    return table.concat(parts, " ")
end

-- Call an API under pcall and describe what came back
function APICheck:Call(fn, ...)
    if type(fn) ~= "function" then return "missing" end
    local results = pack(pcall(fn, ...))
    if not results[1] then return "error: " .. tostring(results[2]) end
    return self:DescribeValues(unpack(results, 2, results.n))
end

-- Sort a travel spell list into known, unlearned (in client data) and absent from the client
function APICheck:SplitSpells(spells)
    local playerFaction = UnitFactionGroup("player")
    local known, unlearned, absent = {}, {}, {}
    for _, spell in ipairs(spells) do
        if spell.faction == playerFaction or spell.faction == "Neutral" then
            if not GetSpellInfo(spell.spellID) then
                absent[#absent + 1] = spell.name
            elseif IsSpellKnown(spell.spellID) then
                known[#known + 1] = spell.name
            else
                unlearned[#unlearned + 1] = spell.name
            end
        end
    end
    return "known: " .. table.concat(known, ", ")
        .. "; unlearned: " .. table.concat(unlearned, ", ")
        .. "; not in client: " .. table.concat(absent, ", ")
end

-- How many of an item list the client knows (has an icon for), and which IDs it lacks
function APICheck:ItemCoverage(ids)
    local missing = {}
    for _, id in ipairs(ids) do
        if not GetItemIcon(id) then missing[#missing + 1] = tostring(id) end
    end
    return (#ids - #missing) .. "/" .. #ids .. " in client; missing: " .. table.concat(missing, ", ")
end

-- Conjured items in the bags whose IDs are not in Data.lua (e.g. Forever's new water rank)
function APICheck:UnknownConjured()
    local found, seen = {}, {}
    for bag = 0, NUM_BAG_SLOTS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local id = info and info.itemID
            local name = info and info.itemName
            if id and not seen[id] and not MT.CONJURED_ITEM_SET[id]
                and type(name) == "string" and name:find("^Conjured") then
                seen[id] = true
                found[#found + 1] = id .. " " .. name
            end
        end
    end
    return #found > 0 and table.concat(found, ", ") or "none"
end

function APICheck:Run()
    local lines = {}
    local function add(label, value)
        lines[#lines + 1] = label .. ": " .. value
    end
    local chat = C_ChatInfo or {}

    add("build", tostring((GetBuildInfo())) .. " (" .. tostring(select(2, GetBuildInfo())) .. ")")
    add("InCombatLockdown", self:Call(InCombatLockdown))
    add("IsInInstance", self:Call(IsInInstance))
    add("InChatMessagingLockdown", self:Call(chat.InChatMessagingLockdown))

    for _, name in ipairs(BOOK_SPELLS) do
        add("book " .. name, tostring((MT:FindSpellInBook(name))))
    end
    add("teleports", self:SplitSpells(MT.TELEPORTS))
    add("portals", self:SplitSpells(MT.PORTALS))

    add("food items", self:ItemCoverage(MT.CONJURED_FOOD))
    add("water items", self:ItemCoverage(MT.CONJURED_WATER))
    add("gem items", self:ItemCoverage(MT.MANA_GEMS))
    add("unknown conjured in bags", self:UnknownConjured())

    add("last whisper", last.whisper)

    MageToolsDB.apiReport = { build = select(2, GetBuildInfo()), lines = lines }
    return lines
end

function APICheck:OnEvent(event, ...)
    if event == "CHAT_MSG_WHISPER" then
        local text, sender = ...
        last.whisper = self:DescribeValues(text, sender)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_WHISPER")
frame:SetScript("OnEvent", function(_, event, ...)
    APICheck:OnEvent(event, ...)
end)

SLASH_MAGETOOLSAPI1 = "/mgtapi"
SlashCmdList["MAGETOOLSAPI"] = function()
    print("|cff69ccf0MageTools|r API probe (saved to MageToolsDB.apiReport):")
    for _, line in ipairs(APICheck:Run()) do
        print("  " .. line)
    end
end
