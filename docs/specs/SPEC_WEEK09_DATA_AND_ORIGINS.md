# SPEC_WEEK09_DATA_AND_ORIGINS — Phase 3 / Week 09A Data, Core Systems & Direct Clinical Intake

> **Status:** Approved for Implementation (`feat/week-09`, Phase 3 — Week 09A)  
> **SSOT Authority:** `docs/design/CATALOG_KINESIS.md`, `CATALOG_CORRUPTION_LOBES.md`, `CATALOG_ANATOMY_GRAFTS.md`, `CATALOG_MEMORIES_ORIGINS.md`, `CATALOG_ITEMS_WEAPONS.md`, `CATALOG_BESTIARY_INTERACTABLES.md`  
> **Supersedes:** Legacy `SPEC_ORIGINS_QUIZ.md` (NO `questionnaire_engine.gd`, NO `intro_questionnaire.dialogue`), legacy ADR-007/008/009/018/032 constraints.

---

## 1. Architectural Scope (Week 09A vs. Week 09B)

- **Week 09A (This Spec):**
  1. Canonical enums & data-driven `Resource` schemas under `src/data/` (all 6 SSOT catalogs, **zero crafting**).
  2. Core runtime systems & autoloads (`MemoryChainManager`, `MindViceManager` threshold scars, `BodyAnatomySystem` 6-segment / 6-lobe / U-Curve refactor, `InventorySystem`, `SurgicalLootSystem`, `GameState` integration).
  3. The 5 playable Origin `.tres` resources (`data/origins/`) and the Direct Clinical Intake UI (`scenes/ui/character_creation.tscn` + `src/ui/character_creation.gd`).
  4. Full headless GUT unit & regression test coverage (`100% PASS`).
- **Week 09B (Deferred to Next Milestone):**
  - Deep `CombatManager`, `ExtractionSystem` (Forced Tuning), `WorldInteractable` (`world_tags`), `UICorruptionDirector`, and `MetaSaveManager` JSON v2 integration. (In 09A, only minimal enum/compile compatibility tweaks are permitted in those files.)

---

## 2. Enums & Data Resources (`src/data/`)

### 2.1 `GameEnums` (`src/data/game_enums.gd`)
- `ResonanceTag`: `AFFECTION`, `PASSION`, `SPACE`, `TIME`, `KNOWLEDGE`, `VOID`
- `MacroKinesisSchool`: `BIOKINESIS`, `ATMOKINESIS`, `SPACEKINESIS`, `CHRONOKINESIS`, `MATERIOKINESIS`, `VOIDKINESIS` (with helper `get_tag_for_school(school) -> ResonanceTag`)
- `ExtractionBand`: `NONE`, `BETA_GAMMA`, `THETA_DELTA`, `POST_MORTEM`, `LIMBIC_PREVERBAL`
- `GraftType`: `BIO`, `NECRO`, `CYBER`, `SYNAPTIC`, `ONEIRIC`, `COSMIC` (with helper `get_synergy_band(graft_type)`)
- `SpellTier`: `BASE`, `EXTRACTION_PATH`, `SPECIALIZATION`
- `OperationalMemoryCategory`: `WEAPONS_EQUIP`, `MEDICINE_ALCHEMY`, `BESTIARY`, `WORLD_UI_CLINICAL`, `DISCOVERY_EXPERIENCE`
- `CorruptionStage`: `STABLE` (`0-24%`), `INFILTRATED` (`25-49%`), `MUTATED` (`50-74%`), `OVERWRITTEN` (`75-100%`)
- `SenseOfSelfStage`: `INTACT` (`100-75%`), `INFILTRATION` (`74-50%`), `FALSE_SELF` (`49-25%`), `EGO_DISSOLVED` (`24-0%`)
- `OrganLoadTarget`: `NONE`, `STOMACH`, `LIVER`, `LUNGS`
- `ConsumableCategory`: `TRAUMA`, `DRUG_SERUM`, `THROWABLE`
- `AnatomicalSlot`: `HEAD`, `LEFT_ARM`, `RIGHT_ARM`, `TORSO`, `LEFT_LEG`, `RIGHT_LEG`
- `CombatDistance`: `MELEE`, `MID`, `FAR`
- `TargetBiologyState`: `AWAKE_HUMAN`, `SLEEPING_OR_COMA_HUMAN`, `FRESH_CORPSE`, `ANIMAL`, `AUTOMATON_NON_SENTIENT`
- `InteractionOutcomeType`: `GOOD_MINOR`, `GOOD_MAJOR`, `NEUTRAL`, `BAD_IMMEDIATE`, `BAD_DELAYED`

