"""Draw one overworld tileset per area theme, matched to that area's painted battle background (2026-12-05).

Brandon: "have the environment be a little more detailed as you walk around just so it fits the same feel as
the battle backgrounds when they transition into the scene." Colors are taken from assets/battle_bg/<map>.png.

Every theme is an 8x8 atlas of 32x32 tiles (script tiles drawn at 16x16 and doubled; painted ones at 32) in the same layout, so data/tiles.json (names, collision,
behaviors) is shared and a theme only changes the look: Route 1's "grass" is office floor and its "tree" a wall
with a cable tray, but it still walks and blocks the same. Rows 0-3 are the base tiles, rows 4-5 variants that
MapView scatters for texture, row 6 props (solid) and decor (walkable).

Run from the repo root with any Python that has Pillow:
    python tools/tiles/build_tilesets.py            # every theme
    python tools/tiles/build_tilesets.py town       # just one
then `godot --headless --import`. Maps pick a theme with "tileset" in data/maps/<id>.json.
"""
import json
import os
import random
import sys

from PIL import Image

T = 16    # script-drawn tile size
ART = 32  # atlas tile size (OverworldTiles.ART_SIZE); script tiles are doubled
COLS, ROWS = 8, 8
OUT = "assets/tiles/%s.png"
DEFAULT_SRC = "assets/tiles/placeholder_overworld.png"  # rows 0-3 of the default theme

# Atlas layout; must match data/tiles.json.
LAYOUT = {
    "grass": (0, 0), "path": (1, 0), "cable_tangle": (2, 0), "water": (3, 0), "tree": (4, 0), "fence": (5, 0),
    "flowers": (6, 0), "roof_red": (7, 0), "roof_blue": (0, 1), "wall": (1, 1), "window": (2, 1), "door": (3, 1),
    "ledge": (4, 1), "sign": (5, 1), "floor": (6, 1), "counter": (7, 1), "exit_mat": (0, 2),
    "interior_wall": (1, 2), "rug": (2, 2), "table": (3, 2), "bed": (4, 2), "server_rack": (5, 2), "plant": (6, 2),
    "bookshelf": (7, 2), "lane_up": (0, 3), "lane_down": (1, 3), "lane_left": (2, 3), "lane_right": (3, 3),
    "terminal": (4, 3), "breaker_panel": (5, 3),
    "grass#1": (0, 4), "grass#2": (1, 4), "grass#3": (2, 4), "path#1": (3, 4), "path#2": (4, 4),
    "floor#1": (5, 4), "floor#2": (6, 4), "cable_tangle#1": (7, 4),
    "tree#1": (0, 5), "interior_wall#1": (1, 5), "water#1": (2, 5), "flowers#1": (3, 5),
    "tree@edge": (4, 5), "interior_wall@edge": (5, 5),  # the face, drawn where the tile below is something else
    "prop_a": (0, 6), "prop_b": (1, 6), "prop_c": (2, 6), "prop_d": (3, 6), "decor_a": (4, 6), "decor_b": (5, 6),
}


def c(h: str) -> tuple:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def shade(col: tuple, f: float) -> tuple:
    """f < 1 darkens, f > 1 lightens (toward white)."""
    if f <= 1:
        return (int(col[0] * f), int(col[1] * f), int(col[2] * f), 255)
    k = f - 1
    return tuple(int(v + (255 - v) * k) for v in col[:3]) + (255,)


class Tile:
    def __init__(self, seed: int = 0):
        self.im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
        self.p = self.im.load()
        self.rng = random.Random(seed)

    def px(self, x, y, col):
        if 0 <= x < T and 0 <= y < T and col is not None:
            self.p[x, y] = col

    def rect(self, x0, y0, x1, y1, col):  # inclusive
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.px(x, y, col)

    def fill(self, col):
        self.rect(0, 0, T - 1, T - 1, col)

    def box(self, x0, y0, x1, y1, face, light, dark, outline=None):
        """A raised block lit from the top-left."""
        self.rect(x0, y0, x1, y1, face)
        for x in range(x0, x1 + 1):
            self.px(x, y0, light)
            self.px(x, y1, dark)
        for y in range(y0, y1 + 1):
            self.px(x0, y, light)
            self.px(x1, y, dark)
        if outline:
            for x in range(x0, x1 + 1):
                self.px(x, y0 - 1, outline) if y0 > 0 else None
                self.px(x, y1 + 1, outline) if y1 < T - 1 else None

    def speckle(self, cols, n):
        for _ in range(n):
            self.px(self.rng.randrange(T), self.rng.randrange(T), self.rng.choice(cols))

    def get(self, x, y):
        return self.p[x, y]


# --- ground --------------------------------------------------------------------------------------------------

def grass(t, base, dark, light, tufts=3, specks=10, flowers=None):
    t.fill(base)
    t.speckle([dark, light], specks)
    for _ in range(tufts):
        x, y = t.rng.randrange(1, 14), t.rng.randrange(2, 15)
        t.px(x, y, dark); t.px(x + 2, y, dark); t.px(x + 1, y - 1, dark); t.px(x + 1, y, light)
    for col in flowers or []:
        x, y = t.rng.randrange(2, 14), t.rng.randrange(2, 14)
        t.px(x, y, col); t.px(x + 1, y + 1, shade(col, 0.6))


def dirt(t, base, dark, light, pebbles=4, specks=14):
    t.fill(base)
    t.speckle([dark, light, shade(base, 0.9)], specks)
    for _ in range(pebbles):
        x, y = t.rng.randrange(1, 15), t.rng.randrange(1, 15)
        t.px(x, y, light); t.px(x + 1, y, shade(light, 0.85)); t.px(x, y + 1, dark)


def floor_tiles(t, base, grout, light=None, size=8, wear=0, wear_col=None):
    t.fill(base)
    light = light or shade(base, 1.12)
    for y in range(T):
        for x in range(T):
            if x % size == size - 1 or y % size == size - 1:
                t.px(x, y, grout)
            elif x % size == 0 or y % size == 0:
                t.px(x, y, light)
    for _ in range(wear):
        x, y = t.rng.randrange(1, 15), t.rng.randrange(1, 15)
        t.px(x, y, wear_col or shade(base, 0.9))


def glossy(t, base, grout, shine):
    floor_tiles(t, base, grout, shade(base, 1.08), 16)
    for i in range(4):
        t.px(3 + i, 10 - i, shine); t.px(4 + i, 10 - i, shine)


def planks(t, base, dark, light, vertical=False, nails=True):
    t.fill(base)
    for i in range(T):
        for j in range(T):
            a, b = (i, j) if not vertical else (j, i)
            if b % 4 == 3:
                t.px(i, j, dark)
            elif b % 4 == 0:
                t.px(i, j, light)
    seam = t.rng.randrange(3, 12)
    for k in range(4):
        x, y = (seam + k * 5) % T, k * 4
        if vertical:
            t.px(y + 1, x, dark)
        else:
            t.px(x, y + 1, dark); t.px(x, y + 2, dark)
    if nails:
        t.speckle([shade(dark, 0.8)], 2)
    t.speckle([shade(base, 0.92)], 6)


def raised_floor(t, base, line, perf, accent=None):
    t.fill(base)
    for y in range(T):
        t.px(0, y, line); t.px(8, y, line)
    for x in range(T):
        t.px(x, 0, line); t.px(x, 8, line)
    for y in range(2, 7, 2):
        for x in range(2, 7, 2):
            t.px(x, y, perf); t.px(x + 8, y + 8, perf)
    if accent:
        t.px(15, 15, accent)


def grate(t, base, dark, light):
    t.fill(dark)
    for y in range(0, T, 3):
        for x in range(T):
            t.px(x, y, base)
            t.px(x, y + 1, light if x % 4 else base)


