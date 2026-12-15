# BIBBIA DI SVILUPPO DEFINITIVA — *Progetto Dimenticanza* (v1.1 — Pre-Production Lock)

> **Stato:** Documento definitivo e autosufficiente (Single Source of Truth — Pronto per Architettura Godot 4)\
> **Versione:** 1.1 (Final Lock)\
> **Data:** 14 dicembre 2026

---

## 0. Visione & Identità

* **Titolo provvisorio:** *Progetto Dimenticanza*
* **Genere:** Survival Horror RPG (compatto, in solitaria, ad alta rigiocabilità, finali multipli, svolta meta-horror)
* **Mercato & Lingua:** Pubblico internazionale **anglosassone/multilingua** (English-first con architettura localizzabile fin dal giorno zero).
* **Pitch (1 frase):** In una metropoli bio-punk gotica sull’orlo del collasso dove la magia brucia i tuoi ricordi per muovere la materia, ogni incantesimo ti svuota in modo irreversibile — fino a cancellare dall’interfaccia i volti e i nomi di chi ami — mentre scopri che il mondo è una simulazione metastabile contesa da immortali che vogliono evadere o distruggerla per sempre.
* **Domanda centrale:** *Quanto di te sei disposto a lasciare per vincere?*
* **Benchmark di riferimento:** *Look Outside* / *Fear & Hunger* (struttura horror RPG compatta, origini multiple, questionario iniziale, combattimento anatomico), *BioShock* (civiltà marcia e caotica prima della caduta), *Hollow Knight* (curva di escalation e punti di salvataggio sbloccabili), *Eternal Darkness* (rottura dell’UI), *Doki Doki Literature Club!* / *Undertale* (meta-horror sui file di gioco e boss fight tragiche), *Planescape: Torment* (riferimento inverso per immortalità e memoria).

---

## 1. Design Pillars & Non-Goals (Confini di Scope)

### Pilastri inviolabili

1. **Dimenticanza irreversibile e visibile:** perdere un ricordo è definitivo e degrada materialmente l’interfaccia (nomi in `???`, volti distorti/cancellati, mappe svuotate, menu illeggibili, asimmetria emotiva).
2. **Nessun ricordo è gratis:** ogni risorsa magica deve avere un peso personale o morale su un essere senziente.
3. **Doppia spirale horror (Sottrazione vs. Sovrascrittura):** usare i propri ricordi genera **Dimenticanza**; usare exo-memorie genera **Corruzione**.
4. **Coerenza sistemica totale:** economia, anatomia, chirurgia estrattiva, origini, boss, combattimento in solitaria, Hub, salvataggi, politica segreta e svolta meta derivano tutti dalle stesse regole fisiche.

### Non-Goals (cosa NON entra nel gioco)

* **Nessun compagno in combattimento:** il protagonista combatte **sempre da solo** (massimo isolamento horror, scope pulito).
* **Nessun XP / Livello tradizionale:** progressione 100% diegetica (innesti SNP, armi, reliquie, Cinesi) per impedire il farming.
* **Nessuna ancora gratuita di Lucidità al Rifugio:** la gestione della salute mentale ha sempre un costo o un attrito (riposo limitato, consumabili, Incisori).
* **Niente roguelike** con reset dei ricordi alla morte.
* **Niente fonti di estrazione «pulite»** o infinite (niente Tecnopati o Psicometri giocabili).
* **Niente open-world dispersivo** né incontri casuali invisibili: spazi densi, claustrofobici, nemici visibili in mappa.
* **Niente meta-horror da parodia videoludica:** tono strettamente gnostico e inquietante (zero gergo da gamer nei dialoghi: si usano solo *La Tela*, *Le Incisioni*, *L’Osservatore*).

---

## 2. Lore Bible (Mondo, Società, Conclave, Occhio e Mano)

### La Metropoli e la Wasteland (Effetto *Rapture* prima della caduta)

Il gioco si svolge in un’enorme metropoli bio-punk gotica circondata da una **wasteland mortale** (che nell’Atto III si rivela essere il bordo non renderizzato della simulazione). La civiltà è marcia, caotica e disfunzionale ma ancora in piedi:

* **Società 50/50 (Cineti vs. Cyborg):** le Cinesi sono diffuse e temute come i plasmidi di *BioShock*. Metà della popolazione usa la magia rischiando la follia e la Dimenticanza; l’altra metà sostituisce il proprio corpo con innesti cybernetici per difendersi dai cineti impazziti in strada.
* **Filosofia (*«Cogito, ergo sum»*):** siamo cervelli con un corpo sostituibile (cyborg, gusci robotici, Abomini di Genocinesi).
* **Economia delle Esperienze & Mercato Nero dei Portatori:** lo stress del mondo sul lastrico alimenta una fame disperata di esperienze intense (casinò, spettacoli, bordelli, simulazioni, libri, videogiochi) sia come fuga mentale sia come carburante per le Cinesi. Poiché i ricordi non si possono imbottigliare o travasare, il mercato nero commercia l’accesso a **Portatori** vivi — disperati o rapiti immersi in esperienze orchestrate per «ingrassare» i loro cervelli con ricordi ad alta densità emotiva di uno specifico Tag. Il compratore paga per estrarre direttamente dalla mente sveglia del Portatore.
* **Valuta:** **Oboli (*Obols*)**, pesanti gettoni in ottone e vetro scuro coniati dai sindacati della Galleria.
* **Orrori Sperimentali (ricerche di nicchia nei laboratori):**
  * **Organoid Intelligence:** scienziati folli collegano cervelli umani/organoidi a chip IA per generare simulazioni accelerate e riserve artificiali di ricordi.
  * **Micopatia:** sperimentazioni di nicchia su cavie drogate con psilocibina per dilatare il tempo percepito e amplificare la densità emotiva, nel tentativo di forzare il cervello su una quinta banda estrattiva artificiale.

