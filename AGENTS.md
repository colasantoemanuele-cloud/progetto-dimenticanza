# AGENTS.md — Operational Contract & Design Registry

> **Project:** *Progetto Dimenticanza* (Godot 4 — Bio-Punk Gothic Survival Horror RPG)  
> **Single Source of Truth:** `docs/BIBLE_v1.1.md`  
> **Operating Model:** Solo Creative & Narrative Director + Agentic AI (Spec-Driven Development)

---

## 1. Operational Contract

- **Creative & Narrative Director (Human):** Owns creative vision, narrative direction, design trade-offs, and weekly `Go/No-Go` gates. Writes zero code and configures zero Godot nodes manually.
- **Principal Godot 4 Engineer & Technical Architect (AI):** Owns 100% of environment setup, technical specifications (`docs/specs/`), GDScript code, `.tscn`/`.tres` generation, shaders, headless GUT verification, Git hygiene, and weekly verification artifacts.
- **Workflow Loop (Per Week / Feature):**
  1. Author or verify formal spec in `docs/specs/SPEC_<TOPIC>.md`.
  2. Implement on a dedicated branch `feat/week-XX` with atomic commits.
  3. Run Godot headless import + full GUT test suite (`0 SCRIPT ERROR`, `0` critical warnings, `100% PASS`).
  4. Produce a clear Verification Artifact with KPI table and wait for explicit **Go/No-Go** before merging into `main`.

---

## 2. GDScript & Asset Conventions (Godot 4.8+)

1. **English-First Everything:**
   - Directories, filenames, `class_name`, variables, functions, enums, signals, and localization keys MUST be in English (`snake_case` for files/vars/funcs, `PascalCase` for classes/nodes/enums, `SCREAMING_SNAKE_CASE` for constants and enum members).
2. **Strict Static Typing:**
   - Every variable, parameter, and return value MUST declare an explicit type (e.g., `var oblivion_cap: float = 0.0`, `func apply_stress(amount: int) -> void:`, `var tags: Array[StringName] = []`).
   - Avoid untyped `Variant` unless strictly required by Godot engine APIs.
3. **Class Structure & Decoupling:**
   - Define `class_name` on all custom `Resource` schemas (`src/data/`) and reusable system classes (`src/systems/`, `src/combat/`, `src/exploration/`).
   - Follow **"Call Down, Signal Up"**: parent nodes/controllers call child methods; children emit typed signals (`signal memory_sacrificed(memory_id: StringName, tag: StringName)`).
   - No circular dependencies between Autoload singletons.
4. **Data-Driven Design:**
   - Balance data, origins, core memories, kineses, enemies, anatomical parts, implants, and hub locations live in `.tres` resources under `data/`, NEVER hardcoded inside scene scripts.
   - Dialogue lives in `.dialogue` files (Dialogue Manager) with translation keys stored in `dialogue/translations/` (`.csv`/`.po`).
5. **Rendering & Pixel-Art Standards:**
   - Native resolution: `640x360` (`viewport` stretch, `keep` aspect, `integer` scale, `Nearest` texture filter, 2D transform & vertex pixel snapping enabled, `gl_compatibility` renderer).
6. **Zero Debug Noise:**
   - No leftover raw `print()` calls in production scripts; use structured debug logging or test assertions.

---

## 3. Git & Headless CI Workflow

- **Branches:**
  - `main`: Always green, verified, director-approved baseline. Never commit unfinished work directly to `main`.
  - `feat/week-XX`: Weekly feature branch created from `main`. Merged only after Director `Go/No-Go`.
- **Commit Format (Conventional Commits):**
  - `feat(scope): ...`, `fix(scope): ...`, `docs(scope): ...`, `test(scope): ...`, `chore(scope): ...`, `refactor(scope): ...`.
  - Keep commits atomic and logically grouped.
- **Headless CLI Commands (Linux / Parrot OS):**
  - Godot binary path: `~/.local/bin/godot` (`4.8.stable.official.6b1d9928d`, standard GDScript x86_64).
  - Headless resource import:
    ```bash
    ~/.local/bin/godot --headless --import --quit
    ```
  - Headless GUT test runner (mandatory before any task closure):
    ```bash
    ~/.local/bin/godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
    ```

---

## 4. Complete Design ADR Registry (`ADR-001` → `ADR-032`)

All 32 Architectural & Design Decisions locked in `docs/BIBLE_v1.1.md`:

