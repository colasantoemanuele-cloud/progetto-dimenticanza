# CATALOG_KINESIS — Blocco 1: Master Grimorio delle Cinesi

* **Stato:** Content Lock Approvato (Fase 2.5)
* **Modello:** Modello Snello — **138 Incantesimi Unici + 90 Passive Trasformative**
* **Struttura Build Giocatore (5 Mosse Finali):** 3 Mosse Base di Macro-Scuola + 1 Mossa di Via Estrattiva (Tier 1) + 1 Passiva Trasformativa & 1 Mossa Firma di Specializzazione (Tier 2).
* **Risorse Godot Target:** `KinesisData`, `KinesisSpellData` (`src/data/kinesis_spell_data.gd`)

---

## 0. Regole di Esplorazione (`world_tags`) & Progressione Rank

### Uso Fuori dal Combattimento (Immersive Sim)

Ogni `KinesisSpellData` espone una lista `@export var world_tags: Array[StringName]` (es. `suture_flesh`, `cut_metal`, `clear_spores`, `power_circuit`, `pull_distant`, `silence_zone`, `reveal_void`, `freeze_corpse`, `corrode_lock`). Porte, cadaveri, trappole e `WorldInteractable` reagiscono a questi tag in modo 100% data-driven. Lanciare una Cinesi in mappa consuma comunque **Buffer Esperienze** (o genera Stress Sinaptico / Corruzione).

### Curva di Potenziamento (`Rank 1 -> Rank 3`)

*Il costo in **AP** (1 o 2) non scende mai con i Rank per non rompere l'economia 2 AP + 1 Break Refund (ADR-027).*

| Rank | Combattimento | Esplorazione (`world_tags`) | Requisiti |
| :--- | :--- | :--- | :--- |
| **Rank 1 (Base)** | Statistiche base (AP, Buffer, precisione, effetto base). | Tag ambientale standard Tier 1. | Sblocco naturale Scuola / Via / Spec. |
| **Rank 2 (Affinato)** | `-25%` costo Buffer (o `-20%` Corruzione), `+10%` precisione base / `+20%` danno o `sever_multiplier`. | Costo di lancio in mappa dimezzato; sblocco ostacoli rinforzati/complessi. | Oboli + postazione fisica + integrità **Lobo Frontale**. |
| **Rank 3 (Maestria)** | Sblocca modificatore tattico chiave (status secondario, `+1` turno durata, o `Sure-Hit` su arti feriti). | Uso silenzioso/senza effetti collaterali o accesso a segreti *Buoni Maggiori*. | Risorsa rara / Exo-Memoria affine + **Lobo Cerebrale** pertinente >= Lv. 2. |

---

## 1. Le 18 Mosse Base (3 per Macro-Scuola)

### 1.1 Biocinesi — `[AFFECTION]`

| Incantesimo | AP | Combattimento | Fuori dal Combattimento |
| :--- | :---: | :--- | :--- |
| **Lancia Ematica** | 1 | Colpo perforante preciso su un arto; emorragia profonda (danno extra se già ferito). | Ricuce ferite gravi (tue o di PNG) o recide membrane organiche sigillanti (`suture_flesh`). |
| **Lussazione** *(Arthrokinesis)* | 2 | Scardina articolazione: raddoppia vulnerabilità recisione; su gamba forza `STAGGERED` senza amputarla. | Forza rigor mortis senza distruggere cadaveri o comprime articolazioni per condotti stretti. |
| **Sifone Viscerale** | 1 | Drena vitalità da arto sanguinante o cadavere fresco curando HP/Cuore; genera Corruzione. | Analizza sangue/icore rivelando causa di morte, trappole biologiche o segreti. |

### 1.2 Atmocinesi — `[PASSION]`

