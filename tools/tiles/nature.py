"""Forests and cable tangles that don't show tile edges (2026-12-05).

Brandon, on the painted town: "You can easily tell where the borders end. The tree borders need to look like the
trees that are actually separated. Also, when walking through the 'cables' it should look like I'm submerged."

Called by build_tilesets.build() on the 32x32 atlas after the painted sheet is applied:

- forest(): for themes whose "tree" is a real tree, cuts the painted front-row tree (tree@edge) off its ground and
  saves it as assets/tiles/<theme>_tree.png (the tree, then the same tree mirrored). MapView draws one per tree
  cell, plus extra ones between cells inside the forest, so a forest reads as separate trees. The tiles under them
  become a dark forest floor (tree, tree#1) and plain ground (tree@edge, used along every side of a forest).
- cables(): writes cable_tangle's 2x2 pattern (atlas row 7, cells 0-3) and the "over" cells (row 7, cells 4-7)
  that MapView draws above a character standing in the tangle, so their legs disappear into the cables. Themes
  whose hot zone is a cable tangle get a seamless tangle drawn from the painted one's colors; other themes repeat
  their painted tile (its base and variant).
"""
import math
import os
import random

from PIL import Image

A = 32  # atlas tile size
FOREST_THEMES = {"town", "harbor", "terraces", "construction"}  # dead_zone keeps its painted twigs
TANGLE_THEMES = {"town", "harbor", "dead_zone"}
PATTERN = [(0, 7), (1, 7), (2, 7), (3, 7)]  # cable_tangle by (x % 2, y % 2): (0,0), (1,0), (0,1), (1,1)
OVER = [(4, 7), (5, 7), (6, 7), (7, 7)]
TREE_OUT = "assets/tiles/%s_tree.png"


def cell(sheet: Image.Image, xy: tuple) -> Image.Image:
    return sheet.crop((xy[0] * A, xy[1] * A, xy[0] * A + A, xy[1] * A + A))


def put(sheet: Image.Image, xy: tuple, im: Image.Image) -> None:
    sheet.paste(im, (xy[0] * A, xy[1] * A))


def dist(a, b) -> int:
    return abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])


