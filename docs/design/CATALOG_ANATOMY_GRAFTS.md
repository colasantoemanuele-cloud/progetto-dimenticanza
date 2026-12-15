# CATALOG_ANATOMY_GRAFTS — Blocco 3: Anatomia, Organi & Innesti

* **Stato:** Content Lock Approvato (Fase 2.5)
* **Sistemi Godot Target:** `BodyAnatomySystem`, `BodyModificationData` (`src/data/body_modification_data.gd`), Tavoli Chirurgici (Fase 3)
* **Legenda Costi:** `+Cor` = Corruzione · `+Diss` = Dissociazione Somatica · `+Instab` = Instabilità Falso Vuoto (`eye_telemetry.dat`) · `-Self` = erosione `Sense of Self`

---

## 0. Architettura a 6 Tipologie, Curva "a U" & Regola Regionale

### 0.1 Le 6 Tipologie di Innesto & Sinergie di Classe

| Tipologia | Classe Sinergica | Svantaggio Saturazione Parziale | Apoteosi (Purezza 100%) |
| :--- | :--- | :--- | :--- |
| **`[BIO]`** | **Druido** | **Febbre Chimera:** cure non organiche ridotte, calo controllo armi tech, degrado dizione/reazione PNG. | **Apex Simbiotico:** rigenerazione continua, immune a veleni/malattie naturali, altissima recisione `MELEE`, comunicazione ferale. |
| **`[NECRO]`** | **Necromante** | **Rigor & Stasi:** cure convenzionali dimezzate, `-Evasion` da rigidità, miasma che allerta, ritardo avvisi ferite. | **Revenant Perfetto:** immune a emorragia/dolore/stordimento/fatica, 1 sopravvivenza letale/scontro, cadaveri come fonte diretta di cura. |
| **`[CYBER]`** | **Inestrattore** | **Rigetto Somatico:** alta Dissociazione, spasmi arto fantasma, debole a elettricità/ruggine, +Buffer Cinesi organiche. | **Automa Sovrano:** azzera Rigetto Somatico, alta `DR`, immune a Corruzione bio/emotiva, precisione chirurgica immutabile. |
| **`[SINAPTICO]`** | **Telepate** | **Ipersensibilità da Feedback:** +Stress a ogni danno subito, debole a Fonocinesi/luci forti/dialoghi lunghi, emicranie. | **Corteccia Esposta:** vede debolezze/trappole/intenzioni, forte riduzione Buffer Cinesi, mira/schivata predittiva. |
| **`[ONIRICO]`** | **Onirofago** | **Sfasamento Vigile:** +danno contundente subito, erosione `Sense of Self`, micro-allucinazioni e UI bugiarda. | **Sognatore Lucido:** altissima elusione, Assimilazione Exo-Memorie controllabile senza collasso, +danno su bersagli confusi/dormienti. |
| **`[COSMICO]`** | **Nessuna** *(Rarissimo)* | **Decoerenza Ontologica:** alza `Instab`, PNG dimenticano il volto o fuggono, oscillazioni imprevedibili sui tiri. | **Osservatore Esterno:** ignora parzialmente distanza/armature, piega `HIT/MISS`, sblocca ramo segreto Verità del Falso Vuoto. |

### 0.2 Curva "a U" (Saturazione vs Diversificazione vs Apoteosi)

1. **Zona Sicura (`1–3` punti netti):** benefici puliti; se la tipologia coincide con la Via Estrattiva, `+10%` Bonus di Risonanza.
2. **Saturazione Parziale:** `Eccesso = Punti_Dominanti - Punti_Altre_Tipologie`.
   * **Grado I (`4–6`):** svantaggio tematico lieve.
   * **Grado II (`7+`):** svantaggio severo su gameplay, UI e dialoghi.
3. **Compensazione (Build Chimera):** ogni innesto di tipologia diversa compensa `1` punto di eccesso (es. `[CYBER]` stabilizza `[BIO]`/`[ONIRICO]`; `[NECRO]` attutisce `[SINAPTICO]`; innesti materiali frenano `[COSMICO]`).
4. **Apoteosi (Purezza 100%):** almeno **10 innesti** (coprendo >= 4 Strati + 3 Organi + 2 Volto/Estremità) tutti della **stessa unica tipologia** e `0` di altre tipologie (soglia dedicata di **8 innesti puri** per `[COSMICO]`). Supera la saturazione attivando l'Apoteosi.

### 0.3 Regola di Innesto Modulare a 6 Segmenti (`SKIN`, `MUSCLES`, `BONES`, `SNP`)

* **Regioni:** `HEAD`, `TORSO`, `LEFT_ARM`, `RIGHT_ARM`, `LEFT_LEG`, `RIGHT_LEG`.
* **Innesto Regionale (1 segmento):** \~25% del costo/Corruzione/Dissociazione; effetto localizzato al segmento; pesa **`0.25` punti** sulla Curva "a U".
* **Innesto Completo (6/6):** attiva piena potenza ed effetti esplorativi globali; pesa **`1.5` punti**. Qualsiasi segmento di tipologia diversa rompe la purezza 100% per l'Apoteosi.

---

## 1. Strato 1 (`SKIN`) — Epidermide & Zoom Volto

### 1.1 Epidermide Generale (`epidermis` — 6 segmenti o globale)

