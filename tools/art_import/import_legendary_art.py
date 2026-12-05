"""Turns a legendary's big painted art into game sprites. Needs Pillow (the Aseprite MCP venv has it):

    PY=/Volumes/BlueHD/aseprite-build/aseprite-mcp/.venv/bin/python
    $PY -I tools/art_import/import_legendary_art.py title art_src/forgelings/00-Pyrewall/pyrewall_title.png pyrewall
    $PY -I tools/art_import/import_legendary_art.py overworld art_src/forgelings/00-Pyrewall/pyrewall_overworld.png pyrewall

title: the title-screen hero (scripts/ui/title/title_hero.gd). Writes assets/sprites/title/<id>_title.png
  (magenta background removed, <= 32 colors, --size square) and <id>_title_kinds.png (red = kind * 40:
  1 flicker, 3 core pulse, 4 eye blink), the map legendary_sprite.gdshader reads.
overworld: a strip of poses side by side on magenta (idle, idle, then the wings opening). Writes
  assets/sprites/overworld/<id>_overworld.png: one row of --cell frames (default 40x32), each pose
  scaled the same, centered and standing on the cell's bottom, <= 16 colors shared by every frame
  (scripts/overworld/events/legendary_event.gd).

The source art isn't on an exact pixel grid, so each output pixel is the most common color of its
block (center 60%, so block edges don't smear neighbours together). Which pixels animate comes from
color plus a per-hero region list below, because yellow flame and yellow tail feathers are the same
color and only position tells them apart.
"""
import argparse
from collections import Counter
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FLICKER, CORE, EYE = 1, 3, 4

# Regions as fractions of the image (x0, y0, x1, y1).
HEROES = {
    "pyrewall": {
        # Fire in the brick windows of both wings, and the sparks under the feet.
        "flicker": [(0.0, 0.18, 0.33, 0.62), (0.67, 0.18, 1.0, 0.62),
                    (0.16, 0.91, 0.23, 1.0), (0.41, 0.91, 0.47, 1.0), (0.53, 0.91, 0.59, 1.0), (0.77, 0.91, 0.84, 1.0)],
        # The padlock on the chest and the two keyholes in the tail.
        "core": [(0.0, 0.0, 1.0, 1.0)],
        # The eye whites.
        "eye": [(0.44, 0.15, 0.53, 0.23)],
    },
}


def is_background(c):
    r, g, b = c[:3]
    return r > 170 and b > 170 and g < 110


def is_flame(c):
    r, g, b = c[:3]
    return r > 225 and g > 165 and b < 140


def is_cyan(c):
    r, g, b = c[:3]
    return b > r + 50 and g > r + 30


def is_white(c):
    r, g, b = c[:3]
    return r > 215 and g > 215 and b > 200


def inside(fx, fy, regions):
    return any(x0 <= fx < x1 and y0 <= fy < y1 for x0, y0, x1, y1 in regions)


def downsample(src: Image.Image, out_w: int, out_h: int) -> Image.Image:
    w, h = src.size
    out = Image.new("RGBA", (out_w, out_h))
    px = src.load()
    bw, bh = w / out_w, h / out_h
    for oy in range(out_h):
        for ox in range(out_w):
            x0, x1 = int((ox + 0.2) * bw), max(int((ox + 0.8) * bw), int((ox + 0.2) * bw) + 1)
            y0, y1 = int((oy + 0.2) * bh), max(int((oy + 0.8) * bh), int((oy + 0.2) * bh) + 1)
            # Bucket to 4 bits a channel so near-identical shades vote together.
            votes = Counter()
            real = {}
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = px[min(x, w - 1), min(y, h - 1)][:3]
                    key = (c[0] >> 4, c[1] >> 4, c[2] >> 4)
                    votes[key] += 1
                    real.setdefault(key, c)
            c = real[votes.most_common(1)[0][0]]
            out.putpixel((ox, oy), (0, 0, 0, 0) if is_background(c) else (*c, 255))
    return out


def reduce_colors(img: Image.Image, colors: int) -> Image.Image:
    """k-means over the opaque colors, each weighted by the square root of its pixel count so small
    accents (padlock cyan, eye white) keep a slot; seeded farthest-first, centers snapped to real colors."""
    counts = Counter(p[:3] for p in img.get_flattened_data() if p[3])
    pts = list(counts)
    wts = [counts[p] ** 0.5 for p in pts]

    def dist(a, b):
        return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2

    centers = [max(pts, key=lambda p: counts[p])]
    while len(centers) < min(colors, len(pts)):
        centers.append(max(pts, key=lambda p: min(dist(p, c) for c in centers)))
    for _ in range(12):
        sums = [[0.0, 0.0, 0.0, 0.0] for _ in centers]
        for p, w in zip(pts, wts):
            i = min(range(len(centers)), key=lambda j: dist(p, centers[j]))
            s = sums[i]
            s[0] += p[0] * w; s[1] += p[1] * w; s[2] += p[2] * w; s[3] += w
        centers = [(s[0] / s[3], s[1] / s[3], s[2] / s[3]) if s[3] else c for s, c in zip(sums, centers)]
    centers = [min(pts, key=lambda p: dist(p, c)) for c in centers]
    out = img.copy()
    snap = {p: min(centers, key=lambda c: dist(p, c)) for p in pts}
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            c = img.getpixel((x, y))
            if c[3]:
                out.putpixel((x, y), (*snap[c[:3]], 255))
    return out


