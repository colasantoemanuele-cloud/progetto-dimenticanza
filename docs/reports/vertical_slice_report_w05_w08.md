# Morning Briefing Report — Autonomous Overnight Pipeline (W05 → W06 → W07 High-Craft 0 € → W08 Vertical Slice)

> **Project:** *Progetto Dimenticanza* (Godot `4.8.stable.official.6b1d9928d`, GDScript, `gl_compatibility`)  
> **Pipeline Status:** **COMPLETED — ALL 4 WEEKS & FULL W01–W08 REGRESSION PASSED (0 CIRCUIT-BREAKER HALTS)**  
> **Active Branch:** `feat/week-08` (`main` untouched at `d4af126` per Director mandate)

---

## 1. Stato Pipeline & Catena Git

| Fase | Stato | Branch | Commit Hash | Deliverable Principali |
| :--- | :---: | :--- | :---: | :--- |
| **Pre-Flight Check (W04 Baseline)** | **COMPLETED** | `feat/week-04` | `9fe8ac3` | Working tree pulito; confermati `fluidsynth`, `ffmpeg`, `FluidR3_GM.sf2`, `PIL`, `numpy`, `mido`. |
| **Settimana 05 — Esplorazione & Salvataggi** | **COMPLETED** | `feat/week-05` | `e3a7d8b` | [SPEC_EXPLORATION_SAVE.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/specs/SPEC_EXPLORATION_SAVE.md), Input Map tastiera+gamepad, `MetaSaveManager` doppio livello (`user://saves/` + `user://eye_telemetry.dat`), `PlayerController`, `MapEnemy`, `MnemonicEtcher`, `graybox_room.tscn`, `test_meta_save.gd` (`26/26` PASS). |
| **Settimana 06 — Dialoghi & Degradazione UI** | **COMPLETED** | `feat/week-06` | `7b81d04` | [SPEC_DIALOGUE_FILTER.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/specs/SPEC_DIALOGUE_FILTER.md), `DialogueFilter` (`???`, `[SAPERE]`, 4 filtri Corruzione per Banda), `strings.csv` (`EN`/`IT`), `test_degradation.dialogue`, `dialogue_balloon.tscn` (`640x360`), `test_dialogue_filter.gd` (`31/31` PASS). |
| **Settimana 07 — High-Craft Art, Shader & OST** | **COMPLETED** | `feat/week-07` | `839533f` | [STYLE_BIBLE.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/STYLE_BIBLE.md) (40 colori), `palette_lock.py` + Normal Map Sobel, 8 asset `image-generator` Reference-Matched + 8 `*_n.png`, 3 shader GLSL, OST orchestrale `FluidSynth`+`ffmpeg` (`-14 LUFS`), 7 SFX stratificati, `AudioManager` (`AudioStreamInteractive`), `LEGAL_AI_ASSET_LOG.csv`, `test_pipeline_audio_shaders.gd` (`35/35` PASS). |
| **Settimana 08 — Vertical Slice Giocabile** | **COMPLETED** | `feat/week-08` | `89efa04` *(+ report commit)* | [SPEC_VERTICAL_SLICE.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/specs/SPEC_VERTICAL_SLICE.md), `vs_beloved_memory.tres`, `vs_beloved_test.dialogue`, `vs_hub_refuge.tscn`, `vs_sector1_corridor.tscn`, `combat_scene.tscn` art+audio upgrade, `main_scene` impostata in `project.godot`, `test_vertical_slice.gd` (`36/36` PASS). |

**Vincoli Negativi Verificati:**
- `main` è fermo a `d4af126` (W01 Close + `.agents/rules/project_invariants.md`): **nessun merge su `main` effettuato**.
- `tests/unit/test_sanity.gd` 100% invariato (`git diff main -- tests/unit/test_sanity.gd` vuoto).
- Zero codice di W09+, zero proprietà `xp`/`level`, zero gergo da gamer, zero scritture fuori workspace/`user://`.

---

## 2. Output CLI Integrale GUT (Regressione Completa W01–W08)

Comando eseguito:
```bash
/home/nemo/.local/bin/godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
```

