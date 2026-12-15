# SPEC_ANATOMY_BRAIN.md — 5-Layer Modular Anatomy, Brain Lobes & Exo-Assimilation (ADR-033, ADR-034)

> **Spec ID:** `SPEC-W08E-ANATOMY-BRAIN`  
> **Phase:** Phase 2 — Week 08-E (Layered Horror Music + 5-Layer Body/Brain Inspector + Lobe Trade-Offs + Exo-Assimilation)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-003`, `ADR-006`, `ADR-013`, `ADR-016`, `ADR-022`, `ADR-032`, `ADR-033`, `ADR-034`

---

## 1. Objective

Transform the protagonist's status screen (`scenes/ui/status_menu.tscn`) into a diegetic bio-punk gothic **5-Layer Anatomical & Brain Inspector**, backed by a pure, testable domain engine (`BodyAnatomySystem`) wired directly into `GameState`, `CombatManager`, `ExtractionSystem`, and `DialogueFilter`, paired with a continuous **3-Layer Dark Ambient Music & Reactive Tension** audio system.

---

## 2. Data Schemas (`src/data/`)

### A. `BodyModificationData` (`src/data/body_modification_data.gd`)
- `enum BodyLayer`: `SKIN`, `MUSCLES`, `ORGANS`, `BONES`, `NERVOUS_SNP`, `NERVOUS_SNC`.
- Exported fields: `mod_id: StringName`, `name_key: String`, `description_key: String`, `layer: BodyLayer`, `slot_id: StringName` (`&"epidermis"`, `&"upper_musculature"`, `&"heart"`, `&"lungs"`, `&"spine"`, `&"peripheral_reflexes"`, `&"extraction_graft"`), `is_cybernetic: bool`, `is_biological: bool`, `tier: int` (`1..3`), `max_hp_bonus: int`, `accuracy_bonus: float`, `sever_bonus: float`, `damage_reduction: int`, `dissociation_cost: float`, `obol_upgrade_cost: int`, `visual_tint: Color`.

### B. `BrainLobeData` (`src/data/brain_lobe_data.gd`)
- `enum BrainLobeType`: `FRONTAL_IDENTITY`, `LANGUAGE_BROCA_WERNICKE`, `TEMPORAL_HIPPOCAMPUS`, `PARIETAL_OCCIPITAL_SENSES`, `LIMBIC_INSTINCT`.
- Exported fields: `lobe_type: BrainLobeType`, `name_key: String`, `description_key: String`, `upgrade_level: int` (`0..3`), `integrity: float` (`0.0..100.0`), `corruption_affinity: float` (`0.0..100.0`), `sense_bonus: float`, `extraction_bonus: float`, `language_penalty: float`.

---

## 3. Domain Engine (`src/systems/body_anatomy_system.gd` & `GameState`)

1. **5-Layer Organism & Live Modification:**
   - Default baseline slots: `epidermis` (`SKIN`), `upper_musculature` (`MUSCLES`), `heart` & `lungs` (`ORGANS`), `spine` (`BONES`), `peripheral_reflexes` (`NERVOUS_SNP`), `extraction_graft` (`NERVOUS_SNC`).
   - `install_or_replace_mod(mod: BodyModificationData) -> bool`: validates Obol cost, swaps/installs modification in `slot_id`, applies `dissociation_cost` to `MindViceManager`, recalculates `GameState.player_max_hp`, and emits state signals.
   - `upgrade_extraction_mod() -> bool`: upgrades Extraction Graft `Tier 1 -> 2 -> 3` (boosting base extraction chance by `+0.10` per tier above 1 and reducing extraction corruption gain by `1.0` per tier).
   - `upgrade_kinesis_spell(spell_id: StringName) -> bool`: upgrades an individual `KinesisSpellData` up to rank 3 (enhancing `base_damage`, `sever_multiplier`, and `base_accuracy`, or easing `buffer_cost`).
   - `upgrade_brain_lobe(lobe_type: BrainLobeData.BrainLobeType) -> bool`: invests Obols to reinforce a specific cerebral lobe (`upgrade_level` `0..3`), boosting its functional bonuses.
2. **Asymmetric Lobe Corruption Curves (`ADR-033`):**
   - `sync_lobe_corruption_from_mind_vice(corruption: float, band: GameEnums.ExtractionBand)`:
     - **`LIMBIC_PREVERBAL` (Druid):** rising Corruption erodes `LANGUAGE_BROCA_WERNICKE.integrity` (triggering heightened pre-verbal tag degradation in `DialogueFilter`) while empowering `PARIETAL_OCCIPITAL_SENSES.sense_bonus` (`+accuracy` in `CombatManager`) and `LIMBIC_INSTINCT.extraction_bonus` (`+extraction odds`).
     - **`BETA_GAMMA` (Telepath):** erodes `FRONTAL_IDENTITY` boundary stability while sharpening `PARIETAL_OCCIPITAL_SENSES` & `LANGUAGE_BROCA_WERNICKE`.
     - **`THETA_DELTA` (Oneirophage):** erodes `TEMPORAL_HIPPOCAMPUS` waking anchor while expanding `LIMBIC_INSTINCT` dream resonance.
     - **`POST_MORTEM` (Necromancer):** erodes `LIMBIC_INSTINCT` warmth while reinforcing `TEMPORAL_HIPPOCAMPUS` & `PARIETAL_OCCIPITAL_SENSES` anatomical precision.
3. **Exo-Memory Assimilation (*False Self*, `ADR-034`):**
   - `get_exo_to_personal_ratio() -> float`: compares total held Exo-Memories against intact personal Core Memory & Buffer mass.
   - When ratio `>= 1.25`, `process_exo_assimilation()` converts a fraction of Exo-Memories into `assimilated_exo_memories: float`, visually displayed in the Hippocampus Archive.
   - **Cast Cost Integration (`ExtractionSystem.calculate_cast_cost()` & `CombatManager`):** preserves ADR-003 (99% Rule — Exo-Memories alone never pay 100%). When personal Buffer is short or `assimilated_exo_memories > 0` is used to pay the mandatory personal share, each assimilated unit spent permanently reduces `FRONTAL_IDENTITY.integrity` (`sense_of_self`) and inflicts a Corruption spike (`+3.0` per cast).

---

## 4. 3-Layer Horror Music Architecture (`AudioManager`)

- **Layer 1 (`assets/audio/music/bgm_exploration.ogg`):** Continuous 48-second dark ambient musical piece composed via `mido` + `fluidsynth` (`FluidR3_GM.sf2`) + FFmpeg cathedral reverb & analog warmth (`-16 LUFS`, seamless edge crossfade): sustained contrabass/cello minor-2nd & Phrygian chords, dark spectral pad, rare solemn low organ swells.
- **Layer 2 (`assets/audio/music/bgm_tension_layer.ogg`):** Synchronized 48-second metallic tension drone & sub-harmonic pulse on a parallel `AudioStreamPlayer`, dynamically scaling from `-40 dB` (Lucid) up to `-10 dB` as Lucidity falls or Corruption rises.
- **Layer 3 (`assets/audio/ambient/amb_01..10.ogg`):** Randomized non-repeating horror cue pool triggered at unpredictable `7.0s–18.0s` intervals (`-16` to `-12 dB`, pitch `0.88–1.08`) layered *above* Layer 1 + Layer 2 during exploration, immediately suspended during combat (`bgm_combat.ogg`).

---

## 5. Interactive `640x360` Anatomical Inspector (`scenes/ui/status_menu.tscn`)

- **Input Bindings (`project.godot`):** `toggle_status_menu` binds `Tab`, `Esc`, `I`, `C`, and Gamepad `Start`.
- **Left Column:** 5 Layer buttons (`[1. SKIN]`, `[2. MUSCLES]`, `[3. ORGANS]`, `[4. BONES]`, `[5. NERVOUS]`) + `[SNP / SNC]` sub-toggle + `[SYSTEM]`.
- **Center Plate:** Crisp 40-color Master Palette pixel-art anatomical plates (`assets/art/ui/anatomy/body_*.png`, `brain_snc_detail.png`, plus dynamic Corruption body-horror overlays driven by `MindViceManager.livello_corruzione` and `assimilated_exo_memories`) with clickable anatomical/lobe nodes.
- **Right Detail & Modification Column:** Compact `MindViceBar`, `Sense of Self %`, HP, Obols, selected organ/lobe/graft/spell/memory details, and live `[INSTALL / REPLACE]`, `[UPGRADE GRAFT]`, `[ENHANCE SPELL]`, `[UPGRADE LOBE]` controls.
