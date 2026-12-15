#!/usr/bin/env python3
"""
Modular Anatomical Rig Slicer for Progetto Dimenticanza (W08-B).
Slices assets/art/sprites/rat_mutant_combat.png (+ normal map) into aligned 144x144 layers
under assets/art/sprites/rigs/rat_mutant/ with jagged gothic dark-crimson severed-stump overlays.
"""

from pathlib import Path
import numpy as np
from PIL import Image

SRC_DIFFUSE = Path("assets/art/sprites/rat_mutant_combat.png")
SRC_NORMAL = Path("assets/art/sprites/rat_mutant_combat_n.png")
OUT_DIR = Path("assets/art/sprites/rigs/rat_mutant")


def paint_stump_splatter(
    canvas: np.ndarray,
    cx: int,
    cy: int,
    rx: float,
    ry: float,
    rng: np.random.Generator,
    drips: int = 4,
) -> None:
    """Paints an organic jagged dark-crimson severed flesh & bone stump at (cx, cy)."""
    h, w, _ = canvas.shape
    yy, xx = np.indices((h, w))
    # Deterministic organic ragged edge perturbation
    noise = (
        0.16 * np.sin(xx * 0.75 + yy * 0.45 + cx)
        + 0.12 * np.cos(yy * 0.9 - xx * 0.35 + cy)
    )
    dist = ((xx - cx) / max(rx, 1.0)) ** 2 + ((yy - cy) / max(ry, 1.0)) ** 2 + noise

    rim = (dist <= 1.15) & (dist > 0.58)
    inner = dist <= 0.58
    bone = ((xx - cx) / max(rx * 0.30, 1.0)) ** 2 + ((yy - cy) / max(ry * 0.28, 1.0)) ** 2 <= 1.0

    # Checkerboard dithered dark gothic blood tones matching the 40-color palette
    dither = ((xx + yy) % 2) == 0
    canvas[rim & dither] = np.array([56, 12, 18, 250], dtype=np.uint8)
    canvas[rim & ~dither] = np.array([82, 16, 22, 245], dtype=np.uint8)
    canvas[inner & dither] = np.array([128, 22, 26, 255], dtype=np.uint8)
    canvas[inner & ~dither] = np.array([154, 30, 32, 255], dtype=np.uint8)
    canvas[bone] = np.array([198, 182, 156, 255], dtype=np.uint8)

    # Pixel-art blood drips hanging beneath the severed junction
    for _ in range(drips):
        dx = int(rng.integers(-max(2, int(rx * 0.7)), max(3, int(rx * 0.7) + 1)))
        drip_len = int(rng.integers(5, 13))
        x = max(0, min(w - 1, cx + dx))
        for step in range(drip_len):
            y = cy + int(ry * 0.55) + step
            if 0 <= y < h:
                alpha = 240 if step < drip_len - 2 else 170
                col = [122, 18, 24, alpha] if step % 2 == 0 else [78, 12, 18, alpha]
                canvas[y, x] = np.array(col, dtype=np.uint8)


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

    # 1. HEAD mask: horns, ears, cranium, snout & snarling jaw
    head_ellipse = ((xx - 72.0) / 24.5) ** 2 + ((yy - 26.0) / 27.5) ** 2 <= 1.0
    head_top = (yy < 24) & (xx >= 48) & (xx <= 96)
    head_jaw = (yy >= 42) & (yy <= 56) & (np.abs(xx - 72) <= np.maximum(0, 14 - (yy - 42)))
    head_mask = alpha & (head_ellipse | head_top | head_jaw)

    # 2. UPPER LIMBS mask: shoulders, biceps, forearms & foreclaws (no thigh pixels!)
    # Smooth diagonal shoulder cut from upper traps (x=48 / x=96 at y=20) to armpits (x=40 / x=104 at y=58)
    t_sh = np.clip((yy - 20.0) / 38.0, 0.0, 1.0)
    left_cut = 48.0 - t_sh * 8.0
    right_cut = 96.0 + t_sh * 8.0
    not_thigh = ~((yy >= 80) & (xx >= 27) & (xx <= 117))
    left_arm = (yy >= 16) & (yy <= 109) & (xx <= left_cut) & not_thigh
    right_arm = (yy >= 16) & (yy <= 109) & (xx >= right_cut) & not_thigh
    upper_limbs_mask = alpha & (left_arm | right_arm) & ~head_mask

    # 3. LOWER LIMBS mask: full left & right hind legs + claws (keep tail cleanly on torso)
    left_leg = (yy >= 92) & (xx >= 20) & (xx <= 60) & (yy >= 90 + (xx - 34) * 0.45)
    # Right leg: full thigh, knee, calf & claws; only exclude the tail extending right of x=108 in y=114..128
    tail_right_tip = (yy >= 114) & (yy <= 128) & (xx >= 109)
    tail_mid_bridge = (yy >= 110) & (yy <= 128) & (xx <= 92)
    right_leg = (
        (yy >= 92)
        & (xx >= 84)
        & (xx <= 124)
        & (yy >= 90 + (110 - xx) * 0.45)
        & ~tail_right_tip
        & ~tail_mid_bridge
    )
    lower_limbs_mask = alpha & (left_leg | right_leg) & ~upper_limbs_mask & ~head_mask

    # 4. TORSO BASE mask: remaining chest, bloated belly, tubes & tail
    torso_mask = alpha & ~head_mask & ~upper_limbs_mask & ~lower_limbs_mask

    def extract_layer(mask: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        d_out = np.zeros_like(diff)
        n_out = np.zeros_like(norm)
        d_out[mask] = diff[mask]
        n_out[mask] = norm[mask]
        return d_out, n_out

    torso_d, torso_n = extract_layer(torso_mask)
    head_d, head_n = extract_layer(head_mask)
    upper_d, upper_n = extract_layer(upper_limbs_mask)
    lower_d, lower_n = extract_layer(lower_limbs_mask)

    rng = np.random.default_rng(8082026)

    stump_head = np.zeros_like(diff)
    paint_stump_splatter(stump_head, 72, 48, 11.5, 5.5, rng, drips=4)

    stump_upper = np.zeros_like(diff)
    paint_stump_splatter(stump_upper, 44, 44, 6.5, 9.5, rng, drips=4)
    paint_stump_splatter(stump_upper, 100, 44, 6.5, 9.5, rng, drips=4)

    stump_lower = np.zeros_like(diff)
    paint_stump_splatter(stump_lower, 46, 102, 8.5, 5.5, rng, drips=3)
    paint_stump_splatter(stump_lower, 98, 102, 8.5, 5.5, rng, drips=3)

    stump_torso = np.zeros_like(diff)
    paint_stump_splatter(stump_torso, 72, 78, 14.0, 10.0, rng, drips=5)

    blood_stumps = np.zeros_like(diff)
    for layer in (stump_head, stump_upper, stump_lower):
        m = layer[:, :, 3] > 0
        blood_stumps[m] = layer[m]

    files = {
        "torso_base.png": torso_d,
        "torso_base_n.png": torso_n,
        "head.png": head_d,
        "head_n.png": head_n,
        "upper_limbs.png": upper_d,
        "upper_limbs_n.png": upper_n,
        "lower_limbs.png": lower_d,
        "lower_limbs_n.png": lower_n,
        "blood_stumps.png": blood_stumps,
        "stump_head.png": stump_head,
        "stump_upper_limbs.png": stump_upper,
        "stump_lower_limbs.png": stump_lower,
        "stump_torso.png": stump_torso,
    }

    for fname, arr in files.items():
        Image.fromarray(arr, mode="RGBA").save(OUT_DIR / fname)

    print(
        f"[slice_anatomical_rig] Wrote {len(files)} aligned 144x144 rig assets to {OUT_DIR} "
        f"(px counts: head={int(head_mask.sum())}, upper={int(upper_limbs_mask.sum())}, "
        f"torso={int(torso_mask.sum())}, lower={int(lower_limbs_mask.sum())})"
    )


if __name__ == "__main__":
    slice_rat_mutant_rig()
