require("tests.mocks.wow_api")

-- TBC / Era spellbook: a flat list of { name, spellID }
local function setSpellBook(entries)
    _G.BOOKTYPE_SPELL = "spell"
    _G.GetSpellBookItemName = function(i, bookType)
        assert.are.equal("spell", bookType)
        return entries[i] and entries[i][1]
    end
    _G.GetSpellBookItemInfo = function(i, bookType)
        return "SPELL", entries[i] and entries[i][2]
    end
end

describe("Core FindSpellInBook (TBC and Era)", function()
    before_each(function()
        dofile("Core.lua")
    end)

    after_each(function()
        _G.GetSpellBookItemName = nil
        _G.GetSpellBookItemInfo = nil
        _G.BOOKTYPE_SPELL = nil
    end)

    it("returns the highest rank, which is the last match in the book", function()
        setSpellBook({ { "Frost Armor", 168 }, { "Conjure Water", 5504 }, { "Conjure Water", 5505 }, { "Conjure Water", 5506 } })
        assert.are.equal(5506, MageTools:FindSpellInBook("Conjure Water"))
        assert.are.equal(168, MageTools:FindSpellInBook("Frost Armor"))
    end)

    it("returns nil for a spell that is not in the book", function()
        setSpellBook({ { "Frost Armor", 168 } })
        assert.is_nil(MageTools:FindSpellInBook("Conjure Mana Emerald"))
    end)
end)

describe("Data", function()
    before_each(function()
        dofile("Core.lua")
        dofile("Data.lua")
    end)

    it("offers Teleport: Dalaran to both factions", function()
        local found
        for _, spell in ipairs(MageTools.TELEPORTS) do
            if spell.spellID == 1297659 then found = spell end
        end
        assert.is_not_nil(found)
        assert.are.equal("Dalaran", found.name)
        assert.are.equal("Neutral", found.faction)
    end)
end)