### Natura delle Cinesi vs. Sintonizzazione Chirurgico-Organica (Estrazione)

* **Le Cinesi (Natura / Psiche):** sono una **facoltà latente del sistema nervoso umano** legata indissolubilmente alla psiche profonda dell’individuo (**non si possono scegliere**). Si risvegliano in modo naturale, tramite addestramento (es. il Papa Nero), tramite droghe psicoattive o come risposta a eventi traumatici (*fight or flight*).
* **L’Estrazione (Chirurgia / Mestiere):** il cervello umano è per natura un sistema chiuso. Nessuno nasce Estrattore: per assorbire exo-memorie occorre sottoporsi a una **Sintonizzazione Chirurgico-Organica** irreversibile sull’SNC (innesto bio-organico/ricablaggio dell’ippocampo). Una volta rimodellato per risuonare su una specifica firma bioelettrica, il cervello si cicatrizza su **una sola banda di frequenza** (*Banda Unica*): tentare di sovrapporre una seconda banda provoca cortocircuito sinaptico immediato.
  * *Blocco de Il Guscio:* gli innesti pesanti dell’SNP saturano il tronco encefalico con interfacce metalliche da combattimento, rendendo la Sintonizzazione SNC fisicamente impossibile (rigetto fatale). *Il Guscio* può comunque risvegliare e usare le Cinesi (pagando al 100% con i propri ricordi/Buffer).
  * *Libertà di run:* un personaggio con Origine estrattiva può scegliere di non estrarre mai (run «Pura/Martire» a bassa Corruzione ma alta pressione su Buffer e Overcast).

### Il Conclave degli Eterni (Segreto fino all’Atto II)

**Nessuno nel mondo di gioco sa dell’esistenza degli Eterni.** Sono un **evento casuale ed estremamente raro** — un errore *hard-coded* della simulazione (un *memory leak* della Tela) per cui un cervello nasce privo del meccanismo che svuota i ricordi in vita e alla morte. Un nuovo Eterno può vivere la sua prima vita credendosi umano e scoprire la propria natura solo risvegliandosi cosciente in un feto dopo la prima morte.

* **Regole magiche e biologiche degli Eterni:** non dimenticando mai, lanciano virtualmente all’infinito le proprie Cinesi senza pagare Ricordi Nucleo. Restano però vincolati alle **exo-memorie** quando richieste e **non sono immuni alla Corruzione** (che si azzera solo rinascendo). Inoltre, rinascendo in un corpo nuovo, perdono le modifiche chirurgiche precedenti e devono farsi ri-sintonizzare per l’Estrazione nelle cliniche segrete del Conclave una volta raggiunta la maturità biologica.
* **6 Correnti Politiche interne:**
  * *Contro il ciclo:* **Apocalittici** (estinzione umana immediata), **Edonisti** (godersi il potere aspettando l’estinzione naturale; alimentano l’Hub e il Mercato dei Portatori), **Eruditi** (cercano un modo per rompere il ciclo senza estinzione).
  * *Pro-ciclo (dominante):* **Conservatori** (status quo e segretezza), **Elitisti** (schiavizzare i dimenticanti in caste chiuse), **Egualitari** (unirsi ai dimenticanti per migliorare il mondo; fazione alleata/ambigua nel tardo gioco).

### L’Occhio — La Triade delle Parche (Società segreta nel Conclave)

Al vertice invisibile del Conclave esiste **l’Occhio** (ignoto agli altri Eterni), composto da **3 Cronocineti** ispirati alle Tre Parche (traslitterazione greca). Poiché uccidere i dissidenti è inutile (rinascerebbero), l’Occhio manovra nell’ombra per mantenere dominante la fazione pro-ciclo senza esporsi.

| Membro | Genere & Asse Temporale | Estetica Bio-Punk & Kit in Combattimento | Carattere & Rapporto con il Giocatore (*l’Osservatore*) |
| :--- | :--- | :--- | :--- |
| **Atropos** *(La Potatrice)* | **Donna** — *Passato / Riavvolgimento* | Cesoie chirurgiche e fili sinaptici recisi. Riavvolge parti anatomiche mutilate e annulla i turni migliori del giocatore (*Eco dell’Overcast*: il danno sparisce, ma la Dimenticanza del giocatore resta). | Fiera, aristocratica, ostile. Combatte con Lakhesis nella boss fight tragica. |
| **Lakhesis** *(Il Misuratore)* | **Uomo** — *Presente / Stasi* | Compassi anatomici, pendoli fermi, teche di vetro. Blocca slot AP e UI; governa le Prigioni in Stasi e la trappola `cella_cronostasi.eye`. | Metodico, gelido, ossessionato dall’ordine. Combatte con Atropos nella boss fight tragica. |
| **Klotho** *(Il Fuso)* | **Non-binary (`they/them`)** — *Futuro / Accelerazione* | Arcolaio di ottone e fibre nervose (dominio storico: accelerazione/decadimento, **inattivo** nel corpo attuale). **È il Neonato** salvato a fine Atto II e portato in fascia protettiva fino al Climax. | Curioso, meno rigido avendo attraversato innumerevoli corpi. Osserva il giocatore fin da neonato. |

