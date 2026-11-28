require("tests.mocks.wow_api")

local function load()
    dofile("Core.lua")
    MageTools:InitDB()
    dofile("Data.lua")
    dofile("APICheck_Forever.lua")
    return MageTools.APICheck
end

local function find(lines, prefix)
    for _, line in ipairs(lines) do
        if line:sub(1, #prefix) == prefix then return line end
    end
end

-- bags: bag -> list of { itemID, itemName, stackCount }
local function setBags(bags)
    _G.C_Container = {
        GetContainerNumSlots = function(bag) return bags[bag] and #bags[bag] or 0 end,
        GetContainerItemInfo = function(bag, slot)
            local item = bags[bag] and bags[bag][slot]
            if not item then return nil end
            return { itemID = item[1], itemName = item[2], stackCount = item[3] }
        end,
    }
end

describe("APICheck_Forever", function()
    local APICheck, savedPrint

    before_each(function()
        _G.MageToolsDB = nil
        savedPrint = _G.print
        _G.print = function() end
        _G.GetBuildInfo = function() return "1.60.1", "71139", "Nov 20 2026", 16001 end
        _G.IsInInstance = function() return false, "none" end
        _G.IsSpellKnown = function(id) return id == 3561 or id == 1297659 end
        _G.GetSpellInfo = function(id)
            if id == 3561 then return "Teleport: Stormwind" end
            if id == 1297659 then return "Teleport: Dalaran" end
            if id == 3562 then return "Teleport: Ironforge" end
        end
        _G.GetItemIcon = function(id) return (id == 8079 or id == 5350) and 132793 or nil end
        setBags({})
        APICheck = load()
        MageTools.FindSpellInBook = function(_, name)
            if name == "Conjure Water" then return 10140 end
        end
    end)

    after_each(function()
        _G.print = savedPrint
        _G.issecretvalue = nil
        _G.GetBuildInfo = nil
        _G.IsInInstance = nil
        _G.IsSpellKnown = nil
        _G.GetSpellInfo = nil
        _G.GetItemIcon = nil
        _G.C_Container = nil
    end)

    describe("Describe", function()
        it("shows plain scalars with their value", function()
            assert.are.equal("boolean:true", APICheck:Describe(true))
            assert.are.equal("number:5", APICheck:Describe(5))
            assert.are.equal("nil", APICheck:Describe(nil))
            assert.are.equal("string", APICheck:Describe("Bob"))
        end)

        it("flags secret values", function()
            local secret = {}
            _G.issecretvalue = function(v) return v == secret end
            assert.are.equal("secret", APICheck:Describe(secret))
        end)
    end)

    describe("Call", function()
        it("reports a missing API", function()
            assert.are.equal("missing", APICheck:Call(nil))
        end)

        it("reports an error message", function()
            assert.matches("^error: .*boom", APICheck:Call(function() error("boom") end))
        end)

        it("describes every return value", function()
            assert.are.equal("boolean:false string", APICheck:Call(IsInInstance))
        end)
    end)

    describe("Run", function()
        it("reports spellbook hits by name", function()
            local lines = APICheck:Run()
            assert.matches("10140", find(lines, "book Conjure Water"))
            assert.matches("nil", find(lines, "book Conjure Food"))
        end)

        it("splits teleports into known, unlearned and missing from the client", function()
            local line = find(APICheck:Run(), "teleports")
            assert.matches("known: Stormwind, Dalaran", line)
            assert.matches("unlearned: Ironforge", line)
            assert.matches("not in client: .*Exodar", line)
        end)

        it("lists conjured item IDs the client has no icon for", function()
            local line = find(APICheck:Run(), "water items")
            assert.matches("2/9 in client", line)
            assert.matches("missing: 30703", line)
        end)

        it("reports conjured items in the bags that the addon does not know", function()
            setBags({ [0] = { { 8079, "Conjured Crystal Water", 20 }, { 999001, "Conjured Mountain Spring Water", 20 }, { 6948, "Hearthstone", 1 } } })
            local line = find(APICheck:Run(), "unknown conjured in bags")
            assert.matches("999001 Conjured Mountain Spring Water", line)
            assert.is_nil(line:find("8079"))
            assert.is_nil(line:find("Hearthstone"))
        end)

        it("saves the report for reading out of game", function()
            local lines = APICheck:Run()
            assert.matches("1%.60%.1", find(lines, "build"))
            assert.are.same(lines, MageToolsDB.apiReport.lines)
        end)

        it("records whether the last whisper text was secret", function()
            local secret = {}
            _G.issecretvalue = function(v) return v == secret end
            APICheck:OnEvent("CHAT_MSG_WHISPER", secret, "Bob-Realm")
            assert.matches("secret string", find(APICheck:Run(), "last whisper"))
        end)
    end)
end)
