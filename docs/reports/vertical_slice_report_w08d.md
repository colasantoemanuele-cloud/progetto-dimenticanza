# Vertical Slice Verification Report — W08-D

> **Sprint:** W08-D — Final Vertical Slice Bugfix, Extraction Odds & Generative Horror Audio  
> **Branch:** `feat/week-08` *(unmerged — awaiting final Director Go/No-Go)*  
> **Engine:** Godot `4.8.stable.official.6b1d9928d`  
> **Spec Updated:** `docs/specs/SPEC_COMBAT.md`

---

## 1. Riepilogo dei 4 Fix W08-D

| Fix | Problema Playtest | Soluzione Implementata |
| :---: | :--- | :--- |
| **1** | `[LEAVE IT]` ri-triggerava subito lo scontro con arti ricresciuti | Introdotto esito dedicato `CombatState.SPARED_INCAPACITATED` in `CombatManager.perform_leave_it()`. `VsSector1Corridor` salva `enemy_spared_<id>` in `GameState.narrative_flags` e chiama `MapEnemy.mark_incapacitated_spared()` (disabilita permanentemente collider, pattuglia e aggro; oscura/abbassa lo sprite a terra anche rientrando nella stanza). Aggiunto inoltre `FLEE_GRACE_DURATION = 2.5s` + separazione fisica del player sulla fuga standard (`FLED`). |
| **2** | Distruggere il Torso chiudeva bruscamente lo scontro senza finestra di Estrazione | Quando `TORSO == 0 HP` con `HEAD` intatta (`is_enemy_brain_intact() == true`), `CombatManager` entra in `CombatState.MORTALLY_WOUNDED` aprendo il pannello finale a `0 AP` con **`[EXTRACT]` (100% garantito)**, **`[FINISH OFF]`** (converte in `FRESH_CORPSE` preservando il cervello e mantenendo aperta la finestra post-mortem per Necromanti prima della vittoria), e **`[END ENCOUNTER]`** (`VICTORY` + Oboli). Se `HEAD` è già distrutta, resta chiusura immediata `VICTORY` con Estrazione bloccata (ADR-011). |
| **3** | Estrazione sempre al 100% anche su nemico integro | Aggiunti `ExtractionSystem.calculate_extraction_chance()` e `get_extraction_odds_label_key()` + integrazione RNG seedabile in `CombatManager.perform_extract()`. Combattimento attivo: base **`0.25`** (`CHANCE: RESISTING — LOW`), `+0.08` per arto < 50% HP, `+0.15` per arto reciso, `+0.10` `STAGGERED`, `+0.25` `PRONE`, clamp max **`0.85`** (`CHANCE: WEAKENED — HIGH`). Fallimento in combattimento spende 1 AP, attiva VFX/SFX di rigetto (`extract_resisted`) e infligge `+5.0` Stress Sinaptico. `1.0` (`CHANCE: GUARANTEED`) solo su `ENEMY_INCAPACITATED`, `MORTALLY_WOUNDED` o `FRESH_CORPSE`. |
| **4** | Passi ripetitivi + loop esplorazione stancante | Disabilitati i passi in esplorazione (`PlayerController.footsteps_enabled = false`, silenziati handler in Rifugio e Corridoio). Costruito sistema audio generativo a **2 strati**: Layer 1 bed sub-ambient ultra-sottile (`bgm_exploration.ogg`, `-19 LUFS`, 38–54 Hz + aria cavernosa, zero melodie); Layer 2 pool di **10 cue desolanti/ansiogeni** (`assets/audio/ambient/amb_01..10.ogg`, loggati in `LEGAL_AI_ASSET_LOG.csv`) riprodotti da `AudioManager` con scheduler anti-ripetizione, pitch `0.85–1.12` e pause casuali `4.5s–15.0s`, sospeso istantaneamente durante il combattimento (`bgm_combat.ogg` reso ancora più cupo e industriale). |

---

## 2. Output Integrale GUT Headless

Comando eseguito:
```bash
XDG_DATA_HOME=/tmp/godot_data XDG_CONFIG_HOME=/tmp/godot_cfg /home/nemo/.local/bin/godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
```

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

---  GUT  ---
[INFO]:  using [/tmp/godot_data/godot/app_userdata/Progetto Dimenticanza] for temporary output.
Godot version:  4.8.0
GUT version:  9.6.1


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
5/5 passed.

res://tests/unit/test_extraction.gd
2/2 passed.

res://tests/unit/test_meta_save.gd
5/5 passed.

res://tests/unit/test_mind_vice.gd
3/3 passed.

res://tests/unit/test_pipeline_audio_shaders.gd
* test_all_pilot_textures_and_normal_maps_load_cleanly
* test_all_three_gothic_shaders_compile_with_expected_uniforms
* test_audio_manager_interactive_stream_and_sfx_headless_safe
* test_legal_ai_asset_log_covers_all_generated_art_and_audio_files
4/4 passed.

res://tests/unit/test_resources.gd
6/6 passed.

res://tests/unit/test_sanity.gd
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
Scripts              10
Tests                49
Passing Tests        49
Asserts            1007
Time              0.392s


---- All tests passed! ----
```

- **SCRIPT ERROR:** `0`
- **Warning critici:** `0`
- **Orfani:** `0`

---

## 3. Comando Playtest Finale

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720
```

**Gate:** In attesa del **Go/No-Go** finale del Creative Director su `feat/week-08`.