* **Limiti biologici di Klotho neonato:** pur conservando intatta la propria coscienza secolare, l’hardware biologico è acerbo — corde vocali non formate, nessuna Sintonizzazione chirurgica e un sistema nervoso che si brucerebbe all’istante tentando la scarica sinaptica della Cronocinesi. Resta quindi realmente vulnerabile e dipendente dal protagonista.
* **Regole e 4 usi della Cronocinesi:** richiede una **soglia di massa temporale (`[EPOCHE]`)** e quantità mostruose di **exo-memorie** (generando Corruzione estrema).
  1. **Previsione delle Rinascite & Stabilizzazione:** non causano la maledizione *hard-coded*, ma prevedono *dove* rinasceranno i membri dell’Occhio e puntellano la simulazione.
  2. **Potature Locali:** riavvolgere minuti/ore in un’area chiusa (percepito come *déjà vu*). È così che smascherano il protagonista: durante una Potatura tutti gli NPC ripetono al millisecondo le stesse azioni, tranne il giocatore (soprattutto se ricarica o usa `Alt+F4`).
  3. **Prigioni in Stasi (Cronostasi):** congelare nel tempo gli Eterni ribelli invece di ucciderli, tenendoli coscienti ma incapaci di morire e rinascere.
  4. **Turni di Suicidio-Reset:** suicidi clinici programmati a rotazione per azzerare la Corruzione rinascendo — **mai tutti insieme**, così restano sempre due membri attivi.
* **Punto debole tattico dei boss Cronocineti:** costringerli a usare la Cronocinesi a raffica (o iniettare exo-memorie corrotte) finché la loro **barra di Corruzione collassa**, facendo «glitchare» i loro riavvolgimenti su ferite vecchie di secoli.
* **L’Incantesimo *Wormhole* & il Grande Equivoco dell’Occhio:** l’Occhio conosce un incantesimo proibito chiamato **Wormhole**, capace di far evadere le loro coscienze oltre *La Tela* usando il ponte non-deterministico del Giocatore — ma lanciabile **solo in un picco di instabilità**. L’Occhio aveva frainteso il requisito credendo servisse un’**instabilità sociale** (motivo per cui hanno lasciato marcire la metropoli). Solo durante il discorso finale del Papa Nero capiscono che l’instabilità richiesta è **fisica** (la cresta della metastabilità del falso vuoto) e colgono quell’esatto istante per tentare la fuga.

### La Mano & Il Papa Nero (I Veri Antagonisti Finali)

Una fazione segreta ignota persino all’Occhio, che manipola indirettamente i manovali e gli informatori dell’Occhio per restare sempre un passo avanti:

* **Composizione:** **Elitisti** ed **Edonisti** alleati per ottenere controllo assoluto e piacere illimitato tramite un incantesimo proibito: **Il Vero Vuoto**. Nel Settore 5 sono incarnati da **2 mini-boss emblematici**: un **Arco-Elitista** (ossessionato dal dominio assoluto) e un **Patrono Edonista** (signore del Salone del Vizio), lasciati sul cammino del giocatore come carburante energetico.
* **Il Papa Nero (Il Mentore del Santuario):** fondatore della Mano, ex **Erudito** diventato segretamente **Apocalittico** dopo aver scoperto che la maledizione degli Eterni è *hard-coded*. Inganna gli stessi Elitisti ed Edonisti: sa che *Il Vero Vuoto* farà collassare la simulazione a energia zero.
* **Fisica del Falso Vuoto (Metastabilità):** *La Tela* è un falso vuoto metastabile (minimo locale). A differenza dell’Occhio, il Papa Nero ha capito che l’instabilità è **fisica**. Quando il giocatore prende il controllo di un umano scriptato, crea una fluttuazione non-deterministica; il Papa Nero la capta e guida il protagonista fino alla regione di **alta instabilità** per forare la barriera energetica.
* **Scrittura del Papa Nero (Mix Morfeo + Oracolo — Budget rigido di 5 scene):** affetto sincero, calma paterna, zero paternalismo, funziona anche sulla via Cyborg:
  1. *Il Primo Aggancio (metà Atto I):* apre il Santuario e risveglia/inquadra il potenziale del protagonista.
  2. *La Prima Ferita (fine Atto I):* ascolta dopo il primo trauma/Overcast (*«nessuno può fare le tue scelte al posto tuo»*).
  3. *Lo Sguardo sul Neonato (fine Atto II):* consola il protagonista dopo la clinica e osserva Klotho con malinconia inspiegabile (lo riconosce e sceglie di non toccarlo).
  4. *Il Congedo (vigilia Atto III):* consegna l’ultimo indizio e si ritira (*«da qui cammini da solo»*).
  5. *Lo Svelamento (Climax):* torna con la stessa voce dolce spiegando la fisica del falso vuoto — rivelando involontariamente all’Occhio la vera chiave per lanciare *Wormhole*.
