---
name: sprite-import-qa
description: "Import and QA new Forgeling sprite sheets for HEXFORGED: organize and rename the uploaded art, import one sheet at a time, polish to 15 colors, check facing and pixel alignment, run the tests, and log it. Use when the user says new art is in, drops sprite sheets in art_src, or asks to import, fix or check Forgeling sprites."
---

# Sprite import & QA

The full pipeline is in the vault: `/Volumes/BlueHD/GitHub/Mah_brain/Projects/Daemons/Features/Art-Pipeline.md`. This skill is the checklist, plus the mistakes we keep catching by hand.

## 1. Find and organize the new art

- New art means files in `art_src/forgelings/` newer than the matching `assets/sprites/daemons/<id>_sheet.png`, or files the user points to.
- Each file must be `art_src/forgelings/<NN-Line>/<species_id>_gpt_v<stage>.png` (or `.webp`). Redraws add `_r2`, `_r3`; the newest file wins.
- `species_id` must match an `id` in `data/species.json` (ids keep the old Daemon names, e.g. `emperoute` for Gatewaddle).
- A new upgrade line gets the next `NN-` folder; a one-off goes in `08-Singles`.
- Show the user a table of moves and renames (from → to, species id, layout) **before** moving anything.

## 2. Check the sheet before importing

- **Layout:** 4x4 (16 poses) or 6x2 (12 poses). Anything else: stop and tell the user.
- **Background:** magenta is best. Pink or magenta inside the art will be cut out (bug #16), so warn the user.
- **Facing:** front poses face the same way as the rest of the roster. **Back views must face the foe.** We've hand-fixed this five times (Chipmunk line, Wormhole, Cablesnake, Patchviper, Calfiber). Compare against an existing sheet of the same layout. If the back view is mirrored the wrong way, set or remove `"art": {"flip_back": true}` for that species in `data/species.json`; don't edit the image.

## 3. Import, one sheet at a time

```
godot --headless -s tools/art_import/import_sheet.gd -- art_src/forgelings/<NN-Line>/<file> <species_id>
```

Never use `--all` for new art: it re-imports every original and overwrites the polished sheets.

## 4. Polish to 15 colors

From `/Volumes/BlueHD/aseprite-build/aseprite-mcp`:

```
PYTHONPATH=. uv run python /Volumes/BlueHD/GitHub/Daemons/tools/art_import/polish_sheet.py /Volumes/BlueHD/GitHub/Daemons/assets/sprites/daemons/<id>_sheet.png
```

After polishing, look at the sheet for:
- small accents that lost their color (cyan and white have been dropped before)
- halos or magenta fringe around the outline
- poses not sitting on the same baseline, or not centered in their 64x64 cell (pixel alignment)

## 5. Test and look

- Run the suite: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`. A Forgeling with no sheet, or with more than 16 colors, fails.
- Check one battle with the new Forgeling on both sides (front and back view).

## 6. Log it and commit

- In the vault: update or create `Design/Daemon-Log/<Name>.md` (from `_Template.md`), setting **Sketch / sprite file** and the date it went in.
- Add a line to today's `Devlog/YYYY-MM-DD.md`.
- Commit one art folder per commit, and push with `git -c http.version=HTTP/1.1 push`. One ~30 MB push fails.
- Report back as a short table: species, layout, facing (ok / flipped), colors, tests.
