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
No complete interiors, character model, intercity transport or standalone executable yet.
Old generated chunks will not change automatically if the layout is revised.

## Checks
`lua5.1 tests/layout_test.lua` checks the pure layout logic. GitHub Actions also checks Lua syntax.
`lua5.1 tests/structures_test.lua` checks building footprints, entrances and chunk seams.
Actual rendering and multiplayer behavior require an engine playtest.

## Life and farming v1
- Four 28-day seasons; a year lasts 112 days. World starts at 06:00, each 10 game minutes takes 7 real seconds. At 02:00 the next day starts automatically. Time stops when no players are online.
- Persistent calendar and energy (270), restored each new day. Use /sleep inside the farmhouse in singleplayer to advance the day.
- Starter hoe, watering can and 15 turnip seeds. Select hoe and click grass/dirt on the farm to till, select seeds and right-click tilled soil, use watering can on soil or crop daily. Right-click mature crops to harvest with an empty hand. Growth is measured in watered days, not real seconds. Crops outside their season wither.
- Turnip, potato, tomato, pumpkin have original pixel sprites and seasonal growth definitions. Turnip seeds are provided initially; seasonal seeds can be purchased at the general store. Watering can has unlimited water for this prototype. No tool wear, health or multiplayer sleep yet.
- New player inventory has 12 slots (8 hotbar + 4 backpack); existing inventories are not truncated.
- Run lua5.1 tests/life_test.lua for calendar/growth rules.

## Economy v1
- 500 starting gold per player, saved with pending shipments. Balance is displayed in the HUD.
- General store counter at (31,9,48), open from 09:00 until 17:00; right-click to buy seasonal seeds individually or in packs of five.
- Shipping box at (-111,9,32); right-click to ship one or all harvested crops. Payment is credited once on the next game day, including when returning after an absence.
- Prices are provisional and fixed. Mira is the first merchant NPC; counter interaction remains available. Existing worlds attempt to install the stations when their original floor loads, provided the space is free. New worlds generate them with the buildings.
- Run lua5.1 tests/economy_test.lua for transaction and settlement rules.

## Skills and gathering v1
- Five independent skills (farming, mining, foraging, fishing and combat), levels 0-10, persistent XP and a Skills button in inventory or /skills.
- Harvest crops for farming XP; use axe on branches and full generated trees for wood, pickaxe on loose rocks for stone, scythe on weeds for fiber, or right-click wild herbs to forage. Higher relevant levels reduce tool energy cost. Native digging is disabled for generated trees and debris.
- New tools are granted once per player on join, without truncating old inventory. If full, free space and rejoin.
- New chunks contain deterministic surface debris; use a new world to see it everywhere. Existing generated areas are not overwritten. Resources do not yet respawn; no combat activities or tool upgrades yet. Loose stone is separate from the underlying terrain; mining caves come later.
- Run lua5.1 tests/skills_test.lua for progression and debris placement checks.

## Professions and crafting v1
- Skills menu offers one branch choice at level 5 and a child choice at level 10 for each independent skill. Choices persist and cannot yet be reset. Existing XP is preserved.
- Active effects: Tiller crop price, Agriculturist growth (rounded up to whole days, set when planting), Miner extra loose stone, Forester extra wood, Gatherer chance of extra wild herbs. Other effects are explicitly marked future in the UI until their corresponding mechanics exist.
- Craft menu (/crafting or inventory): chest (50 wood, available immediately), field snack (2 herbs, foraging 1; restores 45 energy), torch (1 wood + 2 fiber, mining 1), gravel path (2 stone, mining 2). Server checks unlock, ingredients and inventory room before committing. Crafted objects can be placed on the farm. Chest has 24 owner-only storage slots. These recipes and icons are provisional.
- Run lua5.1 tests/professions_test.lua for branch and crafting rules.

## Villagers v1
- Four original villagers: Mira (shopkeeper), Bram (blacksmith), Elin (healer), Rowan (innkeeper). Original low-poly OBJ mesh with individual palettes; no borrowed assets. Mesh has no skeletal animation yet.
- Daily home, work and leisure destinations follow the shared game clock. Nearby NPCs navigate loaded terrain using engine pathfinding; distant NPCs are represented by their schedule and spawn at the appropriate destination when approached. If a path is blocked or unloaded, they wait and retry. No economic simulation or advanced AI yet.
- Right-click to talk; one friendship gain per day. Hold a crop or resource to give a gift (one per day, two per week, individual likes/dislikes). Friendship is persisted per player, capped at 10 hearts. Open Social via inventory or /social.
- Mira's shop button opens the existing seed shop when near the counter. Other jobs have dialogue and routines but no service interfaces yet. Run lua5.1 tests/npcs_test.lua for schedule and relationship rules.

## Livestock v1
- New worlds include a starter coop (southwest farm, -144,53) and barn (-126,59), each with four animal slots per player. Buildings are available immediately for this prototype; construction purchases are future work. Use a new world to obtain the shelters; old terrain is not overwritten.
- Animal supplies counter (34,9,48) in the general store, 09:00-17:00: chicken 800g, cow 1500g, 10 hay 100g. Each animal is owned and persisted per player. Buy animals and visit their shelter. Right-click your animal to feed one hay, pet, or collect its product.
- Chickens mature in 3 days, cows in 5. Feeding produces at most one egg/milk on the next eligible day; uncollected products are capped at one. Missed feeding reduces friendship, not animal survival. No automatic feeding, breeding or milk pail yet. Original simple OBJ models wander within their shelter slots; no skeletal animation.
- Eggs sell for 50g, milk 125g, Rancher adds 20%. Shipping settles the next morning. Collection gives farming XP. Prices and capacities are provisional. Run lua5.1 tests/animals_test.lua.