### 2.2 Kinesis Resources
- `KinesisSpellData` (`src/data/kinesis_spell_data.gd`):
  - Adds `world_tags: Array[StringName]`, `spell_tier: GameEnums.SpellTier`, `required_band: GameEnums.ExtractionBand`, `macro_school: GameEnums.MacroKinesisSchool`, `specialization_id: StringName`, `required_lobe: BrainLobeData.BrainLobeType`, `rank_2_buffer_discount: float = 0.25`, `rank_2_corruption_discount: float = 0.20`, `rank_2_accuracy_bonus: float = 0.10`, `rank_2_power_multiplier: float = 1.20`, `rank_3_tactical_modifier_key: String`, `rank_3_silent_world_use: bool = true`.
  - **Invariant:** `ap_cost` (`1` or `2`) NEVER decreases with spell rank (ADR-027 + `CATALOG_KINESIS.md`).
- `SpecializationData` (`src/data/specialization_data.gd`):
  - Models the 90 Tier-2 Specializations (`spec_id`, `name_key`, `macro_school`, `extraction_band`, `is_pure_path`, `passive_id`, `passive_description_key`, `signature_spell: KinesisSpellData`).
- `KinesisData` (`src/data/kinesis_data.gd`):
  - Uses `macro_school: GameEnums.MacroKinesisSchool` and `resonance_tag: GameEnums.ResonanceTag`, plus `spells: Array[KinesisSpellData]` and `specializations: Array[SpecializationData]`.

### 2.3 Anatomy & Graft Resources
- `BodyModificationData` (`src/data/body_modification_data.gd`):
  - Replaces binary `is_cybernetic`/`is_biological` flags with `graft_type: GameEnums.GraftType` (while keeping derived helper methods `is_cybernetic_graft()` / `is_organic_graft()` for clean transition).
  - Adds `corruption_cost: float`, `dissociation_cost: float`, `instability_cost: float`, `self_erosion_cost: float`, `is_regional_capable: bool`, `is_full_layer: bool`, `segment: GameEnums.AnatomicalSlot`, `target_lobe: int` (`-1` if not SNC cortical), `evasion_bonus: float`, `passive_tags: Array[StringName]`.
- `ImplantData` (`src/data/implant_data.gd`):
  - Marked deprecated in favor of `BodyModificationData`, retained minimally until legacy tests/references are retired in 09B.

### 2.4 Memories & Origins Resources
- `OperationalMemoryData` (`src/data/operational_memory_data.gd`):
  - Represents one concrete Operational Memory (30 initial + runtime discoveries). Zero telomeres.
  - Fields: `memory_id: StringName`, `title_key: String`, `description_key: String`, `category: GameEnums.OperationalMemoryCategory`, `masked_entity_ids: Array[StringName]`, `masked_ui_domains: Array[StringName]`, `is_initial_baggage: bool`, `is_strong_experience: bool`, `is_burned: bool`.
- `CoreMemoryData` (`src/data/core_memory_data.gd`):
  - Adds `max_lucidity_penalty: float` (`20.0` for `[AFFECTION]`/`[VOID]`, `15.0` for `[KNOWLEDGE]`/`[PASSION]`/`[SPACE]`/`[TIME]`) and `narrative_amputation_id: StringName`.
- `OriginData` (`src/data/origin_data.gd`):
  - **Zero questionnaire fields.**
  - Fields: `origin_id: StringName`, `name_key: String`, `subtitle_key: String`, `description_key: String`, `beloved_name_key: String`, `extraction_band: GameEnums.ExtractionBand`, `can_snc_tune: bool`, `starting_obols: int`, `starter_weapon_id: StringName`, `starter_weapon_name: String`, `option_a_graft_ids: Array[StringName]`, `option_a_label: String`, `option_a_description: String`, `option_b_tool_id: StringName`, `option_b_label: String`, `option_b_description: String`.

