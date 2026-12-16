# CATALOG_CITY_GALLERIA.md — 7° Catalogo Master SSOT: Hub *La Galleria*

> **Stato:** Content Lock Settimana 10 — Single Source of Truth (SSOT) per l'Hub cittadino *La Galleria*  
> **Architettura:** 3 Zone topologiche × 20 Luoghi tipizzati (`HubLocationData` `.tres`) = **60 Luoghi**  
> **Invarianti Assoluti:**
> 1. **NO Simulatori Mnemonici** (nessun `archive_sim.tscn`): i ricordi si generano solo vivendo esperienze sulla propria pelle o estraendoli. Biblioteca Civica e Museo contengono solo carta e reperti fisici.
> 2. **NO Santuario Fisso del Papa Nero** (nessun `mentor_sanctuary.tscn`): il Papa Nero è itinerante (`PapaNeroRoamer`) e ruota solo tra i luoghi attualmente accessibili al giocatore.
> 3. **Zero Cure Gratuite al Rifugio (ADR-030):** `mid_refuge` offre solo Incisore Mnemonico (Save/Load JSON v2), deposito e Vignette della Persona Amata.

---

## 1. Le 3 Zone Topologiche (60 Luoghi)

### Zona 1 — Città di Mezzo (`MIDCITY` — `data/hub/midcity/`, 20 `.tres`)
Fascia borghese/amministrativa e snodo neutrale tra il Quartiere Alto (Nord) e i Bassifondi (Sud).

| # | `location_id` | Nome | Ruolo (`HubLocationRole`) | Note Chiave |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `mid_brass_customs` | Dogana d'Ottone | `TRANSIT_GATE` | Varco Nord verso Quartiere Alto (`up_high_customs_plaza`); controllo Bilancia del Terrore; opzione *"Insisti"* → Guardia Bianca. |
| 2 | `mid_galleria_plaza` | Piazza della Galleria | `NEUTRAL_WORLD` | Crocevia centrale; candidato **Papa Nero**. |
| 3 | `mid_refuge` | Il Rifugio | `REFUGE` | Incisore Mnemonico (Save/Load JSON v2), deposito, Vignette Persona Amata. **Zero cure HP/Lucidità.** |
| 4 | `mid_elevator_terminal` | Terminale degli Ascensori | `ELEVATOR_TERMINAL` | Accesso ai Settori clinici 1–5; reset ciclo spedizione / Saturazione Sinaptica. |
| 5 | `mid_pipe_descent` | Discesa dei Tubi | `TRANSIT_GATE` | Varco Sud verso Bassifondi (`slum_copper_underpass`). |
| 6 | `mid_murky_chalice` | Locanda "Il Calice Torbido" | `NEUTRAL_WORLD` | Lore, PNG, voci di quartiere, side quest; candidato **Papa Nero**. |
| 7 | `mid_gaslamp_avenue` | Corso dei Lampioni a Gas | `NEUTRAL_WORLD` | Arteria commerciale centrale. |
| 8 | `mid_clerks_cafe` | Caffè degli Impiegati | `NEUTRAL_WORLD` | Pettegolezzi burocratici, indizi sul 50% / false flag. |
| 9 | `mid_grey_tenements` | Caseggiato Grigio & Dormitori | `NEUTRAL_WORLD` | Edilizia popolare di fascia media. |
| 10 | `mid_district_stalls` | Mercatino Rionale | `NEUTRAL_WORLD` | Bancarelle quotidiane, reattività fase di guerra. |
| 11 | `mid_steam_laundry` | Lavanderia a Vapore & Bagni Pubblici | `NEUTRAL_WORLD` | Vapore d'ottone e panni insanguinati. |
| 12 | `mid_repair_workshop` | Officina di Riparazione Meccanica | `NEUTRAL_WORLD` | Riparazioni civili (nessun crafting). |
| 13 | `mid_funicular_station` | Stazione della Funicolare Interna | `NEUTRAL_WORLD` | **Obiettivo Guerra Civile #1** (controllo snodo logistico). |
| 14 | `mid_conduit_bridge` | Ponte dei Condotti | `NEUTRAL_WORLD` | Passerella sopraelevata sui tubi a vapore. |
| 15 | `mid_registry_office` | Ufficio dell'Anagrafe & dei Nomi | `NEUTRAL_WORLD` | Registri anagrafici cartacei e nomi cancellati (`[VOID]`). |
| 16 | `mid_militia_post` | Posto di Guardia della Milizia | `NEUTRAL_WORLD` | Pattuglie civiche; tensioni in Fase 2–3. |
| 17 | `mid_civic_library` | Biblioteca Civica & Emeroteca | `NEUTRAL_WORLD` | **Solo carta/giornali fisici** (NO simulatori mnemonici). |
| 18 | `mid_chapel_oblivion` | Cappella dell'Oblio Silente | `NEUTRAL_WORLD` | Luogo di silenzio e memorie perdute (zero cure gratuite). |
| 19 | `mid_school_orphanage` | Scuola & Orfanotrofio di Quartiere | `NEUTRAL_WORLD` | Infanzia sotto La Tela; tensione durante Fase 2–3. |
| 20 | `mid_stone_garden` | Giardino di Pietra & Fontana Asciutta | `NEUTRAL_WORLD` | Piazza periferica di sosta. |

