"""Button glyphs for on-screen prompts, from "UI Pixel Buttons 20x16" by dizeoakamatsu (itch.io; free for personal
and commercial use). Copies the ones InputPrompts uses into assets/ui/buttons/ and makes the few the pack lacks
in its style: keyboard Z, X and M keycaps (re-lettered from its K key) and Nintendo face buttons (its Xbox letters
in plain white).

    python3 -I tools/art_import/import_button_glyphs.py
"""
from pathlib import Path
from PIL import Image

REPO = Path(__file__).resolve().parents[2]
PACK = REPO / "art_src/packs/ui_buttons_20x16"
OUT = REPO / "assets/ui/buttons"

COPY = {  # our name -> pack file
    "xbox_a": "xbox-A-16", "xbox_b": "xbox-B-16", "xbox_x": "xbox-X-16", "xbox_y": "xbox-Y-16",
    "xbox_start": "xbox-start-16", "xbox_select": "xbox-select-16", "xbox_lb": "xbox-LB-16", "xbox_rb": "xbox-RB-16",
    "ps_cross": "ps-cross-16", "ps_circle": "ps-circle-16", "ps_square": "ps-square-16", "ps_triangle": "ps-triangle-16",
    "ps_start": "ps-start-16", "ps_select": "ps-select-16", "ps_l1": "ps-L1-16", "ps_r1": "ps-R1-16",
    "key_space": "keyboard-space-16", "key_shift": "keyboard-shift-16", "key_esc": "keyboard-esc-16",
    "key_tab": "keyboard-tab-16", "key_q": "keyboard-Q-16", "key_e": "keyboard-E-16",
}
# 7x8 letters in the pack's 1 px stroke, drawn at x 6-12, y 3-10 of a blank keycap.
LETTERS = {
    "z": ["#######", ".....#.", "....#..", "...#...", "..#....", ".#.....", "#......", "#######"],
    "x": ["#.....#", ".#...#.", "..#.#..", "...#...", "...#...", "..#.#..", ".#...#.", "#.....#"],
    "m": ["#.....#", "##...##", "#.#.#.#", "#..#..#", "#.....#", "#.....#", "#.....#", "#.....#"],
}
WHITE = (255, 255, 255, 255)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, src in COPY.items():
        Image.open(PACK / (src + ".png")).convert("RGBA").save(OUT / (name + ".png"))
    cap = Image.open(PACK / "keyboard-K-16.png").convert("RGBA")
    body = cap.getpixel((4, 3))
    for x in range(20):  # wipe the K
        for y in range(16):
            if cap.getpixel((x, y)) == WHITE:
                cap.putpixel((x, y), body)
    for letter, rows in LETTERS.items():
        key = cap.copy()
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch == "#":
                    key.putpixel((6 + x, 3 + y), WHITE)
        key.save(OUT / ("key_%s.png" % letter))
    for letter in "abxy":  # Nintendo: same shapes, letters in white
        im = Image.open(PACK / ("xbox-%s-16.png" % letter.upper())).convert("RGBA")
        body = im.getpixel((4, 4))
        dark = im.getpixel((10, 15))
        for x in range(20):
            for y in range(16):
                p = im.getpixel((x, y))
                if p[3] and p != body and p != dark and p[:3] != (23, 23, 25):
                    im.putpixel((x, y), WHITE)
        im.save(OUT / ("nin_%s.png" % letter))
    print("glyphs:", len(list(OUT.glob("*.png"))))


if __name__ == "__main__":
    main()