* **L’Imboscata alla Clinica (fine Atto II):** il Papa Nero orchestra un assalto alla clinica in cui l’Occhio aveva previsto la rinascita di **Klotho**, facendo in modo che la **Persona Amata** si trovi lì (per l’Onirofago il reparto del figlio viene trasferito lì, e il ragazzo salva Klotho con un **gesto disperato dal macchinario che lo tiene in vita**; per il Druido la biologa viene ritrovata ferita e ricoverata lì) e muoia eroicamente per salvare il neonato (usando fanatici pronti a morire per reggere la messinscena). Manda nel panico l’Occhio e fa esplodere l’instabilità del protagonista, continuando poi a fingersi il suo mentore.

---

## 3. Architettura dei Sistemi (Core Mechanics)

### Gerarchia della Memoria & Morsa Mentale

* **Esperienze (Buffer):** ricordi recenti vissuti nell’Hub; alimentano gli incantesimi base.
* **Ricordi Nucleo:** 6 ricordi forgiati nel questionario iniziale (uno per Tag). Sacrificio **irreversibile**.
* **Exo-Memorie:** estratte da esseri senzienti; coprono fino al **99%, mai il 100%** del costo.
* **La Morsa Mentale (Barra unica a 3 forze):**

  ```text
  [ CORRUZIONE / DISSOCIAZIONE |   LUCIDITÀ ATTUALE   | VUOTO (Dimenticanza) ]
    ---> avanza da SX                spazio vivo         avanza da DX <---
  ```
  * **Dimenticanza (`cap_dimenticanza`):** tetto permanente da destra (`-10%` circa per Ricordo Nucleo). Al 100% → *Finale del Guscio Vuoto*.
  * **Corruzione (`livello_corruzione`) / Dissociazione Somatica:** avanza da sinistra (exo-memorie / attacchi psichici, oppure innesti Cyborg pesanti per la via SNP).
  * **Lucidità (`stress_sinaptico`):** spazio centrale vitale. Più Dimenticanza accumuli, meno spazio resta prima che la Corruzione chiuda la morsa.
  * **4 Soglie:** *Lucido* (61–100%), *Incrinato* (31–60%: disturbi audio/visivi, costi Buffer leggermente più alti, scelte paranoiche), *Fratturato* (1–30%: UI rotta, barre vita e **intenti nemici che mentono**, allucinazioni), *Collasso* (0%: Episodio di Rottura di 1 turno, penalità fino al rientro).
  * **Regole di Recupero:** Dimenticanza mai recuperabile; Stress Sinaptico recuperabile agli Incisori Mnemonici, riposando nell’Hub o con consumabili (**nessuna cura gratuita da PNG**); Corruzione spurgabile solo con neuro-soppressori illegali (penalità SNP temporanea), lavaggi sinaptici costosi o riti.

### Progressione Anatomica (Zero XP — 100% Diegetica)

* **Inizio convenzionale:** il giocatore inizia combattendo i primi nemici con **armi fisiche convenzionali**; la Cinesi latente (assegnata dal questionario) si risveglia durante l’Atto I.
* **SNC (Magia):** limite mortale di **1 Via Estrattiva (Banda Unica) + max 2 Cinesi** (solo Boss/Abomini infrangono il limite).
* **SNP (Corpo/Cyborg):** armi, mutazioni e innesti cybernetici (aggiungono *Dissociazione Somatica*). Via completabile al 100% senza lanciare magie.

### Le 4 Vie Estrattive Giocabili (Banda Unica & Corruzioni)

| Disciplina | Banda Neurale Sintonizzata | Bersaglio & Contesto | Costo Morale & Effetti della Corruzione |
| :--- | :--- | :--- | :--- |
| **Telepati** | **Onde Beta/Gamma** *(Coscienza vigile)* | Umani **svegli** (cieca a chi dorme/svenuto/morto). | Sottrae vita a vittime coscienti; contagio identitario, paranoia, voci sovrapposte nei dialoghi. |
| **Onirofaghi** | **Onde Theta/Delta** *(Sonno REM / Coma)* | Umani **addormentati / coma / svenuti** (cervelli svegli = rumore bianco doloroso). | Distrugge il sonno; falsi ricordi, allucinazioni, incubi che rubano il riposo, riscrittura del diario. |
| **Necromanti** | **Decadimento Sinaptico Post-Mortem** | **Morti freschi** con cervello intatto (cervelli vivi = muti). | Profanazione e incentivo all’omicidio; echi funebri, clienti morti visti nell’Hub, dolore fantasma nell’UI. |
| **Druidi** | **Architettura Limbica Pre-Verbale** | **Animali** e fauna mutata (filtri neocorticali potati: memorie umane illeggibili). | Sfruttamento animale; regressione ferale, perdita del linguaggio umano (dialoghi sostituiti da icone di minaccia/paura). |

### Le 6 Cinesi Giocabili & Tabella delle Risonanze

