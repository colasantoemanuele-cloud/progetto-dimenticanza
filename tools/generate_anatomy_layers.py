#!/usr/bin/env python3
"""
Bio-Punk Gothic 5-Layer Anatomical Body & Detailed Brain Plates Generator (W08-E).
Generates 40-color Master Palette locked surgical/anatomical pixel art in assets/art/ui/anatomy/:
  - body_skin.png (128x192)
  - body_muscles.png (128x192)
  - body_organs.png (128x192)
  - body_bones.png (128x192)
  - body_nervous_snp.png (128x192)
  - body_corruption_overlay.png (128x192)
  - brain_snc_detail.png (160x160)
  - brain_corruption_overlay.png (160x160)
"""

from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).parent))
from palette_lock import quantize_to_master_palette, verify_png

OUT_DIR = Path("assets/art/ui/anatomy")

# Exact 40-color Master Palette colors
C_VOID = (11, 10, 16, 255)
C_IND0 = (20, 18, 29, 255)
C_IND1 = (30, 27, 41, 255)
C_IND2 = (43, 39, 56, 255)
C_IND3 = (60, 55, 76, 255)

C_ASH1 = (58, 53, 56, 255)
C_ASH2 = (85, 79, 82, 255)
C_ASH3 = (117, 110, 111, 255)
C_ASH4 = (153, 145, 142, 255)

C_BRS1 = (77, 53, 31, 255)
C_BRS2 = (112, 79, 41, 255)
C_BRS3 = (143, 114, 61, 255)
C_BRS4 = (181, 145, 79, 255)
C_BRS5 = (212, 178, 106, 255)
C_BRS6 = (240, 216, 153, 255)

C_FLS0 = (74, 53, 53, 255)
C_FLS1 = (110, 79, 75, 255)
C_FLS2 = (150, 110, 100, 255)
C_FLS3 = (184, 145, 130, 255)
C_FLS4 = (212, 181, 163, 255)
C_IVOR = (232, 223, 208, 255)

C_BLD0 = (46, 13, 22, 255)
C_BLD1 = (82, 18, 31, 255)
C_BLD2 = (122, 28, 36, 255)
C_BLD3 = (163, 38, 45, 255)
C_BLD4 = (201, 56, 56, 255)
C_BLD5 = (224, 108, 100, 255)

C_MYC1 = (28, 61, 51, 255)
C_MYC2 = (45, 106, 79, 255)
C_MYC3 = (75, 150, 114, 255)
C_MYC4 = (116, 198, 157, 255)

C_STL0 = (34, 41, 51, 255)
C_STL1 = (62, 76, 92, 255)
C_STL2 = (104, 126, 145, 255)
C_VIO0 = (74, 51, 87, 255)
C_VIO1 = (124, 89, 140, 255)


def build_human_mask(w: int = 128, h: int = 192) -> np.ndarray:
    """Builds a symmetric, anatomically proportioned Vitruvian/surgical human silhouette mask (128x192)."""
    yy, xx = np.indices((h, w))
    cx = 64.0
    dx = np.abs(xx - cx)

    # Head & neck
    head = ((xx - cx) / 11.5) ** 2 + ((yy - 22.0) / 14.5) ** 2 <= 1.0
    jaw = (yy >= 24) & (yy <= 38) & (dx <= np.clip(10.5 - (yy - 24) * 0.45, 4.0, 10.5))
    neck = (yy >= 35) & (yy <= 46) & (dx <= 6.2)

    # Rounded anatomical shoulders & deltoids (no square corners!)
    trapezius = (yy >= 42) & (yy <= 56) & (dx <= np.clip(6.5 + (yy - 42.0) * 1.45, 6.5, 22.0))
    deltoids = ((dx - 22.5) / 7.2) ** 2 + ((yy - 55.5) / 8.5) ** 2 <= 1.0
    # Ribcage & waist tapering smoothly into pelvis
    chest = (yy >= 54) & (yy <= 84) & (dx <= np.clip(22.0 - (yy - 54.0) * 0.22, 15.0, 22.0))
    abdomen = (yy >= 84) & (yy <= 104) & (dx <= np.clip(15.5 + (yy - 84.0) * 0.24, 15.0, 20.5))
    pelvis = (yy >= 102) & (yy <= 118) & (dx <= np.clip(20.5 - (yy - 102.0) * 0.15, 16.0, 20.5))

    # Slightly angled arms (left & right symmetric) starting cleanly inside rounded deltoids
    arm_cx = 24.0 + np.clip((yy - 55.0) * 0.18, 0.0, 13.5)
    arm_w = np.where(yy < 84, 5.8, np.where(yy < 112, 5.0, 4.3))
    arms = (yy >= 55) & (yy <= 122) & (np.abs(dx - arm_cx) <= arm_w)
    hands = (yy >= 120) & (yy <= 132) & (np.abs(dx - (36.5 + (yy - 120) * 0.12)) <= np.clip(5.0 - (yy - 120) * 0.25, 2.0, 5.0))

    # Legs (thighs, knees, calves, feet)
    leg_cx = 10.5 + np.clip((yy - 114.0) * 0.06, 0.0, 5.0)
    leg_w = np.where(yy < 146, 8.8 - (yy - 114.0) * 0.08, np.where(yy < 176, 6.4 - (yy - 146.0) * 0.07, 5.5))
    legs = (yy >= 114) & (yy <= 182) & (np.abs(dx - leg_cx) <= np.maximum(3.5, leg_w))
    feet = (yy >= 180) & (yy <= 187) & (dx >= 7) & (dx <= 22)

    return head | jaw | neck | trapezius | deltoids | chest | abdomen | pelvis | arms | hands | legs | feet


