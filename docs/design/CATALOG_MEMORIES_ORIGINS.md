# CATALOG_MEMORIES_ORIGINS — Blocco 4: Memorie Operative, Dimenticanza & 5 Origini

* **Stato:** Content Lock Approvato — Revisione Senza Telomeri (Fase 2.5)
* **Sistemi Godot Target:** `MemoryChainManager`, `CoreMemoryData`, `MindViceManager`, `CharacterCreationUI`

---

## 1. Creazione Personaggio Diretta *(Cartella Clinica di Ingresso)*

Nessun questionario casuale: per massimizzare la rigiocabilità, il giocatore sceglie direttamente in 3 blocchi:

1. **Origine / Via Estrattiva:** Necromante · Onirofago · Telepate · Druido · Inestrattore.
2. **Macro-Scuola Cinetica:** Biocinesi (`[AFFECTION]`) · Atmocinesi (`[PASSION]`) · Spaziocinesi (`[SPACE]`) · Cronocinesi (`[TIME]`) · Materiocinesi (`[KNOWLEDGE]`) · Vacuocinesi (`[VOID]`).
3. **Dotazione Iniziale:** scelta esplicita tra **Opzione A (Innesto Chirurgico)** oppure **Opzione B (Strumento Equivalente — Run Umana Pura a 0 Innesti)**.

---

## 2. Le 5 Origini Giocabili & Dotazione Iniziale

| Origine | Via Estrattiva | Arma Base | Opzione A — Innesto | Opzione B — Oggetto Equivalente *(0 Innesti)* |
| :--- | :--- | :--- | :--- | :--- |
| **1. Il Chirurgo d'Obitorio** | **Necromante** *(Post-Mortem)* | Bisturi da Autopsia | *Falangi d'Osso Affilato* (`[NECRO]`, mano) o *Bulbo Vetrificato* (`[NECRO]`, occhio). | **Valigetta da Autopsia Clinica:** migliora estrazioni post-mortem, chiude 1 emorragia/settore gratis, apre serrature cliniche. |
| **2. L'Insonne del Reparto** | **Onirofago** *(Theta-Delta)* | Lama Leggera | *Iride di Mercurio Liquido* (`[ONIRICO]`, occhio). | **Inalatore d'Etere Tarato:** apre finestre Theta-Delta in combattimento e rivela simboli onirici in mappa (ricaricabile). |
| **3. L'Ascoltatore di Corridoio** | **Telepate** *(Beta-Gamma)* | Stiletto d'Ottone | *Cornea a Filamenti d'Argento* (`[SINAPTICO]`, occhio). | **Stetoscopio Acustico d'Ottone:** sente pattuglie oltre le porte, capta bugie nei dialoghi, facilita scasso meccanico. |
| **4. Il Raccoglitore di Spore** | **Druido** *(Limbica Pre-Verbale)* | Falcetto da Raccolta | *Mucosa Segugio* (`[BIO]`, naso). | **Maschera Filtrante + Fiala di Feromoni:** dimezza danni da spore/gas e calma o distrae bestie vive. |
| **5. Il Paziente Zero** | **Inestrattore** *(Nessuna Banda)* | Chiave Pesante d'Ottone | *Ottica a Diaframma d'Ottone* (`[CYBER]`, occhio). | **Calibro Anatomico & Lente da Orafo:** `+6%` precisione su colpi mirati e mostra integrità esatta degli arti nemici. |

---

## 3. Economia della Dimenticanza *(Zero Telomeri — Solo Memorie Importanti)*

**Regola Fondamentale:** Non esistono ricordi "spazzatura" (Telomeri). Il protagonista vive ne *La Tela* da anni e inizia la partita con **30 Ricordi Operativi** concreti. **Ogni singolo lancio di Cinesi brucia permanentemente una memoria importante**, costringendo il giocatore a usare la magia con parsimonia disperata e a cercare continuamente nuove esperienze forti o segreti di lore per ricaricare il proprio carburante.

