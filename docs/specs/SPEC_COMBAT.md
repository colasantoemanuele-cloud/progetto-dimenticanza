# SPEC_COMBAT.md — Solo Frontal Anatomical Combat (ADR-027 v2 — W08-C Overhaul)

> **Spec ID:** `SPEC-W08C-SOLO-COMBAT-V3`  
> **Phase:** Phase 2 — Week 08-C (6-Limb Dismemberment, Accuracy/Miss, Lethal Decapitation, Incapacitated Tactical Choice, Dedicated Combat VFX & Extractor Banner)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-003`, `ADR-009`, `ADR-010`, `ADR-011`, `ADR-013`, `ADR-023`, `ADR-027 (v2)`

---

## 1. Objective

Deliver a 100% solo, turn-based frontal anatomical survival horror combat engine (`EnemyAIController` + `CombatManager`), a 6-part modular dismemberable enemy rig (`EnemyAnatomicalRig`), a deterministic/testable Hit/Miss accuracy engine with tactical limb synergy, lethal decapitation vs. `ENEMY_INCAPACITATED` end-of-fight choice, dedicated per-action visual animations (`CombatVFXController`), an explicit Extractor requirements banner, and a high-contrast `640x360` combat arena (`scenes/combat/combat_scene.tscn`).

---

## 2. 6-Part Anatomical Slot Model (`GameEnums.AnatomicalSlot`)

- **6 Independent Targetable Slots:**
  1. `HEAD` (0): Cranium (`is_brain_housing = true`, `-0.60` evasion penalty).
  2. `LEFT_ARM` (1): Left Foreclaw / Arm (`-0.10` evasion penalty).
  3. `RIGHT_ARM` (2): Right Foreclaw / Arm (`-0.10` evasion penalty).
  4. `TORSO` (3): Central body (`0.00` evasion penalty).
  5. `LEFT_LEG` (4): Left Hind Leg (`-0.05` evasion penalty).
  6. `RIGHT_LEG` (5): Right Hind Leg (`-0.05` evasion penalty).
- **Single-Limb Dismemberment:** Standard targeted physical and Kinesis actions strike and sever **only the selected anatomical slot**. Multi-part strikes occur only when an action explicitly sets `is_multi_part_cleave = true` (e.g., `Wide Cleave [2 AP]`).
- **Tail Protection:** On tailed creatures such as `test_rat_mutant`, the tail belongs strictly to `torso_base.png` and is excluded from `left_leg.png` / `right_leg.png` masks so severing one or both legs leaves the tail intact.

---

## 3. Combat State Machine (`src/combat/combat_manager.gd`)

- **Strict Solo Combat (ADR-023):** Single player actor vs. single anatomical enemy.
- **States (`enum CombatState`):** `IDLE`, `PLAYER_TURN`, `ENEMY_TURN`, `ENEMY_INCAPACITATED`, `MORTALLY_WOUNDED`, `VICTORY`, `DEFEAT`, `FLED`, `SPARED_INCAPACITATED`.
- **Lethal Decapitation (ADR-011):** Destroying a mortal enemy's `HEAD` (`is_brain_housing == true`) immediately kills the enemy (`VICTORY` after death/collapse animation) and sets `brain_intact = false`, permanently blocking cerebral Extraction.
- **Torso Destruction with Intact Brain (`MORTALLY_WOUNDED`, W08-D):** When `TORSO` reaches `0 HP` while `is_enemy_brain_intact() == true`, combat does NOT end abruptly. The enemy collapses into `MORTALLY_WOUNDED` (terminal agony, cannot act, intact brain) and opens the 0 AP Final Choice Panel:
  - **`[EXTRACT]` (`0 AP`, `100%` guaranteed):** Available when the protagonist's Extraction Band matches the target (agonizing living target for `LIMBIC_PREVERBAL` / `BETA_GAMMA` / `THETA_DELTA`, or fresh corpse for `POST_MORTEM`).
  - **`[FINISH OFF]` (`0 AP`):** Delivers a clean coup-de-grâce transitioning target biology to `FRESH_CORPSE` (preserving intact brain). If the protagonist is `POST_MORTEM` (Necromancer) and has not yet extracted, keeps the panel open so post-mortem extraction can execute before closing; otherwise finishes immediately in `VICTORY` with Obols.
  - **`[END ENCOUNTER]` (`0 AP`):** Concludes in `VICTORY`, grants Obols, and permanently removes/neutralizes the enemy on the map.
- **Incapacitated State (`ENEMY_INCAPACITATED`):** When `HEAD` and `TORSO` remain intact, but **all offensive anatomical parts** of the enemy have been destroyed, combat transitions into `ENEMY_INCAPACITATED`, presenting a 0 AP Final Choice Panel:
  - **`[FINISH OFF]` (`0 AP`):** Clean coup-de-grâce preserving intact brain -> `VICTORY` (or `FRESH_CORPSE` extraction window for Necromancers).
  - **`[EXTRACT]` (`0 AP`, `100%` guaranteed):** Safe Extraction from the immobilized target, then remains on the Final Choice Panel.
  - **`[LEAVE IT]` (`0 AP`):** Ends the encounter with dedicated outcome **`SPARED_INCAPACITATED`** (distinct from `FLED`), permanently neutralizing the `MapEnemy` in-world (disabled aggro collider & patrol, darkened agonizing sprite persisted via `GameState.narrative_flags`) so it can never re-trigger combat.
- **Standard Flee Grace Cooldown (`FLED`, W08-D):** Escaping via `Tactics -> Retreat` separates the player from `MapEnemy` and applies a `2.5s` aggro grace cooldown so combat cannot re-trigger on the next frame.
- **Collapse Handling (Lucidity `0%`):** Entering `PLAYER_TURN` at `MindViceManager.ThresholdState.COLLAPSE` triggers a 1-turn Breakdown Episode (cuts turn AP from `2` to `1`), preserving `End Turn` and `Overcast` so combat can never softlock.

---

## 3B. Dynamic Extraction Probability (`ExtractionSystem` + `CombatManager`, W08-D)

- **Deterministic / Injectable RNG:** Controlled by `CombatManager.rng` for unit testability.
- **100% Guaranteed (`1.0`, `[GUARANTEED]`):** Only when target is `ENEMY_INCAPACITATED`, `MORTALLY_WOUNDED`, or `FRESH_CORPSE` (with matching Extraction Band and intact brain).
- **Active Combat (Reactive Enemy):**
  - Healthy intact enemy base: **`0.25`** (`CHANCE: RESISTING — LOW`).
  - Per damaged limb (`HP < 50%`, not severed): `+0.08`.
  - Per severed limb (`LEFT_ARM`, `RIGHT_ARM`, `LEFT_LEG`, `RIGHT_LEG`): `+0.15`.
  - `STAGGERED` (1 leg severed): `+0.10`; `PRONE` (2 legs severed): `+0.25`.
  - Clamped to `[0.25, 0.85]` (`CHANCE: WEAKENED — HIGH`) — never `100%` while the enemy can still resist.
- **Extraction Resisted (Active Combat Failure):** Spends `1 AP`, plays synaptic rejection VFX/SFX (`Extraction resisted!`), yields `0` Exo-Memory, and inflicts `+5.0` Synaptic Stress recoil.

---

## 4. Accuracy (`HIT / MISS`) & Tactical Limb Synergy

- **Deterministic / Injectable RNG:** `CombatManager.rng` (`RandomNumberGenerator`) controls all hit rolls for both player and enemy so unit tests can seed or force deterministic outcomes.
- **Player Attack Accuracy:**
  - `base_accuracy`: `Slash = 0.85`, `Severing Cut = 0.78`, `Charged SNP Blow = 0.80`, `Wide Cleave = 0.82`, `Blood Lance = 0.90`, `Arterial Rupture = 0.85`, `Crimson Siphon = 0.88`, `Kinetic Snap = 0.90`, `Vector Shear = 0.84`.
  - `is_sure_hit = true` (`1.0` guaranteed hit): `Overcast`, `Coagulate`, `Spatial Ward`, `Finish Off`, and any attack against an `ENEMY_INCAPACITATED` target.
  - **Part Evasion Penalty (`AnatomicalPartData.evasion_penalty`):**
    - `TORSO`: `0.00`
    - `LEFT_LEG` / `RIGHT_LEG`: `-0.05`
    - `LEFT_ARM` / `RIGHT_ARM`: `-0.10`
    - `HEAD`: `-0.60` (base ~20–25% on a standing mobile target)
  - **Tactical Head Modifiers (Leg Dismemberment Synergy):**
    - 1 leg severed (`STAGGERED`): `+0.25` accuracy bonus against `HEAD`.
    - Both legs severed (`PRONE`): `+0.65` accuracy bonus against `HEAD` (raising Head hit rate to ~85–90%).
    - `ENEMY_INCAPACITATED`: `100%` Sure-Hit.
  - Clamped to `[0.05, 0.98]` unless `is_sure_hit == true` (`1.0`).
- **Enemy Attack Accuracy:**
  - Base accuracy `0.78–0.85` per offensive intent, reduced by player `GUARD` (`-0.25`), `FAR` combat distance (`-0.20`), and damaged/mangled attacking limb (`-0.12`) or `PRONE` (`-0.15`).
- **Qualitative Aim Feedback (Zero Numeric HP / Zero Percentages):**
  - Aim tooltip appends a qualitative hit difficulty tag: `[VERY HARD]`, `[HARD]`, `[MODERATE]`, `[LIKELY]`, `[EXPOSED]`, or `[SURE]`.

---

## 5. Hybrid Action Economy & Multi-Spell Grimoire (`ADR-027 v2`)

- **Fixed `2 AP` at start of every `PLAYER_TURN`.**
- **Physical Actions (`PHYSICAL`):**
  - `Slash` (`1 AP`, acc `0.85`): Balanced single-limb strike.
  - `Severing Cut` (`1 AP`, acc `0.78`, `1.45x` sever multiplier): Focused single-limb mutilation strike.
  - `Charged SNP Blow` (`2 AP`, acc `0.80`): Heavy single-limb strike scaling with equipped SNP implants.
  - `Wide Cleave` (`2 AP`, acc `0.82`, `is_multi_part_cleave = true`): Sweeps both living arms (or living limbs) for moderate damage.
- **Kinesis Grimoire (`KINESIS`):**
  - `KinesisSpellData` supports `base_accuracy`, `is_sure_hit`, `is_multi_part_cleave`, plus ADR-003 99% rule enforcement.
  - Hematokinesis (`[AFFECTION]`): *Blood Lance*, *Coagulate* (`is_sure_hit = true`, self-target), *Arterial Rupture*, *Crimson Siphon*.
  - Telekinesis (`[SPACE]`): *Kinetic Snap*, *Vector Shear*, *Spatial Ward* (`is_sure_hit = true`, self-target).
- **Extraction (`EXTRACT` — `1 AP`):**
  - Selecting `[EXTRACT]` reveals the **Extractor Requirements Banner** above the enemy showing:
    1. Protagonist's current Extractor Band (e.g., `EXTRACTOR: DRUID [LIMBIC PREVERBAL]`).
    2. Exact biological & cranial requirements of that band.
    3. Real-time verification badges (`[OK] Animal`, `[OK] Brain Intact` or `[BLOCKED] Brain Shattered` / `[BLOCKED] Target Must Be Dead`).
- **Consumables (`ITEMS` — `1 AP`):** `Bandage`, `Sedative`, `Neuro-Suppressor`.
- **Tactics (`TACTICS` — `1 AP`):** `Guard`, `Shift Range` (physically rescales enemy rig for `MELEE / MID / FAR`), `Retreat`.
- **Overcast (`OVERCAST` — `0 AP`, `is_sure_hit = true`):** Irreversibly burns a Core Memory (`ADR-001`, `ADR-009`).
- **Break Refund (`+1 AP`, strictly max 1 per turn):** Triggers on severing any anatomical part OR striking a part's `weak_resonance_tag`.

---

## 6. Modular 6-Limb Rig & Dedicated VFX (`EnemyAnatomicalRig` + `CombatVFXController`)

- **Asset Pipeline (`tools/slice_anatomical_rig.py`):**
  - Slices `rat_mutant_combat.png` (+ `_n.png`) into 6 aligned `144x144` layers: `torso_base.png` (including 100% intact tail), `head.png`, `left_arm.png`, `right_arm.png`, `left_leg.png`, `right_leg.png`.
  - Generates organic, jagged pixel-art severed wounds (`stump_head.png`, `stump_left_arm.png`, `stump_right_arm.png`, `stump_left_leg.png`, `stump_right_leg.png`, `stump_torso.png`) strictly in dark arterial crimson/blackened-blood Master Palette tones (`#2e0d16`, `#52121f`, `#7a1c24`) with 1–2px ivory bone flecks and thin vertical blood drips — zero cartoon red ovals.
