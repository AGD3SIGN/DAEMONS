# Battle background prompts (Acts 1–7 + extras)

Written 2026-12-05 from Brandon's draft. One prompt per battle area, sized and laid out to match the real battle
screen (docs/battle-scene-spec.md: a 960x640 stage, so 3:2, not 16:9).

**Changed 2026-12-05 (Brandon):** the pads are drawn **separately**, in the same image and at the same pixel scale
as the background, on the magenta to its right. The background itself has no pads. The game places the pads, so
they always sit in the right spot and can slide in with the trainer and the Forgelings when a battle starts.

## How to use

1. Paste the **STYLE block** first, then ONE scene prompt under it, in the same message. ChatGPT forgets rules, so
   paste the style block every time.
2. Do all the scenes of one act in the same chat so the look stays consistent; start a fresh chat per act.
3. Save the approved image as `art_src/battle_bg/<map_id>.png` (the map id is in each heading, e.g.
   `route_1.png`). Corrupted versions: `<map_id>_err.png`.
4. Import it: `python tools/art_import/import_battle_bg.py art_src/battle_bg/<map_id>.png` (Python with Pillow),
   then `godot --headless --import`. It cuts the image into its three parts (the scene and the two pads, found
   by the magenta between them), snaps them to clean art pixels with one shared 32-color palette, and writes
   assets/battle_bg/<map_id>.png, _pad_foe.png and _pad_player.png. The game draws them at 3x again. The scene becomes
   320x214; on screens wider or taller than 3:2 its edges are extended in code. Once an area has a background, the
   game stops drawing its own racks and pads there.

## Image layout

One 1536x1024 image on flat magenta, every art pixel a crisp 3x3 block:

| Part | Art pixels | On the 1536x1024 image |
| --- | --- | --- |
| The scene (no pads) | 320x214 | 960x642, on the left: x 24–984, y 191–833 |
| Enemy pad | about 100x30 (top face plus a little front rim) | about 300x90, upper right: centered near (1272, 330) |
| Player pad | about 135x38 | about 405x114, lower right: centered near (1272, 690) |

The exact spots of the two pads don't matter as long as magenta separates all three parts.

## Where the battle UI sits (why the scene's calm areas are where they are)

In art pixels of the 320x214 scene:

| What | Where | In % of the scene |
| --- | --- | --- |
| Foe's status card | top-left, about 155x48 | left 48% across, top 23% down |
| Zone label | small, top-right corner | |
| Foe's sprite | stands on the enemy pad, up to 72x54 above it | about 65–88% across, 29–54% down |
| Enemy pad spot | center (245, 117), about 100x22 | 77% across, 55% down |
| Your status card | right side, about 140x27 | 53–97% across, 60–73% down |
| Your trainer and pad spot | center (80, 156), about 135x30 | 25% across, 73% down |
| Text box and command menu | the whole bottom, rows 159–214 | bottom 26% |
| Horizon / floor line | row ~100 | 47% down |

## The style block (paste first, every time)

```
=== HEXFORGED BATTLE BACKGROUND STYLE — follow every rule exactly ===

WHAT TO MAKE: ONE battle background for an original retro handheld creature-collecting RPG with an IT theme (early-2000s 32-bit handheld look), PLUS its two battle pads drawn separately next to it. Classic battle camera: a low three-quarter view looking slightly down across a floor toward a back wall or horizon. 100% original; no resemblance to any existing game's battle screens.

CANVAS (three separate parts on one image)
- One 1536x1024 landscape image filled with flat magenta #FF00FF.
- Every art pixel is a crisp 3x3 block, the same size in all three parts.
- PART 1, THE SCENE: on the left, a 960x642 rectangle (x 24 to 984, y 191 to 833). It is ONE 320x214-pixel image scaled up exactly 3x. Nothing of the scene is drawn outside it.
- PART 2, THE ENEMY PAD: on the magenta to the right of the scene, upper half, centered near (1272, 330). About 100x30 art-pixels (300x90 on the image).
- PART 3, THE PLAYER PAD: on the magenta to the right of the scene, lower half, centered near (1272, 690). About 135x38 art-pixels (405x114 on the image).
- At least 30 pixels of plain magenta between all three parts. No magenta or pink anywhere inside the parts.

THE SCENE
- The back wall or horizon fills the top 47% of the scene; the floor fills the rest.
- NO PADS, platforms, rugs or circles in the scene. The floor simply continues where the pads will go.
- Keep the two pad spots plain floor with no props: around 77% across and 55% down (about 110x30 art-pixels), and around 25% across and 73% down (about 145x38 art-pixels).
- Keep these areas calm (low detail, mid or dark tones, no bright lights): the top-left corner (left 48%, top 23%), the right side from 53% to 97% across and 60% to 73% down, and the wall just above the enemy pad spot (65–88% across, 29–54% down) where the enemy stands. The bottom 26% of the scene is covered by the text box, so keep it simple floor.
- Put the interesting details in the middle band and toward the far left and far right walls, not right behind the enemy.

THE PADS
- Two flat oval stages seen from the SAME camera angle as the scene's floor, so they look like they lie on it: a wide flat top face plus a thin front rim (4-6 art-pixels tall) showing their thickness.
- Made from the material the scene prompt describes, with a top face clearly darker or lighter than the scene's floor, a 1-pixel dark outline and a darker rim.
- Both pads use the same design (unless the scene prompt gives them different accents); the player pad is just bigger. No cast shadows (the game adds them).

ALL PARTS
- NO creatures, animals, people, silhouettes of characters, UI, HP bars, text, numbers, logos or readable words anywhere (unless the scene prompt allows one sign).

PIXEL ART RULES
- True pixel art. One consistent pixel size. Hard edges only: NO anti-aliasing, blur, soft gradients, bloom, glow halos, lens flares, light rays or photographic texture.
- Up to 32 colors in total. Use the scene's KEY PALETTE for the main colors; you may add a few in-between shades of those colors.
- Thick, dark 1-pixel outlines where shapes meet; flat color blocks with 2–3 shades each.
- Light and glow are drawn as flat bright pixels (a lit LED is 1-2 bright pixels, a lit screen is a flat bright shape). Small ordered dithering is allowed only on large walls or sky, used sparingly.
- Depth: far objects are simpler, smaller and lower contrast; near objects are bigger with more detail. Straight lines stay straight (no fisheye, no tilt).
- Slightly muted overall, so bright creature sprites stand out on top of it.

FINAL CHECK: a 320x214 scene at exactly 3x on the left with NO pads in it and plain floor at the two pad spots; two separate oval pads on the magenta to its right, same pixel size; calm status-card areas; no characters, text or UI; crisp 3x3 blocks with no smoothing or glow.

=== END BATTLE BACKGROUND STYLE — the scene prompt follows ===
```

