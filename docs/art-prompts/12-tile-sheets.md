# Tile sheet prompts (one per area)

Written 2026-12-05. Each area's overworld uses its own tile sheet (`assets/tiles/<theme>.png`), so walking around
feels like the same place as its battle background. A script draws them now (`tools/tiles/build_tilesets.py`);
these prompts are for painted replacements. Every sheet uses the same 8x8 slot layout, so a new sheet changes
only the look: no map, collision or encounter changes.

## How to use

1. Paste the **STYLE block** first, then ONE sheet prompt under it, in the same message. Attach the area's battle
   background (`art_src/battle_bg/<map_id>.png`) so the colors and materials match.
2. Save the approved image as `art_src/tiles/<theme>.png` (the theme is in each heading, e.g. `cable_run.png`).
3. Import: `python tools/art_import/import_tile_sheet.py art_src/tiles/<theme>.png`, then
   `godot --headless --import`. It reads each square, snaps it to 32x32 clean pixels and writes
   `assets/tiles/<theme>.png`. EMPTY or failed squares keep the script-drawn tile. (2026-12-05: the generator
   paints finer than the 16x16 the style block asks for, so tiles are kept at 32x32 and drawn into the game's
   16-pixel grid at half scale. Indoor wall TOPS stay script-drawn: the generator paints them like wall fronts.)
4. If a tile has visible seams in game, ask for "the same tile, but seamless: its left edge must continue into its
   right edge and its top into its bottom", and re-import.
5. Ground that still shows a grid (2026-12-05: Port City and DevOps Heights): paint a small fix sheet of just those
   tiles, one row, and save it as `art_src/tiles/<theme>_seamless.png`. List its squares under `"seamless"` in
   `tools/tiles/sheet_slots.json`. The build applies it after the main sheet, gives each kind of tile (grass,
   water) one shared palette, evens out the outer pixel so copies join cleanly, and moves props, signs and flowers
   from the old painted grass onto the new one.

Image generators find exact grids hard. If the squares drift, ask: "Same sheet, but each tile exactly in its
144x144 square at the listed positions, 16px magenta gaps." A slightly off grid still imports, since the
importer finds each tile by its magenta gaps.

## Slot names

- **Seamless** tiles (ground, floor, path, wild zone, wall tops, roofs, water) repeat across big areas.
- **WILD ZONE** is this game's tall grass: where wild Forgelings appear.
- **BORDER TOP / BORDER FRONT** (and WALL TOP / WALL FRONT indoors): the top shows behind the front row, the front
  only on the row that meets the ground below.
- **PROP** squares are solid objects; **DECOR** squares are walkable details on the ground.

## The style block (paste first, every time)

```
=== HEXFORGED TILE SHEET STYLE — follow every rule exactly ===

WHAT TO MAKE: ONE overworld tile sheet for an original retro handheld creature-collecting RPG with an IT theme (early-2000s 32-bit handheld look). A grid of separate square map tiles, seen from the classic TOP-DOWN overworld camera (straight down, with a slight front view for tall things like walls, racks, signs and props). 100% original; no resemblance to any existing game's tiles.

CANVAS
- One 1024x1024 square image filled with flat magenta #FF00FF.
- An invisible grid of 6 columns of squares, as many rows as the sheet prompt lists (at most 5), starting at the top-left. Each square is 144x144 pixels: ONE tile of exactly 16x16 art pixels, every art pixel a crisp 9x9 block.
- Square positions: columns start at x = 40, 200, 360, 520, 680, 840 and rows at y = 40, 200, 360, 520, 680 (144 square + 16 magenta gap).
- 16 pixels of plain magenta between all squares. Squares marked EMPTY, and everything below the last row, stay plain magenta.
- No magenta or pink inside any tile.

TILES
- Every tile fills its WHOLE square edge to edge (no magenta inside a tile, no border around a tile). Props and small objects are drawn ON TOP of this area's ground or floor, so their square is still full.
- Ground, floor, path, wall-top, roof, water and wild-zone tiles must TILE SEAMLESSLY: the left edge continues into the right edge, the top into the bottom. No outline around these tiles.
- Variants of a tile use the exact same base colors and pattern as the plain one, with only small changes, so they can mix together without showing seams.
- Small objects (props, signs) are centered, about 10-14 art pixels wide, with a 1-pixel dark outline; they sit on the ground and keep 1-2 pixels of ground around them.

PIXEL ART RULES
- True pixel art at 16x16. Hard edges only: NO anti-aliasing, blur, gradients, glow halos or photographic texture.
- Use the KEY PALETTE for every tile; you may add a few in-between shades. Up to 32 colors on the whole sheet.
- Light comes from the top-left. Flat color blocks with 2-3 shades. Keep ground tiles calm and low-contrast so characters stand out on them.
- NO characters, creatures, text, numbers, logos or readable words anywhere.

FINAL CHECK: 1024x1024 magenta, 6 columns of 144x144 squares at the positions above, each a 16x16 tile of crisp 9x9 blocks, in the listed order; seamless ground; EMPTY squares left magenta; no text or characters.

=== END TILE SHEET STYLE — the sheet prompt follows ===
```


## 1. Onboarding Town and Patch Town (outdoor towns): `town`