| Cinesi | Cosa «muove» | Tag | Effetto della Dimenticanza (UI & Gameplay) | Luoghi Hub (Buffer) |
| :--- | :--- | :--- | :--- | :--- |
| **Telecinesi** | Corpi solidi e spazio | **`[SPAZIO]`** | Mappe svuotate/distorte; corridoi e indicazioni dell’Hub scompaiono. | Archivio/Simulazioni, Terme. |
| **Ematocinesi** | Sangue e fluidi vitali | **`[AFFETTO]`** | PNG dimenticati diventano `???` con volto cancellato via shader; asimmetria nei dialoghi. | Salone del Vizio (spettacoli). |
| **Pirocinesi** | Calore / Agitazione | **`[PASSIONE]`** | Appiattimento emotivo; scompaiono scelte passionali; anedonia nei locali del Vizio. | Salone del Vizio (casinò/bordello). |
| **Criocinesi** | Freddo / Sottrazione moto | **`[QUIETE]`** | Riposare recupera meno Lucidità; scompaiono scelte empatiche/concilianti. | Terme & Caffè Silenzioso. |
| **Elettrocinesi** | Elettroni / Impulsi | **`[SAPERE]`** | Degradazione cognitiva: insegne, menu dei negozi, oggetti e note diventano glifi illeggibili. | Archivio & Sala Simulazioni. |
| **Genocinesi** | DNA / Struttura genetica | **`[IDENTITÀ]`** | Ritratto e nome del protagonista si cancellano; mutazioni da Abominio irreversibili. | Clinica di Carne e Ferro. |

---

## 4. Combattimento in Solitaria, Hub delle Esperienze & Salvataggi

### Combattimento in Solitaria (Turni + Mira Anatomica)

* **Vista frontale anatomica** (Testa/Guscio Cerebrale, Arti Superiori/Armi, Torso/Nucleo, Arti Inferiori/Mobilità) + **Distanza a 3 stati** (*Corpo a corpo / Media / Lontana*).
* **Economia d’Azione Ibrida:**
  * **Intenti Telegrafati per singolo arto:** ogni parte anatomica mostra cosa farà al turno successivo.
  * **2 AP fissi a turno:** azioni leggere (1 AP: Estrazione, arma leggera, Cinesi minore, oggetto/sedativo, parata), azioni pesanti (2 AP: Cinesi pesante, attacco caricato SNP).
  * **Overcast = 0 AP:** sempre attivabile sacrificando un Ricordo Nucleo (in Risonanza = potenza massima; Dissonante = instabile + picco di Corruzione/Stress).
  * **Rimborso di Rottura (+1 AP, max 1/turno):** mutilare/neutralizzare un arto che sta caricando un attacco o colpire una vulnerabilità di Risonanza restituisce 1 AP.
* **Regola del Cervello Intatto:** distruggere la testa o incenerire il cadavere impedisce l’estrazione. Sedativi/contundenti preparano per gli Onirofaghi; taser/ferite alle gambe bloccano per i Telepati.
* **Klotho in fascia protettiva (da fine Atto II):** non è un’unità di combattimento; reagisce con suoni/animazioni all’Overcast e alla Lucidità bassa.

### Hub delle Esperienze — *La Galleria* (6 Luoghi + Reattività)

* **Regole Anti-Farming:** *Saturazione Sinaptica* (max 2–3 esperienze tra una spedizione e l’altra), *Costo in Oboli / Rischio*, *Anedonia* (bruciare Ricordi Nucleo riduce il Buffer ottenibile dai locali corrispondenti).
* **I 6 Luoghi:**
  1. **Il Rifugio (Base):** riposo (riduce Stress Sinaptico), gestione inventario, Archivio dei Ricordi Nucleo. *(Nessuna cura gratuita da PNG).*
  2. **Il Salone del Vizio (Casinò, Bordello, Spettacoli):** genera `[PASSIONE]` e `[AFFETTO]`. Alto guadagno, alto costo/rischio.
  3. **L’Archivio & Sala Simulazioni (Libri, Cabinati, Mappe):** genera `[SAPERE]` e `[SPAZIO]`; indizi sui boss. Simulazioni *Organoid* illegali danno molto Buffer ma iniettano Corruzione.
  4. **Le Terme & Il Caffè Silenzioso (Musica, Panorama):** genera `[QUIETE]` e `[SPAZIO]`; abbassa lo Stress Sinaptico. Con Corruzione alta il silenzio amplifica allucinazioni; innesti Cyborg riducono il relax.
  5. **La Clinica di Carne e Ferro (SNP & Farmacia):** genera `[IDENTITÀ]` (tatuaggi/sfide corporee); cura mutilazioni, installa innesti Cyborg, vende lavaggi sinaptici, neuro-soppressori, armi e sedativi. *(Include il **Vicolo Clandestino** adiacente per estrazioni illegali nell’Hub).*
  6. **Il Santuario del Mentore (Papa Nero):** sblocco/potenziamento SNC e Cinesi, riti alternativi di spurgo Corruzione.
* **Reattività Visiva dell’Hub:** mappe svuotate (`[SPAZIO]`), insegne/menu illeggibili (`[SAPERE]`), clienti fantasma (Necromante), icone di minaccia al posto dei testi (Druido), distacco freddo dei PNG verso un Cyborg avanzato.