## Fishing v1
- A fishing rod is granted once on join. Clear an inventory slot and rejoin if needed. Cast into lake or sea water from shore (up to 12 nodes), wait for the bite, click within 2.5 seconds, then click when the moving marker crosses the target zone. Three hits catch the fish; two misses release it. Moving away or switching tools cancels the attempt. Casting costs energy.
- Six fish have seasonal, time-of-day and habitat availability. Fishing level widens the target zone; successful catches grant XP. Fisher and Angler improve sale price, Pirate can grant bonus stone. Fish are sold on a separate page of the existing overnight shipping box.
- Prototype timing HUD, no visible bobber, rod casting animation, bait or crab pots yet. Prices and timing are provisional. Run lua5.1 tests/fishing_test.lua.

## Mines and combat v1
- New worlds include a mine entrance at (125,9,122), near the mountain road. Right-click and select floor 1. Fifteen sealed underground rooms, with stairs down, surface return and elevator checkpoints at 5, 10, 15. Deepest visited floor is persistent per player. Existing generated terrain is not overwritten; use a new world if mine rooms are missing.
- Use pickaxe on deposits for stone, coal, copper, iron and gold. Deeper floors contain different ores. Mining XP and Miner/Prospector bonuses are active. Deposits are finite for now; no smelting or ore shipping yet.
- Starter rusty sword, one slime per occupied floor (respawns on the next day), combat XP and gel loot. A custom mine-only health pool starts at 100; defeat sends the player to the farm, without item loss. Fighter, Brute, Defender, Scout and Desperado bonuses are active. Native damage remains disabled. No boss, equipment upgrades, randomized cave layouts or enemy animations yet.
- Run lua5.1 tests/mines_test.lua for floor geometry, resources and combat rules.

## Metalwork v1
- Mining level 1 unlocks a furnace (25 stone, 20 copper ore). Place it on the farm; right-click with empty hand. Each owner-only furnace processes 5 ore + 1 coal into a bar, in 30/120/300 game minutes for copper/iron/gold. Progress is saved and continues while the area is unloaded, based on world time. Collect the completed bar before starting another batch.
- Bram's counter (52,9,48), open 09:00-17:00, upgrades axe, pickaxe, hoe and watering can in copper, iron and gold tiers. Each tier costs five corresponding bars plus 2000/5000/10000 gold; the tool is held for two days. One pending upgrade per player. Tool metadata preserves tier; upgrades reduce energy use, and upgraded pickaxes yield more mine resources. No multi-tile hoe or watering yet. Existing worlds install the counter on its original floor if space is free.
- Bars can be shipped in a separate tab; Blacksmith profession increases bar prices by 50%. Prices and timing are provisional. Run lua5.1 tests/metalwork_test.lua.

## Artisan production v1
- Farming unlocks the mayonnaise machine (level 2, 15 wood + 15 stone + 1 copper bar), preserves jar (level 4, 50 wood + 40 stone + 8 coal), and cheese press (level 6, 45 wood + 45 stone + 1 copper bar). Crafting has pages. Place machines on the farm and right-click to operate.
- One input per batch: egg to mayonnaise (180 game minutes), milk to cheese (200), turnip/potato/pumpkin to pickles and tomato to jam (1200). Jobs are owner-only, stored in node metadata, and continue with world time even when unloaded. Collect before starting another batch; busy machines cannot be dug up. No automation, fruit orchards, quality tiers or visual production animations yet.
- Six artisan goods sell via the Artisan tab of the shipping box. Artisan profession adds 40% to their sale price. Prices, visuals and unlocks are provisional. Run lua5.1 tests/artisan_test.lua.

## Advanced farming v1
- Basic fertilizer (farming 1, 2 fiber makes 2) is applied to empty tilled soil before planting. It improves the chance of silver/gold crops; quality also depends on farming level. Quality variants have distinct inventory items and sell for 125%/150% of base price, with Tiller bonus. The shipping box has two Quality pages. Processing machines accept higher-quality crops after normal crops, but produce standard goods.
- Sprinkler (farming 2, copper + iron bar) waters four adjacent tiles; quality sprinkler (farming 6, iron + gold bar) waters eight. Place on ground next to tilled soil. Irrigation runs automatically while loaded and resumes on load; days spent with the farm entirely unloaded are not retroactively watered. No water refill requirement yet.
- Tomato regrows in three watered days after harvest, within its original season. Existing crops remain compatible. Apple seedlings cost 2000g at the general store year-round; plant on farm grass with space around them. Trees mature after 28 days, survive seasons, and yield one apple per day in autumn when collected. Apple sells for 100g on the second Quality page. Fruit is not yet processed by machines. Models and balance provisional. Run lua5.1 tests/farm_extensions_test.lua.

## Carpentry v1
- New worlds reserve empty plots for the coop and barn; existing built shelters are recognized without charging or removing them. Ada the carpenter works at the new town workshop (counter 125,9,53), 09:00-17:00. Existing generated towns may lack the workshop and need a new world for that building.
- Coop: 4000g, 300 wood, 100 stone, 2 days. Barn: 6000g, 350 wood, 150 stone, 2 days. Farmhouse extension: 10000g, 450 wood, 3 days; adds a connected room usable for sleeping. Fixed plots, one shared project at a time; no free placement yet.
- Visit the plot before ordering so its mapblocks exist, clear obstructions, pay at the workshop, then return near the plot after the due day. Completion refuses to overwrite unexpected nodes or build around players; a blocked job remains pending without charging again. Livestock purchases require a built shelter. No NPC construction animation or movable buildings yet. Run lua5.1 tests/construction_test.lua.

