# STYLE_BIBLE.md — Visual Direction & 40-Color Bio-Punk Gothic Master Palette

> **Project:** *Progetto Dimenticanza* (`640x360` native crisp pixel art + 2D dynamic lighting + Normal Maps)  
> **References:** *Blasphemous*, *Fear & Hunger*, *Signalis*, *BioShock* (decaying Rapture cathedral-industrial horror)  
> **ADRs Enforced:** `ADR-015`, `ADR-016`, `ADR-017`, `ADR-029`

---

## 1. The 40-Color Master Palette (Hue-Shifted Ramps)

Every diffuse `.png` in `assets/art/` (excluding smooth light gradient masks in `assets/art/ui/`) MUST quantize strictly to these **40 exact hex colors** via `tools/palette_lock.py`.

### Ramp A — Abyss Obsidian & Indigo Shadows (6)
| Hex | Role |
| :--- | :--- |
| `#0b0a10` | Deepest outline / oblivion void (never pure `#000000` inside forms) |
| `#14121d` | Deep cathedral shadow |
| `#1e1b29` | Ambient gloom stone |
| `#2b2738` | Dark wet slate |
| `#3c374c` | Mid cold slate |
| `#524c63` | Cold stone highlight |

### Ramp B — Cathedral Ash & Weathered Concrete (5)
| Hex | Role |
| :--- | :--- |
| `#242124` | Charred iron / soot |
| `#3a3538` | Aged basalt |
| `#554f52` | Weathered stone midtone |
| `#756e6f` | Stone edge |
| `#99918e` | Moonlit dust highlight |

### Ramp C — Oxidized Brass, Bronze & Gaslamp Amber (7)
| Hex | Role |
| :--- | :--- |
| `#2e1f14` | Dark bronze shadow |
| `#4d351f` | Aged copper |
| `#704f29` | Tarnished brass |
| `#8f723d` | Oxidized cathedral brass |
| `#b5914f` | Warm polished brass |
| `#d4b26a` | Gaslamp amber glow |
| `#f0d899` | Incandescent oil highlight |

### Ramp D — Pale Sickly Flesh & Parchment Ivory (6)
| Hex | Role |
| :--- | :--- |
| `#4a3535` | Bruised flesh shadow |
| `#6e4f4b` | Cadaverous mid-shadow |
| `#966e64` | Worn skin tone |
| `#b89182` | Pale human skin |
| `#d4b5a3` | Key-lit portrait highlight |
| `#e8dfd0` | Dirty ivory (UI text & bone) |

### Ramp E — Arterial Crimson & Visceral Corruption (6)
| Hex | Role |
| :--- | :--- |
| `#2e0d16` | Clotted shadow blood |
| `#52121f` | Deep corruption crimson |
| `#7a1c24` | Arterial blood |
| `#a3262d` | Fresh gore / Mind Vice pressure |
| `#c93838` | Vivid warning scarlet |
| `#e06c64` | Raw exposed tissue highlight |

### Ramp F — Mycopathy Bioluminescent Emerald & Verdigris (5)
| Hex | Role |
| :--- | :--- |
| `#11241f` | Toxic sump dark |
| `#1c3d33` | Verdigris shadow |
| `#2d6a4f` | Mycopathy fungal midtone |
| `#4b9672` | Bioluminescent spore |
| `#74c69d` | Glowing toxic highlight |

### Ramp G — Surgical Steel, Glass & Synaptic Violet (5)
| Hex | Role |
| :--- | :--- |
| `#222933` | Dark surgical steel |
| `#3e4c5c` | Cold glass / tube body |
| `#687e91` | Wet steel specular |
| `#4a3357` | Deep synaptic violet |
| `#7c598c` | Psychic residue highlight |

---

## 2. Pixel Art & 2D Normal Map Standards

1. **Grid & Proportions (`640x360` Native):**
   - Tiles: `16x16` seamless grid (`sector1_tileset.png` = `128x64`, 8×4 tiles).
   - Top-Down Characters/Enemies: `32x32` frame footprint (`bottom-center` grounded anchor).
   - Clinical Props (`MnemonicEtcher`): `48x48`.
   - Dialogue Portraits: `48x48` centered head/shoulders with clear central facial features so `face_erasure.gdshader` creates unmistakable emotional horror.
   - Frontal Anatomical Combat Sprite: `144x144` with visually distinct Head, Upper Limbs, Torso, and Lower Limbs.
2. **Crisp Pixel Discipline:**
   - Strictly binary alpha (`0` or `255`) — zero blurry translucent fringe pixels.
   - Nearest-neighbor filtering (`texture_filter = 1` / project default `0`).
   - Dark `#0b0a10` silhouette outlines ensure legibility against `CanvasModulate` darkness.
3. **2D Lighting & Auto Normal Maps (`*_n.png`):**
   - Every sprite and tileset ships with a Sobel-derived normal map (`*_n.png`) paired via Godot `CanvasTexture`.
   - Normal maps are imported with `compress/normal_map` enabled (non-sRGB linear data) so `PointLight2D` gaslamps and mycopathy spores sculpt depth in real time.
