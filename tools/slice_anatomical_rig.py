#!/usr/bin/env python3
"""
6-Limb Modular Anatomical Rig Slicer for Progetto Dimenticanza (W08-C).
Slices assets/art/sprites/rat_mutant_combat.png (+ normal map) into 6 independent aligned 144x144 layers:
  - torso_base.png (including 100% protected tail)
  - head.png
  - left_arm.png
  - right_arm.png
  - left_leg.png
  - right_leg.png
Plus organic contour-hugging dark-crimson gothic severed wounds (zero cartoon ovals!)
along the exact anatomical cut seams.
"""

from pathlib import Path
import numpy as np
from PIL import Image

SRC_DIFFUSE = Path("assets/art/sprites/rat_mutant_combat.png")
SRC_NORMAL = Path("assets/art/sprites/rat_mutant_combat_n.png")
OUT_DIR = Path("assets/art/sprites/rigs/rat_mutant")
INSPECT_DIR = Path("/tmp/rat_rig_inspect")

# Dark gothic gore colors faithful to the Master Palette (zero neon red)
COL_VOID_BLOOD = np.array([36, 7, 12, 255], dtype=np.uint8)     # #24070c
COL_DARK_CLOT = np.array([77, 16, 24, 255], dtype=np.uint8)     # #4d1018
COL_ARTERIAL = np.array([122, 28, 36, 255], dtype=np.uint8)     # #7a1c24
COL_SHADE_RIM = np.array([46, 13, 22, 235], dtype=np.uint8)     # #2e0d16
COL_BONE_LIGHT = np.array([212, 181, 163, 255], dtype=np.uint8) # #d4b5a3
COL_BONE_DARK = np.array([150, 110, 100, 255], dtype=np.uint8)  # #966e64


def _dilate4(mask: np.ndarray, iterations: int = 1) -> np.ndarray:
    out = mask.copy()
    for _ in range(iterations):
        p = np.pad(out, 1, mode="constant", constant_values=False)
        out = out | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    return out


def _dilate8(mask: np.ndarray, iterations: int = 1) -> np.ndarray:
    out = mask.copy()
    for _ in range(iterations):
        p = np.pad(out, 1, mode="constant", constant_values=False)
        out = (
            out
            | p[:-2, :-2] | p[:-2, 1:-1] | p[:-2, 2:]
            | p[1:-1, :-2] | p[1:-1, 2:]
            | p[2:, :-2] | p[2:, 1:-1] | p[2:, 2:]
        )
    return out