## Cooking v1
- The farmhouse extension unlocks a stove at (-116,9,50), installed when approached if the original floor is present and the space is clear. Five meals use existing crops, fish and animal products; recipes unlock at farming levels 0-5. Quality crops are accepted, using normal before silver before gold. Ingredients and inventory space are checked before committing the recipe.
- Rowan's restaurant counter (110,9,50) opens 11:00-21:00 and sells all five meals without recipe unlock requirements. Existing inns install the counter on load if space is free.
- Hold a meal and left-click to consume. Meals restore energy up to 270 and custom mine health up to its current maximum, while inside the mine. A meal is not consumed if neither value can recover. Food prices, recipes and visuals are provisional. No cooking XP, recipe collection, buffs or cooked-food shipping yet. Run lua5.1 tests/cooking_test.lua.

## Town calendar and requests v1
- Town noticeboard at (78,9,62), or use /calendar or the inventory Calendar button. Calendar shows 28 days of the current season, five villager birthdays and four annual events. Birthday gifts multiply friendship changes by eight and do not count toward the weekly gift limit; daily limit remains. Quality crops can be gifted.
- Two weekly request offers, one active at a time, accepted at the noticeboard. Deliver the items to the requester within two game days for immediate gold and 100 friendship. Quality crops are accepted. Journal can be viewed remotely; abandoning or expiring does not reopen that week's offer. Progress is persisted per player.
- Four seasonal festivals (spring 13, summer 20, autumn 16, winter 25), 10:00-18:00. Villagers gather at plaza destinations. Contribute the listed item at the noticeboard for gold and 40 friendship with each villager, once per annual occurrence. Event names, rewards and dates are provisional. No festival-specific minigames, decorations or cutscenes yet. Run lua5.1 tests/calendar_test.lua.

## Weather and resource renewal v1
- Deterministic daily weather (clear, rain, summer storms, winter snow); HUD and /weather show the forecast. Seasonal festivals remain clear. Local rain/snow particles appear outdoors. Natural foliage changes palette over the four seasons; terrain and tree models remain unchanged.
- Rain and storms water exposed tilled soil, including catch-up for past rainy days when a crop is loaded. Catch-up checks the current overhead column, not historical roof changes. Manual watering is counted once per day; crops cannot survive a skipped season. Snow does not water crops.
- Newly harvested natural debris and trees in forest/field zones, plus mine deposits, are recorded in persistent renewal jobs. Herbs/weeds return after 3 days, branches 5, surface rocks 7, trees 14, mine deposits 3. Jobs wait for a player nearby (but not standing at the spot), loaded nodes, original ground and clear space; never replace placed objects. No renewal of farm debris, or resources removed before this update. Run lua5.1 tests/weather_test.lua.

## Relationships v1
- Five adult villagers have friendship-dependent dialogue and three authored heart events each, at 2, 4 and 6 hearts. Open Relationship in the NPC conversation. Each event has two responses, distinct reactions and a one-time friendship bonus, saved per player. Existing friendship points and gifts remain compatible.
- Dating is optional at 8 hearts after completing all three events. Any of the five adult villagers may be chosen, with one active partner per player. Propose at 10 hearts after finishing the farmhouse extension. A wedding conversation becomes available three game days later. Dating and engagements can be ended with confirmation and a friendship penalty; marriage is persistent. These are initial dialogue-based interactions, not animated cutscenes or an exclusive shared-world marriage simulation. Spouses retain their current jobs and homes; no cohabitation, children, divorce or ceremony visuals yet. Run lua5.1 tests/relationships_test.lua.

## Backpack and furniture v1
- Buy a 24-slot backpack (2000g) and then a 40-slot backpack (10000g) at Mira's general store during opening hours. Inventory upgrades are persistent, never shrink existing inventories, and preserve the eight-slot hotbar. Organize storage sorts and combines compatible stacks outside the hotbar without merging different item metadata or wear.
- Six furniture recipes unlock at foraging levels 0-2: chair, table, bed, rug, floor lamp and decorative cabinet. Place on the wooden floor inside the farmhouse or completed extension; furniture faces the placement direction and can be retrieved by its owner. The lamp emits light and the bed opens the existing sleep mechanic. Cabinet is decorative only; chairs are not sittable yet. Chest inventory access requires ownership and proximity; empty chests can be recovered. Models, prices and materials are provisional. Run lua5.1 tests/inventory_test.lua.

## Community center v1
- New community center at (48,58) in town; collection desk (55,9,65). Five collections: seasonal harvest, farm pantry, valley fish, forest supplies and mountain treasures. Donate items individually or up to the remaining requirement, with quality crop variants accepted. Contributions persist per player and never exceed the required count. /community opens the journal remotely; physical donations require the desk nearby.
- Complete a collection for 800/1000/1000/600/1200g respectively. Completing all five gives an additional 3000g once (7600g total). Each collection also restores a corresponding illuminated display in the shared center; displays are installed only in clear, unprotected spaces and do not replace objects. Individual reward progress remains separate in multiplayer. Existing generated worlds can receive the desk through station migration on clear grass or planks, but the building itself requires fresh terrain. Rewards and models are provisional. No greenhouse, transport unlocks or full renovation animation yet. Run lua5.1 tests/community_test.lua.