Output integrale (Exit code: `0`, `0 SCRIPT ERROR`, `0` warning, `0` orfani):
```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

---  GUT  ---
[INFO]:  using [/home/nemo/.local/share/godot/app_userdata/Progetto Dimenticanza] for temporary output.
Godot version:  4.8.0
GUT version:  9.6.1


res://tests/unit/test_combat_ap.gd
* test_adr027_fixed_two_ap_reset_and_two_ap_action_rejection
* test_adr027_break_refund_grants_plus_one_ap_strictly_once_per_turn
* test_adr027_and_adr009_overcast_zero_ap_resonant_vs_dissonant
* test_adr011_destroying_head_or_incineration_blocks_extraction
* test_adr013_lying_intents_distort_display_without_altering_real_intents
* test_collapse_episode_does_not_softlock_turn_loop
6/6 passed.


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
* test_full_combat_scene_integration_to_victory_without_softlock
1/1 passed.


res://tests/integration/test_vertical_slice.gd
* test_full_vertical_slice_emotional_and_systemic_loop
1/1 passed.




==============================================
= Run Summary
==============================================

Totals
------
Scripts              10
Tests                36
Passing Tests        36
Asserts             583
Time              0.085s


---- All tests passed! ----
```

---

## 3. Resoconto Craft Artistico & Sonoro (0 € Extra)

### Grafica Pixel Art + Normal Maps 2D (`image-generator` Nativo + `tools/palette_lock.py`)
- **Origine:** **8/8 asset generati via `image-generator` nativo di Antigravity (Nano Banana 3)** in catena **Reference-Matched** sull'ancora stilistica `portrait_beloved` (**0 fallback SVG/Pillow usati**).
- **Quantizzazione & Normal Map (`tools/palette_lock.py --verify assets/art` → `PASS`):**
  - [portrait_beloved.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/portraits/portrait_beloved.png) (`48x48`, 20/40 colori, alpha binaria) + `portrait_beloved_n.png`
  - [portrait_player.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/portraits/portrait_player.png) (`48x48`, 23/40 colori, alpha binaria) + `portrait_player_n.png`
  - [rat_mutant_combat.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/sprites/rat_mutant_combat.png) (`144x144`, 28/40 colori, alpha binaria, 4 arti anatomici nettamente distinguibili) + `rat_mutant_combat_n.png`
  - [player_sheet.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/sprites/player_sheet.png) (`96x128` = 4 dir × 3 frame `32x32` zero drift, 17/40 colori) + `player_sheet_n.png`
  - [beloved_npc.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/sprites/beloved_npc.png) (`32x32`, 18/40 colori) + `beloved_npc_n.png`
  - [mnemonic_etcher.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/sprites/mnemonic_etcher.png) (`48x48`, 23/40 colori) + `mnemonic_etcher_n.png`
  - [rat_mutant_map.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/sprites/rat_mutant_map.png) (`32x32`, 17/40 colori) + `rat_mutant_map_n.png`
  - [sector1_tileset.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/tiles/sector1_tileset.png) (`128x64`, 16/40 colori) + `sector1_tileset_n.png`
  - [light_radial.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/art/ui/light_radial.png) (`256x256` maschera radiale `PointLight2D`)
- **Normal Maps & Luci 2D:** Tutte le 8 `*_n.png` sono importate con `compress/normal_map=1` e collegate via `CanvasTexture` a `PointLight2D` (`shadow_enabled = true`) + `LightOccluder2D` + `CanvasModulate` + `GPUParticles2D` + `WorldEnvironment` Glow.
- **Auto-Ispezione Visiva:** Tutti gli 8 PNG sono stati ispezionati visivamente dopo la quantizzazione: 0 aloni magenta, 0 finte scacchiere, silhouette nitide e coerenti.
- **Shader GLSL:** [face_erasure.gdshader](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/shaders/face_erasure.gdshader), [mind_vice_glitch.gdshader](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/shaders/mind_vice_glitch.gdshader), [fog_drift.gdshader](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/shaders/fog_drift.gdshader).