* **`[BIO]`:** *Placche Chitino-Cheratiniche* (`+14 Max HP, +1 DR`, `+6 Cor`) | *Derma Anfibio Mucoso* (`+8%` schivata prese, -50% acido/fuoco, `+7 Cor`) | *Corteccia Fibrosa Simbiotica* (`+2 HP`/turno in aree umide/spore, `+8 Cor`).
* **`[NECRO]`:** *Pelle Conciata d'Obitorio* (`+16 Max HP`, no malus ferite lievi, `+8 Cor`) | *Sudario Imbalsamato* (immune infezioni/spore superficiali, `+9 Cor`) | *Patchwork Suturato* (`+40%` resa Bende/Suture, malus PNG, `+9 Cor`).
* **`[CYBER]`:** *Cuoio d'Ottone Rivettato* (`+12 Max HP, +2 DR`, no emorragie minori, `+10 Diss`) | *Maglia Chirurgica Sottocutanea* (`-35%` danno lacerazione/amputazione, `+11 Diss`) | *Piastre Termoisolanti a Valvola* (alta res. fuoco/vapore/elettricità, `+10 Diss`).
* **`[SINAPTICO]`:** *Derma Elettro-Sensibile* (`+9%` schivata `MELEE`, `+3` Stress per colpo subito, `+5 Diss, +4 Cor`) | *Rete Subcutanea di Filamenti* (`-15%` Buffer Cinesi, debole elettricità, `+6 Diss, +3 Cor`) | *Cute a Terminazioni Esposte* (`+8%` mira tattile, dolore amplificato, `+5 Diss, +5 Cor`).
* **`[ONIRICO]`:** *Cute di Mercurio Sottile* (-50% taglio, +danno contundente, `+8 Cor`) | *Membrana Ipnagogica* (`+10%` schivata al buio, `-3% Self`, `+8 Cor`) | *Pellicola d'Etere* (rilascia foschia Theta-Delta se colpito in `MELEE`, `+9 Cor`).
* **`[COSMICO]`:** *Superficie di Möbius* (30% danno fisico deviato in Buffer/Stress, cure fisiche ridotte, `+12 Cor, +Instab`) | *Membrana di Schrödinger* (danno di 1 colpo sospeso al turno dopo; annullato se chiudi scontro/curi prima, `+14 Cor, +Instab`).

### 1.2 Occhi (`left_eye`, `right_eye` — 2 slot indipendenti)

* **`[BIO]`:** *Occhio d'Aquila* (`+10%` mira `MID/FAR`, `+4 Cor`) | *Occhio Felino Notturno* (buio nitido, `+6%` schivata ombra, `+4 Cor`) | *Occhio Composto d'Insetto* (`+10%` schivata `MELEE`, `+6 Cor`) | *Occhio Termico di Vipera* (calore oltre muri/fumo, `+5 Cor`).
* **`[NECRO]`:** *Bulbo Vetrificato d'Obitorio* (cadaveri freschi oltre porte, smaschera finti morti, `+6 Cor`) | *Occhio Imbalsamato Stabile* (immune illusioni/lampi, `+7 Cor`) | *Sguardo del Defunto* (eco visiva luoghi di morte, `+8 Cor`).
* **`[CYBER]`:** *Ottica a Diaframma d'Ottone* (`+8%` mira `HEAD`/arti piccoli, `+7 Diss`) | *Lente Telemetrica Chirurgica* (azzera penalità distanza, `+8 Diss`) | *Sensore Spettrale al Vetro* (rivela Risonanze e innesti cyber, `+7 Diss`) | *Monocolo Innestato a Scatto* (immune cecità, evidenzia meccanismi, `+6 Diss`).
* **`[SINAPTICO]`:** *Cornea a Filamenti d'Argento* (legge bugie/micro-espressioni, `+4 Diss, +3 Cor`) | *Nervo Ottico Esposto* (`+10%` mira arti mobili, `+3` Stress in luce forte, `+5 Diss, +4 Cor`) | *Retina Predittiva* (intuisce arto attaccante nemico, `+6 Diss, +4 Cor`).
* **`[ONIRICO]`:** *Iride di Mercurio Liquido* (mostra vulnerabilità Theta-Delta, `+6 Cor`) | *Pupilla Ipnagogica* (rivela passaggi/simboli latenti, `+7 Cor, -2% Self`) | *Cristallino Sdoppiato* (distingue allucinazioni da pericoli reali, `+7 Cor`).
* **`[COSMICO]`:** *Occhio di Heisenberg* (senza mira `+12%` schivata; mirando `HEAD` dimezza evasione ma azzera tua schivata, `+11 Cor, +Instab`) | *Pupilla dell'Osservatore* (rivela entità Falso Vuoto; polarizza colpi incerti in critico o `MISS`, `+12 Cor, +Instab`) | *Specchio della Caverna* (ignora buio/mimetismi vedendo ombre ontologiche; volti umani incomprensibili, `+13 Cor, -5% Self`).

### 1.3 Orecchie (`left_ear`, `right_ear` — 2 slot indipendenti)