Used by: Onboarding Town (`onboarding_town`), Patch Town (`patch_town`).

```
TILE SHEET — ONBOARDING TOWN AND PATCH TOWN (OUTDOOR TOWNS)

MOOD: Bright small-town morning, friendly, a little nerdy. Outdoors, but the town runs on IT: cable runs, junction boxes, network cabinets beside the houses.
KEY PALETTE: #6CB848 grass, #4C8C34 grass shade, #94D468 grass light, #C8A878 dirt path, #9C8058 path shade, #3C8C3C leaf, #24602C leaf dark, #7A5434 trunk, #E8D2AD house wall cream, #B49674 wall shade, #C85048 red roof, #4878C8 blue roof, #5890E0 water, #8C96A0 metal grey, #3870C0 cable blue, #E08030 cable orange.

SQUARES: 30 tiles in 5 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. GRASS, plain: short green grass with a few darker blades. Seamless.
  2. DIRT PATH, plain: packed tan dirt with tiny pebbles. Seamless.
  3. WILD ZONE: a tangle of blue, orange and dark-grey cables lying across the grass, so dense the grass barely shows. Seamless.
  4. POND WATER: calm blue water with light ripples.
  5. TREETOPS: packed round tree canopies seen from above, filling the square edge to edge (a forest). Seamless in all directions.
  6. WOODEN FENCE: a two-rail wooden fence across the middle, grass above and below.
ROW 2:
  1. FLOWERS: grass with a small cluster of red, yellow and white flowers.
  2. RED ROOF: red shingle rows seen from above.
  3. BLUE ROOF: blue shingle rows seen from above.
  4. HOUSE WALL: cream siding.
  5. HOUSE WINDOW: cream siding with a four-pane window.
  6. HOUSE DOOR: cream siding with a brown wooden door.
ROW 3:
  1. GRASS LEDGE: grass with a low earthen drop-off across the lower third.
  2. SIGNPOST: a small wooden sign board on a post, on grass. No readable text (dots for letters).
  3. GRASS, variant 2: a few more dark blades. Seamless.
  4. GRASS, variant 3: small tufts. Seamless.
  5. GRASS, variant 4: one tiny red flower. Seamless.
  6. PATH, variant 2: same walkway, a little wear. Seamless.
ROW 4:
  1. PATH, variant 3: same walkway, a small crack or seam. Seamless.
  2. WILD ZONE, variant 2: same, cables in a different arrangement. Seamless.
  3. TREETOPS, variant 2: same canopies, slightly different leaf clusters.
  4. POND WATER, variant 2.
  5. FLOWERS, variant 2: grass with a few yellow and white flowers.
  6. TREE, front row: one round tree canopy with a short brown trunk at the bottom, grass behind it at the lower corners.
ROW 5:
  1. PROP: a grey outdoor network junction box on a short post, green LED, on grass.
  2. PROP: a wooden cable spool wound with blue cable, on grass.
  3. PROP: a small outdoor network cabinet (dark grey, rows of LEDs), on grass.
  4. PROP: two stacked cardboard boxes with tape, on grass.
  5. DECOR (walkable): a loose coil of blue cable lying on the grass.
  6. DECOR (walkable): a loose coil of orange cable lying on the grass.

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 2. Route 1: Cable Run (indoor service corridor): `cable_run`

Used by: Route 1: Cable Run (`route_1`).

```
TILE SHEET — ROUTE 1: CABLE RUN (INDOOR SERVICE CORRIDOR)

MOOD: Bright, friendly first route: a long office service corridor under fluorescent light, cables everywhere. Matches the Route 1 battle background.
KEY PALETTE: #AAA296 floor tile, #978975 tile grout, #C7B7A0 walkway, #D4C6B1 wall beige, #EBE8DF wall top, #596063 dark steel, #8C8C8C cable tray, #3A3A3E open subfloor, #3870C0 cable blue, #E0C040 cable yellow, #40A050 cable green, #C04040 cable red.

SQUARES: 22 tiles in 4 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR TILE, plain: big beige office floor tiles (one tile per square) with thin grout lines. Seamless.
  2. WALKWAY: lighter cream floor tiles down the middle of the corridor. Seamless.
  3. OPEN SUBFLOOR (wild zone): floor tiles pulled up, a dark channel packed with blue, yellow, green and red cables. Edge to edge, seamless so patches read as one pit.
  4. WALL TOP: the top of the corridor wall seen from above: beige with a steel cable tray running along it. Seamless in all directions.
  5. FLOOR DETAIL: floor tile with a small coil of yellow cable on it.
  6. FLOOR STEP: floor tile with a low step-down edge (dark steel nosing with yellow safety marks) across the lower third.
ROW 2:
  1. WALL-BOX: a small grey network junction box on a stand, green LED, on the floor tile.
  2. FLOOR TILE, variant 2: a couple of scuff marks. Seamless.
  3. FLOOR TILE, variant 3: one tile slightly darker (replaced). Seamless.
  4. FLOOR TILE, variant 4: two tiny screws on the floor. Seamless.
  5. WALKWAY, variant 2: a few scuffs.
  6. WALKWAY, variant 3: a faint center line.
