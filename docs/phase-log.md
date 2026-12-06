# Phase log

Newest entries at the top. Each entry: what's done, decisions, what's next.

---

## 2026-12-06 — Kudos Points, the KUDOS! card, the Swag Store and button art

**Done**
- **Button art** from "UI Pixel Buttons" (dizeoakamatsu, free for commercial use; raw pack in the gitignored
  `art_src/packs/`). `tools/art_import/import_button_glyphs.py` copies the glyphs into `assets/ui/buttons/` and draws
  the Z, X and M keycaps and white Nintendo letters the pack lacks. `InputPrompts.glyph(action)` picks the one for the
  scheme in use (none on touch, none for Nintendo +/-). `ButtonPrompt` shows `[glyph] WORD` rows and falls back to the
  button's name. Used by the overworld corner tag, battle BACK hints, the end-of-demo prompt, the card and the store.
  Credited in the end-of-demo roll.
- **Kudos Points.** Each Kudos has a tier (bronze 1 KP, silver 3, gold 10) and a sender (Marge unless the joke
  belongs to someone else). `data/rewards.json` holds tiers, ranks (Intern 0, Help Desk Tech 5, Tier 2 15, Sysadmin
  30, Senior Engineer 50) and the store. Rank comes from KP *earned*, so spending never demotes you. The 15 demo
  Kudos add up to 56 KP. Helpers in `scripts/util/kudos.gd`.