## Greenhouse and apiculture v1
- Completing the seasonal harvest community collection unlocks a shared greenhouse on the farm (-91,66). Approach the clear reserved plot to restore its glass walls and roof. Old worlds may require clearing debris or objects; construction will not overwrite them. Its interior permits all-season planting and growth, with manual or sprinkler watering (no rain). Once built, the general store sells seeds from all seasons on paged menus.
- New crops: spring tulip (6 days), summer sunflower (8 days), summer blueberry (8 days, regrows in 4), autumn cranberry (7 days, regrows in 5). All support quality variants and shipping. The shipping box includes New crops and Honey pages plus expanded quality pages.
- Bee house unlocks at farming 3 (40 wood, 8 coal, 1 iron bar). One honey every four game days, collected by right-click. The nearest mature flower within three nodes at batch start determines honey type: wild 100g, tulip 160g, sunflower 200g. Artisan adds 40%. New outside batches pause in winter; existing batches finish. Greenhouse bee houses can start year-round. No bee entities or visible pollination animation yet. Models, balance and unlock are provisional. Run lua5.1 tests/greenhouse_test.lua.

## Livestock expansion v1
- Three new species use the existing barn, with four distinct positions per species: sheep (2500g, wool every 3 days), goat (2200g, goat milk every 2 days), pig (4000g, truffles after pasture feeding). Chicken and cow slots are unchanged. New original OBJ meshes; no animation or age-specific mesh yet.
- Craft pasture grass (2 fiber makes 3, farming level 1) and plant on grass behind the coop (x -143..-135, z 66..78) or barn (x -126..-112, z 74..85). Feed from pasture in the animal care dialog consumes one owned patch; the animal moves to that patch during daytime if clear, returns to its home at evening. No grazing in winter or rain. Wooden fences (2 wood makes 2, foraging 0) are placeable barriers, not yet a gate or enclosure detection system.
- Breed two fed mature animals of the same species with at least 200 friendship each and a vacant reserved slot. Gestation/incubation takes 3-6 days, birth persists even across unloaded areas. This is a simplified paired breeding mechanic without sex-specific genetics. New goods ship under Animals: wool 280g, goat milk 225g, truffle 625g, eligible for Rancher bonus. Prices and models provisional. Run lua5.1 tests/livestock_expansion_test.lua.

## Artisan expansion v2
- Six machines total. Loom (farming 7: 60 wood, 30 fiber, 1 copper bar) turns wool into cloth in 240 game minutes. Oil maker (farming 8: 50 wood, 40 stone, 1 iron bar) turns truffles into oil in 360 minutes. Beverage keg (farming 8: 30 wood, 1 copper bar, 1 iron bar) produces apple cider in 2400 minutes and blueberry juice in 600. Existing cheese press accepts goat milk; preserves jar accepts cranberries. All batches take one input, persist across saves and unloaded areas, and produce one output. Collecting grants 5 farming XP. Existing jobs remain compatible.
- New shipping prices: goat cheese 400g, cranberry jam 220g, cloth 470g, truffle oil 1065g, apple cider 300g, blueberry juice 160g. Artisan profession adds 40%. Two Artisan shipping pages of six products each. Models, recipes, durations and prices are provisional. Drinks are sale items only; no buffs or consumption yet. Run lua5.1 tests/artisan_expansion_test.lua.

## Fishing expansion v2
- 12 rod-caught fish, including catfish, pike, salmon, eel, red snapper and halibut. Existing seasonal/time restrictions remain; eel bites in summer/autumn evenings. Copper rod (fishing 2: 20 wood, 2 copper bars), iron rod (fishing 5: 25 wood, 3 iron bars) have longer cast range and wider timing targets. Craft bait at fishing 1 (2 fiber -> 5); improved rods automatically consume one bait per valid cast if available, halving bite wait. Original rod remains usable. Treasure chance 5%, or 20% with Pirate, with stone or ore rewards.
- Crab pot (fishing 3: 40 wood, 3 iron bars; Trapper: 25 wood, 2 copper bars) places on top of lake/sea water within reach, preserving the water below. Right-click with bait available to set it, return next game day for the catch. Lake: crayfish/snail; sea: shrimp/crab/lobster. 20% debris chance unless Mariner; Luremaster needs no bait and restarts automatically after collection. Catch saved at baiting, no reroll when inventory full, owner-only, cannot dig a loaded pot. Fishing shipping pages now cover both rod and trap catches. Prices/models provisional. No bobber model, advanced rod animation or separate fishing shop yet. Run lua5.1 tests/fishing_expansion_test.lua.

## Mining and combat expansion v2
- Existing 15 floors now have three enemy bands: slime 1-5, faster flying cave bat 6-10, tougher stone guardian 11-15. One enemy per occupied floor per day as before; original rooms and checkpoints remain unchanged. New drops: bat wing and guardian shard.
- Copper, iron and gold swords (combat levels 2, 4, 7) deal 20, 32, 46 base damage respectively, versus 12 for the starter sword. Craft using wood and corresponding bars. Three craftable rings: ruby +4 damage, emerald +15 mine max health, amethyst reduces incoming damage by 3 (minimum 1). Use a ring to equip it; /ring returns it to inventory if there is space. One persistent ring slot. No equipment model on character yet.
- Existing ore deposits now have a 10% gem chance (20% Geologist) by depth and 12% geode chance (24% Excavator). Use geodes to obtain a random gem; Gemologist raises gem sale prices by 30%. Mining shipping page 2 sells four gems and two monster drops. New enemy visuals are simple colored geometry, not animated models. Prices and combat balance provisional; no new floors, armor, bosses or special attacks yet. Run lua5.1 tests/combat_expansion_test.lua.