def _apply_outline(arr: np.ndarray) -> np.ndarray:
    opaque = arr[:, :, 3] > 127
    p = np.pad(opaque, 1, mode="constant", constant_values=False)
    border = (~opaque) & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    arr[border] = C_VOID
    return arr


def _save_plate(img: Image.Image, name: str) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_DIR / name
    q = quantize_to_master_palette(img, dither_strength=0.0, opaque_only=False, add_outline=False)
    q.save(out_path)
    ok, msg = verify_png(out_path)
    print(f"[anatomy_art] {out_path}: {msg}")
    if not ok:
        raise RuntimeError(msg)


def generate_body_plates() -> None:
    w, h = 128, 192
    mask = build_human_mask(w, h)
    yy, xx = np.indices((h, w))
    cx = 64.0
    dx = np.abs(xx - cx)
    dither = ((xx + yy) % 2) == 0

    # --- 1. SKIN PLATE (body_skin.png) ---
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    # Cylindrical gothic side-lighting from upper-left
    shade = (xx - cx) / 28.0 + (yy - 70.0) / 160.0
    arr[mask] = C_FLS2
    arr[mask & (shade < -0.15)] = C_FLS3
    arr[mask & (shade < -0.45) & dither] = C_FLS4
    arr[mask & (shade > 0.28)] = C_FLS1
    arr[mask & (shade > 0.55)] = C_FLS0
    img = Image.fromarray(_apply_outline(arr), mode="RGBA")
    d = ImageDraw.Draw(img)
    # Clavicles, sternum shadow, navel, eyes & surgical scars
    d.line([48, 49, 62, 53], fill=C_FLS0)
    d.line([80, 49, 66, 53], fill=C_FLS0)
    d.line([64, 54, 64, 92], fill=C_FLS1)
    d.line([54, 67, 74, 67], fill=C_FLS1)
    d.point((64, 96), fill=C_FLS0)
    d.line([57, 20, 61, 20], fill=C_FLS0)
    d.line([67, 20, 71, 20], fill=C_FLS0)
    # Surgical scar across right collarbone & forearm
    d.line([69, 55, 76, 62], fill=C_BLD1)
    d.point((71, 56), fill=C_BLD2)
    d.point((74, 59), fill=C_BLD2)
    _save_plate(img, "body_skin.png")

    # --- 2. MUSCLES PLATE (body_muscles.png — Flayed Ecorche) ---
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    arr[mask] = C_BLD2
    arr[mask & (dx > 14) & dither] = C_BLD1
    arr[mask & (xx > cx + 10)] = C_BLD1
    arr[mask & (xx < cx - 6) & dither] = C_BLD3
    # Striated horizontal/diagonal muscle fibers
    striations = ((yy + np.round(dx * 0.35).astype(int)) % 4) == 0
    arr[mask & striations] = C_BLD1
    # Pale ivory fascia / tendon midline & joints
    tendon_mid = mask & (dx <= 2) & (yy >= 52) & (yy <= 104)
    tendon_knees = mask & (yy >= 143) & (yy <= 150) & (dx >= 7) & (dx <= 18)
    tendon_sh = mask & (yy >= 46) & (yy <= 51) & (dx >= 14) & (dx <= 24)
    arr[tendon_mid | tendon_knees | tendon_sh] = C_FLS4
    img = Image.fromarray(_apply_outline(arr), mode="RGBA")
    d = ImageDraw.Draw(img)
    # Pectoral arcs, abdominal packs, quadriceps lines
    d.arc([45, 53, 63, 72], 0, 180, fill=C_BLD0)
    d.arc([65, 53, 83, 72], 0, 180, fill=C_BLD0)
    for ay in (74, 83, 92):
        d.line([56, ay, 72, ay], fill=C_BLD0)
    d.line([55, 118, 52, 144], fill=C_BLD0)
    d.line([73, 118, 76, 144], fill=C_BLD0)
    _save_plate(img, "body_muscles.png")

    # --- 3. ORGANS PLATE (body_organs.png — Dark Silhouette + Internal Viscera) ---
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    arr[mask] = C_IND1
    arr[mask & (xx < cx) & dither] = C_IND2
    img = Image.fromarray(_apply_outline(arr), mode="RGBA")
    d = ImageDraw.Draw(img)
    # Trachea & Bronchi
    d.rectangle([62, 38, 66, 56], fill=C_FLS3, outline=C_VOID)
    for ty in range(40, 56, 3):
        d.line([62, ty, 66, ty], fill=C_FLS1)
    # Left & Right Lungs (muted crimson-violet lobes)
    d.polygon([(52, 54), (61, 53), (60, 79), (47, 78), (47, 62)], fill=C_FLS1, outline=C_VOID)
    d.polygon([(76, 54), (67, 53), (68, 79), (81, 78), (81, 62)], fill=C_FLS1, outline=C_VOID)
    d.polygon([(53, 57), (59, 56), (58, 75), (50, 75)], fill=C_FLS2)
    d.polygon([(75, 57), (69, 56), (70, 75), (78, 75)], fill=C_FLS2)
    # Heart (slightly off-center right of viewer = anatomical left) + Aorta
    d.ellipse([60, 59, 73, 76], fill=C_BLD3, outline=C_VOID)
    d.ellipse([62, 61, 70, 72], fill=C_BLD4)
    d.point((64, 64), fill=C_BLD5)
    d.line([65, 53, 65, 61], fill=C_BLD2, width=2)
    # Liver (anatomical right = viewer left)
    d.polygon([(48, 80), (66, 80), (60, 91), (48, 89)], fill=C_BLD1, outline=C_VOID)
    # Stomach (viewer right)
    d.ellipse([62, 81, 78, 92], fill=C_FLS2, outline=C_VOID)
    # Coiled Intestines
    d.rectangle([50, 93, 78, 111], fill=C_FLS1, outline=C_VOID)
    for iy in (96, 101, 106):
        d.line([52, iy, 76, iy], fill=C_FLS3, width=2)
        d.line([52, iy + 2, 76, iy + 2], fill=C_BLD0, width=1)
    _save_plate(img, "body_organs.png")

    # --- 4. BONES PLATE (body_bones.png — Surgical Ivory Skeleton) ---
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    arr[mask] = C_IND0
    img = Image.fromarray(_apply_outline(arr), mode="RGBA")
    d = ImageDraw.Draw(img)
    # Skull
    d.ellipse([54, 9, 74, 31], fill=C_IVOR, outline=C_VOID)
    d.rectangle([58, 27, 70, 36], fill=C_FLS4, outline=C_VOID)
    d.rectangle([57, 19, 62, 24], fill=C_VOID)
    d.rectangle([66, 19, 71, 24], fill=C_VOID)
    d.polygon([(64, 24), (62, 28), (66, 28)], fill=C_VOID)
    # Spine
    for vy in range(37, 112, 5):
        d.rectangle([62, vy, 66, vy + 3], fill=C_IVOR, outline=C_ASH1)
    # Clavicles & Ribcage
    d.line([43, 49, 62, 51], fill=C_IVOR, width=2)
    d.line([85, 49, 66, 51], fill=C_IVOR, width=2)
    for ry in (54, 60, 66, 72, 78):
        span = 18 - (ry - 54) // 5
        d.arc([64 - span, ry - 2, 64 + span, ry + 7], 190, 350, fill=C_IVOR, width=2)
    d.rectangle([62, 51, 66, 76], fill=C_FLS4)  # Sternum
    # Pelvis
    d.polygon([(47, 102), (81, 102), (76, 116), (68, 112), (60, 112), (52, 116)], fill=C_IVOR, outline=C_ASH1)
    d.ellipse([52, 105, 60, 112], fill=C_IND0)
    d.ellipse([68, 105, 76, 112], fill=C_IND0)
    # Arms (Humeri & Forearms)
    for side in (-1, 1):
        d.line([64 + side * 23, 52, 64 + side * 30, 86], fill=C_IVOR, width=3)
        d.line([64 + side * 30, 88, 64 + side * 36, 120], fill=C_FLS4, width=2)
        d.ellipse([64 + side * 23 - 3, 49, 64 + side * 23 + 3, 55], fill=C_IVOR)
    # Legs (Femurs & Tibiae)
    for side in (-1, 1):
        d.line([64 + side * 12, 113, 64 + side * 13, 147], fill=C_IVOR, width=3)
        d.line([64 + side * 13, 150, 64 + side * 15, 182], fill=C_FLS4, width=3)
        d.ellipse([64 + side * 13 - 3, 145, 64 + side * 13 + 3, 151], fill=C_IVOR)
    _save_plate(img, "body_bones.png")

    # --- 5. NERVOUS SYSTEM SNP PLATE (body_nervous_snp.png) ---
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    arr[mask] = C_IND0
    img = Image.fromarray(_apply_outline(arr), mode="RGBA")
    d = ImageDraw.Draw(img)
    # Cranial outline (faint SNC glow at top) + glowing brass spinal cord
    d.ellipse([56, 11, 72, 29], fill=C_BRS2, outline=C_BRS4)
    d.ellipse([59, 14, 69, 25], fill=C_BRS4)
    d.line([64, 28, 64, 112], fill=C_BRS5, width=3)
    d.line([64, 28, 64, 112], fill=C_BRS6, width=1)
    # Sympathetic rib branches
    for ry in (52, 60, 68, 76, 84, 92):
        d.line([64, ry, 48, ry + 4], fill=C_BRS3, width=1)
        d.line([64, ry, 80, ry + 4], fill=C_BRS3, width=1)
    # Brachial plexus down arms (golden SNP axons)
    for side in (-1, 1):
        d.line([64, 46, 64 + side * 23, 52, 64 + side * 30, 88, 64 + side * 36, 124], fill=C_BRS4, width=2)
        d.line([64 + side * 25, 66, 64 + side * 29, 78], fill=C_BRS6, width=1)
    # Sciatic nerves down both legs
    for side in (-1, 1):
        d.line([64, 108, 64 + side * 12, 118, 64 + side * 13, 148, 64 + side * 15, 182], fill=C_BRS4, width=2)
        d.line([64 + side * 12, 128, 64 + side * 8, 142], fill=C_BRS3, width=1)
        d.line([64 + side * 14, 158, 64 + side * 18, 174], fill=C_BRS3, width=1)
    _save_plate(img, "body_nervous_snp.png")

    # --- 6. BODY HORROR CORRUPTION OVERLAY (body_corruption_overlay.png) ---
    cor_img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cor_img)
    # Creeping dark arterial veins & fungal necrosis lesions strictly inside body mask
    vein_paths = [
        [(64, 26), (60, 44), (52, 58), (44, 76), (34, 100)],
        [(64, 26), (70, 46), (78, 62), (88, 84), (96, 112)],
        [(64, 52), (58, 70), (66, 86), (56, 106), (52, 134), (50, 166)],
        [(64, 56), (72, 74), (68, 94), (75, 118), (77, 152)],
    ]
    for path in vein_paths:
        cd.line(path, fill=C_BLD1, width=2)
        cd.line([(x + 1, y) for x, y in path], fill=C_VIO1, width=1)
    # Dark necrotic lesions & mycopathy nodules
    for lx, ly, lr in ((55, 62, 4), (73, 78, 5), (58, 95, 4), (51, 132, 3), (77, 144, 3), (64, 22, 4)):
        cd.ellipse([lx - lr, ly - lr, lx + lr, ly + lr], fill=C_BLD0, outline=C_BLD3)
        cd.point((lx, ly), fill=C_MYC3)
    cor_arr = np.array(cor_img, dtype=np.uint8)
    cor_arr[~mask] = 0
    _save_plate(Image.fromarray(cor_arr, mode="RGBA"), "body_corruption_overlay.png")


