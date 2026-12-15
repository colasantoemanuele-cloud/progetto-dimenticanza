# Vertical Slice Verification Report — W08-C

> **Sprint:** W08-C — Environmental Horror, 3-Tier Interactions, 6-Limb Rig, Accuracy & Combat Animations  
> **Branch:** `feat/week-08` *(unmerged — awaiting Creative Director Go/No-Go)*  
> **Engine:** Godot `4.8.stable.official.6b1d9928d` (`640x360` native crisp pixel art, `gl_compatibility`)  
> **Specs Updated:** `docs/specs/SPEC_COMBAT.md`, `docs/specs/SPEC_VERTICAL_SLICE.md`

---

## 1. Riepilogo Completo degli 8 Punti del Playtest

| # | Area / Requisito Director | Stato | Implementazione Principale |
| :---: | :--- | :---: | :--- |
| **1A** | **Ambienti Horror Ricchi (fine stanze vuote & pavimento ripetuto)** | **DONE** | Rifatti `assets/art/tiles/sector1_tileset.png` (+ `_n.png`, `256x128`, 40-color Master Palette: 8 varianti pavimento non ripetitive + muri gotici perimetrali con archi, tubi in ottone, cavi organici, crepe) e creata `assets/art/props/sector1_props.png` (+ `_n.png`). `VsRoomBuilder` assembla griglie tile-by-tile senza ripetizione; porte piatte sostituite da **portali/archi gotici in acciaio e pietra** con luce filtrante; popolate entrambe le stanze con tavolo operatorio insanguinato, teche specimen con organi, catene, casse mediche, lampade a gas, pilastri gotici scolpiti, cadavere accasciato, graffiti, reliquiario clinico — tutti con collisioni `StaticBody2D` e `LightOccluder2D`. |
| **1B** | **Sistema Data-Driven `WorldInteractable` a 3 Categorie** | **DONE** | Creati `src/data/interactable_data.gd` (`InteractableData`, enum `InteractionOutcomeType`: `GOOD_MINOR`, `GOOD_MAJOR`, `NEUTRAL`, `BAD_IMMEDIATE`, `BAD_DELAYED`) e `src/exploration/world_interactable.gd` (`WorldInteractable`). Inseriti 7 `.tres` in `data/interactables/` tra Rifugio e Corridoio: **Buona Minore** (*Cassetta chirurgica* -> +1 Benda, +6 Oboli), **Buona Maggiore Multi-Step** (*Cadavere con Chiave a Valvola d'Ottone* nel Corridoio -> sblocca *Reliquiario Sigillato* nel Rifugio -> +25 Oboli, +18 `[KNOWLEDGE]`, +1 Neuro-Soppressore), **2 Neutre** (*Condensatore a vetro torbido*, *Graffiti incisi sulla pietra*), **Cattiva Immediata** (*Fiala Micotica Pulsante* -> -12 HP, +10 Corruzione, flag `status_bleed`), **Cattiva Differita** (*Medaglione di Elena* -> flag silenzioso `elena_trust_broken = true` che attiva il ramo di dialogo ostile/sospettoso in `dialogue/vs_beloved_test.dialogue`). |
| **2** | **Fix `MID LUCID` + Banner Estrattore Esplicito** | **DONE** | Barra superiore separata nettamente: `DIST: MID   \|   MIND: LUCID` (zero `MID LUCID` affiancati). In modalità `[EXTRACT]`, `ExtractBanner` sopra lo sprite mostra Estrattore attuale (`EXTRACTOR: DRUID [LIMBIC PREVERBAL]`), requisiti esatti della Banda e stato live (`[OK] Animal   \|   [OK] Brain Intact` o `[BLOCKED] Brain Shattered`). `AimHintLabel` spostato nella fascia superiore dedicata (zero sovrapposizione con gambe o mirino). |
| **3** | **Smembramento Singolo 6 Parti, Coda Protetta & Gore Realistico** | **DONE** | `GameEnums.AnatomicalSlot` aggiornato a 6 slot indipendenti (`HEAD`, `LEFT_ARM`, `RIGHT_ARM`, `TORSO`, `LEFT_LEG`, `RIGHT_LEG`), `test_rat_mutant.tres` aggiornato a 6 parti, `Wide Cleave [2 AP]` come unico colpo multi-parte esplicito. `tools/slice_anatomical_rig.py` completamente rifatto: coda 100% protetta su `torso_base.png` (incluso ponte dietro la caviglia destra così mozzare entrambe le gambe lascia la coda integra!); rimossi tutti gli ovali rossi cartoon e sostituiti da ferite organiche lungo la reale sutura anatomica in cremisi scuro/nero-sangue Master Palette (`#24070c`, `#4d1018`, `#7a1c24`) con schegge d'osso 1–2px e sottili colature verticali. Layer e compositi ispezionati visivamente. |
| **4** | **Sistema di Precisione (`HIT / MISS`) & Decapitazione Difficilissima** | **DONE** | Motore di precisione deterministico con `rng` iniettabile in `CombatManager` per giocatore e nemico. `HEAD` ha `evasion_penalty = -0.60` (~25% da in piedi, tag `[VERY HARD]`); 1 gamba recisa (`STAGGERED`) aggiunge `+0.25`; entrambe le gambe recise (`PRONE`) aggiungono `+0.65` (~90%, tag `[EXPOSED]`). Anche il nemico può mancare (`GUARD` -0.25, `FAR` -0.20, arto danneggiato -0.12, `PRONE` -0.15). Overcast, Coagulate, Spatial Ward e Finish Off sono `is_sure_hit = true`. |
| **5** | **Decapitazione Letale & Stato `ENEMY_INCAPACITATED`** | **DONE** | Distruggere la Testa (`is_brain_housing`) uccide immediatamente il nemico (`VICTORY` + animazione di crollo) ma distrugge il cervello bloccando l'Estrazione. Recidere tutte le parti offensive (es. entrambe le zampe anteriori) mentre Testa e Torso sono vivi attiva `CombatState.ENEMY_INCAPACITATED` e apre `IncapacitatedPanel` con scelte a `0 AP`: **`[FINISH OFF]`** (uccisione pulita che preserva il cervello), **`[EXTRACT]`** (estrazione sicura se Banda compatibile), **`[LEAVE IT]`** (lascia il nemico agonizzante chiudendo lo scontro). |
| **6** | **Animazioni Dedicate per Ogni Azione (`CombatVFXController`)** | **DONE** | Creato `src/combat/combat_vfx_controller.gd` con blocco input breve (`0.35s–0.65s`, istantaneo con `instant_vfx = true` in headless). Animazioni distinte per `Slash`, `Severing Cut`, `Charged SNP Blow`, `Wide Cleave`, tutte e 4 le magie di Ematocinesi (`Blood Lance`, `Coagulate`, `Arterial Rupture`, `Crimson Siphon`) + Telecinesi, tutte e 4 le Bande di Estrazione (`LIMBIC_PREVERBAL`, `BETA_GAMMA`, `THETA_DELTA`, `POST_MORTEM`), `Overcast`, Oggetti, `Guard`, Cambio Distanza (scaling fisico del rig `MELEE 1.14x / MID 1.0x / FAR 0.80x`), Lunge/graffio nemico e animazione `MISS` con scarto laterale, etichetta fluttuante e nuovo foley `assets/audio/sfx/sfx_miss.wav`. |
| **7** | **Copertura GUT Completa & Compliance Provenance** | **DONE** | Suite espansa a **46/46 test PASS (813 asserzioni)** su 10 script; `LEGAL_AI_ASSET_LOG.csv` aggiornato con props, 6-limb rig layers e `sfx_miss.wav`; palette verification `OK` al 100% su tileset e props (`0` errori, `0` warning critici, `0` orfani). |

---

## 2. KPI Verification Table

| KPI | Target | Risultato Misurato | Stato |
| :--- | :--- | :--- | :---: |
| Headless Resource Import (`--headless --import --quit`) | Exit `0`, `0 SCRIPT ERROR` | Exit `0`, `0 SCRIPT ERROR` | **PASS** |
| GUT Test Scripts & Cases | `100% PASS` | **10 scripts, 46/46 tests, 813 assertions** | **PASS** |
| Script Errors / Critical Warnings / Orphans | `0 / 0 / 0` | **`0 / 0 / 0`** | **PASS** |
| 40-Color Master Palette Compliance (`tiles` & `props`) | `100%` binary alpha | `sector1_tileset.png` (31/40), `sector1_props.png` (32/40) | **PASS** |
| `LEGAL_AI_ASSET_LOG.csv` Coverage | `100%` generated assets | Verified automatically in `test_pipeline_audio_shaders.gd` | **PASS** |
| 6-Limb Rig Visual Inspection (tail intact, zero cartoon ovals) | Manual QA Pass | Inspected `rat_rig_qa_sheet.png` (5 states verified) | **PASS** |

---

## 3. Output Integrale GUT Headless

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
* test_adr027_v2_break_refund_on_limb_mutilation_and_resonance_max_once_per_turn
* test_adr027_v2_hematokinesis_four_distinct_spells
* test_adr027_v2_descriptive_part_states_and_fractured_hallucination
* test_adr027_and_adr009_overcast_zero_ap_sure_hit_resonant_vs_dissonant
* test_adr011_incineration_blocks_extraction
* test_collapse_episode_does_not_softlock_turn_loop
10/10 passed.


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
4/4 passed.


==============================================
= Run Summary
==============================================

Totals
------
Scripts              10
Tests                46
Passing Tests        46
Asserts             813
Time              0.266s


---- All tests passed! ----
```

---

## 4. Comando Playtest (Creative Director)

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720
```

**Checklist rapida di verifica durante il playtest:**
1. **Rifugio:** osserva pavimento non ripetuto, muri gotici, portale ad arco ad est, tavolo operatorio/teche/pilastri con ombre dinamiche; prova la **Cassetta Chirurgica** (*Good Minor*), il **Condensatore** (*Neutral*), il **Reliquiario Sigillato** (bloccato), e opzionalmente il **Medaglione di Elena** (*Bad Delayed* -> parla con Elena per verificare la reazione ostile).
2. **Corridoio Settore 1:** ispeziona i **Graffiti** (*Neutral*), recupera la **Chiave a Valvola d'Ottone** dal **Cadavere** (*Good Major Step 1* -> torna al Reliquiario nel Rifugio per sbloccare Step 2), tocca opzionalmente la **Fiala Micotica** (*Bad Immediate*), usa l'**Incisore Mnemonico**, poi ingaggia il Rat-Mutant.
3. **Combattimento:** controlla la barra `DIST: MID | MIND: LUCID`, premi `[EXTRACT]` per verificare il Banner Estrattore con requisiti e stato live, prova a mirare alla Testa da in piedi (`[VERY HARD]`), recidi le gambe una alla volta (la coda resta intatta e la Testa passa a `[EXPOSED]`), oppure recidi entrambe le zampe anteriori per entrare in **`ENEMY_INCAPACITATED`** e scegliere tra `[FINISH OFF]`, `[EXTRACT]` o `[LEAVE IT]`. Osserva le animazioni VFX per ogni attacco/magia/estrazione/miss e lo scaling fisico al cambio distanza.

---

**Gate:** In attesa del **Go/No-Go** del Creative Director su `feat/week-08` prima di qualsiasi merge su `main` o avvio della Settimana 09.