def kinds_for(img: Image.Image, rules: dict) -> Image.Image:
    w, h = img.size
    kinds = Image.new("RGBA", (w, h), (0, 0, 0, 255))  # opaque: the importer bleeds colors into clear pixels
    for y in range(h):
        for x in range(w):
            c = img.getpixel((x, y))
            if c[3] == 0:
                continue
            fx, fy = (x + 0.5) / w, (y + 0.5) / h
            k = 0
            if is_cyan(c) and inside(fx, fy, rules.get("core", [])):
                k = CORE
            elif is_white(c) and inside(fx, fy, rules.get("eye", [])):
                k = EYE
            elif is_flame(c) and inside(fx, fy, rules.get("flicker", [])):
                k = FLICKER
            kinds.putpixel((x, y), (k * 40, 0, 0, 255))
    # The pupil: pixels with eye white on both sides (across or up/down) close with the lid too.
    eye = {(x, y) for y in range(h) for x in range(w) if kinds.getpixel((x, y))[0] == EYE * 40}
    for y in range(h):
        for x in range(w):
            if (x, y) not in eye and img.getpixel((x, y))[3] and inside((x + 0.5) / w, (y + 0.5) / h, rules.get("eye", [])):
                row = any((x - d, y) in eye for d in (1, 2)) and any((x + d, y) in eye for d in (1, 2))
                col = any((x, y - d) in eye for d in (1, 2)) and any((x, y + d) in eye for d in (1, 2))
                if row or col:
                    kinds.putpixel((x, y), (EYE * 40, 0, 0, 255))
    return kinds


def find_poses(src: Image.Image) -> list:
    """(x0, y0, x1, y1) of each pose: runs of columns with art in them, wider than 20 px."""
    w, h = src.size
    px = src.load()
    cols = [any(not is_background(px[x, y]) for y in range(0, h, 2)) for x in range(w)]
    boxes, start = [], None
    for x, used in enumerate(cols + [False]):
        if used and start is None:
            start = x
        elif not used and start is not None:
            if x - start > 20:
                ys = [y for y in range(h) if any(not is_background(px[c, y]) for c in range(start, x, 2))]
                boxes.append((start, min(ys), x, max(ys) + 1))
            start = None
    return boxes


def overworld(a) -> None:
    src = Image.open(a.source).convert("RGBA")
    cw, ch = a.cell
    poses = find_poses(src)
    top = min(b[1] for b in poses)
    bottom = max(b[3] for b in poses)
    scale = (bottom - top) / ch  # source px per sprite px: the tallest pose fills the cell height
    strip = Image.new("RGBA", (cw * len(poses), ch), (0, 0, 0, 0))
    for i, (x0, _y0, x1, _y1) in enumerate(poses):
        cx = (x0 + x1) / 2.0
        box = (round(cx - cw * scale / 2), top, round(cx + cw * scale / 2), bottom)
        frame = downsample(src.crop(box), cw, ch)
        strip.alpha_composite(frame, (i * cw, 0))
    strip = reduce_colors(strip, a.colors)
    out_dir = ROOT / "assets/sprites/overworld"
    out_dir.mkdir(parents=True, exist_ok=True)
    strip.save(out_dir / f"{a.id}_overworld.png")
    used = len({p for p in strip.get_flattened_data() if p[3]})
    print(f"wrote {a.id}_overworld.png: {len(poses)} frames of {cw}x{ch}, {used} colors")


def title(a) -> None:
    src = Image.open(a.source).convert("RGBA")
    img = reduce_colors(downsample(src, a.size, a.size), a.colors)
    out_dir = ROOT / "assets/sprites/title"
    out_dir.mkdir(parents=True, exist_ok=True)
    img.save(out_dir / f"{a.id}_title.png")
    kinds = kinds_for(img, HEROES.get(a.id, {}))
    kinds.save(out_dir / f"{a.id}_title_kinds.png")
    counts = Counter(p[0] // 40 for p in kinds.get_flattened_data())
    used = len({p for p in img.get_flattened_data() if p[3]})
    print(f"wrote {a.id}_title.png {img.size[0]}x{img.size[1]}, {used} colors; "
          f"animated pixels: flicker {counts[FLICKER]}, core {counts[CORE]}, eye {counts[EYE]}")


def main() -> None:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="mode", required=True)
    t = sub.add_parser("title")
    t.add_argument("source")
    t.add_argument("id")
    t.add_argument("--size", type=int, default=120)
    t.add_argument("--colors", type=int, default=32)
    o = sub.add_parser("overworld")
    o.add_argument("source")
    o.add_argument("id")
    o.add_argument("--cell", type=int, nargs=2, default=[40, 32])
    o.add_argument("--colors", type=int, default=16)
    a = ap.parse_args()
    title(a) if a.mode == "title" else overworld(a)


if __name__ == "__main__":
    main()