* **Classi Estrattive — Modalità Ibrida *(con Exo-Memoria del Tag della Macro-Scuola)*:** `1 Ricordo Operativo (scelto dal giocatore)` **+** `1 Ricordo Esterno (Tag della propria Macro-Scuola)`.
* **Classi Estrattive — Modalità Pura / Senza Exo-Memorie *(Exo-Memorie facoltative)*:** qualsiasi classe può lanciare Cinesi anche con `0` Exo-Memorie sostituendo la quota esterna con Ricordi Operativi personali extra: **`2 Ricordi Operativi`** per mosse da `1 AP`, **`3 Ricordi Operativi`** per mosse da `2 AP`.
* **Regola Inestrattore (*Il Paziente Zero*):** specializzato nel lancio puro senza estrazione a costo ridotto — paga interamente con i propri **Ricordi Operativi** (`1` per mosse da `1 AP`, `2` per mosse da `2 AP`). Non può usare Exo-Memorie né creare Ricordi Parassiti.
* **Ricordi Parassiti *(Tag Esterno Sbagliato)*:** i Ricordi Esterni con Tag diverso dalla propria scuola non si filtrano né si barattano. Possono essere forzati nella memoria personale al rapporto **`2 Esterni -> 1 Ricordo Parassita`** (efficienza 50%), spendibile al posto di un Ricordo Operativo per evitare l'amnesia `???`, ma erodendo **`Sense of Self`** e alzando la **Corruzione**.
* **Regola "Smemorato, non cieco":** quando bruci un Ricordo Operativo, icone, sprite e geometrie restano visibili, ma **nome, statistiche, descrizioni e numeri diventano `???` permanentemente per tutta la run** (irreversibile, non riapprendibile).

---

## 4. I 30 Ricordi Operativi Iniziali *(Il Bagaglio di Chi Vive ne La Tela da Anni)*

### A. Armi & Equipaggiamento Comune (6)

1. `op_starter_weapon` — **La Tua Arma Base** *(e tutte le armi identiche)*
2. `op_starter_kit` — **Il Tuo Strumento o Innesto Iniziale**
3. `op_weapon_bonesaw` — **Sega da Ossa Chirurgica**
4. `op_weapon_nailgun` — **Pistola a Chiodi Pneumatica**
5. `op_armor_coat` — **Camici & Cappotti Clinici Base**
6. `op_tools_lockpick` — **Grimaldelli & Lampade ad Olio**

### B. Medicina, Fiale & Roulette Chimica (8)

 7. `op_item_bandage` — **Benda Sterile**
 8. `op_item_suture` — **Kit di Sutura Clinica**
 9. `op_item_splint` — **Stecca d'Ottone**
10. `op_item_morphine` — **Fiala di Morfina** *(Ambra)*
11. `op_item_antidote` — **Antidoto Polivalente** *(Azzurra)*
12. `op_item_sedative` — **Sedativo di Clorpromazina** *(Trasparente)*
13. `op_item_ether` — **Fiala d'Etere** *(Lancio/Narcotico)*
14. `op_item_inhaler` — **Inalatore Anti-Spore**

### C. Bestiario Noto dei Reparti Esterni (7)

15. `op_enemy_rat` — **Ratto del Condotto** *(HP, resistenze e punti deboli -> `???`)*
16. `op_enemy_hound` — **Segugio Scorticato**
17. `op_enemy_patient` — **Paziente Suturato**
18. `op_enemy_guard` — **Guardia de La Tela**
19. `op_enemy_sleepwalker` — **Sonnambulo d'Etere**
20. `op_enemy_sporebearer` — **Portatore di Spore**
21. `op_enemy_nurse` — **Infermiere d'Obitorio**

### D. Lettura del Mondo, UI & Competenze Cliniche (9)

22. `op_kinesis_base` — **Grammatica della Tua Cinesi** *(nomi e numeri delle 3 mosse base)*
23. `op_combat_odds` — **Valutazione di Mira & Distanza** (`% HIT` e `% SEVER` -> `???%`)
24. `op_enemy_vitals` — **Valutazione Integrità Arti Nemici** *(numeri HP/integrità -> `???`)*
25. `op_self_organs` — **Telemetria dei Tuoi 6 Organi** *(percentuali e tossicità numerica)*
26. `op_currency_oboli` — **Valore degli Oboli** *(contatore e prezzi -> `???`)*
27. `op_map_sector1` — **Topografia del Settore 1** *(nomi stanze e segnalini)*
28. `op_lore_tela_rules` — **Protocolli Base de La Tela** *(significato di segnali, porte e sigilli comuni)*
29. `op_surgery_basics` — **Riconoscimento Innesti Comuni** *(nomi/effetti degli innesti Tier 1 al Tavolo)*
30. `op_npc_elena_notes` — **Note & Abitudini di Elena** *(riferimenti nel diario e opzioni di dialogo dedicate)*