## Act 1: Onboarding

### 1. Route 1: Cable Run (`route_1`)

```
BATTLE BACKGROUND — ROUTE 1: CABLE RUN

MOOD AND LIGHT: Bright, friendly first-route energy: warm fluorescent daytime light, clean and inviting.
KEY PALETTE: #F2EEE4 ceiling white, #D8D2C4 wall beige, #A8A090 wall shadow, #8A96A6 tray steel, #5E6A7A steel shadow, #3C8EE0 cable blue, #F2B33A cable yellow, #6EE06A cable green, #E04848 cable red, #B8B0A0 floor tile, #8A8272 tile shadow, #2E2A26 line dark.

BACKGROUND (far): A long office service hallway running away into the distance. Ceiling panels with flat white fluorescent light strips. A steel cable tray runs along the top of the left wall with colorful cables sagging out of it; one ceiling tile is lifted, with cables dangling down.
MIDDLE GROUND: On the right wall, a small wall-mounted network box with its door open and a few cables spilling out; a cable spool lying on its side; zip-tie bundles on the floor.
FLOOR: Beige office floor tiles with a long open floor trench (a cable channel with a steel lid pulled back) running down the middle of the hallway, full of tangled blue, yellow, green and red cables that loop over the edge in a few places.
PADS: Enemy pad and player pad are round raised floor-tile platforms with a darker steel rim, with a few colored cables curling around their edges.
DO NOT DRAW: water; grass; outdoor sky; people; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 2. Onboarding Town: IT closet / back office (`onboarding_town`)

```
BATTLE BACKGROUND — ONBOARDING TOWN — IT CLOSET / BACK OFFICE

MOOD AND LIGHT: Cozy, cluttered small-town IT closet: warm lamp light, a little messy, safe and familiar.
KEY PALETTE: #E8DCC4 wall cream, #B8A88A wall shadow, #8A6E52 wood brown, #5E4632 wood shadow, #3A3F4A rack charcoal, #5A606C rack light, #6EE06A LED green, #F2B33A LED amber, #3C8EE0 cable blue, #F2D04A lamp yellow, #A8ACB4 metal grey, #2E2620 line dark.

BACKGROUND (far): The back wall of a small IT closet: a short open 2-post network rack with a few switches (rows of tiny green and amber LED pixels), a wall shelf crowded with boxes of spare mice, keyboards and old cables, a corkboard with sticky notes (plain colored squares, no writing), a small window with blinds.
MIDDLE GROUND: A wooden desk on the left with an old monitor, a desk lamp, a coffee mug and a stack of folders; a cardboard e-waste bin full of old parts on the right.
FLOOR: Worn wooden floorboards with a rolled-up cable loop and a dropped screwdriver.
PADS: Pads are round braided rugs (cream with a blue ring) lying on the floorboards.
DO NOT DRAW: readable sticky notes; people; outdoor sky; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 3. Patch Town: monitors and patch panels (`patch_town`)

```
BATTLE BACKGROUND — PATCH TOWN — MONITORS AND PATCH PANELS

MOOD AND LIGHT: Busy, cheerful small-office afternoon: warm sunlight through windows, slightly chaotic.
KEY PALETTE: #DCE4EC wall pale blue, #A8B4C4 wall shadow, #3A3F4A charcoal, #5A606C charcoal light, #9FD0F0 screen sky, #5CE0F0 screen cyan, #3C8EE0 cable blue, #F2B33A cable yellow, #E04848 cable red, #C8B48A carpet tan, #9A8A64 carpet shadow, #2A2E36 line dark.

BACKGROUND (far): A wall covered in mounted PATCH PANELS (rows of tiny port squares) with short colorful patch cables looping between them in neat and not-so-neat rows. Toward the middle, a tall stack of old monitors piled 3 high on a shelf, their screens showing flat cyan and sky-blue shapes. A big window with sunlight on the far left, kept plain.
MIDDLE GROUND: Two office desks pushed together with more monitors, a label maker, a coil of patch cables and a box of connectors.
FLOOR: Tan office carpet with dark seams and a few dropped short patch cables.
PADS: Pads are round carpet-tile platforms with a charcoal edge, each with a small cable loop at one side.
DO NOT DRAW: readable screens; text; people; creatures; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 4. Desktop Support Dept. (Cert 1, Dana) (`department_1`)

```
BATTLE BACKGROUND — DESKTOP SUPPORT DEPARTMENT (CERT 1 — DANA)

