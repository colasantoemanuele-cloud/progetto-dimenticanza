#!/usr/bin/env python3
"""
Deterministic generator for Week 10 Hub 'La Galleria' SSOT resources:
- 60 HubLocationData (.tres): 20 Midcity + 20 Upper Quarter + 20 Slums
- 6 Hub-specific EnemyData (.tres): white_guard, pit_brawler, pit_iron_grappler,
  pit_champion, elite_captor, slum_predator
"""

from pathlib import Path
from typing import Dict, List, Tuple

ROOT = Path(__file__).resolve().parent.parent

# CityZone enum values
Z_MID = 0
Z_UP = 1
Z_SLUM = 2

# HubLocationRole enum values
R_TRANSIT_GATE = 0
R_REFUGE = 1
R_NEUTRAL_WORLD = 2
R_MARKET_LEGAL = 3
R_MARKET_BLACK = 4
R_CLINIC_LEGAL = 5
R_CLINIC_ILLEGAL = 6
R_LEGAL_EXPERIENCE = 7
R_SIN_WRATH = 8
R_SIN_GREED = 9
R_SIN_LUST = 10
R_SIN_ENVY = 11
R_SIN_GLUTTONY = 12
R_SIN_SLOTH = 13
R_SIN_PRIDE = 14
R_PATRON_SALON = 15
R_SECRET_ABATTOIR = 16
R_ABATTOIR_DRAIN = 17
R_ELEVATOR_TERMINAL = 18


