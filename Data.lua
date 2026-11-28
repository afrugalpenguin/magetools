local MT = MageTools

MT.TELEPORTS = {
    -- Alliance
    { spellID = 3561,  name = "Stormwind",    faction = "Alliance" },
    { spellID = 3562,  name = "Ironforge",    faction = "Alliance" },
    { spellID = 3565,  name = "Darnassus",    faction = "Alliance" },
    { spellID = 32271, name = "Exodar",       faction = "Alliance" },
    { spellID = 49359, name = "Theramore",   faction = "Alliance" },
    -- Horde
    { spellID = 3567,  name = "Orgrimmar",    faction = "Horde" },
    { spellID = 3563,  name = "Undercity",    faction = "Horde" },
    { spellID = 3566,  name = "Thunder Bluff", faction = "Horde" },
    { spellID = 32272, name = "Silvermoon",   faction = "Horde" },
    { spellID = 49358, name = "Stonard",     faction = "Horde" },
    -- Shattrath (faction-specific spell IDs)
    { spellID = 33690, name = "Shattrath",    faction = "Alliance" },
    { spellID = 35715, name = "Shattrath",    faction = "Horde" },
    -- WoW Forever only (level 50, both factions, no matching portal)
    { spellID = 1297659, name = "Dalaran",    faction = "Neutral" },
}

MT.PORTALS = {
    -- Alliance
    { spellID = 10059, name = "Stormwind",    faction = "Alliance" },
    { spellID = 11416, name = "Ironforge",    faction = "Alliance" },
    { spellID = 11419, name = "Darnassus",    faction = "Alliance" },
    { spellID = 32266, name = "Exodar",       faction = "Alliance" },
    { spellID = 49360, name = "Theramore",   faction = "Alliance" },
    -- Horde
    { spellID = 11417, name = "Orgrimmar",    faction = "Horde" },
    { spellID = 11418, name = "Undercity",    faction = "Horde" },
    { spellID = 11420, name = "Thunder Bluff", faction = "Horde" },
    { spellID = 32267, name = "Silvermoon",   faction = "Horde" },
    { spellID = 49361, name = "Stonard",     faction = "Horde" },
    -- Shattrath (faction-specific spell IDs)
    { spellID = 33691, name = "Shattrath",    faction = "Alliance" },
    { spellID = 35717, name = "Shattrath",    faction = "Horde" },
}

-- Conjured food item IDs (all ranks, highest first)
MT.CONJURED_FOOD = {
    22019, -- Conjured Croissant (Rank 8)
    22895, -- Conjured Cinnamon Roll (Rank 7)
    8076,  -- Conjured Sweet Roll (Rank 6)
    8075,  -- Conjured Sourdough (Rank 5)
    1487,  -- Conjured Pumpernickel (Rank 4)
    1114,  -- Conjured Rye (Rank 3)
    1113,  -- Conjured Bread (Rank 2)
    5349,  -- Conjured Muffin (Rank 1)
}

-- Conjured water item IDs (all ranks, highest first)
MT.CONJURED_WATER = {
    30703, -- Conjured Mountain Spring Water (Rank 9)
    22018, -- Conjured Glacier Water (Rank 8)
    8079,  -- Conjured Crystal Water (Rank 7)
    8078,  -- Conjured Sparkling Water (Rank 6)
    8077,  -- Conjured Mineral Water (Rank 5)
    3772,  -- Conjured Spring Water (Rank 4)
    2136,  -- Conjured Purified Water (Rank 3)
    2288,  -- Conjured Fresh Water (Rank 2)
    5350,  -- Conjured Water (Rank 1)
}

-- Conjured Mana Biscuit (from Ritual of Refreshment — counts as both food and water)
MT.CONJURED_BISCUITS = { 34062 }

-- Mana gem item IDs (highest first)
MT.MANA_GEMS = {
    22044, -- Mana Emerald
    8008,  -- Mana Ruby
    8007,  -- Mana Citrine
    5513,  -- Mana Jade
    5514,  -- Mana Agate
}

-- Conjure spell IDs. Cast attributes are set by spell NAME, which selects the
-- highest known rank, so these only need to resolve to the right name. Rank 1
-- is used because higher ranks are absent from the Era client's spell data.
MT.CONJURE_FOOD_SPELL = 587    -- Conjure Food (Rank 1 anchor; exists on Era and TBC)
MT.CONJURE_WATER_SPELL = 5504  -- Conjure Water (Rank 1 anchor; exists on Era and TBC)
MT.CONJURE_GEM_SPELL = 27101   -- Conjure Mana Emerald

-- Reagent item IDs
MT.RUNE_OF_TELEPORTATION = 17031
MT.RUNE_OF_PORTALS = 17032

-- Build a lookup set of all conjured item IDs for fast bag scanning
MT.CONJURED_ITEM_SET = {}
for _, id in ipairs(MT.CONJURED_FOOD) do MT.CONJURED_ITEM_SET[id] = "food" end
for _, id in ipairs(MT.CONJURED_WATER) do MT.CONJURED_ITEM_SET[id] = "water" end
for _, id in ipairs(MT.CONJURED_BISCUITS) do MT.CONJURED_ITEM_SET[id] = "biscuit" end
for _, id in ipairs(MT.MANA_GEMS) do MT.CONJURED_ITEM_SET[id] = "gem" end
MT.CONJURED_ITEM_SET[MT.RUNE_OF_TELEPORTATION] = "teleportRune"
MT.CONJURED_ITEM_SET[MT.RUNE_OF_PORTALS] = "portalRune"