ROW 3:
  1. OPEN SUBFLOOR, variant 2: cables arranged differently.
  2. WALL TOP, variant 2: same, cables in the tray a different color.
  3. FLOOR DETAIL: floor tile with a small coil of blue cable on it.
  4. WALL FRONT: beige wall face with a steel cable tray across the middle holding blue and orange cables, baseboard at the bottom.
  5. PROP: a cable spool wound with yellow cable on the floor.
  6. PROP: a grey network junction box on a stand, green LED, on the floor.
ROW 4:
  1. PROP: two stacked cardboard boxes on the floor.
  2. PROP: a short dark network rack with a couple of LEDs on the floor.
  3. DECOR (walkable): a coil of blue cable on the floor.
  4. DECOR (walkable): a small floor vent grille.
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 3. Route 2: Under Construction: `construction`

Used by: Route 2: Under Construction (`route_2`).

```
TILE SHEET — ROUTE 2: UNDER CONSTRUCTION

MOOD: Sunny construction site: a cable trench being dug across dirt, cones, barriers and spools. Matches the Route 2 battle background.
KEY PALETTE: #D19D5E dirt, #9D7246 dirt shade, #E0B878 dirt light, #AD8F4F packed path, #665236 path dark, #7A5434 trench, #4C9038 grass, #2C6024 leaf dark, #F07020 cone orange, #F8F8F8 white, #E04030 barrier red, #E0B030 cable yellow, #40A0E0 cable blue, #3A3A3A dark.

SQUARES: 22 tiles in 4 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. DIRT, plain: loose tan construction dirt with pebbles. Seamless.
  2. PACKED ROAD: darker packed dirt road. Seamless.
  3. CABLE TRENCH (wild zone): an open dug trench with blue and yellow cables lying in it, edge to edge. Seamless.
  4. TREETOPS: packed green tree canopies from above, edge to edge.
  5. ROAD BARRIER: a red-and-white striped construction barrier on two legs, on dirt.
  6. DIRT DETAIL: dirt with a few weeds.
ROW 2:
  1. SITE SIGN: a small orange construction sign on a post. No readable text.
  2. DIRT, variant 2: a few more pebbles.
  3. DIRT, variant 3: tire-track marks.
  4. DIRT, variant 4: a small stone.
  5. PATH, variant 2: same walkway, a little wear. Seamless.
  6. PATH, variant 3: same walkway, a small crack or seam. Seamless.
ROW 3:
  1. CABLE TRENCH, variant 2.
  2. TREETOPS, variant 2.
  3. DIRT DETAIL: dirt with a dropped wrench.
  4. TREE, front row: one round canopy with a trunk, dirt at its base.
  5. PROP: an orange traffic cone with white stripes.
  6. PROP: a wooden cable spool wound with yellow cable.
ROW 4:
  1. PROP: a red-and-white striped barrier.
  2. PROP: an orange barrel with white bands.
  3. DECOR (walkable): a coil of blue cable on dirt.
  4. DECOR (walkable): a dropped wrench and some bolts.
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 4. Wi-Fi Dead Zone: `dead_zone`

Used by: Wi-Fi Dead Zone (`wifi_dead_zone`).

```
TILE SHEET — WI-FI DEAD ZONE

MOOD: Grey, overcast, eerie no-signal scrubland: dead trees, broken access points on poles, nothing works. Matches the Wi-Fi Dead Zone battle background.
KEY PALETTE: #8A8C5C dry grass, #5A6657 grass shade, #A8A874 grass light, #8A7759 dirt, #5A4C3C dark dirt, #75865B olive, #3A4749 dark slate, #ABB9C5 overcast grey, #B8BCC0 device grey, #E04040 dead-red LED.

SQUARES: 21 tiles in 4 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. DRY SCRUB, plain: dull olive grass, patchy. Seamless.
  2. MUDDY TRAIL: brown dirt trail. Seamless.
  3. DEAD CABLES (wild zone): old grey and faded blue cables snaking through the dry scrub, edge to edge.
  4. DEAD THICKET: bare grey-brown branches tangled together, seen from above, edge to edge. Seamless.
  5. SCRUB DETAIL: a few pale dry weeds.
  6. SIGN: a faded wooden warning sign. No readable text.
ROW 2:
  1. DRY SCRUB, variant 2.
  2. DRY SCRUB, variant 3: tufts.
  3. DRY SCRUB, variant 4: bare patch.
  4. PATH, variant 2: same walkway, a little wear. Seamless.
  5. PATH, variant 3: same walkway, a small crack or seam. Seamless.
  6. DEAD CABLES, variant 2.
ROW 3:
  1. DEAD THICKET, variant 2.
  2. SCRUB DETAIL: a small grey rock.
  3. DEAD TREE, front row: a bare leafless tree trunk with a few branches, scrub at its base.
  4. PROP: a broken Wi-Fi access point on a wooden pole, antennas bent, red LED.
  5. PROP: a dead access point on a pole, no light.
  6. PROP: a rusty junction box with a red LED.
ROW 4:
  1. PROP: a weathered wooden crate.
  2. DECOR (walkable): a coil of old grey cable.
  3. DECOR (walkable): a small grey puddle.
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 5. Port City (harbor docks): `harbor`

