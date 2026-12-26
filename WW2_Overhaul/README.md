# WW2 Overhaul: Europe 1939

A single-player World War II scenario for Civilization VI, beginning in September 1939. It includes a custom 106x66 Europe map, regional city starts, WW2-era rules, and support for the Serbia Civilization Pack.

## Requirements

- Rise and Fall
- Gathering Storm
- Serbia Civilization Pack to play Serbia and its four leaders

## Start a game

1. Copy both `WW2_Overhaul` and `Serbia_Civ_Pack` into the game's `Mods` folder.
2. Enable both in **Additional Content**.
3. In **Advanced Setup**, select the **WW2 Overhaul** ruleset and **WWII Europe: 1939** map.
4. Start a new game. The WW2 ruleset is single-player only.

The scenario starts in the Modern Era. Each participating civilization receives a pre-settled regional city cluster and a starter force. City locations use the selected civilization's historical region; Serbia starts around Belgrade. The map and start regions are designed for the included scenario map, not arbitrary map scripts. The map-specific roster focuses on nations that fit the 1939 European theatre, including all four Serbia Civilization Pack leaders.

## Starting forces

- 2 Tanks, 3 infantry-equivalent units, 2 Artillery, 1 Builder, and 1 Settler
- A Battleship for coastal starts when a valid sea plot is available
- Serbia's infantry-equivalent unit follows its selected leader: Tito—Partizani; Draza—Chetnik; Milosevic—Neva-M; Dusan—Alemannic Guard
- 500 starting Gold, +15 Gold per turn, +2 Gold per city, and 25% lower unit maintenance

The scenario grants selected WW2-era technologies and civics, and enables Domination victory only. Start a new game after changing the enabled mod set.

## Scenario systems

| System | Behavior |
|---|---|
| War economy | Industrial Zone production focus and military production policies |
| Oil | Oil shortages restrict modern-unit movement |
| Supply and frontlines | Cities and Supply Stations provide supply; supplied units near enemy territory gain a combat bonus |
| Army variants | Set future land-unit production variants per city |
| Factions | Policies identify Axis, Allies, or Comintern membership; declarations propagate between members |
| Subjects | Single-player UI for subject requests and invitations; subject/master wars synchronize at turn start |
| Diplomacy | Relationship bonuses apply while qualifying relationships are active |

These are scenario rules rather than native Civ VI teams or vassal states. The mod is not intended for multiplayer.

## Map

The embedded map is `Maps/WW2_Europe.lua`, fixed at 106x66. Its coastline mask is derived from Natural Earth 1:10m land polygons and its city coordinates from Natural Earth populated places; both are public domain. No Workshop map code or assets are bundled.

For details on the map source and dimensions, see [README_MAP.txt](./README_MAP.txt).