MOOD AND LIGHT: The first boss arena: a proud, organized department floor, bright overhead light, a sense of occasion.
KEY PALETTE: #E8ECF0 wall white, #B8C0CC wall shadow, #8E3A4A department maroon, #5E2430 maroon shadow, #8A96A6 cubicle grey, #5E6A7A cubicle shadow, #3A3F4A laptop charcoal, #9FD0F0 screen blue, #F2B33A cart orange, #6EE06A LED green, #C8CCD4 floor grey, #2A2E36 line dark.

BACKGROUND (far): A long row of grey cubicle walls across the back, a few with laptops on the desks. Above the middle of them, a maroon department banner (a plain shape with a white wrench-and-screwdriver icon, no words). On the right, a wall rack of laptop charging lockers with tiny green LEDs.
MIDDLE GROUND: In the middle, two rolling IMAGING CARTS stacked with laptops, open lids showing blue screens, cables hanging off; on the right, a pile of closed laptops on a low table, some with asset tags (plain white squares).
FLOOR: Polished light-grey office floor with a maroon stripe running across it like a stage line.
PADS: Pads are round maroon platforms with a light-grey top face and a white ring, like department floor mats.
DO NOT DRAW: readable words; people; glowing auras; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Act 2: Bad Signal

### 5. Route 2: Under Construction (`route_2`)

```
BATTLE BACKGROUND — ROUTE 2: UNDER CONSTRUCTION

MOOD AND LIGHT: Outdoor work site in clear late-morning light: dusty, busy, a little messy.
KEY PALETTE: #9FD0F0 sky blue, #D8E8F4 sky pale, #C8A878 dirt tan, #9A7A52 dirt shadow, #F2702A cone orange, #F4F4F0 white, #E8E04A safety yellow, #8A6E52 spool wood, #5E4632 wood shadow, #F2B33A fiber yellow, #5CE0F0 fiber cyan, #4A7A3A grass green, #2E2A26 line dark.

BACKGROUND (far): A pale blue sky with a few chunky pixel clouds over low hills and a distant town skyline. A line of short orange-and-white barricades and a parked small trench digger (no driver).
MIDDLE GROUND: Big wooden CABLE SPOOLS (giant wooden reels wound with yellow fiber cable) standing on their sides; a half-dug trench crossing the middle of the scene with yellow and cyan fiber cable laid half inside it; orange traffic cones in a row.
FLOOR: Packed dirt and gravel with tire tracks, a few patches of grass at the edges.
PADS: Pads are flat round patches of fresh dark asphalt with a painted white ring, sitting on the dirt.
DO NOT DRAW: people; machines with drivers; readable signs; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 6. Wi-Fi Dead Zone (`wifi_dead_zone`)

```
BATTLE BACKGROUND — WI-FI DEAD ZONE

MOOD AND LIGHT: Eerie and quiet: an overcast, washed-out afternoon in a patch of woods where nothing connects. Muted colors, a few crisp static pixels.
KEY PALETTE: #A8B0B8 overcast grey, #C8CED4 sky pale, #5E6A5E tree grey-green, #3E4A40 tree shadow, #7A8A6E grass muted, #5A6650 grass shadow, #3A3F4A tower charcoal, #8A96A6 steel, #F4F4F0 static white, #E04848 dead red LED, #2E3230 line dark.

BACKGROUND (far): A grey overcast sky over a ragged line of pale, bare-ish trees. In the middle distance, a tall lattice SIGNAL TOWER with dead dish antennas, one hanging crooked, and a dark red LED at the top that is off.
MIDDLE GROUND: Two old outdoor ACCESS POINTS on wooden posts, antennas drooping, their status lights dark; a few small clusters of crisp white and grey STATIC pixels floating in the air (like broken signal, not snow).
FLOOR: Muted, patchy grass and dirt with a fallen access point lying in the weeds and a loose, frayed cable.
PADS: Pads are flat round patches of cracked concrete with weeds growing through the rim.
DO NOT DRAW: fog blur; glowing effects; people; ghosts; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 7. Port City: harbor docks (`port_city`)

```
BATTLE BACKGROUND — PORT CITY — HARBOR DOCKS

MOOD AND LIGHT: Busy harbor at dusk: warm orange sky over the water, the first lights of the night coming on.
KEY PALETTE: #F29A5E dusk orange, #E0703C dusk deep, #6E5A8C dusk purple, #2E4A7A water navy, #1E3258 water shadow, #5CE0F0 router cyan, #6EE06A light green, #B8442E container red, #3C8EE0 container blue, #E8C048 container yellow, #8A6E52 dock wood, #5E4632 wood shadow, #1A1E2A line dark.

BACKGROUND (far): An orange-to-purple dusk sky in flat bands (no gradient). Calm navy water across the scene with flat horizontal wave lines. A row of tall dock cranes and a big cargo ship silhouette on the horizon. Strung along a line of posts over the water, small ROUTER boxes with antennas and blinking cyan and green lights, their reflections drawn as short broken pixel lines in the water. Far off, a small orange beacon on a pier.
MIDDLE GROUND: Stacks of SHIPPING CONTAINERS (red, blue, yellow) with ribbed sides, kept low on the right; mooring bollards and coiled rope; a couple of crates with a fiber cable running between them.
FLOOR: Wooden dock planks running across the scene with dark gaps between them and iron bolts.
PADS: Pads are round wooden dock platforms with a rope-wrapped rim.
DO NOT DRAW: readable container labels; people; boats with crew; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 8. Networking Department (Cert 2, Ping): the packet floor (`department_2`)

```
BATTLE BACKGROUND — NETWORKING DEPARTMENT (CERT 2 — PING) — THE PACKET FLOOR

