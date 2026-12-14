# ARCHITECTURE.md — *Progetto Dimenticanza* (Godot 4)

> **Engine:** Godot 4.8-stable (GDScript, `gl_compatibility`)  
> **Resolution:** `640x360` native (`viewport` / `keep` / `integer` / `Nearest` / 2D pixel snap)  
> **Reference:** `docs/BIBLE_v1.1.md` & `AGENTS.md` (32 ADRs)

---

## 1. High-Level System Architecture

The project enforces strict separation between **Static Data (`.tres` / `.csv` / `.dialogue`)**, **Domain Logic & Autoloads (`src/`)**, and **Presentation / Scenes (`scenes/`)**.

```text
+------------------------------------------------------------------------------+
|                         PRESENTATION LAYER (scenes/)                         |
|  +--------------+  +---------------+  +---------------+  +----------------+  |
|  | scenes/hub/  |  | scenes/sectors|  | scenes/combat |  | scenes/ui/ &   |  |
|  | (The Gallery)|  | (5 Sectors)   |  | (Anatomical)  |  | meta_endings/  |  |
|  +------+-------+  +-------+-------+  +-------+-------+  +-------+--------+  |
+---------|------------------|------------------|------------------|-----------+
          | emits UI/input   | triggers         | reads intents    | renders
          | actions          | encounters       | & damage         | shaders/UI
          v                  v                  v                  v
+------------------------------------------------------------------------------+
|                        DOMAIN LOGIC LAYER (src/)                             |
|   src/exploration/    src/combat/    src/systems/    src/utils/              |
+------------------------------------+-----------------------------------------+
                                     | coordinates via typed signals
                                     v
+------------------------------------------------------------------------------+
|                       AUTOLOAD SINGLETONS (src/autoload/)                    |
|                                                                              |
|  +-----------------+   +-------------------+   +-------------------------+   |
|  |   GameState     |<->|  MindViceManager  |<->|     MetaSaveManager     |   |
|  | (Run & Flags)   |   | (3-Force Bar &    |   | (Dual-Layer user://     |   |
|  |                 |   |  Tag Buffers)     |   |  Saves + Eye Telemetry) |   |
|  +--------+--------+   +---------+---------+   +------------+------------+   |
|           |                      |                          |                |
|           v                      v                          v                |
|  +-----------------+   +-------------------+   +-------------------------+   |
|  | DialogueFilter  |   |   AudioManager    |   |   LocalizationManager   |   |
|  | (BBCode Decay & |   | (Mental Threshold |   | (English-First .csv/.po |   |
|  |  Gnostic Gate)  |   |  Distortion & SFX)|   |  & Dynamic Name Decay)  |   |
|  +-----------------+   +-------------------+   +-------------------------+   |
|                                                                              |
|  + External Plugin Autoload: DialogueManager (addons/dialogue_manager/)      |
+------------------------------------+-----------------------------------------+
                                     | loads immutable templates
                                     v
+------------------------------------------------------------------------------+
|                       DATA LAYER (src/data/ & data/)                         |
|  CoreMemoryData | KinesisData | AnatomicalPartData | EnemyData               |
|  ImplantData    | OriginData  | HubLocationData    | dialogue/translations/  |
+------------------------------------------------------------------------------+
```

---

## 2. Planned Autoload Singletons (6 Core Systems)

*(Registered progressively starting Week 02 under `src/autoload/` and `project.godot` `[autoload]`.)*