def escape_gd(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def make_phases(p0: str, p1: str, p2: str, p3: str) -> Dict[int, str]:
    return {0: p0, 1: p1, 2: p2, 3: p3}


# Each location dict:
# id, name, zone, role, coords (x,y in 0..500 x 0..380), ambush, papa_nero, hidden, one_way,
# obol_cost, sat_cost, corr_delta, tags, phases
LOCATIONS: List[Dict] = [
    # =========================================================================
    # ZONA 1 — CITTA DI MEZZO (20)
    # =========================================================================
    {
        "id": "mid_brass_customs",
        "name": "Dogana d'Ottone",
        "zone": Z_MID,
        "role": R_TRANSIT_GATE,
        "coords": (250, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Cancelli d'ottone lucido e specchi d'ispezione. La Guardia Bianca controlla ogni innesto prima di lasciar salire al Quartiere Alto.",
            "Le fila alla Dogana si allungano. Gli ispettori perquisiscono i mantelli cercando simboli ribelli e cicatrici fresche.",
            "Le sbarre d'ottone sono divelte dal fuoco incrociato. Il varco verso il Quartiere Alto è aperto a chiunque osi attraversare le barricate.",
            "Le lastre d'ottone vibrano fuori fase: lo sguardo dell'Osservatore si riflette nei tornelli spezzati senza più custodi.",
        ),
    },
    {
        "id": "mid_galleria_plaza",
        "name": "Piazza della Galleria",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 175),
        "ambush": False,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Crocevia circolare sotto la cupola di vetro annerito. Impiegati, portantini e cyborg civili si evitano lo sguardo.",
            "Manifesti listati a lutto tappezzano i pilastri dopo il rogo nei Bassifondi. Le pattuglie marciano a passo serrato.",
            "Barricate di sacchi di sabbia e detriti dividono la piazza in due fronti. L'aria sa di ozono e polvere da sparo.",
            "La cupola di vetro si fende in crepe geometriche che non cadono mai. Le ombre dei passanti restano impresse sui sampietrini.",
        ),
    },
    {
        "id": "mid_refuge",
        "name": "Il Rifugio",
        "zone": Z_MID,
        "role": R_REFUGE,
        "coords": (150, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Stanza spoglia con l'Incisore Mnemonico d'ottone, una cassa di deposito e gli appunti silenziosi di Elena. Nessuna cura gratuita attenua il logorio.",
            "La lampada a gas tremola più bassa. Sotto la porta sono scivolati volantini sporchi di cenere: nessun luogo è davvero al sicuro.",
            "I colpi d'artiglieria fanno tintinnare gli aghi dell'Incisore Mnemonico. Il Rifugio resta solo un'isola di tregua clinica.",
            "Le pareti del Rifugio mostrano giunture grigie dove l'intonaco non è mai stato completato. L'Incisore registra ancora la tua Incisione.",
        ),
    },
    {
        "id": "mid_elevator_terminal",
        "name": "Terminale degli Ascensori",
        "zone": Z_MID,
        "role": R_ELEVATOR_TERMINAL,
        "coords": (355, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Gabbie idrauliche d'ottone collegano La Galleria ai Settori clinici 1–5. Partire per una spedizione rinnova il ciclo cittadino.",
            "I cavi gemono sotto carichi d'emergenza provenienti dai reparti profondi. Le spie dei Settori lampeggiano ambra.",
            "Miliziani e ribelli si contendono gli scambi idraulici; le gabbie verso i Settori restano operative per chi ha la chiave.",
            "Gli indicatori dei piani mostrano numeri che non appartengono a nessun settore conosciuto. La discesa resta aperta.",
        ),
    },
    {
        "id": "mid_pipe_descent",
        "name": "Discesa dei Tubi",
        "zone": Z_MID,
        "role": R_TRANSIT_GATE,
        "coords": (250, 345),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Scale a chiocciola avvolte attorno alle condotte di vapore. Sotto si sentono i mormorii umidi dei Bassifondi.",
            "Fumo acre risale dai tubi inferiori: dai Bassifondi salgono feriti e voci di rappresaglie.",
            "Le grate della discesa sono state segate dai Rivoluzionari. Colpi di fucile echeggiano lungo le tubature.",
            "Le condotte trasudano condensa immobile a mezz'aria. Il confine tra Città di Mezzo e Bassifondi si dissolve.",
        ),
    },
    {
        "id": "mid_murky_chalice",
        "name": "Locanda \"Il Calice Torbido\"",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (150, 250),
        "ambush": False,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Tavoli di legno unto, boccali torbidi e sussurri di chi vende pettegolezzi o cerca un volto dimenticato.",
            "Metà dei tavoli sono vuoti. Un avventore sussurra che i due agitatori dell'incendio indossavano stivali della Guardia Bianca.",
            "La locanda funge da sala di smistamento per spie e disertori di entrambe le fazioni. Nessuno brinda più.",
            "I bicchieri riflettono avventori seduti in cicli passati. L'oste pulisce in silenzio un bancone scheggiato.",
        ),
    },
    {
        "id": "mid_gaslamp_avenue",
        "name": "Corso dei Lampioni a Gas",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 105),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Viale rettilineo fiancheggiato da lampioni a gas verde pallido che collega la Dogana alla Piazza centrale.",
            "Diversi lampioni sono stati spaccati a sassate; l'odore di gas non bruciato ristagna tra le vetrine chiuse.",
            "I lampioni servono da punti d'appoggio per i tiratori scelti. Il selciato è cosparso di bossoli d'ottone.",
            "Le fiammelle a gas ardono fisse senza tremolare, come dipinte su una tela ferma.",
        ),
    },
    {
        "id": "mid_clerks_cafe",
        "name": "Caffè degli Impiegati",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (150, 105),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Tazzine sbeccate e registri contabili. Gli impiegati della Tela scambiano voci sui turni della Dogana.",
            "Uno scrivano lascia sul tavolo un foglio strappato: ordini di consegna d'etere e divise false spedite verso i Bassifondi.",
            "Le vetrate sono coperte di assi. Pochi burocrati sopravvissuti bruciano i registri compromettenti nel camino.",
            "Le tazze di caffè sono fredde da ore, ma nessuno ricorda chi le abbia ordinate.",
        ),
    },
    {
        "id": "mid_grey_tenements",
        "name": "Caseggiato Grigio & Dormitori",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (65, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Ballatoi di ghisa e porte numerate in fila identica. Operai e portatori dormono a turni di sei ore.",
            "Le imposte sono serrate dall'interno. Qualcuno ha dipinto simboli di protezione contro la Guardia Bianca.",
            "Famiglie barricate sulle scale ascoltano gli scontri nel cortile. Le porte cedono sotto le perquisizioni.",
            "Le numerazioni delle stanze si ripetono identiche su ogni piano, come un corridoio copiato all'infinito.",
        ),
    },
    {
        "id": "mid_district_stalls",
        "name": "Mercatino Rionale",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 250),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Bancarelle di pane raffermo, spago cerato e candele di sego. Un respiro ordinario nel mezzo della Galleria.",
            "I banchi di ortaggi sono vuoti dopo l'avvelenamento della Serra nei Bassifondi. I prezzi raddoppiano di ora in ora.",
            "Le tele delle bancarelle sono state strappate per farne bende. Qualcuno baratta munizioni con pane secco.",
            "I banchi sono allineati in perfetto silenzio con bilance d'ottone che segnano sempre zero.",
        ),
    },
    {
        "id": "mid_steam_laundry",
        "name": "Lavanderia a Vapore & Bagni Pubblici",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (65, 250),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Nuvole di vapore e vasche di rame dove i camici clinici vengono bolliti per cancellare le macchie di sangue.",
            "L'acqua di scarico scorre grigia di cenere e disinfettante. Gli addetti lavano tute della Milizia a porte chiuse.",
            "Le caldaie sono usate per sterilizzare strumenti d'emergenza per i feriti di strada.",
            "Il vapore si condensa in strati immobili lungo il soffitto, lasciando trasparire tubature prive di origine.",
        ),
    },
    {
        "id": "mid_repair_workshop",
        "name": "Officina di Riparazione Meccanica",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (355, 250),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Morsi, oliatori e ingranaggi civili per riparare serrature e valvole. Nessun banco di fabbricazione armi o innesti.",
            "I meccanici lavorano solo su serrature rinforzate e catenacci per chi teme le incursioni notturne.",
            "L'officina ripara le paratie della Funicolare sotto scorta armata.",
            "Gli ingranaggi girano lenti a vuoto senza cinghie collegate.",
        ),
    },
    {
        "id": "mid_funicular_station",
        "name": "Stazione della Funicolare Interna",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (445, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Vagoni d'ottone agganciati a cavi tesi collegano i magazzini centrali ai quartieri laterali.",
            "Le corse serali sono sospese per ispezioni di sicurezza. Le catene cigolano a vuoto.",
            "OBIETTIVO GUERRA CIVILE: il controllo della Funicolare decide chi può spostare rifornimenti e squadre attraverso La Galleria.",
            "Un vagone pende immobile a metà fune, sospeso sopra un vuoto che non riflette più luce.",
        ),
    },
    {
        "id": "mid_conduit_bridge",
        "name": "Ponte dei Condotti",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (355, 320),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Passerella di ferro grigliato sopra i grandi tubi che alimentano le turbine inferiori.",
            "Sentinelle osservano il fumo che sale dai Bassifondi con binocoli d'ottone.",
            "Il ponte è crivellato di colpi e attraversabile solo correndo tra le paratie divelte.",
            "Sotto la griglia metallica non si vede più il fondo della città, ma solo un reticolo di cuciture spente.",
        ),
    },
    {
        "id": "mid_registry_office",
        "name": "Ufficio dell'Anagrafe & dei Nomi",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (65, 105),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Scaffali fino al soffitto pieni di faldoni ingialliti. Molti nomi di cittadini risultano cancellati a inchiostro nero.",
            "Le file di parenti che cercano scomparsi nei Bassifondi vengono respinte con timbri secchi.",
            "I faldoni sono sparsi sul pavimento. Tra le pagine strappate compaiono liste di 'donatori idonei' timbrate dal Quartiere Alto.",
            "Le righe dei registri si svuotano sotto i tuoi occhi lasciando solo codici numerici.",
        ),
    },
    {
        "id": "mid_militia_post",
        "name": "Posto di Guardia della Milizia",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (355, 105),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Garitta rinforzata della Milizia cittadina. Mantiene un ordine ruvido senza l'eleganza della Guardia Bianca.",
            "I miliziani mostrano nervosismo: gli ordini dal Consiglio Civico si contraddicono ogni notte.",
            "Metà della guarnigione ha disertato verso i Rivoluzionari; l'altra metà tiene le feritoie con i nervi a pezzi.",
            "Le armature della milizia giacciono vuote contro il muro, come gusci abbandonati.",
        ),
    },
    {
        "id": "mid_civic_library",
        "name": "Biblioteca Civica & Emeroteca",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (150, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Solo scaffali di carta, gazzette e trattati rilegati in tela: nessun simulatore mnemonico esiste qui. La storia si legge solo sull'inchiostro.",
            "Le ultime edizioni dell'emeroteca sono state censurate con spesse barre nere sui fatti del Tempio del Serpente.",
            "I lettori sono spariti; i volumi più antichi servono a tamponare le finestre rotte.",
            "Le pagine stampate si ripetono identiche ogni dodici fogli, segno che La Tela non aggiorna più la carta.",
        ),
    },
    {
        "id": "mid_chapel_oblivion",
        "name": "Cappella dell'Oblio Silente",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (355, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Navata buia dove i cittadini depongono oggetti appartenuti a nomi che non riescono più a ricordare. Nessun sollievo miracoloso.",
            "Candele spente e offerte spezzate. I fedeli pregano che la dimenticanza risparmi almeno i volti dei figli.",
            "La cappella accoglie feriti silenziosi di entrambi gli schieramenti senza fare domande.",
            "L'altare di pietra mostra una crepa perfetta che taglia la navata in due metà non allineate.",
        ),
    },
    {
        "id": "mid_school_orphanage",
        "name": "Scuola & Orfanotrofio di Quartiere",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (445, 105),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Banchi di legno segnati dal gesso e cortile chiuso da inferriate. I bambini ripetono lezioni sui protocolli della Tela.",
            "Le lezioni sono sospese. Le maestre contano i presenti due volte al giorno dopo le sparizioni nei bassi.",
            "L'edificio è stato evacuato nei sotterranei per sfuggire agli scontri lungo la Funicolare.",
            "Le lavagne conservano frasi a metà che nessun gesso potrebbe aver scritto.",
        ),
    },
    {
        "id": "mid_stone_garden",
        "name": "Giardino di Pietra & Fontana Asciutta",
        "zone": Z_MID,
        "role": R_NEUTRAL_WORLD,
        "coords": (150, 320),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Panchine di granito attorno a una vasca senz'acqua. Alberi grigi cresciuti sotto lampade a gas.",
            "Foglie secche e manifesti strappati si accumulano nella vasca asciutta.",
            "Una trincea improvvisata taglia il giardino lungo la linea che scende verso i Tubi.",
            "Le statue del giardino sembrano voltarsi di pochi gradi ogni volta che distogli lo sguardo.",
        ),
    },
    # =========================================================================
    # ZONA 2 — QUARTIERE ALTO (20)
    # =========================================================================
    {
        "id": "up_high_customs_plaza",
        "name": "Piazza della Dogana Alta",
        "zone": Z_UP,
        "role": R_TRANSIT_GATE,
        "coords": (250, 345),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Marmo bianco lucidato a specchio appena oltre la Dogana d'Ottone. La Guardia Bianca saluta solo i cittadini 'integri'.",
            "Torrette di guardia aggiuntive presidiano l'ingresso. I patrizi controllano con sospetto chiunque salga dalla Città di Mezzo.",
            "I marmi della piazza sono anneriti dalle esplosioni. I posti di blocco cambiano mano a ogni assalto.",
            "La piazza riflette un cielo di rame immobile dove non scorre alcuna nuvola.",
        ),
    },
    {
        "id": "up_marble_avenue",
        "name": "Viale di Marmo e Ottone",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 260),
        "ambush": False,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Colonnato luminoso con ringhiere d'ottone e profumo d'agrumi artificiali. Qui la povertà sembra una favola lontana.",
            "Le carrozze a vapore procedono a finestrini chiusi. La Guardia Bianca scorta ogni Patrone.",
            "Colonne spezzate bloccano il viale. Stendardi rivoluzionari e drappi bianchi si alternano sui balconi.",
            "Il marmo trasuda una lucentezza vitrea; i passi non producono quasi più eco.",
        ),
    },
    {
        "id": "up_crystal_gallery",
        "name": "Galleria Coperta di Cristallo",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Volte di vetro pulito collegano il Mercato Normale, la Clinica Legale e i palazzi del potere.",
            "L'accesso è filtrato da pattuglie discrete. I mercanti parlano sottovoce di disordini nei bassi.",
            "Migliaia di schegge di cristallo scricchiolano sotto gli stivali. La galleria è terra di nessuno.",
            "I pannelli di cristallo mostrano riflessi in ritardo di un secondo rispetto ai tuoi movimenti.",
        ),
    },
    {
        "id": "up_balcony_terrace",
        "name": "Terrazza della Balconata",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (150, 260),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Affaccio vertiginoso sulla Città di Mezzo e sulle nebbie lontane dei Bassifondi.",
            "Dalla balaustra si distinguono colonne di fumo nero che salgono dal Tempio del Serpente.",
            "Bagliori di incendi e spari illuminano l'intera profondità verticale della Galleria.",
            "Guardando di sotto, i piani inferiori si sfaldano in piani grigi privi di profondità.",
        ),
    },
    {
        "id": "up_normal_market",
        "name": "Mercato Normale",
        "zone": Z_UP,
        "role": R_MARKET_LEGAL,
        "coords": (150, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Vetrine impeccabili di armi regolamentari, kit medici sterili, antidoti e Reliquie per chi conserva un corpo integro (-15% a 0 innesti).",
            "Le scorte di antidoti e bende sono razionate ma ancora di prima qualità per chi può pagare in Oboli.",
            "I mercanti vendono dietro grate rinforzate d'ottone; gli Oboli restano l'unica legge condivisa.",
            "Le etichette delle merci si sfocano, ma i registratori di cassa continuano a tintinnare.",
        ),
    },
    {
        "id": "up_legal_clinic",
        "name": "Clinica Legale",
        "zone": Z_UP,
        "role": R_CLINIC_LEGAL,
        "coords": (355, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 25,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Marmo sterile e strumenti cromati. Offre cure e dialisi pulite e soli innesti civili [CYBER] base; rifiuta ogni innesto mostruoso.",
            "I chirurghi controllano i documenti prima di operare. Ogni anomalia biologica viene segnalata alla Guardia Bianca.",
            "La clinica cura feriti paganti di alto rango; il reparto chirurgico civile resta rigorosamente selettivo.",
            "Le lampade scialitiche illuminano tavoli operatori immacolati su cui nessuno ricorda l'ultimo intervento.",
        ),
    },
    {
        "id": "up_opera_house",
        "name": "Teatro d'Opera & Sala Concerti",
        "zone": Z_UP,
        "role": R_LEGAL_EXPERIENCE,
        "coords": (150, 95),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 30,
        "sat_cost": 1,
        "corr_delta": 0.0,
        "tags": [1, 2],
        "phases": make_phases(
            "Palchi dorati e archi impeccabili. Esperienza Legale sicura (0% rischio), ma l'assuefazione smorza in fretta il brivido (50% -> 25% -> 10% -> 0%).",
            "Il pubblico applaude con fervore nervoso per coprire le voci dei disordini nei Bassifondi.",
            "L'orchestra suona in una sala semivuota per gli ultimi Patroni; l'acustica amplifica i boati lontani.",
            "Gli spartiti sono identici su tutti i leggii: una singola nota tenuta fino all'esaurimento.",
        ),
    },
    {
        "id": "up_marble_baths",
        "name": "Terme di Marmo Bianco",
        "zone": Z_UP,
        "role": R_LEGAL_EXPERIENCE,
        "coords": (355, 95),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 25,
        "sat_cost": 1,
        "corr_delta": 0.0,
        "tags": [0, 3],
        "phases": make_phases(
            "Vasche termali tiepide e marmi bianchi. Esperienza Legale priva di rischi fisici, ma con assuefazione rapidissima (50% -> 25% -> 10% -> 0%).",
            "Gli inservienti filtrano l'acqua due volte per paura di sabotaggi chimici dai condotti.",
            "Solo una vasca resta riscaldata tra le colonne scheggiate; il vapore nasconde il frastuono esterno.",
            "L'acqua delle terme non increspa più quando vi immergi la mano.",
        ),
    },
    {
        "id": "up_patrons_salon",
        "name": "Salotto dei Patroni",
        "zone": Z_UP,
        "role": R_PATRON_SALON,
        "coords": (250, 95),
        "ambush": False,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Poltrone di velluto cremisi e calici d'argento. Guadagnare la Fiducia dei Patroni apre porte segrete; offenderli scatena i Sicari Catturatori.",
            "I Patroni brindano alla 'pulizia' dei Bassifondi. Chi osserva bene nota ordini sigillati per una clinica non registrata.",
            "Il Salotto è il quartier generale politico degli Aristocratici. Qui puoi schierarti o raccogliere prove compromettenti.",
            "I ritratti appesi alle pareti non hanno più occhi; i Patroni parlano a sedie vuote.",
        ),
    },
    {
        "id": "up_secret_abattoir",
        "name": "Seconda Clinica Segreta — Il Mattatoio dei Ricchi",
        "zone": Z_UP,
        "role": R_SECRET_ABATTOIR,
        "coords": (445, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": True,
        "one_way": False,
        "obol_cost": 60,
        "sat_cost": 1,
        "corr_delta": 12.0,
        "tags": [1, 2, 5],
        "phases": make_phases(
            "Sotterraneo insonorizzato sotto le ville patrizie. Celle di prigionieri rapiti per estrazione sicura al 100% e Camere delle Atrocità.",
            "Il ritmo delle consegne clandestine è raddoppiato. Sui registri compaiono nomi scomparsi nei Bassifondi.",
            "OBIETTIVO GUERRA CIVILE: i registri del Mattatoio possono distruggere la legittimità aristocratica o sigillarla nel sangue.",
            "Le piastrelle bianche trasudano memoria non reclamata. Le cinghie di cuoio restano tese anche sulle barelle vuote.",
        ),
    },
    {
        "id": "up_service_drain",
        "name": "Condotto di Scarico di Servizio",
        "zone": Z_UP,
        "role": R_ABATTOIR_DRAIN,
        "coords": (445, 345),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": True,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Scivolo metallico unto e inclinato verso il basso: uscita a senso unico dal Mattatoio verso il Vicolo degli Scarti nei Bassifondi.",
            "Grata socchiusa da cui scendono rifiuti clinici e panni macchiati diretti verso i Bassifondi.",
            "Condotto scivoloso e senza risalita, usato da fuggiaschi e sabotatori per calarsi nei Bassifondi.",
            "Un pozzo d'ottone che inghiotte ogni rumore e sputa direttamente nel Vicolo degli Scarti.",
        ),
    },
    {
        "id": "up_civic_council",
        "name": "Palazzo del Consiglio Civico",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Aule di legno scuro e decreti sigillati in ceralacca. Il Consiglio approva i dazi della Dogana e i bilanci della Guardia.",
            "Seduta permanente a porte chiuse: si discute lo stato d'emergenza e la soppressione dei culti nei Bassifondi.",
            "Il palazzo è circondato da sacchi di sabbia e fili elettrificati. I consiglieri trattano solo con chi porta risultati militari.",
            "Gli scranni sono vuoti, ma i verbali continuano a essere timbrati da mani invisibili.",
        ),
    },
    {
        "id": "up_oboli_bank",
        "name": "Banca degli Oboli & Caveau",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (65, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Casseforti d'ottone e sportelli blindati dove si coniano e custodiscono gli Oboli della Galleria.",
            "I Patroni ritirano liquidità in fretta; la Guardia Bianca raddoppia le sentinelle ai caveau.",
            "I forzieri sono obiettivi primari della Guerra Civile per finanziare le barricate o le truppe.",
            "Gli Oboli impilati dietro le grate non proiettano più ombra sul marmo.",
        ),
    },
    {
        "id": "up_white_guard_barracks",
        "name": "Caserma della Guardia Bianca",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (445, 175),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Cortile d'armi immacolato e rastrelliere di fucili a vapore e manganelli a scarica.",
            "Le squadre d'intervento speciale escono di notte in borghese verso i Bassifondi.",
            "OBIETTIVO GUERRA CIVILE: l'arsenale della Guardia Bianca può essere sabotato dai Rivoluzionari o rinforzato per gli Aristocratici.",
            "Le bandiere bianche sventolano senza vento sopra un cortile deserto.",
        ),
    },
    {
        "id": "up_cathedral_light",
        "name": "Cattedrale della Luce Chiara",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (150, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Vetrate alte e liturgie sull'ordine perfetto della Tela. Si predica la purezza del corpo e il disprezzo per i mutati.",
            "I sermoni giustificano la repressione nei Bassifondi come 'profilassi necessaria'.",
            "Le navate ospitano profughi patrizi e feriti della Guardia Bianca.",
            "La luce dalle vetrate scende in fasci solidi e freddi come vetro tagliato.",
        ),
    },
    {
        "id": "up_hanging_gardens",
        "name": "Giardini Pensili & Orangerie",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (65, 95),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Serre di vetro riscaldate a vapore con agrumi e orchidee irrigate con acqua distillata.",
            "Mentre la Serra dei Bassifondi marcisce, qui i giardinieri potano siepi impeccabili.",
            "I vetri dell'Orangerie sono andati in frantumi; i cespugli servono da copertura ai tiratori.",
            "I frutti sugli alberi hanno la consistenza fredda della cera.",
        ),
    },
    {
        "id": "up_medical_academy",
        "name": "Accademia Medica & Anatomica",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (445, 95),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Teatri anatomici a gradoni e tavole sui sei Lobi Corticali e sui limiti del Sistema Nervoso Centrale.",
            "Gli studenti discutono a bassa voce di sperimentazioni illegali coperte dai Patroni.",
            "Le aule anatomiche sono riconvertite in sale di smistamento per la Guardia Bianca.",
            "I modelli anatomici in cera sembrano respirare lentamente a ritmo sincrono.",
        ),
    },
    {
        "id": "up_memory_museum",
        "name": "Museo delle Memorie Collezionate",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (355, 32),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Teche di vetro con reperti fisici, lettere e cimeli di epoche passate. Nessun simulatore mnemonico: solo oggetti muti.",
            "Diverse teche sono state svuotate in fretta per ordine del Consiglio Civico.",
            "Vetri spaccati e cornici vuote lungo il pavimento di marmo.",
            "Le targhette descrittive portano date posteriori a oggi.",
        ),
    },
    {
        "id": "up_private_villas",
        "name": "Quartiere delle Ville Private",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (355, 260),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Cancelli in ferro battuto, cani da guardia e servi silenziosi. Sotto una delle ville scende un ingresso nascosto.",
            "I cancelli restano sbarrati giorno e notte; pattuglie private fermano ogni estraneo.",
            "Alcune ville bruciano mentre i Patroni si asserragliano nei sotterranei rinforzati.",
            "Dietro le finestre illuminate si vedono sagome immobili che non cambiano mai posa.",
        ),
    },
    {
        "id": "up_founders_mausoleum",
        "name": "Mausoleo delle Famiglie Fondatrici",
        "zone": Z_UP,
        "role": R_NEUTRAL_WORLD,
        "coords": (65, 260),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Cripte di marmo scuro e busti d'ottone con genealogie che si interrompono misteriosamente tre generazioni fa.",
            "Qualcuno ha imbrattato i basamenti con vernice rossa prima di sparire.",
            "Le cripte servono da deposito d'armi e rifugio per i feriti della fazione aristocratica.",
            "Sulle lapidi i nomi dei fondatori vengono gradualmente sostituiti da righe vuote.",
        ),
    },
    # =========================================================================
    # ZONA 3 — BASSIFONDI (20)
    # =========================================================================
    {
        "id": "slum_copper_underpass",
        "name": "Sottopasso del Rame",
        "zone": Z_SLUM,
        "role": R_TRANSIT_GATE,
        "coords": (250, 32),
        "ambush": True,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Volta di rame ossidato gocciolante condensa. Ingresso Nord dai Tubi: i predatori studiano chi scende senza innesti visibili.",
            "Rabbia e sospetto impregnano il sottopasso dopo l'incendio del Tempio. I vicoli sono tesi come fili scoperti.",
            "Posto di blocco dei Rivoluzionari armati di tubi e fucili a vapore. Chi si schiera con loro passa indisturbato.",
            "Le gocce d'acqua restano sospese sotto la volta di rame come perle immobili.",
        ),
    },
    {
        "id": "slum_town_square",
        "name": "Piazza Cittadina dei Bassifondi",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 110),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Spiazzo di mattoni umidi illuminato da bracieri. Centro civile e crocevia pacifico dei Bassifondi.",
            "La piazza è gremita di folla silenziosa davanti alle ceneri del Tempio. Qualcuno giura di aver riconosciuto finti ribelli al soldo dei Patroni.",
            "Assemblea permanente dei Rivoluzionari, distribuzione di munizioni e stendardi di rame battuto.",
            "I bracieri ardono senza consumare legna; i volti nella piazza sembrano tutti già visti altrove.",
        ),
    },
    {
        "id": "slum_serpent_temple",
        "name": "Tempio del Serpente",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (140, 110),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Santuario umile del culto Ouroboros (Amor Fati). Incenso povero, cerchi incisi nel ferro e preghiere al ciclo eterno.",
            "IN CENERE: il Tempio del Serpente è ridotto a travi carbonizzate dopo l'attentato. Tra le macerie restano tracce di accelerante patrizio.",
            "IN CENERE: le rovine annerite del Tempio sono diventate il simbolo della rivolta dei Bassifondi.",
            "IN CENERE: la cenere del Tempio disegna sul suolo un cerchio perfetto che non viene mai spostato dal vento.",
        ),
    },
    {
        "id": "slum_community_greenhouse",
        "name": "Serra Comunitaria",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (360, 110),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Tettoie di vetro rattoppato dove i residenti coltivano radici pallide, funghi commestibili ed erbe amare.",
            "AVVELENATA E SECCA: i condotti d'irrigazione sono stati contaminati dall'alto. Le radici marciscono in una poltiglia nera.",
            "AVVELENATA E SECCA: le aiuole morte ospitano casse di esplosivi artigianali e bende sporche.",
            "AVVELENATA E SECCA: le piante secche restano rigide come fili di rame cristallizzato.",
        ),
    },
    {
        "id": "slum_cemetery",
        "name": "Cimitero dei Bassifondi",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (60, 110),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Croci di tubo saldato e fosse comuni poco profonde. Un luogo silenzioso dove i Necromanti evitano di farsi vedere.",
            "Fosse fresche scavate di notte per le vittime dell'incendio al Tempio del Serpente.",
            "I caduti della Guerra Civile vengono sepolti senza lapide sotto la pioggia di condensa.",
            "La terra smossa mostra tracce di fosse già richiuse in cicli precedenti.",
        ),
    },
    {
        "id": "slum_landfill",
        "name": "La Discarica",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (445, 110),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Montagne di scarti d'ottone, siringhe rotte e rottami: chi è alla disperazione scava qui per trovare singoli Oboli.",
            "Tra i rifiuti compaiono casse bruciate provenienti dai quartieri alti e pezzi di divise lacerate.",
            "I ribelli recuperano rottami metallici dalla Discarica per forgiare barricate.",
            "Ogni oggetto gettato nella Discarica ricompare intatto sul mucchio poche ore dopo.",
        ),
    },
    {
        "id": "slum_sewers",
        "name": "Le Fogne",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 348),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Gallerie allagate abitate da smemorati, debitori in fuga e aberrazioni sfuggite ai reparti inferiori.",
            "Voci dall'oscurità raccontano di prigionieri gettati negli scarichi dal Quartiere Alto.",
            "OBIETTIVO GUERRA CIVILE: aprire o sigillare le brecce nelle Fogne aggira le difese nemiche durante l'assalto finale.",
            "Le acque nere scorrono in senso opposto alla pendenza, riflettendo corridoi che non esistono.",
        ),
    },
    {
        "id": "slum_blood_alley",
        "name": "Vicolo del Sangue",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (140, 195),
        "ambush": True,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Stretto budello macchiato di ruggine e sangue secco tra La Fossa di Ferro e il Circolo del Sangue. Alta predazione su chi appare vulnerabile.",
            "L'odore di ferro fresco è continuo: estrattori disperati tendono agguati dietro le casse.",
            "Scontri corpo a corpo esplodono all'improvviso tra bande armate e disertori.",
            "Le macchie sui muri cambiano forma mentre passi.",
        ),
    },
    {
        "id": "slum_iron_pit",
        "name": "La Fossa di Ferro",
        "zone": Z_SLUM,
        "role": R_SIN_WRATH,
        "coords": (60, 195),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 15,
        "sat_cost": 1,
        "corr_delta": 2.0,
        "tags": [2],
        "phases": make_phases(
            "PERDIZIONE — IRA: gabbia ottagonale di ferro per incontri di arti marziali e lotta clandestina. Combattimenti reali, sangue vero, Oboli e Ricordi Operativi.",
            "La folla urla più forte che mai: il sangue nella Fossa sfoga la rabbia delle strade.",
            "I lottatori della Fossa combattono con guanti chiodati e scommesse di guerra.",
            "La gabbia rimbomba di pugni anche quando l'arena è vuota.",
        ),
    },
    {
        "id": "slum_blood_circle",
        "name": "Circolo del Sangue",
        "zone": Z_SLUM,
        "role": R_SIN_PRIDE,
        "coords": (60, 275),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 20,
        "sat_cost": 1,
        "corr_delta": 4.0,
        "tags": [2, 5],
        "phases": make_phases(
            "PERDIZIONE — SUPERBIA: sala fumosa di duelli al sangue e roulette russa. Gloria feroce e alta resa mnemonica a rischio mortale.",
            "Ufficiali disonorati e fanatici si sfidano con un solo colpo nel tamburo.",
            "Chi vince al Circolo guadagna rispetto armato tra le strade in fiamme.",
            "Il tamburo della rivoltella sembra fare clic un numero impossibile di volte.",
        ),
    },
    {
        "id": "slum_gold_shadow_alley",
        "name": "Vicolo dell'Oro e Ombre",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (250, 195),
        "ambush": True,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Vicolo di borseggiatori, usurai e spie che collega la Bisca della Ruota d'Ottone alla Loggia degli Spioni.",
            "I prezzi delle informazioni raddoppiano; ombre silenziose seguono chi tintinna di Oboli.",
            "Mercenari senza bandiera vendono passaggi e imboscate al miglior offerente.",
            "Le ombre sul selciato camminano sfasate rispetto ai lampioni rotti.",
        ),
    },
    {
        "id": "slum_brass_wheel_den",
        "name": "Bisca della Ruota d'Ottone",
        "zone": Z_SLUM,
        "role": R_SIN_GREED,
        "coords": (175, 275),
        "ambush": False,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 10,
        "sat_cost": 1,
        "corr_delta": 2.0,
        "tags": [4],
        "phases": make_phases(
            "PERDIZIONE — AVARIZIA: la grande Roulette europea d'ottone (0–36) gira senza sosta. Puntate alte generano Ricordi Operativi, ma attirano borseggiatori.",
            "Gli scommettitori puntano gli ultimi Oboli prima che la città esploda.",
            "La ruota gira anche sotto i colpi di mortaio: il banco non chiude mai.",
            "La pallina d'avorio salta su numeri che sembrano già decisi prima del lancio.",
        ),
    },
    {
        "id": "slum_spy_lodge",
        "name": "Loggia degli Spioni",
        "zone": Z_SLUM,
        "role": R_SIN_ENVY,
        "coords": (325, 275),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 15,
        "sat_cost": 1,
        "corr_delta": 3.0,
        "tags": [4, 5],
        "phases": make_phases(
            "PERDIZIONE — INVIDIA: dossier rubati, ricatti e sabotaggi contro i Patroni. Alta resa mnemonica, ma fa impennare l'Ostilità Aristocratica.",
            "La Loggia raccoglie prove sugli incendiari travestiti da Rivoluzionari.",
            "Informatori vendono codici delle caserme e piani di cattura dei Sicari.",
            "Le lettere cifrate riportano frasi che hai pensato solo pochi minuti fa.",
        ),
    },
    {
        "id": "slum_fume_flesh_court",
        "name": "Corte di Fumi e Carne",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (360, 195),
        "ambush": True,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Cortile saturo di vapori d'etere, grasso bollito e profumi marci. Terreno di caccia prediletto dagli estrattori clandestini.",
            "Clienti intontiti vengono trascinati nei vicoli laterali senza che nessuno intervenga.",
            "Barricate di botti dividono la corte dai focolai della Guerra Civile.",
            "La foschia d'etere resta sospesa a un metro da terra con taglio netto.",
        ),
    },
    {
        "id": "slum_rotten_velvet",
        "name": "Casa di Velluto Marcio",
        "zone": Z_SLUM,
        "role": R_SIN_LUST,
        "coords": (445, 195),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 18,
        "sat_cost": 1,
        "corr_delta": 5.0,
        "tags": [1, 2],
        "phases": make_phases(
            "PERDIZIONE — LUSSURIA: tende di velluto umido e corpi segnati da innesti. Intensa carica emotiva, ma alto rischio di ferite, infezioni e Corruzione.",
            "Tra le stanze si nascondono fuggitivi e mercenari in cerca di oblio carnale.",
            "Le porte restano aperte solo ai paganti armati; la disperazione rende gli incontri più feroci.",
            "Gli specchi incrinati rimandano corpi che non coincidono con chi ti sta accanto.",
        ),
    },
    {
        "id": "slum_scrap_mess",
        "name": "Mensa degli Scarti & Alambicchi",
        "zone": Z_SLUM,
        "role": R_SIN_GLUTTONY,
        "coords": (445, 275),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 12,
        "sat_cost": 1,
        "corr_delta": 3.0,
        "tags": [1],
        "phases": make_phases(
            "PERDIZIONE — GOLA: brodi d'organi, distillati grezzi e spezie chimiche. Genera ricordi viscerali ma carica pesantemente Stomaco e Fegato.",
            "Con la Serra avvelenata, gli alambicchi distillano sostanze ancora più tossiche.",
            "Le botti di liquore industriale bruciano facilmente tra gli scontri.",
            "Il sapore del brodo cambia a ogni cucchiaiata in un ricordo che non ti appartiene.",
        ),
    },
    {
        "id": "slum_ether_den",
        "name": "Fumeria d'Etere",
        "zone": Z_SLUM,
        "role": R_SIN_SLOTH,
        "coords": (360, 348),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 14,
        "sat_cost": 1,
        "corr_delta": 4.0,
        "tags": [3, 5],
        "phases": make_phases(
            "PERDIZIONE — ACCIDIA: bracieri d'etere pesante e brande sudicie. Carica i Polmoni, erode il Sense of Self e ti espone a estrazioni nel sonno.",
            "Molti disperati cercano qui il torpore per non pensare agli incendi. Gli Onirofagi predano i dormienti.",
            "Solo gli spiriti più esausti si sdraiano mentre la città brucia sopra le loro teste.",
            "Il fumo d'etere scivola verso il basso come acqua densa.",
        ),
    },
    {
        "id": "slum_scrap_alley",
        "name": "Vicolo degli Scarti",
        "zone": Z_SLUM,
        "role": R_NEUTRAL_WORLD,
        "coords": (140, 348),
        "ambush": True,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Vicolo fetido sotto la bocca dello Scarico di Servizio che scende dal Quartiere Alto. Punto di fuga e terra di predazione.",
            "Di notte dallo scarico piovono teli macchiati di sangue e fiale vuote provenienti da sopra.",
            "Passaggio d'emergenza usato da chi sfugge all'Ala Detenzione del Mattatoio.",
            "Lo scarico gocciola con un ritmo metronomico perfettamente costante.",
        ),
    },
    {
        "id": "slum_black_market",
        "name": "Mercato Nero",
        "zone": Z_SLUM,
        "role": R_MARKET_BLACK,
        "coords": (60, 348),
        "ambush": False,
        "papa_nero": True,
        "hidden": False,
        "one_way": False,
        "obol_cost": 0,
        "sat_cost": 0,
        "corr_delta": 0.0,
        "tags": [],
        "phases": make_phases(
            "Bancarelle coperte di teloni cerati: armi illegali amputatrici, sieri tossici, materiali chirurgici e innesti grezzi [BIO]/[NECRO]/[ONIRICO].",
            "I contrabbandieri offrono carichi rubati ai trasporti del Quartiere Alto senza fare domande.",
            "Armi pesanti e fiale d'assalto cambiano mano al doppio della velocità.",
            "I venditori espongono oggetti che portano già le tue impronte.",
        ),
    },
    {
        "id": "slum_illegal_clinic",
        "name": "Clinica Illegale",
        "zone": Z_SLUM,
        "role": R_CLINIC_ILLEGAL,
        "coords": (445, 348),
        "ambush": False,
        "papa_nero": False,
        "hidden": False,
        "one_way": False,
        "obol_cost": 15,
        "sat_cost": 0,
        "corr_delta": 5.0,
        "tags": [],
        "phases": make_phases(
            "Tavolo Chirurgico clandestino senza limiti morali: installa tutte le 6 tipologie d'innesto e asporta Cicatrici di Soglia a rischio collaterale.",
            "Il chirurgo clandestino lavora giorno e notte sui feriti dei Bassifondi con strumenti bolliti nell'alcol.",
            "Nessuna domanda sulla tua fazione: solo Oboli, carne e cinghie di cuoio.",
            "Le luci al neon ronzano fuori tempo mentre gli strumenti restano freddi come ghiaccio.",
        ),
    },
]