| ADR ID | Title / Decision Summary | Status | Architectural Impact |
| :--- | :--- | :--- | :--- |
| **ADR-001** | **Irreversibility of Oblivion:** Lost Core Memories are permanent with no casual recovery. | Locked | `MindViceManager.oblivion_cap` is strictly monotonic (only increases per run). |
| **ADR-002** | **Compact Survival Horror RPG (not Roguelike):** Structured campaign inspired by *Look Outside* / *Fear & Hunger*, no memory reset on death. | Locked | Persistent sector progression + diegetic Mnemonic Etcher saves (`user://saves/`). |
| **ADR-003** | **99% Exo-Memory Rule:** Extracted exo-memories cover up to 99%, never 100%, of a spell's cost; personal memory share is always mandatory. | Locked | Spell cost solver enforces minimum personal Buffer/Core cost `> 0`. |
| **ADR-004** | **No Technopaths or Psychometrists:** Excluded from playable classes to prevent "clean" or infinite extraction loops. | Locked | Exactly 4 Extraction Paths (`Telepath`, `Oneirophage`, `Necromancer`, `Druid`) + `The Shell` (`None`). |
| **ADR-005** | **Organoid Intelligence & Mycopathy as Niche NPC/Boss Horrors:** Experimental lab horrors rather than playable systems. | Locked | Contained in Sector 2/3 encounters, Hub illegal simulations, and enemy data. |
| **ADR-006** | **Mortal SNC Limit:** Max 1 Extraction Path + max 2 Kineses for human protagonists (only Bosses/Abominations break this). | Locked | `GameState` enforces `max_extractions = 1`, `max_kineses = 2`. |
| **ADR-007** | ***(Superseded by Phase 2.5 Content Lock)*** — Former Genokinesis-only rule replaced by the **6 Playable Macro-Schools** in `CATALOG_KINESIS.md` (`BIOKINESIS`, `ATMOKINESIS`, `SPACEKINESIS`, `CHRONOKINESIS`, `MATERIOKINESIS`, `VOIDKINESIS`); *Genocineta* is now an Oneirophage Tier-1/Tier-2 specialization of `BIOKINESIS`. | Superseded (Phase 2.5) | `GameEnums.MacroKinesisSchool` & `SpecializationData` (`src/data/`). |
| **ADR-008** | ***(Superseded by Phase 2.5 Content Lock)*** — **Chronokinesis (`[TIME]`)** is now one of the 6 playable Macro-Schools for the protagonist (`CATALOG_KINESIS.md`), while The Eye retains unique meta-timeline & boss-only Chronokinesis authority (`[EPOCHS]`, Stasis Prisons, `cella_cronostasi.eye`). | Superseded (Phase 2.5) | Playable `CHRONOKINESIS` in `GameEnums.MacroKinesisSchool`; Eye meta-authority in `MetaSaveManager`. |
| **ADR-009** | ***(Superseded by Phase 2.5 Content Lock)*** — **6-Tag Resonance Table (Phase 2.5):** `[AFFECTION]` (Biokinesis), `[PASSION]` (Atmokinesis), `[SPACE]` (Spacekinesis), `[TIME]` (Chronokinesis), `[KNOWLEDGE]` (Materiokinesis), `[VOID]` (Voidkinesis). Standard cast consumes `1 Operational Memory + 1 Exo-Memory`; Overcast burns 1 Core Memory (or 40 Assimilated Exo-Memories for Vicarious Overcast). | Superseded (Phase 2.5) | `GameEnums.ResonanceTag`, `MemoryChainManager`, `CoreMemoryData`, `OperationalMemoryData`. |
| **ADR-010** | **Turn-Based Frontal Anatomical Combat & 3-State Range:** Targetable Head/Arms/Torso/Legs + Close/Mid/Far distance. | Locked | `AnatomicalPartData` + `EnemyData` + frontal combat state machine (`src/combat/`). |
| **ADR-011** | **Viable Physical Path (SNP/Cyborg) & Intact Brain Rule:** Full run completable without magic; destroying head/incinerating corpse blocks extraction. | Locked | `ImplantData` adds Somatic Dissociation; extraction checks `head_intact` and target state. |
| **ADR-012** | *(Superseded by ADR-023)* — Former duo combat concept permanently retired. | Superseded | Replaced completely by ADR-023 (100% Solo Combat). |
| **ADR-013** | **The Mind Vice (Single 3-Force Bar):** Corruption/Somatic Dissociation advances from left, Oblivion (`cap`) from right, squeezing central Lucidity (`synaptic_stress`) across 4 thresholds (*Lucid*, *Cracked*, *Fractured*, *Collapse*). | Locked | Central state model in `MindViceManager`; drives lying UI/intents at *Fractured* (1–30%). |
| **ADR-014** | ***(Expanded in Week 10 Content Lock)*** — **Hub of Experiences (*La Galleria* — 3 Zones, 60 Data-Driven Locations):** 20 Midcity + 20 Upper Quarter + 20 Slums (`HubLocationData` `.tres`), Balance of Terror customs/ambushes, Legal Experiences (rapid habituation) vs. 7 Deadly Sins (high memory yield + real trauma/toxicity/enmity risks), Secret Abattoir + non-lethal Capture/Escape, 4 City Phases & 5 Civil War Outcomes. **Zero Mnemonic Simulators** (`archive_sim.tscn` forbidden) and **Roaming Black Pope** (`mentor_sanctuary.tscn` forbidden). | Locked (W10) | `CATALOG_CITY_GALLERIA.md`, `HubLocationData`, `HubEconomyManager`, `PapaNeroRoamer`, `CivilWarManager`. |
| **ADR-015** | **Top-Down 2D Exploration + Frontal Combat:** Distinct perspective split between claustrophobic exploration and anatomical battles. | Locked | Separate scene trees under `scenes/sectors/`, `scenes/hub/`, and `scenes/combat/`. |
| **ADR-016** | **Grim Pixel Art with 2D Lights & GLSL Shaders on Godot 4:** High-contrast dark pixel art enhanced by dynamic 2D lighting and corruption/oblivion shaders. | Locked | `assets/shaders/`, crisp integer-scaled `640x360` viewport in `project.godot`. |
| **ADR-017** | **Bio-Punk Gothic Aesthetic & Black Market of Carriers:** Decaying cathedrals, brass, cables, brutal surgery, Obols currency, live Carriers farmed for emotional density. | Locked | Drives art direction, Hub economy, and illegal Back Alley extraction mechanics. |
| **ADR-018** | ***(Superseded by Phase 2.5 Content Lock)*** — **Direct Clinical Intake (*Cartella Clinica di Ingresso*) & 5 Origins:** No psychological questionnaire; the player directly selects (1) Origin / Extraction Path (5), (2) Macro-Kinesis School (6), and (3) Starting Kit (**Option A: Surgical Graft** vs **Option B: Equivalent Tool — 0-Graft Pure Human Run**), starting with 30 Operational Memories and 6 Core Memories (`CATALOG_MEMORIES_ORIGINS.md`). | Superseded (Phase 2.5) | `OriginData` `.tres`, `scenes/ui/character_creation.tscn`, `MemoryChainManager`. |
| **ADR-019** | **Secrecy of the Eternals, 6 Conclave Factions & Corruption Vulnerability:** Unknown to the world until Act II; Eternals never forget naturally but remain vulnerable to Corruption (reset only via rebirth). | Locked | Lore/dialogue state flags; boss Corruption-overload mechanic. |
| **ADR-020** | **The Eye, 4 Uses of Chronokinesis & Gnostic Meta-Horror:** Rebirth prediction, Local Prunings (*déjà vu*), Stasis Prisons, Rotating Suicide-Resets; meta-horror file manipulation in strict gnostic tone (zero gamer jargon). | Locked | `MetaSaveManager` + `DialogueFilter` gnostic lexicon enforcement. |
| **ADR-021** | **Triad of The Eye as the Three Fates:** `Atropos` (woman — Past/Rewind), `Lakhesis` (man — Present/Stasis), `Klotho` (non-binary `they/them` — Future/Acceleration). | Locked | Greek transliteration across all locales; pronoun-aware localization templates. |
| **ADR-022** | **International Target (English-First / Multilingual):** Built for global Steam audience from day zero with `.csv`/`.po` localization and Greek transliteration. | Locked | `locale/fallback="en"` in `project.godot`; `LocalizationManager` autoload. |
| **ADR-023** | **100% Solo Combat (Duo Removed):** Maximum horror isolation and clean tactical scope; protagonist always fights alone. | Locked | Single player actor in `src/combat/`; supersedes ADR-012. |
| **ADR-024** | **50/50 Society (*BioShock* Effect) & Deadly Wasteland:** Half Kinesis users, half Cyborgs; unrendered simulation border masquerades as deadly wasteland until Act III. | Locked | Worldbuilding, NPC visual reactivity to Cyborg/Corruption states, Sector 5 reveal. |
| **ADR-025** | **Infant Klotho, Clinic Ambush & Tragic Boss Fight (*Asgore*-style):** Beloved dies saving newborn Klotho at end of Act II; tragic Act III climax battle against Atropos & Lakhesis with lethal, Stasis capture, or alliance outcomes. | Locked | Narrative milestones in `GameState`; multi-outcome boss state machine in Sector 4. |
| **ADR-026** | **The Hand, The Black Pope & False Vacuum Physics:** Secret faction (Elitists + Hedonists, 2 mini-bosses in Sector 5); Black Pope mentor (strict 5-scene budget) triggers *True Vacuum* (`user://true_vacuum.state`, Steam-safe). | Locked | Sector 5 climax architecture; Steam-safe `true_vacuum.state` (`ENERGY=0`) handler in `MetaSaveManager`. |
| **ADR-027** | **Solo Action Economy (v2 — W08-B):** 2 fixed AP/turn, zero explicit telegraphed intents, zero numerical limb HP (descriptive anatomical states only; Fractured UI hallucinates states & limb names below 30% Lucidity), Multi-Spell Grimoire (3–4 spells per Kinesis), 0 AP Overcast, +1 AP Break Refund (max 1/turn on limb mutilation/severing OR Resonance weakness). | Locked | Core combat turn loop, `KinesisSpellData` grimoire, modular `EnemyAnatomicalRig`, and direct sprite aiming UI in `src/combat/`. |
| **ADR-028** | **Mnemonic Etchers (Dual-Layer Save System):** Unlockable diegetic clinical chairs in the 5 sectors (`user://saves/`) + persistent meta-telemetry (`user://eye_telemetry.dat`) tracking deaths, reloads, and forced quits (`Alt+F4`). | Locked | Dual-layer persistence architecture in `MetaSaveManager`. |
| **ADR-029** | **Definitive Tech Stack:** `640x360` native pixel art, Zero XP, Visible Map Enemies, Dialogue Manager + `.csv`/`.po` localization on Godot 4. | Locked | Enforced in `project.godot`, `addons/dialogue_manager/`, and `SPEC_CORE_ARCH.md`. |
| **ADR-030** | **Hard-Coded Eternal Curse, Lakhesis Stasis Trigger & Zero Free Refuge Heals:** Eternals' curse is an engine-level simulation rule; Lakhesis triggers `cella_cronostasi.eye` as a desperate move; `mid_refuge` (*Il Rifugio*) provides Mnemonic Etcher saves, storage, and Beloved vignettes with strictly **zero free HP or Lucidity recovery**. | Locked | Ending 4 (*Unmasking*) logic, Ending 5 (`cella_cronostasi.eye`) trigger, `mid_refuge` rules in `HubEconomyManager`. |
| **ADR-031** | **Narrative Seal:** Infant Klotho's biological limits (no speech/tuning/Chronokinesis), *Wormhole* spell & The Eye's social vs. physical instability misunderstanding, Oneirophage child's desperate sacrifice from life-support, and 3 mandatory emotional vignettes for the Beloved Person. | Locked | Dialogue & event flags in Acts I–III (`Daily Detail`, `The Crack`, `The Last Promise`). |
| **ADR-032** | ***(Superseded by Phase 2.5 Content Lock + Week 09B)*** — **Direct Character Creation, Zero Questionnaire, Zero Mandatory Starting Grafts & Pre-Awakening Prologue:** Removes psychological questionnaire and mandatory Shell implants. The player directly chooses their Macro-Kinesis School during Clinical Intake (`character_creation.tscn`), starting sealed (`GameState.is_kinesis_awakened = false`) for a brief physical/tool/graft prologue until `GameState.awaken_kinesis()` unlocks the 3 Base Spells. Single-Band Surgical Extraction remains irreversible and blocked for the Inextractor (*Il Paziente Zero*), who pays casts purely with Operational Memories and supports a 0-Graft Pure Human Run alongside all 4 Extraction Origins (`CATALOG_MEMORIES_ORIGINS.md`). | Superseded (Phase 2.5 / W09B) | `OriginData`, `CharacterCreationUI`, `GameState.is_kinesis_awakened`, `GameState.awaken_kinesis()`, `MemoryChainManager`. |
| **ADR-033** | **5-Layer Modular Organism & Asymmetric Brain Lobes:** Protagonist anatomy consists of 5 inspectable, modifiable layers (`SKIN`, `MUSCLES`, `ORGANS`, `BONES`, `NERVOUS_SYSTEM` split into `SNP` & `SNC`) plus 5 functional brain lobes (`FRONTAL_IDENTITY`, `LANGUAGE_BROCA_WERNICKE`, `TEMPORAL_HIPPOCAMPUS`, `PARIETAL_OCCIPITAL_SENSES`, `LIMBIC_INSTINCT`) with asymmetric corruption trade-offs per Extraction Band. | Locked | `BodyModificationData`, `BrainLobeData`, `BodyAnatomySystem`, interactive `StatusMenu` Anatomical Inspector. |
| **ADR-034** | **Exo-Memory Assimilation (*False Self*):** Extends ADR-003 (99% Rule): when total Exo-Memories critically outweigh intact personal memories, the Hippocampus assimilates Exo-Memories as false self-memories (`assimilated_exo_memories`) that can cover personal spell costs at the expense of permanent `sense_of_self` erosion and Corruption spikes. | Locked | `BodyAnatomySystem.process_exo_assimilation()`, `ExtractionSystem`, `CombatManager`, visual body-horror corruption across all 5 layers. |