### 2.5 Equipment, Consumables & Relics (`src/data/`, NO Crafting)
- `ItemData` (`src/data/item_data.gd`): Base class with `item_id`, `name_key`, `description_key`, `tier` (`1–4`), `obol_value`, `memory_id` (linked to `OperationalMemoryData`), `visual_appearance_key` (chemical roulette / `???` fallback), `stackable`.
- `WeaponData` (`src/data/weapon_data.gd` extends `ItemData`): `valid_distances`, `base_damage`, `sever_multiplier`, `accuracy_modifier`, `ap_cost`, `is_two_handed`, `ammo_item_id`, `noise_level`, `special_effect_tags`.
- `ArmorData` (`src/data/armor_data.gd` extends `ItemData`): `damage_reduction`, `evasion_modifier`, `quick_pocket_bonus`, `resist_bleed`, `resist_acid`, `resist_spores`, `resist_psychic`, `passive_tags`.
- `ConsumableData` (`src/data/consumable_data.gd` extends `ItemData`): `consumable_category`, `organ_load_target` (`NONE/STOMACH/LIVER/LUNGS`), `hepatic_toxicity_delta`, `glass_appearance_key`, `ap_cost`, `hp_restore`, `lucidity_restore`, `corruption_delta`, `dissociation_delta`, `self_erosion_delta`, `ap_bonus_next_turn`, `status_clears`, `status_applies`.
- `RelicData` (`src/data/relic_data.gd` extends `ItemData`): `requires_zero_grafts`, `max_hp_bonus`, `damage_reduction_bonus`, `accuracy_bonus`, `excision_clean_threshold_override`, `passive_tags`.

### 2.6 Bestiary & WorldInteractable Updates
- `AnatomicalPartData`: Adds `clean_excision_graft_id: StringName`, `damaged_material_id: StringName`, updates `weak_resonance_tag` enum to the 6 Phase 2.5 tags.
- `EnemyData`: Adds `enemy_tier: int` (`1–4`), `archetype_role: StringName`, `preferred_extraction_band: GameEnums.ExtractionBand`, `boss_condition_drop_id: StringName`.
- `InteractableData`: Updates `grants_memory_tag` enum to Phase 2.5 tags; adds `reactive_world_tags: Dictionary` (`{ StringName(world_tag): Dictionary(min_rank, outcome_text_key, grants_item_id, sets_flag, opens_secret) }`).

---

## 3. Core Systems & Autoloads

### 3.1 `MemoryChainManager` Autoload (`src/autoload/memory_chain_manager.gd`)
- Registered as autoload in `project.godot`.
- **30 Initial Operational Memories:** Populates the exact 30 IDs from `CATALOG_MEMORIES_ORIGINS.md` (Section 4 A/B/C/D):
  - A (6): `op_starter_weapon`, `op_starter_kit`, `op_weapon_bonesaw`, `op_weapon_nailgun`, `op_armor_coat`, `op_tools_lockpick`
  - B (8): `op_item_bandage`, `op_item_suture`, `op_item_splint`, `op_item_morphine`, `op_item_antidote`, `op_item_sedative`, `op_item_ether`, `op_item_inhaler`
  - C (7): `op_enemy_rat`, `op_enemy_hound`, `op_enemy_patient`, `op_enemy_guard`, `op_enemy_sleepwalker`, `op_enemy_sporebearer`, `op_enemy_nurse`
  - D (9): `op_kinesis_base`, `op_combat_odds`, `op_enemy_vitals`, `op_self_organs`, `op_currency_oboli`, `op_map_sector1`, `op_lore_tela_rules`, `op_surgery_basics`, `op_npc_elena_notes`
- **Dynamic Operational Memory Acquisition:** `grant_discovery_memory(memory_id, title_key, category, masked_entities, is_strong_experience)` for Tier 2–4 species, new item classes, sectors/secrets, lore codes, and Strong Experiences.
- **Amnesia Masking ("Smemorato, non cieco"):**
  - Burning an Operational Memory is **irreversible** for the run.
  - `is_entity_forgotten(entity_id: StringName) -> bool`
  - `is_domain_forgotten(domain_id: StringName) -> bool`
  - `mask_entity_label(entity_id: StringName, real_text: String, fallback_visual: String = "") -> String` (returns `"???"` or `"??? (%s)" % fallback_visual` for chemical roulette vials).
  - `mask_numeric_value(domain_id: StringName, real_value: String, suffix: String = "") -> String` (returns `"???" + suffix`).
