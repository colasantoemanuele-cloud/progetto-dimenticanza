# SPEC_DATA_RESOURCES.md — Week 02: Data-Driven Resources (`.tres`) & Core Autoloads

> **Spec ID:** `SPEC-W02-DATA-RESOURCES`  
> **Phase:** Phase 1 — Week 02 (Data Layer & Core Singletons)  
> **Branch:** `feat/week-02`  
> **ADRs Enforced:** `ADR-006`, `ADR-007`, `ADR-008`, `ADR-009`, `ADR-010`, `ADR-011`, `ADR-022`, `ADR-029`, `ADR-032`

---

## 1. Objective

Implement the complete strict-typed, English-first `Resource` schema layer (`GameEnums` + 7 custom `Resource` classes) and the first two core Autoloads (`GameState`, `LocalizationManager`) with ironclad enforcement of SNC limits, Zero XP, and English-first localization.

---

## 2. Shared Enums (`src/data/game_enums.gd` — `class_name GameEnums`)

| Enum | Values | ADR |
| :--- | :--- | :--- |
| `ResonanceTag` | `SPACE`, `AFFECTION`, `PASSION`, `STILLNESS`, `KNOWLEDGE`, `IDENTITY` | ADR-009 |
| `ExtractionBand` | `NONE`, `BETA_GAMMA`, `THETA_DELTA`, `POST_MORTEM`, `LIMBIC_PREVERBAL` | ADR-004, ADR-032 |
| `KinesisType` | `TELEKINESIS`, `HEMATOKINESIS`, `PYROKINESIS`, `CRYOKINESIS`, `ELECTROKINESIS`, `GENOKINESIS` *(Chronokinesis excluded)* | ADR-007, ADR-008 |
| `CombatDistance` | `MELEE`, `MID`, `FAR` | ADR-010 |
| `AnatomicalSlot` | `HEAD`, `UPPER_LIMBS`, `TORSO`, `LOWER_LIMBS` | ADR-010 |
| `TargetBiologyState` | `AWAKE_HUMAN`, `SLEEPING_OR_COMA_HUMAN`, `FRESH_CORPSE`, `ANIMAL`, `AUTOMATON_NON_SENTIENT` | ADR-011, ADR-032 |

---

## 3. The 7 Strict-Typed Resource Schemas (`src/data/`)

All schemas extend `Resource`, expose a global `class_name`, declare strictly typed `@export` fields, and contain zero `SceneTree` or Autoload references.

1. **`CoreMemoryData`** (`src/data/core_memory_data.gd`):
   - `memory_id: StringName`, `title_key: String`, `description_key: String`, `resonance_tag: GameEnums.ResonanceTag`, `is_beloved_anchor: bool`, `is_burned: bool`, `forgetfulness_weight: float`
2. **`KinesisData`** (`src/data/kinesis_data.gd`):
   - `kinesis_id: StringName`, `name_key: String`, `kinesis_type: GameEnums.KinesisType`, `resonance_tag: GameEnums.ResonanceTag`, `ap_cost_minor: int`, `ap_cost_heavy: int`, `buffer_cost: int`, `base_damage: int`, `can_incinerate_corpse: bool`, `valid_distances: Array[GameEnums.CombatDistance]`
3. **`AnatomicalPartData`** (`src/data/anatomical_part_data.gd`):
   - `part_id: StringName`, `name_key: String`, `slot: GameEnums.AnatomicalSlot`, `max_hp: int`, `armor: int`, `is_brain_housing: bool`, `weak_resonance_tag: int` (`-1` = none, `0..5` = `GameEnums.ResonanceTag`), `available_intents: Array[StringName]`, `is_destroyed: bool`
4. **`EnemyData`** (`src/data/enemy_data.gd`):
   - `enemy_id: StringName`, `name_key: String`, `biology_state: GameEnums.TargetBiologyState`, `parts: Array[AnatomicalPartData]`, `base_distance: GameEnums.CombatDistance`, `obol_reward: int`, `exo_memory_tag: GameEnums.ResonanceTag`, `exo_memory_yield: int`, `is_boss: bool`