### Zona 2 — Quartiere Alto (`UPPER_QUARTER` — `data/hub/upper_quarter/`, 20 `.tres`)
Marmo bianco, ottone lucido e ipocrisia clinica. Accesso regolato dalla **Bilancia del Terrore** in Fase 1–2; sfondato in Fase 3–4.

| # | `location_id` | Nome | Ruolo (`HubLocationRole`) | Note Chiave |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `up_high_customs_plaza` | Piazza della Dogana Alta | `TRANSIT_GATE` | Ingresso Sud da `mid_brass_customs`. |
| 2 | `up_marble_avenue` | Viale di Marmo e Ottone | `NEUTRAL_WORLD` | Arteria monumentale; candidato **Papa Nero**. |
| 3 | `up_crystal_gallery` | Galleria Coperta di Cristallo | `NEUTRAL_WORLD` | Passeggiata coperta dei patrizi. |
| 4 | `up_balcony_terrace` | Terrazza della Balconata | `NEUTRAL_WORLD` | Affaccio verticale sui livelli inferiori. |
| 5 | `up_normal_market` | Mercato Normale | `MARKET_LEGAL` | Merci legali/pulite, kit medici, Reliquie Umano Puro (**-15% sconto a 0 innesti**). |
| 6 | `up_legal_clinic` | Clinica Legale | `CLINIC_LEGAL` | Cara, cure/detox puliti, **soli innesti civili `[CYBER]` base**; rifiuta `[BIO]/[NECRO]/[ONIRICO]/[COSMICO]`. |
| 7 | `up_opera_house` | Teatro d'Opera & Sala Concerti | `LEGAL_EXPERIENCE` | **Esperienza Legale #1:** cara, 0 rischi, assuefazione lampo (`50% -> 25% -> 10% -> 0%`). |
| 8 | `up_marble_baths` | Terme di Marmo Bianco | `LEGAL_EXPERIENCE` | **Esperienza Legale #2:** cara, 0 rischi, assuefazione lampo (`50% -> 25% -> 10% -> 0%`). |
| 9 | `up_patrons_salon` | Salotto dei Patroni | `PATRON_SALON` | Aumenta `aristocrat_trust` o provoca `aristocrat_enmity`; candidato **Papa Nero**. |
| 10 | `up_secret_abattoir` | Seconda Clinica Segreta — Il Mattatoio dei Ricchi | `SECRET_ABATTOIR` | Nascosto finché `abattoir_discovered == true` (via `aristocrat_trust >= 50` oppure cattura non-letale). Estrazione sicura 100% (no Inestrattore) + **Camere delle Atrocità**. |
| 11 | `up_service_drain` | Condotto di Scarico di Servizio | `ABATTOIR_DRAIN` | **Collegamento a senso unico** verso `slum_scrap_alley` (via di fuga dall'Ala Detenzione). |
| 12 | `up_civic_council` | Palazzo del Consiglio Civico | `NEUTRAL_WORLD` | Sede dei burocrati e dei decreti di coprifuoco. |
| 13 | `up_oboli_bank` | Banca degli Oboli & Caveau | `NEUTRAL_WORLD` | **Obiettivo Guerra Civile** (finanziamenti/sequestri). |
| 14 | `up_white_guard_barracks` | Caserma della Guardia Bianca | `NEUTRAL_WORLD` | **Obiettivo Guerra Civile #2** (arsenale aristocratico). |
| 15 | `up_cathedral_light` | Cattedrale della Luce Chiara | `NEUTRAL_WORLD` | Clero ortodosso de La Tela. |
| 16 | `up_hanging_gardens` | Giardini Pensili & Orangerie | `NEUTRAL_WORLD` | Flora controllata a uso patrizio. |
| 17 | `up_medical_academy` | Accademia Medica & Anatomica | `NEUTRAL_WORLD` | Trattati di chirurgia SNC/SNP e tavole anatomiche. |
| 18 | `up_memory_museum` | Museo delle Memorie Collezionate | `NEUTRAL_WORLD` | **Solo reperti fisici/teche** (NO simulatori mnemonici). |
| 19 | `up_private_villas` | Quartiere delle Ville Private | `NEUTRAL_WORLD` | Residenze sorvegliate dei Patroni. |
| 20 | `up_founders_mausoleum` | Mausoleo delle Famiglie Fondatrici | `NEUTRAL_WORLD` | Cripte marmoree e lapidi d'ottone. |

### Zona 3 — Bassifondi (`SLUMS` — `data/hub/slums/`, 20 `.tres`)
Condotti umidi, predazione spontanea nei vicoli `[!]` e i **7 Luoghi di Perdizione (Peccati Capitali)**.

| # | `location_id` | Nome | Ruolo (`HubLocationRole`) | `[!]` | Note Chiave |
| :--- | :--- | :--- | :--- | :---: | :--- |
| 1 | `slum_copper_underpass` | Sottopasso del Rame | `TRANSIT_GATE` | `[!]` | Varco Nord da `mid_pipe_descent`; candidato **Papa Nero**. |
| 2 | `slum_town_square` | Piazza Cittadina dei Bassifondi | `NEUTRAL_WORLD` | | Cuore civile dei Bassifondi. |
| 3 | `slum_serpent_temple` | Tempio del Serpente | `NEUTRAL_WORLD` | | Culto Ouroboros / *Amor Fati*; **in cenere dalla Fase 2**. |
| 4 | `slum_community_greenhouse` | Serra Comunitaria | `NEUTRAL_WORLD` | | Colture spontanee; **avvelenata/secca dalla Fase 2**. |
| 5 | `slum_cemetery` | Cimitero dei Bassifondi | `NEUTRAL_WORLD` | | Fosse comuni e lapidi anonime. |
| 6 | `slum_landfill` | La Discarica | `NEUTRAL_WORLD` | | Ricerca disperata di singoli Oboli e rottami. |
| 7 | `slum_sewers` | Le Fogne | `NEUTRAL_WORLD` | | Smemorati, debitori, aberrazioni; **Obiettivo Guerra Civile #4**. |
| 8 | `slum_blood_alley` | Vicolo del Sangue | `NEUTRAL_WORLD` | `[!]` | Rischio agguato / predazione spontanea. |
| 9 | `slum_iron_pit` | La Fossa di Ferro | `SIN_WRATH` | | **Ira:** combattimenti reali di arti marziali su `CombatManager`. |
| 10 | `slum_blood_circle` | Circolo del Sangue | `SIN_PRIDE` | | **Superbia:** duelli al sangue / roulette russa ad alto rischio letale. |
| 11 | `slum_gold_shadow_alley` | Vicolo dell'Oro e Ombre | `NEUTRAL_WORLD` | `[!]` | Rischio agguato / borseggio. |
| 12 | `slum_brass_wheel_den` | Bisca della Ruota d'Ottone | `SIN_GREED` | | **Avarizia:** Roulette europea (0–36) giocabile; candidato **Papa Nero**. |
| 13 | `slum_spy_lodge` | Loggia degli Spioni | `SIN_ENVY` | | **Invidia:** ricatti e sabotaggi contro i Patroni (`+aristocrat_enmity`). |
| 14 | `slum_fume_flesh_court` | Corte di Fumi e Carne | `NEUTRAL_WORLD` | `[!]` | Rischio agguato / predazione spontanea. |
| 15 | `slum_rotten_velvet` | Casa di Velluto Marcio | `SIN_LUST` | | **Lussuria:** alta resa mnemonica, rischio infezione/danni/corruzione. |
| 16 | `slum_scrap_mess` | Mensa degli Scarti & Alambicchi | `SIN_GLUTTONY` | | **Gola:** carico reale su Stomaco/Fegato (`hepatic_toxicity`). |
| 17 | `slum_ether_den` | Fumeria d'Etere | `SIN_SLOTH` | | **Accidia:** crollo `Sense of Self`/Polmoni + rischio estrazione nel sonno. |
| 18 | `slum_scrap_alley` | Vicolo degli Scarti | `NEUTRAL_WORLD` | `[!]` | Punto d'arrivo a senso unico della fuga da `up_service_drain`. |
| 19 | `slum_black_market` | Mercato Nero | `MARKET_BLACK` | | Armi illegali, sieri proibiti, innesti di contrabbando (`[BIO]/[NECRO]/[ONIRICO]`); candidato **Papa Nero**. |
| 20 | `slum_illegal_clinic` | Clinica Illegale | `CLINIC_ILLEGAL` | | `SurgicalTableUI` senza limiti su tutte le 6 tipologie + asportazione Cicatrici di Soglia (rischio collaterale). |

---

## 2. Sistemi Sistemici de *La Galleria*

### 2.1 Bilancia del Terrore (`HubEconomyManager`)
- **Notorietà delle Modifiche (`get_modification_notoriety()`):** integra Corruzione, Dissociazione Somatica e peso totale degli innesti installati (U-Curve).
- **Accesso Quartiere Alto (`is_upper_quarter_accessible()`):**
  - **Fasi 1–2:** bloccato se `Corruzione >= 50%` OR `Dissociazione >= 50%` OR `peso_innesti >= 4.0`. Con la Reliquia `relic_maschera_da_medico_d_ottone` equipaggiata, la soglia sale a `< 75%` (ma resta bloccato in caso di Apoteosi mostruosa).
  - **Fasi 3–4:** la Dogana è sfondata dalla Guerra Civile (o aperta da lasciapassare se `ARISTOCRATS`).
  - **Insistenza:** se respinto alla Dogana o in un locale del Quartiere Alto, il giocatore può ritirarsi oppure **Insistere / Forzare l'ingresso** → scontro reale contro **Guardia Bianca** (`white_guard.tres`) e `+20 aristocrat_enmity`.
- **Agguati e Predazione nei Bassifondi (`get_slum_ambush_chance()`):**
  - Nei vicoli marcati `[!]`: base `45%` se Umano Puro / poche modifiche, decresce progressivamente fino a `<= 5%` per personaggi pesantemente modificati o schierati con `REVOLUTIONARIES` in Fase 3+.
  - Include **Predazione Spontanea** (`slum_predator.tres` che tenta realmente `EXTRACT` sul giocatore) o eventi di sciacallaggio su PNG intenti ad estrarsi a vicenda.

### 2.2 Esperienze Legali vs 7 Peccati Capitali vs Mattatoio
- **Saturazione Sinaptica:** max `3` esperienze per ciclo spedizione; ridotta da **Anedonia** (`-1` per ciascun Ricordo Nucleo `[PASSION]` o `[AFFECTION]` bruciato, minimo `1`).
- **Esperienze Legali (`up_opera_house`, `up_marble_baths`):** costo elevato (`25–30 Oboli`), 0% rischi, resa Ricordo Operativo con **Assuefazione Lampo**: `50% -> 25% -> 10% -> 0%`.
- **7 Luoghi di Perdizione:** resa Ricordo Operativo `85–95%`, ma **40–65% probabilità di effetti negativi reali** specifici per ciascun Peccato (danni/combattimento in Ira e Superbia, borseggio/agguato in Avarizia, `+aristocrat_enmity` in Invidia, infezione/Corruzione in Lussuria, Tossicità Epatica/Stomaco in Gola, crollo `Sense of Self`/Polmoni + rischio estrazione nel sonno in Accidia).
- **Mattatoio Segreto (`up_secret_abattoir`):**
  - **Accesso VIP (`aristocrat_trust >= 50`):** Estrazione sicura 100% su prigionieri preparati (bloccata all'Inestrattore) + **Camere delle Atrocità** (0% rischio fisico, 100% Ricordo Operativo, assuefazione bassissima `100% -> 95% -> 90%`, costo altissimo, pesante Corruzione/erosione `Sense of Self`, picco Stress di rigetto se `[AFFECTION]` intatto, `+1 elite_abattoir_uses`).
  - **Vendetta & Cattura Non-Letale (`aristocrat_enmity >= 50`):** Sicari Catturatori (`elite_captor.tres`). La sconfitta NON è Game Over: confisca equipaggiamento, genera il Ricordo Operativo traumatico *"Le cinghie di cuoio nel mattatoio"*, imposta `abattoir_discovered = true` e avvia `scenes/hub/abattoir_escape.tscn` (fuga garantita anche per Umano Puro 0-innesti senza Cinesi → recupero integrale equipaggiamento → uscita tramite `up_service_drain` verso `slum_scrap_alley`).

### 2.3 Le 4 Fasi della Città & i 5 Esiti della Guerra Civile (`CivilWarManager`)
- **Fase 1 — Pace Marcia (0–25%):** ordine apparente, Dogana rigida.
- **Fase 2 — Atrocità & Sospetto (25–50%):** Tempio del Serpente in cenere, Serra Comunitaria avvelenata, indizi forensi `beloved_false_flag_clued`.
- **Fase 3 — Guerra Civile (50–75%):** scelta schieramento (`REVOLUTIONARIES`, `NEUTRAL`, `ARISTOCRATS`), Dogana sfondata, 4 obiettivi di guerra (`funicular`, `barracks`, `abattoir_proof`, `sewers`) che spostano `war_balance` (`-100..+100`).
- **Fase 4 — Collasso delle Cuciture (75–100%):** calcolo deterministico dei **5 esiti politici**: `REV_WIN`, `REV_LOSE`, `NEUTRAL`, `ARIST_LOSE`, `ARIST_WIN`.
