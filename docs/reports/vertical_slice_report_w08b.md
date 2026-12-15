# Vertical Slice Verification Report — W08-B Overhaul

> **Gate:** Week 08-B — UX, Lighting, Zero-HUD, Modular Dismemberment, Grimoire & Dark Ambient Audio Overhaul  
> **Branch:** `feat/week-08` (awaiting Creative Director `Go/No-Go` before any merge into `main`)  
> **Engine:** Godot `4.8.stable.official.6b1d9928d` (`gl_compatibility`, `640x360` native -> `1280x720` 2x integer scale)

---

## 1. Summary of the 5 Overhauls Implemented

### 1.1 Design Alignment (`ADR-027 v2` — Spec-First)
- Updated `docs/BIBLE_v1.1.md`, `AGENTS.md`, `docs/specs/SPEC_COMBAT.md`, and `docs/specs/SPEC_VERTICAL_SLICE.md`.
- **Removed explicit enemy intents** from combat UI (`Intent: SLASH` eliminated).
- **Removed numeric enemy limb HP** from combat UI, replacing it with localized EN/IT observable descriptive states (`Intact` / `Intatto`, `Bruised / Bleeding` / `Contuso / Sanguinante`, `Mangled / Hanging` / `Dilaniato / Appeso`, `Severed` / `Reciso`). Below 30% Lucidity (`FRACTURED` / `COLLAPSE`), the UI hallucinates distorted anatomical conditions and unstable limb names without modifying real combat state.
- **Break Refund (`+1 AP`, strictly max 1/turn):** triggers whenever any anatomical part is mutilated/severed OR when a Resonance vulnerability is exploited.
- **Multi-Spell Grimoire:** added `KinesisSpellData` (`src/data/kinesis_spell_data.gd`) and `@export var spells: Array[KinesisSpellData]` on `KinesisData`.

### 1.2 Readable Gothic Lighting (Zero Pitch-Black)
- Lifted `CanvasModulate` to legible dark slate/indigo: `#4c4862` (`v = 0.384`) in `vs_hub_refuge.tscn` and `#3d4254` (`v = 0.329`) in `vs_sector1_corridor.tscn`.
- **Godot 4 Normal Map Fix:** set `height = 42.0` on all environmental `PointLight2D` nodes and `height = 44.0` on the player's lantern so all `CanvasTexture` normal maps illuminate cleanly.
- Attached a warm personal **`LanternLight` (`PointLight2D`)** directly to `PlayerController` (`energy = 1.25`, `texture_scale = 1.65` / ~211px radius, `height = 44.0`, `shadow_enabled = true`, `shadow_filter = NONE`).
- Added soft guiding lights near Elena (`ElenaGuideLight`), transition doors (`DoorGlowLight`, `RefugeDoorLight`), mid-corridor (`CorridorGuideLight`), and the Mnemonic Etcher (`EtcherLight`).

### 1.3 Zero-HUD Exploration & On-Demand Status Menu (*Fear & Hunger* Style)
- Removed persistent `MindViceBar`, Obol counter, `[L] IT`, and fixed objective bar from `vs_hub_refuge.tscn` and `vs_sector1_corridor.tscn`. Exploration displays only the world, minimal contextual `[E]` prompts near interactables, and subtle Mind Vice vignette/heartbeat feedback.
- Added Input Map action `toggle_status_menu` (`Tab`, `Esc` outside dialogue/combat, Gamepad `Start`) in `project.godot`.
- Built `scenes/ui/status_menu.tscn` + `src/ui/status_menu.gd` (obsidian `#100f18`, oxidized brass `#9c7e44`, ivory `#ebe3d2`) with 4 live tabs:
  1. **STATUS:** `48x48` protagonist portrait (`portrait_player.png`), full `MindViceBar`, HP, Obols, tuned Extraction Band, synaptic threshold note.
  2. **MEMORIES:** all 6 Core Memories (intact vs. crimson `[ERASED] ???`) + Experience Buffers & Exo-Memories per Tag.
  3. **KINESIS & IMPLANTS:** unlocked Kinesis multi-spell Grimoire + equipped SNP implants.
  4. **SYSTEM:** live `EN / IT` locale switch, master volume control, and controls reference.

### 1.4 Combat Overhaul — Direct Sprite Aiming, Modular Dismemberment & 2-Tier Command Dock
- **Multi-Spell Hematokinesis (`[AFFECTION]`)** populated with 4 distinct spells:
  1. *Blood Lance* (`1 AP`, piercing damage + Bleed)
  2. *Coagulate* (`1 AP`, self-target: `+22` vitality + `+4` temporary armor)
  3. *Arterial Rupture* (`2 AP`, `1.65x` severing multiplier + Bleed)
  4. *Crimson Siphon* (`1 AP`, drains `+14` vitality while adding `+8` Corruption)