MOOD AND LIGHT: The second boss arena: a dark, cool high-tech floor lit by bright network lanes. Calm, precise, commanding.
KEY PALETTE: #121A2A floor navy, #1E2A40 floor light, #24365C wall navy, #3A4A6E wall light, #5CE0F0 lane cyan, #3C8EE0 lane blue, #F2B33A packet amber, #6EE06A LED green, #3A3F4A switch charcoal, #8A96A6 steel, #F4F8FC white, #0E121C line dark.

BACKGROUND (far): A wall of tall rack-mounted SWITCHES stretching across the back, each with rows of tiny green and amber port LEDs. High up in the middle, a big wall map of the valley's network drawn as cyan lines and dots (no text).
MIDDLE GROUND: Short steel lane posts with coiled blue network cable hanging on them.
FLOOR: A dark navy floor marked with straight BRIGHT LANES: thin cyan and blue lines running from the back wall toward the viewer, with small amber square packets on them (just flat amber squares on the lines).
PADS: Pads are round dark platforms with a bright cyan ring outline and a small amber packet square on the rim.
DO NOT DRAW: blurry neon glow; light halos; people; text; creatures; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Act 3: Legacy

### 9. Route 3 (`route_3`, not built yet)

Placeholder: the roster lists Route 3 as woods (Commitfawn, Loopcub). Confirm before final art.

```
BATTLE BACKGROUND — ROUTE 3 — WOODLAND CABLE TRAIL

MOOD AND LIGHT: A sunny, peaceful woodland route with an IT twist.
KEY PALETTE: #9FD0F0 sky, #4A7A3A tree green, #2E5A2A tree shadow, #8AB868 leaf light, #8A6E52 trunk brown, #5E4632 trunk shadow, #C8A878 path tan, #9A7A52 path shadow, #3C8EE0 cable blue, #6EE06A LED green, #F4F4F0 white, #1E2A1A line dark.

BACKGROUND (far): A sunny forest with tall trees; between the trunks, old network cables are strung from tree to tree like vines, and a weatherproof junction box is mounted on one trunk with a green LED.
MIDDLE GROUND: A fallen log with a cable running over it, a trail marker post with a blank plate.
FLOOR: A dirt path through short grass with leaf litter.
PADS: Pads are round tree stumps cut flat, with a darker bark rim.
DO NOT DRAW: people; animals; readable signs; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 10. The Basement: old server rooms and the tape library (`the_basement`)

```
BATTLE BACKGROUND — THE BASEMENT — OLD SERVER ROOMS AND THE TAPE LIBRARY

MOOD AND LIGHT: Dim, dusty and old: a forgotten basement lit by a few hanging bulbs and blinking amber LEDs. Mysterious but not scary.
KEY PALETTE: #2E2A26 wall dark, #4A443C wall light, #6E6250 concrete, #8A7E68 concrete light, #D8CCA8 beige plastic, #A89C78 beige shadow, #3A3F4A rack charcoal, #F2B33A LED amber, #6EE06A LED green, #F2D04A bulb yellow, #5A6E8C pipe steel, #1A1612 line dark.

BACKGROUND (far): A long row of tall old TAPE LIBRARY cabinets along the back wall, with little windows showing rows of tape cartridges and a robotic arm track; beside them, beige old-style server towers and a dusty CRT monitor. Exposed pipes and ducts along the ceiling with two bare hanging light bulbs.
MIDDLE GROUND: Stacks of cardboard boxes of old tapes, a rolling cart with a reel-to-reel tape drive, dust drawn as pale specks in the corners.
FLOOR: Cracked old concrete floor with a drain grate and a few loose tape cartridges.
PADS: Pads are round old raised-floor tiles (grey squares with a perforated pattern) sitting on the concrete.
DO NOT DRAW: skulls; cobweb-heavy haunted look; monsters; people; readable labels; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 11. DevOps Heights: pipelines and the terraced server farm (`devops_heights`)

```
BATTLE BACKGROUND — DEVOPS HEIGHTS — PIPELINES AND THE TERRACED SERVER FARM

MOOD AND LIGHT: High, breezy and productive: a bright clear morning on terraced hills covered in tidy server racks. Optimistic and fast-moving.
KEY PALETTE: #9FD0F0 sky blue, #D8E8F4 sky pale, #6EA05A terrace green, #4A7A3A terrace shadow, #C8CCD4 concrete pale, #8A96A6 steel, #3A3F4A rack charcoal, #6EE06A LED green, #F2B33A pipe amber, #5CE0F0 screen cyan, #E04848 alert red, #2A2E36 line dark.

BACKGROUND (far): A clear sky over stepped green TERRACES climbing a hillside, each terrace lined with rows of outdoor server racks with green LEDs, like a vineyard of servers. Big amber PIPELINES run between the terraces, joining and splitting.
MIDDLE GROUND: A tall outdoor DEPLOY SCREEN on a stand in the middle, showing a row of flat green status boxes and one amber one (no text); a short stretch of amber pipe with a valve wheel low on the left.
FLOOR: A wide concrete terrace platform with painted lane lines and a drainage edge.
PADS: Pads are round steel platforms with a green ring, like rooftop helipads.
DO NOT DRAW: readable screens; people; factories with smoke; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 12. DevOps Department (Cert 3, Devi) (`department_3`)

```
BATTLE BACKGROUND — DEVOPS DEPARTMENT (CERT 3 — DEVI)

