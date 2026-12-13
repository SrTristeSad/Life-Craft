# Life Craft

Independent farming and life simulation game built on Luanti 5.9+.
No VoxeLibre or other game dependency. Engine not bundled.

## Run on Windows or Linux
1. Install Luanti from https://www.luanti.org/downloads/.
2. Clone or extract this repository as `life_craft` into the Luanti user data `games` directory.
   On Windows portable builds this is usually the `games` directory next to `bin`.
3. Restart Luanti, select Life Craft, create a **new** world and start.
   The game uses singlenode and overrides it with its regional generator.
4. Use `/region` to display the current area and coordinates.

## Region v2
384 x 384 playable nodes, X and Z from -192 to 191. North is +Z.
The town and farm have flat terrain and initial accessible buildings.
- Farm: X -151..-46, Z 14..87. Spawn near (-100, 9, 32).
- Town site: X 15..133, Z 14..86.
- Forest: north and western edge.
- Lake: northwest, centered at (-66,126), with a sandy shore.
- Mountain: northeast, with road access from the town.
- Farmhouse, general store, blacksmith, clinic, inn and two residential houses: empty prototype interiors and stepped roofs.
- Fields: open terrain around reserved sites.
- Beach and sea: south.
- Regional roads: east and north exits reserved for future destinations.
- No infinite terrain: physical boundary plus player recovery.
- Deterministic geography and trees, generated per chunk in the mapgen environment.

The prototype textures are generated from original colors, and are temporary.
No NPCs, farming mechanics, shop interactions, interior furniture, character model, intercity transport or standalone executable yet.
Old generated chunks will not change automatically if the layout is revised.

## Checks
`lua5.1 tests/layout_test.lua` checks the pure layout logic. GitHub Actions also checks Lua syntax.
`lua5.1 tests/structures_test.lua` checks building footprints, entrances and chunk seams.
Actual rendering and multiplayer behavior require an engine playtest.