- **Dedicated Combat Animations (`src/combat/combat_vfx_controller.gd`):**
  - Manages `is_animating` (`0.35s–0.65s` interactive lock; resolves immediately when `instant_vfx = true` or headless).
  - Distinct effects for: `Slash`, `Severing Cut`, `Charged SNP Blow`, `Wide Cleave`, all 4 Hematokinesis spells (`Blood Lance`, `Coagulate`, `Arterial Rupture`, `Crimson Siphon`), all 4 Extraction Bands (`LIMBIC_PREVERBAL`, `BETA_GAMMA`, `THETA_DELTA`, `POST_MORTEM`), `Overcast`, Consumables, `Guard`, `Range Shift` (physical enemy rig scaling `MELEE 1.16x / MID 1.0x / FAR 0.82x`), Enemy Lunge + Claw/Bite viewport slash, Death Collapse on decapitation/victory, and `MISS` sidestep animation + floating `MISS` label + `sfx_miss.wav`.

---

## 7. Top Bar & Aim Layout Hygiene (`scenes/combat/combat_scene.tscn`)

- **Top Bar:** Clearly separated distance and mental state labels with explicit prefixes and divider: `DIST: MID   |   MIND: LUCID` (never adjacent raw `MID LUCID`).
- **Aim Hint Placement:** Positioned cleanly in a dedicated strip above the enemy title or between sprite and dock so it NEVER overlaps the enemy legs or reticle.