* **`[BIO]`:** *Padiglione di Pipistrello* (eco-localizzazione, `+6%` schivata buio, `+4 Cor`) | *Orecchio Canino Direzionale* (sente pattuglie a 2 stanze, no imboscate, `+4 Cor`) | *Timpano Anfibio Sismico* (vibrazioni trappole/passi, `+5 Cor`).
* **`[NECRO]`:** *Condotto Silente Imbalsamato* (-Stress ambientale, `+6 Cor`) | *Timpano Mummificato* (immune ipnosi/comandi vocali, `+7 Cor`) | *Orecchio Eco-Tomba* (sussurri residui da cadaveri freschi, `+8 Cor`).
* **`[CYBER]`:** *Ricevitore Acustico a Filo* (sente battito/bugie nei dialoghi, `+6 Diss`) | *Smorzatore a Valvola d'Ottone* (immune stordimento sonoro/Fonocinesi, `+6 Diss`) | *Amplificatore Clinico* (facilita scasso casseforti, `+7 Diss`).
* **`[SINAPTICO]`:** *Chiocciola Bioelettrica* (`+12%` schivata Cinesi, `+5 Diss, +4 Cor`) | *Timpano Empatico* (pensieri intrusivi PNG vicini, `+4 Diss, +5 Cor`) | *Sensore di Fase Neurale* (riconosce Banda Estrattiva oltre porte, `+5 Diss, +4 Cor`).
* **`[ONIRICO]`:** *Padiglione del Sussurro* (silenzio rigenera Buffer, +allucinazioni uditive, `+7 Cor`) | *Membrana di Risonanza Theta* (smaschera voci false/trappole oniriche, `+7 Cor, -2% Self`).
* **`[COSMICO]`:** *Timpano della Radiazione di Fondo* (rileva anomalie e `WorldInteractable` segreti a 1 stanza di distanza, `+11 Cor, +Instab`) | *Orecchio di Laplace* (riascolta ultimo evento acustico della stanza, disinnesca trappole, `+12 Cor, -4% Self`).

### 1.4 Naso (`nose`)

* **`[BIO]`:** *Mucosa Segugio* (fiuta sangue/trappole chimiche oltre porte, `+5 Cor`) | *Organo di Jacobson* (feromoni paura/tradimento PNG, `+5 Cor`) | *Narici da Squalo Ematico* (`+10%` mira/danno su sanguinanti, `+6 Cor`).
* **`[NECRO]`:** *Cavità Nasale Cauterizzata* (no nausea/miasma putrido, `+6 Cor`) | *Narici Necrofaghe* (individua arto nemico compromesso, `+7 Cor`).
* **`[CYBER]`:** *Filtro Respiratorio a Cartuccia* (-50% danno gas/spore, `+6 Diss`) | *Sonda Olfattiva Alchemica* (identifica fiale/veleni, `+6 Diss`) | *Valvola Nasale Ermetica* (chiusura stagna temporanea, `+7 Diss`).
* **`[SINAPTICO]`:** *Bulbo Olfattivo Amplificato* (`+8%` mira su nemici feriti, `+4 Diss, +4 Cor`) | *Recettore Feromonale Neurale* (avverte cambio disposizione nascosto PNG, `+4 Diss, +4 Cor`).
* **`[ONIRICO]`:** *Narici d'Etere* (fumi narcotici ripristinano Buffer/Stress, `+7 Cor`) | *Fessura Sinestetica* (scie cromatiche verso oggetti chiave/feriti, `+8 Cor, -2% Self`).
* **`[COSMICO]`:** *Recettore Entropico* (individua arto più fragile `+0.15 Sever` e muri/serrature vicini al cedimento, `+11 Cor, +Instab`).

### 1.5 Lingua (`tongue`)

* **`[BIO]`:** *Lingua Biforcuta* (`+8%` mira `MELEE`, `+4 Cor`) | *Lingua Prensile da Camaleonte* (azione `MID` *Schiaffo Prensile*, `+6 Cor`) | *Papille Raschianti Feline* (`+20%` resa consumabili organici, `+5 Cor`).
* **`[NECRO]`:** *Lingua Mummificata Muta* (immune veleni orali, limita dialoghi, `+7 Cor`) | *Tessuto Linguale Imbalsamato* (`+10%` bluff/intimidazione clinica, `+6 Cor`).
* **`[CYBER]`:** *Sonda Alchemica Metallizzata* (identifica sieri/veleni al contatto, `+5 Diss`) | *Filamento Tastatore d'Ottone* (ispeziona serrature/circuiti, `+6 Diss`) | *Modulatore Vocale a Lamella* (compensa parzialmente atrofia Broca, `+7 Diss`).
* **`[SINAPTICO]`:** *Papille Sinaptiche* (assaggiando sangue rivela passaggio/disinnesca trappole bio, `+4 Diss, +4 Cor`) | *Filamento Glossale Conduttore* (`-15%` Buffer Cinesi vocali/mentali, `+5 Diss, +4 Cor`).
* **`[ONIRICO]`:** *Lingua Bicefala Sussurrante* (abbatte resistenza Theta-Delta, degrada dizione, `+9 Cor, -3% Self`) | *Papille del Sogno* (consumabili chimici rivelano 1 segreto nella stanza, `+8 Cor`).
* **`[COSMICO]`:** *Lingua di Babele* (bypassa atrofia linguaggio con sintassi aliena comprensibile a tutti, atterrisce PNG sani, `+12 Cor, +Instab`).

### 1.6 Canini (`tooth_left_canine`, `tooth_right_canine` — potenziano `MELEE` *Morso*)

