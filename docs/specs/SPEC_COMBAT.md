# SPEC_COMBAT.md — Solo Frontal Anatomical Combat (ADR-027 v2 — W08-B Overhaul)

> **Spec ID:** `SPEC-W08B-SOLO-COMBAT-V2`  
> **Phase:** Phase 2 — Week 08-B (UX, Dismemberment, Multi-Spell Grimoire & Survival Horror Readability)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-003`, `ADR-009`, `ADR-010`, `ADR-011`, `ADR-013`, `ADR-023`, `ADR-027 (v2)`

---

## 1. Objective

Deliver a 100% solo, turn-based frontal anatomical survival horror combat engine (`EnemyAIController` + `CombatManager`), a multi-spell Kinesis grimoire (`KinesisSpellData`), a modular dismemberable enemy rig (`EnemyAnatomicalRig`), and an intuitive, high-contrast `640x360` combat arena (`scenes/combat/combat_scene.tscn`) with direct sprite aiming and a 2-tier categorized Command Dock.

---

## 2. Combat State Machine (`src/combat/combat_manager.gd`)

- **Strict Solo Combat (ADR-023):** Single player actor vs. single anatomical enemy. Zero party/companion slots.
- **States (`enum CombatState`):** `IDLE`, `PLAYER_TURN`, `ENEMY_TURN`, `VICTORY`, `DEFEAT`, `FLED`.
- **Victory Condition:** Enemy `TORSO` reaches `0 HP` OR all enemy anatomical parts are destroyed. Grants `enemy_data.obol_reward` to `GameState`.
- **Defeat Condition:** Player HP reaches `0`.
- **Flee Condition:** `TACTICS -> Flee [1 AP]` transitions cleanly to `CombatState.FLED` (non-boss encounters).
- **Collapse Handling (Lucidity `0%`):** Entering `PLAYER_TURN` at `MindViceManager.ThresholdState.COLLAPSE` triggers a 1-turn Breakdown Episode (cuts turn AP from `2` to `1`), preserving `End Turn` and `Overcast` so combat can never softlock.

---

## 3. Hybrid Action Economy & Multi-Spell Grimoire (`ADR-027 v2`)

- **Fixed `2 AP` at start of every `PLAYER_TURN`.**
- **Physical Actions (`PHYSICAL` category):**
  - `Slash` (`1 AP`): Balanced strike against an intact anatomical part.
  - `Severing Cut` (`1 AP`): Focused dismemberment strike (`1.35x` sever multiplier against non-torso limbs).
  - `Charged SNP Blow` (`2 AP`): Heavy strike scaling with equipped SNP implants.
- **Kinesis Grimoire (`KINESIS` category — `src/data/kinesis_spell_data.gd`):**
  - Each `KinesisData` holds `@export var spells: Array[KinesisSpellData] = []` (3–4 distinct spells per Kinesis).
  - `KinesisSpellData` fields: `spell_id`, `name_key`, `description_key`, `ap_cost`, `buffer_cost`, `corruption_cost`, `base_damage`, `sever_multiplier`, `applies_bleed`, `heals_self`, `self_armor_bonus`, `can_incinerate_corpse`, `valid_distances`, `requires_target`.
  - Every spell paying memory cost enforces **ADR-003 (99% Rule)** via `ExtractionSystem.calculate_cast_cost()`.
  - **Vertical Slice Hematokinesis (`[AFFECTION]`) Spells:**
    1. *Blood Lance* (`1 AP`, Buffer `6`): Piercing damage + applies Bleed on targeted limb.
    2. *Coagulate* (`1 AP`, Buffer `6`, `requires_target = false`): Self-target — restores moderate HP (`+22`) and grants temporary armor (`+4`) until next turn.
    3. *Arterial Rupture* (`2 AP`, Buffer `10`): High severing multiplier (`1.6x`) designed to mutilate/sever limbs.
    4. *Crimson Siphon* (`1 AP`, Buffer `4`, Corruption `+8.0`): Damages target limb and drains life (`+14 HP`) at the cost of Corruption.
- **Extraction (`EXTRACT` category — `1 AP`):**
  - Enters direct sprite aiming and verifies Single-Band compatibility and Intact Brain Rule (ADR-011).
- **Consumables (`ITEMS` category — `1 AP`):**
  - `Bandage`: Restores `+28 HP`.
  - `Sedative`: Restores `+12 HP` and lowers Synaptic Stress (`-22.0`).
  - `Neuro-Suppressor`: Purges Corruption (`-18.0`) and eases Synaptic Stress (`-10.0`), never touching irreversible Oblivion (`cap_dimenticanza`).
- **Tactics (`TACTICS` category — `1 AP`):**
  - `Guard [1 AP]`: Halves incoming physical damage until next player turn.
  - `Close / Widen Distance [1 AP]`: Shifts combat distance (`MELEE <-> MID <-> FAR`).
  - `Flee [1 AP]`: Attempts retreat from non-boss encounter.
- **Overcast (`OVERCAST` — `0 AP`):**
  - Always executable, even when `current_ap == 0`.
  - Permanently burns an unburned `CoreMemoryData` and adds `memory.forgetfulness_weight` to `MindViceManager.cap_dimenticanza` (ADR-001).
  - **Resonant** (`memory.resonance_tag == kinesis.resonance_tag`): maximum potency (`2.5x`), zero corruption/stress backlash.
  - **Dissonant**: unstable potency (`1.3x`) + Corruption (`+12.0`) and Synaptic Stress (`+10.0`).
- **Break Refund (`+1 AP`, strictly max 1 per turn — `ADR-027 v2`):**
  - Tracked by `break_refund_used_this_turn: bool` (reset every `PLAYER_TURN`).
  - Triggers when an attack **mutilates/severs any anatomical part (`part.is_destroyed` transitions from `false` to `true`)** OR **strikes a part's `weak_resonance_tag`**.
  - A second qualifying break in the same turn yields `0` additional AP.

---

## 4. Zero Explicit Intents, Descriptive Limb Conditions & Lying UI (`ADR-013`, `ADR-027 v2`)

- **No Explicit Telegraphed Intents in UI:** `EnemyAIController` plans internal per-limb actions (`_real_intents`) each turn, but the combat UI NEVER displays `Intent: SLASH` or any explicit enemy action forecast.
- **No Numerical Enemy Limb HP in UI:** The combat UI NEVER exposes numeric HP values (`18/18`, `45/45`) for enemy parts. Instead, it displays observable descriptive anatomical states (localized EN/IT via `strings.csv`):
  - `> 75%` HP: `Intact` (`Intatto`)
  - `35%..75%` HP: `Bruised / Bleeding` (`Contuso / Sanguinante`)
  - `1%..34%` HP: `Mangled / Hanging` (`Dilaniato / Appeso`)
  - `0%` HP (`is_destroyed`): `Severed` (`Reciso`)
- **Lying UI at `FRACTURED` / `COLLAPSE` (Lucidity `<= 30%`, ADR-013):**
  - When `MindViceManager.is_ui_lying() == true`, `CombatManager.get_observed_part_description(slot)` and `CombatManager.get_observed_part_name(slot)` deterministically hallucinate distorted anatomical condition strings and unstable limb names without ever altering real HP or AI state.

---

## 5. Modular Anatomical Dismemberment (`EnemyAnatomicalRig`)

- Script: `src/combat/enemy_anatomical_rig.gd`, Scene: `scenes/combat/enemy_anatomical_rig.tscn`.
- Asset Pipeline: `tools/slice_anatomical_rig.py` slices `assets/art/sprites/rat_mutant_combat.png` (+ `_n.png`) into aligned modular layers in `assets/art/sprites/rigs/rat_mutant/`:
  - `torso_base.png` (+ `_n.png`)
  - `head.png` (+ `_n.png`)
  - `upper_limbs.png` (+ `_n.png`)
  - `lower_limbs.png` (+ `_n.png`)
  - `blood_stumps.png` (plus per-slot stump masks or region overlays activated when each limb is severed)
- Exposes clickable/selectable hitboxes directly over `HEAD`, `UPPER_LIMBS`, `TORSO`, `LOWER_LIMBS`.
- Damage feedback: localized flash on the damaged limb layer, micro screen-shake, 50ms hitstop, and pixel blood burst particles.
- Dismemberment feedback (`part_destroyed`): immediately hides the severed limb layer, reveals its bloody stump overlay, and triggers `sfx_part_break.wav`.

---

## 6. Categorized 640x360 Combat Arena (`scenes/combat/combat_scene.tscn`)

- **Top Bar (compact):** Player HP, 2 AP gem/pip indicators (+ `Break +1` badge only when ready), Distance badge (`MELEE / MID / FAR`), compact Mind Vice state indicator.
- **Center Stage (~60% viewport):** Dark atmospheric gothic backdrop with large centered `EnemyAnatomicalRig`. Direct Sprite Aiming Mode highlights the hovered/focused anatomical part with a crisp brass/crimson reticle and a floating micro-tooltip showing only the observed limb name + descriptive state (plus `[NO EXTRACTION]` if Cranium is severed).
- **2-Tier Command Dock (bottom):**
  - Tier 1: `[PHYSICAL]` | `[KINESIS]` | `[EXTRACT]` | `[ITEMS]` | `[TACTICS]` | `[OVERCAST]` | `[END TURN]`
  - Tier 2: Clean contextual sub-panel above the dock showing AP cost and concise 1-line effect, fully navigable via mouse and keyboard/gamepad.
- **Compact Combat Log:** Last 2 fading lines above the dock.
- **High-Contrast Palette:** Ivory `#ebe3d2` text on Obsidian `#100f18` panels with oxidized Brass `#9c7e44` borders.
