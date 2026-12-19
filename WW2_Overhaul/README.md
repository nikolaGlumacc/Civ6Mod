# WW2 Overhaul v5.0

**Requires:** Rise & Fall + Gathering Storm  
**Compatible with:** Serbia Civilization Pack

## CRITICAL — How to start correctly

1. Enable **WW2 Overhaul** + **Serbia Civilization Pack** in Additional Content.
2. Create Game → **Advanced Setup**.
3. **Ruleset** must be set to **WW2 Overhaul** (this locks Industrial start + all WW2 systems).
4. **Map** — choose **WWII Europe** for the included European theatre map. It enables the European and near-Mediterranean roster, then starts each civilization with an empire of pre-founded, populated cities.

The WW2 ruleset exposes this scenario map and a map-restricted European and near-Mediterranean roster; use the standard ruleset for unrestricted civilization and map selection. Countries without a playable civilization are represented by nearby states' cities. Serbia leaders appear in the WW2 roster only when the Serbia Civilization Pack is enabled.

5. Start a new game. The start script creates the preset cities and populations, then grants the starter forces. Serbia starts with Belgrade; Greece and Serbia have separate city clusters around Albania.

## What you should see on turn 1

- Industrial / early-Modern techs already unlocked (no nukes); starting research/civic notifications are dismissed
- **2 Tanks + 3 Infantry (Partizani for Serbia) + 2 Artillery**, plus a Builder and Settler
- If capital is coastal → **1 Battleship**
- Domination victory only

If you still spawn with settlers + scouts + crossbowmen, the **WW2 ruleset was not selected**. Go back to Advanced Setup and set Ruleset = WW2 Overhaul.

## Core systems

| System | Behavior |
|--------|----------|
| Victory | Domination only |
| Start | Industrial + WW2 techs |
| Cities | Historical regional city clusters, with preset populations |
| Starter army | 2 Tank / 3 Infantry (Serbia gets Partizani) / 2 Artillery / 1 Builder / 1 Settler |
| Science | Hard (nukes very late) |
| Oil | 0 Oil → modern units move 1 |
| Research Agreements | Full tech unlock for both sides |
| Open Borders | +4 CS, +1 Move, +3 Loyalty |
| Alliance | Standard Civ VI alliance bonuses |
| Friendship | +8% Gold, +5% Sci |
| Faction blocs | Equip one Axis, Allies, or Comintern policy; members join one another's wars |
| Factory production focus | In each Industrial Zone city, construct one permanent Infantry, Armor, Naval, or Air Factory Line for +30% Production toward that unit category |
| Supply network | Cities supply nearby land units. Build a **Supply Station** with your Builder to add a source; Advanced Setup selects a 5-tile radius or an owned road-connected network. Unsupplied land units take 60 (simple) or 70 (road-network) damage each turn during war |
| Frontlines | Supplied land units adjacent to enemy-owned territory gain +3 Combat Strength; unsupplied units still take attrition during war |
| Subjects | Single-player Subjects panel supports request / invite / leave and keeps subject cities independent; subjects and masters join each other's wars at turn start |

Faction membership is policy-based rather than a fixed Civ VI team. The bloc war script
only propagates declarations; it does not force peace or guarantee AI members choose a bloc.
Open Borders, alliances, and friendships apply their listed bonuses only while at least one
matching relationship is active; the bonuses no longer stack every turn.
The Subjects panel is single-player only. Civ VI has no native vassal/no-war state, so
subjects and masters synchronize wars at the start of each turn rather than sharing a
native diplomatic status.

## Files

`Data/` = SQL, `Lua/` = scripts. Ruleset = `Data/WW2_Ruleset.xml`.