def generate_brain_plates() -> None:
    w, h = 160, 160
    yy, xx = np.indices((h, w))
    dither = ((xx + yy) % 2) == 0

    # Lateral anatomical brain silhouette: cerebrum oval + temporal lobe bulge + cerebellum + brainstem
    cerebrum = ((xx - 80.0) / 58.0) ** 2 + ((yy - 66.0) / 44.0) ** 2 <= 1.0
    frontal_bulge = ((xx - 44.0) / 28.0) ** 2 + ((yy - 70.0) / 26.0) ** 2 <= 1.0
    temporal_bulge = ((xx - 76.0) / 34.0) ** 2 + ((yy - 96.0) / 20.0) ** 2 <= 1.0
    cerebellum = ((xx - 114.0) / 22.0) ** 2 + ((yy - 110.0) / 16.0) ** 2 <= 1.0
    brainstem = (yy >= 104) & (yy <= 148) & (np.abs(xx - (84.0 + (yy - 104) * 0.08)) <= np.clip(11.0 - (yy - 104) * 0.08, 6.5, 11.0))
    brain_mask = cerebrum | frontal_bulge | temporal_bulge | cerebellum | brainstem

    arr = np.zeros((h, w, 4), dtype=np.uint8)
    # Distinct color-tinted anatomical regions (gothic surgical atlas tones!)
    # 1. Frontal Lobe (left, curved sulcus boundary): pale ivory-flesh
    sulcus_x = 73.0 - (yy - 24.0) * 0.14
    m_frontal = brain_mask & (xx < sulcus_x) & (yy < 88)
    # 2. Language Broca (lower frontal) & Wernicke (upper temporal) curved cortical zones
    broca = ((xx - 56.0) / 14.0) ** 2 + ((yy - 76.0) / 10.0) ** 2 <= 1.0
    wernicke = ((xx - 92.0) / 15.0) ** 2 + ((yy - 82.0) / 10.0) ** 2 <= 1.0
    m_lang = brain_mask & (broca | wernicke)
    # 3. Parietal/Occipital Senses (upper-right): cool surgical slate-ivory
    m_senses = brain_mask & (xx >= sulcus_x) & (yy < 92)
    # 4. Temporal / Hippocampus (lower-mid): dusky violet-flesh
    m_hippo = brain_mask & (xx >= 46) & (xx <= 108) & (yy >= 84) & ~brainstem
    # 5. Cerebellum & Brainstem (Limbic Core & Extraction Graft)
    m_limbic = cerebellum | brainstem

    arr[m_frontal] = C_FLS3
    arr[m_frontal & dither] = C_FLS4
    arr[m_senses] = C_ASH3
    arr[m_senses & dither] = C_STL2
    arr[m_hippo] = C_FLS2
    arr[m_hippo & dither] = C_VIO1
    arr[m_lang] = C_BRS4
    arr[m_lang & ~dither] = C_FLS3
    arr[m_limbic] = C_FLS1
    arr[cerebellum & dither] = C_FLS2

    # Organic cortical gyri / sulci wrinkles across cerebrum
    wave = np.sin(xx * 0.24 + np.cos(yy * 0.22) * 2.2) + np.cos(yy * 0.28 - xx * 0.12)
    sulci = (cerebrum | frontal_bulge | temporal_bulge) & (np.abs(wave) < 0.26)
    arr[sulci] = C_FLS0
    # Cerebellum horizontal folia ridges
    folia = cerebellum & ((yy % 4) == 0)
    arr[folia] = C_IND1

    img = Image.fromarray(_apply_outline(arr), mode="RGBA")
    d = ImageDraw.Draw(img)
    # Central sulcus & Sylvian fissure separating lobes cleanly
    d.line([74, 24, 70, 58, 66, 84], fill=C_VOID, width=2)
    d.line([48, 86, 78, 82, 108, 76], fill=C_VOID, width=2)
    # Oxidized brass Surgical-Organic Single-Band Extraction Collar clamped around Brainstem!
    d.rectangle([74, 122, 98, 134], fill=C_BRS3, outline=C_VOID)
    d.line([75, 124, 97, 124], fill=C_BRS5)
    d.rectangle([82, 125, 90, 131], fill=C_MYC3, outline=C_VOID)
    d.point((85, 127), fill=C_MYC4)
    # Glowing Hippocampus inner curve marker
    d.arc([62, 88, 92, 108], 180, 35, fill=C_IVOR, width=2)
    _save_plate(img, "brain_snc_detail.png")

    # --- 8. BRAIN PARASITIC CORRUPTION OVERLAY (brain_corruption_overlay.png) ---
    bcor = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bcor)
    tendrils = [
        [(86, 130), (80, 108), (64, 92), (44, 76), (34, 56)],
        [(86, 130), (92, 104), (104, 84), (120, 62), (130, 48)],
        [(84, 124), (72, 98), (74, 68), (82, 38)],
        [(62, 90), (84, 84), (106, 94), (124, 108)],
    ]
    for path in tendrils:
        bd.line(path, fill=C_BLD2, width=3)
        bd.line([(x + 1, y - 1) for x, y in path], fill=C_VIO1, width=1)
    for nx, ny in ((50, 64), (74, 86), (98, 64), (86, 116), (112, 98)):
        bd.ellipse([nx - 4, ny - 4, nx + 4, ny + 4], fill=C_BLD0, outline=C_BLD4)
        bd.point((nx, ny), fill=C_MYC4)
    bcor_arr = np.array(bcor, dtype=np.uint8)
    bcor_arr[~brain_mask] = 0
    _save_plate(Image.fromarray(bcor_arr, mode="RGBA"), "brain_corruption_overlay.png")


