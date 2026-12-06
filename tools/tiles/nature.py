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
    for y in (0, A):
        for x in (0, A):
            im.paste(ground, (x, y))
    px = im.load()
    mask = [[False] * size for _ in range(size)]
    rng = random.Random(seed)

    def dot(cx, cy, rad, col):
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                if dx * dx + dy * dy <= rad * rad:
                    x, y = int(round(cx + dx)) % size, int(round(cy + dy)) % size
                    px[x, y] = col + (255,)
                    mask[y][x] = True

    lines = []
    for i in range(14):
        lines.append((i % 2 == 0, (i * 9 + rng.randint(0, 8)) % size, rng.choice([1, 2]), rng.uniform(3, 7),
                      rng.uniform(0, 6.28), rng.choice([1, 2, 3]), rng.uniform(1, 3), rng.uniform(0, 6.28),
                      cables[i % len(cables)]))
    rng.shuffle(lines)
    for across, base, k1, a1, p1, k2, a2, p2, (main, shade, light) in lines:
        pts = []
        for s in range(size * 4):
            t = s / 4.0
            off = base + a1 * math.sin(2 * math.pi * k1 * t / size + p1) + a2 * math.sin(2 * math.pi * k2 * t / size + p2)
            pts.append((t, off) if across else (off, t))
        for x, y in pts:
            dot(x, y, 2.2, outline)
        for x, y in pts:
            dot(x, y, 1.2, shade)
        for x, y in pts:
            dot(x - (0 if across else 0.6), y - (0.6 if across else 0), 0.7, main)
        for x, y in pts[::3]:
            dot(x - (0 if across else 1), y - (1 if across else 0), 0.3, light)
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
