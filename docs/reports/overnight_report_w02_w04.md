# Morning Briefing Report — Autonomous Overnight Pipeline (W01 Close → W02 → W03 → W04)

> **Project:** *Progetto Dimenticanza* (Godot `4.8.stable.official.6b1d9928d`, GDScript, `gl_compatibility`)  
> **Pipeline Status:** **COMPLETED (ALL GATES PASSED — ZERO CIRCUIT-BREAKER HALTS)**  
> **Active Branch:** `feat/week-04` (`main` untouched after W01 Close per Director mandate)

---

## 1. Stato Pipeline & Catena Git

| Fase | Stato | Branch | Commit Hash | Note |
| :--- | :---: | :--- | :---: | :--- |
| **Step 0 — Chiusura W01 & Governance** | **COMPLETED** | `main` | `d4af126` | Merge `--ff-only` di `feat/week-01` (`0b20701`) su `main`; `.antigravity/rules.md` migrato in [project_invariants.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/.agents/rules/project_invariants.md) con frontmatter `trigger: always_on`. |
| **Settimana 02 — Data-Driven & Autoload** | **COMPLETED** | `feat/week-02` | `cba76a6` | [SPEC_DATA_RESOURCES.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/specs/SPEC_DATA_RESOURCES.md), `GameEnums`, 7 classi `Resource`, `GameState`, `LocalizationManager`, `test_resources.gd` (`9/9` PASS). |
| **Settimana 03 — Morsa Mentale & Estrazione** | **COMPLETED** | `feat/week-03` | `1163527` | [SPEC_MIND_VICE.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/specs/SPEC_MIND_VICE.md), `MindViceManager`, `ExtractionSystem`, `mind_vice_bar.tscn`, 4 screenshot PNG via Xvfb, `test_mind_vice.gd` + `test_extraction.gd` (`14/14` PASS). |
| **Settimana 04 — Combattimento Anatomico** | **COMPLETED** | `feat/week-04` | `01d0898` | [SPEC_COMBAT.md](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/specs/SPEC_COMBAT.md), `EnemyAIController`, `CombatManager`, `test_rat_mutant.tres`, `combat_scene.tscn`, `test_combat_ap.gd` + `test_combat_loop.gd` (`21/21` PASS). |

**Vincoli Negativi Verificati:**
- `main` contiene esclusivamente W01 + migrazione regole (`d4af126`); `feat/week-02`, `feat/week-03`, `feat/week-04` **NON** sono stati uniti su `main`.
- `tests/unit/test_sanity.gd` è 100% invariato rispetto a `main` (`git diff main -- tests/unit/test_sanity.gd` vuoto).
- Zero proprietà `xp`/`level`, zero compagni in combattimento, zero codice di W05+, zero file residui in `user://test_tmp/`.

---

## 2. Output CLI Integrale GUT (Regressione Completa W01–W04)

Comando eseguito:
```bash
/home/nemo/.local/bin/godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
```

Output integrale (Exit code: `0`, `0 SCRIPT ERROR`, `0` warning critici):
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


res://tests/unit/test_extraction.gd
* test_adr003_ninety_nine_percent_rule_small_medium_large_costs
* test_adr032_and_adr011_full_five_by_five_extraction_matrix
2/2 passed.


res://tests/unit/test_mind_vice.gd
* test_adr001_forgetfulness_is_strictly_irreversible
* test_adr013_all_four_thresholds_and_signals
* test_mind_vice_bar_widget_syncs_with_autoload
3/3 passed.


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




==============================================
= Run Summary
==============================================

Totals
------
Scripts               6
Tests                21
Passing Tests        21
Asserts             371
Time              0.035s


