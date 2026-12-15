#!/usr/bin/env python3
"""
Bio-Punk Gothic Environment Tileset & Props Generator for Progetto Dimenticanza (W08-C).
Generates 40-color Master Palette locked gothic pixel art with organic dithering,
weathered textures, ragged splatters (zero cartoon ovals!), and Sobel 2D normal maps.
"""

from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).parent))
from palette_lock import generate_normal_map, quantize_to_master_palette, verify_png

# Exact 40-color Master Palette RGBA tuples
C_VOID = (11, 10, 16, 255)        # #0b0a10
C_IND0 = (20, 18, 29, 255)        # #14121d
C_IND1 = (30, 27, 41, 255)        # #1e1b29
C_IND2 = (43, 39, 56, 255)        # #2b2738
C_IND3 = (60, 55, 76, 255)        # #3c374c
C_IND4 = (82, 76, 99, 255)        # #524c63

C_ASH0 = (36, 33, 36, 255)        # #242124
C_ASH1 = (58, 53, 56, 255)        # #3a3538
C_ASH2 = (85, 79, 82, 255)        # #554f52
C_ASH3 = (117, 110, 111, 255)     # #756e6f
C_ASH4 = (153, 145, 142, 255)     # #99918e

C_BRS0 = (46, 31, 20, 255)        # #2e1f14
C_BRS1 = (77, 53, 31, 255)        # #4d351f
C_BRS2 = (112, 79, 41, 255)       # #704f29
C_BRS3 = (143, 114, 61, 255)      # #8f723d
C_BRS4 = (181, 145, 79, 255)      # #b5914f
C_BRS5 = (212, 178, 106, 255)     # #d4b26a
C_BRS6 = (240, 216, 153, 255)     # #f0d899

C_FLS0 = (74, 53, 53, 255)        # #4a3535
C_FLS1 = (110, 79, 75, 255)       # #6e4f4b
C_FLS2 = (150, 110, 100, 255)     # #966e64
C_FLS3 = (184, 145, 130, 255)     # #b89182
C_FLS4 = (212, 181, 163, 255)     # #d4b5a3
C_IVOR = (232, 223, 208, 255)     # #e8dfd0

C_BLD0 = (46, 13, 22, 255)        # #2e0d16
C_BLD1 = (82, 18, 31, 255)        # #52121f
C_BLD2 = (122, 28, 36, 255)       # #7a1c24
C_BLD3 = (163, 38, 45, 255)       # #a3262d

C_MYC0 = (17, 36, 31, 255)        # #11241f
C_MYC1 = (28, 61, 51, 255)        # #1c3d33
C_MYC2 = (45, 106, 79, 255)       # #2d6a4f
C_MYC3 = (75, 150, 114, 255)      # #4b9672
C_MYC4 = (116, 198, 157, 255)     # #74c69d

C_STL0 = (34, 41, 51, 255)        # #222933
C_STL1 = (62, 76, 92, 255)        # #3e4c5c
C_STL2 = (104, 126, 145, 255)     # #687e91
C_VIO0 = (74, 51, 87, 255)        # #4a3357
C_VIO1 = (124, 89, 140, 255)      # #7c598c


def _organic_puddle(img: Image.Image, cx: int, cy: int, rx: float, ry: float, c_rim: tuple, c_mid: tuple, c_hi: tuple, seed: int) -> None:
    arr = np.array(img, dtype=np.uint8)
    h, w, _ = arr.shape
    for y in range(max(0, cy - int(ry) - 4), min(h, cy + int(ry) + 5)):
        for x in range(max(0, cx - int(rx) - 4), min(w, cx + int(rx) + 5)):
            n = 0.28 * np.sin(x * 0.65 + seed) + 0.22 * np.cos(y * 0.72 - x * 0.35 + seed)
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + n
            if d <= 0.45:
                arr[y, x] = c_hi if ((x + y) % 3 == 0) else c_mid
            elif d <= 0.88:
                arr[y, x] = c_mid if ((x + y) % 2 == 0) else c_rim
            elif d <= 1.12 and ((x * 7 + y * 13 + seed) % 3 != 0):
                arr[y, x] = c_rim
    img.paste(Image.fromarray(arr, mode="RGBA"))