* **`[BIO]`:** *Zanna di Serpente* (veleno 3 turni, `+5 Cor`) | *Zanna di Cinghiale* (lacerazione/emorragia, `+5 Cor`) | *Canino di Lupo* (blocca ritirata a `MID/FAR`, `+5 Cor`) | *Zanna di Pipistrello Vampiro* (drena HP, `+6 Cor`).
* **`[NECRO]`:** *Zanna d'Osso Fossile* (2x danno su ossa/corazze calcificate, `+6 Cor`) | *Canino Settico d'Obitorio* (sepsi blocca rigenerazione, `+7 Cor`) | *Canino da Cadavere Congelato* (ipotermia locale, `+7 Cor`).
* **`[CYBER]`:** *Canino d'Acciaio Chirurgico* (alta perforazione corazze, `+5 Diss`) | *Zanna-Siringa a Serbatoio* (carica 1 fiala da iniettare col *Morso*, `+7 Diss`) | *Canino Conduttore* (cortocircuito su innesti cyber, `+7 Diss`).
* **`[SINAPTICO]`:** *Zanna Neuro-Paralizzante* (paralizza arto 1 turno, `+5 Diss, +4 Cor`) | *Spina Assonale* (drena Buffer dai nervi periferici, `+5 Diss, +5 Cor`).
* **`[ONIRICO]`:** *Zanna Narcotica all'Etere* (sonnolenza + apre Theta-Delta, `+7 Cor`) | *Canino di Mercurio* (aggira `Guardia`, cala mira nemica, `+8 Cor`).
* **`[COSMICO]`:** *Zanna del Rasoio di Occam* (dissolve buff/scudi/rigenerazioni + danno puro, `+10 Cor, +Instab`) | *Spina di Singolarità* (ignora 100% difesa + alta amputazione; rischia annichilire cadavere, `+13 Cor, +Instab`).

### 1.7 Arcate Dentarie (`teeth_upper_arch`, `teeth_lower_arch`)

* **`[BIO]`:** *Doppia Fila di Squalo* (alta amputazione se entrambe mutate, `+7 Cor`) | *Molari da Iena* (frattura + `STAGGERED`, `+7 Cor`) | *Incisivi da Roditore Continuo* (taglia corde/legno/cavi in mappa, `+6 Cor`).
* **`[NECRO]`:** *Smalti Necrotici* (`-20%` danno attacchi nemici, `+8 Cor`) | *Dentatura d'Osso Cementato* (tritura scarti/ossa per risorse, `+7 Cor`).
* **`[CYBER]`:** *Morsa a Cremagliera d'Ottone* (blocca arto 1 turno, `+8 Diss`) | *Lame Dentarie Seghettate* (`+25%` danno *Morso* + emorragia, `+7 Diss`) | *Arcata in Lega Antifrattura* (protegge mascella/`HEAD` da stordimento, `+7 Diss`).
* **`[SINAPTICO]`:** *Denti di Quarzo Piezoelettrico* (scarica Stress serrando la mascella, `+5 Diss, +4 Cor`) | *Arcata Conduttrice* (shock nervi cranici, facilita Beta-Gamma, `+6 Diss, +4 Cor`).
* **`[ONIRICO]`:** *Filari di Vetro Onirico* (trauma psichico con eco di danno al turno dopo, `+8 Cor`) | *Gengive Mutevoli* (effetto casuale tra sonno/veleno/panico per scontro, `+9 Cor, -2% Self`).
* **`[COSMICO]`:** *Fauce dell'Ouroboros* (`0 AP` mordi te stesso per spezzare paralisi/panico e generare `+1 AP` o Buffer, `+12 Cor, -3% Self`).

---

## 2. Estremità (`SKIN` Zoom), Muscoli (`MUSCLES`) & Ossa (`BONES`)

### 2.1 Mani (`left_hand`, `right_hand` — 2 slot indipendenti)

* **`[BIO]`:** *Artigli Retrattili Ferali* (`MELEE` disarmato letale + emorragia, `+5 Cor`) | *Ventose da Cefalopode* (no disarmo, blocca fuga, `+6 Cor`) | *Chela Chitino-Articolata* (altissima recisione, no armi 2H, `+8 Cor`) | *Ghiandole Palmari Acide* (corrode armature/lucchetti, `+7 Cor`).
* **`[NECRO]`:** *Mano d'Obitorio Rigida* (`+8%` mira armi pesanti, immune tremore Stress, `+6 Cor`) | *Falangi d'Osso Affilato* (bisturi da campo gratuito, `+7 Cor`) | *Palmo Imbalsamato Gelido* (`-15%` danno arto nemico 1 turno, `+7 Cor`).
* **`[CYBER]`:** *Mano Chirurgica a Giunti* (`+9%` mira lame/bisturi + scasso, `+8 Diss`) | *Polso a Cremagliera d'Ottone* (`+0.18 Sever` su armi `MELEE`, `+9 Diss`) | *Dita-Grimaldello Retrattili* (scasso gratuito, `+7 Diss`) | *Guanto-Morsa Pneumatico* (`Guardia` riduce danno arma nemica del 50%, `+8 Diss`).
* **`[SINAPTICO]`:** *Polpastrelli a Terminazioni Esposte* (rivela esito `WorldInteractable`, `+3` Stress in `MELEE`, `+5 Diss, +4 Cor`) | *Palmo Conduttore Bioelettrico* (`-20%` Buffer Cinesi `MELEE` + stordimento, `+6 Diss, +4 Cor`) | *Nodi Tattili Predittivi* (`+10%` schivata `MELEE`, `+5 Diss, +5 Cor`).
* **`[ONIRICO]`:** *Dita di Mercurio Fluido* (portata disarmato/prese fino a `MID`, `+8 Cor`) | *Mano Sfasata* (aggira `Guardia`, non para colpi pesanti, `+9 Cor, -2% Self`) | *Palmo Trasudante d'Etere* (torpore Theta-Delta a contatto, `+8 Cor`).
* **`[COSMICO]`:** *Palmo di Casimir* (stritola corazze o strappa armi metalliche a `MELEE/MID` senza contatto, `+12 Cor, +Instab`) | *Mano Enantiomerica* (ignora difesa arti bio, fatica con strumenti umani, `+12 Cor, -3% Self`) | *Dita di Gödel* (forza qualsiasi sigillo meccanico/psichico 1 volta/settore, genera anomalia, `+13 Cor, +Instab`).

