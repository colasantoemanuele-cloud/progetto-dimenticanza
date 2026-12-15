#!/usr/bin/env python3
"""
High-craft pixel-art quantization, matte cleanup, outline sealing,
Sobel normal-map generation (*_n.png), and palette verification for Progetto Dimenticanza.
Uses the exact 40-color Bio-Punk Gothic Master Palette defined in STYLE_BIBLE.md.
"""

import argparse
import os
import sys
from collections import deque
from pathlib import Path
from typing import List, Tuple

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

MASTER_PALETTE_HEX: List[str] = [
    # Ramp A - Abyss Obsidian & Indigo Shadows (6)
    "#0b0a10", "#14121d", "#1e1b29", "#2b2738", "#3c374c", "#524c63",
    # Ramp B - Cathedral Ash & Weathered Concrete (5)
    "#242124", "#3a3538", "#554f52", "#756e6f", "#99918e",
    # Ramp C - Oxidized Brass, Bronze & Gaslamp Amber (7)
    "#2e1f14", "#4d351f", "#704f29", "#8f723d", "#b5914f", "#d4b26a", "#f0d899",
    # Ramp D - Pale Sickly Flesh & Parchment Ivory (6)
    "#4a3535", "#6e4f4b", "#966e64", "#b89182", "#d4b5a3", "#e8dfd0",
    # Ramp E - Arterial Crimson & Visceral Corruption (6)
    "#2e0d16", "#52121f", "#7a1c24", "#a3262d", "#c93838", "#e06c64",
    # Ramp F - Mycopathy Bioluminescent Emerald & Verdigris (5)
    "#11241f", "#1c3d33", "#2d6a4f", "#4b9672", "#74c69d",
    # Ramp G - Surgical Steel, Glass & Synaptic Violet (5)
    "#222933", "#3e4c5c", "#687e91", "#4a3357", "#7c598c",
]