def _shade_box(draw: ImageDraw.ImageDraw, x0: int, y0: int, x1: int, y1: int, c_dark: tuple, c_mid: tuple, c_hi: tuple, seed: int = 1) -> None:
    draw.rectangle([x0, y0, x1, y1], fill=c_mid, outline=C_VOID)
    draw.line([x0 + 1, y0 + 1, x1 - 1, y0 + 1], fill=c_hi)
    draw.line([x0 + 1, y0 + 1, x0 + 1, y1 - 1], fill=c_hi)
    draw.line([x0 + 1, y1 - 1, x1 - 1, y1 - 1], fill=c_dark)
    draw.line([x1 - 1, y0 + 1, x1 - 1, y1 - 1], fill=c_dark)
    for y in range(y0 + 2, y1 - 1):
        for x in range(x0 + 2, x1 - 1):
            h = (x * 37 + y * 17 + seed * 13) & 15
            if h == 0:
                draw.point((x, y), fill=c_dark)
            elif h == 1 and y < (y0 + y1) // 2:
                draw.point((x, y), fill=c_hi)


def _draw_flagstone_base(draw: ImageDraw.ImageDraw, ox: int, oy: int, rng: np.random.Generator, warm: bool = False) -> None:
    bg = C_ASH0 if warm else C_IND1
    mid = C_ASH1 if warm else C_IND2
    hi = C_ASH2 if warm else C_IND3
    draw.rectangle([ox, oy, ox + 31, oy + 31], fill=bg)
    slabs = [
        (1, 1, 15, 14),
        (17, 1, 30, 14),
        (1, 16, 11, 30),
        (13, 16, 30, 30),
    ]
    for sx0, sy0, sx1, sy1 in slabs:
        draw.rectangle([ox + sx0, oy + sy0, ox + sx1, oy + sy1], fill=mid)
        draw.line([ox + sx0, oy + sy0, ox + sx1, oy + sy0], fill=hi)
        draw.line([ox + sx0, oy + sy0, ox + sx0, oy + sy1], fill=hi)
        draw.line([ox + sx0, oy + sy1, ox + sx1, oy + sy1], fill=C_IND0)
        draw.line([ox + sx1, oy + sy0, ox + sx1, oy + sy1], fill=C_IND0)
        for _ in range(14):
            px = ox + int(rng.integers(sx0 + 1, max(sx0 + 2, sx1)))
            py = oy + int(rng.integers(sy0 + 1, max(sy0 + 2, sy1)))
            draw.point((px, py), fill=hi if rng.random() > 0.52 else bg)