def paint_contour_wound(
    torso_mask: np.ndarray,
    limb_mask: np.ndarray,
    rng: np.random.Generator,
    drip_count: int = 3,
    bone_flecks: int = 3,
    extra_flesh_depth: int = 2,
) -> np.ndarray:
    """
    Paints an organic pixel-art lacerated stump directly along the real anatomical seam
    between torso_mask and limb_mask — zero geometric ovals, strictly gothic dark crimson + micro bone flecks.
    """
    h, w = torso_mask.shape
    canvas = np.zeros((h, w, 4), dtype=np.uint8)
    yy, xx = np.indices((h, w))

    # Seam on torso side touching the severed limb
    limb_near1 = _dilate8(limb_mask, 1)
    limb_near2 = _dilate8(limb_mask, 2)
    limb_near4 = _dilate8(limb_mask, 4)

    # Seam on limb side (1-2px jagged torn flesh lip extending slightly outward)
    torso_near1 = _dilate4(torso_mask, 1)
    torso_near2 = _dilate4(torso_mask, extra_flesh_depth)

    seam_outer_shade = torso_mask & limb_near4 & ~limb_near2
    seam_inner_flesh = torso_mask & limb_near2
    seam_core = torso_mask & limb_near1

    # Organic jagged fringe on the limb side of the cut
    noise = ((xx * 17 + yy * 31) ^ (xx * 7 - yy * 13)) & 7
    torn_lip = limb_mask & torso_near2 & ((noise <= 4) | torso_near1)

    dither = ((xx + yy) % 2) == 0

    # 1. Shaded bruised rim receding into torso
    canvas[seam_outer_shade & dither] = COL_SHADE_RIM
    canvas[seam_outer_shade & ~dither] = np.array([36, 7, 12, 165], dtype=np.uint8)

    # 2. Deep lacerated tissue along the cut line
    canvas[seam_inner_flesh & dither] = COL_DARK_CLOT
    canvas[seam_inner_flesh & ~dither] = COL_VOID_BLOOD

    # 3. Exposed arterial cut core + jagged torn flesh edge
    canvas[seam_core & dither] = COL_ARTERIAL
    canvas[seam_core & ~dither] = COL_DARK_CLOT
    canvas[torn_lip & dither] = COL_DARK_CLOT
    canvas[torn_lip & ~dither] = COL_VOID_BLOOD

    # 4. Tiny 1-2px dirty ivory bone splinters nestled near the center of the seam (never a white block!)
    core_ys, core_xs = np.where(seam_core)
    if len(core_xs) > 0:
        cy = float(np.median(core_ys))
        cx = float(np.median(core_xs))
        # Sort seam core pixels by proximity to seam center
        dists = (core_xs - cx) ** 2 + (core_ys - cy) ** 2
        order = np.argsort(dists)
        placed = 0
        for idx in order:
            if placed >= bone_flecks:
                break
            by, bx = int(core_ys[idx]), int(core_xs[idx])
            if placed == 0 or (abs(bx - int(cx)) + abs(by - int(cy))) >= 2:
                canvas[by, bx] = COL_BONE_LIGHT if placed == 0 else COL_BONE_DARK
                if placed == 0 and bx + 1 < w and seam_inner_flesh[by, bx + 1]:
                    canvas[by, bx + 1] = COL_BONE_DARK
                placed += 1

    # 5. Thin 1px vertical dark crimson blood drips descending from lowest seam pixels
    seam_ys, seam_xs = np.where(seam_core | torn_lip)
    if len(seam_xs) > 0:
        unique_xs = np.unique(seam_xs)
        if len(unique_xs) > 0:
            chosen_xs = rng.choice(unique_xs, size=min(drip_count, len(unique_xs)), replace=False)
            for dx in chosen_xs:
                ys_at_x = seam_ys[seam_xs == dx]
                start_y = int(ys_at_x.max())
                drip_len = int(rng.integers(4, 10))
                for step in range(1, drip_len + 1):
                    y = start_y + step
                    if 0 <= y < h:
                        if step < drip_len - 1:
                            col = COL_DARK_CLOT.copy() if step % 2 == 1 else COL_VOID_BLOOD.copy()
                            col[3] = 230
                        else:
                            col = COL_VOID_BLOOD.copy()
                            col[3] = 170
                        canvas[y, int(dx)] = col

    return canvas


def paint_torso_rupture(torso_mask: np.ndarray, rng: np.random.Generator) -> np.ndarray:
    """Paints a deep dark-crimson diagonal chest/belly rupture when torso is fatally damaged."""
    h, w = torso_mask.shape
    canvas = np.zeros((h, w, 4), dtype=np.uint8)
    yy, xx = np.indices((h, w))

    # Diagonal jagged visceral gash across bloated belly (x=54..88, y=64..92)
    diag = (yy - 78.0) - 0.55 * (xx - 71.0)
    jagged = 1.6 * np.sin(xx * 0.65) + 0.9 * np.cos(xx * 1.35)
    gash_dist = np.abs(diag + jagged)
    in_span = (xx >= 55) & (xx <= 87) & torso_mask

    core = in_span & (gash_dist <= 1.8)
    rim = in_span & (gash_dist > 1.8) & (gash_dist <= 3.4)
    dither = ((xx + yy) % 2) == 0

    canvas[rim & dither] = COL_SHADE_RIM
    canvas[rim & ~dither] = np.array([36, 7, 12, 180], dtype=np.uint8)
    canvas[core & dither] = COL_ARTERIAL
    canvas[core & ~dither] = COL_DARK_CLOT

    # Thin vertical trickles from the gash
    for dx in (60, 69, 76, 83):
        ys = np.where(core[:, dx])[0]
        if len(ys) > 0:
            y0 = int(ys.max())
            dlen = int(rng.integers(5, 11))
            for s in range(1, dlen + 1):
                if y0 + s < h and torso_mask[y0 + s, dx]:
                    canvas[y0 + s, dx] = COL_VOID_BLOOD if s % 2 == 0 else COL_DARK_CLOT
    return canvas