| # | Autoload Name | Script Path | Responsibility | Key Signals |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **`GameState`** | `res://src/autoload/game_state.gd` | Authoritative runtime state of the current run: selected `OriginData`, 6 `CoreMemoryData` statuses (intact/burned), unlocked Kinesis (max 2 per ADR-006), Extraction Band (max 1 per ADR-032), SNP implants, Obols, inventory, Sector progression (1–5), Black Pope scene counter (max 5), Beloved vignette states (1–3), infant Klotho sling flag. | `core_memory_burned`, `kinesis_awakened`, `obols_changed`, `sector_unlocked`, `story_flag_changed` |
| 2 | **`MindViceManager`** | `res://src/autoload/mind_vice_manager.gd` | Implements **The Mind Vice** (ADR-013): single 3-force bar (`corruption_level` / Somatic Dissociation from Left, `oblivion_cap` permanent from Right, central `lucidity` / `synaptic_stress` across 4 thresholds: *Lucid* 61–100%, *Cracked* 31–60%, *Fractured* 1–30%, *Collapse* 0%). Manages 6-Tag Experience Buffers, Synaptic Saturation, and Anhedonia penalties. | `vice_updated`, `threshold_changed`, `collapse_triggered`, `buffer_changed` |
| 3 | **`MetaSaveManager`** | `res://src/autoload/meta_save_manager.gd` | Manages **Dual-Layer Persistence** (ADR-028) and **Steam-Safe Meta-Horror** (ADR-020, ADR-026, ADR-030): diegetic Mnemonic Etcher saves in `user://saves/`, persistent meta-telemetry in `user://eye_telemetry.dat`, Stasis lock (`user://cella_cronostasi.eye`), True Vacuum state (`user://true_vacuum.state`), and *Beyond the Loom* (*Oltre la Tela*) sprite/letter export. | `save_etched`, `telemetry_updated`, `stasis_lock_detected`, `true_vacuum_detected` |
| 4 | **`DialogueFilter`** | `res://src/autoload/dialogue_filter.gd` | Middleware between `DialogueManager` and UI boxes. Dynamically mutates BBCode text based on `MindViceManager` & `GameState`: replaces forgotten Beloved/NPC names with `???` (`[AFFECTION]`), corrupts signage/menus into unreadable glyphs (`[KNOWLEDGE]`), injects overlapping Telepath voices, Oneirophage diary rewrites, Necromancer funerary echoes, or Druid threat/fear icons. | `filter_profile_changed` |
| 5 | **`AudioManager`** | `res://src/autoload/audio_manager.gd` | Manages music/ambience/SFX buses (`Master`, `Music`, `SFX`, `Ambience`), applies real-time low-pass/pitch/glitch audio effects at *Cracked* and *Fractured* sanity thresholds, and triggers infant Klotho audio cues on Overcast or low Lucidity. | `audio_distortion_changed` |
| 6 | **`LocalizationManager`** | `res://src/autoload/localization_manager.gd` | Enforces English-first (`en`) locale loading from `dialogue/translations/` (`.csv`/`.po`), handles runtime language switching, Greek transliteration consistency (`Atropos`, `Lakhesis`, `Klotho`), and pronoun substitution (`they/them` for Klotho). | `locale_changed` |

---

## 3. Data Layer — The 7 Custom `Resource` Schemas (`.tres`)

All gameplay definitions live in `src/data/*.gd` (`extends Resource`) and are instantiated as `.tres` files under `data/`.

| # | `class_name` | Script Path | Data Directory | Core Fields |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **`CoreMemoryData`** | `res://src/data/core_memory_data.gd` | `data/memories/` | `id: StringName`, `tag: MemoryTag`, `title_key: String`, `description_key: String`, `oblivion_penalty: float`, `hub_anhedonia_location: StringName`, `ui_decay_flags: Array[StringName]`, `is_beloved_anchor: bool` |
| 2 | **`KinesisData`** | `res://src/data/kinesis_data.gd` | `data/kinesis/` | `id: StringName`, `display_name_key: String`, `resonance_tag: MemoryTag`, `minor_ap_cost: int` (1), `heavy_ap_cost: int` (2), `buffer_cost: int`, `min_personal_ratio: float` (>= 0.01, ADR-003), `overcast_effect_id: StringName`, `dissonant_corruption_spike: float` |
| 3 | **`AnatomicalPartData`** | `res://src/data/anatomical_part_data.gd` | `data/enemies/` | `part_id: StringName`, `slot: BodySlot` (`HEAD`, `LEFT_ARM`, `RIGHT_ARM`, `TORSO`, `LEGS`), `max_hp: int`, `is_brain_critical: bool` (Intact Brain Rule, ADR-011), `resonance_weakness: MemoryTag`, `telegraphed_actions: Array[StringName]`, `break_effect: StringName` |
| 4 | **`EnemyData`** | `res://src/data/enemy_data.gd` | `data/enemies/` | `id: StringName`, `display_name_key: String`, `sector: int`, `extraction_band: ExtractionBand`, `starting_range: CombatRange` (`CLOSE`, `MID`, `FAR`), `parts: Array[AnatomicalPartData]`, `is_eternal: bool`, `has_corruption_collapse: bool`, `loot_obols: int` |
| 5 | **`ImplantData`** | `res://src/data/implant_data.gd` | `data/implants/` | `id: StringName`, `display_name_key: String`, `body_slot: BodySlot`, `somatic_dissociation_cost: float`, `obol_cost: int`, `combat_modifier_id: StringName`, `blocks_snc_tuning: bool`, `npc_coldness_delta: int` |
| 6 | **`OriginData`** | `res://src/data/origin_data.gd` | `data/origins/` | `id: StringName`, `display_name_key: String`, `extraction_band: ExtractionBand` (`NONE` for *The Shell*), `can_tune_extraction: bool`, `starting_weapon_id: StringName`, `beloved_archetype_key: String`, `act1_cover_faction: StringName`, `conclave_clue_key: String` |
| 7 | **`HubLocationData`** | `res://src/data/hub_location_data.gd` | `data/hub/` | `id: StringName`, `display_name_key: String`, `produced_tags: Array[MemoryTag]`, `obol_cost: int`, `saturation_cost: int`, `stress_relief: float`, `corruption_risk: float`, `anhedonia_linked_tag: MemoryTag`, `scene_path: String` |

