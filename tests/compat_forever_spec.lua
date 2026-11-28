require("tests.mocks.wow_api")

local SPELL, FUTURE = 1, 2

-- Fake C_SpellBook: skill lines of { name, spellID, itemType }
local function setSpellBook(lines)
    local items = {}
    local skillLines = {}
    for _, line in ipairs(lines) do
        skillLines[#skillLines + 1] = { itemIndexOffset = #items, numSpellBookItems = #line }
        for _, entry in ipairs(line) do
            items[#items + 1] = { name = entry[1], spellID = entry[2], actionID = entry[2], itemType = entry[3] or SPELL }
        end
    end
    _G.C_SpellBook = {
        GetNumSpellBookSkillLines = function() return #skillLines end,
        GetSpellBookSkillLineInfo = function(i) return skillLines[i] end,
        GetSpellBookItemInfo = function(i) return items[i] end,
    }
end

local function load()
    dofile("Core.lua")
    dofile("Compat_Forever.lua")
end

describe("Compat_Forever", function()
    before_each(function()
        _G.GetSpellInfo = nil
        _G.GetItemIcon = nil
        _G.Enum = {
            SpellBookSpellBank = { Player = 0 },
            SpellBookItemType = { None = 0, Spell = SPELL, FutureSpell = FUTURE },
        }
        _G.C_Spell = {
            GetSpellInfo = function(id)
                if id == 587 or id == "Conjure Food" then
                    return { name = "Conjure Food", iconID = 133952, castTime = 3000, minRange = 0, maxRange = 0, spellID = 587 }
                end
            end,
        }
        _G.C_Item = { GetItemIconByID = function(id) return id == 8079 and 132793 or nil end }
        setSpellBook({})
    end)

    after_each(function()
        _G.C_Spell = nil
        _G.C_Item = nil
        _G.C_SpellBook = nil
        _G.Enum = nil
    end)

    it("marks the addon as the Forever build", function()
        load()
        assert.is_true(MageTools.isForever)
    end)

    describe("GetSpellInfo", function()
        it("recreates the TBC return order from C_Spell", function()
            load()
            local name, rank, icon, castTime, minRange, maxRange, spellID = GetSpellInfo(587)
            assert.are.equal("Conjure Food", name)
            assert.is_nil(rank)
            assert.are.equal(133952, icon)
            assert.are.equal(3000, castTime)
            assert.are.equal(0, minRange)
            assert.are.equal(0, maxRange)
            assert.are.equal(587, spellID)
        end)

        it("returns nil for an unknown spell", function()
            load()
            assert.is_nil(GetSpellInfo(27101))
        end)

        it("leaves a native GetSpellInfo alone", function()
            local native = function() return "native" end
            _G.GetSpellInfo = native
            load()
            assert.are.equal(native, GetSpellInfo)
        end)
    end)

    it("maps GetItemIcon to C_Item.GetItemIconByID", function()
        load()
        assert.are.equal(132793, GetItemIcon(8079))
        assert.is_nil(GetItemIcon(22018))
    end)

    describe("SendChatMessage", function()
        local savedSend
        before_each(function() savedSend = _G.SendChatMessage end)
        after_each(function()
            _G.SendChatMessage = savedSend
            _G.C_ChatInfo.SendChatMessage = nil
        end)

        it("falls back to C_ChatInfo.SendChatMessage when the global is missing", function()
            _G.SendChatMessage = nil
            local sent
            _G.C_ChatInfo.SendChatMessage = function(msg, chatType, lang, target) sent = { msg, chatType, target } end
            load()
            SendChatMessage("hi", "WHISPER", nil, "Bob")
            assert.are.same({ "hi", "WHISPER", "Bob" }, sent)
        end)

        it("keeps a native global", function()
            local native = function() end
            _G.SendChatMessage = native
            load()
            assert.are.equal(native, SendChatMessage)
        end)
    end)

    describe("FindSpellInBook", function()
        it("finds the highest learned rank across skill lines", function()
            setSpellBook({
                { { "Attack", 6603 } },
                { { "Conjure Water", 5504 }, { "Conjure Water", 5505 }, { "Teleport: Dalaran", 1297659 } },
            })
            load()
            assert.are.equal(5505, MageTools:FindSpellInBook("Conjure Water"))
            assert.are.equal(1297659, MageTools:FindSpellInBook("Teleport: Dalaran"))
        end)

        it("ignores spells the player has not learned yet", function()
            setSpellBook({
                { { "Conjure Food", 587 }, { "Conjure Food", 597, FUTURE }, { "Conjure Mana Ruby", 10054, FUTURE } },
            })
            load()
            assert.are.equal(587, MageTools:FindSpellInBook("Conjure Food"))
            assert.is_nil(MageTools:FindSpellInBook("Conjure Mana Ruby"))
        end)

        it("returns nil for spells that are not in the book", function()
            setSpellBook({ { { "Frost Armor", 168 } } })
            load()
            assert.is_nil(MageTools:FindSpellInBook("Ritual of Refreshment"))
        end)
    end)
end)