MOOD AND LIGHT: The third boss arena: a buzzing build room at night, lit by monitors and status lights, with tension in the air.
KEY PALETTE: #1E2230 wall dark, #2E3448 wall light, #3A3F4A charcoal, #5A606C charcoal light, #6EE06A build green, #E04848 build red, #F2B33A build amber, #5CE0F0 screen cyan, #F4F4F0 sign white, #C8CCD4 floor grey, #8A96A6 floor shadow, #12141C line dark.

BACKGROUND (far): A wall of BUILD MONITORS showing rows of flat green, amber and red status blocks (no text). Above them, a row of CI status lights like traffic lights. In the middle of the wall, one printed sign: white paper with bold red letters reading DON'T DEPLOY ON FRIDAY (the only text allowed in this scene).
MIDDLE GROUND: Standing desks with laptops, a whiteboard covered in boxes-and-arrows doodles (no words), and a big red deploy button on a pedestal under a clear cover, in the middle of the room, away from the pad spots.
FLOOR: Dark grey office floor with a reflected strip of monitor colors drawn as a few flat colored pixels.
PADS: Pads are round dark platforms ringed with a strip of tiny status lights (green on the player pad, amber on the enemy pad).
NOTE: The ONLY readable text is the DON'T DEPLOY ON FRIDAY sign; keep it short and crisp. If the letters come out garbled, leave the paper blank and Claude adds the words.
DO NOT DRAW: people; glow halos; creatures; any text other than that one sign.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Act 4: Outage

### 13. Route 4 (`route_4`, not built yet)

Placeholder: the roster lists Route 4 as grasslands (Joeyphone, Bowersort). The GDD puts the rolling blackouts here.
Confirm before final art.

```
BATTLE BACKGROUND — ROUTE 4 — POWER LINE GRASSLANDS

MOOD AND LIGHT: Open, windy grasslands under a big sky, late afternoon; the power lines are the star.
KEY PALETTE: #9FD0F0 sky, #D8E8F4 sky pale, #C8B86A grass gold, #9A8A44 grass shadow, #6EA05A grass green, #8A96A6 tower steel, #3A3F4A charcoal, #E04848 tower red, #F4F4F0 white, #C8A878 path tan, #2A2E26 line dark.

BACKGROUND (far): Rolling golden grasslands to the horizon under a wide sky with chunky clouds; a row of power pylons and wooden utility poles marching into the distance with cables sagging between them, one cell tower with a red light.
MIDDLE GROUND: A lone outdoor equipment cabinet with a small solar panel on top and its door slightly open.
FLOOR: Short grass with a worn dirt track.
PADS: Pads are round flat concrete footings (like the base of a pylon) in the grass.
DO NOT DRAW: people; animals; readable signs; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 14. Root Valley Power Plant (`power_plant`)

```
BATTLE BACKGROUND — ROOT VALLEY POWER PLANT

MOOD AND LIGHT: Industrial and tense: huge machinery in harsh light, with red warning lights blinking. The halfway-point outage.
KEY PALETTE: #3A3F4A steel dark, #5A606C steel, #8A96A6 steel light, #E8E04A hazard yellow, #2A2A30 hazard black, #E04848 warning red, #A82428 red shadow, #F2B33A amber light, #5CE0F0 coolant cyan, #6E6250 concrete, #8A7E68 concrete light, #1A1C22 line dark.

BACKGROUND (far): A cavernous turbine hall: two giant round TURBINE housings with pipes, catwalks with railings high on the walls, and a wall of BREAKER PANELS with big levers and dials. Rotating red warning lights on the walls drawn as flat red shapes with a few short red ray pixels.
MIDDLE GROUND: Thick insulated cables running along the floor into a junction box; yellow-and-black hazard striped barriers; a coolant pipe with a cyan sight-glass.
FLOOR: Concrete floor with hazard-striped yellow-and-black edges and floor grates.
PADS: Pads are round steel floor plates with a yellow-and-black hazard stripe rim.
DO NOT DRAW: fire; explosions; people; readable warning signs; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 15. Facilities Department (Cert 4, Rolf) (`department_4`)

```
BATTLE BACKGROUND — FACILITIES DEPARTMENT (CERT 4 — ROLF)

MOOD AND LIGHT: The fourth boss arena: a no-nonsense maintenance room with a working hum, warm work lights and the breaker room door open.
KEY PALETTE: #7A8A6E wall green, #5A6650 wall shadow, #8A96A6 duct steel, #5E6A7A duct shadow, #3A3F4A charcoal, #F2B33A work light amber, #E8E04A hazard yellow, #E04848 breaker red, #6EE06A LED green, #8A6E52 crate brown, #6E6250 floor concrete, #1A1C22 line dark.

BACKGROUND (far): Big silver HVAC ducts and air handlers along the back wall, a large fan grille, and in the middle an open doorway into the BREAKER ROOM showing rows of grey breaker panels with red and green switch pixels.
MIDDLE GROUND: Rolling MAINTENANCE CARTS with toolboxes, a ladder, spare filters and a coil of extension cord; a pegboard wall of tools.
FLOOR: Sealed concrete floor with a painted yellow walkway line and a drain.
PADS: Pads are round steel service platforms with diamond-plate texture and a yellow rim.
DO NOT DRAW: people; readable labels; fire; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Act 5: Breach

### 16. Abandoned Data Center (`abandoned_data_center`)

```
BATTLE BACKGROUND — ABANDONED DATA CENTER