### Colonna Sonora Orchestrale/Dark Ambient & SFX (`mido` + `FluidSynth` + `ffmpeg`)
- **Partiture MIDI ([compose_beta_ost.py](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tools/compose_beta_ost.py)):** 84 BPM, Re Frigio / Re Minore Armonico, lunghezza esatta 8 battute (`22.857s`) per sincronizzazione perfetta in `AudioStreamInteractive`.
- **Rendering & Mastering ([audio_convert.py](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tools/audio_convert.py)):**
  - `fluidsynth` + `/usr/share/sounds/sf2/FluidR3_GM.sf2` (Church Organ, Contrabass, Music Box, Piano, Choir Aahs, Strings/Pizzicato, Timpani, percussioni industriali).
  - `ffmpeg`: riverbero da cattedrale (`aecho`), lowpass analogico (`6800 Hz`), wrap-around della coda di riverbero per loop click-free, normalizzazione EBU R128 (`-14 LUFS`, `TP=-1.5`) in Ogg Vorbis: [bgm_exploration.ogg](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/audio/music/bgm_exploration.ogg) (`471 KB`), [bgm_combat.ogg](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/assets/audio/music/bgm_combat.ogg) (`474 KB`).
  - **7 SFX stratificati** (`.wav` masterizzati via `ffmpeg`): `sfx_step`, `sfx_ui_click`, `sfx_etcher_save`, `sfx_hit_flesh`, `sfx_part_break`, `sfx_overcast_burn`, `sfx_dialogue_blip`.
- **Tracciamento Legale ([LEGAL_AI_ASSET_LOG.csv](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/LEGAL_AI_ASSET_LOG.csv)):** 26/26 asset tracciati (`Tier 1 - Pre-Generated Visual` per i 8 PNG Nano Banana 3; `Tier 0 - Procedural/Non-AI` per Normal Map, maschera luce e tutta la musica/SFX MIT FluidR3_GM).

---

## 4. Matrice Completa dei 16 KPI Bloccanti (W05–W08)

| Settimana | # | KPI Bloccante | Esito | Evidenza Tecnica |
| :--- | :---: | :--- | :---: | :--- |
| **W05** | 1 | **Movimento & Input Dual** | **PASS** | `PlayerController` 8-dir `95 px/s` + 6 azioni in `InputMap` verificate sia tastiera sia gamepad/Steam Deck (`test_meta_save.gd`). |
| **W05** | 2 | **Salvataggio Doppio Livello** | **PASS** | `MetaSaveManager` confinato in `user://`; `slot_X.json` + `eye_telemetry.dat` indipendente con rilevamento `Alt+F4` (`unclean_shutdowns`). |
| **W05** | 3 | **Regola Incisore Mnemonico** | **PASS** | `MnemonicEtcher` salva e riduce solo `stress_sinaptico` (MAI `cap_dimenticanza` né `livello_corruzione`). |
| **W05** | 4 | **Transizione Senza Leak** | **PASS** | `graybox_room.tscn` avvia e chiude l'overlay combattimento con `0` orfani e `0 SCRIPT ERROR`. |
| **W06** | 5 | **Degradazione Live (`???` & `[SAPERE]`)** | **PASS** | Bruciare `CoreMemoryData` trasforma immediatamente Elena in `[color=#a63232]???[/color]` e corrompe `[SAPERE]` in `░▒▓█` (`test_dialogue_filter.gd`). |
| **W06** | 6 | **4 Filtri Corruzione** | **PASS** | Output distinti verificati per `BETA_GAMMA`, `THETA_DELTA`, `POST_MORTEM`, `LIMBIC_PREVERBAL`. |
| **W06** | 7 | **Localizzazione `EN <-> IT`** | **PASS** | `strings.csv` importato in `.translation` e verificato a runtime via `LocalizationManager` (tasto `[L]` attivo anche nel Vertical Slice). |
| **W06** | 8 | **Leggibilità Balloon `640x360`** | **PENDING DIRECTOR REVIEW** | `dialogue_balloon.tscn` istanziato e verificato con `test_degradation.dialogue`; validazione visiva finale al playtest. |
| **W07** | 9 | **Coerenza Palette 40 Colori** | **PASS** | `tools/palette_lock.py --verify assets/art` = `8/8` PASS (zero colori fuori palette, alpha binaria, 8 Normal Map `*_n.png`). |
| **W07** | 10 | **Shader GLSL Degradazione** | **PASS** | `face_erasure.gdshader`, `mind_vice_glitch.gdshader`, `fog_drift.gdshader` compilati e testati con uniform reali. |
| **W07** | 11 | **Audio Adattivo Seamless** | **PASS** | `AudioManager` usa `AudioStreamInteractive` (`exploration` ↔ `combat`, 84 BPM, crossfade `0.8s`), 7 SFX caricati, headless-safe. |
| **W07** | 12 | **Log Legale Steam** | **PASS** | Copertura 100% (26/26 asset) verificata programmaticamente da `test_pipeline_audio_shaders.gd`. |
| **W08** | 13 | **Loop End-to-End Completo** | **PASS** | `test_vertical_slice.gd` esegue l'intero ciclo Rifugio → Corridoio → Incisore → Combattimento → Overcast → Ritorno al Rifugio (`0` orfani, `0` errori). |
| **W08** | 14 | **Impatto Emotivo & Cancellazione Volto** | **PASS** | Dopo Overcast di `vs_beloved_memory.tres`, `DialogueFilter.is_speaker_forgotten("beloved") == true`, nome `???`, `erasure_amount == 1.0`, `cap_dimenticanza >= 25.0`. |
| **W08** | 15 | **Performance 60 FPS** | **PENDING DIRECTOR 60 FPS CHECK** | Verificare fluidità 60 FPS, luci 2D, ombre e particelle sul desktop Parrot OS durante il playtest. |
| **W08** | 16 | **Approvazione Director (Gate Vertical Slice)** | **PENDING DIRECTOR PLAYTEST** | In attesa del tuo giudizio visivo, sonoro ed emotivo sul Vertical Slice giocabile. |

