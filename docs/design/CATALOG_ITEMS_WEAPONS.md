# CATALOG_ITEMS_WEAPONS — Blocco 5: Item, Armi, Armature, Consumabili & Reliquie

* **Stato:** Content Lock Approvato — Versione Espansa (Fase 2.5)
* **Regola Design:** **NO Crafting.** Tutti gli oggetti si trovano in mappa, si acquistano o si recuperano da nemici élite/boss e teche `Buono Maggiore`, preservando tensione e coerenza con l'Amnesia Operativa (`???`).
* **Sistemi Godot Target:** `InventorySystem`, `ItemData`, `WeaponData`, `ArmorData`, `BodyAnatomySystem`, `MemoryChainManager`

---

## 1. Arsenale — 28 Armi Fisiche (Tier 1–4)

*Legenda:* `Sever` = moltiplicatore amputazione (`1.0x` standard, `1.5x+` amputatore). `2H` = richiede entrambe le mani.

### 1.1 Lame Chirurgiche & Taglio (`MELEE` — Tier 1–2)

| Arma | Portata | Danno | `Sever` | Effetto Speciale |
| :--- | :---: | :---: | :---: | :--- |
| **Bisturi da Autopsia** | `MELEE` | Basso | `1.3x` | `+12%` precisione su arti piccoli/`HEAD`; applica *Sanguinamento*; preserva cranio colpendo Torso. |
| **Falcetto da Raccolta** | `MELEE` | Medio | `1.4x` | `+15%` danno contro creature organiche/micotiche; recide tendini delle gambe. |
| **Stiletto d'Ottone** | `MELEE` | Basso | `1.0x` | Ignora 40% armature leggere; `+10%` precisione contro `Guardia`. |
| **Sega da Ossa Chirurgica** | `MELEE` | Medio | `1.8x` | Altissima amputazione su arti feriti/lussati; `-8%` precisione base. |
| **Mannaia da Macello** *(2H)* | `MELEE` | Alto | `1.6x` | Fendente pesante `2 AP` che può abbattere `PRONE`. |
| **Lama a Filo Caldo** *(Tier 2)* | `MELEE` | Alto | `1.5x` | Cauterizza taglio (no emorragia), ignora corazze d'ottone/osso e infligge ustione. |

### 1.2 Contundenti & Controllo (`MELEE / MID` — Tier 1–2)

