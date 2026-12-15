# Verification Report — Sprint W08-E: Layered Dark Ambient Music, 5-Layer Anatomical Body/Brain Inspector, Lobe Corruption & Exo-Memory Assimilation

- **Project:** *Progetto Dimenticanza* (Godot 4.8-stable, `640x360` pixel art, `gl_compatibility`)
- **Branch:** `feat/week-08` (awaiting Director `Go/No-Go` before merge to `main`)
- **Governance:** `ADR-033` & `ADR-034` locked in `docs/BIBLE_v1.1.md`, `AGENTS.md`, and `docs/specs/SPEC_ANATOMY_BRAIN.md`

---

## 1. KPI & Acceptance Gate Summary

| Verification Gate | Requirement | Actual Result | Status |
| :--- | :--- | :--- | :--- |
| **GUT Headless Suite** | `100% PASS`, `0 SCRIPT ERROR`, `0` critical warnings, `0` orphans | `54/54` tests, `1106/1106` assertions (`11` scripts, `0.404s`), `0` errors, `0` orphans | **PASS** |
| **Governance & Specs** | `ADR-033`, `ADR-034`, `SPEC_ANATOMY_BRAIN.md` | Updated `BIBLE_v1.1.md` + `AGENTS.md`, authored `SPEC_ANATOMY_BRAIN.md` | **PASS** |
| **3-Layer Dark Ambient Audio** | Continuous 48s music + reactive tension layer + 10 cue pool above music | `bgm_exploration.ogg` (`-16 LUFS`, 48s seamless), `bgm_tension_layer.ogg` (`-40..-10 dB` reactive), `amb_01..10.ogg` (`7–18s` anti-repeat above music) | **PASS** |
| **Anatomical Plates Palette Lock** | Strict 40-color Master Palette + binary alpha + logged | `8/8` PNGs verified via `palette_lock.py --verify`, all logged in `LEGAL_AI_ASSET_LOG.csv` | **PASS** |
| **Debug Noise Hygiene** | `0` raw `print()` calls in `src/` | `0` occurrences in `src/` | **PASS** |
| **Zero-XP / Solo Invariants** | `ADR-023`, `ADR-029` intact | `test_resources.gd` & `test_combat_loop.gd` `100% PASS` | **PASS** |

---

## 2. Implemented Deliverables

### 2.1 Governance (`ADR-033` & `ADR-034`)
- Locked **ADR-033 (5-Layer Modular Organism & Cerebral Lobes)** and **ADR-034 (Exo-Memory Assimilation / False Self)** in `docs/BIBLE_v1.1.md` and `AGENTS.md`.
- Authored formal specification `docs/specs/SPEC_ANATOMY_BRAIN.md` covering all 5 body layers (`SKIN`, `MUSCLES`, `ORGANS`, `BONES`, `NERVOUS_SNP` / `NERVOUS_SNC`), asymmetric lobe curves across all 4 Extraction Bands, and the Exo-Assimilation False Self threshold (`ratio >= 1.25`).

### 2.2 Three-Layer Dark Ambient Horror Soundscape
- Rebuilt `tools/compose_beta_ost.py` and `tools/audio_convert.py` (`mido` + `FluidSynth` `FluidR3_GM.sf2` + `FFmpeg` cathedral reverb & crossfade mastering):
  - **Layer 1 (`assets/audio/music/bgm_exploration.ogg`):** Continuous 48.0s seamless D-Phrygian dark ambient score (contrabass/cello sustained drones, spectral pad, sparse low organ/strings, `-16 LUFS`).
  - **Layer 2 (`assets/audio/music/bgm_tension_layer.ogg`):** Synchronized 48.0s tension layer (tremolo strings, metallic/bowed pads, sub-harmonic pulse) scaled live in `AudioManager` from `-40 dB` up to `-10 dB` as Corruption rises or Lucidity drops.
  - **Layer 3 (`assets/audio/ambient/amb_01..10.ogg`):** Non-repeating unsettling cues played *above* Layers 1+2 every `7.0s–18.0s` (`0.88–1.08` pitch variance, `-16..-12 dB`), suspended cleanly during combat transitions (`AudioStreamInteractive`).
- Logged `bgm_tension_layer.ogg` in `LEGAL_AI_ASSET_LOG.csv`.