# Bidirectional edges (verified programmatically)
BIDIRECTIONAL_EDGES: List[Tuple[str, str]] = [
    # --- Zone 1: Midcity (20 nodes) ---
    ("mid_brass_customs", "mid_gaslamp_avenue"),
    ("mid_brass_customs", "mid_civic_library"),
    ("mid_brass_customs", "mid_chapel_oblivion"),
    ("mid_gaslamp_avenue", "mid_galleria_plaza"),
    ("mid_gaslamp_avenue", "mid_clerks_cafe"),
    ("mid_gaslamp_avenue", "mid_militia_post"),
    ("mid_civic_library", "mid_clerks_cafe"),
    ("mid_clerks_cafe", "mid_registry_office"),
    ("mid_registry_office", "mid_grey_tenements"),
    ("mid_grey_tenements", "mid_refuge"),
    ("mid_grey_tenements", "mid_steam_laundry"),
    ("mid_refuge", "mid_galleria_plaza"),
    ("mid_refuge", "mid_murky_chalice"),
    ("mid_galleria_plaza", "mid_elevator_terminal"),
    ("mid_galleria_plaza", "mid_district_stalls"),
    ("mid_chapel_oblivion", "mid_militia_post"),
    ("mid_militia_post", "mid_school_orphanage"),
    ("mid_militia_post", "mid_elevator_terminal"),
    ("mid_school_orphanage", "mid_funicular_station"),
    ("mid_elevator_terminal", "mid_funicular_station"),
    ("mid_elevator_terminal", "mid_repair_workshop"),
    ("mid_steam_laundry", "mid_murky_chalice"),
    ("mid_murky_chalice", "mid_district_stalls"),
    ("mid_murky_chalice", "mid_stone_garden"),
    ("mid_district_stalls", "mid_repair_workshop"),
    ("mid_district_stalls", "mid_pipe_descent"),
    ("mid_repair_workshop", "mid_conduit_bridge"),
    ("mid_stone_garden", "mid_pipe_descent"),
    ("mid_conduit_bridge", "mid_pipe_descent"),
    # --- Inter-zone Gates (Bidirectional) ---
    ("mid_brass_customs", "up_high_customs_plaza"),
    ("mid_pipe_descent", "slum_copper_underpass"),
    # --- Zone 2: Upper Quarter (20 nodes) ---
    ("up_high_customs_plaza", "up_marble_avenue"),
    ("up_marble_avenue", "up_balcony_terrace"),
    ("up_marble_avenue", "up_crystal_gallery"),
    ("up_marble_avenue", "up_private_villas"),
    ("up_balcony_terrace", "up_founders_mausoleum"),
    ("up_balcony_terrace", "up_normal_market"),
    ("up_founders_mausoleum", "up_oboli_bank"),
    ("up_oboli_bank", "up_normal_market"),
    ("up_oboli_bank", "up_hanging_gardens"),
    ("up_normal_market", "up_crystal_gallery"),
    ("up_normal_market", "up_opera_house"),
    ("up_crystal_gallery", "up_legal_clinic"),
    ("up_crystal_gallery", "up_patrons_salon"),
    ("up_legal_clinic", "up_private_villas"),
    ("up_legal_clinic", "up_marble_baths"),
    ("up_legal_clinic", "up_white_guard_barracks"),
    ("up_white_guard_barracks", "up_medical_academy"),
    ("up_hanging_gardens", "up_opera_house"),
    ("up_opera_house", "up_patrons_salon"),
    ("up_opera_house", "up_cathedral_light"),
    ("up_cathedral_light", "up_civic_council"),
    ("up_patrons_salon", "up_civic_council"),
    ("up_patrons_salon", "up_marble_baths"),
    ("up_civic_council", "up_memory_museum"),
    ("up_marble_baths", "up_memory_museum"),
    ("up_marble_baths", "up_medical_academy"),
    ("up_memory_museum", "up_secret_abattoir"),
    ("up_medical_academy", "up_secret_abattoir"),
    ("up_secret_abattoir", "up_service_drain"),
    # --- Zone 3: Slums (20 nodes) ---
    ("slum_copper_underpass", "slum_town_square"),
    ("slum_town_square", "slum_serpent_temple"),
    ("slum_town_square", "slum_community_greenhouse"),
    ("slum_town_square", "slum_gold_shadow_alley"),
    ("slum_serpent_temple", "slum_cemetery"),
    ("slum_serpent_temple", "slum_blood_alley"),
    ("slum_community_greenhouse", "slum_landfill"),
    ("slum_community_greenhouse", "slum_fume_flesh_court"),
    ("slum_blood_alley", "slum_iron_pit"),
    ("slum_blood_alley", "slum_blood_circle"),
    ("slum_blood_alley", "slum_gold_shadow_alley"),
    ("slum_iron_pit", "slum_blood_circle"),
    ("slum_blood_circle", "slum_scrap_alley"),
    ("slum_gold_shadow_alley", "slum_brass_wheel_den"),
    ("slum_gold_shadow_alley", "slum_spy_lodge"),
    ("slum_gold_shadow_alley", "slum_fume_flesh_court"),
    ("slum_fume_flesh_court", "slum_rotten_velvet"),
    ("slum_fume_flesh_court", "slum_scrap_mess"),
    ("slum_brass_wheel_den", "slum_scrap_alley"),
    ("slum_brass_wheel_den", "slum_sewers"),
    ("slum_spy_lodge", "slum_sewers"),
    ("slum_spy_lodge", "slum_ether_den"),
    ("slum_scrap_mess", "slum_ether_den"),
    ("slum_scrap_alley", "slum_black_market"),
    ("slum_scrap_alley", "slum_sewers"),
    ("slum_sewers", "slum_ether_den"),
    ("slum_ether_den", "slum_illegal_clinic"),
]