| Arma | Portata | Danno | `Sever` | Effetto Speciale |
| :--- | :---: | :---: | :---: | :--- |
| **Chiave Pesante d'Ottone** | `MELEE` | Medio | `0.6x` | Applica `STAGGERED` su gambe/Torso; incapacita senza spaccare il cranio. |
| **Manganello a Scarica** | `MELEE` | Medio | `0.4x` | Danno elettrico extra su cyber/bagnati; stordisce un arto per 1 turno. |
| **Mazza da Demolizione** *(2H)* | `MELEE` | Altissimo | `0.8x` | Spezza armature/ossa (`-2 DR` permanente all'arto); `-12%` precisione. |
| **Bastone-Uncino da Obitorio** | `MELEE/MID` | Medio | `0.9x` | Colpisce da `MID` e trascina a `MELEE` o fa inciampare (`PRONE`). |
| **Catena con Peso d'Ottone** | `MID` | Medio | `0.7x` | Avvolge arto riducendone il danno al turno dopo; ignora parzialmente `Guardia`. |
| **Lancia Chirurgica Lunga** *(2H)* | `MID` | Alto | `1.1x` | Tiene a distanza predatori `MELEE` con alta perforazione sul Torso. |

### 1.3 Distanza & Proiettili (`MID / FAR` — Tier 1–2)

| Arma | Portata | Danno | `Sever` | Effetto Speciale |
| :--- | :---: | :---: | :---: | :--- |
| **Pistola a Chiodi Pneumatica** | `MID/FAR` | Medio | `0.9x` | Silenziosa; inchioda un arto riducendone la schivata (`Chiodi d'Acciaio`). |
| **Balestra a Siringhe** | `MID/FAR` | Basso | `0.5x` | Spara fiale di Sedativo, Etere o Veleno a distanza (apre finestre Estrazione). |
| **Rivoltella d'Ottone Clinica** | `MID/FAR` | Alto | `1.1x` | Alta precisione anche su `HEAD`; il rumore allerta stanze adiacenti (`Cartucce`). |
| **Fucile a Pressione di Vapore** *(2H)* | `MELEE/MID` | Altissimo | `1.5x` | Colpisce 2 arti insieme e spinge a `FAR`; ricarica `1 AP`. |
| **Lancia-Arpioni da Condotto** *(2H)* | `MID/FAR` | Alto | `1.3x` | Trafigge e trascina a `MELEE` applicando emorragia grave. |
| **Fionda Alchemica** | `MID/FAR` | Variabile | `0.3x` | Lancia Fiale Acide, Bombe di Spore o Fiale d'Etere senza AP extra. |

### 1.4 Arsenale Élite, Boss & Anomalia (`Tier 3–4` — Contromisura Late-Game)

| Arma | Portata | Danno | `Sever` | Effetto Speciale & Provenienza |
| :--- | :---: | :---: | :---: | :--- |
| **Sega a Catena Pneumatica** *(2H)* | `MELEE` | Estremo | `2.2x` | Rumorosissima; trancia arti corazzati in un colpo solo (`2 AP`, consuma Olio/Carica). |
| **Bisturi a Risonanza** | `MELEE` | Alto | `1.6x` | Vibrazione ad alta frequenza: ignora `DR` e `Guardia`; `+15%` mira su arti piccoli/`HEAD`. |
| **Martello Inquisitorio d'Ottone** *(2H)* | `MELEE` | Estremo | `0.9x` | Danno bonus contro bersagli corrotti; applica Frattura garantita e `STAGGERED` anche su Élite. |
| **Alabarda d'Obitorio** *(2H)* | `MELEE/MID` | Altissimo | `1.7x` | Mantiene distanza letale; fendente arcuato che può colpire Braccio + Torso insieme. |
| **Fucile Elettromagnetico ad Aghi** *(2H)* | `MID/FAR` | Altissimo | `1.4x` | Silenzioso, perforazione totale contro Automa/Cyber (`DR 3`), paralizza l'arto colpito (`Aghi d'Argento`). |
| **Cannone a Siringhe Pressione-Alta** *(2H)* | `MID/FAR` | Medio | `0.8x` | Inietta 2 fiale contemporaneamente o spara getto d'acido concentrato che scioglie corazze. |
| **Sferza di Nervi Galvanizzati** | `MID` | Alto | `1.2x` | Colpisce da `MID`, avvolge l'arto e applica shock sinaptico che interrompe Cinesi nemiche. |
| **Lama del Falso Vuoto** *(Anomalia)* | `MELEE/MID` | Altissimo | `1.9x` | Ignora armature fisiche e scudi psichici; `Sure-Hit` su arti feriti; alza `Instab` in `eye_telemetry.dat`. |
| **Ago di Zenone** *(Anomalia)* | `MID/FAR` | Alto | `1.3x` | Ignora penalità di distanza ed evasione `HEAD`; ogni colpo a segno impedisce al nemico di cambiare distanza. |
| **Forbice del Primario** *(Boss Loot)* | `MELEE` | Estremo | `2.0x` | Se amputa un arto, rimborsa `1 AP` extra e garantisce **Escissione Pulita** su un altro arto integro del nemico. |

---

## 2. Armature & Vestimenti Clinici *(12 Pezzi — Slot `ARMOR`)*

*Fondamentali per la **Run Umana Pura (0 Innesti)** e per coprire le debolezze di Saturazione senza toccare la carne (`0 Corruzione`, `0 Dissociazione`).*

| Armatura / Vestimento | `DR` | Schivata | Effetto Passivo / Resistenza |
| :--- | :---: | :---: | :--- |
| **1. Camice Clinico Rinforzato** *(Tier 1)* | `1` | `0%` | `+1` slot tasca rapida per consumabili; nessuna penalità sociale con PNG. |
| **2. Grembiule da Macello Cerato** *(Tier 1)* | `1` | `0%` | Dimezza i danni da acido/sangue infetto e protegge il Torso da emorragie lievi. |
| **3. Cappotto da Chirurgo d'Obitorio** *(Tier 1)* | `1` | `+4%` | `-15%` Stress da cadaveri/orrore; riduce il rischio di infezioni cutanee. |
| **4. Tuta Anti-Spore da Serra** *(Tier 2)* | `2` | `-4%` | Dimezza danni da spore, gas e miasmi ai **Polmoni**; immunità a tossine cutanee. |
| **5. Corpetto in Cuoio d'Ottone** *(Tier 2)* | `2` | `-2%` | Protegge `TORSO` e `ARMS` riducendo del 30% il rischio di subire amputazioni. |
| **6. Mantello di Tessuto Sordo** *(Tier 2)* | `1` | `+10%` | Attutisce i passi in mappa (ideale contro *Chirurgo Cieco*) e migliora l'elusione al buio. |
| **7. Camice Piombato da Radiologia** *(Tier 2)* | `3` | `-10%` | Altissima protezione contro impatti, schegge e Cinesi fisiche, ma rallenta il cambio distanza. |
| **8. Corazza dell'Inquisitore** *(Tier 3)* | `4` | `-8%` | Immune a Sanguinamento da armi leggere e riduce del 35% il danno da Cinesi nemiche. |
| **9. Imbracatura Esoscheletrica Leggera** *(Tier 3)* | `2` | `+6%` | Sostiene il peso: permette di usare armi `2H` con `+10%` precisione e resiste a `STAGGERED`/`PRONE`. |
| **10. Sudario Imbalsamato da Reliquiario** *(Tier 3)* | `2` | `0%` | Immunità a sepsi, veleni da contatto e ipotermia; i non-morti minori esitano prima di attaccarti. |
| **11. Veste del Sognatore d'Etere** *(Tier 3)* | `1` | `+14%` | `-20%` perdita di Lucidità e bonus schivata contro attacchi mentali e Onirofagi. |
| **12. Manto di Decoerenza** *(Tier 4 — Anomalia)* | `2` | `+12%` | Il primo colpo subito in ogni scontro ha il 50% di probabilità di attraversarti (`MISS` forzato); alza `Instab`. |

---

## 3. Consumabili Medici, Sieri & Alchimia *(Espansi per Roulette Chimica `???`)*

*Se bruci il Ricordo Operativo di una fiala, l'inventario mostra solo il colore/forma del vetro.*

### 3.1 Trauma Fisico *(No Tossicità Epatica)*

* **Benda Sterile** *(Rotolo bianco)*: `+15 HP`, ferma *Sanguinamento* lieve.
* **Kit di Sutura Clinica** *(Astuccio nero)*: `+25 HP`, ferma *Emorragia Grave* e stabilizza arti quasi recisi.
* **Stecca d'Ottone** *(Barra metallica)*: rimuove *Frattura* e `STAGGERED` su un arto.
* **Cauterizzatore Chimico** *(Tubo ramato)*: ferma ogni emorragia sul corpo all'istante (`-6 HP` a `SKIN`).
* **Torniquet Pneumatico** *(Fascia d'ottone — Tier 2)*: applicabile a `0 AP`; blocca un'emorragia arteriosa su un arto per 3 turni.
* **Gel Emostatico Militare** *(Tubo grigio — Tier 3)*: `+45 HP`, chiude tutte le emorragie e rigenera `+15%` integrità `SKIN`.

### 3.2 Farmaci & Sieri *(Stomaco / Fegato / Polmoni — Rischio Tossicità)*

* **Fiala di Morfina** *(Ambra)*: `+20 HP`, annulla dolore 3 turni, `-10 Stress` (`+15% Tossicità`, `-5%` mira).
* **Siero Rigenerativo** *(Verde scuro)*: `+10 HP`/turno per 3 turni + ripara organi (`+20% Tossicità`, `+3% Corruzione`).
* **Antidoto Polivalente** *(Azzurra)*: rimuove Veleno/Sepsi/Infezione e `-25% Tossicità`.
* **Stimolante Tiroideo** *(Rosso vivo)*: `+1 AP` turno dopo, `+15%` mira 2 turni (`+25% Tossicità`, `+10 Stress` a fine effetto).
* **Sedativo di Clorpromazina** *(Trasparente)*: `+25 Lucidità`, attenua UI horror (`-15%` potenza Cinesi 2 turni).
* **Siero Stabilizzante** *(Argento, raro)*: `-10% Corruzione` (rispettando Cicatrici) o `-15% Dissociazione` (`+30% Tossicità`).
* **Inalatore Anti-Spore** *(Bomboletta d'ottone)*: pulisce **Polmoni**, rimuove spore/asfissia, immune gas 4 turni.
* **Siero di Adrenalina Pura** *(Rosso scuro — Tier 3)*: `+2 AP` immediati e immunità a stordimento per 1 turno (`+35% Tossicità`, `-15 HP` a fine turno).
* **Elisir di Formalina Diluita** *(Grigio opaco — Tier 2)*: immune a dolore, emorragia e veleno per 4 turni (`+25% Tossicità`, cure normali dimezzate).
* **Fiala di Etere Concentrato** *(Viola pallido — Tier 2)*: ripristina `+35 Lucidità` o apre finestre Theta-Delta (`-4% Sense of Self`).
* **Siero di Dialisi Rapida** *(Bianco latte — Tier 3)*: azzera istantaneamente la **Tossicità Epatica** e ripara il Fegato.
* **Fiala di Icore Anomalo** *(Nero iridescente — Tier 4)*: ripristina completamente HP e Lucidità, ma infligge `+15% Corruzione` e `+Instab`.

### 3.3 Consumabili Offensivi / Da Lancio

* **Fiala d'Etere** (nube Theta-Delta) · **Fiala d'Acido Vitriolico** (`-2 DR` permanente, corrode lucchetti) · **Bomba Fumogena / Spore Cieche** (`-35%` mira nemica 2 turni) · **Esca di Sangue Coagulato** (distrae/attira bestie).
* **Granata a Frammentazione Clinica** *(Tier 2)*: colpisce 3 arti casuali con schegge ed emorragia.
* **Fiala Criogenica** *(Tier 3)*: congela un arto nemico rendendolo fragile alla recisione (`x1.5 Sever`).
* **Ampolla di Silenzio** *(Tier 3)*: crea una bolla muta in mappa/combattimento per 2 turni (blocca Cinesi vocali e allarmi).

---

## 4. Reliquie & Accessori Equipaggiabili *(2 Slot — Tier 1–3)*

* **Orologio da Tasca Fermato** *(T1)*: 1 volta/scontro ritira un `MISS` critico o cambia distanza a `0 AP`.
* **Rosario di Filo Chirurgico** *(T1)*: `-15%` Stress da orrore visivo/cadaveri, `+5%` resistenza Collasso.
* **Maschera da Medico d'Ottone** *(T1)*: dimezza danni spore/gas, nasconde mutazioni facciali ai PNG sani (`Cor < 75%`).
* **Diapason d'Argento** *(T2)*: `+15%` resa Ricordi Esterni su Induzione Tattica corretta.
* **Piastrina d'Identità Incisa** *(T2)*: `-30%` perdita `Sense of Self` da Ricordi Parassiti.
* **Lente d'Ingrandimento Clinica** *(T1)*: `Esamina` gratuito (`0 AP`) 1 volta/scontro.
* **Bisturi Portafortuna del Primario** *(T3)*: `+15%` probabilità di **Escissione Pulita** anche su arti danneggiati (`25%–49%` integrità).
* **Metronomo d'Ottone** *(T3)*: ogni volta che esegui un *Break Refund* (`+1 AP`), recuperi anche `+8` Lucidità.
* **Sigillo dell'Uomo Integro** *(T3 — Esclusivo 0 Innesti)*: se hai `0` innesti installati, concede `+20 Max HP`, `+2 DR` e `+10%` precisione globale.
* **Talismano del Falso Vuoto** *(T3 — Anomalia)*: danno Cinesi scala con Instabilità (`eye_telemetry.dat`), attira l'Occhio.

---

## 5. Strumenti da Esplorazione & Materiali Chirurgici

* **Grimaldello d'Ottone** (1 uso) · **Chiave a Valvola / Fusibile Clinico** · **Olio da Lampada / Batteria** · **Munizioni** (*Chiodi d'Acciaio, Cartucce, Aghi d'Argento*).
* **Materiali Chirurgici Rari:** *Tessuto Biologico*, *Lega d'Ottone*, *Campione Necrotico*, *Frammento d'Anomalia*.