# SPEC_COMBAT.md — Week 04: Solo Frontal Anatomical Combat (2 AP, Intents & Overcast)

> **Spec ID:** `SPEC-W04-SOLO-COMBAT`  
> **Phase:** Phase 1 — Week 04 (Core Combat Loop & Graybox Playtest)  
> **Branch:** `feat/week-04`  
> **ADRs Enforced:** `ADR-001`, `ADR-003`, `ADR-009`, `ADR-010`, `ADR-011`, `ADR-013`, `ADR-023`, `ADR-027`

---

## 1. Objective

Deliver a 100% solo, turn-based frontal anatomical combat engine (`EnemyAIController` + `CombatManager`), a real `EnemyData` asset (`data/enemies/test_rat_mutant.tres`), and a standalone playable `640x360` graybox arena (`scenes/combat/combat_scene.tscn`) ready for Director morning playtesting.

---

## 2. Combat State Machine (`src/combat/combat_manager.gd`)

- **Strict Solo Combat (ADR-023):** Single player actor vs. single anatomical enemy. Zero party/companion slots.
- **States (`enum CombatState`):** `IDLE`, `PLAYER_TURN`, `ENEMY_TURN`, `VICTORY`, `DEFEAT`, `FLED`.
- **Victory Condition:** Enemy `TORSO` reaches `0 HP` OR all enemy anatomical parts are destroyed. Grants `enemy_data.obol_reward` to `GameState`.
- **Defeat Condition:** Player HP reaches `0`.
- **Collapse Handling (Lucidity `0%`):** Entering `PLAYER_TURN` at `MindViceManager.ThresholdState.COLLAPSE` triggers a 1-turn Breakdown Episode (cuts turn AP from `2` to `1`), preserving `End Turn` and `Overcast` so combat can never softlock.

---

## 3. Hybrid Action Economy (ADR-027)

- **Fixed `2 AP` at start of every `PLAYER_TURN`.**
- **1 AP Actions:**
  - `LIGHT_ATTACK`: Targeted physical strike on one intact anatomical part.
  - `EXTRACT`: Attempts exo-memory extraction via `ExtractionSystem.can_extract_from()` (enforces Single-Band & Intact Brain Rule).
  - `MINOR_KINESIS`: Casts a `KinesisData` paying cost via the 99% Rule (`ExtractionSystem.calculate_cast_cost()`).
  - `USE_ITEM`: Uses a field stim/sedative (recovers HP and lowers synaptic stress).
  - `GUARD`: Halves incoming physical damage during the next `ENEMY_TURN`.
  - `CHANGE_DISTANCE`: Shifts combat distance (`MELEE <-> MID <-> FAR`).
- **2 AP Actions:**
  - `HEAVY_KINESIS`: High-output Kinesis cast (`1.75x` base damage; incinerates corpse if `can_incinerate_corpse == true`).
  - `CHARGED_SNP_STRIKE`: Heavy physical strike scaling with equipped SNP implants.
- **Overcast (`0 AP`):**
  - Always executable, even when `current_ap == 0`.
  - Requires an unburned `CoreMemoryData`; permanently sets `is_burned = true` and adds `memory.forgetfulness_weight` to `MindViceManager.cap_dimenticanza` (ADR-001).
  - **Resonant** (`memory.resonance_tag == kinesis.resonance_tag`): maximum potency (`2.5x` base damage), zero corruption/stress backlash.
  - **Dissonant** (mismatch): unstable potency (`1.3x` base damage) + Corruption spike (`+12.0`) and Synaptic Stress spike (`+10.0`).
- **Break Refund (`+1 AP`, strictly max 1 per turn):**
  - Tracked by `break_refund_used_this_turn: bool` (reset every `PLAYER_TURN`).
  - Triggers when an attack **destroys/neutralizes a part that was telegraphing an attack** OR **strikes a part's `weak_resonance_tag`**.
  - A second qualifying break in the same turn yields `0` additional AP.

---

## 4. Telegraphed Intents & Lying UI (`src/combat/enemy_ai_controller.gd`)

- `enum PartIntent`: `NONE`, `SLASH`, `PSYCHIC_CHARGE`, `GRAB`, `DEFEND`, `CORRUPT_GAZE`.
- Every intact anatomical part receives one real `PartIntent` at turn start (destroyed parts receive `NONE`).
- **Lying UI (ADR-013):** When `MindViceManager.is_ui_lying() == true` (Lucidity `<= 30%`), `get_displayed_intents(true)` deterministically alters at least one active limb's displayed intent without modifying `_real_intents`. On `ENEMY_TURN`, the enemy executes `_real_intents`.

---

## 5. Intact Brain Rule (ADR-011)

- `CombatManager.is_enemy_brain_intact()` returns `false` if:
  1. Any anatomical part with `is_brain_housing == true` (`HEAD`) is destroyed (`HP <= 0`), OR
  2. The enemy was incinerated by a Kinesis with `can_incinerate_corpse == true`.
- Whenever `is_enemy_brain_intact() == false`, `EXTRACT` is rejected and disabled in UI.

---

## 6. Graybox Playtest Scene (`scenes/combat/combat_scene.tscn`)

- Native `640x360` layout (upscales cleanly to `1280x720` at 2x integer scale).
- Displays `MindViceBar`, Player HP, `AP: X/2`, Distance badge, Break Refund indicator, 4 clickable enemy anatomical panels with HP and telegraphed intents, action deck with AP costs, Overcast Core Memory selection modal, and scrollable combat event log.
- Auto-bootstraps a playable demo loadout (`LIMBIC_PREVERBAL` band, 6 Core Memories, 2 demo Kineses, experience buffers) against `data/enemies/test_rat_mutant.tres` when launched standalone.