### 2.2 Piedi (`left_foot`, `right_foot` — 2 slot indipendenti)

* **`[BIO]`:** *Tendini Digitigradi* (cambio distanza sicuro, `+7%` schivata, `+5 Cor`) | *Artigli da Rapace* (no `PRONE` su scivoloso + calcio lacerante, `+6 Cor`) | *Cuscinetti Felini Silenziosi* (azzera rumore passi, `+5 Cor`).
* **`[NECRO]`:** *Pianta Calcificata Insensibile* (ignora vetro/acido lieve/trappole a chiodi, `+6 Cor`) | *Caviglie Bloccate in Rigor* (stabilità spinte/`STAGGERED`, `-` ritirata, `+7 Cor`) | *Tallone d'Osso Pesante* (critico automatico su nemici `PRONE`, `+7 Cor`).
* **`[CYBER]`:** *Stabilizzatori a Pistone d'Ottone* (immune `STAGGERED`/`PRONE` da urti, `+8 Diss`) | *Suole Magnetiche a Scatto* (`+10%` mira da fermo su grate, `+7 Diss`) | *Molla Tibiale a Scatto* (1 cambio distanza `0 AP`/scontro, `+9 Diss`).
* **`[SINAPTICO]`:** *Pianta Sismica Neurale* (percepisce passi/trappole a pressione nella stanza, `+5 Diss, +4 Cor`) | *Riflesso Plantare Sinaptico* (`+9%` schivata su colpi alle gambe, `+5 Diss, +4 Cor`).
* **`[ONIRICO]`:** *Passo Sospeso* (ignora pozze/pedane/terreni rotti, `+8 Cor`) | *Tallone Liminale* (cambio distanza lascia eco `-15%` mira nemica, `+9 Cor, -2% Self`).
* **`[COSMICO]`:** *Passo di Zenone* (a `MID/FAR`, il primo tentativo nemico di chiudere a `MELEE` fallisce esponendolo, `+12 Cor, +Instab`) | *Geodetica di Minkowski* (cambio `FAR <-> MELEE` in un singolo passo ignorando terreno, `+13 Cor, -4% Self`).

### 2.3 Strato 2 — Muscoli (`MUSCLES` — 6 segmenti o globale)

* **`[BIO]`:** *Fibre Predatrici Ipertrofiche* (`+15%` danno `MELEE`, `+0.15 Sever`, `+8 Cor`) | *Fasce Elastiche Feline* (`+12%` schivata, +mira Turno 1, `+8 Cor`) | *Massa Muscolare Aberrante* (`+28 Max HP, +20%` danno `MELEE`, `-6%` schivata, `+11 Cor`) | *Tessuto Rigenerativo Anfibio* (`+4 HP`/fine turno se non sanguini, `+9 Cor`).
* **`[NECRO]`:** *Fibre Cadaveriche Essiccate* (immune fatica/crampi, `+9 Cor`) | *Tendini Imbalsamati ad Alta Tensione* (ignora 20% difesa, cure convenzionali ridotte, `+10 Cor`) | *Muscolatura Cucita a Strati* (`+22 Max HP`, -rischio amputazioni, `+10 Cor`).
* **`[CYBER]`:** *Attuatori Tendinei Pneumatici* (`+10%` mira fisica, `+0.22 Sever`, `+12 Diss`) | *Fasce Idrauliche d'Ottone* (sfonda porte meccaniche, `+20%` danno contundente, `+13 Diss`) | *Giroscopio Muscolare Stabilizzato* (azzera perdita mira dopo colpi pesanti, `+11 Diss`) | *Cavi Mio-Sintetici Leggeri* (`+8%` schivata e mira, `+11 Diss`).
* **`[SINAPTICO]`:** *Fibre a Conduzione Rapida* (`+10%` mira Cinesi, `+7 Diss, +6 Cor`) | *Rete Mio-Neurale Risonante* (colpi fisici rigenerano Buffer, `+6 Diss, +7 Cor`) | *Fascia Spastica Controllata* (`+1 AP` 1 volta/scontro pagando `+8` Stress, `+7 Diss, +8 Cor`).
* **`[ONIRICO]`:** *Tessuto Fluido Mercuriale* (-25% danno taglio, +danno contundente, `+10 Cor`) | *Muscolatura Sonnambula* (mira piena anche sotto panico/bassa Lucidità, `+11 Cor, -4% Self`) | *Fibre Sfasate* (`+14%` schivata cambiando distanza, `+11 Cor, -3% Self`).
* **`[COSMICO]`:** *Fibre di Carnot* (ogni attacco subito carica `+25%` danno al prossimo colpo, scalda organi vicini, `+14 Cor, +Instab`) | *Muscolatura di Sisifo* (`+10%` danno/recisione per ogni ferita grave, stato negativo o `MISS` subito nello scontro, `+15 Cor, -4% Self`).

### 2.4 Strato 4 — Ossa (`BONES` — 6 segmenti o globale)