Used by: Port City (`port_city`).

```
TILE SHEET — PORT CITY (HARBOR DOCKS)

MOOD: Harbor town at sunset: wooden docks, deep blue water, shipping containers and crates. Matches the Port City battle background.
KEY PALETTE: #6C9C48 grass, #4C7834 grass shade, #A36F4E dock plank, #543635 plank dark, #B9845A plank light, #1D3D82 deep water, #555E99 water light, #C84C40 container red, #2C78B0 container blue, #2C4D92 roof blue, #E0D0A0 rope, #191725 line dark.

SQUARES: 29 tiles in 5 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. GRASS, plain: harbor-town grass. Seamless.
  2. DOCK PLANKS, plain: horizontal weathered wooden boards with nail dots. Seamless.
  3. WILD ZONE: tangled blue and orange cables and rope over grass, edge to edge.
  4. HARBOR WATER: deep navy-blue water with light ripple lines.
  5. TREETOPS: packed dark green canopies.
  6. DOCK RAILING: a rope-and-post railing.
ROW 2:
  1. GRASS DETAIL: a few small flowers.
  2. RED ROOF: warehouse roof, red corrugated metal.
  3. BLUE ROOF: navy corrugated metal roof.
  4. WAREHOUSE WALL: cream wall.
  5. WAREHOUSE WINDOW.
  6. WAREHOUSE DOOR.
ROW 3:
  1. DOCK SIGN: a wooden board on a post. No readable text.
  2. GRASS, variant 2.
  3. GRASS, variant 3.
  4. GRASS, variant 4.
  5. DOCK PLANKS, variant 2.
  6. DOCK PLANKS, variant 3: one darker patched board.
ROW 4:
  1. WILD ZONE, variant 2.
  2. TREETOPS, variant 2.
  3. HARBOR WATER, variant 2.
  4. GRASS DETAIL: a coil of rope.
  5. TREE, front row: canopy with trunk.
  6. PROP: a wooden shipping crate.
ROW 5:
  1. PROP: a red shipping container end.
  2. PROP: a blue shipping container end.
  3. PROP: a blue barrel with a cream band.
  4. DECOR (walkable): a coiled rope.
  5. DECOR (walkable): a small puddle.
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 6. DevOps Heights (terraced hills): `terraces`

Used by: DevOps Heights (`devops_heights`).

```
TILE SHEET — DEVOPS HEIGHTS (TERRACED HILLS)

MOOD: Bright, high-up terraced hillside: green terraces, yellow pipes, concrete walks and server cabinets. Matches the DevOps Heights battle background.
KEY PALETTE: #5CA83C grass, #38782C grass shade, #84C858 grass light, #9CA2AA concrete, #5A6F89 concrete dark, #B8C0C8 concrete light, #F0B020 pipe yellow, #B07810 pipe shade, #4B606E steel, #141D25 line dark, #40E060 LED green.

SQUARES: 27 tiles in 5 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. TERRACE GRASS, plain. Seamless.
  2. CONCRETE WALK: light grey concrete slabs. Seamless.
  3. WILD ZONE: cables and small yellow pipes tangled over grass, edge to edge.
  4. TREETOPS: bright green canopies from above.
  5. PIPE RUN: two horizontal yellow pipes with a joint, grass above and below.
  6. GRASS DETAIL: small flowers.
ROW 2:
  1. ROOF A: red metal roof.
  2. ROOF B: blue metal roof.
  3. BUILDING WALL: light grey panels.
  4. BUILDING WINDOW.
  5. BUILDING DOOR: steel door.
  6. SIGN: a small dashboard sign on legs showing green bars. No text.
ROW 3:
  1. TERRACE GRASS, variant 2.
  2. TERRACE GRASS, variant 3.
  3. TERRACE GRASS, variant 4.
  4. CONCRETE WALK, variant 2: a crack.
  5. CONCRETE WALK, variant 3: a yellow painted stripe.
  6. WILD ZONE, variant 2.
ROW 4:
  1. TREETOPS, variant 2.
  2. GRASS DETAIL: a small vent in the grass.
  3. TREE, front row: canopy with trunk.
  4. PROP: a yellow pipe elbow with a red valve wheel.
  5. PROP: a grey junction box with a green LED.
  6. PROP: an outdoor server cabinet with LEDs.
ROW 5:
  1. PROP: a yellow barrel.
  2. DECOR (walkable): a floor vent.
  3. DECOR (walkable): a coil of yellow hose.
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 7. Root Valley Power Plant (turbine hall): `turbine_hall`

Used by: Root Valley Power Plant (`power_plant`).

