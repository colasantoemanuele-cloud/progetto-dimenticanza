# CATALOG_CORRUPTION_LOBES — Blocco 2: Matrice delle Corruzioni, 6 Lobi & UI Horror

* **Stato:** Content Lock Approvato (Fase 2.5)
* **Sistemi Godot Target:** `MindViceManager`, `BodyAnatomySystem`, `DialogueFilter`, `UICorruptionDirector`

---

## 1. Le 4 Soglie di Corruzione & Body Horror sui 5 Strati

| Soglia | Stato Clinico | Mondo, Audio & PNG | Deformazione Visiva sui 5 Strati |
| :---: | :--- | :--- | :--- |
| **0–24%** | **Stabile** | PNG normali. `bgm_tension_layer.ogg` a `-36 dB`. Zero distorsioni UI. | Anatomia umana regolare. |
| **25–49%** | **Infiltrato** | PNG attenti notano anomalie; mercanti alzano prezzi. Audio percettibile. | Pelle: vene scure collo/mani/orbite. Muscoli: fibre asimmetriche. Organi: aloni violacei Fegato/Polmoni. Ossa: micro-fessure. SNC: filamenti su Limbico. |
| **50–74%** | **Mutato** | PNG umani esitano; creature minori possono temerti. **UI Horror Fascia 1**. | Pelle: piaghe, alterazioni occhi/denti/dita. Muscoli: escrescenze cremisi. Organi: ipertrofia Cuore/Tiroide. Ossa: speroni calcificati. SNC: viticci su Ippocampo. |
| **75–100%** | **Sovrascritto** | Segreti proibiti sbloccati, ostilità PNG sani. Audio al massimo. **UI Horror Fascia 2**. | Volto irriconoscibile, estremità deformate, visceri fusi/pulsanti, scheletro poroso, SNC avvolto da rete parassita. |

---

## 2. Curve Asimmetriche dei 6 Lobi per le 5 Vie Estrattive

* **Lobo Potenziato:** `+0.35%` efficacia per ogni `1%` Corruzione (max `+35%`, cumulabile con Rank 0→3).
* **Lobo Atrofizzato:** `-0.50%` integrità per ogni `1%` Corruzione (blocca Rank 3 se Corruzione `>= 50%`).

| Via Estrattiva | Lobi Potenziati | Lobi Atrofizzati | Effetto Meccanico/Narrativo |
| :--- | :--- | :--- | :--- |
| **Druido (`LIMBIC_PREVERBAL`)** | Parietale, Occipitale, Limbico | Frontale (Broca), Temporale (Wernicke) | Dialoghi degradati in tag istintuali; calma bestie e legge tracce invisibili. |
| **Necromante (`POST_MORTEM`)** | Limbico, Cervelletto & Tronco | Frontale (Affetto), Parietale (dolore) | Insensibilità al dolore: ferite lievi/medie nascoste o ritardate. |
| **Onirofago (`THETA_DELTA`)** | Temporale (Ippocampo), Occipitale | Frontale (Identità), Cervelletto & Tronco | Allucinazioni interattive in mappa; Assimilazione scatta a `ExoRatio >= 1.00`. |
| **Telepate (`BETA_GAMMA`)** | Frontale (Controllo), Parietale | Temporale (Filtro), Occipitale | Legge pensieri intrusivi dei PNG; dialoghi lunghi e luci forti generano Stress. |
| **Inestrattore (`NONE`)** | Cervelletto & Tronco, Parietale | Limbico, Temporale | Sindrome del Guscio: freddo/distaccato ma immune a Cinesi mentali nemiche. |

---

## 3. Effetti UI Orrorifici Unici per Via (`>= 50%` Corruzione — `UICorruptionDirector`)

* **Druido:** *50–74%:* bordi con miceli/venature, comandi slittano brevemente in `SBRANA`/`PREDA`/`SANGUE`. *75–100%:* cornice respira a ritmo cardiaco, descrizioni con tag `[CARNE CALDA]`/`[MARCIO]`, scia d'icore sul cursore.
* **Necromante:** *50–74%:* palette formolo, suture sugli angoli, avvisi ferite ritardati 1–2 turni. *75–100%:* header `CAMPIONE — CADAVERE AMBULANTE`, cure = `CONSERVANTI`, transizioni rigide a scatti, teschi in trasparenza sui ritratti vivi.
* **Onirofago:** *50–74%:* bordi febbrili, pulsanti fantasma (`SVEGLIATI`, `CEDI IL CORPO`), Exo-Memorie imitano font Ricordi Nucleo. *75–100%:* barra superiore mente per 2s mostrando HP/nome di vittime estratte, prompt `[E]` su muri vuoti, scelte di dialogo con voce di morti.
* **Telepate:** *50–74%:* pensieri intrusivi sullo sfondo pannelli, parole reali sdoppiate dietro bugie PNG. *75–100%:* filamenti neurali verso il bersaglio puntato, parentesi parassite `[ti sta mentendo]` nei testi, vibrazione barra `MIND`.
* **Inestrattore:** *50–74%:* spariscono ornamenti gotici, grigio clinico (`UNITA' OSTILE`), ritratti PNG sbiaditi senza tratti. *75–100%:* parole emotive coperte da `██████`, corpo etichettato come ricambi (`COMPONENTE #03: SOSTITUIBILE`), click UI silenziati.

---

## 4. Assimilazione Exo-Memorie (*False Self* — ADR-034)

* **Formula:** `ExoRatio = total_exo_memories / (intact_core_memories * 20.0 + personal_buffer)`
* **Innesco:** `ExoRatio >= 1.25` (`>= 1.00` Onirofago) -> 20% eccesso convertito in `assimilated_exo_memories`.
* **Uso & Costo:** Pagano quota personale Cinesi (`-4%` `Sense of Self`, `+3%` Corruzione) o Overcast vicario da 40 unità (`-12%` `Sense of Self`, `+10%` Corruzione).
* **Stadi `Sense of Self`:** `100-75%` Integro | `74-50%` Infiltrazione Mnemonica | `49-25%` Falso Sé (`+15%` danno Cinesi assimilate) | `24-0%` Ego Dissolto (Ricordi Nucleo indistinguibili, sblocca finale Mosaico).

---

## 5. Dissociazione Somatica & Cicatrici di Soglia

* **Dissociazione Somatica:** da innesti cyber/meccanici (mitigata da Parietale); `>= 70%` attiva *Rigetto Somatico*.
* **Cicatrici Permanenti:** superare `25%`, `50%` o `75%` Corruzione alza il pavimento minimo di uno scaglione; rimovibile solo tramite asportazione chirurgica radicale (+Dissociazione) o cauterizzazione di un Ricordo Nucleo.