def paint_occluded_tail_bridge(torso_diff: np.ndarray, torso_norm: np.ndarray) -> None:
    """
    Fills the ~14px segment of the rat's tail that runs behind the right ankle (x=91..111, y=118..126)
    into torso_base.png using the tail's actual pixel tones, so when right_leg is severed the tail
    stays 100% continuous and unbroken. Because right_leg renders above torso_base, intact rendering
    remains pixel-identical to the original sprite.
    """
    # Tail center curve y_center(x) from x=86 (y=121.5) to x=113 (y=120.5)
    tail_dark = np.array([46, 31, 20, 255], dtype=np.uint8)   # #2e1f14 dark outline/underside
    tail_mid = np.array([74, 53, 53, 255], dtype=np.uint8)    # #4a3535 tail body shadow
    tail_hi = np.array([110, 79, 75, 255], dtype=np.uint8)    # #6e4f4b tail upper highlight
    tail_outline = np.array([11, 10, 16, 255], dtype=np.uint8) # #0b0a10 1px gothic outline

    for x in range(88, 115):
        t = (x - 88.0) / 26.0
        # Smooth upward arch matching pixels at x=87 (y=120..124) and x=113 (y=118..122)
        yc = 122.0 - 2.2 * np.sin(t * np.pi * 0.72)
        half_thick = 2.4 - 0.35 * t
        for y in range(116, 127):
            if torso_diff[y, x, 3] > 10:
                continue  # Don't overwrite existing torso/tail pixels
            dy = y - yc
            if abs(dy) <= half_thick + 0.9:
                if abs(dy) >= half_thick:
                    col = tail_outline
                elif dy < -0.5:
                    col = tail_hi if (x + y) % 2 == 0 else tail_mid
                elif dy < 1.0:
                    col = tail_mid
                else:
                    col = tail_dark
                torso_diff[y, x] = col
                torso_norm[y, x] = np.array([128, 112 if dy < 0 else 144, 248, 255], dtype=np.uint8)


