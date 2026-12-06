"""Import a painted overworld tile sheet (docs/art-prompts/12-tile-sheets.md) into assets/tiles/<theme>.png.

The source is magenta with up to 6 columns of square tiles, in the order tools/tiles/sheet_slots.json lists for that
theme. Each tile is found by the magenta gaps around it, snapped to 32x32 clean pixels (2026-12-05: the generator
paints finer than 16x16, and squeezing to 16 smeared it; the game draws 32x32 tiles into its 16-pixel grid) (majority color of the middle of each art pixel) and written into its slot of the theme's
8x8 atlas. Squares left magenta keep the script-drawn tile.

Run from the repo root with any Python that has Pillow:
    python tools/art_import/import_tile_sheet.py art_src/tiles/cable_run.png [more.png ...]
then `godot --headless --import`. tools/tiles/build_tilesets.py also applies every art_src/tiles/<theme>.png
when it redraws a theme, so re-running it never loses painted tiles.
"""
import json
import os
import sys
from collections import Counter

from PIL import Image

T = 32  # atlas tile size in texture pixels (OverworldTiles.ART_SIZE)
COLS = 6
# Painted slots that stay script-drawn. The generator paints indoor wall TOPS like wall fronts (a cream panel with
# trim), so a wall two or more tiles tall shows as stacked bands; the plain script top reads as a wall seen from
# above. The painted front (interior_wall@edge) is still used. (2026-12-05)
KEEP_SCRIPT = {"interior_wall", "interior_wall#1"}
SLOTS = "tools/tiles/sheet_slots.json"
OUT = "assets/tiles/%s.png"


def is_magenta(p) -> bool:
    r, g, b = p[:3]
    return r > 170 and b > 170 and g < 110 and abs(r - b) < 90


def bands(counts: list, min_len: int) -> list:
    """Runs of non-empty positions in a projection, [(start, end), ...], ignoring runs shorter than min_len."""
    out, start = [], None
    for i, n in enumerate(counts + [0]):
        if n and start is None:
            start = i
        elif not n and start is not None:
            if i - start >= min_len:
                out.append((start, i))
            start = None
    return out


def find_tiles(im: Image.Image) -> list:
    """Tile boxes in reading order, row by row: [[(x0, y0, x1, y1) or None, ...], ...]."""
    w, h = im.size
    px = im.load()
    solid = [[not is_magenta(px[x, y]) for x in range(w)] for y in range(h)]
    min_len = w // 16
    rows = bands([sum(r) > min_len // 2 for r in solid], min_len)
    grid = []
    for y0, y1 in rows:
        col_counts = [sum(solid[y][x] for y in range(y0, y1)) > min_len // 2 for x in range(w)]
        row = []
        for x0, x1 in bands(col_counts, min_len):
            # Tighten to this tile's own edges (tiles in one row don't line up exactly).
            ys = [y for y in range(y0, y1) if sum(solid[y][x0:x1]) > (x1 - x0) // 2]
            xs = [x for x in range(x0, x1) if sum(solid[y][x] for y in range(y0, y1)) > (y1 - y0) // 2]
            row.append((xs[0], ys[0], xs[-1] + 1, ys[-1] + 1) if xs and ys else (x0, y0, x1, y1))
        grid.append(row)
    return grid


def snap(im: Image.Image, box: tuple) -> Image.Image:
    """One tile, resampled to TxT by majority vote over the middle of each art pixel."""
    x0, y0, x1, y1 = box
    px = im.load()
    out = Image.new("RGBA", (T, T))
    cw, ch = (x1 - x0) / T, (y1 - y0) / T
    for ty in range(T):
        for tx in range(T):
            votes = Counter()
            for sy in range(3):
                for sx in range(3):
                    x = int(x0 + (tx + 0.3 + sx * 0.2) * cw)
                    y = int(y0 + (ty + 0.3 + sy * 0.2) * ch)
                    r, g, b = px[min(x, x1 - 1), min(y, y1 - 1)][:3]
                    votes[(r // 8 * 8, g // 8 * 8, b // 8 * 8)] += 1
            out.putpixel((tx, ty), votes.most_common(1)[0][0] + (255,))
    return out


def overlay(sheet: Image.Image, src_path: str, theme: str, layout: dict) -> int:
    """Paste the painted tiles from src_path into `sheet` (the theme's 8x8 atlas). Returns how many were placed."""
    slots = json.load(open(SLOTS))[theme]
    im = Image.open(src_path).convert("RGBA")
    grid = find_tiles(im)
    flat = [box for row in grid for box in row]
    if len(flat) < len(slots):
        print(f"  {src_path}: found {len(flat)} tiles, the sheet lists {len(slots)}; checking rows of {COLS}")
        # Fall back to position: row r, column c of a 6-wide grid, skipping magenta squares.
        flat = []
        for row in grid:
            flat += row + [None] * (COLS - len(row))
    placed = 0
    for slot, box in zip(slots, flat):
        if box is None or slot in KEEP_SCRIPT:
            continue
        cx, cy = layout[slot]
        sheet.paste(snap(im, box), (cx * T, cy * T))
        placed += 1
    return placed


def main() -> None:
    sys.path.insert(0, "tools/tiles")
    import build_tilesets  # the atlas layout and the script-drawn tiles under the painted ones

    for path in sys.argv[1:]:
        theme = os.path.splitext(os.path.basename(path))[0]
        if theme not in json.load(open(SLOTS)):
            sys.exit(f"{path}: '{theme}' isn't a theme in {SLOTS}")
        build_tilesets.build(theme, build_tilesets.themes().get(theme, {}))  # applies art_src/tiles/<theme>.png


if __name__ == "__main__":
    main()