def _save_subplate(img: Image.Image, subdir: str, filename: str) -> None:
    target_dir = OUT_DIR / subdir
    target_dir.mkdir(parents=True, exist_ok=True)
    path = target_dir / filename
    q = quantize_to_master_palette(img)
    q.save(path, "PNG")
    ok, msg = verify_png(path)
    print(f"[anatomy_art] {path}: {msg}")
    if not ok:
        raise RuntimeError(f"Palette lock failed on {path}: {msg}")


def generate_skin_zoom_plates() -> None:
    w, h = 160, 160

    # 1. FACE ZOOM (10 independent slots: 2 eyes, 2 ears, nose, tongue, 4 dental slots)
    face = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(face)
    # Ears
    d.ellipse([18, 54, 38, 92], fill=C_FLS2, outline=C_VOID)
    d.ellipse([23, 62, 34, 84], fill=C_FLS1, outline=C_FLS0)
    d.ellipse([122, 54, 142, 92], fill=C_FLS2, outline=C_VOID)
    d.ellipse([126, 62, 137, 84], fill=C_FLS1, outline=C_FLS0)
    # Head oval & jaw
    d.ellipse([32, 14, 128, 138], fill=C_FLS3, outline=C_VOID)
    d.ellipse([42, 22, 118, 96], fill=C_FLS4)
    # Eyes (independent left & right orbits)
    for ex in (58, 102):
        d.ellipse([ex - 14, 52, ex + 14, 68], fill=C_FLS1, outline=C_VOID)
        d.ellipse([ex - 11, 55, ex + 11, 65], fill=C_IVOR, outline=C_VOID)
        d.ellipse([ex - 5, 56, ex + 5, 64], fill=C_IND2, outline=C_VOID)
        d.rectangle([ex - 2, 58, ex + 1, 61], fill=C_VOID)
        d.point((ex - 2, 57), fill=C_IVOR)
    # Nose bridge & nostrils
    d.polygon([(80, 62), (71, 88), (89, 88)], fill=C_FLS2, outline=C_FLS0)
    d.ellipse([73, 84, 78, 88], fill=C_FLS0)
    d.ellipse([82, 84, 87, 88], fill=C_FLS0)
    # Open clinical mouth showing upper arch, lower arch, 2 canines & tongue
    d.rounded_rectangle([54, 98, 106, 128], radius=8, fill=C_BLD0, outline=C_VOID)
    # Tongue
    d.ellipse([66, 112, 94, 126], fill=C_BLD3, outline=C_BLD1)
    d.line([80, 113, 80, 124], fill=C_BLD1)
    # Upper dental arch & two distinct canines
    for tx in (68, 74, 80, 86):
        d.rectangle([tx, 100, tx + 5, 107], fill=C_IVOR, outline=C_VOID)
    d.polygon([(60, 100), (67, 100), (63, 111)], fill=C_BRS5, outline=C_VOID)  # Left canine
    d.polygon([(93, 100), (100, 100), (97, 111)], fill=C_BRS5, outline=C_VOID)  # Right canine
    # Lower dental arch
    for tx in (64, 71, 78, 85, 92):
        d.rectangle([tx, 121, tx + 5, 126], fill=C_ASH4, outline=C_VOID)
    _save_subplate(face, "skin", "face_zoom.png")

    # 2. HANDS ZOOM (Left & Right palms/digits)
    hands = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hands)
    for cx, flip in ((46, 1), (114, -1)):
        # Wrist + palm
        hd.rectangle([cx - 12, 112, cx + 12, 146], fill=C_FLS2, outline=C_VOID)
        hd.rounded_rectangle([cx - 18, 66, cx + 18, 116], radius=6, fill=C_FLS3, outline=C_VOID)
        # 4 fingers
        for i, (dx, fy) in enumerate(((-14, 24), (-5, 18), (5, 21), (14, 30))):
            hd.rounded_rectangle([cx + dx - 3, fy, cx + dx + 3, 72], radius=2, fill=C_FLS4, outline=C_VOID)
        # Thumb
        tx = cx + flip * 22
        hd.polygon([(cx + flip * 14, 82), (tx, 64), (tx + flip * 5, 70), (cx + flip * 16, 100)], fill=C_FLS3, outline=C_VOID)
        # Palm crease & veins
        hd.line([cx - 11, 86, cx + 11, 92], fill=C_FLS1)
        hd.line([cx - 8, 98, cx + 10, 102], fill=C_FLS1)
    _save_subplate(hands, "skin", "hands_zoom.png")

    # 3. FEET ZOOM (Left & Right anatomical feet)
    feet = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    fd = ImageDraw.Draw(feet)
    for cx, inner in ((48, 1), (112, -1)):
        # Ankle & foot silhouette
        fd.ellipse([cx - 16, 98, cx + 16, 142], fill=C_FLS2, outline=C_VOID)
        fd.polygon([(cx - 18, 52), (cx + 18, 52), (cx + 14, 114), (cx - 14, 114)], fill=C_FLS3, outline=C_VOID)
        # 5 toes (big toe on inner side)
        toe_offsets = [(-12, 34, 6), (-4, 38, 4), (3, 41, 4), (9, 44, 3), (15, 48, 3)]
        if inner == 1:
            toe_offsets = [(12, 34, 6), (4, 38, 4), (-3, 41, 4), (-9, 44, 3), (-15, 48, 3)]
        for dx, ty, rad in toe_offsets:
            fd.ellipse([cx + dx - rad, ty, cx + dx + rad, ty + rad * 2 + 4], fill=C_FLS4, outline=C_VOID)
    _save_subplate(feet, "skin", "feet_zoom.png")