```
TILE SHEET — ROOT VALLEY POWER PLANT (TURBINE HALL)

MOOD: Big, loud industrial turbine hall: steel deck plates, hazard stripes, turbines and control cabinets. Matches the Power Plant battle background.
KEY PALETTE: #5A5E60 deck steel, #323945 deck dark, #6A7886 deck light, #A0886A walkway tan, #8E775F walkway shade, #394651 cabinet, #22252A near-black, #F0C020 hazard yellow, #E04040 warning red, #40C0F0 coolant blue, #40E060 LED green.

SQUARES: 27 tiles in 5 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. DECK PLATE, plain: steel floor plate with four bolts. Seamless.
  2. WALKWAY: tan anti-slip walkway plates. Seamless.
  3. CABLE PIT (wild zone): an open floor channel packed with red, blue and yellow power cables, edge to edge.
  4. MACHINE WALL: a wall of control cabinets seen from the front-top, small LEDs. Seamless in all directions.
  5. HAZARD RAIL: a yellow-and-black striped low rail across the middle.
  6. DECK DETAIL: a floor vent grille.
ROW 2:
  1. TURBINE HOUSING A: the top of a big machine housing, steel panels with a red warning stripe. Seamless in all directions.
  2. TURBINE HOUSING B: same, with a coolant-blue stripe.
  3. MACHINE FRONT: control-cabinet front with a yellow light strip.
  4. MACHINE FRONT with a small green readout screen.
  5. MAINTENANCE HATCH: a steel door with a hazard-striped top.
  6. SIGN: a yellow electrical box with a red light.
ROW 3:
  1. DECK PLATE, variant 2: a scuff.
  2. DECK PLATE, variant 3: no bolts.
  3. DECK PLATE, variant 4: a small oil spot.
  4. WALKWAY, variant 2: bolts.
  5. WALKWAY, variant 3.
  6. CABLE PIT, variant 2.
ROW 4:
  1. MACHINE WALL, variant 2: different LED colors.
  2. DECK DETAIL: a floor access hatch.
  3. MACHINE WALL, front row: same cabinets with their base on the deck.
  4. PROP: a small turbine seen from above (round, steel, yellow hub).
  5. PROP: a grey junction box with a green LED.
  6. PROP: a yellow barrel with a black band.
ROW 5:
  1. PROP: a breaker panel with a red light.
  2. DECOR (walkable): a floor grate.
  3. DECOR (walkable): a coil of red power cable.
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 8. SecOps Fortress (security checkpoint): `security`

Used by: SecOps Fortress (`secops_fortress`).

```
TILE SHEET — SECOPS FORTRESS (SECURITY CHECKPOINT)

MOOD: Bright, clean, high-security checkpoint: glossy floor, chain-link cages, steel bulkheads, turnstiles. Matches the SecOps Fortress battle background.
KEY PALETTE: #9CB3C8 glossy floor, #6D8EA6 floor seam, #DDE5E8 white walkway, #2F4F66 bulkhead, #20364A bulkhead dark, #131E28 line dark, #B8C4CC chain mesh, #F0C020 safety yellow, #E04040 alarm red, #40E060 LED green, #40C0F0 cyan.

SQUARES: 26 tiles in 5 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. GLOSSY FLOOR, plain: pale blue polished floor tile with a small shine streak. Seamless.
  2. WHITE WALKWAY: bright white checkpoint tiles. Seamless.
  3. CABLE CHANNEL (wild zone): an open floor channel with cyan, red and green cables, edge to edge.
  4. CHAIN-LINK CAGE: chain-link fence panel with steel frame, seen from the front-top. Seamless in all directions.
  5. SAFETY RAIL: a yellow guard rail on two posts.
  6. FLOOR DETAIL: a red painted line.
ROW 2:
  1. BULKHEAD TOP: dark navy steel plating from above. Seamless.
  2. BULKHEAD FRONT: steel wall panels.
  3. BULKHEAD with a small dark screen showing green dots.
  4. SECURITY DOOR: sliding steel door with a green light.
  5. SECURITY SIGN: a dark panel with a yellow padlock shape. No text.
  6. GLOSSY FLOOR, variant 2.
ROW 3:
  1. GLOSSY FLOOR, variant 3.
  2. GLOSSY FLOOR, variant 4.
  3. WHITE WALKWAY, variant 2.
  4. WHITE WALKWAY, variant 3: yellow edge line.
  5. CABLE CHANNEL, variant 2.
  6. CHAIN-LINK CAGE, variant 2.
ROW 4:
  1. FLOOR DETAIL: a floor vent.
  2. CHAIN-LINK CAGE, front row: same with its base rail on the floor.
  3. PROP: a security turnstile post with a green light.
  4. PROP: a dark server rack.
  5. PROP: a white junction box with a red light.
  6. PROP: a yellow safety barrier.
ROW 5:
  1. DECOR (walkable): a floor vent.
  2. DECOR (walkable): a red line on the floor.
  3. EMPTY
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 9. Cloud Summit (platform in the clouds): `cloud`

Used by: Cloud Summit (`cloud_summit`).