## Museum and archaeology v1
- New museum at (19,58), desk (26,9,64). Six original archaeological artifacts and four gems form a separate ten-specimen collection. /museum opens the discovery journal anywhere; donating requires the desk nearby and consumes one item. Discovered and donated flags persist independently per player; inventory scanning recognizes existing specimens. Milestone payouts at 3, 6 and 10 donations (300g, 750g, 2000g; 3050g total) are one-time.
- Visible artifact spots in new forest/field terrain can be excavated with a hoe (2 base energy, 12 foraging XP). They renew after seven days under the existing safe renewal rules. Mining (4%), rod fishing (5%) and surface resource gathering outside the farm (2.5%) also yield artifacts, so existing worlds can complete the collection. Old town terrain receives a desk via the existing station migration if clear; the museum building and new dig spots require fresh terrain. Artifact notes and rewards are provisional. No individual display cases or curator NPC yet. Run lua5.1 tests/museum_test.lua.

## Forest expansion v1
- Four seasonal wild items at deterministic forest/field locations: spring wild leek (60g), summer wild berry (80g), autumn forest mushroom (110g), winter root (70g). Plants install near players on clear natural ground, including old worlds, and regenerate after four days. Right-click to collect; Gatherer may double yield. Botanist gives +50% seasonal forage sale value (simplified quality effect); Tracker /forage reports nearest loaded forage coordinates.
- Existing procedural trees have stable oak/maple/pine types based on coordinates. Oaks yield hardwood in addition to wood; Lumberjack increases oak yield and adds hardwood from other trees. Tree tapper (foraging 3, 40 wood + 2 copper bars) attaches beside the base of a maple or pine, yielding maple syrup every five days or pine resin every three days. One tapper per tree; remove it before chopping. Production persists via node metadata. Two new Forest shipping pages, Tapper profession +25% tree sap sale price. Existing tree geometry remains unchanged; species, item sprites and prices are provisional. Run lua5.1 tests/forest_test.lua.

## Transport and stable v1
- Order the stable at Ada's carpentry for 10000g, 150 wood and 50 stone, two days of construction. The reserved plot is (-105,40); visit it before ordering. /horse near the completed stable summons the owner's original OBJ horse. Right-click to mount; use movement controls, Aux1 to move faster, sneak to dismount. One horse per player in memory; it returns to the stable when recalled or after disconnect/despawn. No horse inventory, animation, breeding or persistent parking position yet. Horse movement uses physical collision and blocks entry to sea/lake and out-of-bounds areas.
- Six regional transport stops on existing roads: farm, town, coast, mine, northern road and eastern road. Discover a stop by approaching it. /travel shows coordinates and visited destinations. Completing the Forest supplies community collection unlocks paid travel between visited stops from 06:00 to midnight. Fare 30-80g per destination; arrival terrain is checked after emergence before charging. Dismount before travel. Northern/eastern stops are within the existing finite map, not new towns or separate worlds. No new regional terrain generated. Prices and horse geometry provisional. Run lua5.1 tests/transport_test.lua.

## Visual pass v1
- Oak, maple and pine now use distinct deterministic crown shapes in new terrain and regenerated trees, plus 12 species/season foliage palettes. Previously generated leaves migrate their palette without changing their volume; harvesting handles both legacy and new crowns. Terrain remains voxel-based.
- Improved 32px plank, masonry, roof and bark textures; separate original OBJ meshes for Mira, Bram, Elin, Ada and Rowan, with distinct outfits and hair. Schedules, dialogue and relationships unchanged. These meshes are static; no skeletal animation yet.
- Fourteen town decorations: street lanterns, benches and flower planters. Installed during mapgen or safely when old town terrain is visited, without replacing existing objects. No seating interaction yet. Run lua5.1 tests/visual_layout_test.lua. Actual rendering and movement still require in-engine verification.

## Player visuals v1
- Original animated B3D player model, six weighted bones, actual keyframes for idle, walking, tool swing, moving while swinging, and mounted pose. Palette PNG and reproducible source generator included: node tools/generate_player.mjs. No external assets. Animation state follows player controls and actual horizontal motion; local animations are enabled for responsive third-person view, with the mounted pose taking precedence. Does not change player physics or gameplay tool actions.
- F7 cycles native camera modes. /camera first, /camera third and /camera free store a preference. Camera locking requires compatible Luanti clients (5.12+); older versions retain the native F7 selector. Third-person offset is raised slightly. No custom top-down camera, held-tool mesh, or distinct per-tool swing yet. Automated Lua rules and deterministic asset generation checks are included; actual model loading, orientation and animation require in-engine testing.

## Player appearance and held tools v2
- Open Appearance from the backpack or /appearance. Four skin tones, five shirt colors, four hair colors and three trouser colors (240 combinations), a model preview, and reset. Choices persist in player metadata and change the original model palette without changing gameplay. Existing saves use the original colors by default.
- Seven original OBJ tool meshes (axe, pickaxe, hoe, watering can, scythe, sword, fishing rod) cover twelve existing tools. Held models follow arm_r, use the current tool/metal tier, and disappear when switching to a non-tool. They are noninteractive, nonphysical visual attachments, not inventory objects. Native first-person rendering remains. Tool-specific right-arm gestures use Luanti bone overrides while action controls are held; actual tool actions are unchanged. No new skeleton, hair geometry choices or per-tool action timing yet. Visual alignment and gesture playback still require testing in the client. Run lua5.1 tests/appearance_test.lua.

## Interface v2
- Replaces the text-only clock and separate mine-health text with a compact HUD: day/season/year, in-game time/weather, gold, energy with a graphical bar, current region and mine-only health bar sourced from the existing mine combat system. Cached bar textures use 20 steps; numeric values remain exact. Bounded three-message notification queue merges repeated skill XP and shows level-ups, gold rewards, shipment earnings, discovered transport stops and exhaustion/fainting. No new stats or progression changes.
- Open Map from the backpack or /map. The map texture is derived from the actual finite region layout (192x192 samples), with buildings, terrain zones, roads, transport stops and the player's position at opening/refresh. Transport discovery status comes from the existing save. Choose one of six destinations to display direction and approximate straight-line distance in the HUD; selecting a destination never teleports or bypasses transport unlocks. Underground map marker shows the mine entrance. Clear target in the map. Target persists across sessions. This is a regional overview, not a live minimap or pathfinding route.
- Calendar includes weekday headings and the next seasonal festival countdown. Existing requests, dates and birthdays are unchanged. Run lua5.1 tests/interface_test.lua. UI scale, texture rendering and actual client interactions remain to be checked in Luanti.