def generate_organ_zoom_plates() -> None:
    w, h = 160, 160

    def _new() -> tuple[Image.Image, ImageDraw.ImageDraw]:
        im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        return im, ImageDraw.Draw(im)

    # 1. HEART
    im, d = _new()
    d.rectangle([68, 18, 82, 54], fill=C_BLD2, outline=C_VOID)  # Aorta
    d.rectangle([86, 24, 98, 56], fill=C_IND2, outline=C_VOID)  # Vena cava
    d.polygon([(46, 54), (82, 42), (114, 62), (98, 126), (76, 142), (48, 102)], fill=C_BLD3, outline=C_VOID)
    d.polygon([(54, 62), (78, 54), (96, 72), (82, 126), (56, 96)], fill=C_BLD4)
    d.line([(72, 52), (76, 86), (68, 118)], fill=C_BLD1, width=3)
    d.line([(76, 86), (96, 102)], fill=C_BLD1, width=2)
    _save_subplate(im, "organs", "heart.png")

    # 2. LUNGS
    im, d = _new()
    d.rectangle([74, 16, 86, 68], fill=C_ASH4, outline=C_VOID)  # Trachea
    for y in range(22, 66, 7):
        d.line([75, y, 85, y], fill=C_ASH2)
    d.polygon([(74, 48), (38, 58), (24, 104), (36, 138), (68, 132), (70, 68)], fill=C_FLS2, outline=C_VOID)
    d.polygon([(86, 48), (122, 58), (136, 104), (124, 138), (92, 132), (90, 68)], fill=C_FLS2, outline=C_VOID)
    d.line([(74, 62), (50, 88), (42, 118)], fill=C_BLD2, width=2)
    d.line([(86, 62), (110, 88), (118, 118)], fill=C_BLD2, width=2)
    _save_subplate(im, "organs", "lungs.png")

    # 3. LIVER
    im, d = _new()
    d.polygon([(26, 74), (62, 44), (124, 48), (134, 72), (108, 112), (54, 118), (28, 98)], fill=C_BLD2, outline=C_VOID)
    d.polygon([(38, 76), (66, 54), (112, 56), (98, 96), (52, 102)], fill=C_BLD3)
    d.line([(86, 50), (80, 112)], fill=C_BLD0, width=3)  # Falciform ligament
    d.ellipse([96, 102, 118, 122], fill=C_MYC2, outline=C_VOID)  # Gallbladder
    _save_subplate(im, "organs", "liver.png")

    # 4. STOMACH
    im, d = _new()
    d.rectangle([70, 16, 84, 48], fill=C_FLS2, outline=C_VOID)
    d.polygon([(70, 44), (44, 56), (34, 92), (56, 130), (104, 132), (126, 104), (110, 88), (88, 96), (84, 48)], fill=C_FLS3, outline=C_VOID)
    d.arc([48, 62, 106, 120], 90, 270, fill=C_BLD2, width=2)
    d.arc([58, 72, 102, 114], 90, 260, fill=C_FLS1, width=2)
    _save_subplate(im, "organs", "stomach.png")

    # 5. INTESTINE
    im, d = _new()
    # Outer colon frame
    d.rounded_rectangle([26, 28, 134, 132], radius=16, fill=C_FLS2, outline=C_VOID)
    d.rounded_rectangle([46, 48, 114, 112], radius=10, fill=C_BLD0, outline=C_VOID)
    # Coiled small intestine loops
    for row in range(54, 104, 12):
        d.rounded_rectangle([50, row, 110, row + 10], radius=4, fill=C_FLS3, outline=C_VOID)
        d.line([54, row + 4, 106, row + 4], fill=C_FLS4)
    _save_subplate(im, "organs", "intestine.png")

    # 6. THYROID
    im, d = _new()
    d.rectangle([68, 18, 92, 142], fill=C_ASH3, outline=C_VOID)  # Trachea behind gland
    for y in range(24, 138, 9):
        d.line([70, y, 90, y], fill=C_ASH2, width=2)
    # Butterfly lobes + isthmus
    d.ellipse([36, 42, 74, 114], fill=C_BRS4, outline=C_VOID)
    d.ellipse([86, 42, 124, 114], fill=C_BRS4, outline=C_VOID)
    d.rectangle([64, 72, 96, 94], fill=C_BRS3, outline=C_VOID)
    d.ellipse([44, 52, 66, 98], fill=C_BRS5)
    d.ellipse([94, 52, 116, 98], fill=C_BRS5)
    _save_subplate(im, "organs", "thyroid.png")