### Sistema di Salvataggio a Doppio Livello (*Incisori Mnemonici*)

* **Livello Diegetico:** sedie cliniche sbloccabili nei 5 settori (stile panchine di *Hollow Knight*) che salvano la partita, riducono lo Stress Sinaptico e aprono l’Archivio dei Ricordi.
* **Livello Persistente (`user://`):** file separato che registra morti, caricamenti e chiusure forzate (`Alt+F4`). Nell’Atto III si scopre che sono *Incisioni* nella simulazione che alimentano l’Instabilità del Falso Vuoto e vengono notate dall’Occhio.

---

## 5. Struttura della Campagna, 5 Origini & Finali

### Creazione Personaggio: Origine (Scelta) + Questionario Psicologico (Natura)

1. **Scelta dell’Origine (Mestiere & Estrazione):** il giocatore sceglie una delle 5 Origini (4 con Sintonizzazione chirurgica + *Il Guscio* senza Estrazione).
2. **Questionario Psicologico (stile *Fear & Hunger* / *Pokémon Mystery Dungeon*):** forgia i **6 Ricordi Nucleo iniziali** (uno per Tag) e determina in segreto l’**affinità psichica della Cinesi** che si risveglierà durante l’Atto I.

| Origine | Ruolo & Incidente Scatenante | Persona Amata (Legame Nucleo) | Copertura Atto I → Mano del Conclave | Indizio Chiave sugli Eterni |
| :--- | :--- | :--- | :--- | :--- |
| **1. Il Telepate** *(vivi)* | **Assaggiatore di Portatori**; una micro-estrazione lascia un’**eco bloccata** inspurgabile. | Ex collega/mentore quasi svuotato che ti salvò anni fa. | Controspionaggio corporativo → **Conservatori / Occhio** | Pensiero rubato in una **lingua morta**, troncato da un blocco mentale innaturale. |
| **2. L’Onirofago** *(sonno/coma)* | **Tecnico del sonno** in Micopatia; la Persona Amata cade in un **coma impossibile**. | **Figlia / Figlio** in semicoscienza (salva Klotho con un **gesto disperato dal macchinario vitale**). | Scienziati della Micopatia → **Eruditi** | *Atto I:* incubo del suicidio-reset. *Atto II:* feti/neonati che sognano memorie adulte e secolari. |
| **3. Il Necromante** *(morti)* | **Becchino dei sotterranei**; autopsia di un suicida di alto rango che «ricorda ancora». | **Madre / Padre anziano** che rifiuta innesti Cyborg. | Squadre di pulizia della Clinica → **Occhio** | **Autopsia paradossale:** cervello saturo di ricordi intatti nonostante magie devastanti. |
| **4. Il Druido** *(animali)* | **Allevatore mercato nero**; fuga di massa degli animali dal settore dove sparisce chi ami. | **Veterinaria / Biologa** (ritrovata ferita e ricoverata alla clinica a fine Atto II). | Corporazione agro-chimica / serre → **Apocalittici** | Cavie usate per testare un **piano di sterilità** inspiegabile. |
| **5. Il Guscio** *(SNP puro)* | **Guardia del corpo ferrata**; un **sabotaggio remoto** nel tuo innesto ti trasforma in bersaglio. | **Partner umano al 100%** che teme la tua disumanizzazione. | Mega-consorzio Clinica e Organoidi → **Elitisti** | **Anomalia temporale:** firme amministrative sui server immutate da 140 anni. |

### Ancoraggio Emotivo della Persona Amata (3 Vignette Obbligatorie — Atti I–II)

1. **Il Dettaglio Quotidiano (Inizio Atto I):** un piccolo gesto umano legato a un oggetto fisico nel Rifugio che si degrada o diventa `???` se bruci quel Ricordo Nucleo.
2. **La Crepa (Fine Atto I / Inizio Atto II):** la Persona Amata reagisce a ciò che stai diventando (paura verso gli innesti Cyborg, sgomento per la Corruzione, oppure l’asimmetria straziante in cui ti parla con amore mentre per te è già `???`).
3. **L’Ultima Promessa (Vigilia della Clinica, Atto II):** breve commiato carico di calore umano subito prima dell’assalto in cui si sacrifica per salvare Klotho.

### Curva di Escalation in 5 Settori (stile *Hollow Knight*)

1. **I Condotti & I Bassifondi** (*Minimo Locale* — nemici banali, combattimento iniziale con armi convenzionali, primo risveglio della Cinesi).
2. **Le Serre della Micopatia & Saloni dei Portatori** (*Prime Fluttuazioni* — incontro con il Papa Nero / Mentore).
3. **Le Catacombe della Clinica & Server Organoidi** (*Salita verso la Barriera* — scoperta del Conclave, imboscata alla clinica orchestrata dal Papa Nero, morte eroica della Persona Amata, salvataggio di **Klotho neonato**).
4. **La Cattedrale del Conclave & Cripte di Stasi** (*Alta Instabilità* — scoperta dell’Occhio e della simulazione; **Boss Fight tragica contro Atropos e Lakhesis** alla *Asgore*, con esito letale, cattura in Cronostasi o alleanza/risparmio).
5. **La Soglia del Vuoto** (*Collasso / Fuga* — 2 mini-boss della Mano: **Arco-Elitista** e **Patrono Edonista**; irrompe il **Papa Nero** e innesca *Il Vero Vuoto*; durante il suo discorso Atropos e Lakhesis capiscono la vera natura fisica dell’instabilità per lanciare *Wormhole*).