### 2.3 Domain Model & Live Gameplay Integration
- Created typed resources `src/data/body_modification_data.gd` (`BodyModificationData`) and `src/data/brain_lobe_data.gd` (`BrainLobeData`).
- Created `src/systems/body_anatomy_system.gd` (`BodyAnatomySystem`) integrated into `GameState`:
  - Baseline + 6 purchasable bio/cyber upgrades across all 5 body layers (`SKIN`, `MUSCLES`, `ORGANS`, `BONES`, `NERVOUS_SNP`) affecting `GameState.player_max_hp`, `MindViceManager.dissociazione_somatica`, damage reduction, accuracy, and sever force.
  - Extraction Graft upgrades (`Tier 1 -> 3`) and individual Kinesis spell enhancements (`Rank 1 -> 3`), reflected live in `CombatManager` and `ExtractionSystem`.
  - Asymmetric Cerebral Lobe corruption: e.g. Druid (`LIMBIC_PREVERBAL`) atrophies `LANGUAGE_BROCA_WERNICKE` (driving stronger pre-verbal degradation in `DialogueFilter`) while boosting `PARIETAL_OCCIPITAL_SENSES` (+Accuracy) and `LIMBIC_INSTINCT` (+Extraction chance).
  - **ADR-034 Exo-Assimilation:** Exceeding the `1.25` Exo-to-Personal ratio automatically converts excess Exo-Memories into `assimilated_exo_memories`. Casting with empty personal Buffer consumes assimilated memories to cover the personal share while permanently eroding `sense_of_self` (`FRONTAL_IDENTITY.integrity`) and spiking `livello_corruzione`.

### 2.4 Interactive 5-Layer Anatomical Body & Brain Inspector (`StatusMenu`)
- Generated 8 Master-Palette pixel-art plates via `tools/generate_anatomy_layers.py` (`assets/art/ui/anatomy/body_*.png`, `brain_snc_detail.png`, `body_corruption_overlay.png`, `brain_corruption_overlay.png`), all registered in `LEGAL_AI_ASSET_LOG.csv`.
- Redesigned `scenes/ui/status_menu.tscn` & `src/ui/status_menu.gd` (`640x360`, mouse + keyboard/gamepad, bound to `Tab`, `I`, `C`, `Esc`, `Start`):
  - Left column: 5 anatomical layer buttons + `[SNP — Peripheral]` / `[SNC — Brain Detail]` toggle + SNC sub-sections (`Extraction Graft`, `Kinesis Nodes`, `Hippocampus`, `Brain Lobes`).
  - Center column: Interactive anatomical plate with clickable hotspots and real-time Body Horror visual corruption overlay driven by `MindViceManager.livello_corruzione`, `dissociazione_somatica`, and `sense_of_self`.
  - Right column: Compact `MindViceBar`, `Sense of Self %`, Obols balance, detailed organ/lobe stats, Internal vs. Exo-Memory & False Self archive, and live `[INSTALL]`, `[UPGRADE GRAFT]`, `[ENHANCE SPELL]`, and `[UPGRADE LOBE]` actions.
- Added a subtle 4-second fading `[TAB / I] Inspect Body & Mind` intro hint in `vs_hub_refuge.tscn` / `vs_hub_refuge.gd` and updated `dialogue/translations/strings.csv`.

---

## 3. Verbatim Headless GUT Output

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

---  GUT  ---
[INFO]:  using [/tmp/godot_data/godot/app_userdata/Progetto Dimenticanza] for temporary output.
Godot version:  4.8.0
GUT version:  9.6.1


res://tests/unit/test_anatomy_brain.gd
* test_five_body_layers_and_snp_snc_installation_impacts_gameplay
* test_extraction_graft_and_kinesis_spell_upgrades_affect_combat_and_extraction
* test_druid_asymmetric_lobe_corruption_tradeoff_and_dialogue_degradation
* test_adr034_exo_memory_assimilation_pays_personal_quota_and_erodes_sense_of_self
* test_status_menu_body_horror_visual_state_and_layer_navigation
5/5 passed.


res://tests/unit/test_combat_ap.gd
* test_adr027_fixed_two_ap_reset_and_two_ap_action_rejection
* test_w08c_six_independent_anatomical_slots_single_limb_dismemberment
* test_w08c_accuracy_miss_prone_head_synergy_and_enemy_miss
* test_w08c_lethal_decapitation_and_incapacitated_tactical_choices
* test_w08d_torso_zero_with_intact_head_opens_mortally_wounded_extraction_window
* test_w08d_dynamic_extraction_probability_active_vs_helpless
* test_adr027_v2_break_refund_on_limb_mutilation_and_resonance_max_once_per_turn
* test_adr027_v2_hematokinesis_four_distinct_spells
* test_adr027_v2_descriptive_part_states_and_fractured_hallucination
* test_adr027_and_adr009_overcast_zero_ap_sure_hit_resonant_vs_dissonant
* test_adr011_incineration_blocks_extraction
* test_collapse_episode_does_not_softlock_turn_loop
12/12 passed.