---- All tests passed! ----
GUT 9.7.1:  https://github.com/bitwes/Gut/releases/tag/v9.7.1 is now available!
```

---

## 3. Matrice Completa dei 12 KPI Bloccanti

| Settimana | # | KPI Bloccante | Esito | Evidenza Tecnica |
| :--- | :---: | :--- | :---: | :--- |
| **W02** | 1 | **Copertura Risorse** | **PASS** | Tutte e 7 le `Resource` (`CoreMemoryData`, `KinesisData`, `AnatomicalPartData`, `EnemyData`, `ImplantData`, `OriginData`, `HubLocationData`) + `GameEnums` serializzate/ricaricate in `user://test_tmp/*.tres` con cleanup automatico ([test_resources.gd](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tests/unit/test_resources.gd)). |
| **W02** | 2 | **Vincolo SNC** | **PASS** | `GameState` blocca 3ª Cinesi e 2ª Banda Estrattiva (`ADR-006`); *Il Guscio* blocca estrazione ma consente sblocco Cinesi (`ADR-032`). |
| **W02** | 3 | **Zero XP** | **PASS** | Ispezione programmatica via `GameState.get_property_list()` conferma assenza totale di proprietà `xp`, `exp`, `experience_points`, `level`, `character_level` (`ADR-029`). |
| **W02** | 4 | **Test Suite** | **PASS** | `test_resources.gd` (6/6) + regressione `test_sanity.gd` (3/3) + `LocalizationManager` English-first (`en` default + switch `it` + segnale `locale_changed`). |
| **W03** | 5 | **Irreversibilità** | **PASS** | `MindViceManager.cap_dimenticanza` protetta da setter monotono: decrementi, delta negativi, `purge_corruption()` e `recover_synaptic_stress()` non la riducono mai (`ADR-001`). |
| **W03** | 6 | **Regola 99%** | **PASS** | `ExtractionSystem.calculate_cast_cost()` garantisce `exo_used <= total_cost * 0.99` e `personal_required >= max(1.0, total_cost * 0.01)` su costi piccoli, medi e grandi (`ADR-003`). |
| **W03** | 7 | **Banda Unica** | **PASS** | Matrice completa 5 Bande × 5 Stati Biologici + controllo `brain_intact == false` verificati in [test_extraction.gd](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tests/unit/test_extraction.gd) (`ADR-011`, `ADR-032`). |
| **W03** | 8 | **Soglie & Segnali** | **PASS** | Tutte e 4 le soglie (`LUCID`, `CRACKED`, `FRACTURED`, `COLLAPSE`), segnali (`mind_vice_updated`, `threshold_changed`, `collapse_triggered`, `empty_shell_reached`), sync widget [mind_vice_bar.tscn](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/scenes/ui/mind_vice_bar.tscn) e 4 screenshot reali generati via Xvfb. |
| **W04** | 9 | **Economia 2 AP** | **PASS** | Reset fisso a `2 AP`/turno, rifiuto azioni da `2 AP` con `1 AP`, e Rimborso di Rottura (`+1 AP`) rigorosamente limitato a **1 sola volta/turno** ([test_combat_ap.gd](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tests/unit/test_combat_ap.gd), `ADR-027`). |
| **W04** | 10 | **Overcast 0 AP** | **PASS** | Eseguibile a `0 AP`, brucia permanentemente il `CoreMemoryData` (`is_burned = true`), aumenta `cap_dimenticanza` irreversibilmente e differenzia Risonanza (danno massimo, 0 Corruzione) vs. Dissonanza (danno ridotto + picco Corruzione/Stress). |
| **W04** | 11 | **Cervello Intatto** | **PASS** | Distruggere `HEAD` (`is_brain_housing = true`) o incenerire con Cinesi (`can_incinerate_corpse = true`) imposta `is_enemy_brain_intact() == false` e blocca/disabilita `EXTRACT` (`ADR-011`). Intenti distorti a Lucidità `<= 30%` senza alterare gli intenti reali (`ADR-013`). |
| **W04** | 12 | **Game Feel** | **PENDING DIRECTOR PLAYTEST** | Arena graybox giocabile a `640x360` ([combat_scene.tscn](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/scenes/combat/combat_scene.tscn)) contro [test_rat_mutant.tres](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/data/enemies/test_rat_mutant.tres) verificata fino a `VICTORY` senza softlock in [test_combat_loop.gd](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tests/integration/test_combat_loop.gd). In attesa del playtest mattutino del Director. |