def hex_to_rgb(h: str) -> Tuple[int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


PALETTE_RGB = np.array([hex_to_rgb(c) for c in MASTER_PALETTE_HEX], dtype=np.float32)
PALETTE_SET = {hex_to_rgb(c) for c in MASTER_PALETTE_HEX}
OUTLINE_RGB = np.array(hex_to_rgb("#0b0a10"), dtype=np.uint8)

BAYER_4X4 = (
    np.array(
        [
            [0, 8, 2, 10],
            [12, 4, 14, 6],
            [3, 11, 1, 9],
            [15, 7, 13, 5],
        ],
        dtype=np.float32,
    )
    / 16.0
    - 0.5
)


def remove_background_matte(img: Image.Image, tolerance: float = 55.0) -> Image.Image:
    """Removes solid chroma/border matte (e.g. #FF00FF magenta or uniform studio bg) via floodfill + edge bleed."""
    rgba = img.convert("RGBA")
    arr = np.array(rgba, dtype=np.uint8)
    h, w, _ = arr.shape

    # If image already has substantial transparency (>15%), keep existing alpha and clean fringes
    existing_transparent = np.mean(arr[:, :, 3] < 128)
    if existing_transparent > 0.15:
        mask = arr[:, :, 3] < 128
    else:
        # Sample corner pixels to estimate background color(s)
        corners = np.array(
            [
                arr[0, 0, :3],
                arr[0, w - 1, :3],
                arr[h - 1, 0, :3],
                arr[h - 1, w - 1, :3],
            ],
            dtype=np.float32,
        )
        bg_ref = np.median(corners, axis=0)
        magenta_ref = np.array([255.0, 0.0, 255.0], dtype=np.float32)

        rgb_f = arr[:, :, :3].astype(np.float32)
        dist_corner = np.linalg.norm(rgb_f - bg_ref, axis=2)
        dist_magenta = np.linalg.norm(rgb_f - magenta_ref, axis=2)

        # Also detect pure-ish magenta chroma spillover (high R, low G, high B)
        is_magenta_like = (rgb_f[:, :, 0] > 175) & (rgb_f[:, :, 1] < 95) & (rgb_f[:, :, 2] > 165)
        candidate_bg = (dist_corner <= tolerance) | (dist_magenta <= 95.0) | is_magenta_like

        # Floodfill from all 4 image edges so interior highlights are preserved
        visited = np.zeros((h, w), dtype=bool)
        q: deque = deque()
        for x in range(w):
            if candidate_bg[0, x]:
                visited[0, x] = True
                q.append((0, x))
            if candidate_bg[h - 1, x]:
                visited[h - 1, x] = True
                q.append((h - 1, x))
        for y in range(h):
            if candidate_bg[y, 0]:
                visited[y, 0] = True
                q.append((y, 0))
            if candidate_bg[y, w - 1]:
                visited[y, w - 1] = True
                q.append((y, w - 1))

        while q:
            cy, cx = q.popleft()
            for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and candidate_bg[ny, nx]:
                    visited[ny, nx] = True
                    q.append((ny, nx))

        # Also remove isolated enclosed magenta holes (e.g., between legs/claws)
        enclosed_magenta = (dist_magenta <= 80.0) | (
            (rgb_f[:, :, 0] > 190) & (rgb_f[:, :, 1] < 70) & (rgb_f[:, :, 2] > 180)
        )
        mask = visited | enclosed_magenta

    # Despill magenta fringe on opaque border pixels before downscale
    opaque = ~mask
    rgb = arr[:, :, :3].astype(np.float32)
    # Any pixel bordering transparency with strong purple/magenta cast gets neutral-darkened
    padded_mask = np.pad(mask, 1, mode="constant", constant_values=True)
    near_bg = (
        padded_mask[:-2, 1:-1]
        | padded_mask[2:, 1:-1]
        | padded_mask[1:-1, :-2]
        | padded_mask[1:-1, 2:]
    )
    fringe_magenta = opaque & near_bg & (rgb[:, :, 0] > 120) & (rgb[:, :, 2] > 120) & (rgb[:, :, 1] < 90)
    rgb[fringe_magenta] = np.array([20.0, 18.0, 29.0], dtype=np.float32)

    out = arr.copy()
    out[:, :, :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    out[mask, 3] = 0
    out[opaque, 3] = 255

    # Edge color bleed into transparent neighbors to avoid magenta interpolation during Lanczos resize
    for _ in range(3):
        zero_a = out[:, :, 3] == 0
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            shifted = np.roll(out, shift=(dy, dx), axis=(0, 1))
            fill = zero_a & (shifted[:, :, 3] > 0)
            out[fill, :3] = shifted[fill, :3]
            zero_a = zero_a & (~fill)

    return Image.fromarray(out, mode="RGBA")


def crop_and_place(
    img: Image.Image,
    target_w: int,
    target_h: int,
    anchor: str = "bottom-center",
    padding: int = 1,
) -> Image.Image:
    """Crops non-transparent content, preserves aspect ratio, and downscales cleanly."""
    rgba = img.convert("RGBA")
    if anchor == "fill":
        resized = rgba.resize((target_w, target_h), Image.Resampling.LANCZOS)
        return resized

    alpha = np.array(rgba)[:, :, 3]
    ys, xs = np.where(alpha > 127)
    if len(xs) == 0 or len(ys) == 0:
        return rgba.resize((target_w, target_h), Image.Resampling.LANCZOS)

    cropped = rgba.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    cw, ch = cropped.size
    avail_w = max(1, target_w - padding * 2)
    avail_h = max(1, target_h - padding * 2)
    scale = min(avail_w / cw, avail_h / ch)
    new_w = max(1, int(round(cw * scale)))
    new_h = max(1, int(round(ch * scale)))

    # Slight contrast + sharpness boost before downscale for crisp pixel-art read
    rgb_part = cropped.convert("RGB")
    rgb_part = ImageEnhance.Contrast(rgb_part).enhance(1.12)
    rgb_part = rgb_part.filter(ImageFilter.UnsharpMask(radius=1.2, percent=115, threshold=2))
    a_part = cropped.getchannel("A")
    boosted = Image.merge("RGBA", (*rgb_part.split(), a_part))

    resized = boosted.resize((new_w, new_h), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (target_w, target_h), (11, 10, 16, 0))
    ox = (target_w - new_w) // 2
    if anchor == "bottom-center":
        oy = target_h - new_h - padding
    else:
        oy = (target_h - new_h) // 2
    canvas.paste(resized, (ox, oy), resized)
    return canvas


def quantize_to_master_palette(
    img: Image.Image,
    dither_strength: float = 14.0,
    opaque_only: bool = False,
    add_outline: bool = False,
) -> Image.Image:
    """Quantizes AFTER downscale onto the exact 40-color Master Palette with strict binary alpha."""
    arr = np.array(img.convert("RGBA"), dtype=np.float32)
    h, w, _ = arr.shape

    if opaque_only:
        alpha_bin = np.full((h, w), 255, dtype=np.uint8)
    else:
        alpha_bin = np.where(arr[:, :, 3] >= 120.0, 255, 0).astype(np.uint8)

    # Ordered Bayer 4x4 dithering tiled to image dimensions
    bayer = np.tile(BAYER_4X4, (h // 4 + 1, w // 4 + 1))[:h, :w]
    rgb = np.clip(arr[:, :, :3] + bayer[:, :, None] * dither_strength, 0.0, 255.0)

    # Weighted perceptual Euclidean distance in RGB space
    weights = np.array([0.299, 0.587, 0.114], dtype=np.float32)
    diff = rgb[:, :, None, :] - PALETTE_RGB[None, None, :, :]
    dist_sq = np.sum((diff * diff) * weights[None, None, None, :], axis=3)
    nearest_idx = np.argmin(dist_sq, axis=2)
    quant_rgb = PALETTE_RGB[nearest_idx].astype(np.uint8)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[:, :, :3] = quant_rgb
    out[:, :, 3] = alpha_bin
    out[alpha_bin == 0, :3] = 0

    if add_outline and not opaque_only:
        opaque = alpha_bin == 255
        padded = np.pad(opaque, 1, mode="constant", constant_values=False)
        neighbors_opaque = (
            padded[:-2, 1:-1]
            | padded[2:, 1:-1]
            | padded[1:-1, :-2]
            | padded[1:-1, 2:]
        )
        outline_mask = (~opaque) & neighbors_opaque
        out[outline_mask, :3] = OUTLINE_RGB
        out[outline_mask, 3] = 255

    return Image.fromarray(out, mode="RGBA")


def generate_normal_map(diffuse_img: Image.Image, strength: float = 2.6) -> Image.Image:
    """Generates a 2D normal map (*_n.png) via Sobel gradients of luminance + silhouette bevel."""
    arr = np.array(diffuse_img.convert("RGBA"), dtype=np.float32)
    h, w, _ = arr.shape
    alpha = (arr[:, :, 3] > 127.0).astype(np.float32)
    lum = (0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]) / 255.0

    # Combine luminance height with subtle silhouette rounding for 3D light sculpting
    height = lum * 0.72 + alpha * 0.28
    pad = np.pad(height, 1, mode="edge")

    gx = (
        (pad[:-2, 2:] + 2.0 * pad[1:-1, 2:] + pad[2:, 2:])
        - (pad[:-2, :-2] + 2.0 * pad[1:-1, :-2] + pad[2:, :-2])
    ) * strength
    gy = (
        (pad[2:, :-2] + 2.0 * pad[2:, 1:-1] + pad[2:, 2:])
        - (pad[:-2, :-2] + 2.0 * pad[:-2, 1:-1] + pad[:-2, 2:])
    ) * strength

    nx = -gx
    ny = -gy
    nz = np.ones((h, w), dtype=np.float32)
    norm = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
    nx /= norm
    ny /= norm
    nz /= norm

    r = np.clip((nx * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    g = np.clip((ny * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    b = np.clip((nz * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[:, :, 0] = r
    out[:, :, 1] = g
    out[:, :, 2] = b
    out[:, :, 3] = 255

    # Transparent background gets flat neutral normal (128, 128, 255)
    bg = alpha < 0.5
    out[bg] = np.array([128, 128, 255, 255], dtype=np.uint8)
    return Image.fromarray(out, mode="RGBA")


def build_walk_sheet_from_base(base_sprite: Image.Image) -> Image.Image:
    """
    Builds a crisp, zero-drift 4-direction x 3-frame (96x128, 32x32 per frame) top-down sprite sheet
    from a clean 32x32 master sprite (rows: Down, Left, Right, Up; cols: idle, step-L, step-R).
    """
    fw, fh = 32, 32
    sheet = Image.new("RGBA", (fw * 3, fh * 4), (0, 0, 0, 0))
    base_arr = np.array(base_sprite.convert("RGBA"), dtype=np.uint8)

    # Row 0: Down (base)
    down = base_sprite
    # Row 1: Left (slight profile lean + subtle left shadow shift)
    left = base_sprite.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    # Row 2: Right
    right = base_sprite
    # Row 3: Up (darken front facial area slightly to read as hooded back/cloak)
    up_arr = base_arr.copy()
    opaque_upper = (up_arr[:15, :, 3] == 255)
    # Shift upper torso/head pixels slightly darker for hooded back silhouette
    for y in range(15):
        for x in range(fw):
            if opaque_upper[y, x]:
                r, g, b = up_arr[y, x, :3]
                if r > 90 and g > 65:  # skin/face tone -> cloak shadow
                    up_arr[y, x, :3] = np.array([30, 27, 41], dtype=np.uint8)
    up = quantize_to_master_palette(Image.fromarray(up_arr, mode="RGBA"), dither_strength=0.0, add_outline=False)

    rows = [down, left, right, up]
    for r_idx, row_img in enumerate(rows):
        # Col 0: idle
        sheet.paste(row_img, (0, r_idx * fh))
        # Col 1: step left (1px vertical bob up + lower 7px shifted -1px X)
        arr1 = np.array(row_img, dtype=np.uint8)
        f1 = np.zeros_like(arr1)
        f1[:-1, :] = arr1[1:, :]  # 1px bob up
        f1[24:, :-1] = arr1[24:, 1:]
        sheet.paste(Image.fromarray(f1, mode="RGBA"), (fw, r_idx * fh))
        # Col 2: step right (1px vertical bob up + lower 7px shifted +1px X)
        f2 = np.zeros_like(arr1)
        f2[:-1, :] = arr1[1:, :]
        f2[24:, 1:] = arr1[24:, :-1]
        sheet.paste(Image.fromarray(f2, mode="RGBA"), (fw * 2, r_idx * fh))

    return sheet


def verify_png(path: Path, grid_mult: int = 16) -> Tuple[bool, str]:
    """Verifies palette adherence, binary alpha, and grid dimensions."""
    img = Image.open(path).convert("RGBA")
    arr = np.array(img, dtype=np.uint8)
    h, w, _ = arr.shape
    if w % grid_mult != 0 or h % grid_mult != 0:
        return False, f"Size {w}x{h} not multiple of {grid_mult}px"

    alpha = arr[:, :, 3]
    invalid_alpha = np.any((alpha != 0) & (alpha != 255))
    if invalid_alpha:
        return False, "Non-binary alpha pixels detected"

    opaque_pixels = arr[alpha == 255][:, :3]
    if len(opaque_pixels) == 0:
        return False, "Image is completely transparent"

    unique_colors = {tuple(int(v) for v in px) for px in np.unique(opaque_pixels, axis=0)}
    outside = unique_colors - PALETTE_SET
    if outside:
        return False, f"{len(outside)} colors outside 40-color Master Palette"

    return True, f"OK ({w}x{h}, {len(unique_colors)}/40 palette colors, binary alpha)"


def process_single(
    input_path: Path,
    output_path: Path,
    width: int,
    height: int,
    anchor: str,
    remove_bg: bool,
    dither: float,
    outline: bool,
    make_walk_sheet: bool,
    normal_strength: float,
) -> None:
    raw = Image.open(input_path).convert("RGBA")
    if remove_bg:
        cleaned = remove_background_matte(raw)
    else:
        cleaned = raw

    placed = crop_and_place(cleaned, width, height, anchor=anchor, padding=1 if not (anchor == "fill") else 0)
    quantized = quantize_to_master_palette(
        placed,
        dither_strength=dither,
        opaque_only=(not remove_bg),
        add_outline=outline,
    )

    if make_walk_sheet:
        quantized = build_walk_sheet_from_base(quantized)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    quantized.save(output_path)

    normal_path = output_path.with_name(output_path.stem + "_n.png")
    normal_img = generate_normal_map(quantized, strength=normal_strength)
    normal_img.save(normal_path)

    ok, msg = verify_png(output_path)
    print(f"[palette_lock] {output_path}: {msg} | normal -> {normal_path.name}")
    if not ok:
        sys.exit(1)


def main() -> None:
    parser = argparse.ArgumentParser(description="Progetto Dimenticanza Pixel-Art Palette Lock & Normal Map Generator")
    parser.add_argument("--input", type=Path, help="Raw input PNG path")
    parser.add_argument("--output", type=Path, help="Output quantized PNG path")
    parser.add_argument("--width", type=int, default=32)
    parser.add_argument("--height", type=int, default=32)
    parser.add_argument("--anchor", choices=["bottom-center", "center", "fill"], default="bottom-center")
    parser.add_argument("--remove-bg", action="store_true")
    parser.add_argument("--dither", type=float, default=14.0)
    parser.add_argument("--outline", action="store_true")
    parser.add_argument("--walk-sheet", action="store_true")
    parser.add_argument("--normal-strength", type=float, default=2.6)
    parser.add_argument("--verify", type=Path, help="Verify all diffuse PNGs inside a directory")
    args = parser.parse_args()

    if args.verify:
        all_ok = True
        for root, _, files in os.walk(args.verify):
            for fname in sorted(files):
                if not fname.endswith(".png"):
                    continue
                if fname.endswith("_n.png") or "light_radial" in fname:
                    continue
                p = Path(root) / fname
                ok, msg = verify_png(p)
                print(f"[verify] {p}: {msg}")
                if not ok:
                    all_ok = False
        sys.exit(0 if all_ok else 1)

    if not args.input or not args.output:
        parser.error("--input and --output are required unless --verify is used.")

    process_single(
        input_path=args.input,
        output_path=args.output,
        width=args.width,
        height=args.height,
        anchor=args.anchor,
        remove_bg=args.remove_bg,
        dither=args.dither,
        outline=args.outline,
        make_walk_sheet=args.walk_sheet,
        normal_strength=args.normal_strength,
    )


if __name__ == "__main__":
    main()