---

## 5. Acquisizione di Nuovi Ricordi Operativi *(Solo Esperienze Forti & Scoperte Reali)*

Per ottenere nuovo carburante senza ricorrere ai Ricordi Parassiti, il giocatore deve **esporre il personaggio a scoperte profonde o esperienze traumatiche/intense**:

1. **Nuove Classi di Oggetti, Armi, Armature e Fiale** *(1ª scoperta -> 1 Ricordo Operativo)*.
2. **Nuove Specie del Bestiario Tier 2–4** *(1ª analisi/sconfitta -> 1 Ricordo Operativo)*.
3. **Topografia di Nuovi Settori & Stanze Segrete `Buono Maggiore`** *(1 Ricordo Operativo per area/segreto)*.
4. **Scoperte di Lore Profonda, Codici & Referti Chiave** *(leggere documenti importanti o svelare verità narrative genera un Ricordo Operativo spendibile — se lo bruci, perdi per sempre quel codice/riferimento dal diario)*.
5. **Esperienze Forti & Traumi Significativi** *(sopravvivere a un Boss, superare un intervento chirurgico radicale, sopravvivere sotto il 15% HP in uno scontro élite, completare un arco dialogico emotivo con un PNG -> genera un **Ricordo d'Esperienza Forte** spendibile come carburante senza perdere informazioni di UI/item)*.

---

## 6. I 6 Ricordi del Nucleo (`CoreMemoryData`) & Overcast

Consumabili **solo** per **Overcast** e **Incantesimi Supremi / Proibiti** (non rinnovabili):

1. `[AFFECTION]` **Il Volto di Elena** (`-20%` Max Lucidità -> `face_erasure`, chiude finale affettivo)
2. `[KNOWLEDGE]` **Il Mestiere / La Mano Ferma** (`-15%` Max Lucidità -> perdi bonus Origine e dialoghi tecnici)
3. `[PASSION]` **La Prima Ferita / La Promessa** (`-15%` Max Lucidità -> indebolisce `[PASSION]`, apatia nei dialoghi)
4. `[SPACE]` **La Strada di Casa** (`-15%` Max Lucidità -> mappa aree esplorate sbiadisce)
5. `[TIME]` **L'Ultimo Giorno Prima de La Tela** (`-15%` Max Lucidità -> orologio/cicli illeggibili)
6. `[VOID]` **Il Proprio Nome** (`-20%` Max Lucidità -> HUD diventa `[SENZA NOME]`, forza finali di Dissoluzione)

### Overcast & Overcast Vicario

* **Overcast Standard:** brucia 1 **Ricordo del Nucleo**. Costo `0`, `Sure-Hit` (anche su `HEAD`), danno/`Sever`/durata x2, ignora `Guardia` e scudi. Infligge `cap_dimenticanza`, amputazione narrativa/UI e alza Instabilità (`eye_telemetry.dat`).
* **Overcast Vicario *(Falso Sé)*:** brucia **40 unità di Exo-Memorie Assimilate** al posto di un Ricordo Nucleo (`-12% Sense of Self`, `+10%` Corruzione). Sotto il `25% Sense of Self` (*Ego Dissolto*), la UI non distingue più Ricordi Nucleo veri da Exo-Memorie Assimilate.

---

## 7. Estrazione Mirata dei Tag & Sintonizzazione Forzata

* **Induzione Tattica (100% resa, Corruzione standard):** `[AFFECTION]` vulnerabilità/attaccamento · `[PASSION]` agonia/furia · `[SPACE]` intrappolamento/vertigine · `[TIME]` logoramento/stasi · `[KNOWLEDGE]` analisi/smontaggio · `[VOID]` deprivazione/oblio.
* **Sintonizzazione Forzata (Gore & Psy-Horror):** scava a forza nel cervello altrui garantendo il Tag della propria Macro-Scuola, ma con **`-25%` resa**, **`+4%` Corruzione**, **`+8` Stress Sinaptico**, vignetta cremisi + frammenti di ricordi distrutti nel log e distruzione irreversibile del cervello della vittima.