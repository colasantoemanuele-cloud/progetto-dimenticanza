# SPEC_HUB_GALLERIA.md — Specifiche Tecniche Settimana 10 (Hub *La Galleria*)

> **Riferimento SSOT:** `docs/design/CATALOG_CITY_GALLERIA.md`, `docs/BIBLE_v1.1.md`, `AGENTS.md` (ADR-014, ADR-030)  
> **Branch:** `feat/week-10`  
> **Target Risoluzione UI:** HD `1280x720` (`canvas_items`, `keep`), stile gotico-clinico (`STYLE_BIBLE.md` + `UICorruptionDirector`).

---

## 1. Architettura Data-Driven & Invarianti

- **60 Luoghi su 3 Zone (Zero Scene Duplicate):**
  - `res://data/hub/midcity/*.tres` (20 `HubLocationData`)
  - `res://data/hub/upper_quarter/*.tres` (20 `HubLocationData`)
  - `res://data/hub/slums/*.tres` (20 `HubLocationData`)
  - Generati deterministicamente da `tools/generate_hub_locations.py` e validati da `tests/unit/test_hub_locations_integrity.gd`.
- **Divieti Strutturali Verificati da Test:**
  - Nessun file o riferimento a `archive_sim.tscn` / simulatori mnemonici.
  - Nessun file o riferimento a `mentor_sanctuary.tscn` / santuario fisso del Papa Nero.
  - Zero cure gratuite di HP o Lucidità in `mid_refuge` (ADR-030).
- **Grafo Topologico:**
  - Tutti i collegamenti `connected_location_ids` sono bidirezionali, con l'unica eccezione di `up_service_drain -> slum_scrap_alley` (uscita a senso unico dal Mattatoio Segreto verso i Bassifondi).
  - Tutte le 3 zone sono mutuamente raggiungibili tramite i 2 varchi principali (`mid_brass_customs <-> up_high_customs_plaza`, `mid_pipe_descent <-> slum_copper_underpass`) e la via di fuga a senso unico.

---

## 2. Estensioni Enum, Resource & Persistenza

### 2.1 `src/data/game_enums.gd`
- `CityZone`: `MIDCITY`, `UPPER_QUARTER`, `SLUMS`
- `CityPhase`: `PHASE_1_ROTTEN_PEACE`, `PHASE_2_ATROCITY`, `PHASE_3_CIVIL_WAR`, `PHASE_4_SEAMS_COLLAPSE`
- `CivilWarStance`: `NONE`, `REVOLUTIONARIES`, `NEUTRAL`, `ARISTOCRATS`
- `CivilWarOutcome`: `UNDECIDED`, `REV_WIN`, `REV_LOSE`, `NEUTRAL`, `ARIST_LOSE`, `ARIST_WIN`
- `HubLocationRole`: `TRANSIT_GATE`, `REFUGE`, `NEUTRAL_WORLD`, `MARKET_LEGAL`, `MARKET_BLACK`, `CLINIC_LEGAL`, `CLINIC_ILLEGAL`, `LEGAL_EXPERIENCE`, `SIN_WRATH`, `SIN_GREED`, `SIN_LUST`, `SIN_ENVY`, `SIN_GLUTTONY`, `SIN_SLOTH`, `SIN_PRIDE`, `PATRON_SALON`, `SECRET_ABATTOIR`, `ABATTOIR_DRAIN`, `ELEVATOR_TERMINAL`

### 2.2 `src/data/hub_location_data.gd`
Estende i campi esistenti mantenendo 100% compatibilità retroattiva (`test_resources.gd`):
- `zone: GameEnums.CityZone`
- `role: GameEnums.HubLocationRole`
- `connected_location_ids: Array[StringName]`
- `map_coords: Vector2`
- `has_street_ambush_risk: bool`
- `is_papa_nero_candidate: bool`
- `is_hidden_until_discovered: bool`
- `is_one_way_exit: bool`
- `phase_descriptions: Dictionary` (`int(CityPhase) -> String`)

### 2.3 `src/autoload/game_state.gd` & `src/autoload/meta_save_manager.gd` (JSON v2)
Nuovi campi persistenti serializzati in `hub_galleria` dentro il payload JSON v2:
- `city_phase`, `current_city_zone`, `current_hub_location_id`
- `aristocrat_trust`, `aristocrat_enmity`
- `abattoir_discovered`, `abattoir_vip_access`, `elite_abattoir_uses`
- `legal_experience_habituation`, `sin_experience_habituation`, `abattoir_habituation`
- `hub_saturation_used`
- `civil_war_stance`, `war_balance`, `war_objectives_completed`, `civil_war_outcome`
- `papa_nero_location_id`
- `beloved_false_flag_clued`

---

## 3. Core Systems (`src/systems/`)