def build_tileset() -> None:
    rng = np.random.default_rng(8082026)
    img = Image.new("RGBA", (256, 128), C_IND0)
    draw = ImageDraw.Draw(img)

    # ===== ROW 0 (y=0): 8 DISTINCT CONDUIT FLOOR VARIANTS (32x32 each) =====
    _draw_flagstone_base(draw, 0, 0, rng, warm=False)

    # (1,0) Heavily cracked stone
    _draw_flagstone_base(draw, 32, 0, rng, warm=False)
    draw.line([36, 4, 44, 11, 47, 19, 57, 27], fill=C_VOID)
    draw.line([44, 11, 54, 8], fill=C_VOID)
    draw.line([47, 19, 39, 25], fill=C_VOID)
    draw.line([37, 5, 45, 12], fill=C_IND3)

    # (2,0) Iron Conduit Grate
    _draw_flagstone_base(draw, 64, 0, rng, warm=False)
    draw.rectangle([68, 4, 91, 27], fill=C_VOID, outline=C_STL1)
    for gx in range(71, 90, 4):
        draw.line([gx, 5, gx, 26], fill=C_STL0, width=2)
        draw.line([gx, 5, gx, 26], fill=C_STL2, width=1)
    for gy in (11, 20):
        draw.line([69, gy, 90, gy], fill=C_STL1)
    for rx, ry in ((69, 5), (90, 5), (69, 26), (90, 26)):
        draw.point((rx, ry), fill=C_BRS4)

    # (3,0) Organic Ichor Puddle (ragged pixel edge, zero clean circle!)
    _draw_flagstone_base(draw, 96, 0, rng, warm=False)
    _organic_puddle(img, 112, 16, 8.5, 6.2, C_IND0, C_MYC0, C_MYC2, seed=11)
    draw = ImageDraw.Draw(img)
    draw.point((109, 13), fill=C_STL2)

    # (4,0) Organic Dried Arterial Blood Splatter (ragged pixel splatter + droplets!)
    _draw_flagstone_base(draw, 128, 0, rng, warm=False)
    _organic_puddle(img, 143, 15, 7.2, 5.4, C_BLD0, C_BLD1, C_BLD2, seed=29)
    draw = ImageDraw.Draw(img)
    for dx, dy, dc in ((134, 22, C_BLD0), (153, 23, C_BLD1), (151, 9, C_BLD0), (138, 25, C_BLD1)):
        draw.point((dx, dy), fill=dc)

    # (5,0) Snaking Floor Organic Cables + Oxidized Brass Clamp
    _draw_flagstone_base(draw, 160, 0, rng, warm=False)
    for offset, col in ((0, C_VOID), (1, C_BRS0), (2, C_FLS0)):
        draw.line([160, 10 + offset, 174, 14 + offset, 191, 11 + offset], fill=col)
    for offset, col in ((0, C_VOID), (1, C_STL0), (2, C_STL1)):
        draw.line([160, 22 + offset, 178, 19 + offset, 191, 24 + offset], fill=col)
    _shade_box(draw, 172, 9, 176, 25, C_BRS0, C_BRS2, C_BRS4, seed=5)

    # (6,0) Fallen Stone Rubble & Broken Shards
    _draw_flagstone_base(draw, 192, 0, rng, warm=False)
    for rx, ry, rw, rh in ((197, 8, 6, 4), (208, 16, 7, 5), (200, 22, 5, 4), (214, 7, 4, 3)):
        _shade_box(draw, rx, ry, rx + rw, ry + rh, C_ASH0, C_ASH2, C_ASH3, seed=rx)

    # (7,0) Mycopathy Spore / Emerald Creeping Moss in Cracks
    _draw_flagstone_base(draw, 224, 0, rng, warm=False)
    _organic_puddle(img, 240, 16, 5.5, 4.5, C_MYC0, C_MYC1, C_MYC3, seed=41)
    draw = ImageDraw.Draw(img)
    draw.point((239, 15), fill=C_MYC4)
    draw.point((242, 17), fill=C_MYC3)

    # ===== ROW 1 (y=32): 8 GOTHIC PERIMETER WALL VARIANTS =====
    for col_i in range(8):
        ox = col_i * 32
        oy = 32
        draw.rectangle([ox, oy, ox + 31, oy + 31], fill=C_IND0)
        draw.rectangle([ox, oy, ox + 31, oy + 4], fill=C_ASH2)
        draw.line([ox, oy + 1, ox + 31, oy + 1], fill=C_ASH3)
        draw.line([ox, oy + 4, ox + 31, oy + 4], fill=C_VOID)
        for row_y in (6, 14, 22):
            draw.rectangle([ox, oy + row_y, ox + 31, oy + row_y + 6], fill=C_IND2)
            draw.line([ox, oy + row_y, ox + 31, oy + row_y], fill=C_IND3)
            draw.line([ox, oy + row_y + 6, ox + 31, oy + row_y + 6], fill=C_IND0)
            shift = 0 if (row_y % 12 == 6) else 8
            for bx in range(shift, 32, 16):
                draw.line([ox + bx, oy + row_y, ox + bx, oy + row_y + 6], fill=C_IND0)
        draw.rectangle([ox, oy + 28, ox + 31, oy + 31], fill=C_ASH1)
        draw.line([ox, oy + 28, ox + 31, oy + 28], fill=C_ASH2)
        draw.line([ox, oy + 31, ox + 31, oy + 31], fill=C_VOID)

    # (1,1) Recessed Pointed Gothic Cathedral Blind Arch
    ox = 32
    draw.polygon([(ox + 6, 60), (ox + 6, 46), (ox + 16, 37), (ox + 26, 46), (ox + 26, 60)], fill=C_VOID, outline=C_ASH2)
    draw.polygon([(ox + 9, 60), (ox + 9, 47), (ox + 16, 40), (ox + 23, 47), (ox + 23, 60)], fill=C_IND0)
    draw.line([ox + 16, 42, ox + 16, 59], fill=C_STL1)
    draw.line([ox + 11, 49, ox + 21, 49], fill=C_STL1)

    # (2,1) Oxidized Brass Pipes & Valve
    ox = 64
    draw.rectangle([ox, 41, ox + 31, 46], fill=C_BRS2, outline=C_BRS0)
    draw.line([ox, 42, ox + 31, 42], fill=C_BRS4)
    _shade_box(draw, ox + 12, 39, ox + 19, 48, C_BRS0, C_BRS3, C_BRS5, seed=2)
    draw.rectangle([ox + 14, 48, ox + 17, 61], fill=C_BRS1, outline=C_BRS0)
    draw.line([ox + 15, 48, ox + 15, 60], fill=C_BRS3)
    draw.ellipse([ox + 12, 51, ox + 19, 58], outline=C_BRS4)

    # (3,1) Cracked Wall + Organic Tendril Bio-Cables
    ox = 96
    draw.line([ox + 5, 38, ox + 14, 48, ox + 12, 59], fill=C_VOID, width=2)
    draw.line([ox + 22, 37, ox + 18, 50, ox + 26, 61], fill=C_BLD0, width=2)
    draw.line([ox + 23, 37, ox + 19, 50, ox + 27, 61], fill=C_BLD1, width=1)
    draw.line([ox + 6, 54, ox + 16, 51, ox + 28, 55], fill=C_MYC1, width=2)

    # (4,1) Vertical Left Side Wall
    ox = 128
    draw.rectangle([ox, 32, ox + 31, 63], fill=C_IND0)
    draw.rectangle([ox, 32, ox + 14, 63], fill=C_IND1)
    draw.rectangle([ox + 15, 32, ox + 22, 63], fill=C_ASH1)
    draw.line([ox + 22, 32, ox + 22, 63], fill=C_ASH3)
    draw.line([ox + 23, 32, ox + 23, 63], fill=C_VOID)
    for by in (40, 48, 56):
        draw.line([ox + 15, by, ox + 22, by], fill=C_VOID)

    # (5,1) Vertical Right Side Wall
    ox = 160
    draw.rectangle([ox, 32, ox + 31, 63], fill=C_IND0)
    draw.rectangle([ox + 17, 32, ox + 31, 63], fill=C_IND1)
    draw.rectangle([ox + 9, 32, ox + 16, 63], fill=C_ASH1)
    draw.line([ox + 9, 32, ox + 9, 63], fill=C_ASH3)
    draw.line([ox + 8, 32, ox + 8, 63], fill=C_VOID)
    for by in (40, 48, 56):
        draw.line([ox + 9, by, ox + 16, by], fill=C_VOID)

    # (6,1) Bottom Foreground Parapet Wall
    ox = 192
    draw.rectangle([ox, 32, ox + 31, 63], fill=C_VOID)
    draw.rectangle([ox, 32, ox + 31, 44], fill=C_IND1)
    draw.line([ox, 32, ox + 31, 32], fill=C_ASH2)
    draw.line([ox, 33, ox + 31, 33], fill=C_ASH1)
    draw.line([ox, 44, ox + 31, 44], fill=C_IND0)

    # (7,1) Wall Sconce Gaslamp Bracket
    ox = 224
    draw.rectangle([ox + 14, 43, ox + 17, 56], fill=C_BRS2, outline=C_BRS0)
    _shade_box(draw, ox + 11, 38, ox + 20, 44, C_BRS2, C_BRS4, C_BRS6, seed=7)

    # ===== ROW 2 (y=64): 8 WARM REFUGE FLOOR VARIANTS =====
    for i in range(8):
        _draw_flagstone_base(draw, i * 32, 64, rng, warm=True)
    # (1,2) Cracked warm tile
    draw.line([36, 70, 46, 80, 56, 88], fill=C_VOID)
    draw.line([46, 80, 41, 89], fill=C_VOID)
    # (2,2) Worn crimson liturgical runner carpet tile
    draw.rectangle([66, 66, 93, 93], fill=C_BLD0, outline=C_BRS2)
    draw.rectangle([69, 69, 90, 90], fill=C_BLD1, outline=C_BRS3)
    for dy in range(71, 89, 2):
        for dx in range(71 + (dy % 4 == 1), 89, 2):
            draw.point((dx, dy), fill=C_BLD0)
    # (3,2) Brass clinical floor drain
    draw.rectangle([104, 72, 119, 87], fill=C_VOID, outline=C_BRS2)
    for gx in range(106, 118, 3):
        draw.line([gx, 73, gx, 86], fill=C_BRS3)
    # (4,2) Faint wax drips & scuff marks
    for wx, wy in ((138, 76), (144, 82), (149, 75), (141, 85)):
        draw.point((wx, wy), fill=C_BRS5)
        draw.point((wx + 1, wy), fill=C_BRS3)
    # (5,2) Recessed brass floor pipe
    draw.line([160, 79, 191, 79], fill=C_BRS0, width=4)
    draw.line([160, 78, 191, 78], fill=C_BRS2, width=2)
    draw.line([160, 78, 191, 78], fill=C_BRS4, width=1)
    # (6,2) Scattered yellowed clinical notes
    _shade_box(draw, 198, 74, 205, 80, C_ASH1, C_FLS4, C_IVOR, seed=6)
    _shade_box(draw, 210, 82, 217, 87, C_ASH1, C_FLS3, C_FLS4, seed=9)
    # (7,2) Organic damp moisture stain (ragged!)
    _organic_puddle(img, 240, 80, 7.5, 5.5, C_ASH0, C_IND0, C_IND1, seed=77)
    draw = ImageDraw.Draw(img)

    # ===== ROW 3 (y=96): EXTRA SHADOWED TILES =====
    for i in range(8):
        _draw_flagstone_base(draw, i * 32, 96, rng, warm=(i < 4))
    for y in range(96, 106):
        draw.line([0, y, 31, y], fill=C_VOID if y < 101 else C_IND0)

    out_path = Path("assets/art/tiles/sector1_tileset.png")
    quant = quantize_to_master_palette(img, dither_strength=0.0, opaque_only=True, add_outline=False)
    quant.save(out_path)
    norm = generate_normal_map(quant, strength=2.8)
    norm.save(out_path.with_name("sector1_tileset_n.png"))
    ok, msg = verify_png(out_path)
    print(f"[env_build] {out_path}: {msg}")
    if not ok:
        raise RuntimeError(msg)