### Mappa dei 7 Finali Macro

* **Finali Interni:**
  1. **Il Guscio Vuoto** *(Dimenticanza 100%)* — vinci o sopravvivi, ma non ricordi più chi sei né chi stavi salvando.
  2. **La Sovrascrittura** *(Corruzione estrema)* — identità divorata dalle exo-memorie; diventi un abominio concettuale.
  3. **Cuore di Ferro** *(Via Cyborg/SNP)* — salvi intatti i ricordi, ma diventi una macchina irriconoscibile.
  4. **Lo Smascheramento del Conclave** *(Via degli Egualitari / Indipendente)* — poiché la maledizione è *hard-coded*, distruggi sia l’Occhio sia la Mano e lasci la simulazione viva ma senza padroni nell’ombra, rivelando gli Eterni al mondo.
* **Finali Meta-Horror:** 5. **La Cella di Cronostasi (Cattura):** scatta come mossa disperata di **Lakhesis** se stai per uccidere Atropos/Lakhesis o rifiuti il loro appello dopo averli sconfitti. Scrive `cella_cronostasi.eye` in `user://` bloccando il gioco anche dopo riavvio/reinstallazione; doppia uscita: **hackerare/cancellare il file** o scendere a patti per la **Liberazione Coatta**. 6. **Oltre la Tela (Lancio di *Wormhole* — 2 Varianti):** sfruttando il picco fisico di instabilità innescato dal Papa Nero, l’Occhio lancia *Wormhole*. Il gioco genera sul PC una cartella con i **3 sprite (`.png`) di Atropos, Lakhesis e Klotho** e una lettera `.txt`. Nella variante **Coatta** prevalgono timore reverenziale e cautela; nella variante **Alleanza Volontaria** prevalgono gratitudine calda, affetto sincero e il dono di ricordare al posto del giocatore tutti i nomi e i volti cancellati. Al riavvio i 3 seggi nel Conclave sono vuoti (e se sposti o cancelli i `.png`, il gioco se ne accorge e altera la schermata del titolo). 7. **Il Vero Vuoto (Vittoria del Papa Nero — Steam-safe):** collasso visivo a energia zero, cancellazione dei salvataggi in `user://`, scrittura di `true_vacuum.state` (`ENERGY=0`) e chiusura improvvisa. Al riavvio appare solo il vuoto nero assoluto a energia minima (ripristinabile forzando una nuova fluttuazione).

---

## 6. Direzione Artistica & Stack Tecnico (Godot 4)

* **Atmosfera:** **Bio-punk gotico** in decadenza (cattedrali, teatri, ottone, cavi, chirurgia brutale, neon malati).
* **Prospettiva & Risoluzione:** **Top-Down 2D** con nemici visibili in mappa + **Vista frontale anatomica** in combattimento. Risoluzione nativa **`640×360`** (pixel art cupa + luci 2D dinamiche + shader GLSL).
* **Engine:** **Godot 4 (GDScript)** — architettura *data-driven* (`.tres`/JSON), export nativo Steam/Steam Deck.
* **Dialoghi & Localizzazione:** plugin **Dialogue Manager** (Godot 4) + file `.csv`/`.po` (English-first) con filtro BBCode custom per degradazione dinamica (`???`, glifi illeggibili, disturbi di Corruzione).
* **Sicurezza Meta-Horror:** tutti i file persistenti e la cartella della Liberazione operano esclusivamente in `user://` o nella directory locale autorizzata del gioco (zero modifiche al sistema operativo o registro).

---

## 7. Registro Completo delle Decisioni (Design ADR — v1.1)