- **KUDOS! card** (Brandon's pick of the mockups): tier header band, medal, joke, sender, +KP pill, rank progress or
  PROMOTED!, confetti, its own jingle (`kudos`, `promoted` from Ninja Adventure). A half-second guard stops a held
  button skipping it. Auto-advancing runs (tests) skip it.
- **Swag Store** kiosk (a terminal at the top-left of every Help Desk, dialogue cmd `open_swag_store`). Dark terminal
  style; tabs SWAG / PERKS / ITEMS; YES/NO before spending; keyboard, pad, mouse and touch.
  - Swag: four lanyards, worn on the trainer card (which also shows RANK).
  - Perks: Remote Support (RACK in each Forgeling's STACK menu, no healing), Staff Discount (10% off buying;
    selling still pays half the listed price, so it can't be farmed).
  - Items: supply bundles, the rarer ones rank-gated. Nothing makes battles easier than money already could.
- Saves keep `kp_spent`, `swag` and `lanyard` (older saves load with none).

**Tests:** 537 passing (new: test_button_glyphs, test_kudos_rewards, test_swag_store).

## 2026-12-06 — Real audio: Ninja Adventure music, jingles and sounds

Brandon: "add the Ninja Adventure audio to the game, but put the audio where it obviously belongs. Forgelings level
up, successes, etc." The pack is CC0 (Pixel-boy & AAA); credited in the demo-end credits anyway.
- `tools/audio/import_pack_audio.py` copies 11 music tracks, 8 jingles and 30 sounds into `assets/audio/` under the
  ids AudioManager uses. The id -> file table lives in that script: change a line and re-run it to swap a sound.
- New sound moments: send out / recall, attack (physical whoosh, special chime), miss, hits by strength (weak, normal,
  super effective, critical), status, heal, stat up / down, faint, Quarantine Key throw, shakes, break free, capture
  jingle, level-up jingle, upgrade charge + jingle, cert jingle, item jingle (found or given), new-Forgeling jingle
  (starter, gifts), black-out jingle, coins (prize money, shop), menu cancel, title music.
- Jingles pause the music and resume it when they finish.
- `art_src/packs/` is gitignored: only the pieces we use are copied into the game.
- Test: `test_audio.gd` checks every sound, jingle and track the code or maps ask for has a file.

**Next:** Brandon listens and swaps any sound that doesn't fit.

---

## 2026-12-05 — Handheld proportions: smaller characters, tall grass outside, GBA-style houses

Brandon compared the game with the handheld games: "My character looks like a giant", "keep the IT related equipment
inside the buildings and then on the outside, have like the 'tall grass'", "take a look at the houses".
- Characters: 32x40 walking frames (were 48x56) drawn at half scale, 16x20 on the map: one tile wide, 4 px taller.
  `import_character.gd` FRAME/FIT changed, all 33 sheets re-imported and polished to 16 colors.
- Outdoors (`nature.outdoors`, themes town, harbor, terraces, construction, cloud, security, turbine_hall,
  dead_zone): the hot zone (still tile `cable_tangle`, behavior hot_zone) is tall grass, tufts in staggered rows
  with dark gaps, tinted from each area's grass, with blades drawn in front of someone standing in it. Props are a
  bush, a boulder, a stump and a flowering bush; walkable decor is pebbles and mushrooms. Route 1 (an indoor
  service corridor) and indoor themes keep cables and IT gear. GDD hot-zone lines updated; outdoor dialogue says
  tall grass.
- Houses (DepthView): the wall carries on up through the lower half of the roof's bottom row, so walls are 1.5
  tiles tall without map changes; the roof overhangs 3 px with a full-width fascia; walls have a stone foundation;
  doors a step. Paths get a ragged grass edge (not docks).

## 2026-12-05 — Depth: houses, water, docks and cable piles

Brandon: "Everything needs to have depth and looks blended in with the environment", and "the 'tall cables' tiles
still look messy".
- `scripts/overworld/depth_view.gd` (DepthView, made by MapView): shading from tile names, light from the top left.
  Roofs get a ridge, an outline, slope shading and an eave that shades the wall below; walls get shaded ends; the
  ground gets the building's shadow to the right and below. Water gets a bank face and shadow on its top shore,
  outlines and a foam line elsewhere, and rounded grass corners (square against docks and paths). Cable tangles get
  ragged grass over their edges, copied from the grass tile, plus a pile shadow; the lower part of those edges is
  repeated above characters (`Edges<row>`, same z as `Over<row>`).
- Forest trees cast an oval shadow (ForestView).
- `nature.draw_tangle`: 12 thick cables that meander in four directions over a shadowed floor; cables lower in the
  pile are darker.
- `nature.docks`: Port City's plank variants are the base tile and its mirror, so boards line up.
- `nature.roofs`: painted outline/eave rows at a roof tile's top and bottom are replaced, so tall roofs don't band.
- Every painted sheet's grass and water get the seamless cleanup (shared palette, evened outer pixel), and props,
  decor, signs, flowers, fences and tangles move onto the evened grass (allow-listed: plants and ledges reach the
  tile edge).

## 2026-12-05 — Seamless grass and water for Port City and DevOps Heights

Brandon painted fix sheets from the seamless prompts (`art_src/tiles/harbor_seamless.png`,
`terraces_seamless.png`). `tools/tiles/build_tilesets.py` applies them after the main sheet:
- `import_tile_sheet.make_seamless`: the generator's "seamless" squares still drift in shade (right columns came out
  bluer), so each kind (grass + grass#1-3, water + water#1) gets one shared 14-color palette and its outer pixel ring
  is evened to the base color where it's only shading.
- `import_tile_sheet.reground`: props, signs, flowers and pipe tangles stood on the old painted grass. Green pixels
  reachable from a tile's edge now take the new grass at the same spot (greys and outlines are left alone).
- `nature.ground_beside_trunk`: tree cut-outs kept the ground beside the trunk, which showed as a paler square on
  the new grass. That ground is dropped (also tidies the town and construction trees).
- Test: where any two variants meet, the step across the join is no sharper than the texture inside them.

## 2026-12-05 — Separate trees, cables you sink into, detailed characters, battle fills wide screens

Brandon, after the painted tiles went in: tile edges showed, forests should "look like the trees that are actually
separated", walking in cables should look "submerged", characters should match the detail, and on a wide window
the battle's edges were streaky.

- **Forests** (town, harbor, terraces, construction): tools/tiles/nature.py cuts the painted front-row tree off its
  ground (along its dark outline) into assets/tiles/<theme>_tree.png. MapView's ForestView draws one per tree cell,
  plus one between every 2x2 block, back to front. Under them: dark forest floor inside, plain ground along the
  sides. The Dead Zone keeps its painted twigs; indoor "trees" are walls and stay tiles.
- **Cable tangles**: tiles.json `pattern` (2x2 by cell parity, atlas row 7) and `over` cells. Town, harbor and
  Dead Zone get a seamless tangle drawn in the painted tangle's colors; other themes repeat their painted tile.
  Over cells are drawn per row at depth(row) + 1, so a character's legs vanish into the cables. CharacterSprites.depth
  is now 1 + 2 * row to leave that gap.
- **Characters**: walking sheets are 48x56 frames from the same source art (import_character.gd --all), polished to
  16 colors, drawn at half scale. Nothing new to generate.
- **Battle**: the painted scene grows to fill a view wider than 3x (horizon kept on the layout's) instead of
  stretching its edge columns.

Known: some painted grass and water tiles (harbor, terraces, Port City water) still show faint tile edges.

---

## 2026-12-05 — Painted tile sheets, at 32x32

Brandon's 18 painted sheets (art_src/tiles/<theme>.png, copied from art_src/tile sheets/) are imported for every
area. The generator painted at roughly 32 pixels per tile, and squeezing to 16x16 smeared props like the bookshelf
and crates, so the atlases are now 8x8 of 32x32 tiles (256x256). Script-drawn tiles are doubled to match.
OverworldTiles.ART_SIZE = 32 is the TileSet tile size; MapView scales the layer by 0.5, so the grid, movement,
collision and events still count 16-pixel cells. Indoor wall tops (interior_wall, interior_wall#1) stay script-drawn
because the painted ones were wall fronts and stacked into bands on tall walls (KEEP_SCRIPT in the importer).

Known: a few sheets show faint seams (Port City water, Hexforge floor edges); re-generate those tiles if they bother.

---

## 2026-12-05 — hx_ story scenes wired into the built maps

New dialogue command `include` (runner, validator, slice audit). 27 hx_ scenes now play: the e-waste starter and
Kevin's reply-all (manager_starter), Marge on 3-2-1, the W.T. tape label, a Route 1 Phisher (new trainer
phisher_rhett), the Route 2 and Dead Zone "bad signal" triggers, Kevin at the trouble spots (Dead Zone, Basement,
Power Plant), the Hexforge manual, Restorephant knowing W.T.'s handwriting, the staging server (commit history +
first fresh note), a Forgeling that glitches and flees (uncatchable, flees after 2 turns), the first ERR::FANBAT
fight, the cleaning tutorial, Kevin cleared, cert talks (Dana, Ping, Devi, Rolf, Kalb + the patch memo). **Cron is
gone**: Ransom takes Sudofox and Vance Lockwood of SkyVault shows up with the CISO-approved contract; Clondor checks you
and shows the off-site copy. 18 scenes wait (tests/test_story_wiring.gd): 12 for unbuilt areas, 6 duplicate built
scenes. Known: test_act2's Patch Town email test fails when run alone (also before this change); passes in the suite.

---

## 2026-12-05 — hx_ story dialogue written (7 acts)

All 45 `data/dialogue/hx_*.json` placeholders now have finished scenes, following docs/story-agent-prompt.md: same ids,
same flags (`pyrewall_restored`, `postgame`; `hx_a4_first_err` also sets `corruption_revealed`,
`hx_a5_sudofox_stolen` sets `sudofox_taken`). No "corruption", ERR:: or Ransom before the Power Plant; SkyVault first
appears as an email domain in Act 3. CISO clues planted: the empty chair at the outage all-hands (Rolf, Act 4), the
APPROVED contract (Act 5), the delayed-patch memo (Kalb, Act 6), the SKYVAULT CONTRACTOR badge (Act 7). Ransom, not
Cron, takes Sudofox. Still **not wired to maps**: the built scenes (Cron, `cron_takes_sudofox`, `clondor_flees`) play
until they are swapped. Open: names for the Data, Mobile and AI leads ("Data Lead" etc.), the CISO's name.

---

## 2026-12-04 — Title screen restyled to match the game

Brandon: "enhance the title page to fit the style of the game now". The title still had the 2026-11-11 neon look
(soft glows, circuit traces, floating bits, a CSS-style perspective floor), which no other screen uses. It now
stands on the battle screen's "Server Floor":
- Backdrop: the battle's `BattleArena`, laid out for 1280x720 (horizon 440): rack wall with blinking LEDs behind
  the logo, horizon trim, grid floor, and one wild-orange socket pad that Pyrewall stands on (new
  `show_host_pad` flag). The radial-gradient background shader, traces, bits, rings and soft shadow are gone.
- Logo: white with a host-cyan border and a solid black drop shadow (the glitch stays). Tagline in a
  zone-tag panel (Silkscreen).
- Legendary card: a battle status card (3 px orange border, 6 px black shadow, LEGENDARY / SECURE tags).
- Menu: battle command buttons (host-filled when selected, ">" caret). PRESS START keeps its blink, hard shadow.
- Boot log: a terminal window like the battle console (`hexforge@title ~/boot.log`, TTY0).
CRT overlay, bob, embers and the animated Pyrewall stay. Suite 462/462.

---

## 2026-12-04 — New art: Spoofish (No. 091), Pyrewall battle / title / overworld

Brandon dropped art in Cryptleech/, Pyrewall/ and Spoofish/. Renamed to the pipeline's names (approved):
- Cryptleech's file was byte-identical to `cryptleech_gpt_v1.png` already in 05-Cryptleech: removed, sheet unchanged.
- `00-Pyrewall/pyrewall_gpt_v1.png` (6x2) replaces the old pixel-map battle sheet (15 colors, back views face the foe).
- `08-Singles/spoofish_gpt_v1.png`: **Spoofish**, No. 091, Malware/Mobile (Brandon's pick), cuttlefish spoofer.
  Five new moves (Fake Badge, Caller ID, Lookalike, Color Shift, Zero-Day). Rare in the Abandoned Data Center
  (21-23) and SecOps Fortress (31-33); replaces Spigeon on Zed's Data Center team, as the story outline says.
- Pyrewall's two extra images, "used for what they're made for" (Brandon):
  - `pyrewall_title.png` → the title hero, animated: `tools/art_import/import_legendary_art.py title` makes a
    120x120 sprite (drawn at 2.5x) plus an animation map. Wing-window fires flicker, the padlock and tail keyholes
    pulse, the eye blinks (painted with the lid color). Title sprites can be an image or the old pixel map.
  - `pyrewall_overworld.png` (idle, idle, wings opening) → `import_legendary_art.py overworld`, 4 frames of 40x32.
    New `legendary` map event: idles, spreads its wings when you press A, then a wild battle; caught or beaten
    sets its flag and it's gone. Pyrewall waits at the end of the Port 443 pier, Lv70, once `postgame` is set
    (the Act 7 epilogue placeholder sets it). Story outline: "Post-game, rebuilt at Port 443".
Not done: ERR::PYREWALL at the forge (Act 5) needs the story written first. Suite 461/461.

---

## 2026-12-04 — First Department: no grinding needed, still a fight

Brandon: "The first department is still quite hard unless you grind." `tools/balance/run.gd` plays the real road
(starter, Kevin, a Lv4 Cablesnake, Route 1, every trainer in order, first try only, no items, a button-mashing
player). Before: Tech Theo won 0/30 on every path, Dana 0/30 for Chipmunk and Glowbit. The old test assumed a Lv12
starter with a Lv10 Cablesnake and Lv9 Ramster at Dana; a non-grinder really has Lv11 and a Lv5 Cablesnake. Causes and fixes:
- Cablesnake (and Patchviper) were on the "slow" EXP curve, so Route 1's Hardware counter never caught up: now
  medium_slow like the starters.
- Route 1 stopped at Lv6, Patch Town starts at Lv9: Ian 4/6, Sam 5/6, Jo 6/7 (two Forgelings each) give the EXP.
- Only Pingo could hit Hardware hard: Chipmunk learns Cable Chew (Network, special) and Glowbit learns Flicker
  (Power, special, goes first) at Lv8. Starter lines only; the upgrades keep them, trainer Munkboards and
  Scriptflies don't get them.
- Dana's Servurtle stacked Shell Rack and Hot Swap at Lv13: Hot Swap moved to Lv16.
- Tech Theo's Lv10 Dustbunny finished whoever beat his Fanbat: now Fanbat 8, Dustbunny 9. Tech Tina got a
  Dustbunny 9 so she isn't a pushover after the new coverage moves.
- Default movesets keep an own-type attack (a coverage move can't push Heatsink Slam out of a trainer's Chipmunk).
After (10 wild fights): every Route 1 fight 28-30/30; Theo 8-21, Tina 14-28, Dana 21 / 27 / 14 of 30 for
Chipmunk / Pingo / Glowbit. Glowbit stays the hardest path on purpose (a Hardware Department).
`tests/test_early_balance.gd › test_the_road_to_dana_needs_no_grinding` pins floor 6/30 and ceiling 26/30. Suite 453/453.

---

## 2026-11-27 — Eleven more Forgelings (Nos. 080–090)

Source art sorted into `08-Singles` (Cryptleech, Tracktick) and `29-Cuckling` … `32-Wigglog`. Brandon kept the
stage names: Cuckling → Cuckoload (Lv 27), Hashling → Crocksum (Lv 22) → Saltigator (Lv 40), Ratkit → Ratmin (Lv 25),
Wigglog → Flylogger (Lv 24). This batch is the malware side of IT: cryptojacking, tracking cookies, trojans, remote
access tools and keyloggers, plus a hash/checksum/salt line on the defending side. Malware (was 5 species) and Software
(was 7) get most of it. All 11 imported (6x2), polished to 15 colors, back views already face the foe (no flips).
30 new moves (273 total), each line its own, no shared animations; Backdoor and Stack Trace were taken, so Ratkit
learns Prop Open and Wigglog learns Error Spew.

Encounters: all post-demo. Basement (Wigglog, Ratkit), DevOps Heights (Cuckling, Tracktick, Hashling), Abandoned Data
Center (Ratkit, Wigglog, Cryptleech), Power Plant (Cryptleech; Flylogger, Crocksum very rare), Cloud Summit
(Tracktick; Cuckoload, Ratmin very rare), SecOps Fortress (Hashling, Cuckling). Saltigator only comes from upgrading.
Suite 450/450.

---

## 2026-11-26 — Eighteen more Forgelings (Nos. 062–079)

Source art sorted into `08-Singles` (Badgerpot, Bowersort, Cellhog, Doublesting, Logster, Mantarray, Meerstat) and
`24-Beavbit` … `28-Pupkey`. Brandon kept the stage names: Beavbit → Beavbyte (Lv 25), Lockling → Pangolock (Lv 30),
Nutcache → Hoarddrive (Lv 26), Nymphscan → Quarantis (Lv 28), Pupkey → Keyberman (Lv 20) → Authound (Lv 36).
Types lean on the thin ones: Security (was 2 species), Data and Software. All 18 imported, polished to 15 colors,
back views already face the foe (no flips). 55 new moves (243 total), each line its own, no shared animations.

Encounters: all post-demo. Basement (Logster, Cellhog, Nutcache), DevOps Heights (Meerstat, Beavbit, Pupkey,
Nymphscan), Abandoned Data Center (Nutcache, Mantarray, Lockling), Power Plant (Beavbit, Doublesting, Beavbyte very
rare), Cloud Summit (Bowersort, Meerstat, Mantarray, Hoarddrive very rare), SecOps Fortress (Badgerpot, Doublesting,
Lockling; Pangolock, Keyberman, Quarantis very rare). Authound only comes from upgrading. Magpipe waits on a redraw.
Suite 449/449.

---

## 2026-11-26 — Ten new Forgelings (Nos. 052–061) and zone rarity

Brandon moved the source art to `art_src/forgelings/` and added six folders of sheets (UUID file names). Organized
into the usual `<NN-Line>/<id>_gpt_v<stage>.png`: Fogfrog and Saasgull in `08-Singles`, then `20-Llambda`,
`21-Pufflet`, `22-Synclet`, `23-Ternlet`. Stage-2 names are proposals: Serverllama, Bufferfish, Monarchive, Migratern.
All ten imported (6x2), polished to 15 colors, facing matches the roster (no flips). 28 new moves (188 total).

Zone rarity: encounter slots now use `"rarity"`: common / uncommon / rare / very_rare (weights 40/15/4/1 in
`balance.json › encounter_rarity`). Acts 1–2 zones have one or two commons and no upgraded forms; Route 1 dropped from
9 species to 6 (Antsistor moved to Route 2 as very rare; Dillodisk and Pasteslug moved later). The new Forgelings all
live after the demo (Basement onward), and wild upgraded forms are very rare. Rules in tests/test_encounter_rarity.gd.
Suite 448/448.

---

## 2026-11-15 — Creatures renamed: Hexforged → Forgelings

Brandon (playing on his phone): "Wild Hexforged hide in tangled cables" didn't flow. The game stays HEXFORGED; the
creatures are **Forgelings** (one Forgeling, many Forgelings). Every player-facing use was swapped by context
(singular after a / another / which / that / each / every / any / my / own / "the active"; plural otherwise; possessive
"Forgeling's"), then the misses fixed by hand. The Hexforge (the machine), /dev/hexforge and hexforge@field keep their
names. Updated: UI strings, dialogue, items, trainers, tests, CLAUDE.md, README, design.md, data-format.md, the GDD's
vocabulary (with a note), the gap report and art-prompt docs. Trademark lines now name HEXFORGED (and Forgeling).
Suite 368/368.

---

## 2026-11-15 — Realigned to the GDD (Master Prompt v2)

docs/gdd.md is the source of truth (CLAUDE.md says so). Step 1 gap report: docs/gdd-gap-report.md (15 conflicts,
demo backlog D1–D10, post-demo list). Brandon's answers: follow the GDD for the world, rewrite the built Act 1–2 beats
now, list expansion creatures as pending demo candidates, keep the EXECUTE / STACK / INVENTORY / DISCONNECT menu.

- **Docs** (13c77fb): design.md story → summary pointing to gdd.md §4; GDD region order; tagline CATCH · CLEAN ·
  RESTORE (PENDING_APPROVAL, data/title_screen.json only); CLAUDE.md: GDD required, 5 lore rules, input rule.
- **Story** (02d3ef9): Act 1 ends on a petty phishing email (no -R); Port 443 only flickers ("bad signal"), Pyrewall
  stays up, Port City Help Desk closed for rewiring, Zed gone from Port City, Kevin at trouble spots. hx_ stubs for
  the 7 acts (19 areas, TODO) incl. the 3-2-1 ticket, first old tape label, first fresh note.
- **World order** (8512618): Route 1 → Patch Town → Route 2 → Wi-Fi Dead Zone → Port City; Dead Zone at Act 2 levels.
- **Corruption gate** (5c0ac5e): corruption_revealed set at the Power Plant; no corrupted_chance before it (validated);
  pocket / cleaning / CMDB status hidden until then.
- **Demo teaser** (9c660d9): after Cert 2, a glitched "???" Cablesnake you can't catch flees after 2 turns;
  demo_teaser_seen + CMDB "Status: UNKNOWN"; never corruption_revealed. DEMO_BUILD (export feature demo_build, preset
  "Web (Demo)") ends on the Thanks screen. Kalb's old end-of-demo hook removed.
- **Level cap** (607d298): data/level_caps.json [14, 20, 28, 36, 42, 48, 54, 60, 100] (TBD); EXP stops, overflow
  discarded, once-per-battle message, Overclock Chip refused. Cert order: Data 5, Security 6.
- **Upgrade triggers** (c48c0d9): level, item, flag, cert (+ sync). 21 upgrade steps waiting for decisions
  (listed in docs/data-format.md).
- **Demo roster** (7c94b34): species demo field (001–025 true); Acts 1–2 tables checked; 12 pending candidates in
  data/demo_roster.json.
- **Input** (070f1e6): all screens work with keyboard + controller; touch through the touch layer; Summary pages flip
  with a tap; coverage test. Mouse-only gaps in the gap report (D9).
- Tests: test_demo_teaser, test_level_cap, test_upgrade_triggers, test_demo_roster, gate tests in test_corruption.
  Suite 368/368.

**Open decisions (Brandon):** 1 final tagline; 2 [SYSADMIN_NAME], [RANSOM_LEADER], [VENDOR_NAME], [INSIDER]; 3 level
cap numbers; 4 upgrade triggers per species; 5 which of the 12 candidates join the demo roster; 6 clean Pyrewall timing,
corrupted starters for Ransom trainers; 7 corrupted stat mods and post-Power Plant corrupted_chance; 8 code/ID rename;
9 trademark check. Also: Q5 (Dept 1 "cable-routing gym"?) and updating the GDD's battle menu line to EXECUTE etc.

---

## 2026-11-15 — HEXFORGED: rename, new story, Infected status, corrupted Hexforged

From Brandon's master prompt ("HEXFORGED — rename + story + corrupted creatures"). Six commits:
- **Rename** (a8250f8): player-facing DAEMONS → HEXFORGED, creatures → Hexforged. Title logo, boot text
  ("mounting /dev/hexforge … OK", "179 entities indexed"), battle button STACK, console bar hexforge@field, every
  UI string, dialogue, items, credits, feedback page, app name. Desktop saves/settings copied once from the old
  "Daemons" user folder. Code-level leftovers listed in docs/rename-leftovers.md (pending decision 6).
- **Story** (a0d6bec): docs/design.md "Story" replaced (lore rules, backstory, Port 443 backdoor, Acts 1–5,
  post-game). Breeding/growing-up wording removed from 6 CMDB entries (Mainmunk, Servurtle, Transistant, Siliqueen,
  Calfiber, Orcable), the design doc's upgrade rule and concept table, and 4 art-prompt files. Dialogue stubs:
  data/dialogue/hx_*.json (12 areas, TODO / TODO PENDING_APPROVAL), not wired to maps. Old story docs superseded.
- **Status rename** (c079e55): Corrupted → Infected (INF tag, "got Infected!"). Save v4 migrates it.
- **Corrupted system** (e0ffc50): is_corrupted, species `corrupted` blocks, corrupted_chance, Malware second type,
  ×1.10 throughput / ×0.90 encryption, ERR:: names, Bag > QUARANTINED, Help Desk clean_quarantined, CMDB
  COMPROMISED/Recovered, shared CleanEffect (scripts/ui/clean_effect.gd), placeholder corrupted sprites in code.
- **Tests** (adcd2dc): tests/test_corruption.gd, 12 tests. Suite 347/347.

**Species that need real corrupted art** (front-only, 6 frames, 384x64, assets/sprites/hexforged/corrupted/<id>_front.png):
Pyrewall, Cablesnake, Floppit, Dustbunny, Fanbat, Ramster, Servurtle. Later, once they exist: Captchat (023),
Cumulonimbyte (025). Starters only if decision 5 says yes. Wild species with no corrupted block yet (add a block +
art if they should be corruptible): Antsistor, Armadrive, Calfiber, Clawptop, Coolapotamus, Coolippo, Deskclaw,
Dillodisk, Hummodem, Jellyband, Meshpider, Murmuroute, Pasteslug, Patchviper, Pixelsier, Proxferret, Proxkit,
Spinode, Storkache, Tieweaver, Transistant.

**Balancing defaults to review:** corrupted_chance Route 2 .25, Port City .35, Basement .4, Data Center .5, Power
Plant .5, Cloud Summit .4, SecOps .3; 0 before Patch Town. Stat mods ×1.10 / ×0.90.

**Open decisions (Brandon):** 1 [RANSOM_LEADER] (the sysadmin, or a separate villain); 2 [SYSADMIN_NAME];
3 backup trio beats; 4 when clean Pyrewall is catchable; 5 corrupted starters; 6 code/ID rename (DMN- → HXF-,
classes, files); 7 balancing numbers; 8 trademark check on "Hexforged". Also raised: the new act list puts the Wi-Fi
Dead Zone in Act 2 but the map has it between Route 1 and Patch Town; the demo was "Acts 1–3" (old acts, through
SecOps) and the new Acts 1–3 end at the Abandoned Data Center; the built maps still play the old story (Cron,
Marge, Pizza Friday) until the hx_ stubs are written and wired in.

---

## 2026-11-15 — Department challenges: five different trials, harder each time; Kevin rewrite

- Brandon: the department puzzles were all "flip the right two of three switches". Now each is its own mechanic:
  Desktop Support ticket triage → Networking packet lanes → DevOps pipeline order → Facilities power budget in
  the dark → SecOps stealth past turning cameras + log forensics. Table in docs/data-format.md.
- Engine: `choose` multi-answer step, counters (`if_var`, `add_var`, `set_var`, `{var:x}` in text), `clear_flags`,
  `send_player` (queued until the event finishes, so the sign isn't freed mid-await), lane tiles (`slide_*`, a ride
  can't loop between opposing lanes), `camera` events, `dark_until_flag` maps. New tiles: 4 lanes, terminal,
  breaker panel. Validator + slice audit know all of it.
- Puzzles were checked by small solvers while designing (lane maze seed 5985: 16 moves, no traps; SecOps: 18 moves
  to the console, 46 with all three logs). tests/test_departments.gd re-checks both from the real map data.
- The corner control hint hides while the area banner is showing (they overlapped).
- Kevin rewritten as an obnoxious know-it-all (all 39 lines). Suite 329/329.

---

## 2026-11-15 — Your phone: menu + Maps app; balance round 2; four new Daemons

- **Phone** (`scripts/ui/phone.gd`, class Phone): the menu button opens your work phone instead of the side menu.
  Home screen = 3x3 app grid (MAPS, CMDB, STACK, BAG, ID CARD, SAVE, CONTROLS, SETTINGS, FEEDBACK, + DEBUG in
  debug builds), status bar (clock, signal bars that drop in the Wi-Fi Dead Zone, battery), current place name.
  FieldMenus.open_pause(app) runs the app loop; open_pause("MAP") is the new `map` action (M / View / Select / -),
  and closing Maps from there puts the phone away.
- **Maps app:** the phone turns sideways; Root Valley drawn as a circuit board from `data/region_map.json`
  (towns = chips, routes = vias, wild areas = green pads, dungeons = red, HQ Tower = locked chip once
  `hq_traced`). Visited places are named, places next to them show as ???, the rest are hidden. You-are-here
  ring pulses; arrows move a cursor between shown places; the bottom bar names the place and describes it.
- **Visited places:** `GameState.visited` (place ids), set on every map load via `DataRegistry.region_of()`,
  saved. Older saves count the road from Onboarding Town to where you saved.
- `region_map.json` validated (kinds, coordinates, links, label_at, each map in one place); a test checks every
  map in data/maps is on the valley map. Control hint now "Space PHONE  M MAP  Z TALK". tests/test_phone.gd.
- Balance round 2 (damage curve + Uptime bonus in balance.json, one-hit-KO test) and Hummodem / Jellyband /
  Murmuroute / Storkache (#048–#051) also landed today; see the vault devlog. Suite 326/326.

---

## 2026-11-14 — Player feedback pass: balance, moves, shop, controls

- **Early-game balance** (first real player report: ~10 min of grinding). Cause: starters only knew Bump until
  Lv7, and the first trainer's Dustbunny resists it (Intern Ian beat a Lv6 starter 60/60). Starters now learn
  their own-type move at Lv5. Early trainers retuned (Kevin 1: Lv4; Ian 3/4; Sam 4/4; Jo 4/4; Hal 6/7;
  Theo 9/9; Tina 10; Dana 11/12). `tests/test_early_balance.gd` simulates every early fight on all three starter
  paths and fails if one becomes a wall.
- **`data/balance.json`**: `exp_divisor` 6 (was a hard-coded 7, ~17% faster levels), `trainer_exp_bonus` 1.5,
  `starting_credits` 3000, `loss_penalty` (blacking out costs 10% of credits, capped at 300 + 300 per cert; was 50%).
- **Moves:** learning a 5th move shows its details and a list of your 4 + KEEP MY MOVES; replacing/skipping asks
  again with the cursor on NO (it used to open on YES and slot 1, so mashing A wiped slot 1). New
  **STACK > MOVES**: details, reorder, and re-install anything learned before. Overclock Chip asks instead of
  dropping the move.
- **Shop:** item descriptions were hidden under the clerk's text box; it now closes while browsing. Descriptions
  lead with the effect. Cheaper essentials (Coffee 150, Energy Drink 450, Hard Reboot 900, Thumb Drive 150,
  Encrypted Key 450, Hardware Token 900, Firewall Rule 300, Ctrl+Z 400, Pizza Friday 2000).
- **Controls help:** overworld corner tag ("Space MENU  Z TALK", per input type, off on touch, toggle in Options),
  pause > CONTROLS page, title says PRESS ENTER on keyboard.
- Suite 316/316.

---

## 2026-11-14 — In-game Feedback (private issues, captcha)

- **Pause menu → FEEDBACK:** pick BUG / IDEA / OTHER, write up to 2000 characters (keyboard, or the on-screen
  letter grid with a gamepad/touch; Ctrl/Cmd+Enter or SEND to finish, Esc backs out), see what's attached, send.
- **Relay, not a token in the game:** `services/feedback-worker/` (Cloudflare Worker). The game posts a draft;
  the player's browser opens a confirm page with a Cloudflare Turnstile check; only then is an issue filed in the
  **private** repo `AGD3SIGN/daemons-feedback` (labels: feedback, the category, platform:X). 5 drafts/hour per IP,
  unconfirmed drafts expire after an hour. Message is fenced on the issue so links/@mentions can't render.
- **Attached context (nothing personal):** version, build, platform, map + x/y, play minutes, certs, Daemon count,
  language. The game only ever opens its own relay's `/confirm/` links.
- **Offline:** the report is kept in `user://feedback_outbox.json` (last 5) and offered again next time.
- **Claude Code:** `.claude/settings.json` SessionStart hook runs `tools/feedback/feedback_report.sh`, which lists
  open reports from the private repo at the start of every session.
- Config in `data/feedback.json` (`endpoint` stays empty until the Worker is deployed; the menu then says it
  isn't set up). One-time account setup: `services/feedback-worker/README.md`.
- Tests: `tests/test_feedback.gd` (12) and `services/feedback-worker/test/` (8, `npm test`). Suite 303/303.

**Next:** deploy the Worker (your Cloudflare/GitHub steps), set the endpoint, then the player-feedback fixes.

---

## 2026-11-13 — Act 3: Power Plant, Cloud Summit, SecOps Fortress

- **DevOps Heights → Power Plant:** Facilities lets you east once you have the Software Cert.
- **Power Plant** (Overheat battles, dim tint): Ransom wired a crypto-miner into the main bus. Beat Phisher Phelix,
  unplug the rig, and the brownout ends; the Facilities Department door unlocks (barrier on `miner_unplugged`).
  Working Help Desk (laptop-powered since the quarantine). Trainers Lineman Leo, Phisher Phanie. Wild Lv 24-28.
- **Facilities Department** (Department 4): breaker puzzle (MAIN + COOLING on, OVERCLOCK off), Electrician Ella,
  HVAC Hank, **Department Head Rolf** (smart AI: Fanbat 32, Meshpider 33, Siliqueen 34, Coolapotamus 35) →
  Facilities Cert. Mentions Uptimus sleeping under the plant (post-game hook).
- **Cloud Summit** (switchback trail, light tint): **Kevin fights beside you now** (no rival battle; he holds the
  trail). Phisher Phoenix blocks the only way up. On the plateau, **Clondor** flees into the clouds from Cron's red key,
  and Cron shows you his layoff letter ("22 years") and tells you to ask Marge about Fridays. Wild Lv 28-31.
- **SecOps Fortress:** the Department door opens only after the sentry's 4-question **phishing quiz** (r00tvalley
  link, gift-card "Marge" text, parking-lot USB: no; your own bookmarked portal: yes). Working Help Desk.
- **SecOps Department** (Department 5): access-control puzzle (MFA + audit logging on, guest badges off), Pen Tester
  Petra, Blue Team Bo, **Major Kalb** (smart AI: Armadrive 38, Scriptfly 37, Siliqueen 40, Crabinet 41) → Security
  Cert, then she traces Ransom to **HQ Tower** (`hq_traced`). The east road to Act 4 is locked (new demo end).
- **Placeholder teams:** there is no Power, Cloud or Security Daemon art yet, so Rolf, Kalb and the wild tables use
  Hardware/Network Daemons (and Kalb a Scriptfly to cover Network-heavy teams). Swap when that art exists.
- **Balance** (`test_rolf_and_kalb_are_beatable_on_every_path`): at the ace's level, Rolf 11 / 54 / 9 and Kalb
  33 / 33 / 28 wins out of 60 (Munkboard / Pengwan / Scriptfly paths); 2 levels above, Rolf 22 / 60 / 28, Kalb 36 / 47 / 43.
  Their aces are 35 and 41 (outline said 32 / 38; their teams were too weak at those levels).
- Test helper: `Overworld.auto_choice` can be an Array of answers in order (used for the quiz).
- Tests: 291/291. Slice audit: 0 problems, 24/24 maps reachable.

## 2026-11-13 — Act 2 part 2: The Basement, DevOps Heights, Abandoned Data Center (Act 2 complete)

- **Port City → The Basement:** the Facilities guard lets you east once you have the Networking Cert.
- **The Basement** (dark dungeon, server-rack maze): Phishers Phoebe and Phineas, **Exploit Kit Brute** guarding the
  tape library (Lv 18-19). After him, **Restorephant** reveals itself guarding the last tapes, and the archivist gives
  you the **Legacy Driver** (Floppit → Ziphare is now reachable in normal play). Wild Lv 15-18.
- **DevOps Heights:** town with a working Help Desk (heal + shop incl. Pizza Friday), Scrum Master Sid, Kevin's third
  battle (Lv 21-23) and his confession: he got phished, Ransom used his password; he turned on MFA "for everything".
  North road to the Data Center; the east road to the Power Plant is closed (the new end of the demo).
- **DevOps Department** (Department 3): pipeline puzzle (BUILD + TESTS on, FRIDAY DEPLOY off), QA Tess, SRE Raj,
  **Department Head Devi** (Pixelsier 23, Glowbit 23, Scriptfly 26) → Software Cert.
  - Placeholder team: the only Software Daemons with art are the Glowbit starter line. Swap in Threadling / Lintbug
    lines when their art exists.
  - Balance (`test_devi_is_beatable_around_level_26`, team = starter + Spigeon + Dillodisk): Lv 26 wins 60 / 35 / 57
    of 60 (Munkboard / Pengwan / Scriptfly paths).
- **Abandoned Data Center** (Overheat battles, dark): two cooling units open the overheat-locked door, Phishers Pam
  and Paolo, **Brute** again (Lv 24-26), **Zed** (Proxferret, Spigeon, Meshpider 25-27). Then **Cron** appears, takes
  **Sudofox** in a red Quarantine Key, every Help Desk shows the ransom note, and **Marge** calls: "it needs Friday".
  Flag `sudofox_taken`; the DevOps Help Desk reacts to it.
- Placeholder looks (no art): Brute, Zed, Cron, Ping, Devi, the two Facilities guards, the Route 2 lineworker.
- Tests: 284/284. Slice audit: 0 problems, 17/17 maps reachable.

## 2026-11-13 — Act 1 polish + Act 2 part 1: Route 2, Port City, Networking Department

- **Marge:** the Manager introduces herself by name; her dialogue speaker is "Marge".
- **The "-R" email** (end of Act 1): leaving Patch Town through the opened gate, every phone buzzes with
  "YOUR FILES HAVE BEEN QUARANTINED. -R" and Kevin replies-all about his yogurt. Replaces the old demo-end trigger;
  the north exit now leads to Route 2.
- **Route 2: Under Construction** (30x32): winding path, 4 cable-tangle patches, wild Lv 9-12 (Spinode, Cablesnake,
  Spigeon, Tieweaver, Dillodisk, Proxkit), trainers Lineworker Lou, Gamer Gabe, Phisher Phyllis (Lv 11-12).
- **Port City** (36x30, Coolant Loop battles): harbor, Dock 1 and the one-lane Port 443 dock.
  - Arrival cutscene; the Help Desk is encrypted ("-R" screen), a pop-up Help Desk + Supply Closet in a shipping
    container heals and becomes your last Help Desk.
  - Kevin's second battle on the docks (picks the upgraded starter that beats yours: Lv 16 + Spigeon 14 + Cablesnake 15).
  - **Port 443:** Zed shows up, Pyrewall's beacon goes dark, every harbor light goes out (flag `pyrewall_offline`);
    the Port 443 sign, the dockworker and Kevin react afterwards.
  - Phisher Phil (Lv 14) on the promenade; wild Lv 12-14 (Calfiber, Proxkit, Cablesnake, Spinode, Tieweaver).
  - East gate to The Basement: closed for maintenance; the new "end of the demo" point.
- **Networking Department** (Department 2): VLAN switch puzzle (trunks B + C on, guest switch A off), Net Admin Nia,
  Packet Pat (Lv 16-17), **Department Head Ping** (Spinode 16, Proxkit 17, Calfiber 19) → Networking Cert.
  - Balance: Orcable at 19-20 walled the Hardware and Network starter paths (0/60 wins), so Ping's ace is Calfiber.
    New `test_ping_is_beatable_around_level_20`: Lv 19 team wins 12 / 11 / 60 of 60 (Munkboard / Pengwan /
    Scriptfly paths), Lv 21 wins 39 / 50 / 60.
- Placeholder looks (no art yet): Ping Okoro, Zed, the Basement guard, the Route 2 lineworker NPC.
- Tests: 276/276 (new tests/test_act2.gd). Slice audit: 0 problems, 12/12 maps reachable.

## 2026-11-13 — Story outline approved

- docs/story-outline.md signed off with every recommendation: the 3-2-1 trio; Pyrewall breached at Port 443 in
  Act 2 and caught post-game; Ransom's leader **Cron**; the Manager **Marge**; department heads 2–8 as proposed;
  finale = Cron in HQ Tower, then the C-Suite + The Board as the "Annual Performance Review"; new towns Lakeside
  Labs (Data) and Signal Ridge (Mobile); back-to-back fights instead of double battles for now; Sudofox is given to
  you at the ending.
- Nothing built from it yet. Next: Act 1's closing beat and the in-game names, then Act 2 (Route 2, Port City).

## 2026-11-13 — Controller pass (desktop, web and app)

- Every gameplay action already had a gamepad binding (A/B/Start/X, D-pad and left stick); now a test checks it.
- New Game name entry: an on-screen letter grid (A-Z, 0-9, SPC, DEL, OK) under the text field, so a pad (or mouse,
  or touch) can enter a name; with a pad the cursor starts on the grid, and B backs out to the preset list (it used
  to need a keyboard, so a pad player who chose TYPE NAME was stuck).
- Battle buttons: number-key hints [1]-[4] only show on a keyboard; BACK shows the current pad's button ([B],
  [CIRCLE], [A] on Switch) and nothing on touch.
- Tests drive the battle menu and the name grid with simulated gamepad buttons. 267/267.
- Browsers only expose a controller after a button is pressed on that page (browser rule); noted in the README.

## 2026-11-13 — Battle scene rebuilt: the "Server Floor" arena (Brandon's Battle Scene spec)

- Replaced the grass-field battle with a dark data center: server racks with flickering LEDs, a glowing
  raised-floor grid, horizon trim and two socket pads (wild = orange, host = cyan), all drawn in code.
- The battle draws in a 960x640 frame scaled by whole numbers of physical pixels (1x on 1280x720, 2x on 1440p,
  3x on 4K; fractional below 960x640); the arena fills the rest of wider screens.
- Process-card status panels (WILD/UNVERIFIED or HOSTILE, HOST), 20-segment UP bars that drain a segment at a time,
  a terminal console ("daemon@field ~/encounter.log", > prompt, block cursor, pixel continue arrow) and the
  EXECUTE / DAEMONS / INVENTORY / DISCONNECT command panel with key hints and a man line. Number keys 1-4
  (new input actions quick_1..quick_4) jump to commands and moves.
- Zones per map (`"battle_zone"`): Server Floor (Onboarding Town, Route 1, Patch Town), Coolant Loop (Wi-Fi Dead
  Zone), Overheat (Department 1).
- Fonts: Pixelify Sans and Silkscreen added (OFL, google/fonts), with VT323.
- Spec saved as docs/battle-scene-spec.md, with what differs and why. Tests: 263/263.

## 2026-11-13 — Network expansion part 1 (7 Daemons) + art folders tidied

- New species (all Network): Spinode → Meshpider (Lv 18) → Arachnet (Lv 34), Nos. 041–043; Calfiber → Orcable
  (Lv 30), 044–045; Proxkit → Proxferret (Lv 24), 046–047. Stats and levels are placeholders for balancing.
- 5 new moves: Web Mesh (sharply lowers Bandwidth), World Wide Web (95, may Throttle), Fiber Spout (55, may lower
  Hardening), Undersea Cable (85 physical), Proxy Tunnel (60 physical, raises evasion).
- Spinode is wild in the Wi-Fi Dead Zone (Lv 5–7, weight 12). Calfiber and Proxkit are Port City Daemons in the
  roster, so they wait for that area.
- Source art: `art_src/daemons/13-Spinode`, `14-Calfiber`, `15-Proxkit`. Duplicate Pixelsier/Pasteslug/Tieweaver
  folders removed (same files as `08-Singles`). Imported one by one and polished to 15 colors.
- `art_src/characters/` grouped into `01-Main-Cast`, `02-Help-Desk`, `03-Trainers`, `04-Townsfolk`. The 18 loose
  full-quality PNG originals from `art_src/` now sit next to their .webp as `<id>_gpt_v1.png` (the importer scans
  subfolders; the newer .webp still wins, so the game art doesn't change).
- Tests: 258/258.

## 2026-11-13 — Quarantine progress bar (SCAN / ISOLATE / ENCRYPT)

- New `CaptureMeter` (scripts/battle/ui/capture_meter.gd): a 3-segment bar under the foe's info panel while a
  Quarantine Key works. Each passed stage fills blue, then turns green; the stage where the Daemon breaks free fills
  about half way and turns red. Labels go grey (waiting) → ink (working) → green / red. Text is drawn in `_draw`
  so it stays centered with the 8 px pixel font.
- Replaces the old key-wobble animation (the key's light now blinks as each stage fills). Hidden after the
  catch or break-free text.
- Tests: meter states/colors/layout (clear of the foe and its info panel) and "all 3 green" after a Root Key catch.
  257/257.

## 2026-11-13 — Our own numbers, text and terms (distance from the classic formulas)

- **Stats:** Build Quality 0–15 (was 0–31), Experience Logs 64 per stat / 192 total (was 252/510), 21 Config Profiles at
  +10%/−5% (was 25 at ±10%; the 4 duplicate neutral profiles are gone, "balanced" stays).
  core = (2×Base + 2×BQ + Logs/2) × L/100; Uptime = core + L + 12; others = (core + 6) × profile.
- **Damage:** Power × Atk × (L + 10) / (Def × 120) + 2; crit 1.5 at 1 in 20 (was 1 in 16); random 0.88–1.00;
  native-type bonus 1.35 (was 1.5). Tuned so the Dana balance test matches the old numbers
  (Lv12: Chipmunk path 21/60, Pingo 55/60, Glowbit 10/60; before: 22, 59, 8). Smart AI's self-boost score 110 -> 100
  so an attack still beats it after the bonus change.
- **Quarantine:** chance = catch rate/255 × key × status (1.8 / 1.4) × (1 − 0.75 × Uptime/Max), run as 3 stages
  (Scanning, Isolating, Encrypting), each at chance^(1/3). Was the 4-shake check formula.
- **Battle text:** replaced stock lines ("What will X do?", "But it failed!", "It doesn't affect X...", rose/sharply/
  fell/harshly fell, "can't go any higher") with our own ("X is awaiting input.", "It returned an error!", ...).
- **PP is now "Cycles"** everywhere players see it (CYC 20/25). The data field is still `max_pp`.
- **Saves:** version 3. Version-2 saves convert on load (Build Quality halved, Logs scaled by 64/252).
- **Public design doc:** the term table that mapped to another franchise is now our own glossary; "GBA" wording
  replaced with "early-2000s handheld-style" in README, CLAUDE.md and design.md.
- Still classic-shaped (mechanics, not copied text): EXP curves (`growth_rate.gd`), EXP yield, run odds, stat stages.
- Tests: 256/256.

## 2026-11-13 — CMDB numbers follow the master roster

- species.json gets a `number` field (master roster, Nos. 000–178) and is sorted by it. The CMDB list, the CMDB
  record (now "ASSET DMN-028") and the title card read it via `DataRegistry.cmdb_number(id)` instead of the file
  position. Validator: whole number 0–999, no duplicates.
- Renumbered: Pyrewall 000; Cablesnake/Patchviper 014–015; Floppit line 016–018; Dustbunny 019; Fanbat 020;
  Ramster 021; Servurtle 022; Hardware expansion 028–040. 023–027 are reserved for Captchat, Phishgill,
  Cumulonimbyte, Hallucinaut and Uptimus.
- Pyrewall is now Security/Hardware, a golden pheasant (CMDB category, entry, title card "Pheasant × Firewall").
- Ramster and Servurtle stay Hardware: Brandon decided 2026-11-13 (the roster had proposed Data/Security; Dana's
  Hardware department uses both). Evolution levels stay as placeholders.
- Daemon Lab opens on No. 000 (Pyrewall) now. Tests: 255/255.

## 2026-11-12 — Hardware expansion: 13 new Daemons

- New species (CMDB #024–#036, all Hardware; Tieweaver is Hardware/Network):
  Clawptop → Deskclaw (Lv 20) → Crabinet (Lv 38); Antsistor → Transistant (Lv 18) → Siliqueen (Lv 36);
  Coolippo → Coolapotamus (Lv 28); Dillodisk → Armadrive (Lv 26); singles Pasteslug, Pixelsier, Tieweaver.
- 12 new moves from the prompt doc's special attacks: Lid Slam, Power Cycle, Thermal Exhaust, Switch On (priority +1),
  Logic Gate, Fab Line, Coolant Spray, Thermal Flood, Spin Up, Overapply, Render, Bundle Up. Armadrive's "Defrag" reuses
  the existing move.
- Source art: `art_src/daemons/09-Clawptop`, `10-Antsistor`, `11-Coolippo`, `12-Dillodisk`, plus three new sheets in
  `08-Singles`. Imported one by one (6x2 layout) and polished to 15 colors each.
- The prompt doc numbered them 028–040; the game numbers by species.json order, so they are #024–#036.
- Wild placement (first stages only; later stages come from upgrading): Route 1 gets Antsistor (Lv 2-4, weight 15),
  Dillodisk (3-5, 10), Pasteslug (3-5, 5, rare). Wi-Fi Dead Zone gets Clawptop (5-7, 15), Coolippo (6-8, 10),
  Tieweaver (6-8, 10), Pixelsier (6-8, 5, rare). `test_encounter_tables_and_rolls` now reads the table instead of
  hard-coding Route 1's slot count and odds.
- Tests: 253/253 (new: `test_hardware_expansion_lines`).

## 2026-11-11 — Pyrewall joins the roster

- Pyrewall (phoenix x firewall) is now a real Daemon: CMDB #023, Security/Power, legendary (`"legendary": true`),
  base stat total 580, catch rate 3, slow growth, 3 Encryption logs. Learns Static Zap, Firewall Up, Heatsink Slam,
  Latency Spike, Brownout, and two new signature moves: **Burn Rule** (Security, 90, 30% Overheat) at 40 and
  **Ash Reboot** (Power, heal 50%) at 50, then Thermal Runaway at 60.
- Battle art comes from the same pixel map as the title (`tools/art_import/pixel_map_sheet.gd`), so it matches.
- Title card now shows the real CMDB number (No. 023). Not placed in the world yet (design: post-game legendary).
- Tests: 252/252. Checked in a battle at 1280x720.

---

## 2026-11-11 — New title screen (Start Screen Style Guide)

- Brandon designed a new start screen (PDF style guide, 1280x720 HTML reference): CRT boot-screen look with a
  synthwave grid floor, circuit traces with traveling pulses, floating bits, a glitching DAEMONS logo, and the
  legendary **Pyrewall** (phoenix x firewall) bobbing in the middle with rings, embers, flame flicker, core pulse
  and eye blink, a LEGENDARY card, PRESS START, and a NEW GAME · CONTINUE · OPTIONS row.
- Built in Godot as `scripts/ui/title_screen.gd` + `scripts/ui/title/` (TitleStyle constants, TitleBackdrop,
  TitleHero + shader, TitleLogo, background and CRT overlay shaders). The 1280x720 frame is scaled to fit and the
  background/floor extend on wider or taller screens instead of letterboxing. Pyrewall is drawn from the mirrored
  map in `data/title_screen.json` (one texture, per-pixel animation in a shader). The card is data-driven so
  other legendaries can rotate in.
- Menu: left/right (or up/down, stick), accept/Start, mouse hover + click, tap to select then tap again; CONTINUE
  greyed out and skipped without a save; on touch the menu stacks vertically. Options gained CRT EFFECTS and LESS
  MOTION (the browser's prefers-reduced-motion also counts).
- Bundled VT323 (OFL) next to Press Start 2P. Version tag shows the web deploy's run number.
- Tests: 250/250. Checked at 1280x720, 375x812 portrait (deck) and 812x375 landscape (touch overlay).

---

## 2026-11-09 — Phone browser layout (portrait control deck)

- Brandon's phone (portrait): the game filled the tall screen, the map was tiny in the middle and the touch
  buttons covered the text box.
- New `web/touch_deck.js`: on touch devices held upright the game is a 4:3 screen at the top and a handheld-style
  deck sits below (d-pad you can roll your thumb across, A, B, MENU, RUN toggle, light haptics on Android).
  Input reaches the game through JavaScriptBridge (`window.daemonsDeck`) as the usual actions; TouchControls
  "deck mode" hides the overlay. Web preset: head include + canvas resize policy 0.
- Checked at 375x812 in the browser: title, menu navigation and New Game all driven from the deck; landscape
  falls back to the full-screen game + overlay. Tests: 234/234.
- Landscape touch: the overworld text box now stops short of the A/B buttons (`TouchControls.reserved_right()`),
  full width with keyboard/gamepad or under the portrait deck. Tests: 235/235.
- Landscape touch d-pad is now a fixed cross (arms 44pt+ wide, arrows, pressed arm lights up) instead of a
  floating ring; directions come from its center so you can roll your thumb. The text box fits between it and
  A/B. Checked with real touch events at phone-landscape size. Tests: 237/237.

---

## 2026-11-09 — Battle intro uses battle-size character art

- Brandon: the trainers in the battle intro looked nothing like the uploaded art. They were the 16x24 walking
  frames scaled up 3x, which drops the faces and shading.
- `import_character.gd` now also writes `<id>_battle.png` (front + back at 48x72) straight from the source sheet,
  with a de-fringe step (the sources' outlines are blended into the magenta background and came out purple).
  Polished to 16 colors. `BattleScene.trainer_frame` uses it (falls back to the walking frame).
- Tests: 232/232 (every character has battle art, the intro draws it 1:1).

---

## 2026-11-08 — Battle intro, Kevin bursts in, Chipmunk faces the right way

**Done**
- Chipmunk, Munkboard, Mainmunk and Wormhole had back views drawn facing left (away from the foe). New species
  field `"art": {"flip_back": true}` mirrors the player's sprite for them.
- Trainer battle intro: you (from behind) and the opponent's character sprite slide onto the platforms, the
  intro line plays, then each trainer slides out of frame right before their Daemon comes out. Wild battles show
  only you. Trainers got `"sprite"` ids (Kevin, Theo, Tina, Dana, Intern, Sam, Jo, Hal, Pete).
- Starter cutscene: you walk up to the Manager, and after you pick, Kevin bursts through the front door and runs
  up to you. New NPC `"hidden": true` plus dialogue steps `show_npc`, `hide_npc`, and `move_npc` with
  `"to": "player"` / `"run": true` (shortest free path, then both face each other).
- The slice audit treats hidden NPCs as not there (Kevin waits on the exit mat).
- Tests: 231/231 (new: flip, trainer intro, wild intro, Kevin burst-in, Kevin hidden on later visits). Mac export
  smoke test passes; web build re-exported.

---

## 2026-11-08 — Browser (Web) build

**Done**
- `Web` export preset (no threads: works on itch.io / GitHub Pages without special headers). `tools/serve_web.sh`
  exports and serves it locally. 39 MB on disk, ~10 MB compressed download.
- Played in the browser: loads with a clean console, New Game, maps + character art, dialogue, menus, mouse
  clicks, save -> reload -> CONTINUE (IndexedDB). Walking couldn't be checked in Claude's hidden browser pane
  (2 fps there); it uses the same code as desktop.
- Fixed while testing (affects every build): the title's save header ("TIME 0:00  CERTS 0") ran past the menu box;
  menu is now 180 px, with a test that the longest header fits.
- docs/build.md: web section with itch.io upload steps. Tests: 227/227.

---

## 2026-11-08 — Fix: black screen after New Game in the Mac build

- Cause: the new NPC sprite check used `FileAccess.file_exists` on `res://assets/...png`. Exports repack images,
  so the file isn't there; the check failed and 8 of 9 maps refused to load. Tests passed (they run from the
  project). Fixed with `ResourceLoader.exists`.
- New `-- --check-data` startup option (DataRegistry checks every map, then quits) and
  `tools/smoke_test_mac_build.sh`, which runs it on the exported app. Proven: fails on the buggy build, passes
  on the fix. Added to docs/build.md as a step after every Mac export.

---

## 2026-11-08 — Overworld character art

**Done**
- Brandon's 18 ChatGPT character sheets (3 frames x 4 directions) in `art_src/characters/`.
- `tools/art_import/import_character.gd`: finds the pose grid from the gaps in the art (the poses aren't on an
  even grid; equal thirds cut through them), keys the background (shared `clear_mask` with the Daemon importer),
  one scale for all 12 frames, each anchored by its feet -> `assets/sprites/characters/<id>.png` at 16x24.
  Polished to 12 colors.
- Overworld characters now 16x24 (CLAUDE.md allows it): `CharacterSprites.place()` lifts the frame so the feet
  stay on the 16x16 tile; draw order by row (`depth()`) so lower characters stand in front.
- NPC `look.sprite` picks the art; 21 of 24 NPCs mapped (Kevin's mom, gate guard and angler still placeholders).
  The data checker rejects a sprite id with no file.
- Tests: 226/226 (importer on an off-grid sheet, NPCs use their art and stand on the tile, draw order,
  every character sheet is 48x96 with <=12 colors).

---

## 2026-11-08 — Move effects

**Done**
- Every move now has its own battle effect, defined in `data/moves.json` as `"fx"` (data-driven, like everything else).
- `scripts/battle/ui/battle_fx.gd`: 16 pixel-art effect pieces (burst, stream of packets/envelopes/code/cells, rings,
  beam, lightning bolt, rising/falling glyphs, orbit, glitch, screen flash/dim, blue-screen cover, shield, brick
  wall, X stamp, slices) colored by move type by default; each step draws in its own layer so parallel steps work.
- Plays after the attacker's lunge and before the hit; skipped when battle animations are off (time_scale 0).
- Data checker rejects unknown kinds, glyphs, colors and `on` values.
- Tests: 222/222 (every move has a distinct effect, every piece is used, every effect plays and cleans up).

---

## 2026-11-08 — Art revamp: 19 new Daemon sheets

**Done**
- Brandon revamped 19 Daemons in ChatGPT (all but the Chipmunk line): cleaner pixel art, 6x2 = 12 poses on a
  1536x1024 canvas. Saved as `art_src/daemons/<line>/<id>_gpt_v<stage>_r2.webp` (newest file wins on import).
- `import_sheet.gd` reads the 6x2 layout: finds the two pose rows from the gap between them, cuts each pose as a
  square from its own column with one size per sheet, fills the 4 missing poses (white silhouette for evolve).
- Background keying fixed: magenta is now matched against the sheet's own background color (strict), so hot pinks
  and purples survive (Botgeon's and Spigeon's ruffs were being cut out); magenta-ish edge blends touching the
  background are peeled off (removed a purple fringe and stray specks).
- All 22 re-imported and polished to 15 colors. Tests: 217/217 (new: 6x2 layout).

---

## 2026-11-08 — Art polish pass (Aseprite)

**Done**
- Aseprite 1.3.18.6 built from source; diivi Aseprite MCP installed outside the repo (local Claude Code scope).
- `tools/art_import/polish_sheet.py`: per sheet, weighted k-means (sqrt of pixel count) picks 15 colors from the
  sheet's own pixels so small accents survive; Aseprite (via the MCP's tools) snaps every pixel and exports.
  First try with Aseprite's own reduction dropped Pingo's cyan effects and white glow; this fixed it.
- All 22 sheets polished: ~8,000-25,000 colors -> 15 each, flat GBA-style shading. Brandon approved the Pingo sample.
- Tests: 216/216 (new: every sheet has at most 16 colors).

---

## 2026-11-08 — Art: the whole roster

**Done**
- Source sheets for all 22 Daemons in `art_src/daemons/01-Chipmunk/` … `08-Singles/`; imported with `-- --all`.
- Every Daemon now uses its sheet in battle, CMDB, Summary and the starter picker; no placeholders left.
- Tests: 215/215 (new: every species has a sheet).

**Next:** an enhancement pass (palette, outlines, stray pixels), likely with Aseprite.

---

## 2026-11-08 — Art: Chipmunk and Pingo lines

**Done**
- Source art now lives in one folder per line: `art_src/daemons/01-Chipmunk/` … `08-Singles/` (`<id>_gpt_v<stage>.png`).
- `import_sheet.gd -- --all` imports every sheet found there (newest file wins if a Daemon has two).
- The importer handles already-transparent sheets and drops the see-through halos background removers leave.
- In the game: Chipmunk, Munkboard, Mainmunk, Pingo, Pengwan, Emperoute. Tests: 214/214.

---

## 2026-11-08 — Bug review

**Done**
- **Bug #2 fixed (0 PP soft-lock):** new typeless move **Force Quit** (power 50, never misses, 1/4 recoil, never
  learned). With no PP on any move, FIGHT uses it automatically for the player; the AI switches if it can,
  otherwise Force Quits. Before, the AI picked a 0-PP move, the sim rejected it, and the battle repeated forever.
  0-PP moves are now greyed out in the FIGHT menu; "X has no PP left!" is shown first.
- **Bug #14 (iOS "Mouse is not supported" at startup):** comes from Godot itself (`scene/main/window.cpp`, root
  window enter-tree asks for the mouse position without checking the device has one). Harmless; won't fix here.
- Tests: 212/212 (4 new, including an end-to-end trainer battle that starts with 0 PP).

---

## 2026-11-08 — Art pipeline: first real Daemon sprites

**Done**
- `tools/art_import/import_sheet.gd` (run headless): slices an AI sprite sheet into 4x4 poses, removes the
  background (magenta anywhere; a plain color only from the edges so white bellies survive), shrinks each to 64x64
  → `assets/sprites/daemons/<id>_sheet.png`. Sources live in `art_src/` (gdignored, excluded from exports).
- `DaemonSprites`: sheets first (`pose(id, name)`, `POSES`), then `_front/_back.png`, then the placeholder.
- `BattlePlayer`: plays the poses: breathing idle loop, physical/special attack, hurt, faint, foe status poses
  (asleep/overheated/throttled); the player's Daemon uses the back-view poses.
- Imported Pengwan and Emperoute. Tests: 208/208 (importer, pose lookup, a battle that shows the poses).

---

## 2026-11-08 — Phase 8: iOS Simulator + touch fixes

**Done**
- Built Godot 4.7.2's iOS simulator library for Apple Silicon from source (the stock one is Intel-only).
  `tools/export_ios.sh` merges it into the export; `tools/run_ios_simulator.sh` builds and launches on the Simulator.
- Played in the iPhone 17 Simulator: title, menu, Onboarding Town, walking with the touch d-pad.
- Fixed 3 touch bugs it exposed: tap-to-start did nothing (title background ate taps); tapping dialogue and
  CMDB/Summary/Trainer Card panels did nothing (Panels eat taps); touch controls hidden whenever a controller
  is paired (the Simulator reports one). Tests: 204/204.

**Open:** a harmless `mouse_get_position` error on iOS startup.

---

## 2026-11-08 — Phase 8: iOS build with a free Apple account

**Done**
- `tools/export_ios.sh` exports the Xcode project to `build/ios/`, filling the Team ID from the git-ignored `.ios_team_id` only during the export.
- iOS preset now exports the project only (`export_project_only=true`); Xcode signs automatically with the free Personal Team.
- Checked: the project compiles for iPhone (unsigned `xcodebuild`, BUILD SUCCEEDED). The iOS Simulator can't link on Apple Silicon because Godot's simulator library is Intel-only.

**Next:** run it on the iPhone from Xcode.

---

## 2026-11-08 — Roster: same-animal evolution lines + sprite prompts

**Done**
- Every evolution line now keeps the same animal (it grows up while its tech upgrades). Renamed:
  Motherboar/Mainframe → **Munkboard/Mainmunk** (chipmunk), Routeroo/Meshkraken → **Pengwan/Emperoute** (penguin),
  Bitling/Scriptor/Compilox → **Glowbit/Scriptfly/Compilume** (firefly), Spamlet/Spamwich → **Spigeon/Botgeon** (pigeon),
  Diskette/Zipdrive → **Ziphare/Discohare** (rabbit). New CMDB categories and entries. Stats, levels, types, moves unchanged.
- Updated encounters, trainers (`kevin_rival_1_glowbit`), dialogue, debug tools, tests, design doc.
- **Save version 2:** `SaveManager.migrate` renames old ids in values, keys and flag suffixes, so existing saves keep their Daemons.
- `tools/art_prompts/build_prompts.py` → `docs/art-prompts/`: one full ChatGPT prompt per stage for all 22 Daemons
  (1024x1024, 4x4 grid of 64x64 sprites at 4x: front, reactions, back, evolution/specials, menu icon).
- Tests: 202/202.

---

## 2026-11-08 — Phase 8: Platform support (code done; builds need toolchain + devices)

**Done**
- **TouchControls** autoload: floating d-pad (lower-left; push past the ring to run), A = check icon, B = back-arrow icon, MENU = three lines. ≥44pt targets converted from points to the game's logical pixels per device, inside notch/home-indicator safe areas (mobile only). Vector-drawn so it's crisp at any density. Sends the same named actions as keyboard/gamepad (with menu repeat). Fake mouse clicks from touches on the controls are swallowed so they don't press menus underneath. Shown on touchscreens, hidden when a gamepad connects or a pad button is pressed, and hidden during battles (everything there is tappable; it covered the HP panel).
- **InputPrompts** autoload: tracks keyboard / Xbox / PlayStation / Nintendo / touch from the last input; labels buttons to match (Z, A, Cross, Nintendo B, "tap"). Title prompt follows it.
- **AppLifecycle** autoload: on mobile background → pause the tree and autosave if idle in the overworld (never mid-battle/dialogue); Options → AUTOSAVE toggle.
- **export_presets.cfg**: macOS (universal), Windows (x86_64, data embedded), iOS, Android (arm64). All include `*.json`, exclude tests/tools/docs/GUT. App id com.agd3sign.daemons, version 0.1.0. Phones are sensor-landscape.
- **docs/build.md**: setup + per-platform export, signing and notarization, device install, Play testing rule, done-when checklist.
- Debug menu: "Touch controls (try with mouse)".
- Tests: `tests/test_platform.gd` (11). 201/201 passing.

**Fixes during the phase:** desktop safe area (menu bar/Dock) pushed the d-pad off-screen → safe areas only on mobile; touch buttons covered battle HP → hidden in battle.

**Toolchain installed (with your OK):** Godot 4.7.2 export templates; OpenJDK 17 + Android command-line tools, platform-tools, build-tools 35, Android 35 (Google's SDK license accepted); Godot Editor Settings pointed at both; debug keystore created.

**Builds (all exported cleanly):**
| Platform | Result |
|---|---|
| macOS universal | `build/macos/Daemons.zip` 60 MB, x86_64 + arm64, ad-hoc signed. **Launched it: all data loaded.** |
| Windows x86_64 | `build/windows/Daemons.exe` 110 MB (PE32+ GUI). Not run (needs a Windows PC). |
| Android arm64 debug | `build/android/Daemons.apk` 29 MB, com.agd3sign.daemons 0.1.0, targetSdk 36. Not installed (no phone connected). |
| iOS | Not exported: needs your Apple Team ID in the preset. |

Export needed two project settings: ETC2/ASTC import on (Apple Silicon/mobile) and an app icon (placeholder Pingo, `assets/ui/icon.png`).

**Still to do for done-when (needs devices/accounts):** play the slice on the Mac build, a Windows PC, an iPhone (add Team ID → Xcode) and an Android phone (USB debugging → `adb install`). Developer ID + notarization for distribution.

---

## 2026-11-07 — Phase 7: Vertical slice ✅ (code + content; art/audio still placeholder)

**The slice:** New Game → wake up, name yourself → Mom → Help Desk → manager's e-waste bin starter choice → Kevin bursts in and takes the starter that beats yours → rival battle #1 (losing doesn't black out) → Route 1 (3 trainers) → Wi-Fi Dead Zone (dark, 2 trainers incl. a Ransom "Phisher") → Patch Town (Help Desk, shop, gate) → Desktop Support Department (patch-panel laser-door puzzle, 2 techs, Department Head Dana) → Desktop Support Cert → the gate opens → end-of-demo message.

**Engine**
- Arrival triggers (cutscene when you spawn onto a trigger), laser-door `barrier` events re-checked after dialogue, `move_player` scripted walking, map `music` + darkness `tint` (CanvasModulate).
- Dialogue commands: `name_player` (presets or typed), `choose_starter` (sprite preview + CMDB line + confirm), `move_player`; `set_flag` with `value: false` toggles.
- Story trainers (`"story": true`): no black-out on a loss; flag set either way.
- Music hooks everywhere (AudioManager.play_music / play_jingle, files in assets/audio/music|jingles/<id>.ogg drop in by name): town, route, dead_zone, help_desk, department, battle_wild/trainer/rival/boss, victory, heal jingle. Silent until a soundtrack exists.
- **Text paging:** long lines split into pages that fit 3 lines (was clipping; Bug #7).
- New Game no longer hands out a placeholder starter; 3000 CR start.

**Content**
- 2 new Daemons: **Ramster** (Hardware, hamster + RAM stick) and **Servurtle** (Hardware, turtle + rack server). Slice roster: 11 (3 starters + Dustbunny, Wormby, Cablesnake, Spamlet, Floppit, Fanbat, Ramster, Servurtle).
- Maps: Wi-Fi Dead Zone, Patch Town, Patch Town Help Desk, Desktop Support Dept.; Route 1 opened north; story edits to your house, Help Desk, Onboarding Town.
- Trainers (8 + Kevin): Intern Ian, Sysadmin Sam, Jogger Jo (Route 1); Signal Hunter Hal, Phisher Pete (Dead Zone); Tech Theo, Tech Tina, Department Head Dana (Dept.).
- Encounters: Dead Zone table (Cablesnake, Fanbat, Ramster, Spamlet, Floppit Lv5-8); Ramster added to Route 1.

**Playtest by script — `SliceAudit` (docs/slice-audit.md):** walks every map from New Game with the real movement rules. Result: **0 problems** — 9/9 maps reachable, 17 arrival points all lead back home, every warp/NPC/sign/hidden item reachable, every checked flag is set somewhere, the cert is awarded where it's checked, the laser door is solvable. A test proves it catches a walled-off exit. Bug #2 (0 PP) judged low risk in the slice (lowest move set = 55 PP).

**Balance (Dana, 60 simulated fights each, no items, player plays its best attack):**
| Starter | Lv14 team | Lv12 team |
|---|---|---|
| Chipmunk | 60/60 | 22/60 |
| Pingo | 60/60 | 59/60 |
| Bitling | 56/60 | 8/60 |
Tuning to get there: Cablesnake learns Ping at 9 (was 16) so it can cover Hardware; Bitling learns Data Dump at 12 (neutral coverage); Dana uses the basic AI and a 2-Daemon team (Ramster 12, Servurtle 13) — her original Fanbat + smart AI boosting was a wall for Bitling (5/60).

**Tests:** test_vertical_slice.gd (6), test_slice_audit.gd (2), paging test; story tests replaced the old town-Kevin tests. 190/190 passing.

**Not done in this phase (needs you / outside Claude Code):** real art (Aseprite: slice Daemons, characters, tilesets), music + SFX, and a human playthrough by someone new ("done when").

---

## 2026-11-07 — Phase 6: Trainers, progression, saving ✅

**Done**
- **Trainers** (`data/trainers/*.json`): team, AI tier, prize, sight range, intro/defeat/after lines, optional cert. NPCs with `"trainer"` spot you in a straight line (blocked by anything solid), show "!", walk up, say their intro and battle. Talking to an unbeaten trainer also starts it. Beaten = flag `trainer_<id>`; they then say their "after" line. Route 1 now has Intern Ian and Sysadmin Sam; Kevin uses trainer data.
- **Rewards:** winning shows the defeat line, pays the prize ("You got 160 CR for winning!") and awards the trainer's cert if it has one.
- **Certifications** (`data/certifications.json`, 8, original names): `give_cert` and `if_cert` dialogue, cert-gated progress through dialogue + `hide_if_flag` NPCs. Trainer card shows them as colored badges.
- **Black-out:** losing any battle → lose half your credits, team healed, wake at the last Help Desk you healed at (`heal_party` records it; defaults to Onboarding Town's Help Desk).
- **SaveManager:** JSON with version + sha256 checksum + save_count; two slots that alternate; loads the newest valid slot (damaged, hand-edited or newer-version files are skipped); `migrate()` hook. Saves location, stack, racks, bag, flags, certs, CMDB, credits, play time, trainer ID, black-out point, repel.
- **Pause menu:** CMDB, STACK, BAG, CARD, SAVE, OPTIONS, DEBUG (debug builds), CLOSE. Trainer card (name, ID, credits, CMDB, play time, cert badges). Save asks to confirm.
- **Options** (Settings autoload, user://settings.cfg): text speed (slow/mid/fast/instant, used by every text box), music volume, SFX volume, battle animations on/off.
- **Title menu:** CONTINUE (with time + certs), NEW GAME (placeholder start: Chipmunk Lv5 in your house until the Phase 7 intro), DEBUG MENU.
- Play time only counts during gameplay.
- README added.
- Tests: `tests/test_progression.gd` (20). 181/181 passing.

**Done-when:** beat a trainer, save, quit, relaunch, continue exactly where you were. ✔ (test: battle → save → reset → load → overworld at the same tile, facing, credits and trainer flag)

**Fixes during the phase**
- JSON turns ints into floats on reload, so a checksum over the original data never matched. Checksums are now computed over the round-tripped data.
- Damaged save files are parsed quietly (a half-written file after a crash is expected, not an error).

**Notes**
- No cert-gated area exists yet; the first gate comes with Phase 7/10 content.
- Design doc's "Network+" example is a CompTIA trademark; certs use original names.

**Next:** Phase 7 — vertical slice: intro + starter choice, Route 1, Wi-Fi Dead Zone, Patch Town, Desktop Support Department.

---

## 2026-11-07 — Phase 5: Collecting systems ✅

**Done**
- **Wild encounters:** `data/encounters/<map>.json` (rate per step + weighted slots per tile type). Onboarding Town and Route 1 cable tangles have tables. Stepping on a hot zone rolls (`Encounters.roll`), flashes the screen, and starts a wild battle; you return to the same spot. First wild meeting records where it was found for the CMDB.
- **Firewall Rule** (repel): blocks encounters below your lead's level for 100 steps, with an "expired" message.
- **Pause menu** (Space/Tab/Start): CMDB, STACK, BAG, DEBUG (debug builds), CLOSE.
- **Active Stack:** list with level/Uptime/status; SUMMARY (3 pages: info + CMDB text, stats with profile +/-, moves with type/category/power/accuracy; up/down switches Daemon; Build Quality hidden), SWAP to reorder, ITEM to use something on it.
- **Bag:** 4 pockets (Items, Quarantine Keys, Scripts, Key Items) switched with left/right, item descriptions, USE / TOSS (with quantity). `ItemUse` handles Coffee/Energy Drink/Pizza Friday/Hard Reboot/Overclock Chip (level + upgrade check)/Legacy Driver (item upgrade)/Firewall Rule.
- **CMDB:** every Daemon numbered, seen/quarantined counts, entry page (sprite, category, types, where found, entry text once quarantined).
- **Server Rack:** 12 racks × 30 at the Help Desk's rack terminal: WITHDRAW, DEPOSIT, MOVE between racks (left/right flips racks). Won't let you deposit your last Daemon that can fight. Catches overflow into the rack when the stack is full.
- **Supply Closet:** clerk at the Help Desk counter. BUY (stock list, quantity, total, confirm) and SELL (half price). Credits shown. Debug menu gives 3000 CR.
- New UI pieces: `MenuList` (scrolling list, keyboard/gamepad/mouse, pages with left/right), `SummaryPanel`, `CmdbPanel`, `FieldMenus` (all field flows), quantity chooser.
- GameState: racks, credits, repel_steps, cmdb_found_at, add_daemon overflow, deposit/withdraw/move, swap_stack, lead_level, heal_stack.
- Tests: `tests/test_collecting.gd` (14), including menu flows driven by real input events and the full loop. 161/161 passing.

**Done-when:** walk into a cable tangle → catch it → store it in the Server Rack → heal at the Help Desk → see it in the CMDB. ✔ (tested end to end except the walk, which is tested separately)

**Found in screenshots and fixed:** the stack submenu covered the HP/status column (submenus moved bottom-right); the Moves page details overflowed and showed "40.0" (one compact line per move, whole numbers).

**Notes**
- A move learned from an Overclock Chip in the field with 4 slots full is skipped with a message (no replace prompt outside battle yet).
- Losing a wild battle doesn't black out yet (Phase 6).

**Next:** Phase 6 — trainer line-of-sight battles, Department bosses + certifications, black-out, saving, full pause menu, options.

---

## 2026-11-07 — Phase 4b: Map events + dialogue ✅

**Done**
- Event nodes in `scripts/overworld/events/` (exported properties, built from each map's `events` list): WarpEvent, SignEvent, NpcEvent (solid, faces you, optional wander, move_path), TriggerEvent (zone + once/requires/unless flags), HiddenItemEvent.
- Dialogue system: `data/dialogue/*.json` scripts with text + speaker, yes/no choices, if_flag branches, and commands set_flag, give_item, give_daemon, heal_party, start_battle, move_npc. `{player}` fills in the name ("New Hire" until the intro asks). `DialogueRunner` runs them; the overworld shows a typewriter text box (shared `TextBox`, renamed from BattleTextBox), a speaker name tab, and the YES/NO menu.
- Press A facing an NPC / sign / hidden item to interact; counters reach one tile further.
- Warps fade out/in. Battles started from dialogue return you to the same spot (GameState.location now includes facing).
- Validation: every dialogue step and command, every map event (dialogue ids, items, species, warp targets, NPCs on walkable tiles).
- 8 interior tiles (exit mat, interior wall, rug, table, bed, server rack, plant, bookshelf).
- New maps: Your House (Mom gives 3 Coffee once), Kevin's House, Help Desk (heal across the counter; intern offers a Dustbunny), Route 1: Cable Run stub (signs, hidden 2x Thumb Drive, road north "closed for maintenance").
- Onboarding Town events: 3 doors + north exit, 3 signs, Kevin (offers a battle), a wandering townsperson, a kid who "dances" (move_npc), a one-time warning trigger at the north exit, a hidden Coffee.
- Fixes: camera offset ignored map limits (8px strip past the edge) → camera now positioned instead; background is black around small rooms.
- Tests: `tests/test_map_events.gd` (13). 147/147 passing overall.

**Phase 4 complete.** Done-when met: walk out of your house, talk to people, read signs, go through doors between maps.

**Notes**
- Trainer line-of-sight, defeat text and prize money are Phase 6; Kevin's battle is a plain dialogue → battle for now.
- The townsperson wanders with unseeded randomness (fine for the overworld; battles stay seeded).

**Next:** Phase 5 — wild encounters in cable tangles, Active Stack menu, Server Rack, Bag, CMDB, Help Desk heal, Supply Closet shop.

---

## 2026-11-07 — Phase 4a: Overworld movement + Onboarding Town ✅

**Done**
- Placeholder tileset `assets/tiles/placeholder_overworld.png` (16 tiles, drawn by `tools/build_placeholder_tiles.gd`) + `data/tiles.json` (name, atlas, collision, behavior). `OverworldTiles` builds a TileSet with custom data layers "name"/"collision"/"behavior".
- Maps are text grids in `data/maps/<id>.json` (legend + rows + spawns), validated on load. `MapView` builds a TileMapLayer and answers tile_info / is_walkable from the TileSet custom data.
- **Onboarding Town** (30x25): your house, Kevin's house, the Help Desk (blue roof), pond with fences, flowers, 3 signs, 3 cable tangle patches (hot zones), ledges, exit north to Route 1.
- `PlayerController`: one tile per step, 4 tiles/sec walking, 8 running (hold run). Tap turns in place, hold walks, direction changes mid-walk don't pause. Walls bump with a sound (throttled) and walk-in-place. Ledges hop down 2 tiles with an arc + shadow, can't climb up. Signals `stepped(cell, behavior)` and `bumped`.
- Camera follows the player and stays inside the map. Area-name banner slides in on arrival.
- Placeholder character sheet (3 frames × 4 directions, 16x16) in `CharacterSprites`; real art at `assets/sprites/characters/<id>.png` overrides.
- `AudioManager.play_sfx()` with synthesized placeholder blips (bump, select, confirm); real files in `assets/audio/sfx/` override.
- `GameState.location` tracks map + cell (for saves in Phase 6).
- Debug menu: "Overworld: Onboarding Town". In the overworld, Space/Tab (menu) returns to the debug menu for now.
- Tests: `tests/test_overworld.gd` (12). 134/134 passing overall.

**Decisions**
- Maps are text grids in JSON instead of painted in the Godot editor. Readable, diffable, easy for me to build; behavior still comes from TileSet custom data. A converter to editor-paintable scenes can come later if you want to paint maps by hand.
- Tile behavior lives in tiles.json and is loaded into the TileSet at runtime (no hand-made .tres yet).
- Single tile layer for now (no roofs drawn over the player).

**Next:** Phase 4b — warps (doors, Route 1 exit), signs, NPCs, triggers, hidden items, dialogue system.

---

## 2026-11-07 — Phase 3: Battle UI ✅

**Done**
- `scenes/battle/battle_scene.tscn` + `scripts/battle/battle_scene.gd` (BattleScene): GBA layout at 320x180, anchored so bigger views still fit. Foe top-right on a platform with its panel top-left; your Daemon (back sprite) bottom-left with Uptime numbers + EXP bar bottom-right; text box along the bottom.
- Turn loop on top of BattleSim: command menu (FIGHT / STACK / BAG / RUN), move menu (PP + type), stack list (crashed/in-battle greyed out), bag (battle items + Quarantine Keys; keys disabled vs trainers), forced replacement after a crash, AI foe, "uninstall a move?" prompt when a 5th move comes in.
- `BattlePlayer` plays every event: typewriter text, slide in/out, attack lunge, hit blink + shake, smooth Uptime/EXP bars with live numbers, crash drop, stat up/down tint, status tags (THR/COR/OVH/SBY/HNG), Quarantine Key throw → absorb → shakes → break free or dim, level-up stat popup.
- After battle: "Your X is upgrading!" sequence (flashing silhouettes, X/Esc cancels), new moves from the new form, caught Daemon goes to the Active Stack (or Server Rack when full), CMDB seen/caught updated.
- `BattleTextBox`, `BattleInfoPanel`, `BattleMenu`, `CursorButton`, `UiTheme`, `DaemonSprites` (placeholder 64x64 front/back generated from type colors, id-based shape, size by base stat total; real PNGs in assets/sprites/daemons/<id>_front.png / _back.png are used automatically).
- Input: every menu works with keyboard, gamepad (ui_* actions) and mouse/touch (hover moves the cursor, click/tap selects, BACK buttons for touch). Text advances on Z/X/click/tap.
- Debug menu (`scenes/debug/debug_menu.tscn`, title → Start in debug builds): wild Dustbunny, random wild, Kevin, watch AI vs Kevin, heal + restock, Daemon Lab. Gives a starter team + bag on first visit.
- Opening the battle scene directly (F6) runs a demo vs Dustbunny (`-- --auto` to watch).
- `SceneRouter.goto(path, params)` passes data to the next scene. `GameState.add_daemon()`.
- Tests: `tests/test_battle_ui.gd` (10). Full wild battle, Root Key capture, Kevin with forced switches, level-up → upgrade, all through the real screen at time_scale 0. 122/122 passing overall.

**Bugs found and fixed while building**
- Menus collapsed to zero size: `set_anchors_preset()` on a node already in the tree keeps its old (zero) rect. Switched to `set_anchors_and_offsets_preset()` everywhere; added a layout test.
- Command menu text touched the edge; move info overflowed ("PERIPHERAL PHYS"). Widened and simplified.

**Decisions**
- UI is built in code (layout constants in `battle_scene.gd`), not in .tscn files. Faster to iterate now; can move to scenes when real art arrives.
- Battle text waits for a button press (GBA feel) except "X ran Y!", key shakes and switch-outs, which pause briefly.
- Move category (physical/special) isn't shown in the move menu, like Gen 3.

**Not verified by eye**
- The capture and upgrade animations were checked by tests, not by watching them.

**Next:** Phase 4a — overworld: grid movement, TileSet custom data, Onboarding Town.

---

## 2026-11-07 — Phase 2c: Capture, running, AI, console battle ✅

**Done**
- **Run chance:** equal or faster always escapes; otherwise floor(mine × 128 / theirs) + 30 × attempts out of 256. A failed escape uses the turn (`run_failed`).
- **Quarantine capture** (wild battles, player only): a = floor((3·Max − 2·Current) × catch_rate × key bonus / (3·Max)) × status bonus (2 Standby/Hung, 1.5 Throttled/Corrupted/Overheated). a ≥ 255 always catches; otherwise 4 checks against floor(1048560 / ⁴√(16711680 / a)). Events: `capture_shake` (1–3), then `captured` (outcome "caught", `state.captured`) or `capture_failed {shakes}`. Measured: Thumb Drive on a full-Uptime Dustbunny catches ~1 in 3; in Standby ~2 in 3; Root Key always.
- **BattleAI** (`scripts/battle/sim/battle_ai.gd`): random / basic / smart, plus `choose_replacement()`. Smart inflicts status on healthy targets, boosts early, heals under 40%, and switches out of super-effective matchups (max 2 voluntary switches per battle so two smart sides can't ping-pong). Uses state.rng, so AI battles replay exactly.
- **BattleText** (`scripts/battle/ui/battle_text.gd`): event → text-box line, all original IT-flavored wording ("A wild Dustbunny spawned!", "Pingo ran Ping!", "Done! Floppit was Quarantined!"). Phase 3 reuses it.
- **Console battle** (`scenes/debug/console_battle.tscn`): play in the terminal, or `--auto` for AI vs AI. Options: `--trainer` (Kevin, 3 Daemons, smart AI), `--seed N`, `--ai random|basic|smart`.
- Added `daemon` names to heal/revived/drain/recoil events for text.
- Tests: `tests/test_battle_capture_ai.gd` (15). 112/112 passing overall.
- Batch check: 60 auto battles (30 wild, 30 vs Kevin) all finish; avg 3.4 / 17.8 turns, max 23.

**Run it**
```
godot --headless --path . res://scenes/debug/console_battle.tscn
godot --headless --path . res://scenes/debug/console_battle.tscn -- --trainer --seed 3
godot --headless --path . res://scenes/debug/console_battle.tscn -- --auto --trainer
```

**Notes for later**
- Bug #2 (no fallback move at 0 PP) is still open; deferred to the bug review. The console stops with "Stuck" if it ever happens.
- The test team won all 60 auto battles. That team is a few levels above Kevin's, so this isn't real balance data; check in Phase 11.

**Phase 2 complete. Next:** Phase 3 — battle UI (GBA layout, menus, animated event playback).

---

## 2026-11-07 — Phase 2b: Damage, statuses, effects, EXP ✅

**Done** (`scripts/battle/sim/battle_sim.gd`; full event list at the top of the file)
- Damage: floor(floor(floor(2L/5+2) × Power × Atk/Def) / 50) + 2, then crit ×1.5 (1/16), roll 85–100%, STAB ×1.5, type chart. Min 1 unless immune. `calc_damage()` takes crit + roll as arguments so tests can check exact numbers.
- Physical = Throughput vs Hardening; special = Compute vs Encryption. Crits ignore the attacker's drops and the defender's boosts. Overheated halves physical damage.
- Accuracy with accuracy/evasion stages (3-based multipliers). Accuracy 0 never misses.
- Statuses: Throttled (half Bandwidth, 25% skip), Corrupted (1/8 per turn), Overheated (1/16 per turn, half physical), Standby (1–3 turns, no PP used), Hung (20%/turn recovery), Looping (2–5 turns, 1/3 self-hit at 40 power). One major status at a time; Looping stacks on top.
- Status immunities by type (data): Hardware/Overheated, Power/Throttled, Malware/Corrupted.
- Move effects are a registry of small handlers keyed by effect id: status_chance, stat_change, drain, recoil, heal, multi_hit (2–5 hits weighted 3/3/1/1 out of 8).
- Crashing: `fainted` → EXP to the player → `switch_needed` or `battle_end`. `BattleSim.forced_switch()` sends in a replacement; turns are refused until it's done.
- EXP = floor(base_exp × foe level / 7), ×1.5 vs trainers, split between participants still standing. Each participant gets the foe's full Experience Logs. Level-ups (and learned moves) happen mid-battle.
- `upgrade_ready` events come after `battle_end` for anyone who levelled up into an upgrade. The caller calls `evolve()`.
- `DaemonInstance.status_turns` added (saved) for Standby.
- Tests: `tests/test_battle_damage.gd` (25). 97/97 passing overall.

**Decisions**
- Status immunities are my pick (mirroring the classic type/status pairs). Easy to change in types.json.
- Crashed Daemons lose their status.
- Exp formula is the simple Gen-3 one (no level scaling).

**Not yet**
- No "Struggle" when every move is out of PP: a trainer battle could soft-lock. Add in 2c.

**Next:** Phase 2c — run chance, Quarantine capture, trainer AI tiers, console text battle.

---

## 2026-11-07 — Phase 2a: Battle sim structure ✅

**Done** (all in `scripts/battle/sim/`, no nodes/UI/audio)
- `BattleAction`: fight(slot), switch_to(index), item(item_id, target_index), run().
- `BattleSide`: stack, active Daemon, items (copied back to the bag by the caller), stat stages and volatile effects (reset on switch).
- `BattleState`: two sides, seeded RNG, turn counter, field, wild/trainer, outcome.
- `BattleSim`: `start()`, `run_turn()`, `validate_action()`, `turn_order()`, `effective_bandwidth()`, `stage_multiplier()`.
  - Order: run → switch → item → fight; then move priority; then Bandwidth (stages, Throttled halves); then a seeded coin flip.
  - Invalid actions return one `invalid_action` event with a readable reason; the turn isn't played.
  - Battle items work now: Coffee/Energy Drink (heal, capped), Pizza Friday (heal + cure), Hard Reboot (revive at half).
  - Event list is documented at the top of `battle_sim.gd`.
- Tests: `tests/test_battle_turn_order.gd` (19). 72/72 passing overall.

**Placeholders for later steps**
- `_resolve_move()` is empty: moves use PP and emit `move_used` but do no damage yet (Phase 2b).
- Running always succeeds in wild battles (Phase 2c adds the Bandwidth-based chance).
- Quarantine Keys are rejected in battle until Phase 2c.

**Decisions**
- The sim changes the real DaemonInstances (Uptime, PP, status carry over after battle, like the classic games). Stat stages and volatile effects live on BattleSide and vanish after battle.
- The sim reads species/move/item data from DataRegistry (data only, no scene access).
- The tie-break roll happens every turn, even without a tie, so the RNG sequence never depends on which actions were picked.

**Next:** Phase 2b — damage, accuracy, crits, STAB, type effectiveness, stat stages, statuses, move effects, fainting, EXP.

---

## 2026-11-07 — Debug: Daemon Lab

`scenes/debug/daemon_lab.tscn` is a hands-on test screen for Phase 1. Debug builds open it when you press Start on the title.
Controls: Left/Right = Daemon, Up/Down = level, Z = Overclock Chip (+1 level, shows learned moves),
Shift = reroll Build Quality/profile, Space = upgrade, X = back. It re-checks save/load on every change.
Remove the title-screen hook when Phase 7 adds the real intro. Tests: `tests/test_daemon_lab.gd` (53/53 overall).

---

## 2026-11-07 — Phase 1b: DaemonInstance + stat math ✅

**Done**
- `data/config_profiles.json`: 25 Config Profiles (5 neutral), validated (every up/down pair once, no Uptime). Includes Aggressive, Defensive and Power-Saver from the design doc.
- `scripts/daemon/growth_rate.gd` (GrowthRate): the 6 EXP curves + level_for_exp.
- `scripts/daemon/daemon_instance.gd` (DaemonInstance): species, nickname, level, total_exp, current_uptime, status, 4 move slots with PP, build_quality, experience_logs, config_profile, original_trainer_id.
  - `create(species, level, rng)`: seeded random Build Quality + profile, last 4 learnable moves, full Uptime.
  - Stat formulas from docs/design.md (integer math, floored).
  - `gain_exp()` / `level_up()` return events: level_up (with stat gains), move_learned, move_learn_pending (4 moves already; UI asks which to forget, then `learn_move(id, slot)`).
  - `add_experience_logs()` with 252/510 caps. `heal_full()`.
  - `check_evolution("level" | "item", item_id | "sync")` + `evolve()` (damage taken carries over).
  - `to_dict()` / `from_dict()`, safe after a JSON round trip; returns null for unknown species.
- Tests: `tests/test_daemon_instance.gd` (21). 50/50 passing overall.

**Decisions**
- Field is `total_exp` (not `exp`) because `exp()` is a built-in GDScript function.
- Uptime goes up by the level-up gain (fainted Daemons stay at 0).
- Moves learned while 4 slots are full are not auto-replaced; the event lets the UI ask.
- Evolution is only checked/applied; deciding *when* (after battle, on item use, on Sync) is the caller's job.

**Next:** Phase 2a — headless battle sim: BattleState, actions, turn order, BattleEvents, seeded RNG.

---

## 2026-11-07 — Phase 1a: Data layer ✅

**Done**
- `data/types.json`: 12 types + the type chart from docs/design.md (only non-1 cells stored), plus a UI color per type.
- `data/moves.json`: 30 original moves across 9 types, using effects none, status_chance, stat_change, drain, recoil, heal, multi_hit.
- `data/species.json`: 20 Daemons. The 3 starter lines (BST 310/405/530, upgrade at 16/34), plus Wormby→Wormhole (22), Spamlet→Spamwich (25), Dustbunny, Fanbat, Cablesnake→Patchviper (24), Floppit→Diskette (Legacy Driver item)→Zipdrive (Sync). Every growth rate is used at least once.
- `data/items.json`: the 11 items from the doc + **Legacy Driver** (needed for Floppit's item upgrade).
- `scripts/util/data_validator.gd` (DataValidator): required fields, ranges, enums, effect params, and cross-references (types, learnset moves, evolution targets, evolution items). One readable line per error.
- DataRegistry loads all 4 files at boot, reports JSON parse errors with file + line, exposes `get_species/get_move/get_item` and `type_multiplier(attack, defender_types)`.
- `docs/data-format.md`: field reference for editing data by hand.
- Tests: `tests/test_data_registry.gd` (19). 29/29 passing overall. Game boots with "12 types, 30 moves, 20 species, 12 items loaded".

**Decisions**
- Data files are lists with an `id` field (not objects keyed by id) so duplicate ids get caught.
- Move `accuracy: 0` means "never misses" (self-buffs, heals).
- Added `log_yield` to species (Experience Logs given on defeat; Phase 2b needs it). Max 3 total.
- Status moves use `status_chance` with chance 100 rather than a separate effect.
- Records stay plain Dictionaries from JSON. Numbers come back as floats; cast with int().

**Watch for later**
- Phase 8: export presets need `*.json` in the "non-resource files" filter or data won't ship.

**Next:** Phase 1b — DaemonInstance, stat formulas, EXP curves, level up, evolution checks, save dicts.

---

## 2026-11-07 — Phase 0 fix: black borders at odd window sizes ✅

**Problem:** Godot's built-in integer stretch expands the view to the window's shape, then rounds the scale down, so most window sizes showed thick black borders.
**Fix:** `autoload/screen_fitter.gd` (ScreenFitter) picks scale = floor(min(window / 320x180)), then sets the view to window / scale. Borders are now under one scaled pixel, and extra space shows more world. Min window size 320x180. Tests: `tests/test_screen_fitter.gd` (10/10 passing overall).
**Note:** at 1x in a large window you see a lot of extra space around a small title; that's expected and only happens when the window is under 640 wide or 360 tall.

---

## 2026-11-07 — Phase 0: Project setup ✅

**Done**
- Godot 4.7.2 project "Daemons" (installed via Homebrew). Renderer: GL Compatibility (desktop + mobile).
- 320x180 base, stretch `canvas_items`, aspect `expand` (shows more world on wider screens), scale `integer`, texture filter Nearest, 2D pixel snapping on. Dev window 1280x720 (4x).
- Folder layout from CLAUDE.md (empty folders hold `.gitkeep`).
- Autoload stubs: DataRegistry, GameState, SaveManager, AudioManager, SceneRouter.
- GUT 9.7.1 in `addons/gut`, plugin enabled. `tests/test_project_setup.gd`: 6 tests, all passing.
- Input actions (all devices): see table below. Generated by `tools/setup_input_map.gd`.
- Title scene `scenes/ui/title_screen.tscn` with Press Start 2P (OFL 1.1, license in `assets/fonts/LICENSE.txt`), font imported with antialiasing/hinting off.
- `.gitignore`, `docs/design.md`, this log.

**Input map**
| Action | Keyboard | Gamepad |
|---|---|---|
| move_* / ui_* directions | Arrows, WASD | D-pad, left stick |
| ui_accept | Z, Enter, KP Enter | A (south) |
| ui_cancel | X, Esc, Backspace | B (east) |
| menu | Space, Tab | Start |
| run | Shift | X (west) |

**Decisions**
- `run` is a separate button (Shift / west face button) instead of "hold B" so it never collides with ui_cancel. Easy to change in `tools/setup_input_map.gd`.
- Pressing Start on the title just prints for now; Phase 7 routes it to the intro / continue menu.

**Run tests**
```
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

**Next:** Phase 1a — data layer (types, moves, species, items JSON + DataRegistry validation + tests).