* **`[BIO]`:** *Midollo Ossificato Denso* (`+20 Max HP, +2 DR`, no fratture comuni, `+8 Cor`) | *Ossa Cave Aviarie* (`+12%` schivata, `+15%` vuln. contundente, `+8 Cor`) | *Scheletro Speronato* (lacerazione a chi ti colpisce in `MELEE`, `+10 Cor`).
* **`[NECRO]`:** *Ossa Fossili Calcificate* (`+25 Max HP, +3 DR` taglio, quasi impossibile amputare, `+10 Cor`) | *Gabbia Toracica Reliquiario* (-40% critici al Torso/Organi, `+10 Cor`) | *Midollo Necrotico Freddo* (-50% decadimento emorragia/tossine, `+11 Cor`).
* **`[CYBER]`:** *Colonna Vertebrale in Ottone* (`+18 Max HP, +2 DR`, sostiene carichi, `+14 Diss`) | *Scheletro Reticolare in Acciaio* (`+22 Max HP, +3 DR`, no fratture, vuln. elettricità, `+15 Diss`) | *Giunti Articolari a Cuscinetto* (immune lussazioni, `+8%` mira continua, `+12 Diss`).
* **`[SINAPTICO]`:** *Midollo Conduttore d'Argento* (+capienza Buffer, `+8 Diss, +7 Cor`) | *Cranio a Risonanza Cristallina* (`+15%` Cinesi mentali, vuln. suono, `+8 Diss, +8 Cor`).
* **`[ONIRICO]`:** *Ossa Porose d'Etere* (colpi pesanti subiti rilasciano nube Theta-Delta, `+11 Cor`) | *Cartilagini Plastiche* (condotti stretti in mappa, `+10%` schivata, `+11 Cor, -3% Self`).
* **`[COSMICO]`:** *Ossa di Penrose* (immunità totale a fratture, `STAGGERED` e amputazione, disturba PNG, `+15 Cor, +Instab`) | *Scheletro di Menger* (`+12%` schivata e `+2 DR` simultanei, deforma peso su superfici, `+16 Cor, -5% Self, +Instab`).

---

## 3. Strato 3 — I 6 Organi (`ORGANS`)

* **Cuore (`heart`):**

  * `[BIO]`: *Cuore Bovino Ipertrofico* (`+26 HP`, -1 turno emorragia) | *Cuore Tri-Camerale Rettiliano* (`+18 HP`, apnea/veleni) | *Cuore Adrenalinico Predatorio* (`<40% HP`: `+15%` danno `MELEE`, no panico).
  * `[NECRO]`: *Miocardio Imbalsamato* (`+22 HP`, -50% emorragia) | *Cuore Congelato d'Obitorio* (no arresto/shock termico) | *Valvola Cadaverica Suturata* (1 sopravvivenza a 1 HP/settore).
  * `[CYBER]`: *Valvola Sistolica d'Ottone* (`+22 HP`, no shock emorragico) | *Pompa Peristaltica a Molla* (-35% emorragia) | *Condensatore Ematico* (`+15%` durata stimolanti).
  * `[SINAPTICO]`: *Miocardio Bioelettrico* (-12% Buffer Cinesi) | *Nodo Senoatriale Amplificato* (`<50% HP`: `+10%` mira/schivata) | *Cuore Risonante* (sente battiti oltre muri).
  * `[ONIRICO]`: *Cuore di Mercurio* (-50% emorragie, no shock amputazione) | *Ventricolo del Sonno Profondo* (`+12` Lucidità fine scontro) | *Pompa d'Etere* (critico al Torso rilascia nube Theta-Delta).
  * `[COSMICO]`: *Demone di Maxwell* (25% danno/Corruzione convertito in Buffer, scalda organi, `+13 Cor, +Instab`) | *Cuore di Teseo* (sopravvivi a 1 colpo letale/settore, `-5% Self` permanente, `+14 Cor`) | *Pendolo dell'Eterno Ritorno* (1 volta/scontro riporta HP al turno prima, `+15 Cor, +Instab`).

