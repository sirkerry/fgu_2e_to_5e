# 2E to 5E Quick Converter

FGU extension for the 5E ruleset.

Converts AD&D 2E NPCs and Encounters into 5E using the published "quick conversion" formula — a fast, approximate conversion suited to on-the-fly play.

## Conversion Formula

- **Armor Class**: `19 − AC(2E)`, capped at 22
- **Attack bonus**: `HD/2 + 2`, capped at +12
- **Save DC** (for effects the NPC inflicts): `8 + HD/2`, capped at 20
- **HP**: copied directly from the 2E NPC
- **CR/XP**: estimated from the 2E NPC's XP value
- **Speed**: converted from 2E movement rate to 5E feet, including fly/swim/burrow/climb speeds where present

## How to Use

1. Enable this extension in a 5E campaign, alongside a loaded 2E module.
2. **Single NPC**: open a 5E NPC record and drag a 2E NPC's shortcut onto the drop icon on its sheet — the 2E stats convert directly onto that NPC.
3. **Whole Encounter**: open any Battle/Encounter window and drag a 2E Encounter's shortcut onto the drop icon — every NPC in it is converted into a freshly created 5E NPC record, and the encounter's list is updated to point at the new records.

Converted attacks are generated as standard 5E stat-block text (e.g. "Melee Weapon Attack: +7 to hit... Hit: 15 (2d6 + 8) piercing damage"), using the original 2E damage dice and bonus unchanged.

## Known Limitation

Converted attacks are currently always generated as melee attacks ("reach 5 ft."), even if the source weapon was ranged.

## Compatibility

- 5E ruleset only
