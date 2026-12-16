# SPEC_WEEK09B_RUNTIME_INTEGRATION — Phase 3 / Week 09B Deep Runtime Integration

> **Status:** Approved for Implementation (`feat/week-09`, Milestone 1 — Week 09B)  
> **SSOT Authority:** `docs/design/CATALOG_KINESIS.md`, `CATALOG_CORRUPTION_LOBES.md`, `CATALOG_ANATOMY_GRAFTS.md`, `CATALOG_MEMORIES_ORIGINS.md`, `CATALOG_ITEMS_WEAPONS.md`, `CATALOG_BESTIARY_INTERACTABLES.md`

---

## 1. Pre-Awakening Prologue Flag (`GameState`)

- `GameState.is_kinesis_awakened: bool` starts `false` after `initialize_from_clinical_intake(...)`.
- The chosen `MacroKinesisSchool` and its 3 Base Spells are stored on `GameState.unlocked_kinesis`, but sealed against casting in `CombatManager`, `CombatScene`, and `WorldInteractable` until `GameState.awaken_kinesis()` is invoked.
- `GameState.awaken_kinesis() -> bool` transitions `is_kinesis_awakened` from `false` to `true`, emits `kinesis_awakened(macro_school)`, and sets narrative flag `&"kinesis_awakened"`.

---

## 2. Dynamic Operational Memory Acquisition (`MemoryChainManager`)

- Beyond the 30 initial Operational Memories, `MemoryChainManager` exposes:
  - `unlock_operational_memory(memory_id, title_key, category, masked_entities, masked_domains, is_strong_experience) -> bool`
  - `register_strong_experience(experience_id, title_key, description_key) -> bool`
  - Automatic runtime hooks:
    - `try_unlock_for_item(item: ItemData)` (called by `InventorySystem` on first equip/pickup of uncovered items)
    - `try_unlock_for_graft(graft_id: StringName, graft_name: String)` (called by `InventorySystem` / `BodyAnatomySystem`)
    - `try_unlock_for_enemy(enemy: EnemyData)` (called by `CombatManager.start_combat` for uncovered species)
    - `try_unlock_for_lore(lore_id: StringName, title_key: String)` (called by `WorldInteractable`)
- **Irreversibility Invariant:** A concept generates an Operational Memory **at most once per run**. If an Operational Memory with that `memory_id` or covering that entity already exists — including when `is_burned == true` — re-unlocking is strictly rejected (`false`) and the burned memory can NEVER be restored.

---

## 3. Combat, Equipment, Memory Economy & Surgical Loot (`CombatManager`, `CombatScene`)

- **Pre-Awakening Lock:** If `not GameState.is_kinesis_awakened`, all Kinesis spell casts and Overcasts fail cleanly (`"Kinesis remains sealed"`), and `CombatScene` displays the Kinesis/Overcast dock buttons as sealed/disabled.
- **Equipment-Driven Combat:** Physical attacks read `InventorySystem.equipped_weapon` (`base_damage`, `sever_multiplier`, `accuracy_modifier`, `armor_penetration`, `valid_distances`, `can_incinerate_corpse`); player defense reads `InventorySystem.get_total_equipment_dr()` + `BodyAnatomySystem.get_total_damage_reduction()`; consumables execute via `InventorySystem.consume_registered_item()` when registered (preserving fallback for legacy item IDs).
- **Kinesis Casting via `MemoryChainManager` (Exo-Memorie Facoltative):**
  - `perform_kinesis_spell(kinesis, spell, target_slot, chosen_op_memory_ids, use_parasite, prefer_hybrid_exo)` enforces `MemoryChainManager.pay_cast_cost(...)`:
    - **Extraction Paths (`BETA_GAMMA`, `THETA_DELTA`, `POST_MORTEM`, `LIMBIC_PREVERBAL`):**
      - *Hybrid Mode* (`prefer_hybrid_exo == true` & matching Exo `>= 1`): `1 Operational Memory` (or `1 Parasite`) + `1 matching Exo-Memory`.
      - *Pure Personal Mode* (`prefer_hybrid_exo == false` or `0` matching Exo): **`2 Operational Memories`** (1 AP) or **`3 Operational Memories`** (2 AP), `0` Exo-Memories required.
    - **Inextractor (`NONE`):** Specialized reduced pure personal cost: **`1 Operational Memory`** (1 AP) or **`2 Operational Memories`** (2 AP); cannot use Exo-Memories or Parasites.
  - `perform_overcast(memory, kinesis, target_slot)`: `0 AP`, `Sure-Hit`, ignores Guard/armor, `x2` damage & sever, burns Core Memory permanently, raises `cap_dimenticanza` & `false_vacuum_instability`.
  - `perform_vicarious_overcast(kinesis, target_slot)`: `0 AP`, `Sure-Hit`, ignores Guard/armor, `x2` damage & sever, burns `40.0` `assimilated_exo_memories` (`-12% Sense of Self`, `+10% Corruption`). Below `25% Sense of Self` (*Ego Dissolto*), Overcast modal masks Core vs Assimilated entries identically.