* **Polmoni (`lungs`):**

  * `[BIO]`: *Alveoli Fibrosi Anti-Spore* (-50% gas/spore, `+5` Stress/turno) | *Sacche Aeree Aviarie* (no fatica cambi distanza) | *Branchie Simbiotiche Umide* (ambienti allagati/vapore).
  * `[NECRO]`: *Polmoni Cauterizzati a Formalina* (immune spore/miasmi) | *Mantice Mummificato* (apnea 4 turni, no asfissia).
  * `[CYBER]`: *Condensatore Pneumatico d'Ottone* (immune gas tossici) | *Filtro a Carboni Clinici* (purifica vapori narcotici) | *Polmone d'Acciaio Compatto* (`+1 DR` Torso).
  * `[SINAPTICO]`: *Alveoli Risonanti* (-20% Stress/scontro) | *Bronchi Bioelettrici* (esala ioni anti-Cinesi `MELEE`).
  * `[ONIRICO]`: *Sacche d'Etere Nebulizzanti* (azione *Esalazione Narcotica* Theta-Delta) | *Polmoni Ipnagogici* (`Guardia` rigenera Buffer).
  * `[COSMICO]`: *Polmoni del Vuoto di Torricelli* (no bisogno d'aria; vuoto anomalo ripristina Lucidità, `+12 Cor, +Instab`) | *Camere di Boltzmann* (chance/turno di dissipare status o generare Buffer gratis, `+13 Cor, +Instab`).

* **Fegato (`liver`):**

  * `[BIO]`: *Fegato Rigenerante Anfibio* (annulla effetti collaterali sieri) | *Ghiandola Detossificante Ofidica* (immune veleni animali) | *Epate Predatorio* (tossine -> `+10%` danno 2 turni).
  * `[NECRO]`: *Fegato Conservato in Salina* (-50% sepsi/malattie) | *Filtro Necrotico Inerte* (no overdose, cure dolci ridotte).
  * `[CYBER]`: *Dializzatore Chimico d'Ottone* (-50% Corruzione da farmaci) | *Distillatore Alchemico Interno* (`+30%` durata tonici) | *Valvola di Spurgo Tossine* (`0 AP` 1/scontro espelle veleno/acido).
  * `[SINAPTICO]`: *Sintetizzatore di Neurotrasmettitori* (farmaci riducono `-10` Stress) | *Epate Neuro-Regolatore* (impedisce emicranie/cali mira).
  * `[ONIRICO]`: *Alambicco d'Etere* (veleno subito -> Buffer `[ONIRICO]`) | *Fegato Trasmutante* (sedativi alzano schivata/penetrazione onirica).
  * `[COSMICO]`: *Struttura Dissipativa di Prigogine* (filtrare tossine alza rigenerazione e irradia miasma `MELEE`, `+12 Cor, +Instab`) | *Alambicco del Pharmakon* (veleni curano/potenziano; farmaci clinici imprevedibili, `+13 Cor, -3% Self`).

* **Stomaco (`stomach`):**

  * `[BIO]`: *Stomaco Acido Predatorio* (`+35%` resa cure/cibo) | *Ventriglio Stritolatore* (consuma scarti/funghi senza infezioni) | *Sacca Digestiva Simbiotica* (rigenerazione HP tra stanze).
  * `[NECRO]`: *Ventre Necrofago* (consuma cadaveri in mappa per HP) | *Sacca di Conservazione d'Obitorio* (immagazzina 2 dosi rilasciabili a `0 AP`).
  * `[CYBER]`: *Assimilatore Alchemico a Valvole* (consumabili senza malus di turno) | *Fornace Chimica d'Ottone* (brucia oli/alcol per HP) | *Dosatore Gastrico Temporizzato* (auto-cura sotto 25% HP).
  * `[SINAPTICO]`: *Plesso Enterico Esposto* (`+15%` capienza Buffer, avverte imboscate) | *Stomaco Sintonizzato* (calmanti ripristinano 2x Lucidità).
  * `[ONIRICO]`: *Sacca di Mercurio Digerente* (digerisce sali/metalli per DR) | *Ventre del Digiuno Lucido* (a stomaco vuoto `+12%` potenza cinetica).
  * `[COSMICO]`: *Stomaco di Hawking* (evapora scarti/reliquie minori in Buffer puro e HP, `+12 Cor, +Instab`) | *Ventre di Klein* (immune overdose/acidi; accumula più farmaci insieme, `+13 Cor, -3% Self`).

* **Intestino (`intestines`):**

  * `[BIO]`: *Flora Simbiotica Predatoria* (immune infezioni/parassiti) | *Tratto Parassita Controllato* (rigenera HP su ferite non letali) | *Intestino Elastico Rigenerante* (-critici addome).
  * `[NECRO]`: *Tratto Essiccato Antisepsi* (azzera setticemia) | *Budella Suturate d'Obitorio* (`+15 HP`, -danno viscerale).
  * `[CYBER]`: *Condotto Sintetico Sigillato* (no parassiti, -30% Corruzione ambientale) | *Estrattore Metabolico a Serpentine* (`+20%` durata/resa tonici).
  * `[SINAPTICO]`: *Rete Neurale Enterica* (cure HP rigenerano anche Buffer) | *Fascio Vago Amplificato* (attenua picchi Stress da traumi).
  * `[ONIRICO]`: *Labirinto Viscerale* (`+2` turni a buff chimici/narcotici) | *Tratto d'Etere* (riposo recupera Exo-Memorie stabilizzate).
  * `[COSMICO]`: *Labirinto di Borges* (raddoppia durata farmaci + custodisce internamente fino a 2 oggetti chiave al sicuro, `+12 Cor, -3% Self`).

* **Tiroide (`thyroid`):**

  * `[BIO]`: *Tiroide Predatoria* (`+8%` mira, `+6%` schivata) | *Ghiandola Ibernante* (rallenta veleni/emorragie in mappa) | *Secrezione Ferale Adrenalinica* (amputazione -> `+15%` danno turno dopo).
  * `[NECRO]`: *Ghiandola Statica Fredda* (-50% dissanguamento/Stress, `-5%` schivata) | *Tiroide Calcificata* (immune ipotermia/febbre).
  * `[CYBER]`: *Regolatore Endocrino d'Ottone* (-25% picchi Stress) | *Orologio Metabolico a Scappamento* (`+10%` mira sul 2° colpo del turno) | *Iniettore Automatico di Stimolanti* (`+1 AP` Turno 1 vs élite).
  * `[SINAPTICO]`: *Tiroide Sinaptica* (`+10%` mira Cinesi e schivata mentale) | *Ghiandola Cortico-Risonante* (-recupero dopo Overcast/stordimento).
  * `[ONIRICO]`: *Ghiandola della Melatonina Pura* (micro-trance facilita Theta-Delta) | *Tiroide Ciclica* (alterna turni calma/picco).
  * `[COSMICO]`: *Orologio di Lorentz* (`+1 AP` Turno 1 e `+10%` schivata primi 2 turni; `+12` Stress a fine scontro, `+13 Cor, +Instab`) | *Ghiandola di Lorenz* (critici e Break Refund innescano effetti a catena casuali, `+14 Cor, +Instab`).

---

## 4. Strato 5 — Sistema Nervoso (`SNP` & `SNC`)

### 4.1 `SNP` (Globale o per Singolo Arto)

* **`[BIO]`:** *Guaine Mieliniche Predatrici* (`+8%` mira/schivata) | *Gangli Riflessi Ferali* (contrattacco ridotto in `Guardia`) | *Nervi Rigeneranti* (-durata paralisi/stordimento).
* **`[NECRO]`:** *Plesso Insensibile d'Obitorio* (no malus mira da ferite gravi) | *Filamenti Nervosi Galvanizzati* (conduzione su tessuti morti, debole elettricità).
* **`[CYBER]`:** *Condotti Assonali d'Argento* (`+12%` mira, `+0.10 Sever`, no paralisi chimica) | *Cablaggio Coassiale d'Ottone* (res. shock/EM) | *Relè Motorio Anti-Paralisi* (impedisce blocco singolo arto).
* **`[SINAPTICO]`:** *Rete Neurale Sovra-Conduttiva* (-18% Buffer Cinesi, `+3` Stress per colpo) | *Sinapsi a Bassa Latenza* (`+10%` schivata, priorità iniziativa).
* **`[ONIRICO]`:** *Nervi Fantasma* (1 azione ridotta per 2 turni anche da arto amputato, `-3% Self`) | *Filamenti d'Etere* (`MELEE` trasmette torpore onirico).
* **`[COSMICO]`:** *Assoni Entangled* (immune ritardi/paralisi; azione di un braccio propaga micro-effetto speculare sull'altro, `+14 Cor, +Instab`) | *Plesso di Boltzmann* (1 volta/scontro genera impulso autonomo gratuito se paralizzato, `+13 Cor, +Instab`).

### 4.2 `SNC` — Modifica Estrattiva (`Tier 1 -> 3`) & Innesti Corticali sui 6 Lobi

* **Frontale:** `[BIO]` *Corteccia Alfa* / *Ghiandola d'Istinto* · `[NECRO]` *Lobo Imbalsamato* / *Sutura Prefrontale* · `[CYBER]` *Regolatore Logico d'Ottone* / *Smorzatore Emotivo* · `[SINAPTICO]` *Amplificatore di Broca* / *Scudo Corticale* · `[ONIRICO]` *Maschera del Falso Sé* / *Scissione Lucida* · `[COSMICO]` **Scheggia del Cogito** (1 volta/settore annulla Collasso o cancellazione identitaria).
* **Temporale:** `[BIO]` *Ippocampo Ferale* / *Traccia Olfattiva* · `[NECRO]` *Archivio Mortuario* / *Eco Post-Mortem* · `[CYBER]` *Incisore Corticale* / *Filtro Sintattico* · `[SINAPTICO]` *Banca Sinaptica* / *Decodificatore Wernicke* · `[ONIRICO]` *Pozzo Onirico* / *Archivio Fluido* · `[COSMICO]` **Biblioteca di Babele** (genera Buffer casuale e conoscenze impossibili, mescola falsi ricordi).
* **Parietale:** `[BIO]` *Mappa Predatoria* / *Senso del Branco* · `[NECRO]` *Propriocezione Spenta* / *Calcolo Anatomico* · `[CYBER]` *Ancora Propriocettiva* (tolleranza Dissociazione fino al 95%) / *Mirino Parietale* · `[SINAPTICO]` *Griglia Vettoriale* / *Riflesso Spaziale* · `[ONIRICO]` *Senso Non-Euclideo* / *Corpo Fantasma* · `[COSMICO]` **Homunculus di Penfield** (annulla Rigetto su 1 arto e dimezza evasione `HEAD` sul prossimo colpo).
* **Occipitale:** `[BIO]` *Corteccia da Rapace* / *Visione Crepuscolare* · `[NECRO]` *Sguardo Necroscopico* / *Filtro Cadaverico* · `[CYBER]` *Calcolatore Ottico* / *Otturatore Meccanico* · `[SINAPTICO]` *Corteccia Predittiva* / *Lente Neurale* · `[ONIRICO]` *Visione Ipnagogica* / *Sguardo Onirico* · `[COSMICO]` **Velo di Maya** (vede oltre muri sottili, HP nascosti e varchi del Falso Vuoto).
* **Limbico:** `[BIO]` *Amigdala Predatoria* / *Furia Simbiotica* · `[NECRO]` *Nucleo Tanatofilo* / *Freddezza Limbica* · `[CYBER]` *Sonda Limbica d'Ottone* / *Inibitore di Paura* · `[SINAPTICO]` *Risonatore Beta-Gamma* / *Empatia Chirurgica* · `[ONIRICO]` *Nucleo Theta-Delta* / *Soglia del Sonno* · `[COSMICO]` **Ombra di Jung** (1 Estrazione d'emergenza fuori Banda/settore, alta Corruzione e Instabilità).
* **Cervelletto & Tronco:** `[BIO]` *Equilibrio Ferale* / *Riflesso Balzo* · `[NECRO]` *Tronco in Stasi* / *Stabilità Rigor* · `[CYBER]` *Giroscopio Cerebellare* / *Bypass Autonomo* · `[SINAPTICO]` *Sincronia Sinaptica* / *Riflesso d'Anticipo* · `[ONIRICO]` *Passo del Sonnambulo* / *Equilibrio Liminale* · `[COSMICO]` **Pendolo di Foucault** (immunità totale a `STAGGERED`, `PRONE`, spinte e onde d'urto).