```
TILE SHEET — CLOUD SUMMIT (PLATFORM IN THE CLOUDS)

MOOD: Airy, bright platform high above the clouds: pale steel plating, glowing cyan walkway edges, server pods. Matches the Cloud Summit battle background.
KEY PALETTE: #AAB8C8 plating, #5A708C plating dark, #DDE8EE plating light, #F4F8FA white, #4CB2F1 sky blue, #2D9FEC sky deep, #A6D7EC cloud shade, #20EAF8 glow cyan, #4A5C73 steel, #40E060 LED green.

SQUARES: 20 tiles in 4 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. PLATFORM PLATE, plain: pale steel plate with corner bolts. Seamless.
  2. GLOW WALKWAY: white plates with a thin cyan glow line at the bottom edge. Seamless.
  3. CABLE PIT (wild zone): open plating with cyan and blue cables, edge to edge.
  4. CLOUD BANK: puffy white clouds over blue sky, filling the square. Seamless in all directions.
  5. PLATFORM STEP: plate with a cyan-lit step-down edge.
  6. SIGN: a small white server pod with LEDs.
ROW 2:
  1. PLATFORM PLATE, variant 2.
  2. PLATFORM PLATE, variant 3.
  3. PLATFORM PLATE, variant 4.
  4. GLOW WALKWAY, variant 2.
  5. GLOW WALKWAY, variant 3.
  6. CABLE PIT, variant 2.
ROW 3:
  1. CLOUD BANK, variant 2.
  2. CLOUD BANK, front row: clouds whose bottom edge is shaded, sky below.
  3. PROP: a white server pod with green LEDs.
  4. PROP: a white junction box with a cyan light.
  5. PROP: a white cabinet with a green screen.
  6. PROP: a pale barrel with a cyan band.
ROW 4:
  1. DECOR (walkable): a floor vent.
  2. DECOR (walkable): a small cyan floor light.
  3. EMPTY
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 10. Houses and Help Desks (warm office): `office`

Used by: Help Desk (`help_desk`), DevOps Heights Help Desk (`help_desk_devops`), Patch Town Help Desk (`help_desk_patch`), Power Plant Help Desk (`help_desk_power`), SecOps Help Desk (`help_desk_secops`), Kevin's House (`kevin_house`), Your House (`player_house`).

```
TILE SHEET — HOUSES AND HELP DESKS (WARM OFFICE)

MOOD: Warm, cozy small-town office: wooden floor, cream walls. Matches the Onboarding Town battle background.
KEY PALETTE: #9E6C46 wood floor, #6D4A36 wood dark, #C07D42 wood light, #E8D2AD wall cream, #B49674 wall shade, #8F5E3B trim brown, #3A4150 rack, #40E060 LED green, #B84848 rug red, #F0D060 rug gold.

SQUARES: 21 tiles in 4 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. SERVICE COUNTER: a long front desk seen from the front-top. Tiles left and right (the counter is several squares long).
  3. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  4. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  5. RUG: a patterned rug, tiles seamlessly (rugs are 2-3 squares).
  6. TABLE / DESK: a small table seen from above on the floor, with one small object on it.
ROW 2:
  1. BED: a single bed seen from above, pillow at the top.
  2. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  3. POTTED PLANT: a leafy office plant in a pot, on the floor.
  4. SHELF: a shelf of binders and manuals seen from the front, fills the square.
  5. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  6. FLOOR, variant 3: same floor, a different small detail. Seamless.
ROW 3:
  1. WALL TOP, variant 2: same, slightly different details. Seamless.
  2. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
  3. PROP: a wooden crate.
  4. PROP: a cable spool wound with yellow cable.
  5. PROP: a grey junction box with a green LED.
  6. PROP: stacked cardboard boxes.
ROW 4:
  1. DECOR (walkable): a coil of blue cable on the floor.
  2. DECOR (walkable): a dropped screwdriver.
  3. TERMINAL: the Swag Store kiosk, a small standing computer seen from the front-top, screen lit. (Hand-painted 2026-12-06 by tools/tiles/paint_kiosk.py; a new sheet can replace it.)
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 11. Desktop Support Dept. (department_1): `desk_support`

Used by: Desktop Support Dept. (`department_1`).

```
TILE SHEET — DESKTOP SUPPORT DEPT. (DEPARTMENT_1)

MOOD: Bright office floor: grey tiles, cubicles, maroon accents, carts of laptops. Matches its battle background.
KEY PALETTE: #B5B9C3 floor tile, #9DA1AD grout, #D7D8DE wall, #A0283C maroon, #788595 steel, #515B68 dark steel, #E0A020 cart yellow, #40C0F0 screen.

SQUARES: 18 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  3. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  4. RUG: maroon rug with a cream border.
  5. TABLE / DESK: a small table seen from above on the floor, with one small object on it.
  6. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
ROW 2:
  1. POTTED PLANT: a leafy office plant in a pot, on the floor.
  2. SHELF: a shelf of binders and manuals seen from the front, fills the square.
  3. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  4. FLOOR, variant 3: same floor, a different small detail. Seamless.
  5. WALL TOP, variant 2: same, slightly different details. Seamless.
  6. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
ROW 3:
  1. PROP: a yellow repair cart with a laptop.
  2. PROP: stacked cardboard boxes of spare parts.
  3. PROP: a desk with a monitor.
  4. PROP: a grey filing cabinet.
  5. DECOR (walkable): a coil of blue cable.
  6. DECOR (walkable): a dropped screwdriver.

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 12. Networking Department (department_2): `networking`

Used by: Networking Department (`department_2`).

```
TILE SHEET — NETWORKING DEPARTMENT (DEPARTMENT_2)

MOOD: Dark data hall: navy raised floor, glowing cyan cable lanes. Matches its battle background.
KEY PALETTE: #203553 raised floor, #111B29 line dark, #274B6D floor light, #199FEF lane blue, #51F3F7 glow cyan, #506D90 steel, #F0C020 junction yellow.

