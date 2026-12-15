# SPEC_VERTICAL_SLICE.md — Week 08 / W08-B: Playable 10-Minute Vertical Slice

> **Spec ID:** `SPEC-W08B-VERTICAL-SLICE`  
> **Phase:** Phase 2 — Week 08-B (Lighting, Zero-HUD, Dismemberment, Grimoire & Audio Overhaul)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-009`, `ADR-010`, `ADR-011`, `ADR-013`, `ADR-015`, `ADR-016`, `ADR-017`, `ADR-022`, `ADR-023`, `ADR-027 (v2)`, `ADR-028`, `ADR-029`, `ADR-030`

---

## 1. Objective

Deliver an atmospheric, readable, cohesive playable Vertical Slice (`application/run/main_scene = "res://scenes/vertical_slice/vs_hub_refuge.tscn"`) at `640x360` native crisp pixel art (`2x` `1280x720` playtest window):

1. **Readable Gothic Lighting (Zero Pitch-Black):**
   - `CanvasModulate` lifted to legible dark indigo/slate: `#4c4862` in `vs_hub_refuge.tscn` and `#3d4254` in `vs_sector1_corridor.tscn` (`HSV value >= 0.25`, never pitch-black).
   - **Godot 4 Normal Map Fix:** Every `PointLight2D` sets `height >= 42.0` (never `0`) so `CanvasTexture` normal maps illuminate cleanly.
   - **Personal Player Lantern:** Warm `PointLight2D` attached directly to `PlayerController` (`height = 44.0`, energy `~1.25`, wide ~180–220px radius, `shadow_enabled = true`, `shadow_filter = NONE` for crisp pixel shadows).
   - Soft guiding ambient lights placed near Elena, transition doors, and the Mnemonic Etcher.
2. **Zero-HUD Exploration & On-Demand Status Menu (*Fear & Hunger* style):**
   - `vs_hub_refuge.tscn` and `vs_sector1_corridor.tscn` hide all permanent HUD chrome during exploration (no persistent `MindViceBar`, no Obol counter, no `[L] IT` hint, no permanent objective bar).
   - Only minimal contextual `[E]` prompts appear near interactables, plus subtle vignette/heartbeat feedback when Lucidity drops.
   - Input Map action `toggle_status_menu` (`Tab`, `Esc` when not in dialogue/combat, Gamepad `Start`) toggles `scenes/ui/status_menu.tscn` (`src/ui/status_menu.gd`) with 4 tabs:
     - **STATUS:** Protagonist `48x48` portrait, full `MindViceBar`, HP, Obols, tuned Extraction Band.
     - **MEMORIES:** All 6 Core Memories (intact vs. crimson `???` burned) and Experience Buffers per Resonance Tag.
     - **KINESIS & IMPLANTS:** Unlocked Kinesis multi-spell Grimoire + equipped SNP implants.
     - **SYSTEM:** Live `EN / IT` language toggle, audio volume control, and controls reference.
3. **Frontal Anatomical Combat (`scenes/combat/combat_scene.tscn`):**
   - Implements `ADR-027 v2` (see `docs/specs/SPEC_COMBAT.md`): modular `EnemyAnatomicalRig` with live visual dismemberment, direct sprite aiming, descriptive limb states only (zero numeric enemy HP, zero explicit enemy intents), 4-spell Hematokinesis grimoire, 3 consumables, 2-tier categorized Command Dock, and 0 AP Resonant Overcast sacrificing `data/memories/vs_beloved_memory.tres`.
4. **Visceral Dark Ambient & Horror Audio (`AudioManager`):**
   - `bgm_exploration.ogg`: Pure oppressive dark ambient soundscape (45–58 Hz breathing sub-bass, low-pass distant duct noise, sparse metallic spectral resonances, tense near-silent gaps — zero MIDI music-box/organ melodies).
   - `bgm_combat.ogg`: Minimalist dark industrial tension bed (heavy low percussion, dissonant droning strings, zero cheerful/repetitive melodies), drop-in replaceable with future external OST `.ogg`.
   - Dynamic `sfx_heartbeat.wav` looping layer in `AudioManager` that fades in progressively during `CRACKED` / `FRACTURED` / `COLLAPSE` Mind Vice thresholds.
   - Enhanced visceral combat foley: `sfx_hit_flesh.wav`, `sfx_part_break.wav`, `sfx_overcast_burn.wav`.
5. **Emotional Payoff on Return to Refuge:**
   - Returning to `vs_hub_refuge.tscn` after burning `vs_beloved_memory.tres` renders Elena's speaker name as `[color=#a63232]???[/color]`, erodes her `48x48` portrait via `face_erasure.gdshader` (`erasure_amount = 1.0`), and keeps `cap_dimenticanza` permanently elevated.

---

## 2. Automated Acceptance Criteria (`tests/`)

- `test_combat_ap.gd`, `test_combat_loop.gd`, `test_vertical_slice.gd` verify:
  1. Zero explicit intents and zero numeric enemy limb HP exposed in combat UI (descriptive states only; Fractured distortion below 30% Lucidity).
  2. Break Refund (`+1 AP`, max 1/turn) on limb mutilation OR Resonance weakness.
  3. All 4 Hematokinesis spells (*Blood Lance*, *Coagulate* self-target, *Arterial Rupture*, *Crimson Siphon*).
  4. `EnemyAnatomicalRig`: severing `UPPER_LIMBS` hides the upper-limbs sprite layer and reveals the stump overlay.
  5. `status_menu.tscn` open/close toggle + absence of default visible `MindViceBar` in exploration scenes.
  6. Lighting invariants: `CanvasModulate.color.v >= 0.25` and Player `PointLight2D.height > 0.0`.
  7. End-to-end Refuge → Corridor → Etcher → Combat → Overcast → Victory → Hollow Refuge emotional payoff.
- Full GUT regression suite passes `100%`, `0 SCRIPT ERROR`, `0` orphan nodes, `0` critical warnings.