def hexfloor(t, base, line, glow):
    """A honeycomb that tiles: cell borders are where two lattice centers are about equally close."""
    centers = [(x, y) for x in (-8, 0, 8, 16, 24) for y in (-8, 0, 8, 16, 24) if (x // 8 + y // 8) % 2 == 0]
    for y in range(T):
        for x in range(T):
            d = sorted(((x + 0.5 - cx) ** 2 * 1.0 + (y + 0.5 - cy) ** 2 * 1.3) ** 0.5 for cx, cy in centers)
            if d[1] - d[0] < 1.1:
                t.px(x, y, line)
            elif d[0] < 2.2:
                t.px(x, y, glow if (x + y) % 2 else shade(base, 1.15))
            else:
                t.px(x, y, base)


def carpet(t, base, dark, light):
    t.fill(base)
    for y in range(T):
        for x in range(T):
            if (x + y * 3) % 7 == 0:
                t.px(x, y, dark)
            elif (x * 5 + y) % 11 == 0:
                t.px(x, y, light)


def plating(t, base, line, light, bolts=True):
    t.fill(base)
    for i in range(T):
        t.px(i, 0, light); t.px(0, i, light); t.px(i, 15, line); t.px(15, i, line)
    if bolts:
        for x, y in [(2, 2), (13, 2), (2, 13), (13, 13)]:
            t.px(x, y, line); t.px(x - 1, y - 1, light)


def stripes(t, a, b, y0=0, y1=15, diag=True):
    for y in range(y0, y1 + 1):
        for x in range(T):
            t.px(x, y, a if ((x + y) // 3) % 2 == 0 else b)


# --- edges and blockers ----------------------------------------------------------------------------------------

def tree(t, leaf, dark, light, trunk, ground=None):
    if ground:
        t.fill(ground)
    t.rect(7, 12, 8, 15, trunk); t.px(8, 13, shade(trunk, 0.7))
    rows = [(4, 11), (2, 13), (1, 14), (1, 14), (1, 14), (1, 14), (2, 13), (2, 13), (3, 12), (5, 10), (6, 9)]
    for i, (a, b) in enumerate(rows):
        y = i + 1
        for x in range(a, b + 1):
            col = leaf
            if x - a < 2 or i < 2:
                col = light if (x + y) % 3 else leaf
            if b - x < 2 or i > 7:
                col = dark
            t.px(x, y, col)
    for x, y in [(5, 5), (9, 4), (11, 8), (6, 9), (4, 7)]:
        t.px(x, y, dark)
    for x, y in [(4, 3), (6, 2), (3, 5)]:
        t.px(x, y, shade(light, 1.15))


def canopy(t, leaf, dark, light):
    """Treetops packed together: what you see above the front row of a treeline."""
    t.fill(shade(leaf, 0.8))
    for cx, cy, r in [(3, 3, 4), (11, 2, 4), (7, 8, 5), (2, 12, 4), (13, 11, 4), (8, 15, 3)]:
        for y in range(T):
            for x in range(T):
                d = (x - cx) ** 2 + (y - cy) ** 2
                if d <= r * r:
                    t.px(x, y, light if d <= (r - 2) ** 2 and x < cx and y < cy else leaf)
    t.speckle([dark], 5)


def wall_cap(t, top, trim, tray=None):
    """The top of a wall run, seen from above."""
    t.fill(top)
    t.rect(0, 0, 0, 15, shade(top, 1.1)); t.rect(15, 0, 15, 15, shade(top, 0.85))
    if tray:
        t.rect(6, 0, 9, 15, tray); t.rect(6, 0, 6, 15, shade(tray, 1.2)); t.rect(9, 0, 9, 15, shade(tray, 0.7))
    t.speckle([shade(top, 0.94)], 4)


def dead_tree(t, trunk, dark, ground):
    t.fill(ground)
    t.rect(7, 4, 8, 15, trunk); t.px(8, 6, dark); t.px(8, 11, dark)
    for i in range(4):
        t.px(6 - i, 6 - i, trunk); t.px(9 + i, 8 - i, trunk)
    t.px(3, 2, dark); t.px(12, 4, dark); t.px(5, 9, trunk); t.px(4, 8, trunk)
    t.rect(5, 15, 10, 15, dark)


def wall_block(t, face, top, trim, tray=None, cables=None):
    """A wall seen from above: a cap strip on top, the face below; optional cable tray with cables."""
    t.fill(face)
    t.rect(0, 0, 15, 4, top)
    t.rect(0, 5, 15, 5, trim)
    t.rect(0, 15, 15, 15, shade(face, 0.75))
    for x in range(0, T, 8):
        t.rect(x, 6, x, 14, shade(face, 0.9))
    if tray:
        t.rect(0, 8, 15, 9, tray); t.rect(0, 10, 15, 10, shade(tray, 0.7))
        for i, col in enumerate(cables or []):
            for x in range(T):
                if (x + i * 3) % 6 < 4:
                    t.px(x, 8 + (x + i) % 2, col)


def rack(t, frame, face, leds, ground=None):
    if ground:
        t.fill(ground)
    t.box(2, 0, 13, 15, frame, shade(frame, 1.3), shade(frame, 0.6))
    for y in range(2, 14, 3):
        t.rect(4, y, 11, y + 1, face)
        t.px(5, y, t.rng.choice(leds)); t.px(7, y, t.rng.choice(leds))
        t.rect(9, y, 10, y, shade(face, 1.4))


def chain_fence(t, ground, post, mesh):
    t.fill(ground)
    for y in range(1, 13):
        for x in range(T):
            if (x + y) % 4 == 0 or (x - y) % 4 == 0:
                t.px(x, y, mesh)
    t.rect(0, 0, 15, 0, post); t.rect(0, 13, 15, 13, post)
    t.rect(1, 0, 2, 14, post); t.rect(13, 0, 14, 14, post)
    t.rect(1, 14, 14, 15, shade(ground, 0.75))


def container(t, col, ground=None):
    if ground:
        t.fill(ground)
    t.box(0, 1, 15, 14, col, shade(col, 1.25), shade(col, 0.6))
    for x in range(2, 15, 2):
        t.rect(x, 3, x, 12, shade(col, 0.8))
    t.rect(0, 15, 15, 15, (20, 20, 30, 255))


def cloud(t, white, shade_col, sky):
    t.fill(sky)
    blobs = [(5, 8, 5), (10, 7, 5), (8, 4, 4), (3, 11, 3), (12, 11, 3)]
    for cx, cy, r in blobs:
        for y in range(T):
            for x in range(T):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                    t.px(x, y, white)
    for x in range(1, 15):
        for y in range(T - 1, 0, -1):
            if t.get(x, y) == white:
                t.px(x, y, shade_col); t.px(x, y - 1, shade_col)
                break
    t.px(6, 3, shade(white, 1.1))


def pipes(t, col, ground, joint):
    t.fill(ground)
    for y0 in (3, 10):
        t.rect(0, y0, 15, y0 + 3, col)
        t.rect(0, y0, 15, y0, shade(col, 1.3)); t.rect(0, y0 + 3, 15, y0 + 3, shade(col, 0.6))
        t.rect(6, y0 - 1, 7, y0 + 4, joint)


def machine(t, body, trim, light_col):
    t.box(0, 0, 15, 15, body, shade(body, 1.3), shade(body, 0.55))
    t.rect(2, 2, 13, 4, trim)
    for x in range(3, 13, 3):
        t.px(x, 3, light_col)
    t.rect(3, 7, 12, 12, shade(body, 0.75))
    for y in range(8, 12):
        t.rect(4, y, 11, y, shade(body, 0.9) if y % 2 else shade(body, 0.6))


def water(t, base, light, dark, phase=0):
    t.fill(base)
    for y in range(2 + phase, T, 5):
        x0 = (y * 3 + phase * 5) % 12
        t.rect(x0, y, x0 + 3, y, light)
        t.px(x0 + 4, y + 1, dark)
    t.speckle([dark], 4)


def gap(t, sky, light, cloud_col):
    """Cloud Summit's open sky below the platform."""
    t.fill(sky)
    t.rect(2, 9, 9, 10, cloud_col); t.rect(4, 8, 7, 8, cloud_col); t.px(12, 4, light); t.px(13, 4, light)


# --- small props ----------------------------------------------------------------------------------------------

def under(t, ground_fn):
    ground_fn(t)


def cone(t, orange, white, base_col):
    t.rect(4, 13, 11, 14, base_col)
    for i, y in enumerate(range(3, 13)):
        w = i // 2
        t.rect(7 - w, y, 8 + w, y, orange)
    t.rect(6, 7, 9, 7, white); t.rect(5, 10, 10, 10, white)
    t.px(7, 3, shade(orange, 1.2))


def spool(t, wood, cable, dark):
    t.rect(1, 3, 14, 13, cable)
    for y in range(4, 13, 2):
        t.rect(2, y, 13, y, shade(cable, 0.75))
    t.rect(1, 2, 2, 14, wood); t.rect(13, 2, 14, 14, wood)
    t.rect(0, 3, 0, 13, shade(wood, 0.7)); t.rect(15, 3, 15, 13, shade(wood, 0.7))
    t.rect(1, 15, 14, 15, dark)


def crate(t, wood, dark, light):
    t.box(1, 2, 14, 14, wood, light, dark)
    for i in range(2, 14):
        t.px(i, i, dark); t.px(i, 16 - i, dark)
    t.rect(1, 15, 14, 15, shade(dark, 0.6))


def barrier(t, white, red, leg):
    t.rect(2, 9, 3, 15, leg); t.rect(12, 9, 13, 15, leg)
    for x in range(0, 16):
        col = red if (x // 3) % 2 == 0 else white
        t.rect(x, 4, x, 8, col)
    t.rect(0, 3, 15, 3, shade(white, 0.8)); t.rect(0, 9, 15, 9, shade(red, 0.6))


def junction_box(t, body, trim, led):
    t.box(2, 1, 13, 13, body, shade(body, 1.25), shade(body, 0.6))
    t.rect(4, 3, 11, 8, trim); t.px(5, 10, led); t.px(7, 10, (240, 200, 60, 255))
    t.rect(6, 14, 9, 15, (40, 40, 50, 255))


def access_point(t, body, pole, led):
    t.rect(7, 8, 8, 15, pole)
    t.box(3, 2, 12, 8, body, shade(body, 1.2), shade(body, 0.6))
    t.px(4, 0, pole); t.px(4, 1, pole); t.px(11, 0, pole); t.px(11, 1, pole)
    t.px(6, 5, led)


def barrel(t, col, band):
    t.box(3, 1, 12, 14, col, shade(col, 1.3), shade(col, 0.6))
    t.rect(3, 4, 12, 4, band); t.rect(3, 11, 12, 11, band)
    t.rect(4, 15, 11, 15, (30, 30, 35, 255))


def boxes(t, card, dark, tape):
    t.box(1, 6, 9, 14, card, shade(card, 1.15), dark)
    t.box(7, 1, 14, 9, card, shade(card, 1.15), dark)
    t.rect(4, 6, 5, 9, tape); t.rect(10, 1, 11, 4, tape)


def monitor_desk(t, desk, screen, frame):
    t.box(0, 7, 15, 13, desk, shade(desk, 1.2), shade(desk, 0.6))
    t.box(4, 1, 11, 7, frame, shade(frame, 1.3), shade(frame, 0.6))
    t.rect(5, 2, 10, 5, screen); t.px(6, 3, shade(screen, 1.4))
    t.rect(1, 14, 2, 15, shade(desk, 0.5)); t.rect(13, 14, 14, 15, shade(desk, 0.5))


def turbine(t, body, ring, glow):
    for y in range(T):
        for x in range(T):
            d = (x - 7.5) ** 2 + (y - 7.5) ** 2
            if d <= 56:
                t.px(x, y, body if d > 20 else ring)
            if 30 < d <= 40:
                t.px(x, y, shade(body, 1.3) if x + y < 15 else shade(body, 0.6))
    t.rect(6, 6, 9, 9, glow)


def coil(t, cable, dark):
    for y in range(T):
        for x in range(T):
            d = (x - 7.5) ** 2 + ((y - 9) * 1.6) ** 2
            if 12 <= d <= 30:
                t.px(x, y, cable if (x + y) % 3 else dark)


def puddle(t, col, light):
    for y in range(T):
        for x in range(T):
            if ((x - 8) / 6) ** 2 + ((y - 9) / 3.5) ** 2 <= 1:
                t.px(x, y, col)
    t.rect(5, 8, 7, 8, light)


def vent(t, frame, slot):
    t.box(2, 4, 13, 11, frame, shade(frame, 1.2), shade(frame, 0.6))
    for y in range(6, 10, 2):
        t.rect(4, y, 11, y, slot)


def tools_decor(t, metal, handle):
    for i in range(7):
        t.px(3 + i, 11 - i // 2, metal)
    t.rect(10, 7, 12, 8, handle)
    t.rect(4, 12, 6, 13, shade(metal, 0.7))


def hazard_mat(t, yellow, black):
    for y in range(T):
        for x in range(T):
            t.px(x, y, yellow if ((x + y) // 3) % 2 == 0 else black)


# --- building parts --------------------------------------------------------------------------------------------

def roof(t, col, dark, light):
    t.fill(col)
    for y in range(0, T, 4):
        t.rect(0, y + 3, 15, y + 3, dark)
        for x in range((y // 4) % 2 * 4, T, 8):
            t.px(x, y, dark); t.px(x, y + 1, dark); t.px(x, y + 2, dark)
        t.rect(0, y, 15, y, light) if y == 0 else None


def wall_face(t, face, dark, light):
    t.fill(face)
    for y in range(0, T, 5):
        t.rect(0, y, 15, y, dark)
    t.rect(0, 1, 15, 1, light)
    t.speckle([shade(face, 0.93)], 6)


def window_on(t, face, dark, light, glass, glow=None):
    wall_face(t, face, dark, light)
    t.box(3, 3, 12, 12, glass, shade(glass, 1.25), shade(glass, 0.65))
    t.rect(7, 4, 8, 11, shade(glass, 0.75)); t.rect(4, 7, 11, 8, shade(glass, 0.75))
    if glow:
        t.px(4, 4, glow); t.px(5, 4, glow); t.px(4, 5, glow)
    t.rect(2, 13, 13, 13, dark)


def door_on(t, face, dark, light, door_col, knob, panel=None):
    wall_face(t, face, dark, light)
    t.box(3, 2, 12, 15, door_col, shade(door_col, 1.25), shade(door_col, 0.6))
    if panel:
        t.rect(5, 4, 10, 7, panel)
    t.px(10, 10, knob)


def sign_post(t, board, post, text, ground=None):
    if ground:
        ground(t)
    t.rect(7, 9, 8, 15, post)
    t.box(1, 2, 14, 9, board, shade(board, 1.2), shade(board, 0.6))
    for x in range(3, 13, 2):
        t.px(x, 5, text)
    t.rect(3, 7, 9, 7, text)


def ledge(t, top_fn, lip, shadow):
    top_fn(t)
    t.rect(0, 10, 15, 11, lip)
    t.rect(0, 12, 15, 13, shadow)


def fence_rail(t, ground_fn, wood, dark):
    ground_fn(t)
    t.rect(0, 4, 15, 5, wood); t.rect(0, 9, 15, 10, wood)
    t.rect(0, 6, 15, 6, dark); t.rect(0, 11, 15, 11, dark)
    t.rect(2, 2, 3, 14, wood); t.rect(12, 2, 13, 14, wood)
    t.rect(3, 2, 3, 14, dark); t.rect(13, 2, 13, 14, dark)


def cables_over(t, ground_fn, cols, trench=None):
    ground_fn(t)
    if trench:  # an open subfloor: fills the tile so a patch reads as one pit
        t.fill(trench)
        for x in range(0, T, 8):
            t.rect(x, 0, x, 15, shade(trench, 1.25))
    for i, col in enumerate(cols):
        y0 = 3 + i * 3
        for x in range(T):
            y = y0 + (1 if (x + i * 2) % 6 < 3 else 0) + (1 if (x + i) % 9 == 0 else 0)
            t.px(x, y, col); t.px(x, y + 1, shade(col, 0.65))
    t.px(t.rng.randrange(16), 14, cols[0])


# --- interiors -------------------------------------------------------------------------------------------------

def counter(t, top, front, trim):
    t.fill(front)
    t.rect(0, 0, 15, 6, top); t.rect(0, 0, 15, 0, shade(top, 1.25)); t.rect(0, 7, 15, 7, trim)
    for x in range(1, 15, 5):
        t.rect(x, 9, x + 3, 14, shade(front, 0.88))
    t.rect(0, 15, 15, 15, shade(front, 0.6))


def rug(t, col, border, pattern):
    t.fill(col)
    for i in range(T):
        t.px(i, 1, border); t.px(i, 14, border); t.px(1, i, border); t.px(14, i, border)
    for y in range(4, 12, 3):
        for x in range(4, 12, 3):
            t.px(x, y, pattern)


def table(t, floor_fn, top, leg):
    floor_fn(t)
    t.rect(2, 14, 3, 15, leg); t.rect(12, 14, 13, 15, leg)
    t.box(0, 2, 15, 13, top, shade(top, 1.2), shade(top, 0.65))
    t.rect(3, 5, 6, 8, (230, 230, 240, 255)); t.px(10, 6, shade(top, 0.6))


def bed(t, frame, sheet, pillow):
    t.box(1, 0, 14, 15, frame, shade(frame, 1.2), shade(frame, 0.6))
    t.rect(2, 1, 13, 4, pillow); t.rect(2, 5, 13, 14, sheet); t.rect(2, 5, 13, 5, shade(sheet, 1.25))


def plant(t, floor_fn, pot, leaf, dark):
    floor_fn(t)
    t.box(4, 10, 11, 15, pot, shade(pot, 1.2), shade(pot, 0.6))
    for x, y, r in [(8, 6, 4), (5, 5, 2), (11, 5, 2), (8, 2, 2)]:
        for yy in range(y - r, y + r + 1):
            for xx in range(x - r, x + r + 1):
                if (xx - x) ** 2 + (yy - y) ** 2 <= r * r:
                    t.px(xx, yy, leaf if xx < x + 1 else dark)


def bookshelf(t, wood, books):
    t.box(0, 0, 15, 15, wood, shade(wood, 1.2), shade(wood, 0.55))
    for y0 in (2, 9):
        x = 2
        while x < 14:
            w = t.rng.choice([1, 2])
            t.rect(x, y0, x + w - 1, y0 + 4, t.rng.choice(books))
            x += w + (1 if t.rng.random() < 0.2 else 0)
        t.rect(1, y0 + 5, 14, y0 + 5, shade(wood, 0.7))


def terminal(t, floor_fn, desk, screen, frame):
    floor_fn(t)
    monitor_desk(t, desk, screen, frame)


def breaker(t, body, switch, led):
    t.box(1, 0, 14, 15, body, shade(body, 1.2), shade(body, 0.6))
    for y in range(2, 14, 3):
        for x in (3, 6, 9, 12):
            t.rect(x, y, x, y + 1, switch)
    t.px(12, 14, led)


def exit_mat(t, floor_fn, mat, stripe):
    floor_fn(t)
    t.rect(1, 4, 14, 15, mat)
    for x in range(2, 14, 3):
        t.rect(x, 6, x + 1, 13, stripe)


def lane(t, base, arrow, glow, d):
    t.fill(base)
    pts = [(4, 9), (5, 8), (6, 7), (7, 6), (8, 6), (9, 7), (10, 8), (11, 9)]
    for off in (0, 5):
        for x, y in pts:
            y2 = y + off - 3
            p = {"up": (x, y2), "down": (x, 15 - y2), "left": (y2, x), "right": (15 - y2, x)}[d]
            t.px(*p, arrow)
    t.rect(0, 0, 15, 0, glow)


# --- themes ---------------------------------------------------------------------------------------------------
# A theme maps each atlas slot to a painter. `base(...)` gives the ground painter used under props.

CABLE_COLS = [c("3870c0"), c("e08030"), c("40a050")]


def theme_default(pal):
    return {}  # rows 0-3 come from the placeholder; variants/props are filled from the generic set below


def outdoor_theme(g, g_dark, g_light, path_c, path_dark, path_light, leaf, leaf_dark, leaf_light, trunk,
                  water_c=("5890e0", "90c0f8", "3a68b0"), flowers=("e05050", "f0d040", "f8f8f8"),
                  roof_r=("c85048", "8c3430", "e07868"), roof_b=("4878c8", "305090", "78a0e0"),
                  wall_c=("ece4cc", "b8b098", "fff8e8"), glass="88c8f0", door_c="a87848", props=None,
                  dead=False, ground_kind="grass"):
    G = [c(g), c(g_dark), c(g_light)]
    P = [c(path_c), c(path_dark), c(path_light)]
    W = [c(x) for x in water_c]
    fl = [c(x) for x in flowers]

    def ground(t, seed_shift=0):
        if ground_kind == "dirt":
            dirt(t, *G)
        else:
            grass(t, *G, tufts=2 if dead else 3)

    def path_fn(t):
        dirt(t, *P, pebbles=3, specks=10)

    out = {
        "grass": lambda t: ground(t),
        "grass#1": lambda t: (ground(t), t.speckle([G[1]], 8)),
        "grass#2": lambda t: grass(t, *G, tufts=5, specks=6) if ground_kind == "grass" else dirt(t, *G, pebbles=6),
        "grass#3": lambda t: grass(t, *G, tufts=1, specks=14, flowers=[fl[0]] if not dead else None)
        if ground_kind == "grass" else dirt(t, *G, pebbles=1, specks=20),
        "path": path_fn, "path#1": lambda t: dirt(t, *P, pebbles=6, specks=6),
        "path#2": lambda t: (dirt(t, *P, pebbles=2, specks=14), t.rect(3, 9, 6, 9, P[1])),
        "cable_tangle": lambda t: cables_over(t, ground, CABLE_COLS),
        "cable_tangle#1": lambda t: cables_over(t, ground, [CABLE_COLS[1], c("404858"), CABLE_COLS[0]]),
        "water": lambda t: water(t, *W), "water#1": lambda t: water(t, *W, phase=2),
        "tree": (lambda t: dead_tree(t, c(trunk), shade(c(trunk), 0.6), G[0])) if dead else
        (lambda t: canopy(t, c(leaf), c(leaf_dark), c(leaf_light))),
        "tree#1": (lambda t: dead_tree(t, shade(c(trunk), 0.85), shade(c(trunk), 0.5), G[0])) if dead else
        (lambda t: canopy(t, shade(c(leaf), 0.94), c(leaf_dark), c(leaf_light))),
        "tree@edge": (lambda t: dead_tree(t, c(trunk), shade(c(trunk), 0.6), G[0])) if dead else
        (lambda t: tree(t, c(leaf), c(leaf_dark), c(leaf_light), c(trunk), G[0])),
        "fence": lambda t: fence_rail(t, ground, c("a87848"), c("704828")),
        "flowers": lambda t: grass(t, *G, tufts=1, specks=4, flowers=fl if not dead else None),
        "flowers#1": lambda t: grass(t, *G, tufts=2, specks=4, flowers=fl[1:] if not dead else None),
        "roof_red": lambda t: roof(t, *[c(x) for x in roof_r]),
        "roof_blue": lambda t: roof(t, *[c(x) for x in roof_b]),
        "wall": lambda t: wall_face(t, *[c(x) for x in wall_c]),
        "window": lambda t: window_on(t, *[c(x) for x in wall_c], c(glass)),
        "door": lambda t: door_on(t, *[c(x) for x in wall_c], c(door_c), c("f0d040")),
        "ledge": lambda t: ledge(t, ground, shade(G[0], 0.8), shade(G[0], 0.6)),
        "sign": lambda t: sign_post(t, c("a87848"), c("704828"), c("4a3020"), ground),
    }
    for k, fn in (props or {}).items():
        out[k] = (lambda f: lambda t: (ground(t), f(t)))(fn)
    return out


def indoor_theme(floor_fn, floor_v1, floor_v2, wall_fn, wall_v1, counter_c=("c8b090", "8c6c48", "f0d060"),
                 rug_c=("b84848", "f0d060", "e8c070"), wood="8c5a38", books=("c84040", "4070c0", "50a050", "e0c050"),
                 rack_c=("3a4150", "1c2028"), leds=("40e060", "40c0f0", "f0c040"), plant_c=("a0643c", "58a838", "306820"),
                 screen="40c0f0", desk="9c7450", lane_c=("1c2a44", "38d0f0", "2a6aa0"), mat_c=("405080", "7090c0"),
                 breaker_c=("8c96a0", "303840", "40e060"), bed_c=("8c5a38", "6090d0", "f0f0f0"), props=None):
    out = {
        "floor": floor_fn, "floor#1": floor_v1, "floor#2": floor_v2,
        "interior_wall": wall_fn, "interior_wall#1": wall_v1,
        "counter": lambda t: counter(t, *[c(x) for x in counter_c]),
        "exit_mat": lambda t: exit_mat(t, floor_fn, *[c(x) for x in mat_c]),
        "rug": lambda t: rug(t, *[c(x) for x in rug_c]),
        "table": lambda t: table(t, floor_fn, c(desk), shade(c(desk), 0.5)),
        "bed": lambda t: (floor_fn(t), bed(t, *[c(x) for x in bed_c])),
        "server_rack": lambda t: (floor_fn(t), rack(t, c(rack_c[0]), c(rack_c[1]), [c(x) for x in leds])),
        "plant": lambda t: plant(t, floor_fn, *[c(x) for x in plant_c]),
        "bookshelf": lambda t: bookshelf(t, c(wood), [c(x) for x in books]),
        "terminal": lambda t: terminal(t, floor_fn, c(desk), c(screen), c("2a2e38")),
        "breaker_panel": lambda t: breaker(t, *[c(x) for x in breaker_c]),
    }
    for d in ("up", "down", "left", "right"):
        out["lane_" + d] = (lambda dd: lambda t: lane(t, *[c(x) for x in lane_c], dd))(d)
    for k, fn in (props or {}).items():
        out[k] = (lambda f: lambda t: (floor_fn(t), f(t)))(fn)
    return out


def walls(face, top, trim, tray=None, cables=None):
    """A wall's face; .cap is its top, used where more wall continues below."""
    def fn(t):
        wall_block(t, c(face), c(top), c(trim), c(tray) if tray else None, [c(x) for x in cables] if cables else None)
    fn.cap = lambda t: wall_cap(t, shade(c(top), 0.82), c(trim), shade(c(tray), 0.9) if tray else None)
    return fn


def generic_props():
    return {
        "prop_a": lambda t: crate(t, c("a87848"), c("6a4428"), c("c89868")),
        "prop_b": lambda t: spool(t, c("a07040"), c("e0b030"), c("503820")),
        "prop_c": lambda t: junction_box(t, c("8c96a0"), c("5a6470"), c("40e060")),
        "prop_d": lambda t: boxes(t, c("c8a070"), c("8c6c48"), c("e0d0a0")),
        "decor_a": lambda t: coil(t, c("3870c0"), c("204070")),
        "decor_b": lambda t: tools_decor(t, c("a0a8b0"), c("e04040")),
    }


def themes():
    th = {}

    # Overworld towns: outdoors, with IT props (cable spools, junction boxes, network cabinets).
    town_props = {
        "prop_a": lambda t: junction_box(t, c("8c96a0"), c("5a6470"), c("40e060")),
        "prop_b": lambda t: spool(t, c("a07040"), c("3870c0"), c("503820")),
        "prop_c": lambda t: rack(t, c("4a5260"), c("22262e"), [c("40e060"), c("f0c040")]),
        "prop_d": lambda t: boxes(t, c("c8a070"), c("8c6c48"), c("e0d0a0")),
        "decor_a": lambda t: coil(t, c("3870c0"), c("204070")),
        "decor_b": lambda t: coil(t, c("e08030"), c("8c4818")),
    }
    th["town"] = outdoor_theme("6cb848", "4c8c34", "94d468", "c8a878", "9c8058", "e0c898",
                               "3c8c3c", "24602c", "68b058", "7a5434", props=town_props,
                               wall_c=("e8d2ad", "b49674", "f8ead0"), door_c="8f5e3b")

    # Route 1 "Cable Run": an office service corridor. grass = floor tiles, path = walkway, tree = wall with a
    # cable tray, cable_tangle = open floor with the cable bundle showing.
    def r1_floor(t):
        floor_tiles(t, c("aaa296"), c("978975"), c("bbb2a4"), 16, 3, c("a09886"))

    r1 = {
        "grass": r1_floor,
        "grass#1": lambda t: floor_tiles(t, c("aaa296"), c("978975"), c("bbb2a4"), 16, 8, c("a09886")),
        "grass#2": lambda t: (r1_floor(t), t.rect(9, 9, 14, 14, c("978975")), t.rect(9, 9, 14, 9, c("c7b7a0"))),
        "grass#3": lambda t: (r1_floor(t), t.px(4, 4, c("596063")), t.px(5, 4, c("596063")), t.px(12, 11, c("596063"))),
        "path": lambda t: floor_tiles(t, c("c7b7a0"), c("978975"), c("d4c6b1"), 16, 2),
        "path#1": lambda t: floor_tiles(t, c("c7b7a0"), c("978975"), c("d4c6b1"), 16, 6),
        "path#2": lambda t: (floor_tiles(t, c("c7b7a0"), c("978975"), c("d4c6b1"), 16, 2), t.rect(7, 0, 8, 15, c("d4c6b1"))),
        "cable_tangle": lambda t: cables_over(t, r1_floor, CABLE_COLS, trench=c("3a3a3e")),
        "cable_tangle#1": lambda t: cables_over(t, r1_floor, [c("e0c040"), CABLE_COLS[0], c("c04040")], trench=c("3a3a3e")),
        "tree": walls("d4c6b1", "ebe8df", "978975", "8c8c8c", ["3870c0", "e08030"]),
        "tree#1": walls("d4c6b1", "ebe8df", "978975", "8c8c8c", ["40a050", "e0c040", "c04040"]),
        "flowers": lambda t: (r1_floor(t), coil(t, c("e0b030"), c("8c6c18"))),
        "flowers#1": lambda t: (r1_floor(t), coil(t, c("3870c0"), c("204070"))),
        "ledge": lambda t: (r1_floor(t), t.rect(0, 10, 15, 11, c("596063")), t.rect(0, 12, 15, 13, c("867969")),
                            [t.px(x, 11, c("f0c040")) for x in range(0, 16, 4)]),
        "sign": lambda t: (r1_floor(t), junction_box(t, c("9ca0a4"), c("5a6064"), c("40e060"))),
        "fence": lambda t: (r1_floor(t), barrier(t, c("f0f0f0"), c("e0b030"), c("596063"))),
        "water": lambda t: floor_tiles(t, c("596063"), c("3a3e40"), c("6a7074"), 4),
        "water#1": lambda t: floor_tiles(t, c("596063"), c("3a3e40"), c("6a7074"), 4),
    }
    for k, fn in {
        "prop_a": lambda t: spool(t, c("8c6c48"), c("e0c040"), c("3a3a3e")),
        "prop_b": lambda t: junction_box(t, c("9ca0a4"), c("5a6064"), c("40e060")),
        "prop_c": lambda t: boxes(t, c("c8a070"), c("8c6c48"), c("e0d0a0")),
        "prop_d": lambda t: rack(t, c("596063"), c("2a2c30"), [c("40e060"), c("f0c040")]),
        "decor_a": lambda t: coil(t, c("3870c0"), c("204070")),
        "decor_b": lambda t: vent(t, c("9ca0a4"), c("3a3e40")),
    }.items():
        r1[k] = (lambda f: lambda t: (r1_floor(t), f(t)))(fn)
    th["cable_run"] = r1

    # Route 2: under construction. Dirt, cones, barriers, cable spools, an open trench.
    th["construction"] = outdoor_theme("d19d5e", "9d7246", "e0b878", "ad8f4f", "665236", "c8a868",
                                       "4c9038", "2c6024", "78b850", "6a4a2c", ground_kind="dirt", props={
                                           "prop_a": lambda t: cone(t, c("f07020"), c("f8f8f8"), c("3a3a3a")),
                                           "prop_b": lambda t: spool(t, c("a07040"), c("e0b030"), c("503820")),
                                           "prop_c": lambda t: barrier(t, c("f8f8f8"), c("e04030"), c("3a3a3a")),
                                           "prop_d": lambda t: barrel(t, c("e07020"), c("f8f8f8")),
                                           "decor_a": lambda t: coil(t, c("3870c0"), c("204070")),
                                           "decor_b": lambda t: tools_decor(t, c("a0a8b0"), c("e0b030")),
                                       })
    th["construction"]["cable_tangle"] = lambda t: cables_over(t, lambda tt: dirt(tt, c("d19d5e"), c("9d7246"), c("e0b878")),
                                                               [c("40a0e0"), c("e0c040")], trench=c("7a5434"))
    th["construction"]["cable_tangle#1"] = lambda t: cables_over(t, lambda tt: dirt(tt, c("d19d5e"), c("9d7246"), c("e0b878")),
                                                                 [c("e0c040"), c("40a0e0"), c("404858")], trench=c("7a5434"))
    th["construction"]["fence"] = lambda t: (dirt(t, c("d19d5e"), c("9d7246"), c("e0b878")),
                                             barrier(t, c("f8f8f8"), c("e04030"), c("3a3a3a")))

    # Wi-Fi Dead Zone: grey-green scrub, dead trees, broken access points.
    th["dead_zone"] = outdoor_theme("8a8c5c", "5a6657", "a8a874", "8a7759", "5a4c3c", "a89070",
                                    "5a6657", "3a4749", "75865b", "5a4c3c", dead=True, props={
                                        "prop_a": lambda t: access_point(t, c("b8bcc0"), c("5a4c3c"), c("e04040")),
                                        "prop_b": lambda t: access_point(t, c("9ca0a4"), c("5a4c3c"), c("303030")),
                                        "prop_c": lambda t: junction_box(t, c("7a8088"), c("4a5058"), c("e04040")),
                                        "prop_d": lambda t: crate(t, c("8a7759"), c("4a3c2c"), c("a89070")),
                                        "decor_a": lambda t: coil(t, c("404858"), c("202428")),
                                        "decor_b": lambda t: puddle(t, c("6a7880"), c("abb9c5")),
                                    }, flowers=("a89070", "c5a272", "abb9c5"))

    # Port City: harbor docks at sunset. Planks for paths, deep blue water, containers and crates.
    pc = outdoor_theme("6c9c48", "4c7834", "8cbc60", "a36f4e", "543635", "b9845a",
                       "3c7c3c", "245428", "68a058", "6a4a2c", water_c=("1d3d82", "555e99", "152c60"),
                       roof_r=("c84c40", "843028", "e07060"), roof_b=("2c4d92", "1d3d82", "5a78c0"), props={
                           "prop_a": lambda t: crate(t, c("b9845a"), c("543635"), c("d8a878")),
                           "prop_b": lambda t: container(t, c("c84c40")),
                           "prop_c": lambda t: container(t, c("2c78b0")),
                           "prop_d": lambda t: barrel(t, c("3c6ca0"), c("e0d0a0")),
                           "decor_a": lambda t: coil(t, c("c8a070"), c("8c6c48")),
                           "decor_b": lambda t: puddle(t, c("555e99"), c("94669b")),
                       })
    pc["path"] = lambda t: planks(t, c("a36f4e"), c("543635"), c("b9845a"))
    pc["path#1"] = lambda t: planks(t, c("a36f4e"), c("543635"), c("b9845a"), nails=False)
    pc["path#2"] = lambda t: (planks(t, c("a36f4e"), c("543635"), c("b9845a")), t.rect(4, 5, 9, 6, c("925b36")))
    th["harbor"] = pc

    # DevOps Heights: bright terraced hills with yellow pipes and concrete walks.
    dh = outdoor_theme("5ca83c", "38782c", "84c858", "9ca2aa", "5a6f89", "b8c0c8",
                       "2c7c34", "1c5424", "58a848", "6a4a2c", props={
                           "prop_a": lambda t: pipes(t, c("f0b020"), c("5ca83c"), c("b07810")),
                           "prop_b": lambda t: junction_box(t, c("9ca2aa"), c("4b606e"), c("40e060")),
                           "prop_c": lambda t: rack(t, c("4b606e"), c("141d25"), [c("40e060"), c("40c0f0")]),
                           "prop_d": lambda t: barrel(t, c("f0b020"), c("4b606e")),
                           "decor_a": lambda t: vent(t, c("9ca2aa"), c("4b606e")),
                           "decor_b": lambda t: coil(t, c("f0b020"), c("b07810")),
                       })
    dh["path"] = lambda t: floor_tiles(t, c("9ca2aa"), c("5a6f89"), c("b8c0c8"), 16, 4, c("8a9098"))
    dh["path#1"] = lambda t: floor_tiles(t, c("9ca2aa"), c("5a6f89"), c("b8c0c8"), 16, 9, c("8a9098"))
    dh["path#2"] = lambda t: (floor_tiles(t, c("9ca2aa"), c("5a6f89"), c("b8c0c8"), 16, 4),
                              [t.px(x, 8, c("f0c020")) for x in range(2, 14, 2)])
    dh["fence"] = lambda t: pipes(t, c("f0b020"), c("5ca83c"), c("b07810"))
    th["terraces"] = dh

    # Power Plant: the turbine hall. Steel deck, hazard stripes; buildings are turbines and control cabinets.
    def deck(t):
        plating(t, c("5a5e60"), c("323945"), c("6a7886"))

    pp = {
        "grass": deck, "grass#1": lambda t: (deck(t), t.speckle([c("4a4e50")], 6)),
        "grass#2": lambda t: plating(t, c("5a5e60"), c("323945"), c("6a7886"), bolts=False),
        "grass#3": lambda t: (deck(t), t.speckle([c("6a7886")], 4)),
        "path": lambda t: plating(t, c("a0886a"), c("8e775f"), c("b8a080"), bolts=False),
        "path#1": lambda t: plating(t, c("a0886a"), c("8e775f"), c("b8a080")),
        "path#2": lambda t: plating(t, c("a0886a"), c("8e775f"), c("b8a080"), bolts=False),
        "cable_tangle": lambda t: cables_over(t, deck, [c("e04040"), c("40a0e0"), c("f0c020")], trench=c("22252a")),
        "cable_tangle#1": lambda t: cables_over(t, deck, [c("f0c020"), c("e04040")], trench=c("22252a")),
        "tree": lambda t: machine(t, c("4a5260"), c("323945"), c("e04040")),
        "tree#1": lambda t: machine(t, c("525a68"), c("323945"), c("40e060")),
        "fence": lambda t: (deck(t), stripes(t, c("f0c020"), c("22252a"), 5, 10)),
        "flowers": lambda t: (deck(t), vent(t, c("6a7886"), c("22252a"))),
        "flowers#1": lambda t: (deck(t), t.rect(2, 2, 13, 13, c("4a4e50")), t.rect(3, 3, 12, 3, c("6a7886"))),
        "roof_red": lambda t: (plating(t, c("6a7886"), c("323945"), c("8a98a6")), t.rect(0, 7, 15, 8, c("e04040")),
                               t.rect(4, 2, 11, 4, c("22252a")), [t.rect(x, 2, x, 4, c("5a5e60")) for x in (5, 7, 9)]),
        "roof_blue": lambda t: (plating(t, c("5a6070"), c("22252a"), c("7a8496")), t.rect(0, 7, 15, 8, c("40c0f0")),
                                t.rect(4, 11, 11, 13, c("22252a")), [t.rect(x, 11, x, 13, c("5a5e60")) for x in (5, 7, 9)]),
        "wall": lambda t: machine(t, c("394651"), c("22252a"), c("f0c020")),
        "window": lambda t: (machine(t, c("394651"), c("22252a"), c("40e060")), t.rect(4, 7, 11, 11, c("1a3040")),
                             t.rect(5, 8, 9, 8, c("40e060"))),
        "door": lambda t: (deck(t), t.box(2, 1, 13, 15, c("6a7886"), c("8a98a6"), c("323945")),
                           stripes(t, c("f0c020"), c("22252a"), 1, 3), t.px(11, 9, c("40e060"))),
        "ledge": lambda t: (deck(t), stripes(t, c("f0c020"), c("22252a"), 10, 12), t.rect(0, 13, 15, 13, c("22252a"))),
        "sign": lambda t: (deck(t), junction_box(t, c("f0c020"), c("22252a"), c("e04040"))),
        "water": lambda t: water(t, c("2a6080"), c("40c0f0"), c("1a3a50")),
        "water#1": lambda t: water(t, c("2a6080"), c("40c0f0"), c("1a3a50"), 2),
    }
    for k, fn in {
        "prop_a": lambda t: turbine(t, c("6a7886"), c("323945"), c("f0c020")),  # a small turbine on the deck
        "prop_b": lambda t: junction_box(t, c("8c96a0"), c("394651"), c("40e060")),
        "prop_c": lambda t: barrel(t, c("f0c020"), c("22252a")),
        "prop_d": lambda t: breaker(t, c("6a7886"), c("22252a"), c("e04040")),
        "decor_a": lambda t: grate(t, c("5a5e60"), c("22252a"), c("6a7886")),
        "decor_b": lambda t: coil(t, c("e04040"), c("801818")),
    }.items():
        pp[k] = (lambda f: lambda t: (deck(t), f(t)))(fn)
    th["turbine_hall"] = pp

    # SecOps Fortress: a bright security checkpoint. Glossy floor, chain-link cages, steel bulkheads.
    def gloss(t):
        glossy(t, c("9cb3c8"), c("6d8ea6"), c("dde5e8"))

    sf = {
        "grass": gloss, "grass#1": lambda t: floor_tiles(t, c("9cb3c8"), c("6d8ea6"), c("add2df"), 16),
        "grass#2": lambda t: floor_tiles(t, c("919eaf"), c("6d8ea6"), c("add2df"), 16),
        "grass#3": lambda t: glossy(t, c("98aec4"), c("6d8ea6"), c("dde5e8")),
        "path": lambda t: floor_tiles(t, c("dde5e8"), c("9cb3c8"), c("f4f8fa"), 8),
        "path#1": lambda t: floor_tiles(t, c("dde5e8"), c("9cb3c8"), c("f4f8fa"), 8, 3),
        "path#2": lambda t: (floor_tiles(t, c("dde5e8"), c("9cb3c8"), c("f4f8fa"), 8), t.rect(0, 15, 15, 15, c("f0c020"))),
        "cable_tangle": lambda t: cables_over(t, gloss, [c("40c0f0"), c("e04040"), c("40e060")], trench=c("20364a")),
        "cable_tangle#1": lambda t: cables_over(t, gloss, [c("40e060"), c("40c0f0")], trench=c("20364a")),
        "tree": lambda t: chain_fence(t, c("9cb3c8"), c("6d8ea6"), c("b8c4cc")),
        "tree#1": lambda t: chain_fence(t, c("919eaf"), c("5a7890"), c("b8c4cc")),
        "fence": lambda t: (gloss(t), t.rect(0, 5, 15, 7, c("f0c020")), t.rect(0, 8, 15, 8, c("a07810")),
                            t.rect(2, 8, 3, 15, c("f0c020")), t.rect(12, 8, 13, 15, c("f0c020"))),
        "flowers": lambda t: (gloss(t), t.rect(0, 7, 15, 8, c("e04040"))),
        "flowers#1": lambda t: (gloss(t), vent(t, c("b8c4cc"), c("20364a"))),
        "roof_blue": lambda t: plating(t, c("2f4f66"), c("131e28"), c("4a6a82")),
        "roof_red": lambda t: plating(t, c("20364a"), c("131e28"), c("3a5670")),
        "wall": lambda t: (plating(t, c("6d8ea6"), c("2f4f66"), c("9cb3c8")), t.rect(0, 7, 15, 8, c("2f4f66"))),
        "window": lambda t: (plating(t, c("6d8ea6"), c("2f4f66"), c("9cb3c8")), t.rect(3, 3, 12, 11, c("1a2c3c")),
                             [t.px(x, 6, c("40e060")) for x in range(4, 12, 2)]),
        "door": lambda t: (plating(t, c("6d8ea6"), c("2f4f66"), c("9cb3c8")), t.box(3, 1, 12, 15, c("4a6a82"), c("9cb3c8"), c("20364a")),
                           t.px(10, 8, c("40e060")), t.rect(7, 1, 8, 15, c("2f4f66"))),
        "ledge": lambda t: (gloss(t), t.rect(0, 10, 15, 11, c("6d8ea6")), t.rect(0, 12, 15, 13, c("2f4f66"))),
        "sign": lambda t: (gloss(t), t.box(2, 1, 13, 11, c("2f4f66"), c("4a6a82"), c("131e28")), t.rect(4, 3, 11, 9, c("f0c020")),
                           t.rect(6, 5, 9, 8, c("2f4f66")), t.rect(7, 12, 8, 15, c("6d8ea6"))),
        "water": lambda t: floor_tiles(t, c("20364a"), c("131e28"), c("2f4f66"), 4),
        "water#1": lambda t: floor_tiles(t, c("20364a"), c("131e28"), c("2f4f66"), 4),
    }
    for k, fn in {
        "prop_a": lambda t: (t.box(4, 1, 11, 15, c("b8c4cc"), c("dde5e8"), c("6d8ea6")), t.rect(5, 4, 10, 6, c("40e060"))),
        "prop_b": lambda t: rack(t, c("2f4f66"), c("131e28"), [c("40e060"), c("40c0f0")]),
        "prop_c": lambda t: junction_box(t, c("dde5e8"), c("6d8ea6"), c("e04040")),
        "prop_d": lambda t: (t.rect(1, 6, 14, 8, c("f0c020")), t.rect(1, 9, 14, 9, c("a07810")), t.rect(2, 9, 3, 15, c("f0c020")),
                             t.rect(12, 9, 13, 15, c("f0c020"))),
        "decor_a": lambda t: vent(t, c("b8c4cc"), c("20364a")),
        "decor_b": lambda t: t.rect(0, 7, 15, 8, c("e04040")),
    }.items():
        sf[k] = (lambda f: lambda t: (gloss(t), f(t)))(fn)
    th["security"] = sf

    # Cloud Summit: a platform above the clouds. Plating, glowing walkways, cloud banks at the edges.
    def plate(t):
        plating(t, c("aab8c8"), c("5a708c"), c("dde8ee"))

    cs = {
        "grass": plate, "grass#1": lambda t: plating(t, c("aab8c8"), c("5a708c"), c("dde8ee"), bolts=False),
        "grass#2": lambda t: plating(t, c("a6b4c4"), c("5a708c"), c("dde8ee")),
        "grass#3": lambda t: (plating(t, c("a0b0c2"), c("5a708c"), c("dde8ee"))),
        "path": lambda t: (plating(t, c("dde8ee"), c("aab8c8"), c("f4f8fa"), bolts=False), t.rect(0, 15, 15, 15, c("20eaf8"))),
        "path#1": lambda t: (plating(t, c("dde8ee"), c("aab8c8"), c("f4f8fa"), bolts=False), t.rect(0, 0, 15, 0, c("20eaf8"))),
        "path#2": lambda t: plating(t, c("dde8ee"), c("aab8c8"), c("f4f8fa"), bolts=False),
        "cable_tangle": lambda t: cables_over(t, plate, [c("20eaf8"), c("4cb2f1"), c("dde8ee")], trench=c("4a5c73")),
        "cable_tangle#1": lambda t: cables_over(t, plate, [c("4cb2f1"), c("20eaf8")], trench=c("4a5c73")),
        "tree": lambda t: cloud(t, c("f4f8fa"), c("a6d7ec"), c("4cb2f1")),
        "tree#1": lambda t: cloud(t, c("dde8ee"), c("a6d7ec"), c("2d9fec")),
        "ledge": lambda t: (plate(t), t.rect(0, 10, 15, 11, c("20eaf8")), t.rect(0, 12, 15, 13, c("4a5c73"))),
        "sign": lambda t: (plate(t), rack(t, c("dde8ee"), c("4a5c73"), [c("40e060"), c("20eaf8")])),
        "flowers": lambda t: (plate(t), t.rect(6, 6, 9, 9, c("20eaf8")), t.rect(7, 7, 8, 8, c("f4f8fa"))),
        "flowers#1": lambda t: (plate(t), vent(t, c("dde8ee"), c("4a5c73"))),
        "water": lambda t: gap(t, c("4cb2f1"), c("a6d7ec"), c("f4f8fa")),
        "water#1": lambda t: gap(t, c("2d9fec"), c("a6d7ec"), c("dde8ee")),
        "fence": lambda t: (plate(t), t.rect(0, 5, 15, 6, c("dde8ee")), t.rect(0, 7, 15, 7, c("20eaf8")),
                            t.rect(3, 5, 4, 14, c("aab8c8")), t.rect(11, 5, 12, 14, c("aab8c8"))),
    }
    for k, fn in {
        "prop_a": lambda t: rack(t, c("dde8ee"), c("4a5c73"), [c("40e060"), c("20eaf8")]),
        "prop_b": lambda t: junction_box(t, c("dde8ee"), c("5a708c"), c("20eaf8")),
        "prop_c": lambda t: (t.box(3, 2, 12, 14, c("dde8ee"), c("f4f8fa"), c("5a708c")), t.rect(5, 4, 10, 11, c("40e060")),
                             [t.rect(5, y, 10, y, c("1a5030")) for y in (6, 9)]),
        "prop_d": lambda t: barrel(t, c("aab8c8"), c("20eaf8")),
        "decor_a": lambda t: vent(t, c("dde8ee"), c("4a5c73")),
        "decor_b": lambda t: (t.rect(6, 6, 9, 9, c("20eaf8")), t.rect(7, 7, 8, 8, c("f4f8fa"))),
    }.items():
        cs[k] = (lambda f: lambda t: (plate(t), f(t)))(fn)
    th["cloud"] = cs

    # Interiors ---------------------------------------------------------------------------------------------
    # Houses and Help Desks: warm wood floor, cream walls (Onboarding Town's background).
    wood = lambda t: planks(t, c("9e6c46"), c("6d4a36"), c("c07d42"))
    th["office"] = indoor_theme(
        wood, lambda t: planks(t, c("9e6c46"), c("6d4a36"), c("c07d42"), nails=False),
        lambda t: planks(t, c("8f5e3b"), c("6d4a36"), c("b07440")),
        walls("e8d2ad", "b49674", "8f5e3b"), walls("e8d2ad", "b49674", "8f5e3b", "8f5e3b", ["3870c0"]),
        props=generic_props())

    # Dept 1, Desktop Support: grey office tile, maroon trim, cubicles.
    tile1 = lambda t: floor_tiles(t, c("b5b9c3"), c("9da1ad"), c("d7d8de"), 8, 2)
    th["desk_support"] = indoor_theme(
        tile1, lambda t: floor_tiles(t, c("b5b9c3"), c("9da1ad"), c("d7d8de"), 8, 7, c("a5a9b3")),
        lambda t: (tile1(t), t.rect(0, 15, 15, 15, c("a0283c"))),
        walls("d7d8de", "f0f0f4", "a0283c"), walls("d7d8de", "f0f0f4", "a0283c", "788595", ["3870c0", "e08030"]),
        rug_c=("a0283c", "d0bcc3", "f0f0f4"), desk="c8b8a0", mat_c=("788595", "a0283c"), props={
            "prop_a": lambda t: (t.box(1, 3, 14, 14, c("e0a020"), c("f0c040"), c("8c6010")), t.rect(3, 5, 12, 9, c("2a2e38")),
                                 t.rect(4, 6, 8, 7, c("40c0f0"))),
            "prop_b": lambda t: boxes(t, c("c8a070"), c("8c6c48"), c("e0d0a0")),
            "prop_c": lambda t: monitor_desk(t, c("c8b8a0"), c("40c0f0"), c("2a2e38")),
            "prop_d": lambda t: (t.box(2, 2, 13, 14, c("788595"), c("9da1ad"), c("515b68")), t.rect(4, 4, 11, 6, c("d7d8de"))),
            "decor_a": lambda t: coil(t, c("3870c0"), c("204070")),
            "decor_b": lambda t: tools_decor(t, c("a0a8b0"), c("e0b030")),
        })

    # Dept 2, Networking: dark raised floor with glowing cable lanes.
    net = lambda t: raised_floor(t, c("203553"), c("111b29"), c("274b6d"))
    th["networking"] = indoor_theme(
        net, lambda t: raised_floor(t, c("203553"), c("111b29"), c("274b6d"), c("199fef")),
        lambda t: raised_floor(t, c("1e3250"), c("111b29"), c("274b6d")),
        walls("274b6d", "506d90", "199fef"), walls("274b6d", "506d90", "199fef", "111b29", ["51f3f7", "f0c020"]),
        lane_c=("111b29", "51f3f7", "199fef"), rack_c=("2a3a50", "111b29"), leds=("51f3f7", "40e060", "f0c020"),
        mat_c=("111b29", "199fef"), props={
            "prop_a": lambda t: rack(t, c("2a3a50"), c("111b29"), [c("51f3f7"), c("40e060")]),
            "prop_b": lambda t: (t.rect(5, 0, 10, 15, c("506d90")), t.rect(5, 0, 5, 15, c("7090b0")),
                                 [t.rect(3, y, 12, y + 1, c("199fef")) for y in (4, 10)]),
            "prop_c": lambda t: junction_box(t, c("506d90"), c("111b29"), c("51f3f7")),
            "prop_d": lambda t: coil(t, c("199fef"), c("111b29")),
            "decor_a": lambda t: (t.rect(6, 6, 9, 9, c("f0c020")), t.rect(0, 7, 15, 8, c("199fef"))),
            "decor_b": lambda t: t.rect(7, 0, 8, 15, c("51f3f7")),
        })

    # Dept 3, DevOps: blue-grey floor, dashboards and the big red deploy button.
    dv = lambda t: floor_tiles(t, c("4d5771"), c("27324e"), c("626d8b"), 8, 2)
    th["devops_dept"] = indoor_theme(
        dv, lambda t: floor_tiles(t, c("4d5771"), c("27324e"), c("626d8b"), 8, 6, c("354762")),
        lambda t: (dv(t), [t.px(x, 12, c("40e060")) for x in range(1, 16, 3)]),
        walls("354762", "626d8b", "131826"), walls("354762", "626d8b", "131826", "131826", ["40e060", "e04040", "f0c020"]),
        desk="8c96a0", screen="40e060", rack_c=("27324e", "131826"), mat_c=("131826", "f0c020"), props={
            "prop_a": lambda t: (t.box(2, 6, 13, 15, c("354762"), c("626d8b"), c("131826")), stripes(t, c("f0c020"), c("131826"), 12, 14),
                                 t.box(4, 1, 11, 7, c("e04040"), c("f08080"), c("801818"))),
            "prop_b": lambda t: (t.box(1, 1, 14, 13, c("ede9e1"), c("ffffff"), c("a0a0a0")), t.rect(3, 4, 6, 6, c("3870c0")),
                                 t.rect(9, 7, 12, 9, c("3870c0")), t.rect(6, 5, 9, 8, c("3870c0"))),
            "prop_c": lambda t: monitor_desk(t, c("8c96a0"), c("40e060"), c("131826")),
            "prop_d": lambda t: rack(t, c("27324e"), c("131826"), [c("40e060"), c("e04040"), c("f0c020")]),
            "decor_a": lambda t: coil(t, c("31e1ee"), c("1a6070")),
            "decor_b": lambda t: (t.rect(5, 9, 10, 13, c("ede9e1")), t.rect(6, 10, 9, 10, c("6a4a2c"))),
        })

    # Dept 4, Facilities: olive tile floor with yellow safety lines, pipes and tool walls.
    fa = lambda t: floor_tiles(t, c("8c7656"), c("5a5133"), c("9f8b5b"), 16, 3)
    th["facilities"] = indoor_theme(
        fa, lambda t: floor_tiles(t, c("8c7656"), c("5a5133"), c("9f8b5b"), 16, 8),
        lambda t: (fa(t), t.rect(0, 6, 15, 7, c("fad21b"))),
        walls("5c635e", "748998", "1d2226", "959ea0", ["fad21b"]), walls("5c635e", "748998", "1d2226", "374957", ["e04040", "3870c0"]),
        breaker_c=("748998", "1d2226", "40e060"), desk="959ea0", mat_c=("1d2226", "fad21b"), props={
            "prop_a": lambda t: (t.box(1, 1, 14, 14, c("959ea0"), c("b8c0c4"), c("374957")),
                                 [t.px(x, y, c("1d2226")) for y in range(3, 13) for x in range(3, 13) if (x - 7.5) ** 2 + (y - 7.5) ** 2 < 20 and (x + y) % 3 == 0]),
            "prop_b": lambda t: (t.box(2, 3, 13, 14, c("e04040"), c("f08080"), c("801818")), t.rect(4, 1, 11, 3, c("1d2226"))),
            "prop_c": lambda t: barrel(t, c("fad21b"), c("1d2226")),
            "prop_d": lambda t: boxes(t, c("c8a070"), c("8c6c48"), c("e0d0a0")),
            "decor_a": lambda t: coil(t, c("e08030"), c("8c4818")),
            "decor_b": lambda t: vent(t, c("748998"), c("1d2226")),
        })

    # Dept 5, SecOps: dark navy SOC floor with cyan trim.
    so = lambda t: floor_tiles(t, c("1b3554"), c("111a25"), c("24496a"), 8, 1)
    th["secops_dept"] = indoor_theme(
        so, lambda t: floor_tiles(t, c("1b3554"), c("111a25"), c("24496a"), 8, 5, c("135b90")),
        lambda t: (so(t), t.rect(0, 15, 15, 15, c("1bdff4"))),
        walls("24496a", "135b90", "1bdff4"), walls("24496a", "135b90", "1bdff4", "111a25", ["1bdff4", "e04040"]),
        desk="24496a", screen="1bdff4", rack_c=("1b3554", "111a25"), leds=("1bdff4", "40e060", "e04040"),
        mat_c=("111a25", "1bdff4"), props={
            "prop_a": lambda t: monitor_desk(t, c("24496a"), c("1bdff4"), c("111a25")),
            "prop_b": lambda t: (t.box(1, 2, 14, 13, c("111a25"), c("24496a"), c("000000")), t.rect(3, 4, 12, 11, c("135b90")),
                                 [t.px(x, y, c("40e060")) for x, y in [(4, 9), (6, 7), (8, 8), (10, 5), (11, 6)]]),
            "prop_c": lambda t: rack(t, c("1b3554"), c("111a25"), [c("1bdff4"), c("e04040")]),
            "prop_d": lambda t: (t.box(5, 2, 10, 14, c("e04040"), c("f08080"), c("801818")), t.rect(6, 1, 9, 1, c("f0c020"))),
            "decor_a": lambda t: t.rect(0, 7, 15, 8, c("1bdff4")),
            "decor_b": lambda t: coil(t, c("135b90"), c("111a25")),
        })

    # The Basement: cracked concrete, old tape drives, boxes, bare bulbs.
    bs = lambda t: (dirt(t, c("8e7651"), c("5c4c31"), c("a78b5d"), 1, 10))
    th["basement"] = indoor_theme(
        bs, lambda t: (bs(t), [t.px(3 + i, 5 + i // 2, c("5c4c31")) for i in range(8)]),
        lambda t: floor_tiles(t, c("8e7651"), c("5c4c31"), c("a78b5d"), 16, 6),
        walls("5b5d57", "39454b", "212221", "453a29", ["b4863a"]), walls("5b5d57", "39454b", "212221"),
        rack_c=("39454b", "212221"), leds=("40e060", "f0c040", "e04040"), desk="8e7651", mat_c=("453a29", "b4863a"),
        props={
            "prop_a": lambda t: (t.box(2, 1, 13, 15, c("5b5d57"), c("7a7c74"), c("313b43")), t.rect(4, 3, 11, 7, c("212221")),
                                 [t.px(x, 5, c("d0d0c8")) for x in (5, 10)], t.px(6, 10, c("e04040"))),
            "prop_b": lambda t: boxes(t, c("b4863a"), c("5c4c31"), c("e0d0a0")),
            "prop_c": lambda t: rack(t, c("39454b"), c("212221"), [c("40e060"), c("f0c040")]),
            "prop_d": lambda t: crate(t, c("a78b5d"), c("5c4c31"), c("c0a070")),
            "decor_a": lambda t: vent(t, c("5b5d57"), c("212221")),
            "decor_b": lambda t: coil(t, c("404858"), c("202428")),
        })

    # The Hexforge: hex-tiled floor glowing orange, brass machinery.
    hx = lambda t: hexfloor(t, c("553529"), c("993b19"), c("e96d22"))
    th["hexforge"] = indoor_theme(
        hx, lambda t: hexfloor(t, c("553529"), c("993b19"), c("a06122")),
        lambda t: hexfloor(t, c("553529"), c("993b19"), c("f0a040")),
        walls("6e4830", "a06122", "221717", "553529", ["31e1ee", "9040c0"]), walls("6e4830", "a06122", "221717"),
        rug_c=("993b19", "e96d22", "f0a040"), rack_c=("6e4830", "221717"), leds=("31e1ee", "e96d22", "f0c040"),
        desk="a06122", screen="31e1ee", mat_c=("221717", "e96d22"), props={
            "prop_a": lambda t: machine(t, c("a06122"), c("553529"), c("31e1ee")),
            "prop_b": lambda t: turbine(t, c("a06122"), c("553529"), c("f0a040")),
            "prop_c": lambda t: pipes(t, c("a06122"), c("553529"), c("e96d22")),
            "prop_d": lambda t: barrel(t, c("6e4830"), c("e96d22")),
            "decor_a": lambda t: (t.rect(6, 6, 9, 9, c("e96d22")), t.rect(7, 7, 8, 8, c("f0d060"))),
            "decor_b": lambda t: coil(t, c("9040c0"), c("402060")),
        })

    # Abandoned Data Center: dark, dusty raised floor, dead racks, debris.
    dc = lambda t: (raised_floor(t, c("4c5a73"), c("2a3446"), c("3a4558")), t.speckle([c("556379")], 3))
    th["dead_dc"] = indoor_theme(
        dc, lambda t: (dc(t), t.rect(2, 3, 5, 4, c("8a94a4"))),
        lambda t: (raised_floor(t, c("47546b"), c("2a3446"), c("1b2434")), t.rect(9, 9, 14, 14, c("141927"))),
        walls("2a3446", "3d4b62", "141927"), walls("2a3446", "3d4b62", "141927", "1b2434", ["404858"]),
        rack_c=("2a3446", "141927"), leds=("303848", "e04040", "303848"), desk="47546b", screen="1b2434",
        mat_c=("141927", "e04040"), props={
            "prop_a": lambda t: rack(t, c("2a3446"), c("141927"), [c("303848"), c("e04040")]),
            "prop_b": lambda t: (t.box(1, 6, 14, 13, c("3d4b62"), c("556379"), c("141927")), [t.px(x, 9, c("1b2434")) for x in range(3, 13, 2)]),
            "prop_c": lambda t: crate(t, c("4c5a73"), c("2a3446"), c("6a7890")),
            "prop_d": lambda t: junction_box(t, c("3d4b62"), c("141927"), c("e04040")),
            "decor_a": lambda t: (t.rect(3, 9, 6, 11, c("8a94a4")), t.rect(9, 5, 11, 6, c("6a7890")), t.px(12, 12, c("8a94a4"))),
            "decor_b": lambda t: coil(t, c("404858"), c("1b2434")),
        })
    return th


def build(name: str, painters: dict) -> None:
    painters = dict(painters)
    for slot in ("tree", "interior_wall"):
        fn = painters.get(slot)
        if fn is not None and hasattr(fn, "cap") and slot + "@edge" not in painters:
            painters[slot + "@edge"] = fn
            painters[slot] = fn.cap
            painters[slot + "#1"] = fn.cap  # same top, different speckle
    sheet = Image.new("RGBA", (COLS * T, ROWS * T), (0, 0, 0, 0))
    base = Image.open(DEFAULT_SRC).convert("RGBA")
    sheet.paste(base, (0, 0))  # default look for anything a theme doesn't draw
    defaults = generic_props()
    for slot, (cx, cy) in LAYOUT.items():
        fn = painters.get(slot)
        if fn is None and ("#" in slot or "@" in slot):  # a variant the theme doesn't draw: reuse its base tile
            base_slot = slot.split("#")[0].split("@")[0]
            fn = painters.get(base_slot)
            if fn is None:
                bx, by = LAYOUT[base_slot]
                sheet.paste(base.crop((bx * T, by * T, bx * T + T, by * T + T)), (cx * T, cy * T))
                continue
        t = Tile(seed=sum(map(ord, name + slot)))
        if fn is None and slot in defaults:  # a generic prop on the default grass
            fn = defaults[slot]
            t.im.paste(base.crop((0, 0, T, T)))
        if fn is None:
            continue
        fn(t)
        sheet.paste(t.im, (cx * T, cy * T))
    sheet = sheet.resize((COLS * ART, ROWS * ART), Image.NEAREST)  # script tiles are drawn at 16, the atlas is 32
    painted = "art_src/tiles/%s.png" % name  # a painted sheet (docs/art-prompts/12-tile-sheets.md) wins
    if os.path.exists(painted):
        sys.path.insert(0, "tools/art_import")
        import import_tile_sheet
        n = import_tile_sheet.overlay(sheet, painted, name, LAYOUT)
        print("  %d painted tiles from %s" % (n, painted))
        # Even the painted ground so copies join without a grid (one palette per kind of tile, an evened outer
        # pixel), then move props, signs and flowers onto it. A fix sheet (<theme>_seamless.png) repaints the
        # ground first.
        old = import_tile_sheet.ground_colors(sheet, LAYOUT)
        slots = ["grass", "grass#1", "grass#2", "grass#3", "water", "water#1"]
        fix = "art_src/tiles/%s_seamless.png" % name
        if os.path.exists(fix):
            fixed = json.load(open(import_tile_sheet.SLOTS))["seamless"][name]
            print("  %d seamless tiles from %s" % (import_tile_sheet.overlay(sheet, fix, name, LAYOUT, fixed), fix))
        import_tile_sheet.make_seamless(sheet, LAYOUT, slots)
        print("  %d tiles moved onto the evened grass" % import_tile_sheet.reground(sheet, LAYOUT, old))
    import nature  # separate trees for forests, seamless cable tangles and their "over" cells (row 7)
    nature.forest(sheet, name, LAYOUT)
    nature.cables(sheet, name, LAYOUT)
    nature.outdoors(sheet, name, LAYOUT)  # tall grass and nature props outside; after cables, which it replaces
    nature.docks(sheet, name, LAYOUT)
    nature.roofs(sheet, name, LAYOUT)
    sheet.save(OUT % name)
    print("wrote", OUT % name)


def main() -> None:
    th = themes()
    th["default"] = {}
    names = sys.argv[1:] or sorted(th)
    for n in names:
        build(n, th[n])


if __name__ == "__main__":
    main()
