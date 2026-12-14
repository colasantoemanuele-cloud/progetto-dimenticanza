# SPEC_CORE_ARCH.md — Week 01: Core Environment, Governance & Headless CI

> **Spec ID:** `SPEC-W01-CORE-ARCH`  
> **Phase:** Phase 0 — Week 01 (Foundation & Pipeline)  
> **Status:** Active / Ready for Verification  
> **Reference:** `docs/BIBLE_v1.1.md` (ADR-016, ADR-022, ADR-028, ADR-029)

---

## 1. Objective

Establish a deterministic, reproducible, headless-testable Godot 4 foundation for *Progetto Dimenticanza* on Linux (Parrot OS) with full AI governance, crisp `640x360` pixel-art configuration, Dialogue Manager & GUT plugins, and zero gameplay code.

---

## 2. Linux Environment & Godot Binary Specification

| Component | Verified Value / Requirement |
| :--- | :--- |
| **Operating System** | Linux x86_64 (Parrot OS) |
| **Godot Engine Binary** | `~/.local/bin/godot` (`/home/nemo/.local/bin/godot`) |
| **Godot Version** | `4.8.stable.official.6b1d9928d` (Standard GDScript build, non-Mono/.NET) |
| **PATH Status** | `~/.local/bin` is exported in `$PATH` (`which godot` → `/home/nemo/.local/bin/godot`) |
| **Toolchain** | `git 2.47.3`, `python3 3.13.5`, `curl 8.23.0`, `unzip 6.00` |
| **Project Root (`res://`)** | `/home/nemo/VIDEOGIOCO_DIMENTICANZA/` |
| **User Sandbox (`user://`)** | `~/.local/share/godot/app_userdata/Progetto Dimenticanza/` |

---

## 3. `project.godot` Viewport & Rendering Specification

| ProjectSettings Key | Required Value | Rationale |
| :--- | :--- | :--- |
| `application/config/name` | `"Progetto Dimenticanza"` | Official working title (Bible v1.1). |
| `internationalization/locale/fallback` | `"en"` | English-first international architecture (ADR-022). |
| `display/window/size/viewport_width` | `640` | Native 16:9 pixel-art canvas width (ADR-029). |
| `display/window/size/viewport_height` | `360` | Native 16:9 pixel-art canvas height (ADR-029). |
| `display/window/size/window_width_override` | `1280` | Exact 2x desktop test window width. |
| `display/window/size/window_height_override` | `720` | Exact 2x desktop test window height (matches Steam Deck 1280x800 aspect cleanly). |
| `display/window/stretch/mode` | `"viewport"` | Renders at true `640x360` resolution before scaling to avoid mixels. |
| `display/window/stretch/aspect` | `"keep"` | Preserves strict 16:9 geometry with clean letterboxing if needed. |
| `display/window/stretch/scale_mode` | `"integer"` | Guarantees crisp integer pixel scaling (1x, 2x, 3x) with zero sub-pixel shimmer. |
| `rendering/textures/canvas_textures/default_texture_filter` | `0` (`Nearest`) | Disables linear blur on pixel-art sprites and tilemaps. |
| `rendering/2d/snap/snap_2d_transforms_to_pixel` | `true` | Eliminates sub-pixel sprite jitter during top-down movement. |
| `rendering/2d/snap/snap_2d_vertices_to_pixel` | `true` | Snaps 2D mesh/polygon vertices to native pixel grid. |
| `rendering/renderer/rendering_method` | `"gl_compatibility"` | Optimal renderer for 2D pixel art, custom GLSL shaders, low-end Linux/Windows GPUs, and Steam Deck battery/driver stability without Forward+ 3D Vulkan overhead. |
| `rendering/renderer/rendering_method.mobile` | `"gl_compatibility"` | Consistent backend across desktop and handheld targets. |

### Why `gl_compatibility` over `forward_plus`
- *Progetto Dimenticanza* is a 2D pixel-art game (`640x360`) utilizing 2D dynamic lighting (`PointLight2D`, `CanvasModulate`) and 2D screen/canvas GLSL shaders (face erasure, glitch distortion, CRT/organic aberrations).
- `gl_compatibility` provides fast shader compilation, minimal VRAM footprint, broad OpenGL 3.3 / GLES3 hardware support, and reliable headless execution on Linux CI environments while preserving full 2D lighting and custom shader capabilities.

---

## 4. Installed Plugins & Configuration

| Plugin | Version | Location | Enabled in `project.godot` |
| :--- | :--- | :--- | :--- |
| **Dialogue Manager** (Nathan Hoad) | `4.2.0` | `res://addons/dialogue_manager/` | `res://addons/dialogue_manager/plugin.cfg` + Autoload `DialogueManager` |
| **GUT (Godot Unit Test)** | `9.6.1` | `res://addons/gut/` | `res://addons/gut/plugin.cfg` |

- **GUT Configuration (`.gutconfig.json`):**
  - Test directories: `["res://tests/unit", "res://tests/integration"]` (`include_subdirs: true`).
  - Prefix/suffix: `test_` / `.gd`.
  - CLI automation: `should_exit: true`, `should_exit_on_success: true`.
  - Strict error gating: `failure_error_types: ["engine", "gut", "push_error"]`.

---

## 5. Headless CI Pipeline Specification

Every change MUST pass the two-step headless verification pipeline:

1. **Headless Project Import (when assets/plugins/classes change):**
   ```bash
   ~/.local/bin/godot --headless --import --quit
   ```
2. **Headless GUT Execution:**
   ```bash
   ~/.local/bin/godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
   ```

### Ignored Non-Engine Directories
- `docs/.gdignore` and `tools/.gdignore` prevent Godot's resource importer from scanning Markdown specs, Bible docs, PDFs, or Python helper scripts.

---

## 6. Acceptance Criteria & Week 01 Blocking KPIs

1. **Viewport Configuration (`PASS` required):** `test_sanity.gd` programmatically asserts `640x360`, stretch `viewport`, aspect `keep`, scale `integer`, texture filter `0` (`Nearest`), and pixel snapping (`transforms` & `vertices`).
2. **Headless QA (`PASS` required):** GUT executes via CLI returning exit code `0`, `100%` passing assertions, `0` `SCRIPT ERROR` lines, and `0` critical warnings.
3. **AI Governance (`PASS` required):** `.antigravity/rules.md`, `AGENTS.md` (with all 32 ADRs `ADR-001`–`ADR-032`), and `ARCHITECTURE.md` (6 Autoloads, 7 Resource schemas, dual-layer `user://` save layout) are complete and consistent with `docs/BIBLE_v1.1.md`.
4. **Legal Asset Tracking (`PASS` required):** `LEGAL_AI_ASSET_LOG.csv` exists in root with exact required CSV header schema.
5. **Zero Gameplay Code:** No gameplay scripts or scenes are created prior to Creative Director `Go/No-Go` for Week 02.