5. **`ImplantData`** (`src/data/implant_data.gd`):
   - `implant_id: StringName`, `name_key: String`, `slot_name: StringName`, `somatic_dissociation_cost: float`, `obol_cost: int`, `attack_bonus: int`, `defense_bonus: int`, `blocks_snc_tuning: bool`
6. **`OriginData`** (`src/data/origin_data.gd`):
   - `origin_id: StringName`, `name_key: String`, `beloved_name_key: String`, `extraction_band: GameEnums.ExtractionBand`, `can_snc_tune: bool`, `starting_obols: int`, `starting_implants: Array[ImplantData]`, `starting_dissociation: float`
7. **`HubLocationData`** (`src/data/hub_location_data.gd`):
   - `location_id: StringName`, `name_key: String`, `granted_tags: Array[GameEnums.ResonanceTag]`, `obol_cost: int`, `saturation_cost: int`, `corruption_delta: float`, `stress_recovery: float`

---

## 4. Core Autoloads

### 4.1 `GameState` (`res://src/autoload/game_state.gd`)
- **State:** `obols: int`, `experience_buffer: Dictionary`, `core_memories: Array[CoreMemoryData]`, `exo_memories: Dictionary`, `origin_data: OriginData`, `extraction_band: GameEnums.ExtractionBand`, `latent_kinesis: KinesisData`, `unlocked_kinesis: Array[KinesisData]`, `equipped_implants: Array[ImplantData]`, `klotho_carried: bool`, `narrative_flags: Dictionary`.
- **Signals:** `state_reset()`, `obols_changed(new_amount: int)`, `experience_buffer_changed(tag: GameEnums.ResonanceTag, new_amount: int)`, `exo_memories_changed(tag: GameEnums.ResonanceTag, new_amount: int)`, `core_memory_burned(memory_id: StringName, tag: GameEnums.ResonanceTag)`, `extraction_band_tuned(band: GameEnums.ExtractionBand)`, `kinesis_unlocked(kinesis_id: StringName)`, `implant_equipped(implant_id: StringName)`, `narrative_flag_changed(flag_key: StringName, value: Variant)`.
- **Hard Invariants:**
  - **ADR-006:** Max 1 tuned `extraction_band` (immutable once tuned != `NONE`) and max **2** `unlocked_kinesis` (3rd returns `false`).
  - **ADR-032:** If `origin_data.can_snc_tune == false` (*The Shell*) or an equipped implant sets `blocks_snc_tuning == true`, `set_extraction_band()` rejects any `band != NONE`, while `unlock_kinesis()` remains permitted.
  - **ADR-029:** Zero `xp`, `exp`, `experience_points`, `level`, or `character_level` properties anywhere on `GameState`.

### 4.2 `LocalizationManager` (`res://src/autoload/localization_manager.gd`)
- **Default:** `DEFAULT_LOCALE = "en"` (English-first, ADR-022).
- **API:** `set_locale(locale: String) -> void`, `get_current_locale() -> String`, `translate_key(key: String) -> String`.
- **Signal:** `locale_changed(new_locale: String)`.

---

## 5. Acceptance Criteria (Week 02 Gate)

- All 7 `Resource` types round-trip cleanly via `ResourceSaver.save()` / `ResourceLoader.load()` under `user://test_tmp/` with cleanup.
- ADR-006 (max 1 band, max 2 kineses) verified by GUT tests.
- ADR-032 (*The Shell* blocks extraction tuning but allows kinesis) verified by GUT tests.
- ADR-029 (no `xp`/`level` properties on `GameState`) verified via reflection (`get_property_list()`).
- `LocalizationManager` defaults to `"en"`, switches locale, and emits `locale_changed`.
- Full GUT suite (W01 + W02) passes with `100% PASS`, `0 SCRIPT ERROR`, `0` critical warnings.
