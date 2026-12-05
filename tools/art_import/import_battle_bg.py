"""Import a generated battle background (docs/art-prompts/11-battle-backgrounds.md).

The source image is magenta with three separate parts: the scene (the biggest) and two pads to its right
(the upper one is the enemy's, the lower one the player's). This cuts them apart, snaps them to clean art
pixels (the scene becomes exactly 320x214; the pads use the same pixel size), keys the magenta out of the
pads, and gives all three one shared palette of at most 32 colors.

Run with any Python that has Pillow (e.g. the Aseprite MCP's venv), from the repo root:

    python tools/art_import/import_battle_bg.py art_src/battle_bg/route_1.png [more.png ...]

Writes assets/battle_bg/<name>.png, <name>_pad_foe.png and <name>_pad_player.png, where <name> is the source
file name (a map id, optionally ending in _err for the corrupted version). Then run
`godot --headless --import` so Godot picks up the new files.
"""
import argparse
import os
from collections import Counter

from PIL import Image

SCENE_SIZE = (320, 214)
COLORS = 32
OUT_DIR = "assets/battle_bg"


def is_magenta(p) -> bool:
    r, g, b = p[:3]
    return r > 170 and b > 170 and g < 110 and abs(r - b) < 90


def find_parts(im: Image.Image) -> list:
    """Bounding boxes of the non-magenta blobs, found on a coarse grid, then tightened pixel by pixel."""
    w, h = im.size
    px = im.load()
    step = 4
    seen = set()
    parts = []
    for y in range(0, h, step):
        for x in range(0, w, step):
            if (x, y) in seen or is_magenta(px[x, y]):
                continue
            stack = [(x, y)]
            seen.add((x, y))
            box = [x, y, x, y]
            count = 0
            while stack:
                a, b = stack.pop()
                count += 1
                box = [min(box[0], a), min(box[1], b), max(box[2], a), max(box[3], b)]
                for da, db in ((step, 0), (-step, 0), (0, step), (0, -step)):
                    c = (a + da, b + db)
                    if 0 <= c[0] < w and 0 <= c[1] < h and c not in seen and not is_magenta(px[c]):
                        seen.add(c)
                        stack.append(c)
            if count > 200:
                parts.append((count, _tighten(im, box, step)))
    parts.sort(reverse=True)
    return [box for _, box in parts]


def _tighten(im: Image.Image, box: list, step: int) -> tuple:
    px = im.load()
    w, h = im.size
    x0, y0 = max(0, box[0] - step), max(0, box[1] - step)
    x1, y1 = min(w - 1, box[2] + step), min(h - 1, box[3] + step)
    xs, ys = [], []
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not is_magenta(px[x, y]):
                xs.append(x)
                ys.append(y)
    return (min(xs), min(ys), max(xs) + 1, max(ys) + 1)