- **Casting Economy & Parasite Memories:**
  - `convert_wrong_exo_to_parasite(wrong_tag: GameEnums.ResonanceTag, player_school_tag: GameEnums.ResonanceTag) -> bool`: Blocked for Inextractor (`ExtractionBand.NONE`); requires `wrong_tag != player_school_tag` and `>= 2` Exo-Memories of `wrong_tag` → yields `+1` `parasite_memories`.
  - `pay_standard_cast_cost(school_tag, ap_cost, chosen_op_memory_id, use_parasite) -> Dictionary`:
    - Standard paths: `1 Operational Memory` (or `1 Parasite Memory` with `-4% Sense of Self`, `+3% Corruption`) + `1 Exo-Memory` of `school_tag`.
    - Inextractor (`NONE`): `ap_cost` (`1` or `2`) Operational Memories, zero Exo-Memories, never Parasite Memories.
- **6 Core Memories & Overcast:**
  - Initializes the exact 6 Core Memories (`core_affection_elena`, `core_knowledge_craft`, `core_passion_promise`, `core_space_home`, `core_time_last_day`, `core_void_name`) with `20% / 15%` forgetfulness weights.
  - `execute_core_overcast(core_memory_id)` (irreversible burn + `MindViceManager.add_forgetfulness` + instability increment).
  - `execute_vicarious_overcast()` (burns `40.0` `assimilated_exo_memories` -> `-12%` permanent `sense_of_self`, `+10%` Corruption).

### 3.2 `MindViceManager` Updates (`src/autoload/mind_vice_manager.gd`)
- **Threshold Scars (*Cicatrici di Soglia Permanenti*):**
  - Crossing `25%`, `50%`, or `75%` Corruption permanently raises `corruption_floor` to `25.0`, `50.0`, or `75.0`.
  - `purge_corruption(amount)` clamps downward to `corruption_floor` (never below it).
  - `remove_corruption_scar_tier(via_radical_surgery: bool, dissociation_penalty: float = 15.0) -> bool` drops `corruption_floor` by 1 tier (`75 -> 50 -> 25 -> 0`), adding Somatic Dissociation if surgical.
- **4 Clinical Corruption Stages:** `get_corruption_stage() -> GameEnums.CorruptionStage` (`0–24% STABLE`, `25–49% INFILTRATED`, `50–74% MUTATED`, `75–100% OVERWRITTEN`).
- **Somatic Rejection:** `is_somatic_rejection_active() -> bool` (`dissociazione_somatica >= 70.0`, overridden up to `95.0` if Parietal cortical graft *Ancora Propriocettiva* is installed).

### 3.3 `BodyAnatomySystem` Refactor (`src/systems/body_anatomy_system.gd`)
- **6-Segment Modular Layers (`SKIN`, `MUSCLES`, `BONES`, `SNP`):**
  - Each modular layer exposes 6 independent regional slots (`<layer>_head`, `<layer>_torso`, `<layer>_left_arm`, `<layer>_right_arm`, `<layer>_left_leg`, `<layer>_right_leg`) while preserving read compatibility for whole-layer summaries.
  - Regional graft costs `~25%` of full graft cost and weighs **`0.25` points** on the U-Curve; Full-layer graft populates all 6 segments and weighs **`1.5` points**.
- **6 Cortical SNC Lobe Graft Slots:** `cortex_frontal`, `cortex_temporal`, `cortex_parietal`, `cortex_occipital`, `cortex_limbic`, `cortex_cerebellum_brainstem` (1 graft slot per lobe).
- **U-Curve Solver (`evaluate_graft_u_curve() -> Dictionary`):**
  - Aggregates weighted points per `GraftType` across all non-baseline installed grafts (excluding baseline human tissue): `0.25` per regional segment, `1.0` per single organ / face / hand / foot / cortical graft, `1.5` for a complete 6/6 modular layer.
  - Tracks pure graft count (`installed_graft_count`), distinct layers covered, organs covered, face/extremity count.
  - Computes `dominant_type`, `dominant_points`, `other_points`, `excess = max(0.0, dominant_points - other_points)`:
    - **Apotheosis:** `other_points == 0.0` AND (`dominant_type == COSMIC` and `pure_graft_units >= 8`, OR `dominant_type != COSMIC` and `pure_graft_units >= 10` and `layers_covered >= 4` and `organs_covered >= 3` and `face_or_extremity_covered >= 2`). Overrides Saturation!
    - **Safe Zone:** `excess <= 3.0` (`+10%` class resonance bonus if `dominant_type` matches player `ExtractionBand`).
    - **Partial Saturation Grade I:** `excess > 3.0 and excess < 7.0` (`4–6`).
    - **Partial Saturation Grade II:** `excess >= 7.0`.