* **ADR-001:** Irreversibilità della dimenticanza (nessun recupero casuale).
* **ADR-002:** Survival Horror RPG compatto alla *Look Outside* invece di Roguelike.
* **ADR-003:** Regola del 99% sulle exo-memorie (quota di ricordi personali sempre obbligatoria).
* **ADR-004:** Esclusione di Tecnopati e Psicometri dalle classi giocabili.
* **ADR-005:** Organoid Intelligence e Micopatia come orrori di nicchia NPC/Boss.
* **ADR-006:** Limite mortale SNC (1 Estrazione + max 2 Cinesi).
* **ADR-007:** Genocinesi al posto di Biocinesi.
* **ADR-008:** Cronocinesi riservata esclusivamente ai vertici degli Eterni (L’Occhio).
* **ADR-009:** Risonanze a 6 Tag + Overcast (in Risonanza o Dissonante).
* **ADR-010:** Combattimento a turni frontale con mira anatomica e distanza a 3 stati.
* **ADR-011:** Via fisica (SNP/Cyborg) percorribile + Regola del Cervello Intatto.
* **ADR-012:** *(Sostituita da ADR-023).*
* **ADR-013:** Morsa Mentale (barra unica a 3 forze: Corruzione/Dissociazione, Lucidità, Dimenticanza).
* **ADR-014:** Hub delle Esperienze compatto (*La Galleria*) con regole anti-farming (Saturazione, Oboli, Anedonia).
* **ADR-015:** Prospettiva Top-Down 2D + Combattimento Frontale.
* **ADR-016:** Pixel Art cupa con luci 2D e shader su Godot 4.
* **ADR-017:** Estetica Bio-punk gotico & Mercato Nero dei Portatori.
* **ADR-018:** 5 Origini a imbuto (4 Estrazioni + Il Guscio SNP) con forgiatura dei 6 Ricordi Nucleo.
* **ADR-019:** Segretezza degli Eterni, Conclave a 6 correnti e vulnerabilità alla Corruzione.
* **ADR-020:** L’Occhio, i 4 usi della Cronocinesi e la svolta Meta-Horror sui file di gioco (tono gnostico).
* **ADR-021:** Triade dell’Occhio ispirata alle Tre Parche (Atropos, Lakhesis, Klotho — donna, uomo, non-binary).
* **ADR-022:** Target Internazionale (English-first / Multilingua, traslitterazione greca).
* **ADR-023:** Combattimento 100% in Solitaria (rimozione Duo).
* **ADR-024:** Società 50/50 stile *BioShock* & Wasteland mortale attorno alla metropoli.
* **ADR-025:** Klotho Neonato, Imboscata alla Clinica e Boss Fight Tragica alla *Asgore* contro Atropos e Lakhesis.
* **ADR-026:** La Mano (Elitisti + Edonisti, 2 mini-boss), il Papa Nero (Mentore, budget 5 scene) e Fisica del Falso Vuoto (`true_vacuum.state` Steam-safe).
* **ADR-027 (v2 — W08-B Revision):** Economia d’Azione Solitaria — `2 AP` fissi per turno, **Rimozione degli Intenti Telegrafati espliciti** (nessuna etichetta `Intent: SLASH` in UI per preservare il terrore survival horror), **Rimozione degli HP numerici sugli arti nemici** (sostituiti da stati descrittivi osservabili `Intact`, `Bruised / Bleeding`, `Mangled / Hanging`, `Severed`, con descrizioni e nomi arti allucinati sotto il 30% di Lucidità `FRACTURED`), **Rimborso di Rottura (`+1 AP`, max 1/turno)** attivato alla mutilazione/recisione di un arto OPPURE colpendo una vulnerabilità di Risonanza, **Grimorio Multi-Incantesimo** (3–4 incantesimi distinti per Cinesi con costi AP/Buffer/Corruzione ed effetti dedicati) e **Overcast `0 AP`**.
* **ADR-028:** Incisori Mnemonici (Salvataggio Diegetico sbloccabile + Persistente `user://`).
* **ADR-029:** Stack Tecnico Definitivo (`640×360`, Zero XP, Nemici Visibili, Dialogue Manager + `.csv`/`.po`).
* **ADR-030:** Maledizione degli Eterni *hard-coded* nella simulazione, grilletto della Cella di Cronostasi legato a Lakhesis e rimozione dell’ancora gratuita al Rifugio.
* **ADR-031:** Sigillo narrativo — limiti biologici di Klotho neonato, incantesimo *Wormhole* ed equivoco dell’Occhio tra instabilità sociale e fisica, sacrificio del figlio dell’Onirofago dal macchinario vitale e 3 vignette emotive per la Persona Amata.
* **ADR-032:** Natura casuale degli Eterni (*memory leak* della Tela), Questionario Psicologico iniziale per l’assegnazione non-scelta delle Cinesi (con inizio a armi convenzionali) e **Sintonizzazione Chirurgico-Organica a Banda Unica** per le 4 Vie Estrattive (bloccata per *Il Guscio*, che può comunque risvegliare le Cinesi).

* **ADR-033 (Organismo Modulare a 5 Strati & Lobi Cerebrali):** Il corpo del protagonista è modellato in 5 strati anatomici ispezionabili e modificabili/potenziabili durante la run (`SKIN`, `MUSCLES`, `ORGANS`, `BONES`, `NERVOUS_SYSTEM` suddiviso in `SNP` periferico e `SNC` centrale). Il cervello (`SNC`) modella 5 lobi funzionali (`FRONTAL_IDENTITY`, `LANGUAGE_BROCA_WERNICKE`, `TEMPORAL_HIPPOCAMPUS`, `PARIETAL_OCCIPITAL_SENSES`, `LIMBIC_INSTINCT`) soggetti a potenziamento e corruzione asimmetrica per Via Estrattiva (es. Druido: atrofia progressiva del Lobo del Linguaggio Broca/Wernicke <-> potenziamento dei Lobi Sensoriali e Limbici).
* **ADR-034 (Assimilazione Exo-Memorie / Falso Sé):** Integra la Regola del 99% (`ADR-003`) senza rimuoverla: quando il volume di Exo-Memorie supera in modo critico le memorie personali integre, l'Ippocampo assimila progressivamente Exo-Memorie scambiandole per ricordi propri (`assimilated_exo_memories`). Le Exo-Memorie assimilate possono pagare la quota personale degli incantesimi al posto dei ricordi reali, ma ogni utilizzo erode permanentemente il `sense_of_self` (Lobo Frontale/Identità) e genera un picco di `livello_corruzione`, mutando visivamente tutti i 5 strati corporei nell'Ispettore Anatomico.
