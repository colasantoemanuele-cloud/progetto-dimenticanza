# SPEC_ANATOMY_BRAIN.md — HD UI Architecture, 5-Tab Character Menu & 5-Layer Modular Organism (ADR-033, ADR-034)

> **Spec ID:** `SPEC-W08F-ANATOMY-BRAIN-HD`  
> **Phase:** Phase 2 — Week 08-F (HD 1280x720 Crisp UI, 5-Tab Character Menu & Read-Only Anatomical Inspector)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-003`, `ADR-006`, `ADR-013`, `ADR-016`, `ADR-022`, `ADR-029`, `ADR-032`, `ADR-033`, `ADR-034`

---

## 1. Objective & Display Architecture (HD UI + Crisp 2x Pixel Art World)

- **Native UI Viewport (`project.godot`):** `1280x720` with `display/window/stretch/mode = "canvas_items"`, `aspect = "keep"`, `default_texture_filter = 0` (`Nearest`), and 2D pixel snapping enabled.
- **Exploration World (`2.0x` Pixel-Perfect Zoom):** Top-down exploration scenes (`vs_hub_refuge.tscn`, `vs_sector1_corridor.tscn`, `graybox_room.tscn`) render `640x360` world space through `Camera2D` with `zoom = Vector2(2.0, 2.0)` so pixel art stays razor-sharp at 2x integer scale while all `CanvasLayer` UI (Character Menu, Dialogue Balloon, Combat UI) renders crisp native `1280x720` typography (`13px–22px`).
- **Centralized Gothic Theme (`assets/ui/theme_dimenticanza.tres`):** Obsidian `#0e0d15`, Panels `#15131f`, Brass `#9c7e44`, High-contrast Ivory `#f0e7d5`, Secondary `#b8ae9c`, `WORD_SMART` autowrap, zero clipped or truncated text.

---

## 2. 5-Tab Character Menu (`scenes/ui/status_menu.tscn`, `[Tab]`/`[I]`/`[C]`/`[Esc]`/`[Start]`)

Quick tab cycling via `Q`/`E` or Gamepad `LB`/`RB` while menu is open:
1. **`ANATOMY` (100% Read-Only Inspector):** Zero `INSTALL` / `UPGRADE` / `ENHANCE` buttons in the menu UI (surgical modifications happen exclusively at physical Surgical Tables/Clinics in Phase 3). Displays live anatomical layers, zoom views, tissue corruption, installed bio/cyber grafts, and real per-part statistics.
2. **`INVENTORY`:** Obols, equipped weapons/implants, usable consumables (with out-of-combat `[USE]` support), and collected key items.
3. **`MEMORIES`:** 6 Internal Core Memories (Intact vs Burned `???`), Experience Buffer & Exo-Memories per Tag, Exo-Assimilation / `Sense of Self %` diagnostic, and discovered Field Notes / Lore Clues from `WorldInteractable` inspections.
4. **`KINESIS` (Read-Only Grimoire):** Active Extraction Band card + unlocked Kineses and full spell table (Rank, AP, Buffer, Corruption, Accuracy, Damage/Effect).
5. **`SYSTEM`:** Live `EN <-> IT` locale toggle, Master/Music/SFX volume controls, Keyboard & Gamepad legend, and `[RESUME]`.

---

## 3. Complete Anatomical Data Model (`BodyModificationData`, `BrainLobeData`, `BodyAnatomySystem`)

### A. Layer 1 — `SKIN (DERMA)` + Interactive Zooms
- **Whole Body:** `epidermis`
- **Zoom `FACE` (10 independent slots, `assets/art/ui/anatomy/skin/face_zoom.png`):**
  - `left_eye`, `right_eye` (independent ocular slots)
  - `left_ear`, `right_ear` (independent auditory slots)
  - `nose`, `tongue`
  - Multi-slot independent dentition: `tooth_left_canine`, `tooth_right_canine`, `teeth_upper_arch`, `teeth_lower_arch`
- **Zoom `HANDS` (`assets/art/ui/anatomy/skin/hands_zoom.png`):** `left_hand`, `right_hand`
- **Zoom `FEET` (`assets/art/ui/anatomy/skin/feet_zoom.png`):** `left_foot`, `right_foot`

### B. Layer 2 — `MUSCLES` & Layer 4 — `BONES`
- `upper_musculature` (striated musculature & tendons) and `spine` (skeletal frame & vertebral column), reporting real `Max HP`, `Accuracy`, `Sever`, `Damage Reduction`, `Dissociation`, and `Tissue Corruption %`.

### C. Layer 3 — `ORGANS` (6 Selectable Organs with Individual Zoom Plates)
Each organ maps 1:1 to `assets/art/ui/anatomy/organs/<organ_id>.png`:
1. `heart` — Max HP & Bleed Resistance.
2. `lungs` — Spore/Gas Resistance & Synaptic Stress Recovery.
3. `liver` — Chemical/Toxin Filter & Corruption Mitigation.
4. `stomach` — Consumable & Healing Efficacy.
5. `intestine` — Biological Absorption & Visceral Infection Resistance.
6. `thyroid` — Hormonal Metabolism, Accuracy/Reactivity & Resource Stability.

### D. Layer 5 — `NERVOUS SYSTEM` (`SNP` vs `SNC` with 6 Selectable Brain Lobes)
- **`SNP` (`peripheral_reflexes`):** Peripheral motor/sensory axon network.
- **`SNC` (`BrainLobeType`, each mapped 1:1 to `assets/art/ui/anatomy/brain/<lobe_id>.png`):**
  1. `FRONTAL` — Identity (`Sense of Self %`), Broca's Area (speech production), Synaptic Stress resistance, Kinesis control.
  2. `TEMPORAL` — Hippocampus & Amygdala (Internal vs Exo-Memories, Buffer capacity, Exo-Assimilation), Wernicke's Area (speech comprehension).
  3. `PARIETAL` — Somatosensory Cortex (Anatomical Aiming Accuracy, Sever Force, Somatic Dissociation tolerance).
  4. `OCCIPITAL` — Visual Cortex (Enemy state reading, Resonance weakness detection, Environmental secret perception, Visual Hallucination index).
  5. `LIMBIC` — Limbic System & Extraction Core (Active Neural Extraction Band, Extraction Graft Tier 1–3, Extraction Odds bonus, Language trade-off).
  6. `CEREBELLUM_BRAINSTEM` — Cerebellum & Brainstem (Evasion, 0%-Lucidity Collapse resistance, Autonomic survival).

---

## 4. Domain Mutation APIs & Exo-Assimilation (`ADR-033`, `ADR-034`)

- All surgical mutation methods (`install_or_replace_mod`, `upgrade_extraction_mod`, `upgrade_kinesis_spell`, `upgrade_brain_lobe`) remain fully implemented and tested inside `BodyAnatomySystem` for Phase 3 Surgical Tables/Clinics, while completely decoupled from the read-only `ANATOMY` inspector UI.
- Asymmetric Corruption curves (`sync_lobe_corruption_from_mind_vice`) drive Druid Broca/Wernicke atrophy (`DialogueFilter`) vs Parietal/Occipital/Limbic empowerment (`CombatManager` & `ExtractionSystem`).
- **ADR-034 False Self:** When Exo-to-Personal ratio `>= 1.25`, `process_exo_assimilation()` generates `assimilated_exo_memories` usable for personal spell cost at the expense of permanent `FRONTAL` `sense_of_self` erosion and MindVice Corruption spikes.