1. **`src/systems/hub_economy_manager.gd` (Autoload `HubEconomyManager`):**
   - Carica e indicizza tutti i 60 `.tres` (`get_location()`, `get_locations_in_zone()`, `get_all_locations()`).
   - Bilancia del Terrore: `get_modification_notoriety()`, `is_upper_quarter_accessible()`, `get_slum_ambush_chance()`, `try_enter_location()`, `insist_against_denial()` (avvia scontro Guardia Bianca + `+20 aristocrat_enmity`).
   - Saturazione Sinaptica & Anedonia: `get_max_cycle_saturation()`, `get_remaining_saturation()`, `reset_cycle_saturation()`.
   - Esperienze Legali (`perform_legal_experience()`) con assuefazione `50% -> 25% -> 10% -> 0%`.
   - 7 Peccati Capitali (`perform_sin_experience()`) con resa `85–95%` e rischi concreti `40–65%` su HP, infezioni, Tossicità Epatica (`SIN_GLUTTONY`), `Sense of Self`/sonno (`SIN_SLOTH`), `aristocrat_enmity` (`SIN_ENVY`), borseggio/agguati (`SIN_GREED`), duelli (`SIN_PRIDE`/`SIN_WRATH`).
   - 2 Mercati (`get_legal_market_catalog()`, `get_black_market_catalog()`, `buy_market_item()`, sconto `15%` Umano Puro al Mercato Normale).
   - 2 Cliniche (`can_legal_clinic_install_graft()`, `use_legal_clinic_treatment()`, `use_illegal_clinic_scar_excision()`).
   - Predazione spontanea nei Bassifondi (`roll_slum_street_event()`).
2. **`src/systems/papa_nero_roamer.gd`:**
   - `rotate_location(rng)` seleziona solo tra `is_papa_nero_candidate` accessibili al giocatore (mai inaccessibile, anti-softlock).
   - `upgrade_spell_rank(spell_id, obol_cost)` (Rank 1→3 con `ap_cost` invariante), `unlock_path_spell_tier1()`, `unlock_specialization_tier2(spec_id)`.
3. **`src/systems/fight_pit_manager.gd`:**
   - Gestisce i 3 lottatori (`pit_brawler.tres`, `pit_iron_grappler.tres`, `pit_champion.tres`), quota iscrizione, regole da fossa, integrazione `CombatManager`, premio Oboli e Ricordo Operativo di Ira.
4. **`src/systems/abattoir_and_capture_system.gd`:**
   - Sblocco VIP (`aristocrat_trust >= 50`), Estrazione sicura 100% (negata all'Inestrattore), Camere delle Atrocità (0% rischio fisico, 100% Ricordo Operativo, assuefazione bassissima, rigetto Stress se `[AFFECTION]` intatto).
   - Sicari Catturatori (`elite_captor.tres`), sconfitta non-letale → confisca equipaggiamento, Ricordo Operativo *"Le cinghie di cuoio nel mattatoio"*, `abattoir_discovered = true`, fuga zero-softlock (Forza / Innesto / Cinesi) + recupero integrale equipaggiamento + uscita `up_service_drain -> slum_scrap_alley`.
5. **`src/systems/civil_war_manager.gd`:**
   - Transizione tra le 4 `CityPhase`, scelta `CivilWarStance` da Fase 3, 4 obiettivi di guerra (`funicular`, `barracks`, `abattoir_proof`, `sewers`), risoluzione deterministica dei 5 `CivilWarOutcome` (`REV_WIN`, `REV_LOSE`, `NEUTRAL`, `ARIST_LOSE`, `ARIST_WIN`).

---

## 4. Scene UI & Interattività (`scenes/hub/`)

1. **`scenes/hub/galleria_city.tscn` + `src/hub/galleria_city_controller.gd`:**
   - Minimappa interattiva a 20 nodi per zona corrente con linee di collegamento, badge `[!]`, indicatore Papa Nero, indicatore Dogana/Scarico.
   - Pannello luogo dinamico per Fase 1–4, `CivilWarStance`, reattività Morsa Mentale / Amnesia (`???` su prezzi se `op_currency_oboli` bruciato, mappa svuotata se `[SPACE]` bruciato, insegne `???` se `[KNOWLEDGE]` bruciato, visione cadaverica Necromante `>= 50%`), profili `UICorruptionDirector` e `DialogueFilter`.
   - Pannelli/overlay integrati per Rifugio (Incisore JSON v2, 0 cure), Mercati, Cliniche (`surgical_table_ui.tscn`), Salotto Patroni, Mattatoio VIP, Papa Nero, Fossa di Ferro (`combat_scene.tscn`), Roulette (`vice_casino.tscn`) e Fuga (`abattoir_escape.tscn`).
   - Barra di test discreta per ispezionare al volo Fase 1 / 2 / 3 / 4.
2. **`scenes/hub/vice_casino.tscn` + `src/ui/roulette_minigame.gd`:**
   - Roulette europea 0–36 giocabile (mouse + tastiera/gamepad): Rosso/Nero (`2x`), Pari/Dispari (`2x`), Dozzine (`3x`), Numero Secco (`36x`), puntate in Oboli reali (mascherate `???` se `op_currency_oboli` bruciato), storico numeri, generazione Ricordo Operativo ad alta posta e rischio agguato/borseggio.
3. **`scenes/hub/abattoir_escape.tscn` + `src/hub/abattoir_escape_controller.gd`:**
   - Sequenza giocabile completa: risveglio legato → liberazione (Forza / Innesto / Cinesi) → recupero armadietto sequestri → vendetta/evasione → uscita a senso unico verso `slum_scrap_alley`.

---

## 5. Verifica GUT Obbligatoria
- `tests/unit/test_hub_locations_integrity.gd`
- `tests/integration/test_hub_rules.gd`
- `tests/unit/test_roulette_minigame.gd`
- `tests/integration/test_fight_pit.gd`
- `tests/integration/test_abattoir_capture_escape.gd`
- `tests/unit/test_civil_war_manager.gd`
- **Criterio di accettazione:** 100% PASS, 0 `SCRIPT ERROR`, 0 Orphans.