MOOD AND LIGHT: Dark, silent and forgotten: only a few emergency lights and a cold moonlit vibe. Dust everywhere. Spooky-quiet but all-ages.
KEY PALETTE: #121620 dark navy, #1E2430 rack dark, #2E3644 rack light, #3A4250 floor dark, #5A6474 floor light, #8A96A6 dust grey, #C8CCD4 dust pale, #5CE0F0 one cyan light, #E04848 emergency red, #0A0C12 line dark.

BACKGROUND (far): Long rows of tall dark server RACKS fading into darkness, their LEDs DEAD (dark pixels), a few rack doors hanging open. One emergency light (a flat red shape) high on the far wall.
MIDDLE GROUND: A tipped-over rack lying on its side, cables hanging like vines, dust piles in corners, a single last working cyan LED on one rack.
FLOOR: A RAISED FLOOR of square grey tiles, several cracked or lifted, showing dark cable voids underneath; a thin layer of dust drawn as pale speckles.
PADS: Pads are round patches of intact raised-floor tiles with a dusty lighter top and a dark rim.
NOTE: No glitch or corruption effects in this version; the corrupted version is a separate image.
DO NOT DRAW: skulls; ghosts; blood; people; glow halos; creatures; text.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 17. The Hexforge: the build plate (ERR::PYREWALL fight) (`the_hexforge`)

```
BATTLE BACKGROUND — THE HEXFORGE — THE FORGE COMPILER AND ITS BUILD PLATE

MOOD AND LIGHT: Mythic and powerful: the machine that compiles every Forgeling from code. A vast machine room with molten-orange code light, deep shadows and gold metal. Awe, not horror.
KEY PALETTE: #1A1210 shadow dark, #3A2A24 metal dark, #5A4232 metal, #C89A20 gold, #F2C63A gold light, #E0703C forge orange, #F29A5E forge light, #FFE08A forge core, #5CE0F0 code cyan, #7A3A8C error purple, #0E0A08 line dark.

BACKGROUND (far): A giant FORGE COMPILER machine fills the back: a huge gold-and-iron furnace shaped like a stack of processors, its open mouth full of flat orange-and-yellow molten light, with streams of small cyan code blocks pouring down into it from pipes above. Keep the furnace mouth in the middle of the wall, not top-left.
MIDDLE GROUND: Heavy cooling pipes and cables, presses with hexagon-shaped stamps, and hexagonal floor vents.
FLOOR: A huge round BUILD PLATE covering the floor: a dark metal disc with a bright orange hexagon grid etched into it (flat bright pixels).
PADS: Pads are raised hexagonal plates in the build plate's metal (still oval-shaped overall), gold rimmed, with the orange hex grid etched in. The enemy pad has a few error-purple glitch pixels in its etched lines.
NOTE: Keep Pyrewall itself OUT of the background (the sprite is drawn on top). The forge's heat stays INSIDE the machine.
DO NOT DRAW: demons; skulls; horns; hellfire; flames leaving the forge; people; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 18. Cloud Summit (`cloud_summit`)

```
BATTLE BACKGROUND — CLOUD SUMMIT

MOOD AND LIGHT: Breathtaking and high: a server platform above a sea of DATA clouds in cold, bright daylight. Clean, airy, a little lonely.
KEY PALETTE: #5E9AD0 high sky blue, #9FD0F0 sky light, #F4F8FC cloud white, #C8D6E6 cloud shadow, #5CE0F0 data cyan, #3C8EE0 data blue, #8A96A6 steel, #C8CCD4 steel light, #3A3F4A rack charcoal, #6EE06A LED green, #E8C048 sun gold, #1A1E2A line dark.

BACKGROUND (far): A deep, clear blue sky in flat bands. Below the horizon, a sea of CLOUDS MADE OF DATA: big puffy cloud shapes built from stacked white and pale-blue SQUARE blocks and tiny cyan data cubes, with thin cyan lines and dots (like network links) running through them, NOT soft fluffy sky clouds. A few distant server-platform towers poke above the data clouds.
MIDDLE GROUND: A railing of steel posts along the platform's edge with cyan light strips; a short row of weatherproof white server cabinets with green LEDs.
FLOOR: A high white steel platform with panel seams and a cyan edge line, floating above the data clouds.
PADS: Pads are round steel platforms a shade darker than the floor, with a cyan ring, like landing pads.
DO NOT DRAW: soft realistic clouds; birds; people; angels; rainbows; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 19. Data/Analytics Dept. (Cert 5) (`department_data`, not built yet)

Placeholder: the roster mentions a Data dept. river; the leader isn't decided. Confirm before final art.

```
BATTLE BACKGROUND — DATA / ANALYTICS DEPARTMENT (CERT 5)

MOOD AND LIGHT: A calm, clever analytics floor in cool daylight.
KEY PALETTE: #E8ECF0 wall white, #B8C0CC wall shadow, #3A3F4A charcoal, #5CE0F0 chart cyan, #3C8EE0 chart blue, #F2B33A chart amber, #6EE06A chart green, #4AA0A8 stream teal, #2E6E78 stream shadow, #C8CCD4 floor, #2A2E36 line dark.

BACKGROUND (far): A bright analytics office with big wall screens of bar charts, pie charts and scatter plots (no text), and a glass wall looking out on a small indoor stream (the "data river") with cyan cubes floating in it.
MIDDLE GROUND: Rows of desks with dual monitors, a whiteboard of graphs, filing towers made of stacked data cubes.
FLOOR: Light grey floor with a narrow indoor water channel crossing the middle of the floor, with a small bridge.
PADS: Pads are round platforms a shade darker than the floor, with a cyan chart-ring.
DO NOT DRAW: readable text; people; creatures; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Act 6: Incident Response

### 20. SecOps Fortress: badge gates and server cages (`secops_fortress`)

```
BATTLE BACKGROUND — SECOPS FORTRESS — BADGE GATES AND SERVER CAGES

