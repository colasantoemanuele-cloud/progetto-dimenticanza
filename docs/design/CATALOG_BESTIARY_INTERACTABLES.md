# CATALOG_BESTIARY_INTERACTABLES — Blocco 6: Bestiario, Escissione & WorldInteractable

* **Stato:** Content Lock Approvato (Fase 2.5)
* **Sistemi Godot Target:** `EnemyData`, `BodyPartSystem` (6 arti), `SurgicalLootSystem`, `WorldInteractable`, `KinesisSpellData` (`world_tags`)

---

## 1. Meccanica del Loot Anatomico *(Escissione Chirurgica Post-Scontro)*

Come uccidi un nemico determina cosa puoi estrarre dal suo corpo al termine dello scontro per installarlo al Tavolo Chirurgico:

* **Parte Integra (`>= 50%` integrità alla morte):** **Escissione Pulita** — ottieni direttamente l'**Innesto** (organo, arto o tratto facciale) pronto per l'installazione.
* **Parte Danneggiata (`1%–49%` integrità):** innesto compromesso — ottieni **Materiale Chirurgico Grezzo** (*Tessuto Biologico, Lega d'Ottone, Campione Necrotico, Frammento d'Anomalia*) + eventuale loot d'inventario del mob.
* **Parte Recisa / Distrutta / Incenerita (`0%`):** **Distrutto** (nessun drop anatomico da quel segmento).

---

## 2. Bestiario Espanso — 28 Archetipi su 4 Tier di Potenza

### Tier 1 — Settore 1 *(Reparti Esterni & Condotti — Early Game)*

1. **Ratto del Condotto** *(Druido)* — `HEAD`: *Incisivi da Roditore* (`[BIO]`) / *Tessuto*. Sciamante, applica Infezione; facile da abbattere `PRONE`.
2. **Segugio Scorticato** *(Druido)* — `HEAD`: *Mucosa Segugio* / *Canino di Lupo* (`[BIO]`); `LEGS`: *Tendini Digitigradi* (`[BIO]`). Balza `MID -> MELEE`, alta emorragia.
3. **Paziente Suturato** *(Necromante)* — `TORSO`: *Pelle Conciata* / *Patchwork Suturato* (`[NECRO]`). Lento, immune emorragie lievi; amputare il braccio armato preserva Torso e Cranio.
4. **Guardia de La Tela** *(Telepate)* — `HEAD`: *Ottica a Diaframma* (`[CYBER]`); `ARMS`: *Pistola a Chiodi* / munizioni. Combattimento `MID/FAR`, usa `Guardia`.
5. **Sonnambulo d'Etere** *(Onirofago)* — `HEAD`: *Iride di Mercurio* (`[ONIRICO]`); `TORSO`: *Fiala d'Etere*. Alta schivata, vapori anti-Lucidità; shock elettrici/termici lo espongono.
6. **Portatore di Spore** *(Druido)* — `TORSO`: *Alveoli Fibrosi* (`[BIO]`) / *Sacche Sporigene*. Colpire il Torso lo fa esplodere distruggendo i polmoni: va ucciso mirando ad arti/Testa.

### Tier 2 — Settore 2 *(Serre Micotiche, Obitorio & Officine d'Ottone — Mid Game)*

 7. **Infermiere d'Obitorio** *(Necromante)* — `R_ARM`: *Mano Chirurgica* (`[CYBER]`) / *Sega da Ossa*; `HEAD`: *Bulbo Vetrificato* (`[NECRO]`). Alto rischio amputazione verso il giocatore.
 8. **Cadavere Iperbarico** *(Necromante)* — `TORSO`: *Polmoni a Formalina* / *Ventre Necrofago* (`[NECRO]`). Esplode se cede il Torso; congelarlo o ucciderlo agli arti.
 9. **Chirurgo Cieco** *(Telepate)* — `HEAD`: *Ricevitore Acustico* (`[CYBER]`) / *Padiglione di Pipistrello* (`[BIO]`); `ARMS`: *Bisturi* / *Lama a Filo Caldo*. Immune cecità, contrattacca il rumore.