## 0.0.33 — alpha preparation
- See [the Portuguese installation and alpha checklist](docs/ALFA.md). Added a separate Luanti engine smoke workflow, using the official pinned server Docker image, a disposable world, registered-item/recipe checks, real map generation probes, liquid raycast and crop/economy callbacks. This does not test client graphics or network-player controls. The normal game does not load the smoke mod. Water is now selectable by liquid-pointing tools, and farming interactions check distance and protection for the soil and crop. Alpha status remains provisional until the engine and manual checklist are validated.

## 0.0.34 — startup fix and optional first steps
- First engine CI run failed before loading mods: Cannot create user data directory. Explicit HOME, LUANTI_USER_PATH and absolute disposable world path now avoid reliance on the numeric container user's passwd entry. Verbose startup logging enabled. This fix still needs confirmation from the next engine run.
- Optional Guide in backpack or /guide: eight persistent milestones recorded only after successful actions (till, plant, water, sleep, harvest, ship crop, receive earnings, purchase seed). New players get one welcome chat message; older saves may enable notifications manually. No progression gates or gold rewards. Smoke test checks five milestones through actual farming callbacks. Pure guide rules have regression tests.

## 0.0.35 — engine startup and persistence checks
- Engine run on 0.0.34 successfully started Luanti 5.16.1 and passed registered item/recipe/command checks, then stopped on a cancelled/failed emergence callback. Smoke now requests individual mapblocks, retries temporary cancellations with a strict limit and reports exact probe coordinates. EMERGE_ERRORED and mismatched nodes remain fatal. Clock synchronization is deferred until the server environment is initialized, fixing the script-init time-of-day warning.
- Smoke creates a crop, settles a pending shipment via the real ledger and L.gold, shuts down cleanly, and reopens the same disposable world to check persisted day, gold, XP, guide and crop state. SQLite mod storage selected for new smoke worlds. A second success marker is required. No client or real player database persistence claimed. Existing gameplay data format is unchanged. See docs/ALFA.md.

