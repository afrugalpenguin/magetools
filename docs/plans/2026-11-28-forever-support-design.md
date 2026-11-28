# WoW Forever Support - Design

Issue: #6

## Goal

Ship a WoW Forever build of MageTools from the same tag and CurseForge project as the
TBC Anniversary (20505) and Classic Era (11507) builds, without changing TBC or Era behaviour.

## Approach

Follow PaladinTools and Castborn: a third TOC, `MageTools_Camelot.toc` (Interface 16001),
lists the shared files plus Forever-only `*_Forever.lua` files. The TBC and Era TOCs are unchanged.

## How Forever differs

Forever is the `camelot` game type on the retail codebase.

- Missing: `GetSpellInfo`, `GetItemIcon`, `GetSpellBookItemName`, `GetSpellBookItemInfo`,
  `BOOKTYPE_SPELL`, `InterfaceOptions_AddCategory`.
- `SendChatMessage` may only exist as `C_ChatInfo.SendChatMessage`.
- Native: `IsSpellKnown`, `GetItemCount`, `C_Container`, `ClickTradeButton`, `Settings`, secure templates.
- Secret values: whisper text is secret while chat messaging is locked down, and whispers
  cannot be sent then. `issecretvalue` is nil on TBC and Era.

## Components

- **Compat_Forever.lua** (loaded straight after Core.lua): sets `MageTools.isForever`;
  recreates `GetSpellInfo` (TBC return order), `GetItemIcon`, `SendChatMessage`;
  defines `MageTools:FindSpellInBook(name)` over `C_SpellBook`, skipping FutureSpell items.
- **Core.lua / PopupMenu.lua**: PopupMenu's local spellbook scan moves to Core.lua as
  `MT:FindSpellInBook` (TBC/Era version). Compat_Forever loads right after Core.lua and replaces it.
- **TradeHelper.lua**: ignore whispers/party messages whose text or sender is secret; skip
  auto-replies under `C_ChatInfo.InChatMessagingLockdown()`. Both nil-safe on TBC/Era.
- **APICheck_Forever.lua**: `/mgtapi` probe printing build, lockdown state, spellbook hits for
  the conjure/buff names, `IsSpellKnown` for every teleport/portal, item icon availability for
  every conjured item ID, and the last whisper's secrecy. Saved to `MageToolsDB.apiReport`.

## Spell and item data (ForeverDB, build 1.60.1.71139)

- Not on Forever: Exodar, Silvermoon, Shattrath, Theramore, Stonard teleports/portals; Mana
  Emerald; Ritual of Refreshment / Mana Biscuit; Molten Armor. The popup already filters by
  `IsSpellKnown` and spellbook name, so no change is needed.
- New: **Teleport: Dalaran** 1297659 (level 50, no matching portal), added as `faction = "Neutral"`.
- New: **Conjure Water Rank 8** (Mountain Spring Water). Its item ID is unconfirmed; TBC's
  30703 is already in the water list. The probe reports whether it exists on Forever.

## Testing

busted specs under `tests/` with a minimal WoW API mock, plus a GitHub Actions workflow
(also run before release packaging):

- Compat shims and the `C_SpellBook` scan.
- TBC `FindSpellInBook` behaviour pinned.
- TradeHelper secret-text and lockdown guards; TBC reply behaviour pinned.
- TOC consistency: all three TOCs share metadata and shared files in the same order; Forever
  files appear only in the Camelot TOC; Compat loads right after Core.lua.

In-game checks after merge: `/mgtapi` out of combat, popup casts, HUD icons, whisper queue.