# Single strictly ONE-WAY escape edge (Upper Quarter Abattoir Drain -> Slums Scrap Alley)
ONE_WAY_EDGES: List[Tuple[str, str]] = [
    ("up_service_drain", "slum_scrap_alley"),
]


def build_adjacency() -> Dict[str, List[str]]:
    ids = {loc["id"] for loc in LOCATIONS}
    assert len(LOCATIONS) == 60, f"Expected 60 locations, got {len(LOCATIONS)}"
    assert len(ids) == 60, "Duplicate location IDs found!"
    adj: Dict[str, List[str]] = {lid: [] for lid in ids}
    for a, b in BIDIRECTIONAL_EDGES:
        assert a in ids and b in ids, f"Invalid edge ({a}, {b})"
        if b not in adj[a]:
            adj[a].append(b)
        if a not in adj[b]:
            adj[b].append(a)
    for a, b in ONE_WAY_EDGES:
        assert a in ids and b in ids, f"Invalid one-way edge ({a}, {b})"
        if b not in adj[a]:
            adj[a].append(b)
    # BFS connectivity check from mid_refuge
    visited = set()
    queue = ["mid_refuge"]
    while queue:
        cur = queue.pop(0)
        if cur in visited:
            continue
        visited.add(cur)
        for nxt in adj[cur]:
            if nxt not in visited:
                queue.append(nxt)
    assert len(visited) == 60, f"Graph disconnected! Visited {len(visited)}/60: missing {ids - visited}"
    return adj