- **Asymmetric 6-Lobe Curves (Exact SSOT `CATALOG_CORRUPTION_LOBES.md`):**
  - Boosted Lobes: `+0.35%` efficacy per `1%` Corruption (`max +35%`, stored in `lobe.corruption_affinity` / `lobe.sense_bonus` / `lobe.extraction_bonus`).
  - Atrophied Lobes: `-0.50%` integrity per `1%` Corruption (`integrity = 100.0 - 0.50 * corruption`, blocks Rank 3 upgrade when `corruption >= 50.0`).
  - Exact mapping per band:
    - `LIMBIC_PREVERBAL` (Druid): Boosted `{PARIETAL, OCCIPITAL, LIMBIC}`, Atrophied `{FRONTAL, TEMPORAL}`
    - `POST_MORTEM` (Necromancer): Boosted `{LIMBIC, CEREBELLUM_BRAINSTEM}`, Atrophied `{FRONTAL, PARIETAL}`
    - `THETA_DELTA` (Oneirophage): Boosted `{TEMPORAL, OCCIPITAL}`, Atrophied `{FRONTAL, CEREBELLUM_BRAINSTEM}`
    - `BETA_GAMMA` (Telepath): Boosted `{FRONTAL, PARIETAL}`, Atrophied `{TEMPORAL, OCCIPITAL}`
    - `NONE` (Inextractor): Boosted `{CEREBELLUM_BRAINSTEM, PARIETAL}`, Atrophied `{LIMBIC, TEMPORAL}`
- **Exo-Memory Assimilation (Exact SSOT ADR-034):**
  - `ExoRatio = total_exo_memories / max(1.0, intact_core_memories * 20.0 + total_personal_buffer)`
  - Trigger: `>= 1.25` (`>= 1.00` for `THETA_DELTA` Oneirophage) → converts `20%` of excess into `assimilated_exo_memories`.
  - Cast usage: `-4%` permanent `sense_of_self`, `+3%` Corruption; Vicarious Overcast (40 units): `-12%` permanent `sense_of_self`, `+10%` Corruption.
  - 4 `SenseOfSelfStage` thresholds (`100–75%`, `74–50%`, `49–25%` `+15%` assimilated cast dmg, `24–0%` Ego Dissolved).
- **Spell Rank 1 → Rank 3 (`upgrade_kinesis_spell()`):**
  - NEVER reduces `ap_cost`.
  - Rank 2 requires Frontal Lobe `integrity >= 50.0` (and Obols): `-25%` buffer cost (or `-20%` corruption), `+10%` accuracy, `+20%` damage or `sever_multiplier`.
  - Rank 3 requires pertinent Lobe `upgrade_level >= 2` AND pertinent Lobe NOT blocked by atrophy (`not is_lobe_rank3_blocked(lobe_type)`).

