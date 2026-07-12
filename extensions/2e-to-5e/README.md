# 2E to 5E Quick Converter

FGU extension for the 5E ruleset. Converts AD&D 2E NPCs and Encounters into
5E using Wizards' own published "quick conversion" formula — a fast,
approximate conversion meant for on-the-fly play, not the hand-curated,
Monster-Manual-equivalent-matching approach the "Classic Modules Today"
series uses (that's a design/curation problem, not something a script can
automate).

## Formula

Confirmed by two independent sources (the official *Conversions to 5th
Edition D&D* "Quick Conversions" section, and a matching pasted excerpt):

- **Armor Class**: `19 - AC(2E)`, capped at 22
- **Attack bonus**: `HD/2 + 2`, capped at +12
- **Save DC** (for effects the NPC inflicts): `8 + HD/2`, capped at 20
- **HP**: copied directly — no formula exists in any source for this; the
  "use the 5E Monster Manual's HP for a similar creature" alternative
  requires curation (finding the matching MM entry), out of scope here.
- **NPC's own saving throws**: left alone entirely (5E's auto-computed
  ability-modifier value, no bonus layered on) — matches most real 5E
  Monster Manual entries, and a community "2E to 5E simple conversion
  guidelines" doc's own recommendation over a more involved per-category
  heuristic.

Two gaps the quick formula alone doesn't cover, filled from that same
community guide:
- **CR/XP**: 5E requires both fields set explicitly, with no auto-lookup
  between them. 2E's own `xp` field is run through the guide's Appendix 1
  (2E XP range → 5E CR) estimator table, then the standard published 5E
  CR→XP table supplies the matching XP.
- **Speed**: 2E's raw movement rate doesn't mean anything in 5E's feet
  convention. Converted deterministically (≤12: ÷3×10 rounded to nearest
  10; >12: ×2 rounded to nearest 10), parsing 2E's Fl/Sw/Br/Cl movement-type
  prefixes into 5E's "fly"/"swim"/"burrow"/"climb" speed string format.
  (`Wb`, web-walking, has no numeric 5E equivalent — it's the Web Walker
  trait — so it's dropped rather than guessed at.)

## How to use it

1. Enable this extension in a 5E campaign, alongside a loaded 2E module
   (this extension's `<acceptfrom ruleset="2E">` manifest lets a 2E module
   open under the 5E ruleset at all — otherwise FGU blocks it as
   incompatible).
2. **Single NPC**: open a 5E NPC record, drag a 2E NPC's shortcut onto the
   drop icon on its sheet. The 2E stats convert directly onto that NPC.
3. **Whole Encounter**: open any Battle/Encounter window, drag a 2E
   Encounter's shortcut onto the drop icon. Every NPC in it gets a freshly
   created, converted 5E NPC record, and the encounter's own NPC list is
   rewired to point at the new records (the source encounter's *own*
   npclist is mutated in place — matching the `FG BX to OSE` reference
   extension's approach — rather than building a separate new battle
   record, since `battle.npclist` (link/count/name) is a generic CoreRPG
   structure 2E and 5E share identically).

## Attacks: generated stat-block text, not discrete fields

5E doesn't store an NPC action's to-hit/damage as numbers anywhere — the
whole thing is a free-text `desc` field (e.g. `"Melee Weapon Attack: +7 to
hit, reach 5 ft., one target. Hit: 15 (2d6 + 8) piercing damage."`),
regex-parsed at roll time by `PowerManager.parseNPCPower`. So for every 2E
`weaponlist`/`damagelist` entry, this extension *generates* correctly
formatted text in that exact phrasing — damage dice/bonus/type are copied
verbatim from 2E (no die-size adjustment; a 2E monster keeping lower/
different damage than a "proper" 5E equivalent is an accepted, intentional
feature of quick conversion per both source guides, not a bug).

**Known v1 simplification:** every converted attack is emitted as a melee
"reach 5 ft." attack. Detecting ranged weapons from 2E data and emitting
`"Ranged Weapon Attack... range X/Y ft."` instead isn't implemented yet.

## Compatibility

- 5E ruleset only (`<ruleset><name>5E</name></ruleset>` in `extension.xml`)
- Merges a drop-icon `<genericcontrol>` onto 5E's `npc` and CoreRPG's
  `battle_buttons` windowclasses (reusing the stock `button_link_npc`/
  `button_link_battle` icons — no custom graphics needed)
- No stock 5E/CoreRPG file is edited; NPC/Encounter creation goes through
  normal `DB.setValue`/`createChild` calls

## Installation

Drop the `2e-to-5e` folder into your Fantasy Grounds Unity `extensions/`
directory and enable it when loading a 5E campaign.
