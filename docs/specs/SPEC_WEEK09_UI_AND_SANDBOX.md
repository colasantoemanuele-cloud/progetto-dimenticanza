# SPEC_WEEK09_UI_AND_SANDBOX — Phase 3 / Milestone 3 Core UI, Surgical Table & Playable Sandbox

> **Status:** Approved for Implementation (`feat/week-09`, Milestone 3)  
> **Scope Fence:** Strictly engineering/systemic UI & Playtest Sandbox — NO Week 10 Hub *La Galleria* or narrative Sectors 1–5.

---

## 1. Updated `StatusMenu` (`src/ui/status_menu.gd`)

- **ANATOMY Tab (Strictly Read-Only — zero install/upgrade buttons):**
  - Displays the **6 Modular Segments** (`HEAD`, `TORSO`, `LEFT_ARM`, `RIGHT_ARM`, `LEFT_LEG`, `RIGHT_LEG`) on `SKIN`, `MUSCLES`, `BONES`, and `NERVOUS_SNP`.
  - Displays the **6 Organs** with `"???"` telemetry masking if `op_self_organs` is burned, plus Hepatic Toxicity / Stomach / Lung load.
  - Displays the **6 SNC Lobes** with Boosted/Atrophied indicator, Rank-3 atrophy lock warning, and installed Cortical SNC Graft.
  - Displays a **U-Curve Status Panel** summarizing points per `GraftType`, active Zone (`ZERO_GRAFTS`, `SAFE_ZONE`, `SATURATION_GRADE_1`, `SATURATION_GRADE_2`, `APOTHEOSIS`), class synergy bonus, and Apotheosis title.
- **MEMORIES Tab:**
  - Displays the **6 Core Memories** + **30+ Operational Memories** (grouped by Initial, Discovered, Strong Experience, Burned `???`).
  - Displays **Exo-Memories** by Tag with interactive **`Convert 2 -> 1 Parasite`** buttons for non-matching Tags (disabled for Inextractor `NONE`) and Parasite Memory counter.

---

## 2. Combat Operational Memory Sacrifice Picker (`src/combat/combat_scene.gd`)

- When casting a Kinesis spell in an intake run (`clinical_intake_completed == true`), opens an inline modal listing intact Operational Memories (and `"Use Parasite Memory"` when available and not Inextractor).
- Supports selecting 1 Operational Memory (Standard / 1 AP Inextractor) or 2 Operational Memories (2 AP Inextractor) before targeting a limb.
- Adds a **Forced Tuning** button in the Extract flow alongside **Tactical Induction**.

---

## 3. Surgical Table UI (`scenes/ui/surgical_table_ui.tscn` + `src/ui/surgical_table_ui.gd`)

- `1280x720` gothic-clinical surgical interface with 3 tabs:
  1. **Install Grafts:** Installs harvested or catalog grafts globally (`1.5 pts`) or per single modular segment (`0.25 pts` on `HEAD/TORSO/L_ARM/R_ARM/L_LEG/R_LEG`), or on Face/Hands/Feet/Organs/Cortical SNC Lobes, with live **U-Curve & Cost Preview** before confirmation.
  2. **Cerebral Lobes (`Rank 0 -> 3`):** Upgrades lobes respecting Obols and atrophy Rank-3 lock (`>= 50%` Corruption).
  3. **Kinesis Spells (`Rank 1 -> 3`):** Upgrades unlocked spells respecting Frontal integrity (`>= 50%`) and pertinent Lobe `Rank >= 2`, keeping `AP` strictly invariant.

---

## 4. Integrated Playtest Sandbox (`scenes/vertical_slice/vs_week09_sandbox.tscn`)

- Reachable directly from `scenes/ui/character_creation.tscn` on confirmation (or launched standalone with automatic fallback intake).
- Contains all 6 playtest stations in one `1280x720` clinical arena:
  1. **Awaken Kinesis Trigger** (*Prologue Physical-Only -> Awakened Kinesis*)
  2. **Surgical Table** (opens `SurgicalTableUI`)
  3. **Mnemonic Etcher** (Save/Load JSON v2 slot 1)
  4. **2 Real SSOT Enemies** (`data/enemies/ssot/enemy_rat.tres`, `data/enemies/ssot/enemy_guard.tres`)
  5. **1 Unseen Lore Ledger** (unlocks a new Operational Memory live)
  6. **4 Reactive `WorldInteractable`s** (`int_bio_01_organic_membrane.tres`, `int_atmo_01_power_panel.tres`, `int_space_02_steel_chains.tres`, `int_void_01_invisible_threshold.tres`)