def generate_brain_lobe_zoom_plates() -> None:
    """Generates 6 clean zoomed cerebral lobe plates highlighting each functional region."""
    base_path = OUT_DIR / "brain_snc_detail.png"
    base_img = Image.open(base_path).convert("RGBA")
    base_arr = np.array(base_img, dtype=np.uint8)
    w, h = base_img.size
    yy, xx = np.indices((h, w))
    alpha_mask = base_arr[:, :, 3] > 0

    lobe_specs = [
        ("frontal.png", (xx < 72) & (yy < 90), C_BRS5, (52, 54)),
        ("temporal.png", (xx >= 46) & (xx <= 108) & (yy >= 78) & (yy <= 116), C_VIO1, (76, 94)),
        ("parietal.png", (xx >= 70) & (xx <= 118) & (yy < 72), C_STL2, (94, 48)),
        ("occipital.png", (xx > 106) & (yy >= 48) & (yy <= 100), C_MYC4, (124, 76)),
        ("limbic.png", ((xx - 82.0) / 26.0) ** 2 + ((yy - 86.0) / 18.0) ** 2 <= 1.0, C_MYC3, (82, 86)),
        ("cerebellum_brainstem.png", (yy >= 98) & (xx >= 70), C_BLD4, (100, 120)),
    ]

    for fname, region_mask, highlight_col, focus_pt in lobe_specs:
        out = base_arr.copy()
        # Dim non-selected regions into cool obsidian-slate so the zoomed lobe pops immediately
        dim_mask = alpha_mask & ~region_mask
        out[dim_mask] = C_IND1
        # Brighten & tint selected lobe cleanly
        sel = alpha_mask & region_mask
        dither = ((xx + yy) % 2) == 0
        out[sel & dither] = highlight_col
        im = Image.fromarray(out, mode="RGBA")
        d = ImageDraw.Draw(im)
        fx, fy = focus_pt
        d.ellipse([fx - 18, fy - 18, fx + 18, fy + 18], outline=C_BRS5, width=2)
        d.line([fx - 24, fy, fx - 12, fy], fill=C_IVOR, width=1)
        d.line([fx + 12, fy, fx + 24, fy], fill=C_IVOR, width=1)
        d.line([fx, fy - 24, fx, fy - 12], fill=C_IVOR, width=1)
        d.line([fx, fy + 12, fx, fy + 24], fill=C_IVOR, width=1)
        _save_subplate(im, "brain", fname)


if __name__ == "__main__":
    generate_body_plates()
    generate_brain_plates()
    generate_skin_zoom_plates()
    generate_organ_zoom_plates()
    generate_brain_lobe_zoom_plates()