def zone_subdir(zone: int) -> str:
    if zone == Z_MID:
        return "midcity"
    if zone == Z_UP:
        return "upper_quarter"
    return "slums"


def write_hub_locations() -> None:
    adj = build_adjacency()
    for loc in LOCATIONS:
        subdir = ROOT / "data" / "hub" / zone_subdir(loc["zone"])
        subdir.mkdir(parents=True, exist_ok=True)
        path = subdir / f"{loc['id']}.tres"
        conns = ", ".join(f'&"{c}"' for c in adj[loc["id"]])
        tags = ", ".join(str(t) for t in loc["tags"])
        phases_entries = ", ".join(
            f'{k}: "{escape_gd(v)}"' for k, v in sorted(loc["phases"].items())
        )
        x, y = loc["coords"]
        content = f"""[gd_resource type="Resource" script_class="HubLocationData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/hub_location_data.gd" id="1_hub"]

[resource]
script = ExtResource("1_hub")
location_id = &"{loc['id']}"
name_key = "{escape_gd(loc['name'])}"
zone = {loc['zone']}
role = {loc['role']}
connected_location_ids = Array[StringName]([{conns}])
map_coords = Vector2({x}, {y})
has_street_ambush_risk = {"true" if loc['ambush'] else "false"}
is_papa_nero_candidate = {"true" if loc['papa_nero'] else "false"}
is_hidden_until_discovered = {"true" if loc['hidden'] else "false"}
is_one_way_exit = {"true" if loc['one_way'] else "false"}
phase_descriptions = {{
{phases_entries}
}}
granted_tags = Array[int]([{tags}])
obol_cost = {loc['obol_cost']}
saturation_cost = {loc['sat_cost']}
corruption_delta = {loc['corr_delta']:.1f}
stress_recovery = 0.0
"""
        path.write_text(content, encoding="utf-8")
    print(f"Generated 60 HubLocationData .tres files (20 midcity, 20 upper_quarter, 20 slums).")