---

## 4. Separation of Concerns (Data / Logic / UI)

1. **Data (`src/data/`, `data/`, `dialogue/`):** Pure immutable definitions and localized strings. Zero references to `SceneTree`, `Node`, or active Autoloads.
2. **Logic (`src/autoload/`, `src/combat/`, `src/exploration/`, `src/systems/`):** Pure deterministic state machines and calculators. Every domain rule (Mind Vice math, 99% exo-memory cap, 2 AP + Break Refund, Intact Brain extraction check) MUST be unit-testable in headless GUT without rendering a GUI.
3. **Presentation & UI (`scenes/`, `assets/`):** Thin Godot node trees that subscribe to Autoload/Controller signals, play animations/shaders (`assets/shaders/`), and forward player input back to controllers. UI NEVER mutates `GameState` or `MindViceManager` directly.

---

## 5. Dual-Layer Persistence & Meta-Horror Sandbox (`user://`)

All file I/O is strictly confined to Godot's `user://` directory (Linux: `~/.local/share/godot/app_userdata/Progetto Dimenticanza/`).

```text
user://
├── saves/                          <-- LAYER 1: DIEGETIC SAVES (Mnemonic Etchers)
│   ├── slot_01.sav                 (Run state, Sector, Mind Vice, Core Memories, Inventory)
│   ├── slot_02.sav
│   └── slot_03.sav
│
├── eye_telemetry.dat               <-- LAYER 2: PERSISTENT META-TELEMETRY (The Eye)
│                                       Survives normal reloads/deletes of saves/.
│                                       Logs: death_count, reload_count, forced_quit_count
│                                       (Alt+F4 / unclean exit flag), false_vacuum_instability.
│
├── cella_cronostasi.eye            <-- META-ENDING 5: STASIS PRISON LOCK
│                                       Written by Lakhesis; traps boot flow until deleted/edited
│                                       by The Observer or coerced pact is accepted.
│
├── true_vacuum.state               <-- META-ENDING 7: BLACK POPE VICTORY (Steam-Safe)
│                                       Clears user://saves/ and writes `ENERGY=0`.
│                                       Boot enters absolute black void until fluctuation forced.
│
└── beyond_the_loom/                <-- META-ENDING 6: WORMHOLE ESCAPE (Sandboxed Output)
    ├── Atropos.png                     Exported character sprites & farewell letter (.txt).
    ├── Lakhesis.png                    Title screen reacts if The Observer moves or deletes
    ├── Klotho.png                      any of these .png files.
    └── letter_to_the_observer.txt
```

### Unclean Exit (`Alt+F4`) Detection Design
- On boot, `MetaSaveManager` inspects a lightweight `session_active` flag in `user://eye_telemetry.dat`.
- If `session_active == true` from a previous run, the previous session ended abruptly without going through `NOTIFICATION_WM_CLOSE_REQUEST` clean shutdown → increments `forced_quit_count` and increases False Vacuum instability (feeding The Eye's Local Pruning detection in Act III).
- On clean exit, `session_active` is flushed to `false`.
