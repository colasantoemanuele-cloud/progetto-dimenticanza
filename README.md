# Progetto Dimenticanza

> **Bio-Punk Gothic Survival Horror RPG** built with **Godot 4.8** (GDScript, `gl_compatibility`).

**Vertical Slice Milestone (`v0.1.0-vertical-slice` — Weeks 01–08):**
- **Display Architecture:** Crisp native `1280x720` HD UI (`canvas_items`, `keep` aspect) paired with `2.0x` pixel-perfect (`Nearest`) top-down exploration and `2x` frontal anatomical combat sprites.
- **The Mind Vice (`ADR-001`, `ADR-013`):** Single 3-force sanity bar squeezing central Lucidity between Corruption/Somatic Dissociation (left) and permanent, irreversible Oblivion (right).
- **Solo Frontal Anatomical Combat (`ADR-010`, `ADR-023`, `ADR-027`):** 2 fixed AP/turn, 6 independently dismemberable limb slots, dynamic Hit/Miss & Prone decapitation synergy, `ENEMY_INCAPACITATED` & `MORTALLY_WOUNDED` extraction windows, 0 AP Overcast, and per-action VFX animations.
- **5-Tab Character Menu & Read-Only Anatomical Inspector (`ADR-033`, `ADR-034`):** 5 body layers (`SKIN` with `FACE` 10-slot / `HANDS` / `FEET` zoom, `MUSCLES`, `ORGANS` with 6 zoomable viscera, `BONES`, `NERVOUS [SNP / SNC]` with 6 zoomable cerebral lobes), `INVENTORY`, `MEMORIES` (Internal Core vs. Exo-Memories & False Self assimilation), `KINESIS` Grimoire, and `SYSTEM` (`EN`/`IT` localization + audio controls).
- **3-Layer Dark Ambient Soundscape:** Continuous seamless FluidSynth dark ambient music + Corruption/Lucidity-reactive tension layer + randomized non-repeating horror cue pool.
- **Environmental Horror & Dual-Layer Saves (`ADR-028`):** 3-tier data-driven `WorldInteractable` system (Good Minor/Multi-Step Major, Neutral, Bad Immediate/Delayed) and diegetic Mnemonic Etcher saves strictly sandboxed inside `user://`.

---

## Requirements

- **Godot Engine 4.8+** (Standard GDScript build, `gl_compatibility` renderer)
- *(Optional, for offline asset/audio pipeline scripts in `tools/`)* Python 3.11+, Pillow, NumPy, `mido`, `fluidsynth`, `ffmpeg`

---

## Quick Start (Playtest)

```bash
godot --resolution 1280x720
```

*(Or using a local binary path, e.g. `~/.local/bin/godot --resolution 1280x720`.)*

### Controls
- **Move:** `WASD` / Arrow Keys / Left Stick
- **Interact / Confirm:** `E` / `Space` / `Enter` / Gamepad `A`
- **Character & Anatomy Menu:** `Tab` / `I` / `C` / `Esc` / Gamepad `Start`
- **Switch Menu Tabs:** `Q` / `E` / Gamepad `LB` / `RB`
- **Combat Aim:** Mouse hover & click, or Arrow Keys + `E` / `Enter` (`Right-Click` / `Esc` / `B` to cancel)

---

## Running the Headless Test Suite (GUT)

1. Headless asset import:
   ```bash
   godot --headless --import --quit
   ```
2. Run the full GUT unit & integration test suite:
   ```bash
   godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
   ```

---

## Documentation & Governance

- Design Bible & ADRs (`ADR-001` → `ADR-034`): [`AGENTS.md`](AGENTS.md) & [`docs/BIBLE_v1.1.md`](docs/BIBLE_v1.1.md)
- Technical Specifications: [`docs/specs/`](docs/specs/)
- AI & Procedural Asset Provenance Log: [`LEGAL_AI_ASSET_LOG.csv`](LEGAL_AI_ASSET_LOG.csv)