- Populated **Telekinesis (`[SPACE]`)** with 3 spells (*Kinetic Snap*, *Vector Shear*, *Spatial Ward*) and **3 clinical consumables** (`Field Bandage`, `Clinical Sedative`, `Neuro-Suppressor`).
- **Modular Dismemberment (`tools/slice_anatomical_rig.py` + `EnemyAnatomicalRig`):** sliced `assets/art/sprites/rat_mutant_combat.png` (+ `_n.png`) into aligned `144x144` layers (`torso_base`, `head`, `upper_limbs`, `lower_limbs`) and jagged gothic blood-stump overlays (`blood_stumps.png` + per-slot `stump_*.png`) under `assets/art/sprites/rigs/rat_mutant/`.
- `scenes/combat/enemy_anatomical_rig.tscn` + `src/combat/enemy_anatomical_rig.gd` provide direct hitboxes over the sprite, brass/crimson aim reticle, localized damage flash, micro-shake, 50ms hitstop, pixel blood burst particles, and instant limb removal + stump reveal on `part_destroyed`.
- Rebuilt `scenes/combat/combat_scene.tscn` + `src/combat/combat_scene.gd` at `640x360`: compact top bar (HP, AP gems + `Break +1` badge, Distance, Mind Vice state), 60% center stage with large centered rig and floating descriptive micro-tooltip, 2-line fading combat log, and 2-tier Command Dock (`[PHYSICAL] | [KINESIS] | [EXTRACT] | [ITEMS] | [TACTICS] | [OVERCAST] | [END TURN]`).

### 1.5 Visceral Dark Ambient & Horror Audio Overhaul
- Replaced MIDI organ/music-box `bgm_exploration.ogg` with a pure oppressive **dark ambient soundscape** (46–57 Hz breathing sub-bass, low-pass conduit air, rare spectral metallic resonances, near-silent dread pockets, `-16 LUFS` seamless `22.857s` loop).
- Replaced `bgm_combat.ogg` with a minimalist **dark industrial tension bed** (heavy hydraulic low percussion + dissonant bowed drones, zero melodic hooks, drop-in replaceable with external `.ogg`).
- Added dynamic looping **`sfx_heartbeat.wav`** layer in `AudioManager` that remains silent when `LUCID` and emerges progressively in `CRACKED` / `FRACTURED` / `COLLAPSE`.
- Upgraded visceral combat foley (`sfx_hit_flesh.wav`, `sfx_part_break.wav`, `sfx_overcast_burn.wav`) and logged all new/updated assets in `LEGAL_AI_ASSET_LOG.csv`.

---

## 2. Files Created & Modified

### Created
- `src/data/kinesis_spell_data.gd`
- `src/ui/status_menu.gd` & `scenes/ui/status_menu.tscn`
- `src/combat/enemy_anatomical_rig.gd` & `scenes/combat/enemy_anatomical_rig.tscn`
- `tools/slice_anatomical_rig.py`
- `assets/art/sprites/rigs/rat_mutant/*` (13 aligned modular diffuse/normal/stump PNGs + `.import`)
- `assets/audio/sfx/sfx_heartbeat.wav` (+ `.import`)
- `docs/reports/vertical_slice_report_w08b.md`

### Modified
- `docs/BIBLE_v1.1.md`, `AGENTS.md`, `docs/specs/SPEC_COMBAT.md`, `docs/specs/SPEC_VERTICAL_SLICE.md`
- `project.godot`, `dialogue/translations/strings.csv`, `LEGAL_AI_ASSET_LOG.csv`
- `src/data/kinesis_data.gd`, `src/autoload/game_state.gd`, `src/autoload/audio_manager.gd`
- `src/exploration/player_controller.gd`, `src/vertical_slice/vs_bootstrap.gd`
- `src/vertical_slice/vs_hub_refuge.gd`, `scenes/vertical_slice/vs_hub_refuge.tscn`
- `src/vertical_slice/vs_sector1_corridor.gd`, `scenes/vertical_slice/vs_sector1_corridor.tscn`
- `src/combat/combat_manager.gd`, `src/combat/combat_scene.gd`, `scenes/combat/combat_scene.tscn`
- `tools/compose_beta_ost.py`, `tools/audio_convert.py`, `assets/audio/music/*.ogg`, `assets/audio/sfx/*.wav`
- `tests/unit/test_combat_ap.gd`, `tests/integration/test_combat_loop.gd`, `tests/integration/test_vertical_slice.gd`