| Incantesimo | AP | Combattimento | Fuori dal Combattimento |
| :--- | :---: | :--- | :--- |
| **Impulso Termico** | 1 | Colpo `MID/FAR` con spasmo da shock termico/elettrico (calo precisione dell'arto al turno dopo). | Riattiva quadri elettrici, accende lampade a gas o scongela/dilata serrature (`power_circuit`). |
| **Onda Barometrica** | 2 | Spinge indietro (`MELEE -> MID -> FAR`), spezza guardia e sbilancia arti anteriori. | Spazza via spore/gas dai corridoi (`clear_spores`) o sfonda pareti crepate e porte marce. |
| **Velo Pressurizzato** | 1 | Devia colpi nemici (`-30%` precisione contro di te per 1 turno) e scherma le vie respiratorie. | Attraversa tratti con vapore bollente, spore letali o miasmi senza danni né Corruzione. |

### 1.3 Spaziocinesi — `[SPACE]`

| Incantesimo | AP | Combattimento | Fuori dal Combattimento |
| :--- | :---: | :--- | :--- |
| **Strappo Vettoriale** | 1 | Forza cambio distanza (`FAR <-> MELEE`) senza Tattica; sbilancia e dà bonus precisione al colpo dopo. | Attira chiavi, fiale e oggetti oltre grate, baratri o trappole (`pull_distant`). |
| **Piano Monomolecolare** *(Aciukinesis)* | 2 | Lama spaziale su singolo arto: altissima amputazione, precisione invariata anche da `FAR`. | Recide catene pesanti, cavi d'acciaio e sbarre in totale silenzio (`cut_metal`). |
| **Morsa Gravitazionale** | 1 | Schiaccia al suolo: se ha già 1 gamba ferita/recisa abbatte in `PRONE` (apre la Testa). | Attiva pedane a pressione a distanza o fa crollare impalcature/tubi sui nemici. |

### 1.4 Cronocinesi — `[TIME]`

| Incantesimo | AP | Combattimento | Fuori dal Combattimento |
| :--- | :---: | :--- | :--- |
| **Senescenza** *(Gerontokinesis)* | 1 | Invecchia di decenni un arto rendendo ossa/corazze friabili (azzera difesa parte). | Fa marcire all'istante porte di legno sigillate, cinghie o grate ossidate (`corrode_lock`). |
| **Stasi Locale** | 2 | Congela un arto per 2 turni: non agisce e diventa `Sure-Hit`. | Ferma ventole/trappole a scatto oppure congela un cadavere fresco (`freeze_corpse`). |
| **Frazione di Secondo** | 1 | `+35%` precisione al prossimo colpo (chiave per `HEAD`) + lampo sul prossimo bersaglio nemico. | Rallenta per 4s i nemici pattuglianti per superare il loro cono visivo senza combattere. |

### 1.5 Materiocinesi — `[KNOWLEDGE]`

| Incantesimo | AP | Combattimento | Fuori dal Combattimento |
| :--- | :---: | :--- | :--- |
| **Filo di Sutura** *(Filukinesis)* | 1 | Lega un arto con fili metallici: riduce danno dell'arto e impedisce cambio distanza. | Ripara valvole, ricuce cavi o scassina serrature/reliquiari d'ottone (`pick_lock`). |
| **Lacerazione Vitrea** | 2 | Frantuma placche, vetro o innesti cyber lasciando schegge che danneggiano a ogni azione nemica. | Manda in frantumi teche cliniche blindate o sigilli metallici (rischio rumore). |
| **Tempra d'Ottone** | 1 | Patina metallica su arma/pelle (Riduzione Danni + bonus perforazione al prossimo colpo fisico). | Salda porte alle tue spalle contro inseguitori o stabilizza composti contaminati. |

### 1.6 Vacuocinesi — `[VOID]`

| Incantesimo | AP | Combattimento | Fuori dal Combattimento |
| :--- | :---: | :--- | :--- |
| **Taglio Silente** | 1 | Lama d'ombra che ignora armature fisiche e silenzia Cinesi/richiami nemici per 2 turni. | Azzera rumore intorno a te per forzare porte o aggirare creature cieche (`silence_zone`). |
| **Amnesia Motoria** *(Identitatemkinesis)* | 2 | Cancella come usare l'arto scelto per 2 turni (incapacita senza rischiare il cranio). | Cancella ultimi istanti dalla memoria di un PNG (azzera sospetti / Cattive Differite). |
| **Sguardo del Vuoto** | 1 | Danno che scala con Instabilità (`eye_telemetry.dat`) ed Exo-Memorie Assimilate; genera Corruzione. | Rivela porte inesistenti, scritte cancellate, entità invisibili e segreti (`reveal_void`). |

---

## 2. Le 30 Mosse di Via Estrattiva (Tier 1)

### 2.1 Biocinesi

* **Necromante (Ematocineta) — Pressione Arteriosa (1 AP):** Emorragia interna letale sul Torso (cranio intatto) | Fa esplodere tubature/valvole a pressione biologica.
* **Onirofago (Genocineta) — Innesto Chimera (2 AP):** Deforma arto nemico (calo precisione) o muta tessuto proprio per difesa | Altera pelle/odore contro mutanti o scanner biometrici.
* **Telepate (Neurocineta) — Cortocircuito Algico (1 AP):** Dolore fantasma fa saltare azione all'arto tenendo bersaglio sveglio (Beta-Gamma) | Interroga PNG o seda proprio dolore in mappa.
* **Druido (Micocineta) — Spore Sedative (1 AP):** Miceli anestetici (`+20%` successo Estrazione Limbica in combattimento attivo) | Crea ponti di micelio o sigilla fessure di gas.
* **Inestrattore (Egocineta) — Picco Tiroideo (1 AP):** `+1 AP` al turno dopo e immunità panico/stordimento senza Corruzione | Scatto esplosivo su trappole o forza porte a mani nude.

### 2.2 Atmocinesi

* **Necromante (Criocineta) — Rigor Istantaneo (2 AP):** Congela arto rendendolo fragile alla mutilazione; conserva cadavere se letale | Congela pozze d'acido/icore o raffredda valvole roventi.
* **Onirofago (Pirocineta) — Febbre Onirica (1 AP):** Ipertermia/delirio (apre Estrazione Theta-Delta su svegli), rischio incenerimento cadavere | Brucia ostruzioni organiche e respinge creature fotofobiche.
* **Telepate (Aerocineta) — Sottrazione d'Aria (1 AP):** Asfissia non letale, silenzia Cinesi e abbatte resistenza mentale | Sposta fumi tossici o incanala aria per origliare dietro porte.
* **Druido (Idrocineta) — Viscosità Abissale (1 AP):** Trasforma sangue/liquidi sulle gambe in catrame bloccando fuga/distanza | Purifica liquidi contaminati o drena camere allagate.
* **Inestrattore (Elettrocineta) — Defibrillazione Sinaptica (1 AP):** Su di sé rimuove stordimento/Stress; su cyber manda in cortocircuito l'arto | Ricarica terminali, apre porte EM, disinnesca trappole elettriche.

### 2.3 Spaziocinesi

* **Necromante (Gravitocineta) — Peso del Sudario (2 AP):** Schiaccia Torso (cranio intatto) e impedisce a nemici `PRONE` di rialzarsi | Fa crollare gabbie/tubature su nemici prima dello scontro.
* **Onirofago (Fendicineta) — Soglia Liminale (1 AP):** Scambia distanze e induce confusione euclidea (facilita Estrazione Theta-Delta) | Micro-teletrasporto oltre grate, finestre rotte o baratri.
* **Telepate (Vettorocineta) — Deviazione Balistica (1 AP):** Altissima chance di deviare il prossimo colpo (`MISS`) riflettendo parte dell'impatto | Devia dardi di trappole o fa rimbalzare oggetti/leve.
* **Druido (Sismocineta) — Tremore Tellurico (2 AP):** Colpisce entrambe le gambe (multi-arto inferiore) applicando `STAGGERED` | Percepisce stanze segrete e pattuglie tramite vibrazioni.
* **Inestrattore (Telecineta) — Esoscheletro Cinetico (1 AP):** Aumenta Riduzione Danni e impatto colpi fisici per 2 turni | Solleva macerie pesanti e tiene aperte saracinesche.

### 2.4 Cronocinesi

* **Necromante (Entropocineta) — Spasmo Post-Mortem (1 AP):** Riavvolge di 3s cadavere deteriorato riaprendo Estrazione Post-Mortem (o fa colpire arto reciso) | Ricostruisce brevemente oggetti distrutti o scene di morte.
* **Onirofago (Ciclocineta) — Déjà Vu (2 AP):** Micro-loop di 2s che forza turno a vuoto in trance ipnotica (Theta-Delta) | Riavvolge trappola scattata o meccanismo fallito entro 3s.
* **Telepate (Precognitore) — Anticipazione (1 AP):** Unica mossa che rivela il reale intento nemico del turno + bonus schivata | Rivela se un `WorldInteractable` è Buono, Neutro o Cattivo.
* **Druido (Stagionale) — Torpore Invernale (1 AP):** Ferma proprie emorragie o induce letargo in bestie vive (facilita Estrazione Limbica) | Induce sonno letargico in creature pattuglianti.
* **Inestrattore (Tachicineta) — Scatto Cronometrico (2 AP):** Attacco fisico gratuito ad alta precisione ignorando distanza | Attraversa corridoi sorvegliati o trappole sincronizzate.

### 2.5 Materiocinesi

* **Necromante (Mineralocineta) — Calcificazione (1 AP):** Blocca articolazioni di un arto per 1 turno o indurisce proprio strato `BONES` | Estrae sali/minerali da cadaveri o solidifica fango instabile.
* **Onirofago (Mercuriale) — Vapore d'Etere (1 AP):** Foschia narcotica induce sonnolenza (Theta-Delta) e offusca vista nemica | Scioglie sigilli piombo/cera e addormenta sentinelle umane.
* **Telepate (Meccanocineta) — Interferenza d'Ottone (1 AP):** Sovraccarica protesi/armi meccaniche con shock neurale (cervello intatto) | Hackera serrature cliniche, ascensori, terminali e allarmi.
* **Druido (Acidocineta) — Morsura Corrosiva (2 AP):** Scioglie armature/piastre ossee con danno continuo (Testa intatta) | Corrode lucchetti pesanti, grate saldate e ostacoli organici.
* **Inestrattore (Forgiatore) — Vincolo di Ferro (1 AP):** Catene inchiodano un arto azzerandone evasione e impedendo ritirata | Crea appigli, ponti improvvisati o rinforza porte.

### 2.6 Vacuocinesi

* **Necromante (Umbracineta) — Recisione dell'Ombra (2 AP):** Danno letale colpendo l'ombra di un arto senza versare sangue né toccare cranio | Spegne/sposta luci a distanza creando coni d'ombra sicuri.
* **Onirofago (Oblivionista) — Ancora Spezzata (1 AP):** Dissocia bersaglio (Theta-Delta); danno extra se hai Exo-Memorie Assimilate | Cancella tracce di sangue o presenza dalla memoria breve di PNG.
* **Telepate (Silenziatore) — Censura Neurale (2 AP):** Cecità/sordità 2 turni (crollo precisione nemica, Testa esposta) | Isola acusticamente un'intera stanza azzerando allarmi.
* **Druido (Abissale) — Fame Primordiale (1 AP):** Marchia arto ferito: attacchi successivi drenano Buffer e facilitano Estrazione Limbica | Fiuta entità invisibili, predatori nascosti e cadaveri freschi.
* **Inestrattore (Annullatore) — Soppressione del Segnale (1 AP):** Dissolve Cinesi attive, scudi psichici o stati mentali (blocca Corruzione turno) | Disperde anomalie del Falso Vuoto e sigilli esoterici.

---

## 3. Le 90 Specializzazioni Tier 2 (Passiva Trasformativa + Mossa Firma)

### 3.1 Biocinesi (15)

 1. **Ematocineta (Necr. Pura):** *Passiva:* Arti sanguinanti potenziano Biocinesi e riducono Buffer; Cuore immune emorragia. | *Firma:* **Marea Arteriosa (2 AP)** — Detona sanguinamenti sul Torso (cranio intatto) / Cristallizza sangue in fiale o esche.
 2. **Necrocineta (Necr.):** *Passiva:* Consuma resti di 1 cadavere recente al posto del Buffer. | *Firma:* **Marionetta Cadaverica (2 AP)** — Rianima cadavere/arto per colpire e assorbire 1 attacco / Muove cadaveri su trappole o pedane.
 3. **Lich (Necr.):** *Passiva:* Riduzione danni fisici + innesti necrotici al Tavolo Chirurgico (alta Corruzione, bassa Dissociazione). | *Firma:* **Sutura Necrotica (1 AP)** — Assorbe carne/ossa per curare HP e integrità organi / Attraversa miasmi/acidi biologici.
 4. **Genocineta (Onir. Pura):** *Passiva:* Rimodella 1 strato corporeo a inizio scontro. | *Firma:* **Metamorfosi Chimerica (2 AP)** — Deforma arto nemico o muta braccio proprio / Imita impronta genetica per sigilli biologici.
 5. **Onirocineta (Onir.):** *Passiva:* Biocinesi infligge micro-delirio; danno scala con bassa Lucidità avversaria. | *Firma:* **Incubo Incarne (2 AP)** — Fobia fisica colpisce 2 arti casuali e apre Theta-Delta / Mette in fuga pattuglie.
 6. **Cefalofago (Onir.):** *Passiva:* Mosse su `HEAD` alterano fluido cerebrospinale senza spaccare cranio (bonus precisione + Estrazione a distanza). | *Firma:* **Suzione Cefalica (2 AP)** — Drena Exo-Memorie stordendo (rischio spappolamento se letale) / Legge ultimi 10s visivi da cervello estratto.
 7. **Illusocineta (Telep.):** *Passiva:* Dopo `MISS`, nemico resta disorientato al turno successivo. | *Firma:* **Teatro Fantasma (2 AP)** — Forza `MISS` nemico esponendo `HEAD` 1 turno / Invisibilità percettiva verso senzienti.
 8. **Algocineta (Telep.):** *Passiva:* Ferite lievi contano come dolore grave; potenzia Cortocircuito Algico. | *Firma:* **Spasmo Autolesivo (2 AP)** — Braccio nemico armato colpisce il proprio Torso / Paralisi silenziosa su sentinelle.
 9. **Burattinaio Neurale (Telep.):** *Passiva:* Scarica parte dello Stress Sinaptico nel cervello bersaglio. | *Firma:* **Tabula Motoria (2 AP)** — Azzera difesa/schivata/Cinesi per 2 turni / Suggerisce 1 comando semplice a PNG umano.
10. **Micocineta (Druido Pura):** *Passiva:* Spore ogni turno curano Polmoni/HP e indeboliscono nemici. | *Firma:* **Radicamento Parassita (2 AP)** — Blocca entrambe le gambe (`PRONE` se ferite) drenando vita / Germoglia cure da cadaveri.
11. **Ratking / Ratqueen (Druido):** *Passiva:* Colonie simbiotiche in `SKIN/ORGANS` (morso bonus se colpito in `MELEE`). | *Firma:* **Sciame Sovrano (2 AP)** — Sciame divora arti feriti, applica infezione e disturba mira / Esplora fessure e recupera chiavi.
12. **Licantropo (Druido):** *Passiva:* Lussazione e `MELEE` diventano assalti ferali ad alta recisione; Corruzione alza sensi. | *Firma:* **Mutazione Aberrante (1 AP)** — Forma lupo 3 turni (+HP/recisione/schivata, blocca Oggetti/linguaggio) / Sfonda barriere e fiuta oltre muri.
13. **Egocineta (Inestr. Pura):** *Passiva:* Raddoppia bonus passivi di 6 Organi e Lobi non corrotti; alta resistenza Dissociazione. | *Firma:* **Iper-Omeostasi (1 AP)** — 2 turni: rimuove Sanguinamento/Tossine, azzera malus precisione, `+1 AP` turno dopo / Regge prove fisiche estreme.
14. **Clonocineta (Inestr.):** *Passiva:* Fino a 2 appendici/cloni parziali; clone completo richiede morte corpo originale. | *Firma:* **Scissione Effimera (2 AP)** — Copia 2 turni per secondo attacco/scudo e trasferimento coscienza alla morte / Mano/occhio oltre muri.
15. **Medico della Peste (Inestr.):** *Passiva:* Consumabili amplificati in Stomaco/Fegato; converte medicine in patogeni. | *Firma:* **Inoculazione Virulenta (1 AP)** — Ceppo mirato contagioso tra arti / Sintetizza antidoti da scarti organici.

### 3.2 Atmocinesi (15)

16. **Criocineta (Necr. Pura):** *Passiva:* Ipotermia a 2 cariche raddoppia danno recisione. | *Firma:* **Zero Locale (2 AP)** — Congela arto + arresto cardiaco Torso (cranio intatto) / Lastre ghiaccio su baratri e preserva cadaveri.
17. **Bose-Einstein (Necr.):** *Passiva:* Da fermo/`Guardia` riduce danni e rende il prossimo colpo `Sure-Hit`. | *Firma:* **Collasso Coerente (2 AP)** — Propaga 50% del danno di un arto a tutti gli altri / Attraversa sigilli solidi raffreddati.
18. **Superfluido (Necr.):** *Passiva:* Attrito zero: alta schivata, immune a prese, cambi distanza ridotti. | *Firma:* **Flusso Senza Attrito (1 AP)** — 2 turni: lame scivolano (`MISS`) e tuo colpo aggira corazze / Scivola su pareti e grate strette.
19. **Pirocineta (Onir. Pura):** *Passiva:* Nemici in fiamme subiscono danno crescente e calano resistenza Theta-Delta. | *Firma:* **Pira Cauterizzante (2 AP)** — Fiamme bianche; su di sé cauterizza emorragie / Incenerisce ostruzioni organiche e corpi infetti.
20. **Plasmacineta (Onir.):** *Passiva:* Archi di plasma ignorano armature ottone/acciaio/osso. | *Firma:* **Arco Chirurgico (2 AP)** — Amputazione estrema (incenerisce se colpisce cranio) / Taglia porte blindate e casseforti.
21. **Magmacineta (Onir.):** *Passiva:* Scorie incandescenti appesantiscono gambe nemiche. | *Firma:* **Colata Vetrificante (2 AP)** — Crosta rovente blocca arto con danno continuo / Salda porte metalliche o plasma appigli.
22. **Aerocineta (Telep. Pura):** *Passiva:* Bonus schivata `MID/FAR` + 1 cambio distanza gratis/scontro. | *Firma:* **Vuoto Polmonare (2 AP)** — Stordimento da ipossia 1 turno (cervello integro) / Disperde gas e trasporta oggetti nei condotti.
23. **Fonocineta (Telep.):** *Passiva:* Infrasuoni generano ansia (-precisione nemica) e amplificano udito. | *Firma:* **Risonanza di Rottura (2 AP)** — Frantuma arto dall'interno e disorienta timpani / Sonar oltre muri, imita voci, rompe teche.
24. **Barocineta (Telep.):** *Passiva:* Colpire 2 volte lo stesso arto provoca implosione bonus. | *Firma:* **Implosione Atmosferica (2 AP)** — Danni interni diffusi + `PRONE` su sbilanciati / Implode porte sigillate dall'interno.
25. **Idrocineta (Druido Pura):** *Passiva:* Umidità/sangue riducono Buffer e rimuovono acidi/ustioni. | *Firma:* **Getto Idrostatico (2 AP)** — Lama d'acqua trancia arto anche da `FAR` e respinge / Lava acidi e aziona meccanismi idraulici.
26. **Parassitocineta (Druido):** *Passiva:* Micro-parassiti acquatici indeboliscono arto e rigenerano Buffer. | *Firma:* **Marea Sanguisuga (2 AP)** — Rallenta gambe, drena vita e facilita Estrazione Limbica / Infiltra sistemi idrici.
27. **Leviatano (Druido):** *Passiva:* Bonus precisione al buio/acqua + pressione devastante `MELEE`. | *Firma:* **Morso dell'Abisso (2 AP)** — Sonar stordente + tenaglia idrostatica ad alta mutilazione / Sonar rivela passaggi sommersi.
28. **Elettrocineta (Inestr. Pura):** *Passiva:* Accelera `SNP`: `+10%` precisione fisica + danno extra su bagnati/cyber. | *Firma:* **Scarica Tetanica (2 AP)** — Disarma 1 turno (paralizza se bagnato) / Alimenta generatori e riavvia Incisori.
29. **Magnetocineta (Inestr.):** *Passiva:* Devia metallo nemico (`MISS`) e potenzia armi metalliche. | *Firma:* **Strappo Ferromagnetico (2 AP)** — Strappa armi/placche/innesti cyber / Attira chiavi metalliche oltre muri o manipola casseforti.
30. **Fotocineta (Inestr.):** *Passiva:* Rifrazione riduce visibilità + danno extra su creature abissali. | *Firma:* **Lampo Stroboscopico (1 AP)** — Cecità 2 turni (`-45%` precisione, Testa esposta) / Illumina buio anomalo e rifrange sensori.

### 3.3 Spaziocinesi (15)

31. **Gravitocineta (Necr. Pura):** *Passiva:* Danno extra su `PRONE`/gambe ferite; impedisce di rialzarsi o fuggire. | *Firma:* **Implosione Toracica (2 AP)** — Collasso viscerale Torso (cranio intatto) / Fa collassare lastre verso condotti inferiori.
32. **Singolarità (Necr.):** *Passiva:* Micro-vortici azzerano difesa fisica dell'arto colpito. | *Firma:* **Orizzonte d'Eventi (2 AP)** — Amputazione quasi certa (annichilisce cadavere se uccide) / Polverizza macerie in silenzio.
33. **Ossario Orbitale (Necr.):** *Passiva:* Arti mutilati/cadaveri generano scudo d'ossa orbitante. | *Firma:* **Tempesta di Reliquie (2 AP)** — Colpisce 2 arti distinti con lacerazioni / Intercetta prima trappola a proiettile.
34. **Fendicineta (Onir. Pura):** *Passiva:* Ignora penalità distanza; vertigine euclidea facilita Theta-Delta. | *Firma:* **Taglio Non-Euclideo (2 AP)** — Aggira `Guardia` e armature frontali / Ponte spaziale momentaneo su baratri.
35. **Labirintomante (Onir.):** *Passiva:* Cambi distanza/Soglia Liminale alzano drasticamente `MISS` nemico. | *Firma:* **Corridoio Infinito (1 AP)** — Attacchi `MELEE` a vuoto 2 turni + calo lucidità / Semina inseguitori in anello spaziale.
36. **Fuori-Fase (Onir.):** *Passiva:* Bonus schivata costante a costo di lieve Dissociazione. | *Firma:* **Scarto Dimensionale (1 AP)** — Immunità 1 attacco fisico + contrattacco `Sure-Hit` / Attraversa pareti sottili o porte chiuse.
37. **Vettorocineta (Telep. Pura):** *Passiva:* Ogni `MISS` nemico accumula `+15%` precisione al colpo dopo. | *Firma:* **Inversione di Traiettoria (1 AP)** — Devia prossimo attacco contro il nemico stesso stordendolo / Riorienta gas o dardi.
38. **Recisore (Telep.):** *Passiva:* Affila armi e amplifica amputazione. | *Firma:* **Filo d'Assoluto (2 AP)** — Amputazione netta anche attraverso corazze / Recide sigilli blindati o innesti da cadaveri.
39. **Morsa Cinetica (Telep.):** *Passiva:* Riduce danno degli arti colpiti al turno seguente. | *Firma:* **Stretta Telecinetica (2 AP)** — Blocca entrambe le braccia 1 turno (Estrazione Beta-Gamma) / Immobilizza PNG in fuga o portoni.
40. **Sismocineta (Druido Pura):** *Passiva:* Bonus precisione e frattura su `STAGGERED`/`PRONE`. | *Firma:* **Frattura Tettonica (2 AP)** — Abbatte `PRONE` e frantuma gamba ferita / Crolla muri lesionati rivelando segreti.
41. **Spaccapietre (Druido):** *Passiva:* Rinforza `BONES`; `MELEE` ignora corazze ossee e stordisce. | *Firma:* **Maglio Tellurico (2 AP)** — Devasta arto/Torso a bruciapelo spaccando difese / Frantuma lucchetti e statue a mani nude.
42. **Voragine (Druido):** *Passiva:* Terreno fratturato crolla schivata e blocca cambio distanza. | *Firma:* **Fauce del Sottosuolo (2 AP)** — Intrappola entrambe le gambe (facilita Estrazione Limbica) / Scava fosse su pattuglie.
43. **Telecineta (Inestr. Pura):** *Passiva:* Riduce costo Buffer (zero Corruzione) e stabilità contro spinte. | *Firma:* **Onda d'Urto Sferica (2 AP)** — Respinge a `FAR`, spazza nubi e danneggia arti / Sposta macchinari pesantissimi.
44. **Balistico (Inestr.):** *Passiva:* Forte bonus danno e precisione da `FAR` usando detriti. | *Firma:* **Accelerazione Terminale (2 AP)** — Perforazione e amputazione a distanza / Colpisce interruttori o serrature oltre baratri.
45. **Inerzia Zero (Inestr.):** *Passiva:* Accumula Carica Cinetica parando o subendo colpi. | *Firma:* **Rilascio Inerziale (1 AP)** — Assorbe prossimo colpo e contrattacca l'arto offensivo / Annulla cadute e attraversa presse.

### 3.4 Cronocinesi (15)

46. **Entropocineta (Necr. Pura):** *Passiva:* Decadimento passivo ogni turno sugli arti colpiti. | *Firma:* **Decadimento Terminale (2 AP)** — Invecchia arto/Torso (cranio intatto) / Polverizza catene e porte deteriorate in silenzio.
47. **Fossilizzatore (Necr.):** *Passiva:* Calcifica tessuti bloccando rigenerazione avversaria. | *Firma:* **Pietrificazione Parziale (2 AP)** — Arto fossile 2 turni (colpo contundente lo frantuma) / Stabilizza cadaveri o solidifica melme.
48. **Riesumatore Temporale (Necr.):** *Passiva:* Estrazione Post-Mortem anche su cadaveri vecchi/mummificati a cranio intatto. | *Firma:* **Seconda Agonia (2 AP)** — Cadavere combatte 2 turni e assorbe 1 attacco / Strappa frasi/codici a cadaveri chiave.
49. **Ciclocineta (Onir. Pura):** *Passiva:* Ogni `MISS` nemico facilita Estrazione Theta-Delta. | *Firma:* **Ripetizione Coatta (2 AP)** — Riapplica ultimo attacco subito come eco `Sure-Hit` / Riavvolge battuta di dialogo fallita.
50. **Stasi Onirica (Onir.):** *Passiva:* Stasi Locale +1 turno e azzera resistenza Theta-Delta. | *Firma:* **Sospensione del Sogno (2 AP)** — Congela intero nemico 1 turno / Congela sentinella o mostro per 8s reali.
51. **Paradosso (Onir.):** *Passiva:* Sotto 30% HP/Lucidità dona `+1 AP` bonus (1/scontro) a costo di Corruzione. | *Firma:* **Annullamento Causale (1 AP)** — Riporta HP/stati al turno prima (alta Corruzione, calo `Sense of Self`) / Annulla danno trappola entro 5s.
52. **Precognitore (Telep. Pura):** *Passiva:* Anticipazione `0 AP` ogni 2 turni + rivela criticità colpo. | *Firma:* **Scacco Futuro (2 AP)** — Forza `MISS` nemico + colpo preventivo `Sure-Hit` stordente / Visione pattuglie oltre porte.
53. **Sincronizzatore (Telep.):** *Passiva:* Break Refund indebolisce precisione/reattività nemica. | *Firma:* **Furto di Battito (2 AP)** — `+2 AP` al turno dopo mentre nemico rallenta (Beta-Gamma) / Aziona leve lontane simultaneamente.
54. **Eco Causale (Telep.):** *Passiva:* Colpi lasciano Frattura Temporale fino al turno dopo. | *Firma:* **Risonanza del Colpo (1 AP)** — Detona Fratture riapplicando 60% danno precedente / Eco ripete azione fisica (pedana/valvola) per 6s.
55. **Stagionale (Druido Pura):** *Passiva:* Alterna Crescita (+danno) e Quiete (+cura/freno emorragie). | *Firma:* **Equinozio Biologico (2 AP)** — Sfianca nemico (Estrazione Limbica) e rigenera tessuti / Germoglia o appassisce flora/spore.
56. **Ibernatore (Druido):** *Passiva:* Rallenta emorragie, tossine e infezioni. | *Firma:* **Coma Indotto (2 AP)** — Bestia ferita entra subito in `INCAPACITATED` (Estrazione 100%) / Morte apparente contro predatori e congela veleni.
57. **Atavico (Druido):** *Passiva:* Forte bonus `MELEE`, ma accelera perdita Area di Broca. | *Firma:* **Regressione Primordiale (2 AP)** — Rigetto violento innesti cyber + vulnerabilità recisione / Calma bestie del settore.
58. **Tachicineta (Inestr. Pura):** *Passiva:* `+10%` schivata base + 1 cambio distanza `0 AP`/scontro. | *Firma:* **Raffica Accelerata (2 AP)** — 3 attacchi fisici rapidi senza Corruzione / Velocità 2x per 5s reali.
59. **Dilatatore (Inestr.):** *Passiva:* Dimezza penalità di evasione sulla `HEAD`. | *Firma:* **Istante Perfetto (2 AP)** — Singolo `Sure-Hit` critico anche su `HEAD` in piedi / Disinnesca trappole millimetriche.
60. **Ancora Temporale (Inestr.):** *Passiva:* Fissa Punto di Ancoraggio fisico a inizio scontro. | *Firma:* **Ritorno all'Ancora (1 AP)** — Rimuove ferite critiche senza Corruzione (1/scontro) / Riavvolge posizione e stato entro 15s in mappa.

### 3.5 Materiocinesi (15)

61. **Calcificatore (Necr. Pura):** *Passiva:* Colpire indurisce proprie `BONES` e irrigidisce articolazioni nemiche. | *Firma:* **Sperone Osseo (2 AP)** — Schegge interne su arto/Torso (cranio intatto) / Ripara leve e sigilla crepe tossiche.
62. **Cenerario (Necr.):** *Passiva:* Cenere Alcalina brucia ferite e blocca rigenerazione. | *Firma:* **Sudario di Cenere (2 AP)** — Danno estremo + cecità (incenerisce cadavere se uccide) / Dissolve cadaveri infetti o serrature.
63. **Vetrificatore (Necr.):** *Passiva:* Emorragie diventano micro-schegge di vetro auto-laceranti. | *Firma:* **Rottura Vitrea (2 AP)** — Vetrifica e frantuma sangue in un arto (alta amputazione) / Lastre di vetro su pozze o apre teche.
64. **Mercuriale (Onir. Pura):** *Passiva:* Cambia forma arma fluida `0 AP` (1/turno). | *Firma:* **Lama d'Argento Vivo (2 AP)** — Intossicazione neurologica (Theta-Delta) e blocca fuga / Replica chiavi interne o ponti conduttivi.
65. **Miasmatico (Onir.):** *Passiva:* Fumi narcotici riducono mira nemica e rafforzano Polmoni. | *Firma:* **Camera d'Etere (2 AP)** — Abbatte resistenza Theta-Delta + confusione 2 turni / Addormenta sentinelle oltre grate.
66. **Trasmutatore (Onir.):** *Passiva:* Altera densità di armi/corazze metalliche colpite. | *Firma:* **Piombo e Cera (2 AP)** — Azzera corazza arto e rende inerte arma nemica 2 turni / Piega sbarre o lucchetti in silenzio.
67. **Meccanocineta (Telep. Pura):** *Passiva:* Bonus contro cyber/meccanici; `-25%` Dissociazione da propri innesti cyber. | *Firma:* **Grippaggio Totale (2 AP)** — Stordisce meccanicamente bersagli cyber (Beta-Gamma) / Controlla ascensori, torrette e porte blindate.
68. **Suturocineta (Telep.):** *Passiva:* Filo di Sutura lega 2 arti; precisione extra chirurgica. | *Firma:* **Tela del Chirurgo (2 AP)** — Amputazione chirurgica precisa che ricuce subito il taglio / Tesse fili d'allarme e ricuce PNG.
69. **Sovraccarico (Telep.):** *Passiva:* Spinge innesti cyber oltre soglia (`+15%` danno/precisione, lieve Stress). | *Firma:* **Cortocircuito di Rete (2 AP)** — Spasmo neurale e disarmo su innesti/metallo / Estrae dati da console o spegne luci/telecamere.
70. **Acidocineta (Druido Pura):** *Passiva:* Corrosione abbatte resistenza mutilazione ogni turno; Stomaco/Pelle resistenti acidi. | *Firma:* **Secrezione Vitriolica (2 AP)** — Divora placche e calma bestie vive / Scioglie sigilli acciaio e carne calcificata.
71. **Ruggine Vivente (Druido):** *Passiva:* Parate e colpi degradano arma/innesto nemico. | *Firma:* **Piaga d'Ossido (2 AP)** — Sbriciola arma metallica o braccio cyber (Testa intatta) / Polverizza grate saldate e trappole meccaniche.
72. **Cristallizzatore (Druido):** *Passiva:* Turni difensivi accumulano scaglie su `SKIN/BONES` (+DR e contraccolpo `MELEE`). | *Firma:* **Geode Articolare (2 AP)** — Cristalli nelle articolazioni bloccano arto + `STAGGERED` / Sigilla gas o crea gradini su pareti.
73. **Forgiatore (Inestr. Pura):** *Passiva:* Riforgia arma senza Corruzione né consumo risorse. | *Firma:* **Arsenale Istantaneo (2 AP)** — Plasma arma su misura per distanza attuale ad alta penetrazione / Crea grimaldelli e attrezzi sul posto.
74. **Catenaio (Inestr.):** *Passiva:* Vincolo di Ferro infligge stritolamento e trascina a `MELEE` gratis. | *Firma:* **Strappo delle Catene (2 AP)** — Altissima amputazione su arto ferito + `PRONE` / Calata in pozzi o incatena porte.
75. **Demolitore (Inestr.):** *Passiva:* `+20%` critico su arti danneggiati e bonus contro corazzati. | *Firma:* **Punto di Rottura (2 AP)** — Ignora 100% difesa fisica e spezza l'osso / Abbatte silenziosamente pareti finte e casseforti.

### 3.6 Vacuocinesi (15)

76. **Umbracineta (Necr. Pura):** *Passiva:* Al buio bonus schivata e precisione senza scalfire cranio. | *Firma:* **Impalamento d'Ombra (2 AP)** — Inchioda Torso con emorragia letale (cervello integro) / Scivola tra coni d'ombra.
77. **Eclissi (Necr.):** *Passiva:* Oscura arena (`-35%` precisione nemica); Lobo Occipitale vede al buio. | *Firma:* **Notte Assoluta (1 AP)** — Cecità 2 turni ed espone arti / Spegne luci e sensori ottici di un'area per 12s.
78. **Doppio d'Ombra (Necr.):** *Passiva:* Ombra dimezza 1 attacco nemico/scontro. | *Firma:* **Scissione dell'Ombra (2 AP)** — Replica ogni tuo attacco con colpo d'ombra per 2 turni / Spia sotto porte e aziona interruttori.
79. **Oblivionista (Onir. Pura):** *Passiva:* Turni persi nemici rigenerano Buffer `[VUOTO]` e facilitano Theta-Delta. | *Firma:* **Voragine Mnemonica (2 AP)** — Apre subito Theta-Delta con bonus e rimuove buff / Cancella ostilità recente da PNG.
80. **Senza-Volto (Onir.):** *Passiva:* Basso `Sense of Self` potenzia Vacuocinesi; senzienti esitano. | *Firma:* **Cancellazione del Nome (2 AP)** — Effetto `face_erasure`: crollo psicologico e resa sui deboli / Passa inosservato davanti a fazioni ostili.
81. **Falso Sé (Onir.):** *Passiva:* Exo-Memorie Assimilate potenziano cast; lega 1 oggetto personale. | *Firma:* **Sacrificio Vicario (1 AP)** — Brucia Exo-Memorie Assimilate per colpo `Sure-Hit` (erode `Sense of Self`) / Apre porte legate a echi emotivi.
82. **Silenziatore (Telep. Pura):** *Passiva:* Taglio Silente blocca Cinesi/allarmi; meno Stress Sinaptico. | *Firma:* **Silenzio Sinaptico (2 AP)** — Taglia nervi periferici 1 turno (cervello sveglio Beta-Gamma) / Azioni completamente mute per 15s.
83. **Censura Sensoriale (Telep.):** *Passiva:* Censura Neurale colpisce 2 sensi insieme alzando mira su `HEAD`/arti. | *Firma:* **Camera Anedonica (2 AP)** — Deprivazione sensoriale: `MISS` altissimo + danno mentale / Oscura vista e udito sentinelle 10s.
84. **Eco dell'Occhio (Telep.):** *Passiva:* Danno scala con Instabilità in `eye_telemetry.dat`. | *Firma:* **Sguardo Rivelatore (2 AP)** — Squarcio `Sure-Hit` scalato su Instabilità (aumenta attenzione Occhio) / Rivela porte e verità proibite.
85. **Fame del Vuoto (Druido Pura):** *Passiva:* Arti amputati/feriti ripristinano HP e Buffer. | *Firma:* **Divoramento d'Abisso (2 AP)** — Cura pesante (inclusi Stomaco/Intestino) e facilita Estrazione / Assorbe cadaveri in mappa (Corruzione).
86. **Mimesi d'Abisso (Druido):** *Passiva:* Primo attacco da nascosto/ombra `+30%` precisione e recisione. | *Firma:* **Scomparsa Predatoria (1 AP)** — Non bersagliabile 1 turno + imboscata / Semi-invisibilità 8s reali in esplorazione.
87. **Scorticatore di Realtà (Druido):** *Passiva:* `MELEE` lacera carne e mente (accelera corruzione Lobo Frontale). | *Firma:* **Artiglio del Non-Essere (2 AP)** — Altissima amputazione + panico su creature vive / Lacera barriere anomale del Falso Vuoto.
88. **Annullatore (Inestr. Pura):** *Passiva:* Immunità parziale Cinesi/allucinazioni; Soppressione rimborsa `+1 AP`. | *Firma:* **Muro di Negazione (2 AP)** — Spegne Cinesi nemiche e danneggia anomalie senza Corruzione / Cancella campi psichici e trappole esoteriche.
89. **Collasso del Vuoto (Inestr.):** *Passiva:* Armi fisiche ignorano scudi psichici e riducono difesa permanente. | *Firma:* **Cancellazione Locale (2 AP)** — `Sure-Hit`, amputazione quasi certa (alza Instabilità globale) / Cancella porte blindate o trappole.
90. **Asceta (Inestr.):** *Passiva:* Corruzione cresce a metà velocità; alta resistenza al Collasso. | *Firma:* **Vuoto Interiore (1 AP)** — 2 turni immune a Corruzione, dolore, panico e alterazioni; precisione 100% / Attraversa stanze di delirio indenne.