def resample(im: Image.Image, box: tuple, out_size: tuple, keyed: bool) -> Image.Image:
    """One art pixel per cell: the most common color in the middle of the cell (ignores the soft edges that
    image generators leave between pixels). With keyed=True, cells that are mostly magenta become clear."""
    x0, y0, x1, y1 = box
    cw = (x1 - x0) / out_size[0]
    ch = (y1 - y0) / out_size[1]
    px = im.load()
    out = Image.new("RGBA", out_size)
    o = out.load()
    for j in range(out_size[1]):
        for i in range(out_size[0]):
            ax, bx = x0 + i * cw, x0 + (i + 1) * cw
            ay, by = y0 + j * ch, y0 + (j + 1) * ch
            sx = range(int(ax + cw * 0.25), max(int(ax + cw * 0.25) + 1, int(bx - cw * 0.25)))
            sy = range(int(ay + ch * 0.25), max(int(ay + ch * 0.25) + 1, int(by - ch * 0.25)))
            samples = [px[min(x, im.width - 1), min(y, im.height - 1)][:3] for y in sy for x in sx]
            if keyed:
                mag = sum(1 for s in samples if is_magenta(s))
                if mag * 2 >= len(samples):
                    o[i, j] = (0, 0, 0, 0)
                    continue
                samples = [s for s in samples if not is_magenta(s)]
            # Bucket near-identical colors so noise doesn't split the vote.
            votes = Counter((r >> 3, g >> 3, b >> 3) for r, g, b in samples)
            key = votes.most_common(1)[0][0]
            pick = [s for s in samples if (s[0] >> 3, s[1] >> 3, s[2] >> 3) == key]
            n = len(pick)
            o[i, j] = (sum(s[0] for s in pick) // n, sum(s[1] for s in pick) // n, sum(s[2] for s in pick) // n, 255)
    return out


def _drop_frame_line(img: Image.Image) -> None:
    """Generators often outline the whole scene; the game extends the scene's edges on wide screens, so the
    outermost rows and columns copy their inner neighbors instead."""
    w, h = img.size
    px = img.load()
    for x in range(w):
        px[x, 0] = px[x, 1]
        px[x, h - 1] = px[x, h - 2]
    for y in range(h):
        px[0, y] = px[1, y]
        px[w - 1, y] = px[w - 2, y]


def shared_palette(images: list, colors: int) -> Image.Image:
    """A palette picked from the opaque pixels of all the parts together. Each color counts with the square
    root of how often it appears, so small accents (cable colors, LEDs) keep a slot instead of being
    swallowed by big walls and floors (the same idea as polish_sheet.py)."""
    counts = Counter()
    for img in images:
        rgba = img.convert("RGBA")
        counts.update(p[:3] for p in (rgba.get_flattened_data() if hasattr(rgba, "get_flattened_data") else rgba.getdata()) if p[3] > 0)
    pixels = []
    for color, n in counts.items():
        pixels += [color] * max(1, round(n ** 0.5))
    strip = Image.new("RGB", (len(pixels), 1))
    strip.putdata(pixels)
    return strip.quantize(colors=colors, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)


def apply_palette(img: Image.Image, pal: Image.Image) -> Image.Image:
    alpha = img.getchannel("A")
    q = img.convert("RGB").quantize(palette=pal, dither=Image.Dither.NONE).convert("RGBA")
    q.putalpha(alpha.point(lambda a: 255 if a > 0 else 0))
    return q


def import_one(path: str, out_dir: str) -> None:
    name = os.path.splitext(os.path.basename(path))[0]
    im = Image.open(path).convert("RGB")
    parts = find_parts(im)
    if len(parts) < 3:
        raise SystemExit(f"{path}: expected a scene and two pads on magenta, found {len(parts)} part(s)")
    scene_box = parts[0]
    pads = sorted(parts[1:3], key=lambda b: b[1])  # upper = enemy, lower = player
    cell_w = (scene_box[2] - scene_box[0]) / SCENE_SIZE[0]
    cell_h = (scene_box[3] - scene_box[1]) / SCENE_SIZE[1]
    scene = resample(im, scene_box, SCENE_SIZE, keyed=False)
    _drop_frame_line(scene)
    pad_imgs = []
    for b in pads:
        size = (max(1, round((b[2] - b[0]) / cell_w)), max(1, round((b[3] - b[1]) / cell_h)))
        pad_imgs.append(resample(im, b, size, keyed=True))
    pal = shared_palette([scene] + pad_imgs, COLORS)
    os.makedirs(out_dir, exist_ok=True)
    outs = {name: scene, name + "_pad_foe": pad_imgs[0], name + "_pad_player": pad_imgs[1]}
    for out_name, img in outs.items():
        final = apply_palette(img, pal)
        final.save(os.path.join(out_dir, out_name + ".png"))
        print(f"{out_name}.png  {final.size[0]}x{final.size[1]}")
    print(f"  source pixel size ~{cell_w:.2f}x{cell_h:.2f}, {COLORS} colors max")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("images", nargs="+")
    ap.add_argument("--out-dir", default=OUT_DIR)
    args = ap.parse_args()
    for p in args.images:
        import_one(p, args.out_dir)


if __name__ == "__main__":
    main()