10. **Saldatore d'Ottone** *(Inestrattore/Telepate)* — `ARMS`: *Guanto-Morsa* / *Fasce Idrauliche* (`[CYBER]`); `TORSO`: *Piastre Termoisolanti* (`[CYBER]`). Alta `DR`, ustioni/vapore.
11. **Chimera da Serra** *(Élite — Druido)* — `TORSO`: *Cuore Bovino* / *Fegato Rigenerante* (`[BIO]`); `ARMS`: *Artigli Retrattili* / *Chela* (`[BIO]`). Rigenera arti ogni 2 turni senza sepsi/cauterizzazione.
12. **Cantore del Reparto** *(Onirofago)* — `HEAD`: *Lingua Bicefala* / *Timpano Empatico* (`[ONIRICO]`/`[SINAPTICO]`). Resta a `FAR` infliggendo Stress e panico.
13. **Sanguisuga delle Fogne** *(Druido)* — `HEAD`: *Zanna di Pipistrello* / *Filari da Lampreda* (`[BIO]`); `TORSO`: *Stomaco Acido* (`[BIO]`). Si aggancia in `MELEE` drenando HP e applicando sepsi.
14. **Automa Clinico d'Ottone** *(Élite — Telepate, cervello sigillato)* — `LEGS`: *Stabilizzatori a Pistone* (`[CYBER]`); `TORSO`: *Valvola Sistolica* / *Colonna in Ottone* (`[CYBER]`). `DR 3`, richiede Acido/Elettricità/Materiocinesi.

### Tier 3 — Settore 3 *(Reparti Corticali & Profondità — Late Game / Anti-PG Forte)*

15. **Interrogatore Sinaptico** *(Telepate)* — `HEAD`: *Retina Predittiva* / *Chiocciola Bioelettrica*; `TORSO`: *Miocardio Bioelettrico* (`[SINAPTICO]`). **Anti-Cinesi:** riflette Stress a ogni lancio.
16. **Sdoppiato** *(Élite — Onirofago)* — `ARMS`: *Mano Sfasata* / *Dita di Mercurio*; `LEGS`: *Passo Sospeso* (`[ONIRICO]`). **Anti-Burst:** genera doppio illusorio ogni 2 turni.
17. **Mietitore d'Ossario** *(Élite — Necromante)* — `TORSO`: *Ossa Fossili* / *Gabbia Reliquiario*; `ARMS`: *Falangi d'Osso* (`[NECRO]`). **Anti-Amputazione:** ossa quasi recisione-immuni, si cura dai cadaveri.
18. **Goliath Chimera** *(Élite — Druido)* — `TORSO`: *Massa Muscolare Aberrante* / *Cuore Adrenalinico*; `HEAD`: *Molari da Iena* (`[BIO]`). **Anti-Tank:** spezza `Guardia` e infligge fratture attraverso armature.
19. **Inquisitore d'Ottone** *(Élite — Inestrattore)* — `TORSO`: *Scheletro Reticolare* / *Dializzatore Chimico*; `HEAD`: *Lente Telemetrica* (`[CYBER]`). **Anti-Corruzione:** danno bonus su `livello_corruzione`, forza Rigetto Somatico.
20. **Tessitore di Nervi** *(Telepate)* — `ARMS`: *Palmo Conduttore* / *Rete Sovra-Conduttiva*; `HEAD`: *Amplificatore di Broca* (`[SINAPTICO]`). **Anti-Action Economy:** paralizza arti e ruba `1 AP`.
21. **Alchimista d'Etere** *(Onirofago)* — `TORSO`: *Alambicco d'Etere* / *Sacche Nebulizzanti* (`[ONIRICO]`); `ARMS`: *Balestra a Siringhe*. **Anti-Organi:** satura Fegato/Polmoni neutralizzando cure.
22. **Segugio del Vuoto** *(Druido/Anomalia)* — `LEGS`: *Fibre Sfasate* (`[ONIRICO]`); `HEAD`: *Zanna del Rasoio di Occam* (`[COSMICO]`, raro). **Anti-Buff:** cancella buff/scudi e insegue tra distanze.

### Tier 4 — Anomalie del Falso Vuoto & 4 Boss di Settore *(Fonti Primarie `[COSMICO]`)*