- **Surgical Excision on Victory:** `_complete_victory()` evaluates `SurgicalLootSystem.evaluate_enemy_excision(...)` using `InventorySystem.get_excision_clean_threshold()`, stores `last_excision_loot`, deposits clean grafts and damaged materials into `InventorySystem`, and emits `surgical_loot_harvested(loot)`.
- **Amnesia Masking (`???`):** `CombatManager` & `CombatScene` mask enemy names, combat odds (`op_combat_odds`), enemy vitals (`op_enemy_vitals`), obols (`op_currency_oboli`), and weapon/item names via `MemoryChainManager`.

---

## 4. Dual-Mode Extraction: Tactical Induction vs. Forced Tuning (`ExtractionSystem`)

- `ExtractionMode`: `TACTICAL_INDUCTION`, `FORCED_TUNING`.
- **Tactical Induction:** Detects dominant emotional Tag from target state (bleeding/wounded → `PASSION`, prone/trapped → `SPACE`, incapacitated/stasis → `TIME`, analyzed/weakness-struck → `KNOWLEDGE`, vulnerable/beloved-linked → `AFFECTION`, deprived/empty → `VOID`, falling back to `enemy.exo_memory_tag`): `100%` yield, standard Corruption.
- **Forced Tuning (*Sintonizzazione Forzata*):** Forces extraction of the player's own Macro-School `ResonanceTag`:
  - `-25%` yield (`floor(base_yield * 0.75)`), `+4.0` extra Corruption, `+8.0` Synaptic Stress.
  - Emits `forced_tuning_executed(target_tag, shredded_fragments)` for crimson gore vignette + shredded memory fragments log.
  - Marks victim brain as **irreversibly destroyed** (`enemy_brain_shredded = true`, setting `HEAD` brain-housing destroyed / un-reextractable / un-revivable).

---

## 5. Reactive World Exploration (`WorldInteractable`)

- `try_apply_kinesis_spell(spell: KinesisSpellData, rank: int = 1, chosen_op_memory_id: StringName = &"") -> Dictionary`:
  - Blocked if `not GameState.is_kinesis_awakened`.
  - Matches any `tag` in `spell.world_tags` against `data.reactive_world_tags` and verifies `rank >= min_rank`.
  - Applies out-of-combat cost (halved at Rank 2, silent/reduced side-effects at Rank 3; burns Operational Memory or adds Synaptic Stress/Corruption when specified).
  - Executes the 5 outcome categories (`GOOD_MINOR`, `GOOD_MAJOR`, `NEUTRAL`, `BAD_IMMEDIATE`, `BAD_DELAYED`) and grants lore Operational Memories when `grants_lore_memory_id` is present.

---

## 6. UI Horror Director & Dialogue Filter (`UICorruptionDirector`, `DialogueFilter`)

- `UICorruptionDirector` (autoload in `project.godot`):
  - Data-driven profiles for all **5 Extraction Paths** (`LIMBIC_PREVERBAL` Druid, `POST_MORTEM` Necromancer, `THETA_DELTA` Oneirophage, `BETA_GAMMA` Telepath, `NONE` Inextractor) across:
    - `Band 0` (`0–49%`): Clean UI
    - `Band 1` (`50–74%` *Mutato*): Path-specific labels, palette accents, phantom flavor hints
    - `Band 2` (`75–100%` *Sovrascritto*): Intense path-specific horror overlays (`CAMPIONE — CADAVERE AMBULANTE`, `[CARNE CALDA]`, phantom buttons, `[ti sta mentendo]`, `██████` clinical redactions) while guaranteeing every essential button remains clickable at `1280x720`.
- `DialogueFilter`:
  - Aligned to the 4 clinical Corruption stages (`25% / 50% / 75%`), integrates `MemoryChainManager` `"???"` masking, and adds **Inextractor (`NONE`) clinical redaction** replacing emotive words with `██████` at `>= 50%` / `>= 75%`.

---

## 7. Persistence JSON v2 (`MetaSaveManager`)

- Save schema `version = 2` inside `user://saves/slot_N.json` persists:
  - `is_kinesis_awakened`, `selected_macro_school`, `origin_id`, `unlocked_kinesis` IDs & `spell_ranks`
  - `memory_chain`: full state of all Operational Memories (initial 30 + dynamic discoveries + `is_burned` flags), `parasite_memories`, 6 Core Memories
  - `mind_vice`: `cap_dimenticanza`, `corruption_floor` (Threshold Scars), `livello_corruzione`, `dissociazione_somatica`, `stress_sinaptico`
  - `inventory`: equipped weapon/armor/relics, consumables, tools, ammo, surgical materials, harvested grafts, `hepatic_toxicity`, `stomach_load`, `lung_contamination`
  - `anatomy`: all non-baseline installed grafts (including 6-segment regional slots & 6 cortical SNC slots), `lobes` upgrade levels, `extraction_graft_tier`, `assimilated_exo_memories`, `permanent_self_erosion`
- Layer 2 `user://eye_telemetry.dat` remains strictly separate and persistent across reloads.