SQUARES: 19 tiles in 4 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  3. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  4. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  5. POTTED PLANT: a leafy office plant in a pot, on the floor.
  6. PACKET LANE UP: a glowing conveyor floor with two chevrons pointing UP. Tiles seamlessly up and down.
ROW 2:
  1. PACKET LANE DOWN: same, chevrons pointing DOWN.
  2. PACKET LANE LEFT: same, chevrons pointing LEFT. Tiles left and right.
  3. PACKET LANE RIGHT: same, chevrons pointing RIGHT.
  4. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  5. FLOOR, variant 3: same floor, a different small detail. Seamless.
  6. WALL TOP, variant 2: same, slightly different details. Seamless.
ROW 3:
  1. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
  2. PROP: a dark network rack with cyan LEDs.
  3. PROP: a steel cable-tray pillar with blue cable bands.
  4. PROP: a junction box with a cyan light.
  5. PROP: a coiled blue fiber cable on a stand.
  6. DECOR (walkable): a yellow floor junction marker on a cyan line.
ROW 4:
  1. DECOR (walkable): a thin cyan floor light line.
  2. EMPTY
  3. EMPTY
  4. EMPTY
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 13. DevOps Department (department_3): `devops_dept`

Used by: DevOps Department (`department_3`).

```
TILE SHEET — DEVOPS DEPARTMENT (DEPARTMENT_3)

MOOD: Ops room: blue-grey floor, dashboards, the big red deploy button. Matches its battle background.
KEY PALETTE: #4D5771 floor, #27324E dark, #626D8B light, #131826 line dark, #EDE9E1 whiteboard, #40E060 green, #E04040 red, #F0C020 yellow, #31E1EE cyan.

SQUARES: 18 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  3. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  4. RUG: dark blue rug.
  5. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  6. POTTED PLANT: a leafy office plant in a pot, on the floor.
ROW 2:
  1. SHELF: a shelf of binders and manuals seen from the front, fills the square.
  2. TERMINAL: a desk with a computer monitor seen from the front-top, screen lit.
  3. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  4. FLOOR, variant 3: same floor, a different small detail. Seamless.
  5. WALL TOP, variant 2: same, slightly different details. Seamless.
  6. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
ROW 3:
  1. PROP: the big red DEPLOY button on a hazard-striped pedestal (no text).
  2. PROP: a whiteboard with a blue flowchart (boxes and arrows, no text).
  3. PROP: a desk with a monitor showing green.
  4. PROP: a dark rack with green, red and yellow LEDs.
  5. DECOR (walkable): a coil of cyan cable.
  6. DECOR (walkable): a coffee mug on the floor.

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 14. Facilities Department (department_4): `facilities`

Used by: Facilities Department (`department_4`).

```
TILE SHEET — FACILITIES DEPARTMENT (DEPARTMENT_4)

MOOD: Workshop: olive tile floor, yellow safety lines, ducts, tool walls. Matches its battle background.
KEY PALETTE: #8C7656 floor, #5A5133 grout, #9F8B5B floor light, #FAD21B safety yellow, #5C635E wall, #748998 steel, #1D2226 dark, #E04040 toolbox red.

SQUARES: 17 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  3. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  4. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  5. POTTED PLANT: a leafy office plant in a pot, on the floor.
  6. TERMINAL: a desk with a computer monitor seen from the front-top, screen lit.
ROW 2:
  1. BREAKER PANEL: a grey electrical panel with rows of switches, fills most of the square.
  2. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  3. FLOOR, variant 3: same floor, a different small detail. Seamless.
  4. WALL TOP, variant 2: same, slightly different details. Seamless.
  5. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
  6. PROP: a big wall fan unit in a grey housing.
ROW 3:
  1. PROP: a red rolling toolbox.
  2. PROP: a yellow barrel with a black band.
  3. PROP: stacked cardboard boxes.
  4. DECOR (walkable): a coil of orange extension cord.
  5. DECOR (walkable): a floor drain grate.
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 15. SecOps Department (department_5): `secops_dept`

Used by: SecOps Department (`department_5`).

```
TILE SHEET — SECOPS DEPARTMENT (DEPARTMENT_5)

MOOD: Security operations center: dark navy floor, cyan trim, wall of screens. Matches its battle background.
KEY PALETTE: #1B3554 floor, #111A25 dark, #24496A light, #135B90 blue, #1BDFF4 cyan, #E04040 alarm red, #40E060 green.

SQUARES: 16 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  3. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  4. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  5. POTTED PLANT: a leafy office plant in a pot, on the floor.
  6. TERMINAL: a desk with a computer monitor seen from the front-top, screen lit.
ROW 2:
  1. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  2. FLOOR, variant 3: same floor, a different small detail. Seamless.
  3. WALL TOP, variant 2: same, slightly different details. Seamless.
  4. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
  5. PROP: an analyst desk with a cyan monitor.
  6. PROP: a wall screen with a green graph (no text).
ROW 3:
  1. PROP: a dark rack with cyan and red LEDs.
  2. PROP: a red alarm beacon on a post.
  3. DECOR (walkable): a cyan floor light strip.
  4. DECOR (walkable): a coiled blue cable.
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 16. The Basement: `basement`

Used by: The Basement (`the_basement`).

```
TILE SHEET — THE BASEMENT