## 0.0.36 — Windows candidate distribution
- Confirmed 0.0.35 engine integration: 295 assertions on the initial world and 272 on restart ([run](https://github.com/SrTristeSad/Life-Craft/actions/runs/49163439187)). Logic checks also passed. Client validation remains pending.
- Added install.bat and update.bat for an existing Luanti installation. The updater downloads the official repository's main ZIP; both require confirmation of the data directory, validate source identity, stage the new game before replacement, keep the previous installation outside games, reject unrelated targets and refuse to replace a game directory containing saves. The world directory is untouched. No engine bundled. Windows CI tests local first install, upgrade, backups, rejection of invalid source/target and world preservation; packages the tested game as an artifact. Network update and graphical client still require manual checks. See docs/ALFA.md.

## 0.0.37 — early game interactions
- Added a fixed bed to the starter farmhouse, including conservative installation on an unoccupied floor in existing worlds. Both starter and craftable beds open a confirmation with the next date, and validate proximity again when confirmed. /sleep remains available.
- Crop infotext reports remaining growth days, watering, fertilizer and harvest readiness. Live crops cannot be dug normally; sneak + scythe deliberately removes them, and wilted crops can be cleared with the scythe without sneaking. Occupied tilled soil cannot be dug. Normal harvesting is unchanged. Added engine regression checks for growth status, scythe and bed placement, and pure status checks.
- Confirmed all three 0.0.36 workflows passed. Client-side appearance, controls, real network-player saves and downloadable updater remain manual validation items.

## 0.0.38 — town routines and navigation
- Confirmed 0.0.37 Lua, engine and Windows package workflows all passed. Town NPCs retain their jobs, relationships, festival positions and business hours. They now vary leisure by day, start commuting 45 in-game minutes before work, and stay indoors during rain, storm or snow when off duty.
- Replaced repeated large-volume path searches with bounded four-neighbour town A*, using the real layout, static structures and current loaded-node collision checks. Roads are preferred. Routes persist until destination changes, a blockage occurs or movement stalls; NPCs wait for loaded terrain instead of walking through unknown blocks. Conversing pauses movement for up to 25 real seconds per nearby interaction. Unloaded NPCs remain schedule-based, not an autonomous economy simulation.
- Social panel shows known villagers' live activity/position or scheduled destination when unloaded. Added route reachability, obstacle detour and weather schedule unit tests, plus server smoke probes for all schedule locations, routes and NPC entity activation. Visible walking and rendering remain client validation items.

## 0.0.39 — animated villagers and social encounters
- Converted the five original individual OBJ meshes into weighted B3D meshes with six bones and 80 frames each. Original geometry, proportions and palette are retained as editable source. Deterministic generator: node tools/generate_villagers.mjs; CI verifies the generated bytes. Idle, walking, profession-specific work and talking animations are selected from actual NPC activity. The server verifies model assignment and initial animation; no client-side rendering test is claimed.
- Nearby loaded villagers at leisure or a festival can face each other and chat for five seconds with unobstructed line of sight. Each pair records at most one encounter per in-game day in a bounded persistent ledger (ten possible pairs). Player conversation, departure and work schedules interrupt encounters. No off-screen meetings, invented economic transactions or friendship changes. Unit tests check animation ranges and eligibility/cooldown. All three 0.0.38 workflows passed.

## 0.0.40 — professional interiors
- All three 0.0.39 workflows passed. Added 27 fixed furniture placements in 16 original nodebox types across the general store, smithy, clinic, inn and carpentry. Shelves, crates, forge, anvil, tool racks, examination cot, medicine cabinet, desks, tables/chairs, cooking stove, pantry, workbench, lumber and interior lights use the existing palette and landmark system. No external assets or new inventory grants.
- Villagers face an adjacent profession-specific workstation when starting work. The anvil, inn stove and carpenter's bench open the existing service menus (their original distance, price and hour rules still apply). Clinic furniture is decorative; no new medical economy is introduced. Fixed props are included in map generation and A* obstacle planning. Existing buildings migrate only empty, unprotected cells over the original floor, without replacing objects or saves.
- Added 27 mapgen probes, safe-migration checks and route/door/counter regression tests. Rendering, lighting and actual player interaction remain client validation items.

## 0.0.41 — residential interiors and timed lighting
- All three 0.0.40 workflows passed. Added 22 residential furniture placements across five living spaces, with six new original nodebox types (two bed palettes, wardrobe, bookcase, trunk and lamp), reusing the existing dining table/chair. The original NPC homes and jobs stay unchanged. Residents face their adjacent beds at home; there is no sleep animation or new player sleep location. Existing interior migration respects occupied/protected cells. Total interior fixtures: 49 in 22 types.
- Eight new street lanterns, for 12 in total. Existing street decoration migration now checks proximity to each fixture. Street lamps switch on at 18:00 and off at 06:30; residential lamps switch on at 17:00 and off at 07:00. On/off variants preserve geometry and metadata, and synchronize in active mapblocks or on load. Professional interior lighting is unchanged. Pure and engine checks cover placements, route access and light transitions. The client visual appearance and audio remain unvalidated; no new audio assets are included in this version.

## 0.0.42 — original procedural sound effects
- Ten synthesized mono Ogg Vorbis assets (16 kHz), with editable Python/NumPy generator and FFmpeg encoding/decoding validation. No external recordings, samples or music. Regenerate with python tools/generate_sfx.py mods/lifecraft_life/sounds. Synthetic effects remain prototype quality; subjective audio and loop playback need client checks.
- Movement-based footsteps distinguish wood/stone from soft soil, suppress teleport and mounted/airborne footsteps. Successful farming, gathering, mining, sword hits, fishing casts/bites and cow/chicken petting trigger feedback. Rain uses one player-specific loop; birds, insects and shoreline splash are intermittent outdoor ambience. Nearby loaded chickens/cows and working Bram/Ada emit occasional positional sounds. No sounds for goats, pigs or sheep yet.
- /audio effects 0-100, /audio ambience 0-100, /audio mute and /audio reset manage saved personal levels. Loop handles are stopped when the context changes or the player leaves. Logic tests check context selection, volume validation, movement thresholds and Ogg headers. Engine smoke verifies registration and farming callbacks without a client. All three workflows of 0.0.41 passed.

## 0.0.43 — seasonal festival activities
- Preserved all four festival dates, contribution requirements, friendship bonuses and existing commercial rules. During 10:00–18:00 the plaza receives two temporary display stalls and two banners, in four seasonal palettes. Fixture updates only use empty, unprotected spaces; only event-owned nodes are removed. Loaded fixtures synchronize with the event clock; stale fixtures are cleaned on load. No permanent world alteration or external assets.
- Optional three-round knowledge challenges: seed selection (spring), picnic recipes (summer), harvest judging (autumn) and winter fishing. Questions use existing game rules. Progress is saved per player for the current festival day, with one answer per round and a single prize claim of 0/25/50/100 G for 0/1/2/3 correct answers. Challenge access and claim require the actual festival hours and proximity to the noticeboard. Existing contributions remain independent. Tests cover annual reset, duplicate submissions, prize claims, route access, and real fixture placement/cleanup without overwriting occupied nodes. Client-side presentation remains unvalidated.

## 0.0.44 — exploration caches
- All three 0.0.43 workflows passed. Added six deterministic surface caches with weathered stone markers in the meadow, western woods, northern woods, lake shore, coast and highlands. Layout validates original terrain, tree/debris clearance and dry access before placing fixtures; no expanded map or underground rooms. Existing worlds only receive fixtures in empty, unprotected locations over matching original terrain.
- Open the exploration journal via regional map or /explore. Clues hide exact coordinates until discovery. Each registered cache has a once-per-player claim ledger, fixed supplies, 100–250 G and 20 foraging XP. All items must fit in a copied inventory plan before any reward is granted; full inventory records discovery without payment. Shared chest nodes remain for other players. Unit and engine tests cover deterministic placement, real inventory planning, duplicate prevention, safe migration and persisted claims after restarting a disposable world. Visual appearance and real client play remain manual checks.

## 0.0.45 — ancient ruin and walkable mountain grotto
- Confirmed all three 0.0.44 workflows passed. Added a broken stone enclosure in the fields and a physical mountain grotto with a three-node-wide descending passage, one-node steps, a 7x6 chamber, natural rock cover and two glowing crystal fixtures. Entry and return use the same passage, without teleportation or new monsters. Both landmarks use original geometry and textures.
- Two additional once-per-player treasure caches (180 G + ancient coin and stone; 280 G + amethyst and coal), bringing the journal to eight entries in two pages. Cache discoveries also update the existing museum catalog for eligible loot. All six previous cache positions, migration and personal claims remain unchanged.
- Landmark geometry is generated only in newly generated mapblocks; it is deliberately not carved into existing explored terrain. New worlds are recommended for complete ruin/grotto geometry. Mixed old/new mapblocks may produce incomplete landmarks; no destructive migration is attempted. Tests check terrain clearance, one-step walking route, actual cave floor/headroom, chamber cover, loot, museum discovery and persisted claims. Client movement and appearance still need manual validation.

## 0.0.46 — reload persisted farm blocks before checking saves
- 0.0.45 Lua checks and Windows package passed, and the first Luanti run passed 790 assertions, including the ruin, grotto and farming cycle. Reopening passed the cache/grotto checks but failed the farm gold comparison. The longer headless run crosses the engine's unused-mapblock unload interval. Explicitly load the already generated blocks immediately before each persistent farm/cache/grotto check and lake raycast. Verify the raw saved farm ledger and its four fields before calling the economy accessor, which can initialize a new account when metadata is absent. No gameplay save format or reward behavior changed. This is a targeted smoke harness correction; a successful repeat run is required to confirm the diagnosis.

## 0.0.47 — wildlife habitats and observation journal
- Three original articulated wildlife meshes (rabbit, deer and fox), seven bones and 60 frames each; regenerate via node tools/generate_wildlife.mjs. Animals have separate walk/run speed and alert distances; crouching reduces detection. Idle, walk and flee animations follow actual motion intent. No hunting, predation, damage to crops or new economy. Punching only startles wildlife.
- Deterministic habitats in fields and forests, away from landmarks. Spawn only in loaded, clear natural terrain 14–34 nodes from players, maximum 12 active animals. Despawn outside nearby areas; time/weather limits new spawns. Animals roam within nine nodes of home, avoid blocked/unknown cells, farms and towns, and flee from nearby players. No terrain changes or persistent animal populations.
- The wildlife journal (/wildlife or exploration journal button) records first sighting date and habitat when the player crouches, faces an animal within 12 nodes and has line of sight. No XP/gold incentive. Pure tests cover habitat generation, schedules, alert behavior, asset headers and unique sightings. Engine probes cover entity activation, assigned animation, duplicate prevention and journal persistence. Client movement and animation playback remain manual validation items.

## 0.0.48 — seasonal ground cover and wildlife navigation
- Six original crossed-plane vegetation designs, 24 seasonal variants: meadow grass, wildflowers, ferns, shrubs, reeds and dune grass. Deterministic placements in natural regions only, excluding all original debris, renewable forage cells, trees and exploration landmarks. New mapblocks only; no retroactive filling of cleared terrain. Decoration is passable, can be cleared with a scythe or replaced by building, and has no loot. Seasonal changes preserve the kind and metadata.
- Wildlife traverses decorative vegetation while avoiding solid obstacles, unknown cells and protected ground. Added alert hysteresis to reduce state flicker and a bounded four-step local escape search when no direct retreat is possible. No hunting or population simulation introduced.
- 0.0.47 Lua and Windows workflows passed, but the engine run failed a noon lamp assertion. The extended headless probes can outlive loaded mapblocks; explicitly reload fixtures and verify the existing nodes before testing lighting and migrations. This is a targeted test correction, not proof of a lighting gameplay regression or confirmed resolution until CI completes. New unit/engine checks verify deterministic cover, season changes, obstacle avoidance and traversal. Client appearance and movement remain unvalidated.

## 0.0.49 — modular farm construction
- All three 0.0.48 workflows passed (945 engine assertions on creation and 902 on reopening). Ten craftable pieces: timber and stone walls, floor blocks, posts, lattice windows, roof panels, stairs, hinged gates, outdoor lanterns and boardwalks. Open /build or the Building tab in Crafting to filter construction and furniture recipes. Recipes preserve existing skill/material requirements and add no new currency or resources.
- Place pieces on empty natural farm ground or adjacent to an owned supporting piece at heights 9–18. Preserve farmhouse access, roads, reserved carpenter plots, greenhouse, shipping/spawn and existing pasture areas. Placement requires proximity, exact adjacency, ownership and unprotected empty space; no replacement of crops, machines or other structures. Pieces are recoverable by their owner. Gates toggle open/closed while preserving orientation and ownership. Furniture other than beds may be placed on owned custom floor blocks; farmhouse sleep rules are unchanged.
- This is free-form grid construction, not a physics/structural-integrity simulation. Removing supports can leave floating pieces. Custom buildings do not count as purchased coops, barns, stables or house upgrades. No automatic changes to existing worlds. Tests cover recipe filtering, reserved footprints, actual placement/ownership, gate toggles and reopening persisted structures. Client placement ergonomics and visual geometry remain manual validation items.

## 0.0.50 — construction placement preview and rotation
- All three 0.0.49 workflows passed: 1008 new-world and 946 reopening engine assertions. Holding a modular piece shows a private green/red target-cell outline, waypoint, item count, angle and validation reason. The nonpersistent outline is noncolliding and only visible to its owner; older servers without ObjectRef observers retain HUD feedback. This is a grid-cell preview, not a rendered copy of the piece. It neither edits terrain nor consumes inventory.
- Sneak + Aux1 (normally Shift + E) or /rotate advances the locked angle by 90 degrees. /rotate 0, 90, 180, 270 or auto selects the saved preference. /buildpreview on/off controls preview visibility. Shared read-only validation checks reach, empty target, protected/reserved cells, support ownership and entities again at placement. Preview entities do not block placement. Native predicted placement/dig is disabled for modular pieces. No changes to existing costs or placements.
- The server character-eye ray approximates client targeting, especially in third person. Unit and engine checks cover rotation, stale targets, read-only validation, persisted orientation and preview registration. Actual client rendering, input and observer visibility still need validation.