def build_props_sheet() -> None:
    """Builds 256x128 high-craft pixel-art bio-punk horror props sheet + normal map."""
    img = Image.new("RGBA", (256, 128), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. (0, 0, 48x48) Recessed Gothic Steel & Stone Portal Arch (Warm Refuge glow)
    _shade_box(draw, 4, 2, 43, 46, C_IND0, C_ASH1, C_ASH2, seed=1)
    draw.polygon([(8, 46), (8, 16), (24, 4), (40, 16), (40, 46)], fill=C_STL1, outline=C_VOID)
    draw.polygon([(11, 46), (11, 18), (24, 8), (37, 18), (37, 46)], fill=C_IND0, outline=C_BRS2)
    # Recessed cathedral iron door panels + warm amber light slit
    draw.rectangle([13, 19, 21, 45], fill=C_IND1, outline=C_STL0)
    draw.rectangle([27, 19, 35, 45], fill=C_IND1, outline=C_STL0)
    draw.rectangle([22, 12, 26, 45], fill=C_BRS3)
    draw.rectangle([23, 13, 25, 45], fill=C_BRS5)
    draw.line([24, 14, 24, 45], fill=C_BRS6)
    for ry in (18, 28, 38):
        draw.point((9, ry), fill=C_BRS4)
        draw.point((39, ry), fill=C_BRS4)

    # 2. (48, 0, 48x32) Rusted Surgical Operating Table (organic bloodstain + straps)
    _shade_box(draw, 51, 7, 93, 24, C_STL0, C_STL1, C_STL2, seed=2)
    draw.rectangle([54, 10, 90, 21], fill=C_ASH2, outline=C_STL0)
    _organic_puddle(img, 73, 15, 7.5, 4.0, C_BLD0, C_BLD1, C_BLD2, seed=22)
    draw = ImageDraw.Draw(img)
    _shade_box(draw, 59, 8, 63, 23, C_BRS0, C_BRS1, C_BRS3, seed=3)
    _shade_box(draw, 82, 8, 86, 23, C_BRS0, C_BRS1, C_BRS3, seed=4)
    draw.rectangle([53, 24, 57, 30], fill=C_STL0, outline=C_VOID)
    draw.rectangle([87, 24, 91, 30], fill=C_STL0, outline=C_VOID)

    # 3. (96, 0, 32x48) Cracked Glass Specimen Vat (organ in bioluminescent fluid)
    _shade_box(draw, 102, 3, 121, 9, C_BRS1, C_BRS3, C_BRS5, seed=3)
    draw.rectangle([104, 9, 119, 36], fill=C_MYC0, outline=C_STL2)
    draw.rectangle([106, 11, 117, 34], fill=C_MYC1)
    draw.rectangle([108, 12, 115, 33], fill=C_MYC2)
    # Organic visceral specimen suspended from top tube
    draw.line([111, 10, 111, 16], fill=C_BLD0, width=2)
    _organic_puddle(img, 111, 22, 4.0, 5.2, C_BLD1, C_FLS2, C_FLS4, seed=33)
    draw = ImageDraw.Draw(img)
    # Specular glass sheen + jagged crack
    draw.line([106, 12, 106, 32], fill=C_MYC4)
    draw.line([117, 15, 113, 20, 116, 26], fill=C_IVOR)
    _shade_box(draw, 101, 36, 122, 44, C_BRS0, C_BRS2, C_BRS4, seed=5)

    # 4. (128, 0, 32x32) Pried Medical Surgical Kit / Steel Field Box
    _shade_box(draw, 131, 8, 156, 26, C_STL0, C_STL1, C_STL2, seed=4)
    draw.line([132, 14, 155, 14], fill=C_VOID)
    draw.rectangle([142, 17, 145, 23], fill=C_BLD2)
    draw.rectangle([140, 19, 147, 21], fill=C_BLD2)
    draw.rectangle([134, 12, 140, 15], fill=C_IVOR, outline=C_ASH1)  # gauze sticking out
    _shade_box(draw, 149, 13, 153, 17, C_BRS1, C_BRS3, C_BRS5, seed=6)

    # 5. (160, 0, 32x48) Sealed Clinical Reliquary / Gothic Brass Altar
    _shade_box(draw, 163, 34, 188, 45, C_IND0, C_ASH1, C_ASH2, seed=5)
    draw.polygon([(165, 34), (165, 14), (176, 4), (186, 14), (186, 34)], fill=C_BRS2, outline=C_VOID)
    draw.polygon([(168, 32), (168, 16), (176, 8), (183, 16), (183, 32)], fill=C_BRS1, outline=C_BRS4)
    draw.line([176, 10, 176, 30], fill=C_BRS3)
    draw.rectangle([172, 18, 179, 25], fill=C_BRS5, outline=C_VOID)
    draw.rectangle([175, 20, 176, 23], fill=C_VOID)

    # 6. (192, 0, 32x48) Clouded Glass Condenser Apparatus
    _shade_box(draw, 195, 36, 220, 45, C_BRS0, C_BRS1, C_BRS3, seed=6)
    draw.ellipse([199, 14, 216, 32], fill=C_STL0, outline=C_STL2)
    draw.ellipse([201, 16, 214, 30], fill=C_STL1)
    draw.ellipse([203, 18, 212, 28], fill=C_ASH2)
    for cy in (19, 22, 25):
        draw.line([204, cy, 211, cy + 1], fill=C_BRS4)
    draw.point((203, 18), fill=C_IVOR)
    draw.rectangle([206, 5, 209, 14], fill=C_BRS3, outline=C_VOID)
    draw.line([209, 7, 218, 7, 218, 36], fill=C_BRS2, width=2)

    # 7. (224, 0, 32x32) Elena's Side Table & Personal Tarnished Brass Locket
    _shade_box(draw, 227, 9, 252, 22, C_BRS0, C_BRS2, C_BRS3, seed=7)
    draw.rectangle([229, 22, 232, 29], fill=C_BRS0, outline=C_VOID)
    draw.rectangle([247, 22, 250, 29], fill=C_BRS0, outline=C_VOID)
    # Folded warning parchment + glinting brass locket with chain
    draw.rectangle([231, 12, 238, 17], fill=C_IVOR, outline=C_ASH1)
    draw.line([233, 14, 236, 14], fill=C_ASH2)
    draw.line([240, 17, 243, 19, 247, 17], fill=C_BRS4)
    draw.rectangle([241, 12, 246, 17], fill=C_BRS5, outline=C_BRS0)
    draw.point((243, 13), fill=C_BRS6)

    # 8. (0, 64, 48x32) Slumped Orderly Corpse Against Wall (detailed dark gothic pixel art!)
    # Dried blood pool under corpse
    _organic_puddle(img, 23, 88, 14.0, 4.2, C_BLD0, C_BLD1, C_BLD0, seed=81)
    draw = ImageDraw.Draw(img)
    # Slumped dark clinical greatcoat & hunched shoulders
    draw.polygon([(9, 88), (11, 75), (20, 72), (33, 76), (37, 87), (25, 90)], fill=C_IND1, outline=C_VOID)
    draw.polygon([(13, 86), (15, 76), (22, 74), (30, 77), (32, 85)], fill=C_IND2)
    # Exposed ribs / torn bloody chest wound
    draw.rectangle([19, 78, 28, 84], fill=C_BLD0)
    for rx in (20, 23, 26):
        draw.line([rx, 79, rx, 83], fill=C_FLS3)
    # Drooped gaunt hooded head tilted downward (shadowed face, hollow eye sockets)
    draw.polygon([(11, 75), (13, 68), (21, 68), (23, 74), (17, 77)], fill=C_ASH1, outline=C_VOID)
    draw.rectangle([14, 71, 20, 75], fill=C_FLS2)
    draw.point((15, 72), fill=C_VOID)
    draw.point((19, 72), fill=C_VOID)
    draw.point((17, 74), fill=C_FLS0)
    # Outstretched dead arm + stiff pale hand clutching the glinting Brass Valve Key!
    draw.line([31, 80, 38, 84], fill=C_IND2, width=3)
    draw.rectangle([37, 83, 41, 86], fill=C_FLS3, outline=C_VOID)
    draw.rectangle([40, 81, 45, 84], fill=C_BRS5, outline=C_BRS0)
    draw.point((44, 82), fill=C_BRS6)

    # 9. (48, 64, 32x32) Pulsing Mycopathy Spore Cluster & Shattered Serum Vial
    _organic_puddle(img, 64, 85, 9.5, 5.0, C_MYC0, C_MYC1, C_MYC2, seed=91)
    draw = ImageDraw.Draw(img)
    # Organic bioluminescent fungal pods + cracked serum bottle sticking out at angle
    for px, py, pr in ((58, 82, 3), (69, 81, 3), (64, 77, 4)):
        draw.rectangle([px - pr, py - pr, px + pr, py + pr], fill=C_MYC2, outline=C_VOID)
        draw.rectangle([px - pr + 1, py - pr + 1, px + pr - 1, py + pr - 1], fill=C_MYC3)
        draw.point((px - 1, py - 1), fill=C_MYC4)
    # Tilted glass vial neck
    draw.line([63, 75, 67, 68], fill=C_STL2, width=3)
    draw.line([64, 74, 67, 69], fill=C_IVOR, width=1)
    draw.point((60, 86), fill=C_BLD2)

    # 10. (80, 64, 32x32) Scratched Fingernail Stone Graffiti (etched masonry slab)
    _shade_box(draw, 82, 68, 109, 91, C_IND0, C_IND1, C_IND2, seed=10)
    for sx in (86, 89, 93, 98, 102, 105):
        draw.line([sx, 71, sx - 2, 85], fill=C_ASH4)
    draw.line([85, 76, 105, 78], fill=C_BLD2)
    draw.line([87, 83, 104, 81], fill=C_ASH3)

    # 11. (112, 64, 32x48) Hanging Iron Chains & Meat Hooks
    for cx in (121, 133):
        for cy in range(66, 98, 5):
            draw.ellipse([cx - 2, cy, cx + 2, cy + 4], outline=C_STL2)
            draw.point((cx - 1, cy + 1), fill=C_ASH4)
        draw.arc([cx - 3, 98, cx + 3, 106], 0, 220, fill=C_ASH3)

    # 12. (144, 64, 32x48) Sculpted Gothic Stone Pillar with Oxidized Brass Band
    _shade_box(draw, 148, 67, 171, 109, C_IND1, C_ASH1, C_ASH2, seed=12)
    draw.line([152, 72, 152, 103], fill=C_ASH3)
    draw.line([158, 72, 158, 103], fill=C_ASH0)
    draw.line([164, 72, 164, 103], fill=C_IND0)
    _shade_box(draw, 146, 65, 173, 72, C_ASH0, C_ASH2, C_ASH3, seed=13)
    _shade_box(draw, 146, 102, 173, 110, C_IND0, C_ASH1, C_ASH2, seed=14)
    _shade_box(draw, 148, 84, 171, 89, C_BRS0, C_BRS3, C_BRS5, seed=15)

    # 13. (176, 64, 32x48) Flickering Brass Gaslamp Stand
    _shade_box(draw, 184, 103, 199, 109, C_BRS0, C_BRS1, C_BRS3, seed=16)
    draw.rectangle([190, 82, 193, 103], fill=C_BRS2, outline=C_VOID)
    draw.line([191, 82, 191, 103], fill=C_BRS4)
    draw.rectangle([186, 70, 197, 82], fill=C_BRS4, outline=C_BRS0)
    draw.rectangle([188, 72, 195, 80], fill=C_BRS6)
    draw.polygon([(185, 70), (191, 65), (198, 70)], fill=C_BRS2, outline=C_VOID)

    # 14. (208, 64, 48x48) Side-Wall Gothic Steel & Stone Bulkhead Portal (Emerald Conduit glow)
    _shade_box(draw, 212, 66, 251, 110, C_IND0, C_ASH1, C_ASH2, seed=17)
    draw.polygon([(216, 110), (216, 76), (232, 68), (247, 76), (247, 110)], fill=C_STL1, outline=C_VOID)
    draw.polygon([(220, 109), (220, 79), (232, 72), (243, 79), (243, 109)], fill=C_IND0, outline=C_BRS3)
    for bx in (225, 232, 238):
        draw.line([bx, 75, bx, 108], fill=C_STL0)
    draw.rectangle([229, 77, 234, 108], fill=C_MYC2)
    draw.line([231, 78, 231, 108], fill=C_MYC4)
    for ry in (80, 92, 104):
        draw.point((218, ry), fill=C_BRS4)
        draw.point((245, ry), fill=C_BRS4)

    out_path = Path("assets/art/props/sector1_props.png")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    quant = quantize_to_master_palette(img, dither_strength=0.0, opaque_only=False, add_outline=False)
    quant.save(out_path)
    norm = generate_normal_map(quant, strength=2.6)
    norm.save(out_path.with_name("sector1_props_n.png"))
    ok, msg = verify_png(out_path)
    print(f"[env_build] {out_path}: {msg}")
    if not ok:
        raise RuntimeError(msg)


if __name__ == "__main__":
    build_tileset()
    build_props_sheet()