### Anteprima Visiva delle 4 Soglie della Morsa Mentale (Screenshot + Proporzioni)
Screenshot PNG reali renderizzati via `xvfb-run` + [capture_mind_vice_states.gd](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/tools/capture_mind_vice_states.gd):
- **LUCID (`80%`):** [mind_vice_lucid.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/reports/screenshots/mind_vice_lucid.png)
- **CRACKED (`45%`):** [mind_vice_cracked.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/reports/screenshots/mind_vice_cracked.png)
- **FRACTURED (`20%`):** [mind_vice_fractured.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/reports/screenshots/mind_vice_fractured.png)
- **COLLAPSE (`0%`):** [mind_vice_collapse.png](file:///home/nemo/VIDEOGIOCO_DIMENTICANZA/docs/reports/screenshots/mind_vice_collapse.png)

```text
Legenda:  # = Corruzione/Dissociazione (SX, Cremisi)   = = Lucidità (Centro, Ambra/Avorio)
          . = Stress Sinaptico (Spazio compresso)      _ = Vuoto/Dimenticanza (DX, Ossidiana)

LUCID     [####============================================____]  COR:10% | LUC:80% | VOID:10%
CRACKED   [##########==================....________]                COR:25% | LUC:45% | VOID:20%
FRACTURED [################========....____________]                COR:40% | LUC:20% | VOID:30%  (UI LIES!)
COLLAPSE  [####################....________________]                COR:50% | LUC:0%  | VOID:40%  (BREAKDOWN!)
```

---

## 4. Comando Rapido Playtest Mattutino (Parrot OS)

Dal terminale, esegui questo comando per aprire immediatamente l'arena di combattimento anatomico in finestra `2x` (`1280x720`, scaling intero da `640x360`) contro *Sewer Rat-Mutant*:

```bash
cd /home/nemo/VIDEOGIOCO_DIMENTICANZA && /home/nemo/.local/bin/godot --resolution 1280x720 res://scenes/combat/combat_scene.tscn
```

### Checklist Rapida Playtest (5 Minuti)
1. **Mira Anatomica & Intenti:** Clicca le 4 parti (`Cranium`, `Foreclaws`, `Bloated Torso`, `Hind Legs`) e osserva gli intenti telegrafati.
2. **Rimborso di Rottura (`+1 AP`, max 1/turno):** Passa la Cinesi attiva a `Telekinesis [SPACE]` e colpisci `Hind Legs` (`Weak:[SPACE]`) -> verifica il rimborso `+1 AP` e lo stato `BREAK:USED`.
3. **Estrazione & Cervello Intatto:** Usa `Extract [1 AP]` sul ratto (`ANIMAL` + banda demo `LIMBIC_PREVERBAL`) prima e dopo aver distrutto `Cranium (Brain)` (o aver incenerito con `Pyrokinesis`) -> verifica che `Extract` si disabiliti automaticamente.
4. **Overcast (`0 AP`):** Consuma entrambi gli AP (`AP:0/2`), poi clicca `OVERCAST [0 AP]`, confronta un Ricordo Nucleo `RESONANT` vs `DISSONANT` e osserva la Morsa Mentale stringersi irreversibilmente da destra (`VOID`) e gli intenti diventare `?!...?!` sotto il 30% di Lucidità.

---

## Gate Decisionale (Go / No-Go)

Pipeline autonoma completata senza errori. In attesa del tuo **Go/No-Go** mattutino dopo il playtest per approvare il merge sequenziale su `main` (`feat/week-02` → `feat/week-03` → `feat/week-04`) e autorizzare la Settimana 05.