def ground_palette(sheet: Image.Image, layout: dict) -> list:
    cols = set()
    for slot in ("grass", "grass#1", "grass#2", "grass#3"):
        for p in cell(sheet, layout[slot]).getdata():
            cols.add((p[0] // 4 * 4, p[1] // 4 * 4, p[2] // 4 * 4))
    return list(cols)


def near_ground(p, pal: list, tol: int = 36) -> bool:
    return any(dist(p, g) < tol for g in pal)


def cut_tree(edge: Image.Image, pal: list) -> Image.Image:
    """The tree in the front-row tile with its ground made clear. Canopies are close to the grass in color, so the
    cut follows the tree's dark outline instead: on each row, everything between the outermost outline pixels is
    tree. Then the biggest solid piece is kept (drops dark grass tufts)."""
    px = edge.load()
    floor = min(sum(g) for g in pal)
    dark = lambda p: sum(p[:3]) <= floor * 0.85
    solid = set()
    for y in range(A):
        xs = [x for x in range(A) if dark(px[x, y])]
        if len(xs) >= 2:
            solid |= {(x, y) for x in range(min(xs), max(xs) + 1)}
    for x in range(A):
        ys = [y for y in range(A) if dark(px[x, y])]
        if len(ys) >= 2:
            solid |= {(x, y) for y in range(min(ys), max(ys) + 1)}
    solid |= crown_hull(solid)
    best = set()
    seen = set()
    for start in solid:
        if start in seen:
            continue
        part, stack = set(), [start]
        while stack:
            q = stack.pop()
            if q in seen or q not in solid:
                continue
            seen.add(q)
            part.add(q)
            x, y = q
            stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        if len(part) > len(best):
            best = part
    outside, stack = set(), [(x, y) for x in range(A) for y in (0, A - 1)] + [(x, y) for y in range(A) for x in (0, A - 1)]
    while stack:  # fill holes: clear pixels the border can't reach are inside the tree
        q = stack.pop()
        if q in outside or q in best or not (0 <= q[0] < A and 0 <= q[1] < A):
            continue
        outside.add(q)
        stack += [(q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)]
    best = {(x, y) for x in range(A) for y in range(A)} - outside
    best -= ground_beside_trunk(px, best, dark)
    out = Image.new("RGBA", (A, A), (0, 0, 0, 0))
    for x, y in best:
        out.putpixel((x, y), px[x, y][:3] + (255,))
    return out


def ground_beside_trunk(px, tree: set, dark) -> set:
    """The row fill also catches the ground on either side of the trunk. Below the crown's widest row, flood in
    from the tile's sides and bottom through pixels colored like the tile's own ground (its lower border), so the
    tree sits on whatever grass is drawn under it (2026-12-05: on the repainted seamless grass the old ground showed
    as a paler square)."""
    if not tree:
        return set()
    rows = {}
    for x, y in tree:
        rows.setdefault(y, []).append(x)
    y_w = max(rows, key=lambda y: (max(rows[y]) - min(rows[y]), -y))
    border = [(0, y) for y in range(A // 2, A)] + [(A - 1, y) for y in range(A // 2, A)] + [(x, A - 1) for x in range(A)]
    ground = [px[q][:3] for q in border if not dark(px[q])]
    near = lambda p: not dark(p) and any(dist(p, g) < 30 for g in ground)
    seen, stack = set(), [q for q in border if q[1] > y_w]
    while stack:
        q = stack.pop()
        x, y = q
        if q in seen or not (0 <= x < A and y_w < y < A) or not near(px[q]):
            continue
        seen.add(q)
        stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return seen


def crown_hull(solid: set) -> set:
    """The crown is round, but its sunlit top often has no dark outline: fill up to the upper convex hull of the
    shape, from its top down to its widest row."""
    if not solid:
        return set()
    widths = {}
    for x, y in solid:
        widths.setdefault(y, []).append(x)
    y_w = max(widths, key=lambda y: (max(widths[y]) - min(widths[y]), -y))
    tops = {}
    for x, y in solid:
        if y <= y_w:
            tops[x] = min(tops.get(x, A), y)
    pts = sorted(tops.items())
    hull = []
    for p in pts:  # upper hull: y grows downward, so keep the chain turning the right way
        while len(hull) >= 2 and (hull[-1][0] - hull[-2][0]) * (p[1] - hull[-2][1]) - (hull[-1][1] - hull[-2][1]) * (p[0] - hull[-2][0]) <= 0:
            hull.pop()
        hull.append(p)
    out = set()
    for (x0, y0), (x1, y1) in zip(hull, hull[1:]):
        for x in range(x0, x1 + 1):
            top = y0 + (y1 - y0) * (x - x0) / max(1, x1 - x0)
            out |= {(x, y) for y in range(int(math.ceil(top - 0.01)), y_w + 1)}
    return out


def forest(sheet: Image.Image, theme: str, layout: dict) -> bool:
    if theme not in FOREST_THEMES:
        if os.path.exists(TREE_OUT % theme):
            os.remove(TREE_OUT % theme)
        return False
    pal = ground_palette(sheet, layout)
    tree = cut_tree(cell(sheet, layout["tree@edge"]), pal)
    strip = Image.new("RGBA", (A * 2, A), (0, 0, 0, 0))
    strip.paste(tree, (0, 0))
    strip.paste(tree.transpose(Image.FLIP_LEFT_RIGHT), (A, 0))
    strip.save(TREE_OUT % theme)
    # Forest floor: the darkest leaf color, with a little of the painted canopy showing through.
    canopy = cell(sheet, layout["tree"]).convert("RGB")
    floor = Image.eval(canopy, lambda v: int(v * 0.42))
    put(sheet, layout["tree"], floor.convert("RGBA"))
    put(sheet, layout["tree#1"], floor.transpose(Image.FLIP_LEFT_RIGHT).convert("RGBA"))
    put(sheet, layout["tree@edge"], cell(sheet, layout["grass"]))
    return True


def tangle_colors(t: Image.Image) -> tuple:
    """(outline, [(main, shade, light), ...]) from the painted tangle: its darkest color, and the most common
    color of each cable hue (blue, orange/yellow, grey, green, red) it uses."""
    counts = {}
    for p in t.convert("RGB").getdata():
        q = (p[0] // 8 * 8, p[1] // 8 * 8, p[2] // 8 * 8)
        counts[q] = counts.get(q, 0) + 1
    outline = min(counts, key=lambda q: sum(q))
    groups = {}
    for q, n in counts.items():
        r, g, b = q
        hi, lo = max(q), min(q)
        if hi < 70:
            continue
        if hi - lo < 28:
            key = "grey"
        elif b >= r and b >= g:
            key = "blue"
        elif r >= g and r >= b and g < r * 0.75:
            key = "red" if g < r * 0.45 else "orange"
        elif r >= b and g >= b and r > 150:
            key = "orange"
        else:
            key = "green"
        groups.setdefault(key, []).append((n, q))
    cables = []
    for key in ("blue", "orange", "grey", "red", "green"):
        if key not in groups or sum(n for n, _ in groups[key]) < 20:
            continue
        main = max(groups[key])[1]
        cables.append((main, tuple(int(v * 0.62) for v in main), tuple(min(255, int(v * 1.25) + 18) for v in main)))
        if key == "green":
            break
    return outline, cables[:3] or [((80, 120, 220), (50, 75, 140), (140, 170, 255))]


def draw_tangle(ground: Image.Image, outline: tuple, cables: list, seed: int) -> tuple:
    """A 64x64 tangle that wraps on every side. Returns (image, mask of cable pixels)."""
    size = A * 2
    im = Image.new("RGBA", (size, size))
    deep = Image.eval(ground.convert("RGB"), lambda v: int(v * 0.3)).convert("RGBA")  # the inside of the pile
    for y in (0, A):
        for x in (0, A):
            im.paste(deep, (x, y))
    px = im.load()
    mask = [[False] * size for _ in range(size)]
    rng = random.Random(seed)

    def dot(cx, cy, rad, col):
        for dy in range(-3, 4):
            for dx in range(-3, 4):
                if dx * dx + dy * dy <= rad * rad:
                    x, y = int(round(cx + dx)) % size, int(round(cy + dy)) % size
                    px[x, y] = col + (255,)
                    mask[y][x] = True

    # 2026-12-05 (Brandon: the tangles "still look messy"): fewer, thicker cables, and the ones lower in the pile
    # drawn darker so it reads as a heap with depth instead of flat noodles.
    n = 12
    heads = [(1, 0), (0, 1), (1, 1), (1, -1)]   # across, down and both diagonals; each wraps once per 64 pixels
    lines = []
    for i in range(n):
        # Wiggles in both directions, kept gentle enough (slope under 1) that a cable never folds back on itself.
        wig = [[(k, rng.uniform(1.5, 5.0) / k, rng.uniform(0, 6.28)) for k in (1, 2)] for _ in range(2)]
        lines.append((heads[i % 4], (rng.uniform(0, size), rng.uniform(0, size)), wig, cables[i % len(cables)]))
    rng.shuffle(lines)
    for depth, ((hx, hy), (x0, y0), wig, (main, shade, light)) in enumerate(lines):
        dim = 0.45 + 0.55 * depth / (n - 1)   # bottom of the pile in shadow, top in the light
        tone = lambda col: tuple(int(v * dim) for v in col)
        wave = lambda w, t: sum(amp * math.sin(2 * math.pi * k * t / size + ph) for k, amp, ph in w)
        pts = [(x0 + hx * t + wave(wig[0], t), y0 + hy * t + wave(wig[1], t)) for t in (s / 4.0 for s in range(size * 4))]
        across = hx != 0
        for x, y in pts:  # its shadow on what's under it
            dot(x + (0 if across else 1.5), y + (1.5 if across else 0), 2.6, tone(tuple(int(v * 0.5) for v in outline)))
        for x, y in pts:
            dot(x, y, 2.8, outline)
        for x, y in pts:
            dot(x, y, 1.9, tone(shade))
        for x, y in pts:
            dot(x - (0 if across else 0.7), y - (0.7 if across else 0), 1.1, tone(main))
        for x, y in pts[::2]:
            dot(x - (0 if across else 1.3), y - (1.3 if across else 0), 0.4, tone(light))
    return im, mask


def over_tile(tile: Image.Image, is_cable) -> Image.Image:
    """What's drawn above a character standing in the tangle: nothing on the top part of the tile, cable
    pixels in the middle band (a ragged edge), everything near the bottom (their legs)."""
    out = Image.new("RGBA", (A, A), (0, 0, 0, 0))
    src = tile.load()
    for y in range(A):
        for x in range(A):
            if y >= 22 or (y >= 14 and is_cable(x, y)):
                out.putpixel((x, y), src[x, y])
    return out


def cables(sheet: Image.Image, theme: str, layout: dict) -> None:
    pal = ground_palette(sheet, layout)
    if theme in TANGLE_THEMES:
        outline, cols = tangle_colors(cell(sheet, layout["cable_tangle"]))
        big, mask = draw_tangle(cell(sheet, layout["grass"]), outline, cols, sum(map(ord, theme)))
        for i, xy in enumerate(PATTERN):
            ox, oy = (i % 2) * A, (i // 2) * A
            tile = big.crop((ox, oy, ox + A, oy + A))
            put(sheet, xy, tile)
            put(sheet, OVER[i], over_tile(tile, lambda x, y, ox=ox, oy=oy: mask[oy + y][ox + x]))
        put(sheet, layout["cable_tangle"], cell(sheet, PATTERN[0]))
        put(sheet, layout["cable_tangle#1"], cell(sheet, PATTERN[3]))
        return
    looks = [cell(sheet, layout["cable_tangle"]), cell(sheet, layout["cable_tangle#1"])]
    for i, xy in enumerate(PATTERN):
        tile = looks[(i + i // 2) % 2]
        put(sheet, xy, tile)
        tp = tile.load()
        put(sheet, OVER[i], over_tile(tile, lambda x, y, tp=tp: not near_ground(tp[x, y], pal)))


PLANK_THEMES = {"harbor"}  # "path" is dock planks


def docks(sheet: Image.Image, theme: str, layout: dict) -> None:
    """Dock planks whose boards line up from tile to tile (2026-12-05: the painted variants put their boards and
    nails at different heights, so every join showed). The variants become the base tile and its mirror image:
    same board lines, nail rows at either end like real plank joints."""
    if theme not in PLANK_THEMES:
        return
    base = cell(sheet, layout["path"])
    put(sheet, layout["path#1"], base.transpose(Image.FLIP_LEFT_RIGHT))
    put(sheet, layout["path#2"], base)


def roofs(sheet: Image.Image, theme: str, layout: dict) -> None:
    """Roof tiles that stack (2026-12-05: painted roofs carry their own outline and eave in their top and bottom
    rows, so a roof two tiles tall showed a band across its middle). Rows touching the top or bottom edge that are
    much darker or brighter than the middle of the tile take the row 8 pixels further in (roof patterns repeat about
    that often). MapView's DepthView draws the ridge and eave once, around the whole roof."""
    for slot in ("roof_red", "roof_blue"):
        tile = cell(sheet, layout[slot])
        lum = [sum(sum(tile.getpixel((x, y))[:3]) for x in range(A)) / A for y in range(A)]
        mid = sorted(lum[8:24])[8]
        off = lambda y: lum[y] < mid * 0.85 or lum[y] > mid * 1.06
        band = []
        for ys in (range(A), range(A - 1, -1, -1)):
            for y in ys:
                if not off(y) or y in band or len(band) > 10:
                    break
                band.append(y)
        fixed = tile.copy()
        for y in band:
            src = y + 8 if y < A // 2 else y - 8
            while src in band:
                src += 8 if y < A // 2 else -8
            fixed.paste(tile.crop((0, src, A, src + 1)), (0, y))
        put(sheet, layout[slot], fixed)


# ---------------------------------------------------------------------------------------------------------------
# Outdoors (2026-12-05, Brandon: "keep the IT related equipment inside the buildings and then on the outside, have
# like the 'tall grass' type that forgelings live in"). In these themes the hot zone (tile name cable_tangle, still
# behavior hot_zone) is drawn as tall grass, and the props are nature: bush, boulder, stump, flowering bush, and
# walkable pebbles and mushrooms. Indoor themes (and Route 1's service corridor) keep their cables and IT gear.
OUTDOOR = {"town", "harbor", "terraces", "construction", "cloud", "security", "turbine_hall", "dead_zone"}


def main_color(im: Image.Image) -> tuple:
    counts = {}
    for p in im.convert("RGB").getdata():
        q = (p[0] // 6 * 6, p[1] // 6 * 6, p[2] // 6 * 6)
        counts[q] = counts.get(q, 0) + 1
    return max(counts, key=counts.get)


def scale(col: tuple, k: float, add: int = 0) -> tuple:
    return tuple(max(0, min(255, int(v * k) + add)) for v in col[:3])


def mix(a: tuple, b: tuple, t: float) -> tuple:
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def grass_ramp(g: tuple) -> dict:
    """Tall grass colors from the area's ground grass: a little deeper and more saturated, like the handheld games."""
    sat = tuple(int(v + (v - sum(g) / 3) * 0.35) for v in g)
    return {"out": scale(sat, 0.26), "dark": scale(sat, 0.58), "mid": scale(sat, 0.8), "light": scale(mix(sat, (230, 240, 140), 0.25), 1.0, 8),
            "floor": scale(sat, 0.42)}


def clump(px, mask: dict, ox: int, oy: int, ramp: dict, blades: list) -> None:
    """One clump of tall grass whose bottom row is oy + 15: blades as (base x, tip x, tip y, base width), back to
    front. Each blade is lit on its left, shaded on its right and dark at its base; blades are outlined."""
    owner = {}
    for i, (bx, tx, ty, w) in enumerate(blades):
        for y in range(ty, 16):
            f = (y - ty) / max(1, 15 - ty)
            cx = tx + (bx - tx) * f
            hw = w / 2 * f + 0.35
            for x in range(int(cx - hw - 1), int(cx + hw + 2)):
                if abs(x + 0.5 - cx) <= hw:
                    owner[(x, y)] = (i, (x + 0.5 - cx) / max(hw, 0.6), y)
    for (x, y), (i, u, _) in owner.items():
        if y >= 14:
            col = ramp["dark"]
        elif u < -0.35:
            col = ramp["light"]
        elif u > 0.35:
            col = ramp["dark"]
        else:
            col = ramp["mid"]
        left = owner.get((x - 1, y))
        if left is not None and left[0] < i and u < -0.35:
            col = ramp["out"]  # where a front blade overlaps one behind it
        X, Y = (ox + x) % A, (oy + y) % A
        px[X, Y] = col + (255,)
        mask[(X, Y)] = True
    for (x, y) in list(owner):
        for d in ((1, 0), (-1, 0), (0, -1), (1, -1), (-1, -1)):
            q = (x + d[0], y + d[1])
            if q not in owner and q[1] < 16:
                X, Y = (ox + q[0]) % A, (oy + q[1]) % A
                if not mask.get((X, Y)) or mask[(X, Y)] == "edge":
                    px[X, Y] = ramp["out"] + (255,)
                    mask[(X, Y)] = "edge"


# Clumps fan out from a narrow base, outer blades leaning out and shorter, so each reads as a tuft.
BACK = [(5, 0, 6, 4), (11, 16, 6, 4), (6, 3, 2, 5), (10, 13, 2, 5), (8, 8, 0, 5)]
FRONT = [(5, -1, 5, 4), (11, 17, 5, 4), (6, 2, 1, 5), (10, 14, 1, 5), (8, 8, 3, 6)]


def tall_grass(g: tuple) -> tuple:
    """One 32x32 tile of tall grass (it repeats seamlessly) and its mask of blade pixels."""
    ramp = grass_ramp(g)
    im = Image.new("RGBA", (A, A), ramp["floor"] + (255,))
    px = im.load()
    mask = {}
    for ox in (-8, 8, 24):
        clump(px, mask, ox, 0, ramp, BACK)
    for ox in (0, 16):
        clump(px, mask, ox, 16, ramp, FRONT)
    return im, mask


def over_grass(tile: Image.Image, mask: dict) -> Image.Image:
    """Drawn above someone standing in tall grass: the front row of blades, so their legs and waist disappear."""
    out = Image.new("RGBA", (A, A), (0, 0, 0, 0))
    src = tile.load()
    for y in range(A):
        for x in range(A):
            if y >= 24 or (y >= 15 and mask.get((x, y))):
                out.putpixel((x, y), src[x, y])
    return out


def blob(size: tuple, circles: list) -> dict:
    """Pixels inside any of the circles (cx, cy, r) -> the circle it's most inside (for shading)."""
    out = {}
    for y in range(size[1]):
        for x in range(size[0]):
            best = None
            for c in circles:
                d = ((x + 0.5 - c[0]) ** 2 + (y + 0.5 - c[1]) ** 2) ** 0.5 / c[2]
                if d <= 1 and (best is None or d < best[0]):
                    best = (d, c)
            if best:
                out[(x, y)] = best[1]
    return out


def shade_blob(im: Image.Image, shape: dict, ramp: list, outline: tuple, speckle: int = 0, seed: int = 1) -> None:
    """Paints a blob lit from the top left: ramp is dark -> light (4 colors). speckle adds leaf clusters."""
    px = im.load()
    rng = random.Random(seed)
    for (x, y), (cx, cy, r) in shape.items():
        nx, ny = (x + 0.5 - cx) / r, (y + 0.5 - cy) / r
        lit = -0.6 * nx - 0.8 * ny  # light from the top left
        k = 0 if lit < -0.35 else 1 if lit < 0.15 else 2 if lit < 0.55 else 3
        if speckle and rng.random() < speckle / 100:
            k = min(3, k + 1) if rng.random() < 0.6 else max(0, k - 1)
        px[x, y] = ramp[k] + (255,)
    for (x, y) in shape:
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + d[0], y + d[1])
            if q not in shape and 0 <= q[0] < A and 0 <= q[1] < A:
                px[q] = outline + (255,)


def ground_shadow(im: Image.Image, cx: float, cy: float, rx: float, ry: float) -> None:
    px = im.load()
    for y in range(A):
        for x in range(A):
            if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1:
                px[x, y] = scale(px[x, y], 0.7) + (255,)


def nature_props(grass: Image.Image, g: tuple) -> dict:
    ramp = grass_ramp(g)
    leaf = [ramp["dark"], scale(ramp["mid"], 0.92), ramp["mid"], ramp["light"]]
    out_leaf = ramp["out"]
    tile = lambda: grass.copy().convert("RGBA")
    props = {}
    # Bush: a round shrub.
    im = tile()
    ground_shadow(im, 18, 27, 12, 4)
    shade_blob(im, blob((A, A), [(16, 17, 10), (10, 20, 7), (22, 20, 7), (16, 11, 7)]), leaf, out_leaf, 22, 3)
    props["prop_a"] = im
    # Boulder.
    stone = mix(g, (150, 150, 150), 0.8)
    im = tile()
    ground_shadow(im, 18, 27, 12, 4)
    rock = blob((A, A), [(15, 20, 9), (21, 22, 7), (11, 23, 6)])
    shade_blob(im, rock, [scale(stone, 0.55), scale(stone, 0.75), stone, scale(stone, 1.15, 12)], scale(stone, 0.28), 8, 5)
    p = im.load()
    for x, y in ((14, 16), (15, 17), (15, 18), (16, 19), (20, 21), (21, 22)):  # a crack
        p[x, y] = scale(stone, 0.4) + (255,)
    props["prop_b"] = im
    # Tree stump with rings.
    wood, bark = (178, 132, 82), (112, 74, 44)
    im = tile()
    ground_shadow(im, 18, 27, 11, 4)
    p = im.load()
    for y in range(14, 27):
        for x in range(8, 25):
            if abs(x + 0.5 - 16) <= 8 - (1 if y > 24 else 0):
                p[x, y] = (scale(bark, 1.15) if x < 12 else bark if x < 21 else scale(bark, 0.75)) + (255,)
    for x in range(9, 24, 4):
        for y in range(16, 26):
            p[x, y] = scale(bark, 0.6) + (255,)
    top = blob((A, A), [(16, 14, 8)])
    top = {k: v for k, v in top.items() if abs(k[1] + 0.5 - 14) <= 4.2}
    for (x, y) in top:
        d = ((x + 0.5 - 16) ** 2 + ((y + 0.5 - 14) * 2) ** 2) ** 0.5
        p[x, y] = (wood if int(d) % 3 else scale(wood, 0.78)) + (255,)
    for (x, y) in list(top) + [(x, y) for y in range(14, 27) for x in range(8, 25) if abs(x + 0.5 - 16) <= 8 - (1 if y > 24 else 0)]:
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + d[0], y + d[1])
            if q not in top and not (14 <= q[1] < 27 and abs(q[0] + 0.5 - 16) <= 8 - (1 if q[1] > 24 else 0)) and 0 <= q[0] < A and 0 <= q[1] < A:
                p[q] = scale(bark, 0.35) + (255,)
    props["prop_c"] = im
    # Flowering bush.
    im = tile()
    ground_shadow(im, 18, 27, 12, 4)
    shape = blob((A, A), [(16, 18, 9), (10, 21, 6), (22, 21, 6), (16, 12, 6)])
    shade_blob(im, shape, leaf, out_leaf, 18, 7)
    p = im.load()
    rng = random.Random(11)
    spots = [k for k in shape if 2 < k[0] < 29 and k[1] < 25]
    for _ in range(9):
        x, y = rng.choice(spots)
        for q, col in (((x, y), (236, 92, 104)), ((x + 1, y), (250, 160, 170)), ((x, y + 1), (180, 56, 72))):
            if q in shape:
                p[q] = col + (255,)
    props["prop_d"] = im
    # Walkable: pebbles and a clover tuft.
    im = tile()
    p = im.load()
    for cx, cy, r in ((9, 22, 2.2), (14, 24, 1.6), (22, 12, 2.0)):
        peb = blob((A, A), [(cx, cy, r)])
        for (x, y) in peb:
            p[x, y] = (scale(stone, 1.1, 10) if y + 0.5 < cy and x + 0.5 < cx else stone) + (255,)
        p[int(cx), int(cy + r)] = scale(stone, 0.45) + (255,)
    for x, y in ((20, 22), (21, 21), (22, 22), (21, 23), (19, 21), (23, 21)):
        p[x, y] = (ramp["light"] if (x + y) % 2 else ramp["dark"]) + (255,)
    props["decor_a"] = im
    # Walkable: two mushrooms.
    im = tile()
    p = im.load()
    cap, spot, stem = (200, 70, 56), (250, 236, 220), (236, 222, 196)
    for cx, cy, r in ((12, 19, 4.5), (21, 23, 3.2)):
        for y in range(int(cy), int(cy + r * 1.1)):
            for x in range(int(cx - r * 0.35), int(cx + r * 0.35) + 1):
                p[x, y] = (stem if x < cx else scale(stem, 0.85)) + (255,)
        hat = {k: v for k, v in blob((A, A), [(cx, cy, r)]).items() if k[1] + 0.5 <= cy}
        for (x, y) in hat:
            p[x, y] = (scale(cap, 1.15) if x < cx - 1 and y < cy - r / 2 else cap) + (255,)
        p[int(cx - r / 3), int(cy - r / 2)] = spot + (255,)
        p[int(cx + r / 3), int(cy - r / 3)] = spot + (255,)
        for (x, y) in hat:
            for d in ((1, 0), (-1, 0), (0, -1)):
                q = (x + d[0], y + d[1])
                if q not in hat and p[q][:3] != stem and p[q][:3] != scale(stem, 0.85):
                    p[q] = scale(cap, 0.35) + (255,)
    props["decor_b"] = im
    return props


def outdoors(sheet: Image.Image, theme: str, layout: dict) -> bool:
    if theme not in OUTDOOR:
        return False
    grass = cell(sheet, layout["grass"])
    g = main_color(grass)
    tile, mask = tall_grass(g)
    over = over_grass(tile, mask)
    for i in range(4):
        put(sheet, PATTERN[i], tile)
        put(sheet, OVER[i], over)
    put(sheet, layout["cable_tangle"], tile)
    put(sheet, layout["cable_tangle#1"], tile)
    for slot, im in nature_props(grass, g).items():
        put(sheet, layout[slot], im)
    return True