### 3.4 `InventorySystem` (`src/systems/inventory_system.gd`, owned by `GameState`)
- **Zero Crafting.**
- Slots: `equipped_weapon: WeaponData`, `equipped_armor: ArmorData`, `equipped_relics: Array[RelicData]` (max `2`), `consumables: Dictionary`, `item_registry: Dictionary`, `tools: Dictionary`, `ammo: Dictionary`, `surgical_materials: Dictionary`, `harvested_grafts: Array[BodyModificationData]`.
- Organ Load & Toxicity Tracking: `hepatic_toxicity: float` (`0..100`), `stomach_load: float`, `lung_contamination: float`.
- `use_consumable(data: ConsumableData)`: applies trauma/serum effects, increments `hepatic_toxicity` / organ load when `organ_load_target != NONE`, triggers overdose penalty when `hepatic_toxicity >= 100.0`, respects `MemoryChainManager` amnesia display.
- `is_zero_graft_bonus_active() -> bool`: checks `GameState.anatomy_system.get_installed_graft_count() == 0` (enables *Sigillo dell'Uomo Integro* and Pure Human Run synergies).

### 3.5 `SurgicalLootSystem` (`src/systems/surgical_loot_system.gd`)
- Pure domain evaluator `evaluate_post_combat_excision(enemy: EnemyData, part_hp_map: Dictionary, enemy_incinerated: bool, clean_threshold_override: float = 0.50) -> Dictionary`:
  - Per anatomical part:
    - If `enemy_incinerated` or `part.is_destroyed` or `hp <= 0`: `DESTROYED` (no anatomical drop).
    - Else `ratio = float(hp) / float(maxi(1, part.max_hp))`:
      - `ratio >= clean_threshold_override` (default `0.50`, e.g. `0.25` with *Bisturi Portafortuna del Primario*): **CLEAN_EXCISION** → yields `part.clean_excision_graft_id`.
      - `ratio > 0.0` and `ratio < clean_threshold_override`: **DAMAGED_MATERIAL** → yields `part.damaged_material_id`.

---

## 4. Direct Clinical Intake (`Cartella Clinica di Ingresso`) & 5 Origins

### 4.1 Five `OriginData` Resources (`data/origins/`)
1. `origin_necromancer.tres` — *Il Chirurgo d'Obitorio* (`POST_MORTEM`, Bisturi da Autopsia, Opt A: *Falangi d'Osso Affilato* `[NECRO]` hand / *Bulbo Vetrificato* `[NECRO]` eye, Opt B: *Valigetta da Autopsia Clinica*)
2. `origin_oneirophage.tres` — *L'Insonne del Reparto* (`THETA_DELTA`, Lama Leggera, Opt A: *Iride di Mercurio Liquido* `[ONIRICO]` eye, Opt B: *Inalatore d'Etere Tarato*)
3. `origin_telepath.tres` — *L'Ascoltatore di Corridoio* (`BETA_GAMMA`, Stiletto d'Ottone, Opt A: *Cornea a Filamenti d'Argento* `[SINAPTICO]` eye, Opt B: *Stetoscopio Acustico d'Ottone*)
4. `origin_druid.tres` — *Il Raccoglitore di Spore* (`LIMBIC_PREVERBAL`, Falcetto da Raccolta, Opt A: *Mucosa Segugio* `[BIO]` nose, Opt B: *Maschera Filtrante + Fiala di Feromoni*)
5. `origin_inextractor.tres` — *Il Paziente Zero* (`NONE`, `can_snc_tune = false`, Chiave Pesante d'Ottone, Opt A: *Ottica a Diaframma d'Ottone* `[CYBER]` eye, Opt B: *Calibro Anatomico & Lente da Orafo*)

### 4.2 Scene `scenes/ui/character_creation.tscn` + `src/ui/character_creation.gd`
- `1280x720` HD gothic-clinical intake dossier using `theme_dimenticanza.tres`.
- Three immediate manual selection panels (zero questionnaire):
  1. **Block 1 — Origin / Extraction Band (5)**
  2. **Block 2 — Macro-Kinesis School (6)** with Resonance Tag & 3 base spells preview
  3. **Block 3 — Starting Kit (Option A: Surgical Graft vs. Option B: Equivalent Tool — 0 Grafts Pure Human Run)**
- Confirmation calls `GameState.initialize_from_clinical_intake(origin, macro_school, use_option_a_graft, graft_choice_index)` which cleanly resets and seeds:
  - `GameState` (Origin, ExtractionBand, Macro-School Kinesis with its 3 Base Spells, starter Obols)
  - `BodyAnatomySystem` (0 non-baseline grafts if Option B chosen; 1 starter graft installed if Option A chosen)
  - `InventorySystem` (equipped starter `WeaponData`, starter Armor, Option B tool if chosen)
  - `MemoryChainManager` (30 initial Operational Memories + 6 Core Memories)
  - `MindViceManager` (clean baseline + starter graft corruption/dissociation if Option A chosen)
- Emits `character_confirmed(summary: Dictionary)` for seamless handoff to Sector 1 / Refuge or save initialization.

---

## 5. Verification Plan (Week 09A GUT Gate)

1. Headless resource import: `~/.local/bin/godot --headless --import --quit` (`0 SCRIPT ERROR`).
2. Existing GUT tests updated for Phase 2.5 enums (`ResonanceTag`, `MacroKinesisSchool`).
3. Five new dedicated unit test suites:
   - `tests/unit/test_memory_chain_manager.gd`
   - `tests/unit/test_anatomy_u_curve.gd`
   - `tests/unit/test_corruption_scars.gd`
   - `tests/unit/test_inventory_and_surgical_loot.gd`
   - `tests/unit/test_character_creation.gd` (exhaustive `5 Origins × 2 Kit Options × 6 Macro-Schools = 60` combinations verified!).
4. Full GUT execution: `100% PASS, 0 SCRIPT ERROR, 0 critical warnings`.