HUB_ENEMIES: List[Dict] = [
    {
        "id": "white_guard",
        "name": "Guardia Bianca della Dogana",
        "tier": 2,
        "role": "customs_enforcer",
        "band": 1,
        "bio": 0,
        "dist": 1,
        "obols": 28,
        "tag": 4,
        "yield": 12,
        "op_id": "op_enemy_white_guard",
        "hp": (22, 18, 18, 52, 16, 16),
        "armor": (1, 1, 1, 2, 1, 1),
        "intents": ([], ["SLASH", "SHOOT"], ["SLASH", "GRAB"], ["DEFEND"], ["DEFEND"], ["DEFEND"]),
        "grafts": ("graft_brass_diaphragm_eye", "graft_piston_stabilizers", "graft_piston_stabilizers", "graft_thermal_plates", "graft_piston_stabilizers", "graft_piston_stabilizers"),
    },
    {
        "id": "pit_brawler",
        "name": "Lottatore della Fossa",
        "tier": 1,
        "role": "pit_martial_artist",
        "band": 1,
        "bio": 0,
        "dist": 0,
        "obols": 22,
        "tag": 2,
        "yield": 10,
        "op_id": "op_enemy_pit_brawler",
        "hp": (16, 14, 14, 34, 13, 13),
        "armor": (0, 0, 0, 0, 0, 0),
        "intents": ([], ["SLASH", "GRAB"], ["SLASH"], ["DEFEND"], ["SLASH"], ["DEFEND"]),
        "grafts": ("graft_brass_diaphragm_eye", "graft_aberrant_muscle", "graft_aberrant_muscle", "graft_chitin_skin", "graft_aberrant_muscle", "graft_aberrant_muscle"),
    },
    {
        "id": "pit_iron_grappler",
        "name": "Lottatore d'Ottone della Fossa",
        "tier": 2,
        "role": "pit_martial_artist",
        "band": 1,
        "bio": 0,
        "dist": 0,
        "obols": 36,
        "tag": 2,
        "yield": 14,
        "op_id": "op_enemy_pit_grappler",
        "hp": (22, 20, 20, 48, 18, 18),
        "armor": (0, 1, 1, 1, 0, 0),
        "intents": ([], ["GRAB", "SLASH"], ["SLASH", "GRAB"], ["DEFEND"], ["SLASH"], ["DEFEND"]),
        "grafts": ("graft_brass_diaphragm_eye", "graft_piston_stabilizers", "graft_piston_stabilizers", "graft_thermal_plates", "graft_piston_stabilizers", "graft_piston_stabilizers"),
    },
    {
        "id": "pit_champion",
        "name": "Campione della Fossa di Ferro",
        "tier": 3,
        "role": "pit_champion",
        "band": 1,
        "bio": 0,
        "dist": 0,
        "obols": 60,
        "tag": 2,
        "yield": 18,
        "op_id": "op_enemy_pit_champion",
        "hp": (28, 24, 24, 64, 22, 22),
        "armor": (1, 1, 1, 2, 1, 1),
        "intents": ([], ["SLASH", "GRAB"], ["SLASH", "GRAB"], ["DEFEND"], ["SLASH"], ["SLASH"]),
        "grafts": ("graft_brass_diaphragm_eye", "graft_aberrant_muscle", "graft_aberrant_muscle", "graft_thermal_plates", "graft_piston_stabilizers", "graft_piston_stabilizers"),
    },
    {
        "id": "elite_captor",
        "name": "Sicario Catturatore dei Patroni",
        "tier": 2,
        "role": "non_lethal_captor",
        "band": 1,
        "bio": 0,
        "dist": 1,
        "obols": 35,
        "tag": 5,
        "yield": 14,
        "op_id": "op_enemy_elite_captor",
        "hp": (20, 18, 18, 46, 16, 16),
        "armor": (0, 1, 1, 1, 0, 0),
        "intents": ([], ["ETHER_SYRINGE", "GRAB"], ["STUN_BATON", "GRAB"], ["DEFEND"], ["DEFEND"], ["DEFEND"]),
        "grafts": ("graft_brass_diaphragm_eye", "graft_conductive_palm", "graft_conductive_palm", "graft_thermal_plates", "graft_piston_stabilizers", "graft_piston_stabilizers"),
    },
    {
        "id": "slum_predator",
        "name": "Predatore Estrattore dei Vicoli",
        "tier": 1,
        "role": "slum_extractor_predator",
        "band": 1,
        "bio": 0,
        "dist": 0,
        "obols": 18,
        "tag": 5,
        "yield": 11,
        "op_id": "op_enemy_slum_predator",
        "hp": (15, 13, 13, 30, 12, 12),
        "armor": (0, 0, 0, 0, 0, 0),
        "intents": ([], ["PREDATOR_EXTRACT", "SLASH"], ["GRAB", "SLASH"], ["DEFEND"], ["DEFEND"], ["DEFEND"]),
        "grafts": ("graft_vitrified_eye", "graft_bone_phalanges", "graft_bone_phalanges", "graft_chitin_skin", "graft_bone_phalanges", "graft_bone_phalanges"),
    },
]