---

## 5. Comando Rapido Playtest Mattutino (Parrot OS — `2x` `1280x720`)

Avvia direttamente il **Vertical Slice completo** (`main_scene` già puntata su `res://scenes/vertical_slice/vs_hub_refuge.tscn`):

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720
```

### Guida Rapida al Ciclo da 10 Minuti
1. **Il Rifugio (`vs_hub_refuge.tscn`):** Muoviti con `WASD` / Frecce / Gamepad (`[L]` alterna live `EN ↔ IT`). Avvicinati a **Elena** accanto alla lampada a olio e premi `E` / `Spazio` / `A`: osserva il suo ritratto integro (`48x48`) e il dialogo prima dell'Overcast.
2. **I Condotti del Settore 1 (`vs_sector1_corridor.tscn`):** Attraversa la porta a destra. Esplora le luci 2D ambra e verde micotico con Normal Map e ombre dinamiche, ascolta *The Loom's Corridor* (organo, contrabbasso, carillon, coro), prova l'**Incisore Mnemonico** (`E`) e poi avvicinati al **Ratto-Mutante** in pattuglia.
3. **Combattimento Anatomico (`combat_scene.tscn`):** Ascolta il crossfade sincronizzato in *Anatomical Vice* (`84 BPM`). Testa mira anatomica, Rimborso Rottura (`Telekinesis` su `Hind Legs`), `Extract [1 AP]`, poi premi **`OVERCAST [0 AP]`** e scegli di **bruciare `Elena's Tarnished Brass Locket` (`[AFFECTION]`)** con `Hematokinesis` per un **Resonant Overcast** devastante.
4. **Il Ritorno al Rifugio (Payoff Emotivo):** Una volta sconfitto il nemico (musica torna a `exploration`), rientra dalla porta sinistra al Rifugio e parla di nuovo con Elena: la sua voce resta calda e preoccupata, ma per te il suo nome è ormai **`???`** e il suo volto è cancellato dall'inchiostro ossidiana di `face_erasure.gdshader`.

---

## Gate Decisionale (Go / No-Go — Critical Vertical Slice Gate)

Tutti i 13 KPI automatizzati su W05–W08 sono **PASS** (`36/36` test, `583` asserzioni, `0` errori). Attendo il tuo **Go/No-Go** al risveglio dopo il playtest per procedere con i merge su `main` e aprire la Settimana 09.