MOOD AND LIGHT: Locked-down and stern: cold blue-white security lighting, steel everywhere, everything behind a gate.
KEY PALETTE: #C8D6E6 wall pale steel, #8A96A6 steel, #5E6A7A steel shadow, #3A3F4A charcoal, #5A6F8C steel blue, #E8C048 badge gold, #6EE06A access green, #E04848 denied red, #5CE0F0 scanner cyan, #A8B4C4 floor grey, #1A1E2A line dark.

BACKGROUND (far): Rows of chain-link SERVER CAGES with locked gates and padlocks, racks visible inside. Along the back wall, a row of turnstile BADGE GATES with small scanner panels (one green light, one red light).
MIDDLE GROUND: A security camera on the wall, a steel barrier rail, a gold padlock-shield emblem plate on a pillar (a shape, no words).
FLOOR: Polished grey floor with a painted red stop line in front of the gates (a plain stripe).
PADS: Pads are round dark steel plates with a gold rim and a small cyan scanner ring.
DO NOT DRAW: weapons; guards; people; readable signs; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 21. SecOps Department (Kalb): the security operations center (`department_5`)

```
BATTLE BACKGROUND — SECOPS DEPARTMENT (KALB) — THE SECURITY OPERATIONS CENTER

MOOD AND LIGHT: A boss arena: a dark SOC at night, lit by a huge wall of screens and alert lights. Focused and intense.
KEY PALETTE: #0E121C room dark, #1A2030 room light, #3A3F4A desk charcoal, #5CE0F0 screen cyan, #3C8EE0 screen blue, #6EE06A ok green, #F2B33A warn amber, #E04848 alert red, #24365C wall navy, #8A96A6 steel, #0A0C12 line dark.

BACKGROUND (far): A giant curved WALL OF SCREENS covering the back: dashboards with flat bar charts, line graphs, a world-map shape made of dots, and rows of alert boxes in green, amber and red (no readable text). Keep the top-left screens dim. A red alert beacon on top in the middle.
MIDDLE GROUND: Curved rows of analyst desks with multiple monitors each, empty chairs.
FLOOR: Dark carpet with a thin strip of blue floor lighting (flat pixels) along the desk rows.
PADS: Pads are round dark platforms with a ring of tiny alert-colored pixels (green on the player pad, red on the enemy pad).
DO NOT DRAW: readable text; people; glow halos; creatures.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 22. Mobile Dept. (Cert 7) (`department_mobile`, not built yet)

Placeholder: leader and look to confirm.

```
BATTLE BACKGROUND — MOBILE DEPARTMENT (CERT 7)

MOOD AND LIGHT: A modern, colorful device lab.
KEY PALETTE: #F4F4F0 wall white, #C8CCD4 wall shadow, #3A3F4A device charcoal, #9FD0F0 screen sky, #5CE0F0 screen cyan, #F2702A accent orange, #8B6FD6 accent purple, #6EE06A charge green, #8A96A6 steel, #2A2E36 line dark.

BACKGROUND (far): A wall of dozens of phones and tablets mounted in a grid for testing, screens lit in flat colors; charging lockers with green lights; a tall antenna mast in the corner.
MIDDLE GROUND: Charging tables with cords, a test robot arm tapping a tablet (a simple mechanical arm, no face).
FLOOR: Glossy white floor with colored lane stripes.
PADS: Pads are round charcoal platforms shaped like wireless charging pads with a green ring.
DO NOT DRAW: readable screens; people; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 23. AI Lab (Cert 8) (`ai_lab`, not built yet)

Placeholder: the roster mentions AI Lab tanks and gardens; the leader isn't decided. Confirm before final art.

```
BATTLE BACKGROUND — AI LAB (CERT 8)

MOOD AND LIGHT: A sleek, slightly uncanny research lab.
KEY PALETTE: #E8ECF4 wall white, #B8C0D0 wall shadow, #3A3F4A charcoal, #8B6FD6 neural purple, #5E4AA0 purple shadow, #5CE0F0 cyan, #6EA05A garden green, #F2B33A amber, #C8CCD4 floor, #1E2230 line dark.

BACKGROUND (far): A clean white lab with a huge empty glass water tank on one side, a wall-sized display of a neural network (dots joined by purple and cyan lines), and an indoor garden bed of neat plants under grow lights (flat shapes).
MIDDLE GROUND: GPU server racks with purple LEDs, a lab bench with screens.
FLOOR: White lab floor with thin purple circuit lines.
PADS: Pads are round platforms a shade darker than the floor, with a purple circuit-line ring.
DO NOT DRAW: robots with faces; people; readable text; creatures; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Act 7: Restore

### 24. Final route (`route_final`, not built yet)

Placeholder: no details yet.

```
BATTLE BACKGROUND — FINAL ROUTE — THE ROAD TO HQ

MOOD AND LIGHT: A dramatic dusk approach to the HQ Tower across the city.
KEY PALETTE: #6E5A8C dusk purple, #F29A5E dusk orange, #2E3448 city dark, #3A3F4A building charcoal, #F2D04A window yellow, #8A96A6 steel, #C8CCD4 road light, #5A606C road, #E8C048 gold, #1A1E2A line dark.