def slice_rat_mutant_rig() -> None:
    if not SRC_DIFFUSE.exists():
        raise FileNotFoundError(f"Missing source combat sprite: {SRC_DIFFUSE}")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    diff_img = Image.open(SRC_DIFFUSE).convert("RGBA")
    diff = np.array(diff_img, dtype=np.uint8)
    h, w, _ = diff.shape

    if SRC_NORMAL.exists():
        norm = np.array(Image.open(SRC_NORMAL).convert("RGBA"), dtype=np.uint8)
    else:
        norm = np.zeros_like(diff)
        norm[:, :, 0] = 128
        norm[:, :, 1] = 128
        norm[:, :, 2] = 255
        norm[:, :, 3] = diff[:, :, 3]

    alpha = diff[:, :, 3] > 10
    yy, xx = np.indices((h, w))

    # Deterministic 1-2px organic jagged perturbation for natural anatomical seams
    jagged_x = np.round(1.3 * np.sin(yy * 0.45) + 0.8 * np.cos(yy * 0.85))
    jagged_y = np.round(1.3 * np.sin(xx * 0.42) + 0.7 * np.cos(xx * 0.9))

    # 1. HEAD mask: ALL horns/ears above y<=24 + rounded cranium + snarling jaw tapering cleanly to neck
    horns_top = (yy <= 24) & (xx >= 46) & (xx <= 98)
    cranium_oval = ((xx - 72.0) / 18.0) ** 2 + ((yy - 27.0) / 23.0) ** 2 <= 1.0
    ears_oval = (yy <= 34) & (
        ((xx - 72.0) / 25.0) ** 2 + ((yy - 22.0) / 14.0) ** 2 <= 1.0
    )
    neck_taper_half_w = np.clip(15.5 - (yy - 36.0) * 0.45, 7.0, 15.5)
    snout_and_neck = (
        (yy >= 34)
        & (yy <= 53.0 + jagged_y * 0.5)
        & (np.abs(xx - 72.0) <= neck_taper_half_w + jagged_x * 0.4)
    )
    head_mask = alpha & (horns_top | cranium_oval | ears_oval | snout_and_neck)

    # 2. LEFT_ARM & RIGHT_ARM masks: separate independent arms cut cleanly at shoulder/armpit
    # Armpit gap is at y=55..58, x=42..46 (left) and x=98..103 (right)
    t_sh = np.clip((yy - 26.0) / 30.0, 0.0, 1.0)
    left_shoulder_x = 45.0 - t_sh * 3.5 + jagged_x * 0.8
    right_shoulder_x = 99.0 + t_sh * 3.5 + jagged_x * 0.8

    left_arm_upper = (yy >= 20) & (yy <= 58) & (xx <= left_shoulder_x)
    left_arm_mid = (yy > 58) & (yy <= 78) & (xx <= 40)
    left_arm_lower = (yy > 78) & (yy <= 109) & (xx <= 30)
    left_arm_mask = alpha & (left_arm_upper | left_arm_mid | left_arm_lower) & ~head_mask

    right_arm_upper = (yy >= 20) & (yy <= 58) & (xx >= right_shoulder_x)
    right_arm_mid = (yy > 58) & (yy <= 78) & (xx >= 104)
    right_arm_lower = (yy > 78) & (yy <= 109) & (xx >= 114)
    right_arm_mask = alpha & (right_arm_upper | right_arm_mid | right_arm_lower) & ~head_mask

    # 3. TAIL protection mask (100% stays on torso_base!)
    # Tail descends from pelvis x=66..84 at y=106..118, sweeps across x=72..126 at y=118..126
    tail_root = (yy >= 105) & (yy <= 118) & (xx >= 66) & (xx <= 85)
    tail_mid = (yy >= 117) & (yy <= 126) & (xx >= 71) & (xx <= 92)
    tail_tip = (yy >= 117) & (yy <= 127) & (xx >= 109) & (xx <= 130)
    tail_protected = alpha & (tail_root | tail_mid | tail_tip)

    # 4. LEFT_LEG & RIGHT_LEG masks: separate independent hind legs cut cleanly at the hips
    left_hip_y = 87.0 + np.clip((xx - 30.0) * 0.52, 0.0, 18.0) + jagged_y * 0.8
    left_leg_mask = (
        alpha
        & (xx >= 22)
        & (xx <= 62)
        & (yy >= left_hip_y)
        & ~left_arm_mask
        & ~tail_protected
    )

    right_hip_y = 87.0 + np.clip((114.0 - xx) * 0.52, 0.0, 18.0) + jagged_y * 0.8
    right_leg_mask = (
        alpha
        & (xx >= 84)
        & (xx <= 124)
        & (yy >= right_hip_y)
        & ~right_arm_mask
        & ~tail_protected
    )

    # 5. TORSO_BASE mask: everything remaining (chest, bloated belly, tubes, pelvis & 100% intact tail)
    torso_mask = (
        alpha
        & ~head_mask
        & ~left_arm_mask
        & ~right_arm_mask
        & ~left_leg_mask
        & ~right_leg_mask
    )

    def extract_layer(mask: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        d_out = np.zeros_like(diff)
        n_out = np.zeros_like(norm)
        d_out[mask] = diff[mask]
        n_out[mask] = norm[mask]
        return d_out, n_out

    torso_d, torso_n = extract_layer(torso_mask)
    # Paint hidden tail segment behind right ankle into torso_base so tail stays unbroken when right_leg is severed!
    paint_occluded_tail_bridge(torso_d, torso_n)

    # Fill darkened hunched-back neck collar behind the jaw (y=36..52, x=56..88) on torso_base so decapitation
    # reveals a coherent dark shaded neck-collar rather than a deep empty V-cleft (completely hidden while head is intact)
    collar_dark = np.array([30, 27, 41, 255], dtype=np.uint8)   # #1e1b29
    collar_fur = np.array([46, 31, 20, 255], dtype=np.uint8)    # #2e1f14
    collar_outline = np.array([11, 10, 16, 255], dtype=np.uint8)
    for x in range(55, 90):
        arch_top = 38.0 + ((x - 72.0) ** 2) * 0.015 + (1.0 if (x % 3 == 0) else 0.0)
        for y in range(int(arch_top), 54):
            if torso_d[y, x, 3] > 10:
                continue
            if y == int(arch_top):
                torso_d[y, x] = collar_outline
            elif y <= int(arch_top) + 3:
                torso_d[y, x] = collar_fur if (x + y) % 2 == 0 else collar_dark
            else:
                torso_d[y, x] = collar_dark
            torso_n[y, x] = np.array([128, 118, 250, 255], dtype=np.uint8)

    head_d, head_n = extract_layer(head_mask)
    l_arm_d, l_arm_n = extract_layer(left_arm_mask)
    r_arm_d, r_arm_n = extract_layer(right_arm_mask)
    l_leg_d, l_leg_n = extract_layer(left_leg_mask)
    r_leg_d, r_leg_n = extract_layer(right_leg_mask)

    rng = np.random.default_rng(80820263)

    # Restrict seam painting strictly to anatomical joint regions (never paint wounds onto the tail or floating gaps!)
    torso_no_tail = torso_mask & ~tail_protected & (yy <= 112)
    neck_collar_mask = (torso_d[:, :, 3] > 10) & (yy >= 36) & (yy <= 58) & (xx >= 54) & (xx <= 90)
    head_cut_band = head_mask & (yy >= 36)
    left_shoulder_joint = left_arm_mask & (yy <= 60)
    right_shoulder_joint = right_arm_mask & (yy <= 60)
    left_hip_joint = left_leg_mask & (yy <= 110)
    right_hip_joint = right_leg_mask & (yy <= 110)

    # Organic contour-hugging severed wounds along real anatomical seams (ZERO cartoon ovals!)
    stump_head = paint_contour_wound(neck_collar_mask, head_cut_band & (yy <= 46), rng, drip_count=4, bone_flecks=3, extra_flesh_depth=1)
    stump_left_arm = paint_contour_wound(torso_no_tail, left_shoulder_joint, rng, drip_count=3, bone_flecks=3, extra_flesh_depth=2)
    stump_right_arm = paint_contour_wound(torso_no_tail, right_shoulder_joint, rng, drip_count=3, bone_flecks=3, extra_flesh_depth=2)
    stump_left_leg = paint_contour_wound(torso_no_tail, left_hip_joint, rng, drip_count=3, bone_flecks=2, extra_flesh_depth=2)
    stump_right_leg = paint_contour_wound(torso_no_tail, right_hip_joint, rng, drip_count=3, bone_flecks=2, extra_flesh_depth=2)
    stump_torso = paint_torso_rupture(torso_mask, rng)

    blood_stumps = np.zeros_like(diff)
    for layer in (stump_head, stump_left_arm, stump_right_arm, stump_left_leg, stump_right_leg):
        m = layer[:, :, 3] > 0
        blood_stumps[m] = layer[m]

    # Remove deprecated W08-B paired files if present so rig folder stays clean
    for old_name in (
        "upper_limbs.png", "upper_limbs_n.png",
        "lower_limbs.png", "lower_limbs_n.png",
        "stump_upper_limbs.png", "stump_lower_limbs.png",
    ):
        old_p = OUT_DIR / old_name
        if old_p.exists():
            old_p.unlink()
        old_imp = OUT_DIR / f"{old_name}.import"
        if old_imp.exists():
            old_imp.unlink()

    files = {
        "torso_base.png": torso_d,
        "torso_base_n.png": torso_n,
        "head.png": head_d,
        "head_n.png": head_n,
        "left_arm.png": l_arm_d,
        "left_arm_n.png": l_arm_n,
        "right_arm.png": r_arm_d,
        "right_arm_n.png": r_arm_n,
        "left_leg.png": l_leg_d,
        "left_leg_n.png": l_leg_n,
        "right_leg.png": r_leg_d,
        "right_leg_n.png": r_leg_n,
        "blood_stumps.png": blood_stumps,
        "stump_head.png": stump_head,
        "stump_left_arm.png": stump_left_arm,
        "stump_right_arm.png": stump_right_arm,
        "stump_left_leg.png": stump_left_leg,
        "stump_right_leg.png": stump_right_leg,
        "stump_torso.png": stump_torso,
    }

    for fname, arr in files.items():
        Image.fromarray(arr, mode="RGBA").save(OUT_DIR / fname)

    # Generate side-by-side inspection sheet in /tmp/rat_rig_inspect/ for visual QA
    INSPECT_DIR.mkdir(parents=True, exist_ok=True)
    bg_col = (24, 21, 34, 255)

    def compose(layers: list[np.ndarray]) -> Image.Image:
        out = Image.new("RGBA", (w, h), bg_col)
        for arr in layers:
            img = Image.fromarray(arr, mode="RGBA")
            out.alpha_composite(img)
        return out

    sheet = Image.new("RGBA", (w * 5, h), bg_col)
    sheet.paste(compose([torso_d, l_leg_d, r_leg_d, l_arm_d, r_arm_d, head_d]), (0, 0))
    sheet.paste(compose([torso_d, l_leg_d, r_leg_d, r_arm_d, head_d, stump_left_arm]), (w, 0))
    sheet.paste(compose([torso_d, r_arm_d, l_arm_d, head_d, stump_left_leg, stump_right_leg]), (w * 2, 0))
    sheet.paste(compose([torso_d, l_leg_d, r_leg_d, l_arm_d, r_arm_d, stump_head]), (w * 3, 0))
    sheet.paste(compose([torso_d, stump_head, stump_left_arm, stump_right_arm, stump_left_leg, stump_right_leg]), (w * 4, 0))
    sheet.resize((w * 5 * 2, h * 2), Image.Resampling.NEAREST).save(INSPECT_DIR / "rat_rig_qa_sheet.png")

    print(
        f"[slice_anatomical_rig] Wrote {len(files)} aligned 144x144 6-limb rig assets to {OUT_DIR} "
        f"(px: head={int(head_mask.sum())}, l_arm={int(left_arm_mask.sum())}, r_arm={int(right_arm_mask.sum())}, "
        f"torso={int(torso_mask.sum())}, l_leg={int(left_leg_mask.sum())}, r_leg={int(right_leg_mask.sum())}, "
        f"tail_protected={int(tail_protected.sum())})"
    )


if __name__ == "__main__":
    slice_rat_mutant_rig()
