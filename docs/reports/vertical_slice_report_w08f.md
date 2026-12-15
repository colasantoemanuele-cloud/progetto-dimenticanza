# Verification Report — Sprint W08-F: HD 1280x720 UI Readability, 5-Tab Character Menu & Read-Only Anatomical Inspector

- **Project:** *Progetto Dimenticanza* (Godot 4.8-stable, `gl_compatibility`)
- **Branch:** `feat/week-08` (awaiting Director review before merge to `main`)
- **Spec Updated:** `docs/specs/SPEC_ANATOMY_BRAIN.md` (`SPEC-W08F-ANATOMY-BRAIN-HD`)
- **Asset Policy:** Zero `generate_image` calls used; 15 clean Master-Palette placeholder zoom PNGs generated procedurally in `assets/art/ui/anatomy/{skin,organs,brain}/` for 1:1 Director replacement and logged in `LEGAL_AI_ASSET_LOG.csv`.

---

## 1. KPI & Acceptance Gate Summary

| Verification Gate | Requirement | Actual Result | Status |
| :--- | :--- | :--- | :--- |
| **GUT Headless Suite** | `100% PASS`, `0 SCRIPT ERROR`, `0` critical warnings, `0` orphans | `56/56` tests, `1258/1258` assertions (`11` scripts, `0.587s`), `0` errors, `0` orphans | **PASS** |
| **HD Viewport & Pixel-Art 2x** | `1280x720`, `canvas_items`, `keep`, `Nearest`, `Camera2D` `2.0x` zoom | Verified across `project.godot`, `vs_hub_refuge`, `vs_sector1_corridor`, `graybox_room` | **PASS** |
| **5-Tab Character Menu** | `ANATOMY`, `INVENTORY`, `MEMORIES`, `KINESIS`, `SYSTEM` (`Q`/`E`, `LB`/`RB`) | Implemented in `status_menu.tscn`/`status_menu.gd` with centralized `theme_dimenticanza.tres` (`13–22px` crisp ivory/brass) | **PASS** |
| **Read-Only Anatomy Inspector** | Zero `INSTALL` / `UPGRADE` / `ENHANCE` buttons in UI; mutation APIs kept | Verified across all 6 layers & all zoom states (`has_any_upgrade_button_in_anatomy() == false`) | **PASS** |
| **Expanded Anatomy Model** | 6 organs, 6 brain lobes, Face (10 slots), Hands (2), Feet (2) + zoom navigation | Full data model + forward/back zooms verified in `test_anatomy_brain.gd` | **PASS** |
| **Asset Provenance & Debug Hygiene** | All 23 anatomy PNGs logged in `LEGAL_AI_ASSET_LOG.csv`, `0` `print()` in `src/` | `23/23` PNGs palette-locked & logged, `0` `print()` in `src/` | **PASS** |

---

## 2. Key Changes Delivered

1. **Crisp HD `1280x720` UI + 2x Pixel-Perfect World:**
   - Updated `project.godot` to `1280x720`, `stretch/mode = "canvas_items"`, `aspect = "keep"`, preserving `Nearest` (`0`) texture filtering and 2D pixel snapping.
   - Added centralized gothic theme `assets/ui/theme_dimenticanza.tres` (`#0e0d15` obsidian, `#15131f` panels, `#9c7e44` brass, `#f0e7d5` high-contrast ivory, `13–22px` font hierarchy, `WORD_SMART` wrapping).
   - Set `Player/Camera2D.zoom = Vector2(2, 2)` in `vs_hub_refuge.tscn`, `vs_sector1_corridor.tscn`, and `graybox_room.tscn`, and scaled HUD overlays, `dialogue_balloon.tscn` (96x96 crisp 2x portraits), `mind_vice_bar.tscn`, and `combat_scene.tscn` (`336x336` crisp 2x `EnemyAnatomicalRig` + HD VFX) to native `1280x720`.
2. **5-Tab Character Menu (`status_menu.tscn` & `status_menu.gd`):**
   - Fixed top navigation bar (`ANATOMY`, `INVENTORY`, `MEMORIES`, `KINESIS`, `SYSTEM`) with `Q`/`E` and Gamepad `LB`/`RB` quick tab cycling.
   - `INVENTORY`: Obols, equipped weapon/implants, out-of-combat `[USE]` consumables (`bandage`/`sedative`, scaled by Stomach efficacy), and Key Items (`Seized Brass Valve Key`, `Unsealed Reliquary Ledger`).
   - `MEMORIES`: 6 Internal Core Memories (Intact vs `???`), Experience Buffer & Exo-Memories by Tag, Exo-Assimilation / `Sense of Self %`, and Field Notes captured automatically from `WorldInteractable` inspections.
   - `KINESIS`: Read-only Extraction Band telemetry + full Grimoire of unlocked Kineses & spells.
   - `SYSTEM`: Live `EN <-> IT`, Master / Music / SFX volume controls, Keyboard & Gamepad legend, and `[RESUME]`.
3. **100% Read-Only Anatomical Inspector + Complete 6-Organ / 6-Lobe / Face & Extremities Model:**
   - Removed all upgrade/install/enhance buttons from `ANATOMY` while keeping all `BodyAnatomySystem` mutation APIs ready for Phase 3 Surgical Tables/Clinics.
   - **SKIN (Derma) Zooms:** `FACE` (10 independent slots: `left_eye`, `right_eye`, `left_ear`, `right_ear`, `nose`, `tongue`, `tooth_left_canine`, `tooth_right_canine`, `teeth_upper_arch`, `teeth_lower_arch`), `HANDS` (`left_hand`, `right_hand`), `FEET` (`left_foot`, `right_foot`).
   - **ORGANS (6 Zoomable Organs):** `heart`, `lungs`, `liver`, `stomach`, `intestine`, `thyroid` (`assets/art/ui/anatomy/organs/<organ_id>.png`).
   - **NERVOUS SYSTEM (`SNP` <-> `SNC`, 6 Zoomable Lobes):** `FRONTAL`, `TEMPORAL`, `PARIETAL`, `OCCIPITAL`, `LIMBIC`, `CEREBELLUM_BRAINSTEM` (`assets/art/ui/anatomy/brain/<lobe_id>.png`).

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
* test_w08f_hd_viewport_and_exploration_camera_2x_zoom
* test_w08f_complete_anatomy_model_six_organs_six_lobes_and_face_extremities
* test_w08f_five_tab_menu_read_only_anatomy_and_zoom_navigation
7/7 passed.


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
Tests                56
Passing Tests        56
Asserts            1258
Time              0.587s


---- All tests passed! ----
```

---

## 4. Director Playtest Command

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720
```