---

## 3. KPI Verification Table

| KPI | Target | Result | Status |
| :--- | :--- | :--- | :--- |
| GUT Test Pass Rate | `100%` | `41 / 41` (`686` asserts, `10` scripts) | **PASS** |
| Script Errors / Critical Warnings / Orphans | `0` | `0` / `0` / `0` | **PASS** |
| Exploration Lighting (`CanvasModulate.v` & `PointLight2D.height`) | `v >= 0.25`, `height > 0` | Refuge `0.384`, Corridor `0.329`, Lights `42.0–44.0` | **PASS** |
| Zero-HUD Exploration + `StatusMenu` Toggle | No default `MindViceBar` | Verified in Refuge & Corridor | **PASS** |
| Combat UI Cleanliness (`ADR-027 v2`) | 0 explicit intents, 0 numeric limb HP | Verified via full UI snapshot + EN/IT states | **PASS** |
| Modular Dismemberment (`EnemyAnatomicalRig`) | Severing hides limb + reveals stump | Verified (`UPPER_LIMBS` hidden, stump shown) | **PASS** |
| AI Asset Provenance (`LEGAL_AI_ASSET_LOG.csv`) | 100% coverage | Verified via `test_pipeline_audio_shaders.gd` | **PASS** |

---

## 4. Full Verbatim GUT CLI Output

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

---  GUT  ---
[INFO]:  using [/tmp/godot_xdg_data/godot/app_userdata/Progetto Dimenticanza] for temporary output.
Godot version:  4.8.0
GUT version:  9.6.1


res://tests/unit/test_combat_ap.gd
* test_adr027_fixed_two_ap_reset_and_two_ap_action_rejection
* test_adr027_v2_break_refund_on_limb_mutilation_and_resonance_max_once_per_turn
* test_adr027_v2_hematokinesis_four_distinct_spells
* test_adr027_v2_descriptive_part_states_and_fractured_hallucination
* test_adr027_and_adr009_overcast_zero_ap_resonant_vs_dissonant
* test_adr011_destroying_head_or_incineration_blocks_extraction
* test_collapse_episode_does_not_softlock_turn_loop
7/7 passed.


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
* test_combat_ui_hides_explicit_intents_and_numeric_enemy_limb_hp
* test_enemy_anatomical_rig_hides_upper_limbs_and_activates_stump_on_sever
* test_full_combat_scene_integration_to_victory_without_softlock
3/3 passed.


res://tests/integration/test_vertical_slice.gd
* test_w08b_lighting_zero_hud_and_status_menu_toggle
* test_w08b_dynamic_heartbeat_emerges_in_cracked_and_fractured_states
* test_full_vertical_slice_emotional_and_systemic_loop
3/3 passed.




==============================================
= Run Summary
==============================================

Totals
------
Scripts              10
Tests                41
Passing Tests        41
Asserts             686
Time              0.142s


---- All tests passed! ----
```

---

## 5. Director Playtest Command

Run the updated Vertical Slice at `2x` crisp integer scale (`1280x720`):

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720
```

**Suggested W08-B Playtest Checklist:**
1. **Refuge Lighting & Zero-HUD:** Walk around with your personal lantern (`WASD` / Arrows); verify clean normal-map illumination, zero permanent HUD clutter, and press `Tab` / `Esc` to inspect all 4 tabs of the on-demand `StatusMenu` (including live `EN / IT` toggle in `SYSTEM`).
2. **Dark Ambient Exploration:** Listen to the new sub-bass & distant conduit dark ambient soundscape (zero MIDI melodies) in Refuge and Sector 1 Conduit.
3. **Combat Aiming, Grimoire & Dismemberment:** Engage the Sewer Rat-Mutant -> open `KINESIS` -> cast *Arterial Rupture* (`2 AP`) on `Foreclaws` via Direct Sprite Aiming -> observe the arms severing cleanly into bloody stumps + `Break +1` AP refund + zero explicit intents / zero numeric limb HP.
4. **Overcast & Emotional Payoff:** Open `OVERCAST [0 AP]`, sacrifice Elena's Core Memory, win the encounter, and return to the Refuge to witness `???`, the eroded portrait, and the dynamic heartbeat as Lucidity drops.

*Standing by on `feat/week-08` for Creative Director **Go/No-Go**.*