MOOD: Old dusty basement: cracked concrete, tape drives, boxes, bare bulbs. Matches its battle background.
KEY PALETTE: #8E7651 concrete, #5C4C31 crack dark, #A78B5D concrete light, #5B5D57 wall, #39454B wall dark, #212221 near-black, #B4863A cardboard, #F0C040 bulb.

SQUARES: 18 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. WILD ZONE: where wild Forgelings hide (the "tall grass" of this game): a dense tangle of colorful cables over the ground, edge to edge. Seamless.
  2. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  3. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  4. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  5. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  6. POTTED PLANT: a leafy office plant in a pot, on the floor.
ROW 2:
  1. SHELF: a shelf of binders and manuals seen from the front, fills the square.
  2. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  3. FLOOR, variant 3: same floor, a different small detail. Seamless.
  4. WILD ZONE, variant 2: same, cables in a different arrangement. Seamless.
  5. WALL TOP, variant 2: same, slightly different details. Seamless.
  6. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
ROW 3:
  1. PROP: an old reel-to-reel tape drive cabinet.
  2. PROP: stacked cardboard boxes.
  3. PROP: an old server rack.
  4. PROP: a wooden crate.
  5. DECOR (walkable): a floor drain.
  6. DECOR (walkable): a coil of old grey cable.

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 17. The Hexforge: `hexforge`

Used by: The Hexforge (`the_hexforge`).

```
TILE SHEET — THE HEXFORGE

MOOD: Ancient forge machine room: hexagon floor glowing orange, brass machinery, cyan and purple data lines. Matches its battle background.
KEY PALETTE: #553529 hex floor, #993B19 hex line, #E96D22 forge orange, #F0A040 glow, #6E4830 brass dark, #A06122 brass, #221717 near-black, #31E1EE cyan, #9040C0 purple.

SQUARES: 16 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  2. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  3. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  4. FORGE PLATE: an orange-rimmed hex metal plate set into the floor.
  5. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  6. TERMINAL: a desk with a computer monitor seen from the front-top, screen lit.
ROW 2:
  1. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
  2. FLOOR, variant 3: same floor, a different small detail. Seamless.
  3. WALL TOP, variant 2: same, slightly different details. Seamless.
  4. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
  5. PROP: a brass forge machine with cyan lights.
  6. PROP: a round brass forge gear seen from above, orange glowing center.
ROW 3:
  1. PROP: two brass pipes with an orange joint.
  2. PROP: a brass barrel with an orange band.
  3. DECOR (walkable): a small glowing orange floor rune (a plain hexagon, no symbols).
  4. DECOR (walkable): a coil of purple data cable.
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```

## 18. Abandoned Data Center: `dead_dc`

Used by: Abandoned Data Center (`abandoned_data_center`).

```
TILE SHEET — ABANDONED DATA CENTER

MOOD: Dark, dead, dusty data center: grey-blue raised floor, dead racks, debris. Matches its battle background.
KEY PALETTE: #4C5A73 floor, #2A3446 floor dark, #3A4558 light, #141927 near-black, #3D4B62 wall, #8A94A4 dust, #E04040 one dead LED red.

SQUARES: 16 tiles in 3 rows of 6, left to right (numbers are column 1-6):
ROW 1:
  1. BROKEN SUBFLOOR (wild zone): floor tiles missing, tangled grey cables below, edge to edge.
  2. FLOOR, plain: the main indoor floor. Must tile seamlessly on all four sides.
  3. EXIT MAT: the floor with a doormat or floor marking at the bottom edge where you walk out.
  4. WALL TOP: the top of an indoor wall seen from above, the part BEHIND the front row. Fills the square edge to edge, tiles seamlessly in every direction.
  5. SERVER RACK: a tall rack cabinet seen from the front-top, rows of tiny LED pixels, standing on the floor.
  6. FLOOR, variant 2: same floor, a little wear or a small mark. Seamless.
ROW 2:
  1. FLOOR, variant 3: same floor, a different small detail. Seamless.
  2. WILD ZONE, variant 2: same, cables in a different arrangement. Seamless.
  3. WALL TOP, variant 2: same, slightly different details. Seamless.
  4. WALL FRONT: the front face of the same wall where it meets the floor below. Top quarter matches WALL TOP, the rest is the wall face down to the bottom edge. Tiles seamlessly left and right.
  5. PROP: a dead server rack with one red LED.
  6. PROP: a toppled dead server lying on its side.
ROW 3:
  1. PROP: a dusty wooden crate.
  2. PROP: a dead junction box with one red light.
  3. DECOR (walkable): scattered debris and dust.
  4. DECOR (walkable): a coil of dead grey cable.
  5. EMPTY
  6. EMPTY

CHECK: follows the TILE SHEET STYLE grid (6 columns of 144x144 squares, 16px magenta gaps), every listed tile fills its square, ground and wall-top tiles are seamless, EMPTY squares are plain magenta, only the key palette plus in-between shades.
```