BACKGROUND (far): A city skyline at dusk in flat bands, with the tall HQ TOWER rising above everything in the middle, its top floors lit gold.
MIDDLE GROUND: Street lamps, a bridge railing, a fiber cable conduit along the road.
FLOOR: A wide bridge deck with lane lines.
PADS: Pads are round manhole-cover platforms.
DO NOT DRAW: readable signs; people; cars with drivers; creatures; text; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### 25. HQ Tower: the Board room (final fight, Vance Lockwood) (`hq_tower`, not built yet)

```
BATTLE BACKGROUND — HQ TOWER — THE BOARD ROOM (FINAL FIGHT)

MOOD AND LIGHT: The final arena: the very top of the HQ Tower at night. Rich, cold and powerful: dark wood, gold, glass and a vast city view.
KEY PALETTE: #0E121C night navy, #1E2430 glass dark, #2E3448 glass light, #F2D04A city light yellow, #3A2418 wood dark, #5A3A26 wood, #8A5A3A wood light, #E8C048 gold, #B08A2A gold shadow, #B23A6B Ransom magenta, #E8ECF0 white, #0A0C12 line dark.

BACKGROUND (far): Floor-to-ceiling windows showing the night city far below, lit windows as tiny yellow pixels. In front of the windows, the end of a long dark polished BOARDROOM TABLE with empty leather chairs, and a big wall screen above it, dark except for a small magenta padlock mark in its corner.
MIDDLE GROUND: Gold trim, a tall potted plant, a glass award cabinet.
FLOOR: Dark polished wood floor with a gold inlaid border.
PADS: Pads are round dark wood platforms with a gold ring; the enemy pad has a thin magenta inner ring.
DO NOT DRAW: people; readable text; skulls or scary imagery; creatures; glow halos.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

## Extras

### E1. Port 443 pier at night (post-game Pyrewall fight) (`port_443`)

```
BATTLE BACKGROUND — PORT 443 PIER AT NIGHT

MOOD AND LIGHT: Quiet and majestic: a long pier stretching into still water under a starry night, lit by warm orange gate lights. The valley's oldest gate.
KEY PALETTE: #0E1424 night sky, #1E2A44 sky light, #F4F4F0 stars, #121A2A water dark, #24365C water light, #5A4232 pier wood, #3A2A1E wood shadow, #B8442E brick red, #7A2A1E brick shadow, #F2C63A gold, #E0703C gate orange, #FFE08A gate core, #5CE0F0 cyan, #0A0C14 line dark.

BACKGROUND (far): A deep night sky with crisp single-pixel stars and a flat pale moon. Still, dark water with the moon's reflection as short broken pixel lines. In the middle, at the far end of the pier, a tall BRICK GATE (a gateway built from red-brown bricks with dark mortar) with small square flames kept inside a few bricks, and a cyan padlock shape over the arch.
MIDDLE GROUND: Wooden pier posts with gold lanterns (flat orange-gold squares), coiled rope.
FLOOR: The long wooden pier deck stretching away toward the gate.
PADS: Pads are round wooden pier platforms with a brick-red rim.
NOTE: The gate's fire stays INSIDE the bricks (no flames streaming off), matching Pyrewall's design.
DO NOT DRAW: flames streaming off; glow halos; people; Pyrewall itself; creatures; text.

CHECK: follows the BATTLE BACKGROUND STYLE layout (scene with no pads and plain pad spots, two separate pads on the right, calm status-card areas, simple bottom rows), only the key palette plus in-between shades, crisp 3x3 pixel blocks.
```

### E2. Corrupted version (any background, for ERR:: fights after the Power Plant)

Send this in the same chat right after the normal background you want to corrupt. Save it as `<map_id>_err.png`.

```
Make a CORRUPTED version of the battle background in the previous image, for ERR:: (corrupted Forgeling) battles. Keep the scene, the two separate pads, the layout, camera, canvas, magenta and pixel scale EXACTLY the same; only add corruption on top:
- Glitch bands: 3-5 thin horizontal strips where a slice of the scene is shifted 2-6 art-pixels sideways.
- Dead pixels: small clusters of black and pure-white single pixels scattered across the walls and sky of the scene.
- Pads: same shape and size; only 2-3 error-purple pixels on each rim.
- Static: a few crisp patches of grey and white static pixels, mostly near the edges.
- Color corruption: some light sources turn error-purple #7A3A8C instead of their normal color; 1-2 rectangles of the wall look like a broken screen (blocky purple and cyan squares).
- Slightly darker and colder overall.
It's a broken computer, not a haunted place: no skulls, horns, flames, scary shapes, blood or faces. Keep the status-card areas calm and both pads clean and readable. No magenta or pink inside the scene. Same crisp 3x3 pixel blocks, no blur or glow.
```

## Drift fix (paste when an image drifts)

```
Redo this following the BATTLE BACKGROUND STYLE exactly: one 320x214 scene at 3x on the left (x 24-984, y 191-833) with NO pads in it, and the two pads drawn separately on the magenta to its right (enemy pad upper right, bigger player pad lower right), magenta between all three. Crisp 3x3 blocks, thick dark outlines, flat shading, no blur or glow. In the scene: plain floor at the pad spots (77% across 55% down, and 25% across 73% down), calm top-left corner, calm right side between 60% and 73% down, simple floor in the bottom quarter. No characters or text.
```