def write_hub_enemies() -> None:
    out_dir = ROOT / "data" / "enemies" / "hub"
    out_dir.mkdir(parents=True, exist_ok=True)
    slot_names = [
        ("head", "Cranium", 0, -0.55, True),
        ("left_arm", "Left Arm", 1, -0.1, False),
        ("right_arm", "Right Arm", 2, -0.1, False),
        ("torso", "Torso", 3, 0.0, False),
        ("left_leg", "Left Leg", 4, -0.05, False),
        ("right_leg", "Right Leg", 5, -0.05, False),
    ]
    for e in HUB_ENEMIES:
        parts_txt = []
        sub_refs = []
        for idx, (skey, sname, snum, ev, brain) in enumerate(slot_names):
            intents = ", ".join(f'&"{it}"' for it in e["intents"][idx])
            sub_id = f"Part_{skey}"
            sub_refs.append(f'SubResource("{sub_id}")')
            parts_txt.append(f"""[sub_resource type="Resource" id="{sub_id}"]
script = ExtResource("2_part")
part_id = &"{e['id']}_{skey}"
name_key = "{sname}"
slot = {snum}
max_hp = {e['hp'][idx]}
armor = {e['armor'][idx]}
evasion_penalty = {ev}
is_brain_housing = {"true" if brain else "false"}
weak_resonance_tag = -1
available_intents = Array[StringName]([{intents}])
is_destroyed = false
clean_excision_graft_id = &"{e['grafts'][idx]}"
damaged_material_id = &"mat_brass_alloy"
""")
        content = f"""[gd_resource type="Resource" script_class="EnemyData" load_steps=9 format=3]

[ext_resource type="Script" path="res://src/data/enemy_data.gd" id="1_enemy"]
[ext_resource type="Script" path="res://src/data/anatomical_part_data.gd" id="2_part"]

{"".join(parts_txt)}
[resource]
script = ExtResource("1_enemy")
enemy_id = &"{e['id']}"
name_key = "{escape_gd(e['name'])}"
enemy_tier = {e['tier']}
archetype_role = &"{e['role']}"
preferred_extraction_band = {e['band']}
biology_state = {e['bio']}
parts = Array[ExtResource("2_part")]([{", ".join(sub_refs)}])
base_distance = {e['dist']}
obol_reward = {e['obols']}
exo_memory_tag = {e['tag']}
exo_memory_yield = {e['yield']}
is_boss = false
boss_condition_drop_id = &""
operational_memory_id = &"{e['op_id']}"
"""
        (out_dir / f"{e['id']}.tres").write_text(content, encoding="utf-8")
    print(f"Generated {len(HUB_ENEMIES)} Hub EnemyData .tres files in data/enemies/hub/.")


if __name__ == "__main__":
    write_hub_locations()
    write_hub_enemies()
