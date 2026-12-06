"""Paints the Swag Store kiosk (the office theme's TERMINAL slot) at 32x32 on the painted office floor, and pastes
it into slot 21 of art_src/tiles/office.png at the sheet's scale so tools/art_import/import_tile_sheet.py picks it
up like the other painted tiles (2026-12-06).

    python3 tools/tiles/paint_kiosk.py && python3 tools/art_import/import_tile_sheet.py art_src/tiles/office.png
"""
from PIL import Image

SHEET = "art_src/tiles/office.png"
ATLAS = "assets/tiles/office.png"
FLOOR = (6, 1)               # atlas slot of the painted floor (32x32)
SLOT_BOX = (434, 786, 618, 970)  # row 4, column 3 of the sheet (the neighbours are ~184 px squares)

C = {
    "o": (34, 32, 42), "b": (58, 65, 80), "B": (88, 98, 118), "s": (60, 142, 224), "S": (124, 200, 244),
    "w": (232, 246, 255), "y": (240, 208, 96), "Y": (192, 144, 48), "c": (232, 210, 173), "C": (180, 150, 116),
    "k": (42, 46, 56), "r": (248, 248, 240), "R": (176, 176, 184), "g": (64, 224, 96), "t": (143, 94, 59),
}


def paint() -> Image.Image:
    atlas = Image.open(ATLAS).convert("RGBA")
    t = atlas.crop((FLOOR[0] * 32, FLOOR[1] * 32, FLOOR[0] * 32 + 32, FLOOR[1] * 32 + 32))
    px = t.load()

    def rect(x0, y0, x1, y1, k):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px[x, y] = C[k] + (255,)

    def shadow(x0, y0, x1, y1):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                r, g, b, a = px[x, y]
                px[x, y] = (int(r * 0.62), int(g * 0.58), int(b * 0.6), a)

    shadow(9, 30, 27, 31)           # cast to the lower right (light from the top left)
    shadow(25, 6, 27, 30)
    # base plinth
    rect(6, 27, 25, 30, "o")
    rect(7, 28, 24, 29, "b")
    rect(7, 28, 24, 28, "B")
    # cabinet
    rect(8, 14, 23, 27, "o")
    rect(9, 15, 22, 26, "c")
    rect(21, 15, 22, 26, "C")
    rect(9, 16, 22, 16, "y")
    rect(9, 17, 22, 17, "Y")
    rect(10, 19, 15, 20, "k")       # card reader
    px[17, 19] = C["g"] + (255,)
    rect(11, 23, 20, 23, "k")       # receipt slot ...
    rect(13, 24, 18, 29, "r")       # ... and the receipt nobody asked for, curling over the plinth
    rect(18, 24, 18, 29, "R")
    for y in (25, 27):
        rect(14, y, 16, y, "R")
    # head: bezel and screen
    rect(6, 1, 25, 14, "o")
    rect(7, 2, 24, 13, "b")
    rect(7, 2, 24, 2, "B")
    rect(7, 2, 7, 13, "B")
    rect(9, 4, 22, 11, "s")
    rect(9, 4, 22, 4, "S")
    star = ["..y..", ".yyy.", "yyyyy", ".yyy.", ".y.y."]
    for y, row in enumerate(star):
        for x, ch in enumerate(row):
            if ch != ".":
                px[11 + x, 6 + y] = C[ch] + (255,)
    rect(17, 7, 20, 7, "w")         # "KP" readout
    rect(17, 9, 19, 9, "S")
    px[21, 5] = C["w"] + (255,)     # glare
    px[22, 12] = C["g"] + (255,)    # power LED
    return t


def main() -> None:
    tile = paint()
    tile.save("build/kiosk_32.png")
    sheet = Image.open(SHEET).convert("RGBA")
    x0, y0, x1, y1 = SLOT_BOX
    sheet.paste(tile.resize((x1 - x0, y1 - y0), Image.NEAREST), (x0, y0))
    sheet.save(SHEET)
    print("kiosk painted into", SHEET)


if __name__ == "__main__":
    main()