res://tests/unit/test_dialogue_filter.gd
* test_adr001_affection_oblivion_replaces_beloved_name_with_question_marks
* test_adr009_knowledge_oblivion_injects_unreadable_glyphs
* test_adr013_all_four_extraction_band_corruption_filters_are_distinct
* test_adr022_runtime_en_it_localization_switch
* test_dialogue_balloon_instantiation_and_resource_load
5/5 passed.


res://tests/unit/test_extraction.gd
* test_adr003_ninety_nine_percent_rule_small_medium_large_costs
* test_adr032_and_adr011_full_five_by_five_extraction_matrix
2/2 passed.


res://tests/unit/test_meta_save.gd
* test_adr028_dual_layer_save_load_and_sandbox_boundary
* test_adr028_unclean_shutdown_alt_f4_detection
* test_mnemonic_etcher_recovers_only_stress_never_oblivion_or_corruption
* test_input_map_has_keyboard_and_gamepad_bindings
* test_graybox_room_map_to_combat_and_back_without_leaks
5/5 passed.


res://tests/unit/test_mind_vice.gd
* test_adr001_forgetfulness_is_strictly_irreversible
* test_adr013_all_four_thresholds_and_signals
* test_mind_vice_bar_widget_syncs_with_autoload
3/3 passed.


res://tests/unit/test_pipeline_audio_shaders.gd
* test_all_pilot_textures_and_normal_maps_load_cleanly
* test_all_three_gothic_shaders_compile_with_expected_uniforms
* test_audio_manager_interactive_stream_and_sfx_headless_safe
* test_legal_ai_asset_log_covers_all_generated_art_and_audio_files
4/4 passed.


res://tests/unit/test_resources.gd
* test_all_seven_resources_save_and_load_roundtrip
* test_adr006_mortal_snc_limits_enforced
* test_adr032_the_shell_blocks_extraction_but_allows_kinesis
* test_adr029_zero_xp_or_level_properties_on_game_state
* test_game_state_buffers_and_core_memory_burn
* test_localization_manager_english_first_and_switch
6/6 passed.


res://tests/unit/test_sanity.gd
* test_viewport_and_pixel_art_settings
* test_required_addons_present
* test_user_sandbox_read_write_access
3/3 passed.


res://tests/integration/test_combat_loop.gd
* test_w08c_combat_ui_top_bar_separator_extract_banner_and_no_numeric_hp
* test_w08c_six_limb_rig_single_arm_and_protected_tail_on_leg_sever
* test_w08c_combat_vfx_controller_handles_all_actions_without_leaks
* test_full_combat_scene_integration_to_victory_without_softlock
4/4 passed.


res://tests/integration/test_vertical_slice.gd
* test_w08b_lighting_zero_hud_and_status_menu_toggle
* test_w08b_dynamic_heartbeat_emerges_in_cracked_and_fractured_states
* test_full_vertical_slice_emotional_and_systemic_loop
* test_w08c_three_tier_world_interactables_good_neutral_bad_and_multistep
* test_w08d_leave_it_permanently_neutralizes_enemy_and_flee_grace_and_silent_steps
5/5 passed.




==============================================
= Run Summary
==============================================

Totals
------
Scripts              11
Tests                54
Passing Tests        54
Asserts            1106
Time              0.404s


---- All tests passed! ----
```

---

## 4. Director Playtest Command

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720
```

**Suggested Playtest Checks:**
1. Listen in the Refuge & Corridor: continuous dark ambient strings/drones (Layer 1) + reactive tension swell as Corruption rises (Layer 2) + occasional distant horror cues layered above (Layer 3).
2. Press **`Tab`**, **`I`**, or **`C`** to open the **5-Layer Anatomical Body & Brain Inspector** (`SKIN`, `MUSCLES`, `ORGANS`, `BONES`, `NERVOUS [SNP <-> SNC]`).
3. Collect Obols in the Refuge/Corridor and test live installation of a Bio/Cyber organ graft, upgrading the **Extraction Graft (`Tier 1 -> 2`)**, enhancing a **Hemokinesis spell**, and upgrading a **Brain Lobe** directly from the inspector.
4. Trigger Corruption (e.g., via the unstable fungal ampoule in the Corridor or combat Extraction) and inspect both the **Body Horror visual overlay** across body/brain plates and the **Druid asymmetric lobe shift** (Language atrophy vs. Senses/Limbic surge).