23. **Senza-Volto** *(Anomalia)* — Uccidere senza subire `face_erasure` -> *Specchio della Caverna* / *Velo di Maya* (`[COSMICO]`). Cancella etichette UI ed erode `Sense of Self`.
24. **Osservatore Quantico** *(Anomalia)* — Uccidere in un singolo turno di collasso o da `FAR` -> *Occhio di Heisenberg* / *Pupilla dell'Osservatore* (`[COSMICO]`). Cambia resistenze a ogni colpo; premia `Sure-Hit`/Overcast.
25. **Il Primario** *(Boss Settore 1)* — Preservare modulo dorsale -> *Demone di Maxwell* (`[COSMICO]`) + accesso Settore 2. Chirurgo fuso con Tavolo Operatorio a 4 bracci amputabili.
26. **La Madre Micotica** *(Boss Settore 2)* — Uccidere senza incenerire nucleo -> *Struttura Dissipativa di Prigogine* (`[COSMICO]`) + Innesti `[BIO]` élite. Arena di spore crescenti con appendici recisibili.
27. **L'Archivista Silente** *(Boss Settore 3)* — Vincere con almeno 1 Ricordo Operativo (`OperationalMemory`) integro -> *Biblioteca di Babele* / *Scheggia del Cogito* (`[COSMICO]`). Attacca direttamente i Ricordi Operativi (`OperationalMemory`) del giocatore.
28. **L'Eco del Falso Vuoto** *(Boss Segreto / End-Game)* — Superare fase di decoerenza -> *Ossa di Penrose* / *Orologio di Lorentz* (`[COSMICO]`). Piega distanza, turno e probabilità `HIT/MISS`.

---

## 3. Matrice Sistemica di `WorldInteractable` *(36 Archetipi Ricorrenti — 6 per Macro-Scuola)*

Tutti i settori contengono ostacoli e segreti agganciati ai `world_tags` di `CATALOG_KINESIS.md`, garantendo uso continuo di ogni scuola fuori dal combattimento:

* **Biocinesi (`[AFFECTION]`):** (1) Membrane organiche sigillanti (`suture_flesh`), (2) PNG/cadaveri feriti da curare o analizzare, (3) Condotti stretti (*Lussazione*), (4) Scanner biometrici/porte genetiche, (5) Pozze di sangue/icore da convertire in esche/tracce, (6) Fessure di gas/nidi di spore sigillabili con miceli.
* **Atmocinesi (`[PASSION]`):** (1) Quadri elettrici/ascensori/Tavoli Chirurgici spenti (`power_circuit`), (2) Corridoi saturi di spore/gas/vapore (`clear_spores`), (3) Pareti crepate e porte marce (*Onda Barometrica*), (4) Pozze d'acido e camere allagate (congelabili/drenabili), (5) Valvole roventi e ostruzioni organiche, (6) Lampade a gas e bracieri spenti (anti-Stress/fotofobici).
* **Spaziocinesi (`[SPACE]`):** (1) Chiavi/fiale oltre grate o baratri (`pull_distant`), (2) Catene pesanti, cavi d'acciaio e sbarre (`cut_metal`), (3) Pedane a pressione e trappole a scatto (*Morsa Gravitazionale*), (4) Impalcature/gabbie/tubature crollabili su pattuglie prima dello scontro, (5) Macerie pesanti e saracinesche bloccate, (6) Baratri e pavimenti crollati (ponti spaziali / zero danno caduta).
* **Cronocinesi (`[TIME]`):** (1) Porte di legno sigillate, cinghie e grate ossidate (`corrode_lock`), (2) Ventole mortali, presse e trappole sincronizzate (*Stasi Locale*), (3) Cadaveri freschi o deteriorati (`freeze_corpse` / *Spasmo Post-Mortem*), (4) Pattuglie nemiche rallentabili (*Frazione di Secondo*), (5) Trappole appena scattate o meccanismi falliti (*Déjà Vu* / *Ancora*), (6) Contenitori sospetti `Buono` vs `Cattivo` (*Anticipazione*).
* **Materiocinesi (`[KNOWLEDGE]`):** (1) Serrature cliniche, reliquiari e casseforti d'ottone (`pick_lock`), (2) Teche blindate in vetro con innesti/reliquie `Buono Maggiore`, (3) Porte saldabili contro inseguitori (*Tempra d'Ottone*), (4) Valvole rotte, leve spezzate e cavi recisi (*Filo di Sutura*), (5) Console cliniche, torrette e porte automatiche, (6) Lucchetti pesanti, grate saldate e pareti finte (*Acidocinesi* / *Punto di Rottura*).
* **Vacuocinesi (`[VOID]`):** (1) Varchi invisibili, scritte cancellate e stanze segrete (`reveal_void`), (2) Porte cigolanti, vetri e zone con creature cieche (`silence_zone`), (3) Lampade, fari e sensori ottici spegnibili a distanza, (4) PNG ostili o sospettosi (`Amnesia Motoria` azzera `Cattive Differite`), (5) Sigilli esoterici e campi psichici ostili (*Soppressione*), (6) Specchi d'obitorio e fratture del Falso Vuoto ad alta Corruzione.