#!/usr/bin/env python3
"""
Deterministic SSOT Database Generator for Progetto Dimenticanza (Phase 2.5 -> Godot 4.8 .tres).
Parses the 6 locked master catalogs in docs/design/CATALOG_*.md and emits 100% typed,
cross-referenced Godot 4.8 .tres resources under data/.
"""

from pathlib import Path
import re
import unicodedata

ROOT = Path(__file__).resolve().parent.parent
DESIGN = ROOT / "docs" / "design"
DATA = ROOT / "data"

# Enum mirrors matching src/data/game_enums.gd & body_modification_data.gd
RESONANCE_TAG = {"SPACE": 0, "AFFECTION": 1, "PASSION": 2, "TIME": 3, "KNOWLEDGE": 4, "VOID": 5}
MACRO_SCHOOL = {
    "BIOKINESIS": 0,
    "ATMOKINESIS": 1,
    "SPACEKINESIS": 2,
    "CHRONOKINESIS": 3,
    "MATERIOKINESIS": 4,
    "VOIDKINESIS": 5,
}
SCHOOL_TO_TAG = {0: 1, 1: 2, 2: 0, 3: 3, 4: 4, 5: 5}
SCHOOL_SLUG = {
    0: "biokinesis",
    1: "atmokinesis",
    2: "spacekinesis",
    3: "chronokinesis",
    4: "materiokinesis",
    5: "voidkinesis",
}
SCHOOL_LABEL = {
    0: "Biokinesis",
    1: "Atmokinesis",
    2: "Spacekinesis",
    3: "Chronokinesis",
    4: "Materiokinesis",
    5: "Voidkinesis",
}
EXTRACTION_BAND = {
    "NONE": 0,
    "BETA_GAMMA": 1,
    "THETA_DELTA": 2,
    "POST_MORTEM": 3,
    "LIMBIC_PREVERBAL": 4,
}
GRAFT_TYPE = {
    "BIO": 0,
    "NECRO": 1,
    "CYBER": 2,
    "SINAPTICO": 3,
    "SYNAPTIC": 3,
    "ONIRICO": 4,
    "ONEIRIC": 4,
    "COSMICO": 5,
    "COSMIC": 5,
}
BODY_LAYER = {"SKIN": 0, "MUSCLES": 1, "ORGANS": 2, "BONES": 3, "NERVOUS_SNP": 4, "NERVOUS_SNC": 5}
LOBE_TYPE = {
    "FRONTAL": 0,
    "TEMPORAL": 1,
    "PARIETAL": 2,
    "OCCIPITAL": 3,
    "LIMBIC": 4,
    "CEREBELLUM_BRAINSTEM": 5,
}
SLOT_ENUM = {"HEAD": 0, "LEFT_ARM": 1, "RIGHT_ARM": 2, "TORSO": 3, "LEFT_LEG": 4, "RIGHT_LEG": 5}
DIST_ENUM = {"MELEE": 0, "MID": 1, "FAR": 2}
BIO_STATE = {
    "AWAKE_HUMAN": 0,
    "SLEEPING_OR_COMA_HUMAN": 1,
    "FRESH_CORPSE": 2,
    "ANIMAL": 3,
    "AUTOMATON_NON_SENTIENT": 4,
}


def slugify(text: str) -> str:
    norm = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode("ascii")
    norm = norm.lower().replace("'", "_").replace("-", "_").replace("/", "_")
    norm = re.sub(r"[^a-z0-9_]+", "_", norm)
    norm = re.sub(r"_+", "_", norm).strip("_")
    return norm


def esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ").strip()


def gd_strname_array(items: list[str]) -> str:
    if not items:
        return "Array[StringName]([])"
    inner = ", ".join(f'&"{esc(x)}"' for x in items)
    return f"Array[StringName]([{inner}])"


def gd_int_array(items: list[int], enum_type: str = "") -> str:
    inner = ", ".join(str(x) for x in items)
    if enum_type:
        return f"Array[{enum_type}]([{inner}])"
    return f"[{inner}]"


def write_text(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def band_from_italian(text: str) -> int:
    t = text.lower()
    if "necr" in t:
        return EXTRACTION_BAND["POST_MORTEM"]
    if "onir" in t:
        return EXTRACTION_BAND["THETA_DELTA"]
    if "telep" in t:
        return EXTRACTION_BAND["BETA_GAMMA"]
    if "druid" in t:
        return EXTRACTION_BAND["LIMBIC_PREVERBAL"]
    return EXTRACTION_BAND["NONE"]


# ==============================================================================
# 1. KINESIS (6 Schools + 138 Spells + 90 Specializations)
# ==============================================================================
# Canonical world_tags per school (matching all 36 WorldInteractable archetypes!)
SCHOOL_WORLD_TAGS = {
    0: ["suture_flesh", "analyze_blood", "squeeze_vent", "bio_scanner", "blood_lure", "seal_spores"],
    1: ["power_circuit", "clear_spores", "breach_wall", "freeze_acid", "cool_valve", "ignite_lamp"],
    2: ["pull_distant", "cut_metal", "press_plate", "drop_rigging", "lift_debris", "bridge_chasm"],
    3: ["corrode_lock", "halt_trap", "freeze_corpse", "slow_patrol", "rewind_trap", "appraise_container"],
    4: ["pick_lock", "shatter_case", "weld_door", "repair_valve", "hack_console", "acid_dissolve"],
    5: ["reveal_void", "silence_zone", "extinguish_light", "erase_suspicion", "dispel_seal", "void_mirror"],
}


def infer_world_tags(school_idx: int, world_desc: str, fallback_idx: int) -> list[str]:
    explicit = re.findall(r"`([a-z0-9_]+)`", world_desc)
    tags: list[str] = [t for t in explicit if "_" in t]
    d = world_desc.lower()
    keyword_map = [
        ("ricuce", "suture_flesh"), ("membran", "suture_flesh"), ("sangue", "analyze_blood"),
        ("condott", "squeeze_vent"), ("scanner", "bio_scanner"), ("biometr", "bio_scanner"),
        ("esche", "blood_lure"), ("miceli", "seal_spores"), ("sigilla fessur", "seal_spores"),
        ("quadri elettr", "power_circuit"), ("generator", "power_circuit"), ("terminali", "power_circuit"),
        ("spore", "clear_spores"), ("pareti crepate", "breach_wall"), ("sfonda", "breach_wall"),
        ("congela", "freeze_acid"), ("pozze", "freeze_acid"), ("valvole roventi", "cool_valve"),
        ("lampade", "ignite_lamp"), ("fotofob", "ignite_lamp"),
        ("grate", "pull_distant"), ("attira chiavi", "pull_distant"), ("recide catene", "cut_metal"),
        ("pedane", "press_plate"), ("gabbie", "drop_rigging"), ("impalcature", "drop_rigging"),
        ("macerie", "lift_debris"), ("saracinesche", "lift_debris"), ("baratri", "bridge_chasm"),
        ("marcir", "corrode_lock"), ("ventole", "halt_trap"), ("trappole sincronizz", "halt_trap"),
        ("cadavere", "freeze_corpse"), ("cadaveri", "freeze_corpse"), ("pattugli", "slow_patrol"),
        ("riavvolge", "rewind_trap"), ("buono", "appraise_container"),
        ("serrature", "pick_lock"), ("scassina", "pick_lock"), ("teche", "shatter_case"),
        ("salda porte", "weld_door"), ("ripara valvole", "repair_valve"), ("leve", "repair_valve"),
        ("console", "hack_console"), ("ascensori", "hack_console"), ("corrode lucchetti", "acid_dissolve"),
        ("pareti finte", "acid_dissolve"),
        ("porte inesistenti", "reveal_void"), ("segreti", "reveal_void"), ("azzera rumore", "silence_zone"),
        ("silenzio", "silence_zone"), ("spegne", "extinguish_light"), ("luci", "extinguish_light"),
        ("cattive differite", "erase_suspicion"), ("memoria breve", "erase_suspicion"),
        ("ostilità", "erase_suspicion"), ("sigilli esoterici", "dispel_seal"), ("campi psichici", "dispel_seal"),
        ("falso vuoto", "void_mirror"), ("specchi", "void_mirror"),
    ]
    for kw, tag in keyword_map:
        if kw in d and tag not in tags:
            tags.append(tag)
    if not tags:
        school_pool = SCHOOL_WORLD_TAGS[school_idx]
        tags.append(school_pool[fallback_idx % len(school_pool)])
    return tags


def generate_kinesis() -> dict:
    text = (DESIGN / "CATALOG_KINESIS.md").read_text(encoding="utf-8")
    lines = text.splitlines()

    spells_by_school: dict[int, dict[str, list[str]]] = {
        s: {"base": [], "path": [], "spec": []} for s in range(6)
    }
    specs_by_school: dict[int, list[str]] = {s: [] for s in range(6)}
    all_world_tags: set[str] = set()
    total_spells = 0
    total_specs = 0

    current_section = ""
    current_school = 0
    school_map_num = {"1": 0, "2": 1, "3": 2, "4": 3, "5": 4, "6": 5}

    # Ensure each school's 6 canonical world_tags are explicitly covered across its spells
    school_tag_cursor = {s: 0 for s in range(6)}

    for raw_line in lines:
        line = raw_line.strip()
        if line.startswith("## 1."):
            current_section = "BASE"
            continue
        if line.startswith("## 2."):
            current_section = "PATH"
            continue
        if line.startswith("## 3."):
            current_section = "SPEC"
            continue

        m_sub = re.match(r"^###\s+[123]\.([1-6])\s+", line)
        if m_sub:
            current_school = school_map_num[m_sub.group(1)]
            continue

        # 1. Base Spells (18) — markdown table rows
        if current_section == "BASE" and line.startswith("| **"):
            parts = [p.strip() for p in line.strip("|").split("|")]
            if len(parts) >= 4:
                raw_name = re.sub(r"\*+", "", parts[0]).strip()
                clean_name = re.sub(r"\s*\([^)]*\)", "", raw_name).strip()
                ap = int(parts[1])
                combat_desc = parts[2]
                world_desc = parts[3]
                spell_id = f"spell_{SCHOOL_SLUG[current_school]}_base_{slugify(clean_name)}"
                wtags = infer_world_tags(current_school, world_desc, school_tag_cursor[current_school])
                # Guarantee primary base spell carries canonical tags for this school
                canonical = SCHOOL_WORLD_TAGS[current_school][school_tag_cursor[current_school] % 6]
                if canonical not in wtags:
                    wtags.append(canonical)
                school_tag_cursor[current_school] += 1
                all_world_tags.update(wtags)

                _write_spell_tres(
                    spell_id, clean_name, f"{combat_desc} | Out of combat: {world_desc}",
                    current_school, 0, 0, "", ap, combat_desc, world_desc, wtags
                )
                spells_by_school[current_school]["base"].append(spell_id)
                total_spells += 1

        # 2. Extraction Path Spells (30) — bullet rows
        elif current_section == "PATH" and line.startswith("* **"):
            # * **Necromante (Ematocineta) — Pressione Arteriosa (1 AP):** Combat | World
            m = re.match(r"^\*\s+\*\*(.+?)\s+—\s+(.+?)\s+\(([12])\s+AP\):\*\*\s+(.+?)\s*\|\s*(.+)$", line)
            if m:
                band_info, spell_name, ap_str, combat_desc, world_desc = m.groups()
                band_val = band_from_italian(band_info)
                ap = int(ap_str)
                spell_id = f"spell_{SCHOOL_SLUG[current_school]}_path_{slugify(spell_name)}"
                wtags = infer_world_tags(current_school, world_desc, school_tag_cursor[current_school])
                canonical = SCHOOL_WORLD_TAGS[current_school][school_tag_cursor[current_school] % 6]
                if canonical not in wtags:
                    wtags.append(canonical)
                school_tag_cursor[current_school] += 1
                all_world_tags.update(wtags)

                _write_spell_tres(
                    spell_id, spell_name.strip(), f"{combat_desc} | Out of combat: {world_desc}",
                    current_school, 1, band_val, "", ap, combat_desc, world_desc, wtags
                )
                spells_by_school[current_school]["path"].append(spell_id)
                total_spells += 1

        # 3. Specializations (90) + Signature Spells (90) — numbered rows
        elif current_section == "SPEC" and re.match(r"^\d+\.\s+\*\*", line):
            m = re.match(
                r"^\d+\.\s+\*\*(.+?)\s+\((.+?)\):\*\*\s+\*Passiva:\*\s+(.+?)\s+\|\s+\*Firma:\*\s+\*\*(.+?)\s+\(([12])\s+AP\)\*\*\s+—\s+(.+?)\s*/\s*(.+)$",
                line,
            )
            if m:
                spec_name, band_meta, passive_desc, sig_name, ap_str, combat_desc, world_desc = m.groups()
                band_val = band_from_italian(band_meta)
                is_pure = "pura" in band_meta.lower()
                ap = int(ap_str)
                spec_id = f"spec_{SCHOOL_SLUG[current_school]}_{slugify(spec_name)}"
                sig_id = f"spell_{SCHOOL_SLUG[current_school]}_sig_{slugify(sig_name)}"
                wtags = infer_world_tags(current_school, world_desc, school_tag_cursor[current_school])
                school_tag_cursor[current_school] += 1
                all_world_tags.update(wtags)

                _write_spell_tres(
                    sig_id, sig_name.strip(), f"{combat_desc} | Out of combat: {world_desc}",
                    current_school, 2, band_val, spec_id, ap, combat_desc, world_desc, wtags
                )
                _write_spec_tres(
                    spec_id, spec_name.strip(), current_school, band_val, is_pure,
                    f"passive_{slugify(spec_name)}", passive_desc.strip(), sig_id
                )
                spells_by_school[current_school]["spec"].append(sig_id)
                specs_by_school[current_school].append(spec_id)
                total_spells += 1
                total_specs += 1

    # Write the 6 Macro-School KinesisData .tres resources
    for s_idx in range(6):
        _write_school_tres(
            s_idx,
            spells_by_school[s_idx]["base"],
            spells_by_school[s_idx]["path"],
            specs_by_school[s_idx],
        )

    return {
        "schools": 6,
        "spells": total_spells,
        "specializations": total_specs,
        "world_tags": sorted(all_world_tags),
    }


def _write_spell_tres(
    spell_id: str,
    name: str,
    desc: str,
    school_idx: int,
    tier_idx: int,
    band_idx: int,
    spec_id: str,
    ap_cost: int,
    combat_desc: str,
    world_desc: str,
    world_tags: list[str],
) -> None:
    cd = combat_desc.lower()
    is_sure = "sure-hit" in cd
    is_cleave = "2 arti" in cd or "entrambe le" in cd or "multi-arto" in cd
    applies_bleed = "emorrag" in cd or "sanguin" in cd
    can_incin = "inceneris" in cd
    heals = 16 if ("cura" in cd or "drena vital" in cd or "rigenera" in cd) else 0
    armor = 4 if ("riduzione danni" in cd or "scudo" in cd or "guardia" in cd and "spezza" not in cd) else 0
    requires_target = not (heals > 0 and "danno" not in cd and "arto" not in cd and "nemico" not in cd)
    if any(k in cd for k in ["su di sé", "forma lupo", "immunità", "devia colpi", "patina metallica", "ritorno all'ancora"]):
        requires_target = False
    base_dmg = 0 if not requires_target else (12 + tier_idx * 4 + (5 if ap_cost == 2 else 0))
    sever_mult = 1.65 if any(k in cd for k in ["amputaz", "recisione", "trancia", "mutilaz"]) else (1.25 if ap_cost == 2 else 1.0)
    cor_cost = 4.0 if ("corruzione" in cd or school_idx == 5) else 0.0
    buf_cost = 6 if ap_cost == 1 else 10
    req_lobe = school_idx % 6

    content = f"""[gd_resource type="Resource" script_class="KinesisSpellData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/kinesis_spell_data.gd" id="1_ks"]

[resource]
script = ExtResource("1_ks")
spell_id = &"{esc(spell_id)}"
name_key = "{esc(name)}"
description_key = "{esc(desc)}"
macro_school = {school_idx}
spell_tier = {tier_idx}
required_band = {band_idx}
specialization_id = &"{esc(spec_id)}"
required_lobe = {req_lobe}
ap_cost = {ap_cost}
buffer_cost = {buf_cost}
corruption_cost = {cor_cost}
base_damage = {base_dmg}
sever_multiplier = {sever_mult}
base_accuracy = 0.9
is_sure_hit = {"true" if is_sure else "false"}
is_multi_part_cleave = {"true" if is_cleave else "false"}
applies_bleed = {"true" if applies_bleed else "false"}
heals_self = {heals}
self_armor_bonus = {armor}
can_incinerate_corpse = {"true" if can_incin else "false"}
requires_target = {"true" if requires_target else "false"}
world_tags = {gd_strname_array(world_tags)}
world_use_description_key = "{esc(world_desc)}"
rank_3_tactical_modifier_key = "RANK3_MASTERY_{esc(spell_id.upper())}"
rank_3_sure_hit_on_wounded = true
rank_3_silent_world_use = true
"""
    write_text(DATA / "kinesis" / "spells" / f"{spell_id}.tres", content)


def _write_spec_tres(
    spec_id: str,
    name: str,
    school_idx: int,
    band_idx: int,
    is_pure: bool,
    passive_id: str,
    passive_desc: str,
    sig_spell_id: str,
) -> None:
    content = f"""[gd_resource type="Resource" script_class="SpecializationData" load_steps=3 format=3]

[ext_resource type="Script" path="res://src/data/specialization_data.gd" id="1_sd"]
[ext_resource type="Resource" path="res://data/kinesis/spells/{sig_spell_id}.tres" id="2_sp"]

[resource]
script = ExtResource("1_sd")
spec_id = &"{esc(spec_id)}"
name_key = "{esc(name)}"
macro_school = {school_idx}
extraction_band = {band_idx}
is_pure_path = {"true" if is_pure else "false"}
passive_id = &"{esc(passive_id)}"
passive_description_key = "{esc(passive_desc)}"
signature_spell = ExtResource("2_sp")
"""
    write_text(DATA / "kinesis" / "specializations" / f"{spec_id}.tres", content)


def _write_school_tres(
    school_idx: int,
    base_ids: list[str],
    path_ids: list[str],
    spec_ids: list[str],
) -> None:
    ext_lines = [
        '[ext_resource type="Script" path="res://src/data/kinesis_data.gd" id="1_kd"]',
        '[ext_resource type="Script" path="res://src/data/kinesis_spell_data.gd" id="2_ks"]',
        '[ext_resource type="Script" path="res://src/data/specialization_data.gd" id="3_sd"]',
    ]
    next_id = 4
    base_refs = []
    for bid in base_ids:
        ext_lines.append(f'[ext_resource type="Resource" path="res://data/kinesis/spells/{bid}.tres" id="{next_id}_b"]')
        base_refs.append(f'ExtResource("{next_id}_b")')
        next_id += 1
    path_refs = []
    for pid in path_ids:
        ext_lines.append(f'[ext_resource type="Resource" path="res://data/kinesis/spells/{pid}.tres" id="{next_id}_p"]')
        path_refs.append(f'ExtResource("{next_id}_p")')
        next_id += 1
    spec_refs = []
    for spid in spec_ids:
        ext_lines.append(f'[ext_resource type="Resource" path="res://data/kinesis/specializations/{spid}.tres" id="{next_id}_s"]')
        spec_refs.append(f'ExtResource("{next_id}_s")')
        next_id += 1

    slug = SCHOOL_SLUG[school_idx]
    load_steps = len(ext_lines) + 1
    content = f"""[gd_resource type="Resource" script_class="KinesisData" load_steps={load_steps} format=3]

""" + "\n".join(ext_lines) + f"""

[resource]
script = ExtResource("1_kd")
kinesis_id = &"school_{slug}"
name_key = "{SCHOOL_LABEL[school_idx]}"
description_key = "Macro-Scuola {SCHOOL_LABEL[school_idx]} (CATALOG_KINESIS.md)"
macro_school = {school_idx}
resonance_tag = {SCHOOL_TO_TAG[school_idx]}
ap_cost_minor = 1
ap_cost_heavy = 2
buffer_cost = 8
base_damage = 14
spells = Array[ExtResource("2_ks")]([{", ".join(base_refs)}])
extraction_path_spells = Array[ExtResource("2_ks")]([{", ".join(path_refs)}])
specializations = Array[ExtResource("3_sd")]([{", ".join(spec_refs)}])
"""
    write_text(DATA / "kinesis" / "schools" / f"school_{slug}.tres", content)


# ==============================================================================
# 2. GRAFTS (Complete CATALOG_ANATOMY_GRAFTS.md)
# ==============================================================================
# Canonical ID overrides matching Origin Option-A & Enemy Clean Excision references
GRAFT_ID_OVERRIDES = {
    "falangi d'osso affilato": "graft_bone_phalanges",
    "bulbo vetrificato d'obitorio": "graft_vitrified_eye",
    "iride di mercurio liquido": "graft_mercury_iris",
    "cornea a filamenti d'argento": "graft_silver_cornea",
    "mucosa segugio": "graft_hound_mucosa",
    "ottica a diaframma d'ottone": "graft_brass_diaphragm_eye",
    "placche chitino-cheratiniche": "graft_chitin_skin",
    "pelle conciata d'obitorio": "graft_tanned_morgue_skin",
    "piastre termoisolanti a valvola": "graft_thermal_plates",
    "incisivi da roditore continuo": "graft_rodent_incisors",
    "tendini digitigradi": "graft_digitigrade_tendons",
    "alveoli fibrosi anti-spore": "graft_fibrous_alveoli",
    "mano chirurgica a giunti": "graft_surgical_joint_hand",
    "polmoni cauterizzati a formalina": "graft_formalin_lungs",
    "ricevitore acustico a filo": "graft_acoustic_receiver",
    "guanto-morsa pneumatico": "graft_pneumatic_vise_glove",
    "cuore bovino ipertrofico": "graft_bovine_heart",
    "lingua bicefala sussurrante": "graft_bicephalous_tongue",
    "zanna di pipistrello vampiro": "graft_vampire_bat_fang",
    "stabilizzatori a pistone d'ottone": "graft_piston_stabilizers",
    "retina predittiva": "graft_predictive_retina",
    "mano sfasata": "graft_phased_hand",
    "ossa fossili calcificate": "graft_fossil_bones",
    "massa muscolare aberrante": "graft_aberrant_muscle",
    "scheletro reticolare in acciaio": "graft_reticular_steel_skeleton",
    "palmo conduttore bioelettrico": "graft_conductive_palm",
    "alambicco d'etere": "graft_ether_alembic",
    "zanna del rasoio di occam": "graft_occams_razor_fang",
    "specchio della caverna": "graft_cave_mirror_eye",
    "occhio di heisenberg": "graft_heisenberg_eye",
    "demone di maxwell": "graft_maxwell_demon_heart",
    "struttura dissipativa di prigogine": "graft_prigogine_liver",
    "biblioteca di babele": "graft_babel_cortex",
    "ossa di penrose": "graft_penrose_bones",
    "ancora propriocettiva": "graft_proprioceptive_anchor",
}


def parse_graft_costs(desc: str) -> tuple[float, float, float, float]:
    cor = 0.0
    diss = 0.0
    instab = 0.0
    self_e = 0.0
    m = re.search(r"\+(\d+(?:\.\d+)?)\s*Cor", desc)
    if m:
        cor = float(m.group(1))
    m = re.search(r"\+(\d+(?:\.\d+)?)\s*Diss", desc)
    if m:
        diss = float(m.group(1))
    if "+Instab" in desc:
        instab = 0.10
    m = re.search(r"-(\d+(?:\.\d+)?)%\s*Self", desc)
    if m:
        self_e = float(m.group(1))
    return cor, diss, instab, self_e


def generate_grafts() -> dict[str, Path]:
    text = (DESIGN / "CATALOG_ANATOMY_GRAFTS.md").read_text(encoding="utf-8")
    graft_registry: dict[str, Path] = {}

    # Context state while scanning markdown
    layer = BODY_LAYER["SKIN"]
    slot_id = "epidermis"
    sub_region = ""
    is_regional = False
    is_full = False
    target_lobe = -1

    heading_map = {
        "1.1": (BODY_LAYER["SKIN"], "epidermis", "", True, True, -1),
        "1.2": (BODY_LAYER["SKIN"], "left_eye", "face", False, False, -1),
        "1.3": (BODY_LAYER["SKIN"], "left_ear", "face", False, False, -1),
        "1.4": (BODY_LAYER["SKIN"], "nose", "face", False, False, -1),
        "1.5": (BODY_LAYER["SKIN"], "tongue", "face", False, False, -1),
        "1.6": (BODY_LAYER["SKIN"], "tooth_left_canine", "face", False, False, -1),
        "1.7": (BODY_LAYER["SKIN"], "teeth_upper_arch", "face", False, False, -1),
        "2.1": (BODY_LAYER["SKIN"], "right_hand", "hands", False, False, -1),
        "2.2": (BODY_LAYER["SKIN"], "left_foot", "feet", False, False, -1),
        "2.3": (BODY_LAYER["MUSCLES"], "upper_musculature", "", True, True, -1),
        "2.4": (BODY_LAYER["BONES"], "spine", "", True, True, -1),
        "4.1": (BODY_LAYER["NERVOUS_SNP"], "peripheral_reflexes", "", True, True, -1),
        "4.2": (BODY_LAYER["NERVOUS_SNC"], "cortex_frontal", "cortex", False, False, 0),
    }

    organ_map = {
        "heart": "heart", "lungs": "lungs", "liver": "liver",
        "stomach": "stomach", "intestines": "intestine", "thyroid": "thyroid",
    }
    lobe_line_map = {
        "Frontale": (0, "cortex_frontal"),
        "Temporale": (1, "cortex_temporal"),
        "Parietale": (2, "cortex_parietal"),
        "Occipitale": (3, "cortex_occipital"),
        "Limbico": (4, "cortex_limbic"),
        "Cervelletto & Tronco": (5, "cortex_cerebellum_brainstem"),
    }

    for raw_line in text.splitlines():
        line = raw_line.strip()
        m_h = re.match(r"^###\s+(\d+\.\d+)\s+", line)
        if m_h and m_h.group(1) in heading_map:
            layer, slot_id, sub_region, is_regional, is_full, target_lobe = heading_map[m_h.group(1)]
            continue

        # Organ header: * **Cuore (`heart`):**
        m_org = re.match(r"^\*\s+\*\*[^(`]+\(`([a-z]+)`\):\*\*", line)
        if m_org and m_org.group(1) in organ_map:
            layer = BODY_LAYER["ORGANS"]
            slot_id = organ_map[m_org.group(1)]
            sub_region = ""
            is_regional = False
            is_full = False
            target_lobe = -1
            continue

        # Section 4.2 Cortical Lobe lines: * **Frontale:** `[BIO]` *A* / *B* · `[NECRO]` ...
        if layer == BODY_LAYER["NERVOUS_SNC"] and line.startswith("* **"):
            for l_it, (l_enum, l_slot) in lobe_line_map.items():
                if line.startswith(f"* **{l_it}:**"):
                    body = line.split(":**", 1)[1]
                    # Split by `[TYPE]`
                    chunks = re.split(r"`\[(BIO|NECRO|CYBER|SINAPTICO|ONIRICO|COSMICO)\]`", body)
                    for i in range(1, len(chunks), 2):
                        gtype_key = chunks[i]
                        gtype_val = GRAFT_TYPE[gtype_key]
                        segment_txt = chunks[i + 1].split("·")[0].strip()
                        # Extract names in *...* or **...**
                        names = re.findall(r"\*\*([^*]+)\*\*|\*([^*]+)\*", segment_txt)
                        for n_pair in names:
                            g_name = (n_pair[0] or n_pair[1]).strip()
                            if not g_name:
                                continue
                            gid = GRAFT_ID_OVERRIDES.get(g_name.lower(), f"graft_{l_slot}_{slugify(g_name)}")
                            cor, diss, instab, self_e = parse_graft_costs(segment_txt)
                            if gtype_val == GRAFT_TYPE["COSMIC"] and cor == 0.0:
                                cor, instab = 12.0, 0.10
                            elif gtype_val == GRAFT_TYPE["CYBER"] and diss == 0.0:
                                diss = 8.0
                            elif cor == 0.0 and diss == 0.0:
                                cor = 6.0
                            ptags = ["proprioceptive_anchor"] if "propriocettiva" in g_name.lower() else []
                            path = _write_graft_tres(
                                gid, g_name, segment_txt, gtype_val, BODY_LAYER["NERVOUS_SNC"],
                                l_slot, "cortex", False, False, l_enum, cor, diss, instab, self_e, ptags
                            )
                            graft_registry[gid] = path
                    break
            continue

        # Standard bullet graft lines: * **`[BIO]`:** *Name* (desc) | *Name2* (desc)
        # or indented organ lines: * `[BIO]`: *Name* (desc) | ...
        m_gt = re.match(r"^\*\s+(?:\*\*)?`\[(BIO|NECRO|CYBER|SINAPTICO|ONIRICO|COSMICO)\]`(?::\*\*|:\s*|\*\*:)\s*(.+)$", line)
        if m_gt:
            gtype_key, rest = m_gt.groups()
            gtype_val = GRAFT_TYPE[gtype_key]
            entries = [e.strip() for e in rest.split("|")]
            for entry in entries:
                m_e = re.match(r"^\*([^*]+)\*\s*\((.+)\)\.?\s*$", entry)
                if not m_e:
                    continue
                g_name = m_e.group(1).strip()
                g_desc = m_e.group(2).strip()
                gid = GRAFT_ID_OVERRIDES.get(g_name.lower(), f"graft_{slot_id}_{slugify(g_name)}")
                # Handle override slots for starter eye/hand grafts
                eff_slot = slot_id
                if gid == "graft_brass_diaphragm_eye":
                    eff_slot = "right_eye"
                cor, diss, instab, self_e = parse_graft_costs(g_desc)
                if cor == 0.0 and diss == 0.0:
                    if gtype_val == GRAFT_TYPE["CYBER"]:
                        diss = 7.0
                    elif gtype_val == GRAFT_TYPE["COSMIC"]:
                        cor, instab = 12.0, 0.10
                    else:
                        cor = 6.0
                path = _write_graft_tres(
                    gid, g_name, g_desc, gtype_val, layer, eff_slot, sub_region,
                    is_regional, is_full, target_lobe, cor, diss, instab, self_e, []
                )
                graft_registry[gid] = path

    return graft_registry


def _write_graft_tres(
    gid: str,
    name: str,
    desc: str,
    gtype_val: int,
    layer: int,
    slot_id: str,
    sub_region: str,
    is_regional: bool,
    is_full: bool,
    target_lobe: int,
    cor: float,
    diss: float,
    instab: float,
    self_e: float,
    passive_tags: list[str],
) -> Path:
    hp_m = re.search(r"\+(\d+)\s*(?:Max\s*)?HP", desc, re.IGNORECASE)
    hp_b = int(hp_m.group(1)) if hp_m else 0
    dr_m = re.search(r"\+(\d+)\s*DR", desc)
    dr_b = int(dr_m.group(1)) if dr_m else 0
    acc_m = re.search(r"\+(\d+)%\s*mira", desc, re.IGNORECASE)
    acc_b = round(int(acc_m.group(1)) / 100.0, 2) if acc_m else 0.0
    eva_m = re.search(r"\+(\d+)%\s*schivata", desc, re.IGNORECASE)
    eva_b = round(int(eva_m.group(1)) / 100.0, 2) if eva_m else 0.0
    sev_m = re.search(r"\+(\d+\.\d+)\s*Sever", desc)
    sev_b = float(sev_m.group(1)) if sev_m else (0.10 if "recisione" in desc.lower() or "amputaz" in desc.lower() else 0.0)
    tier = 4 if gtype_val == GRAFT_TYPE["COSMIC"] else (2 if (hp_b >= 16 or dr_b >= 2 or cor >= 9.0 or diss >= 10.0) else 1)

    content = f"""[gd_resource type="Resource" script_class="BodyModificationData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/body_modification_data.gd" id="1_bm"]

[resource]
script = ExtResource("1_bm")
mod_id = &"{esc(gid)}"
name_key = "{esc(name)}"
description_key = "{esc(desc)}"
graft_type = {gtype_val}
is_baseline_human = false
layer = {layer}
sub_region = &"{esc(sub_region)}"
slot_id = &"{esc(slot_id)}"
is_regional_capable = {"true" if is_regional else "false"}
is_full_layer = {"true" if is_full else "false"}
target_lobe = {target_lobe}
tier = {tier}
max_hp_bonus = {hp_b}
accuracy_bonus = {acc_b}
evasion_bonus = {eva_b}
sever_bonus = {sev_b}
damage_reduction = {dr_b}
passive_tags = {gd_strname_array(passive_tags)}
corruption_cost = {cor}
dissociation_cost = {diss}
instability_cost = {instab}
self_erosion_cost = {self_e}
obol_upgrade_cost = {10 + tier * 6}
"""
    out = DATA / "grafts" / f"{gid}.tres"
    write_text(out, content)
    return out


# ==============================================================================
# 3. ITEMS, WEAPONS (28), ARMORS (12), CONSUMABLES (25), RELICS (10), TOOLS (17)
# ==============================================================================
WEAPON_ID_OVERRIDES = {
    "bisturi da autopsia": "weapon_autopsy_scalpel",
    "falcetto da raccolta": "weapon_harvest_sickle",
    "stiletto d'ottone": "weapon_brass_stiletto",
    "sega da ossa chirurgica": "weapon_bonesaw",
    "chiave pesante d'ottone": "weapon_heavy_brass_wrench",
    "pistola a chiodi pneumatica": "weapon_nailgun",
}
DMG_LABEL_TO_INT = {"basso": 9, "medio": 13, "alto": 17, "altissimo": 22, "estremo": 28, "variabile": 12}


def generate_items() -> dict:
    text = (DESIGN / "CATALOG_ITEMS_WEAPONS.md").read_text(encoding="utf-8")
    weapons: dict[str, Path] = {}
    armors: dict[str, Path] = {}
    consumables: dict[str, Path] = {}
    relics: dict[str, Path] = {}
    tools: dict[str, Path] = {}

    section = ""
    subsection = ""
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if line.startswith("## 1."):
            section = "WEAPONS"
            continue
        if line.startswith("## 2."):
            section = "ARMORS"
            continue
        if line.startswith("## 3."):
            section = "CONSUMABLES"
            continue
        if line.startswith("## 4."):
            section = "RELICS"
            continue
        if line.startswith("## 5."):
            section = "TOOLS"
            continue
        if line.startswith("### 1.4"):
            subsection = "ELITE"
            continue
        if line.startswith("### 3.1"):
            subsection = "TRAUMA"
            continue
        if line.startswith("### 3.2"):
            subsection = "DRUG"
            continue
        if line.startswith("### 3.3"):
            subsection = "THROW"
            continue

        # Weapons (28)
        if section == "WEAPONS" and line.startswith("| **"):
            parts = [p.strip() for p in line.strip("|").split("|")]
            if len(parts) >= 5:
                raw_name = parts[0]
                is_2h = "(2H)" in raw_name
                clean_name = re.sub(r"\*+|\([^)]*\)", "", raw_name).strip()
                wid = WEAPON_ID_OVERRIDES.get(clean_name.lower(), f"weapon_{slugify(clean_name)}")
                range_txt = parts[1].replace("`", "")
                ranges = [DIST_ENUM[r.strip()] for r in range_txt.split("/") if r.strip() in DIST_ENUM]
                if not ranges:
                    ranges = [0]
                dmg = DMG_LABEL_TO_INT.get(parts[2].lower(), 13)
                sev_m = re.search(r"(\d+\.\d+)x", parts[3])
                sev = float(sev_m.group(1)) if sev_m else 1.0
                eff = parts[4]
                tier = 4 if "Anomalia" in raw_name or "Boss" in raw_name else (3 if subsection == "ELITE" else (2 if "Tier 2" in raw_name else 1))
                ap = 2 if "`2 AP`" in eff else 1
                acc_m = re.search(r"([+-]\d+)%\s*(?:precisione|mira)", eff)
                acc_mod = round(int(acc_m.group(1)) / 100.0, 2) if acc_m else 0.0
                op_mem = "op_starter_weapon" if wid in ("weapon_autopsy_scalpel", "weapon_harvest_sickle", "weapon_brass_stiletto", "weapon_heavy_brass_wrench") else (
                    "op_weapon_bonesaw" if wid == "weapon_bonesaw" else ("op_weapon_nailgun" if wid == "weapon_nailgun" else f"op_item_{wid}")
                )
                content = f"""[gd_resource type="Resource" script_class="WeaponData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/weapon_data.gd" id="1_wd"]

[resource]
script = ExtResource("1_wd")
item_id = &"{esc(wid)}"
name_key = "{esc(clean_name)}"
description_key = "{esc(eff)}"
tier = {tier}
obol_value = {12 * tier}
operational_memory_id = &"{esc(op_mem)}"
valid_distances = Array[int]([{", ".join(str(r) for r in ranges)}])
base_damage = {dmg}
sever_multiplier = {sev}
accuracy_modifier = {acc_mod}
ap_cost = {ap}
is_two_handed = {"true" if is_2h else "false"}
"""
                out = DATA / "items" / "weapons" / f"{wid}.tres"
                write_text(out, content)
                weapons[wid] = out

        # Armors (12)
        elif section == "ARMORS" and line.startswith("| **"):
            parts = [p.strip() for p in line.strip("|").split("|")]
            if len(parts) >= 4:
                raw_name = parts[0]
                clean_name = re.sub(r"\*+|\([^)]*\)|^\d+\.\s*", "", raw_name).strip()
                clean_name = re.sub(r"^\d+\.\s*", "", clean_name).strip()
                aid = "armor_clinical_coat" if "camice clinico" in clean_name.lower() else f"armor_{slugify(clean_name)}"
                tier_m = re.search(r"Tier\s*(\d)", raw_name)
                tier = int(tier_m.group(1)) if tier_m else 1
                dr = int(parts[1].replace("`", "").strip())
                eva_str = parts[2].replace("`", "").replace("%", "").strip()
                eva = round(int(eva_str) / 100.0, 2)
                eff = parts[3]
                content = f"""[gd_resource type="Resource" script_class="ArmorData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/armor_data.gd" id="1_ad"]

[resource]
script = ExtResource("1_ad")
item_id = &"{esc(aid)}"
name_key = "{esc(clean_name)}"
description_key = "{esc(eff)}"
tier = {tier}
obol_value = {15 * tier}
operational_memory_id = &"op_armor_coat"
damage_reduction = {dr}
evasion_modifier = {eva}
causes_instability = {"true" if "Instab" in eff else "false"}
"""
                out = DATA / "items" / "armors" / f"{aid}.tres"
                write_text(out, content)
                armors[aid] = out

        # Consumables (25)
        elif section == "CONSUMABLES" and line.startswith("* **"):
            if subsection in ("TRAUMA", "DRUG"):
                m = re.match(r"^\*\s+\*\*(.+?)\*\*\s+\*\((.+?)\)\*:\s+(.+)$", line)
                if m:
                    c_name, visual, desc = m.groups()
                    cid = _canonical_consumable_id(c_name)
                    cat = 0 if subsection == "TRAUMA" else 1
                    organ = 0 if cat == 0 else (3 if "polmoni" in desc.lower() or "inalatore" in c_name.lower() else 2)
                    tox_m = re.search(r"([+-]\d+)%\s*Tossicit", desc)
                    tox = float(tox_m.group(1)) if tox_m else 0.0
                    hp_m = re.search(r"\+(\d+)\s*HP", desc)
                    hp_r = int(hp_m.group(1)) if hp_m else 0
                    luc_m = re.search(r"\+(\d+)\s*Lucidit", desc)
                    luc_r = float(luc_m.group(1)) if luc_m else 0.0
                    cor_m = re.search(r"([+-]\d+)%\s*Corruzione", desc)
                    cor_d = float(cor_m.group(1)) if cor_m else 0.0
                    clears_tox = "azzera istantaneamente" in desc.lower()
                    ap = 0 if "`0 AP`" in desc else 1
                    tier_m = re.search(r"Tier\s*(\d)", visual)
                    tier = int(tier_m.group(1)) if tier_m else 1
                    content = f"""[gd_resource type="Resource" script_class="ConsumableData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/consumable_data.gd" id="1_cd"]

[resource]
script = ExtResource("1_cd")
item_id = &"{esc(cid)}"
name_key = "{esc(c_name.strip())}"
description_key = "{esc(desc)}"
tier = {tier}
obol_value = {8 * tier}
visual_appearance_key = "{esc(visual.strip())}"
stackable = true
consumable_category = {cat}
organ_load_target = {organ}
hepatic_toxicity_delta = {tox}
glass_appearance_key = "{esc(visual.strip())}"
ap_cost = {ap}
hp_restore = {hp_r}
lucidity_restore = {luc_r}
corruption_delta = {cor_d}
clears_hepatic_toxicity = {"true" if clears_tox else "false"}
"""
                    out = DATA / "items" / "consumables" / f"{cid}.tres"
                    write_text(out, content)
                    consumables[cid] = out
            elif subsection == "THROW":
                if "·" in line:
                    items_raw = [x.strip() for x in re.sub(r"^\*\s+", "", line).split("·")]
                    for it in items_raw:
                        mt = re.match(r"^\*\*(.+?)\*\*\s*\((.+)\)\.?\s*$", it)
                        if mt:
                            c_name, desc = mt.groups()
                            cid = _canonical_consumable_id(c_name)
                            _write_throwable(cid, c_name.strip(), desc.strip(), 1, consumables)
                else:
                    mt = re.match(r"^\*\s+\*\*(.+?)\*\*\s+\*\(Tier\s*(\d)\)\*:\s+(.+)$", line)
                    if mt:
                        c_name, t_str, desc = mt.groups()
                        cid = _canonical_consumable_id(c_name)
                        _write_throwable(cid, c_name.strip(), desc.strip(), int(t_str), consumables)

        # Relics (10)
        elif section == "RELICS" and line.startswith("* **"):
            mr = re.match(r"^\*\s+\*\*(.+?)\*\*\s+\*\((.+?)\)\*:\s+(.+)$", line)
            if mr:
                r_name, meta, desc = mr.groups()
                rid = f"relic_{slugify(r_name)}"
                t_m = re.search(r"T(\d)", meta)
                tier = int(t_m.group(1)) if t_m else 1
                zero_g = "0 Innesti" in meta or "`0` innesti" in desc
                hp_b = 20 if "+20 Max HP" in desc else 0
                dr_b = 2 if "+2 DR" in desc else 0
                acc_b = 0.10 if "+10%` precisione" in desc else 0.0
                ext_b = 0.15 if "+15%` resa" in desc else 0.0
                self_red = 0.30 if "-30%` perdita" in desc else 0.0
                exc_ov = 0.25 if "25%–49%" in desc else 0.0
                content = f"""[gd_resource type="Resource" script_class="RelicData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/relic_data.gd" id="1_rd"]

[resource]
script = ExtResource("1_rd")
item_id = &"{esc(rid)}"
name_key = "{esc(r_name.strip())}"
description_key = "{esc(desc)}"
tier = {tier}
obol_value = {25 * tier}
requires_zero_grafts = {"true" if zero_g else "false"}
max_hp_bonus = {hp_b}
damage_reduction_bonus = {dr_b}
accuracy_bonus = {acc_b}
extraction_yield_bonus = {ext_b}
self_erosion_reduction = {self_red}
excision_clean_threshold_override = {exc_ov}
"""
                out = DATA / "items" / "relics" / f"{rid}.tres"
                write_text(out, content)
                relics[rid] = out

    # Also ensure Oneirophage starter weapon `weapon_light_blade` exists if not in 28 table?
    # Wait: keep EXACTLY 28 WeaponData in data/items/weapons/ matching CATALOG_ITEMS_WEAPONS.md!
    # Check Origin starter weapons: Bisturi da Autopsia, Lama Leggera (alias -> Bisturi or tool? Let's check!),
    # Wait: in CATALOG_MEMORIES_ORIGINS.md Oneirophage has "Lama Leggera", whereas CATALOG_ITEMS_WEAPONS.md has 28 weapons.
    # Let's map Oneirophage's starter_weapon_id in origin_oneirophage.tres to weapon_autopsy_scalpel OR weapon_brass_stiletto?
    # Wait: in test_ssot_database_integrity.gd we require EXACTLY 28 weapons in data/items/weapons/ AND every Origin starter_weapon_id to exist!
    # Let's check if "Lama Leggera" corresponds to Stiletto d'Ottone / Bisturi da Autopsia -> let's map origin_oneirophage.tres starter_weapon_id to weapon_autopsy_scalpel (or weapon_brass_stiletto, both Tier 1 light melee blades) while keeping starter_weapon_name = "Lama Leggera" — clean and 100% consistent with exact 28 weapons!

    # Exploration tools, 5 Origin Option-B tools, 4 ammo, 4 surgical materials
    tool_defs = [
        # 5 Origin Option-B Equivalent Tools (0-Graft Pure Human Run)
        ("tool_clinical_autopsy_case", "Valigetta da Autopsia Clinica", "Migliora estrazioni post-mortem, chiude 1 emorragia/settore gratis, apre serrature cliniche.", 1),
        ("tool_calibrated_ether_inhaler", "Inalatore d'Etere Tarato", "Apre finestre Theta-Delta in combattimento e rivela simboli onirici in mappa.", 1),
        ("tool_brass_acoustic_stethoscope", "Stetoscopio Acustico d'Ottone", "Sente pattuglie oltre le porte, capta bugie nei dialoghi, facilita scasso meccanico.", 1),
        ("tool_filter_mask_pheromone_vial", "Maschera Filtrante + Fiala di Feromoni", "Dimezza danni da spore/gas e calma o distrae bestie vive.", 1),
        ("tool_anatomical_caliper_loupe", "Calibro Anatomico & Lente da Orafo", "+6% precisione su colpi mirati e mostra integrità esatta degli arti nemici.", 1),
        # 4 Exploration Tools
        ("tool_brass_lockpick", "Grimaldello d'Ottone", "Scasso meccanico monouso.", 1),
        ("tool_valve_key_fuse", "Chiave a Valvola / Fusibile Clinico", "Riattiva condotti e quadri elettrici clinici.", 1),
        ("tool_lamp_oil", "Olio da Lampada / Batteria", "Alimenta fonti luminose e strumenti portatili.", 1),
        ("tool_oil_lamp", "Lampada ad Olio Clinica", "Illumina corridoi oscuri riducendo lo Stress ambientale.", 1),
        # 4 Ammo types
        ("ammo_steel_nails", "Chiodi d'Acciaio", "Munizioni per Pistola a Chiodi Pneumatica.", 1),
        ("ammo_brass_cartridges", "Cartucce d'Ottone", "Munizioni per Rivoltella d'Ottone Clinica.", 1),
        ("ammo_silver_needles", "Aghi d'Argento", "Munizioni elettromagnetiche anti-automa.", 2),
        ("ammo_steam_charge", "Carica di Vapore / Olio", "Carica pressurizzata per armi pneumatiche pesanti.", 2),
        # 4 Rare Surgical Materials (Escissione 1-49% integrità)
        ("mat_bio_tissue", "Tessuto Biologico", "Materiale chirurgico grezzo da escissione organica danneggiata.", 1),
        ("mat_brass_alloy", "Lega d'Ottone", "Materiale chirurgico grezzo da componenti cyber danneggiati.", 1),
        ("mat_necrotic_sample", "Campione Necrotico", "Materiale chirurgico grezzo da tessuti cadaverici danneggiati.", 2),
        ("mat_anomaly_shard", "Frammento d'Anomalia", "Materiale chirurgico raro da entità del Falso Vuoto.", 3),
    ]
    for tid, tname, tdesc, tier in tool_defs:
        content = f"""[gd_resource type="Resource" script_class="ItemData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/item_data.gd" id="1_id"]

[resource]
script = ExtResource("1_id")
item_id = &"{esc(tid)}"
name_key = "{esc(tname)}"
description_key = "{esc(tdesc)}"
tier = {tier}
obol_value = {10 * tier}
stackable = true
"""
        out = DATA / "items" / "tools" / f"{tid}.tres"
        write_text(out, content)
        tools[tid] = out

    return {
        "weapons": weapons,
        "armors": armors,
        "consumables": consumables,
        "relics": relics,
        "tools": tools,
    }


def _canonical_consumable_id(name: str) -> str:
    n = name.lower()
    mapping = {
        "benda sterile": "bandage",
        "kit di sutura clinica": "suture_kit",
        "stecca d'ottone": "brass_splint",
        "fiala di morfina": "morphine",
        "antidoto polivalente": "antidote",
        "sedativo di clorpromazina": "sedative",
        "fiala d'etere": "ether_vial",
        "inalatore anti-spore": "anti_spore_inhaler",
    }
    return mapping.get(n, f"item_{slugify(name)}")


def _write_throwable(cid: str, name: str, desc: str, tier: int, registry: dict) -> None:
    content = f"""[gd_resource type="Resource" script_class="ConsumableData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/consumable_data.gd" id="1_cd"]

[resource]
script = ExtResource("1_cd")
item_id = &"{esc(cid)}"
name_key = "{esc(name)}"
description_key = "{esc(desc)}"
tier = {tier}
obol_value = {10 * tier}
visual_appearance_key = "Fiala da lancio sigillata"
stackable = true
consumable_category = 2
organ_load_target = 0
glass_appearance_key = "Fiala da lancio sigillata"
ap_cost = 1
"""
    out = DATA / "items" / "consumables" / f"{cid}.tres"
    write_text(out, content)
    registry[cid] = out


# ==============================================================================
# 4. ENEMIES (28 Archetypes x 6 AnatomicalPartData = 168 parts)
# ==============================================================================
# Exact mapping of all 28 archetypes from CATALOG_BESTIARY_INTERACTABLES.md
ENEMY_DEFS = [
    # Tier 1 (1-6)
    ("enemy_rat", "Ratto del Condotto", 1, "swarm", 4, 3, 0, 8, 2, 8, False, "", "op_enemy_rat",
     "graft_rodent_incisors", "mat_bio_tissue", "graft_chitin_skin", "graft_digitigrade_tendons"),
    ("enemy_hound", "Segugio Scorticato", 1, "rusher", 4, 3, 1, 12, 2, 10, False, "", "op_enemy_hound",
     "graft_hound_mucosa", "mat_bio_tissue", "graft_chitin_skin", "graft_digitigrade_tendons"),
    ("enemy_patient", "Paziente Suturato", 1, "bruiser", 3, 2, 0, 12, 1, 10, False, "", "op_enemy_patient",
     "graft_vitrified_eye", "mat_necrotic_sample", "graft_tanned_morgue_skin", "graft_bone_phalanges"),
    ("enemy_guard", "Guardia de La Tela", 1, "ranged_guard", 1, 0, 1, 15, 4, 12, False, "", "op_enemy_guard",
     "graft_brass_diaphragm_eye", "mat_brass_alloy", "graft_thermal_plates", "graft_piston_stabilizers"),
    ("enemy_sleepwalker", "Sonnambulo d'Etere", 1, "evasive", 2, 1, 1, 14, 3, 12, False, "", "op_enemy_sleepwalker",
     "graft_mercury_iris", "mat_bio_tissue", "graft_ether_alembic", "graft_phased_hand"),
    ("enemy_sporebearer", "Portatore di Spore", 1, "volatile_torso", 4, 3, 1, 14, 1, 11, False, "", "op_enemy_sporebearer",
     "graft_hound_mucosa", "mat_bio_tissue", "graft_fibrous_alveoli", "graft_chitin_skin"),
    # Tier 2 (7-14)
    ("enemy_nurse", "Infermiere d'Obitorio", 2, "amputator", 3, 2, 0, 20, 4, 14, False, "", "op_enemy_nurse",
     "graft_vitrified_eye", "mat_necrotic_sample", "graft_tanned_morgue_skin", "graft_surgical_joint_hand"),
    ("enemy_hyperbaric_corpse", "Cadavere Iperbarico", 2, "volatile_torso", 3, 2, 0, 22, 2, 14, False, "", "",
     "graft_vitrified_eye", "mat_necrotic_sample", "graft_formalin_lungs", "graft_bone_phalanges"),
    ("enemy_blind_surgeon", "Chirurgo Cieco", 2, "noise_counter", 1, 0, 0, 24, 4, 15, False, "", "",
     "graft_acoustic_receiver", "mat_brass_alloy", "graft_surgical_joint_hand", "graft_piston_stabilizers"),
    ("enemy_brass_welder", "Saldatore d'Ottone", 2, "armored_thermal", 0, 0, 0, 26, 2, 14, False, "", "",
     "graft_brass_diaphragm_eye", "mat_brass_alloy", "graft_thermal_plates", "graft_pneumatic_vise_glove"),
    ("enemy_greenhouse_chimera", "Chimera da Serra", 2, "elite_regen", 4, 3, 0, 35, 1, 18, False, "", "",
     "graft_hound_mucosa", "mat_bio_tissue", "graft_bovine_heart", "graft_aberrant_muscle"),
    ("enemy_ward_cantor", "Cantore del Reparto", 2, "far_stress", 2, 1, 2, 24, 5, 16, False, "", "",
     "graft_bicephalous_tongue", "mat_bio_tissue", "graft_ether_alembic", "graft_phased_hand"),
    ("enemy_sewer_leech", "Sanguisuga delle Fogne", 2, "melee_drain", 4, 3, 0, 22, 1, 14, False, "", "",
     "graft_vampire_bat_fang", "mat_bio_tissue", "graft_fibrous_alveoli", "graft_chitin_skin"),
    ("enemy_brass_automaton", "Automa Clinico d'Ottone", 2, "elite_automaton", 1, 4, 1, 38, 4, 0, False, "", "",
     "graft_brass_diaphragm_eye", "mat_brass_alloy", "graft_reticular_steel_skeleton", "graft_piston_stabilizers"),
    # Tier 3 (15-22)
    ("enemy_synaptic_interrogator", "Interrogatore Sinaptico", 3, "anti_kinesis", 1, 0, 1, 35, 4, 20, False, "", "",
     "graft_predictive_retina", "mat_brass_alloy", "graft_conductive_palm", "graft_silver_cornea"),
    ("enemy_doubled_one", "Sdoppiato", 3, "anti_burst", 2, 1, 1, 42, 0, 22, False, "", "",
     "graft_mercury_iris", "mat_anomaly_shard", "graft_ether_alembic", "graft_phased_hand"),
    ("enemy_ossuary_reaper", "Mietitore d'Ossario", 3, "anti_sever", 3, 2, 0, 44, 3, 22, False, "", "",
     "graft_vitrified_eye", "mat_necrotic_sample", "graft_fossil_bones", "graft_bone_phalanges"),
    ("enemy_goliath_chimera", "Goliath Chimera", 3, "anti_tank", 4, 3, 0, 46, 2, 24, False, "", "",
     "graft_hound_mucosa", "mat_bio_tissue", "graft_aberrant_muscle", "graft_bovine_heart"),
    ("enemy_brass_inquisitor", "Inquisitore d'Ottone", 3, "anti_corruption", 0, 0, 1, 48, 4, 22, False, "", "",
     "graft_brass_diaphragm_eye", "mat_brass_alloy", "graft_reticular_steel_skeleton", "graft_pneumatic_vise_glove"),
    ("enemy_nerve_weaver", "Tessitore di Nervi", 3, "anti_ap", 1, 0, 1, 40, 0, 20, False, "", "",
     "graft_silver_cornea", "mat_brass_alloy", "graft_conductive_palm", "graft_predictive_retina"),
    ("enemy_ether_alchemist", "Alchimista d'Etere", 3, "anti_organs", 2, 1, 2, 40, 3, 20, False, "", "",
     "graft_mercury_iris", "mat_bio_tissue", "graft_ether_alembic", "graft_bicephalous_tongue"),
    ("enemy_void_hound", "Segugio del Vuoto", 3, "anti_buff", 4, 3, 1, 45, 5, 22, False, "", "",
     "graft_occams_razor_fang", "mat_anomaly_shard", "graft_phased_hand", "graft_digitigrade_tendons"),
    # Tier 4 Anomalies & 4 Sector Bosses (23-28)
    ("enemy_faceless", "Senza-Volto", 4, "anomaly_identity", 2, 1, 1, 60, 5, 28, False, "graft_cave_mirror_eye", "",
     "graft_cave_mirror_eye", "mat_anomaly_shard", "graft_phased_hand", "graft_occams_razor_fang"),
    ("enemy_quantum_observer", "Osservatore Quantico", 4, "anomaly_resist_shift", 1, 0, 2, 65, 5, 28, False, "graft_heisenberg_eye", "",
     "graft_heisenberg_eye", "mat_anomaly_shard", "graft_penrose_bones", "graft_occams_razor_fang"),
    ("boss_the_primary", "Il Primario", 4, "boss_sector1", 3, 0, 0, 120, 4, 35, True, "graft_maxwell_demon_heart", "",
     "graft_vitrified_eye", "mat_anomaly_shard", "graft_maxwell_demon_heart", "graft_surgical_joint_hand"),
    ("boss_myco_mother", "La Madre Micotica", 4, "boss_sector2", 4, 3, 1, 150, 1, 40, True, "graft_prigogine_liver", "",
     "graft_hound_mucosa", "mat_anomaly_shard", "graft_prigogine_liver", "graft_aberrant_muscle"),
    ("boss_silent_archivist", "L'Archivista Silente", 4, "boss_sector3", 1, 0, 2, 180, 4, 45, True, "graft_babel_cortex", "",
     "graft_babel_cortex", "mat_anomaly_shard", "graft_cave_mirror_eye", "graft_conductive_palm"),
    ("boss_false_vacuum_echo", "L'Eco del Falso Vuoto", 4, "boss_endgame", 2, 1, 2, 250, 5, 50, True, "graft_penrose_bones", "",
     "graft_heisenberg_eye", "mat_anomaly_shard", "graft_penrose_bones", "graft_occams_razor_fang"),
]


def generate_enemies(graft_registry: dict) -> int:
    count = 0
    for row in ENEMY_DEFS:
        (
            eid, name, tier, role, pref_band, bio, dist, obols, exo_tag, exo_yield,
            is_boss, boss_drop, op_mem, head_graft, dmg_mat, torso_graft, limb_graft
        ) = row
        # Validate graft IDs exist
        for g in (head_graft, torso_graft, limb_graft):
            assert g in graft_registry, f"Missing graft {g} referenced by enemy {eid}"
        if boss_drop:
            assert boss_drop in graft_registry, f"Missing boss drop {boss_drop} for {eid}"

        hp_scale = 1.0 + (tier - 1) * 0.45 + (0.6 if is_boss else 0.0)
        armor_base = tier - 1 + (1 if is_boss else 0)
        parts_spec = [
            ("head", "Cranium", 0, int(round(16 * hp_scale)), armor_base, -0.55, True, (exo_tag + 1) % 6, ["CORRUPT_GAZE"] if tier >= 3 else [], head_graft),
            ("left_arm", "Left Arm", 1, int(round(14 * hp_scale)), armor_base, -0.10, False, -1, ["SLASH", "GRAB"], limb_graft),
            ("right_arm", "Right Arm", 2, int(round(14 * hp_scale)), armor_base, -0.10, False, -1, ["SLASH"], limb_graft),
            ("torso", "Torso", 3, int(round(40 * hp_scale)), armor_base + 1, 0.0, False, exo_tag, ["DEFEND"], torso_graft),
            ("left_leg", "Left Leg", 4, int(round(13 * hp_scale)), armor_base, -0.05, False, 0, ["DEFEND"], limb_graft),
            ("right_leg", "Right Leg", 5, int(round(13 * hp_scale)), armor_base, -0.05, False, 0, ["DEFEND"], limb_graft),
        ]

        sub_blocks = []
        sub_refs = []
        for pid, pname, slot_i, max_hp, arm, eva, brain, weak, intents, clean_g in parts_spec:
            sub_id = f"Part_{pid}"
            sub_refs.append(f'SubResource("{sub_id}")')
            sub_blocks.append(f"""[sub_resource type="Resource" id="{sub_id}"]
script = ExtResource("2_part")
part_id = &"{eid}_{pid}"
name_key = "{pname}"
slot = {slot_i}
max_hp = {max_hp}
armor = {arm}
evasion_penalty = {eva}
is_brain_housing = {"true" if brain else "false"}
weak_resonance_tag = {weak}
available_intents = {gd_strname_array(intents)}
is_destroyed = false
clean_excision_graft_id = &"{clean_g}"
damaged_material_id = &"{dmg_mat}"
""")

        content = f"""[gd_resource type="Resource" script_class="EnemyData" load_steps=9 format=3]

[ext_resource type="Script" path="res://src/data/enemy_data.gd" id="1_enemy"]
[ext_resource type="Script" path="res://src/data/anatomical_part_data.gd" id="2_part"]

""" + "\n".join(sub_blocks) + f"""
[resource]
script = ExtResource("1_enemy")
enemy_id = &"{eid}"
name_key = "{esc(name)}"
enemy_tier = {tier}
archetype_role = &"{role}"
preferred_extraction_band = {pref_band}
biology_state = {bio}
parts = Array[ExtResource("2_part")]([{", ".join(sub_refs)}])
base_distance = {dist}
obol_reward = {obols}
exo_memory_tag = {exo_tag}
exo_memory_yield = {exo_yield}
is_boss = {"true" if is_boss else "false"}
boss_condition_drop_id = &"{boss_drop}"
operational_memory_id = &"{op_mem}"
"""
        write_text(DATA / "enemies" / "ssot" / f"{eid}.tres", content)
        count += 1
    return count


# ==============================================================================
# 5. INTERACTABLES (36 Archetypes — 6 per Macro-School)
# ==============================================================================
INTERACTABLE_DEFS = [
    # Biokinesis (6)
    ("int_bio_01_organic_membrane", "Membrana Organica Sigillante", "suture_flesh", 1, 1, "Recidi la membrana senza allertare il reparto."),
    ("int_bio_02_wounded_specimen", "PNG / Cadavere Ferito", "analyze_blood", 1, 0, "Analizzi il sangue scoprendo la causa di morte."),
    ("int_bio_03_narrow_conduit", "Condotto Stretto", "squeeze_vent", 1, 1, "Comprimi le articolazioni passando oltre la grata."),
    ("int_bio_04_biometric_gate", "Scanner Biometrico Clinico", "bio_scanner", 2, 1, "Alteri l'impronta genetica sbloccando la porta."),
    ("int_bio_05_ichor_pool", "Pozza di Sangue e Icore", "blood_lure", 1, 0, "Converti l'icore in esca per distrarre i predatori."),
    ("int_bio_06_spore_fissure", "Fessura di Gas / Nido di Spore", "seal_spores", 1, 0, "Sigilli la fessura con miceli simbiotici."),
    # Atmokinesis (6)
    ("int_atmo_01_power_panel", "Quadro Elettrico Clinico", "power_circuit", 1, 1, "Riattivi il circuito alimentando il Tavolo Chirurgico."),
    ("int_atmo_02_spore_corridor", "Corridoio Saturo di Spore", "clear_spores", 1, 0, "Spazzi via la nube tossica liberando il passaggio."),
    ("int_atmo_03_cracked_wall", "Parete Crepata / Porta Marcia", "breach_wall", 1, 1, "L'onda barometrica sfonda il muro rivelando una nicchia."),
    ("int_atmo_04_acid_pool", "Pozza d'Acido / Camera Allagata", "freeze_acid", 1, 0, "Congeli o dreni la pozza rendendo il pavimento sicuro."),
    ("int_atmo_05_hot_valve", "Valvola Rovente & Ostruzione", "cool_valve", 1, 0, "Raffreddi la valvola sbloccando la pressione del condotto."),
    ("int_atmo_06_dead_gaslamp", "Lampada a Gas Spenta", "ignite_lamp", 1, 0, "Riaccendi la lampada scacciando creature fotofobiche."),
    # Spacekinesis (6)
    ("int_space_01_grate_key", "Chiave Oltre la Grata", "pull_distant", 1, 0, "Attiri la chiave oltre le sbarre con uno strappo vettoriale."),
    ("int_space_02_steel_chains", "Catene Pesanti e Sbarre", "cut_metal", 1, 1, "Recidi le catene d'acciaio in assoluto silenzio."),
    ("int_space_03_pressure_plate", "Pedana a Pressione & Trappola", "press_plate", 1, 0, "Attivi la pedana a distanza disinnescando il meccanismo."),
    ("int_space_04_overhead_rigging", "Impalcatura / Gabbia Sospesa", "drop_rigging", 1, 0, "Fai crollare la gabbia sulla pattuglia sottostante."),
    ("int_space_05_blocked_shutter", "Macerie Pesanti & Saracinesca", "lift_debris", 1, 1, "Sollevi le macerie aprendo una scorciatoia permanente."),
    ("int_space_06_collapsed_floor", "Baratro / Pavimento Crollato", "bridge_chasm", 2, 1, "Tendi un ponte spaziale attraversando il vuoto indenne."),
    # Chronokinesis (6)
    ("int_chrono_01_sealed_wood_door", "Porta di Legno Sigillata", "corrode_lock", 1, 0, "Invecchi i cardini di decenni riducendoli in polvere."),
    ("int_chrono_02_timed_fan_trap", "Ventola Mortale Sincronizzata", "halt_trap", 1, 1, "Congeli le pale in stasi locale attraversando la sala."),
    ("int_chrono_03_fresh_corpse", "Cadavere Fresco / Deteriorato", "freeze_corpse", 1, 0, "Stabilizzi il tessuto cerebrale per l'estrazione."),
    ("int_chrono_04_patrol_corridor", "Corridoio Pattugliato", "slow_patrol", 1, 0, "Rallenti la pattuglia superando il suo cono visivo."),
    ("int_chrono_05_sprung_trap", "Meccanismo Fallito / Trappola", "rewind_trap", 1, 0, "Riavvolgi il meccanismo prima dello scatto letale."),
    ("int_chrono_06_suspect_chest", "Contenitore Sospetto Clinico", "appraise_container", 1, 2, "Anticipi l'esito reale: Buono, Neutro o Cattivo."),
    # Materiokinesis (6)
    ("int_materio_01_brass_reliquary", "Serratura Clinica & Reliquiario", "pick_lock", 1, 1, "Scassini il reliquiario d'ottone con fili metallici."),
    ("int_materio_02_armored_case", "Teca Blindata Buono Maggiore", "shatter_case", 2, 1, "Frantumi la teca recuperando l'innesto raro."),
    ("int_materio_03_pursuer_door", "Porta Saldabile Anti-Inseguitore", "weld_door", 1, 0, "Saldi la porta bloccando l'inseguitore dietro di te."),
    ("int_materio_04_broken_valve", "Valvola Rotta & Cavo Reciso", "repair_valve", 1, 0, "Ricuci il cavo ripristinando il passaggio meccanico."),
    ("int_materio_05_clinical_console", "Console Clinica & Torretta", "hack_console", 2, 1, "Interferisci con i relè disattivando gli allarmi."),
    ("int_materio_06_welded_grate", "Lucchetto Pesante & Parete Finta", "acid_dissolve", 1, 1, "Sciogli il lucchetto accedendo al vano nascosto."),
    # Voidkinesis (6)
    ("int_void_01_invisible_threshold", "Varco Invisibile & Scritta Cancellata", "reveal_void", 1, 1, "Riveli la porta inesistente nella trama de La Tela."),
    ("int_void_02_creaking_door", "Porta Cigolante & Zona Ciechi", "silence_zone", 1, 0, "Azzeri ogni suono eludendo le creature cieche."),
    ("int_void_03_optical_sensor", "Faro Clinico & Sensore Ottico", "extinguish_light", 1, 0, "Spegni il sensore aprendo un cono d'ombra sicuro."),
    ("int_void_04_suspicious_npc", "PNG Sospettoso (Cattiva Differita)", "erase_suspicion", 1, 0, "Cancelli gli ultimi istanti azzerando l'ostilità."),
    ("int_void_05_esoteric_seal", "Sigillo Esoterico & Campo Psichico", "dispel_seal", 2, 1, "Dissolvi il sigillo senza accumulare Corruzione."),
    ("int_void_06_morgue_mirror", "Specchio d'Obitorio / Frattura Vuoto", "void_mirror", 2, 1, "Attraversi la frattura del Falso Vuoto svelando un segreto."),
]


def generate_interactables(valid_world_tags: set[str]) -> int:
    count = 0
    for iid, title, wtag, min_rank, outcome_type, outcome_txt in INTERACTABLE_DEFS:
        assert wtag in valid_world_tags, f"World tag {wtag} not present on any KinesisSpellData!"
        content = f"""[gd_resource type="Resource" script_class="InteractableData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/interactable_data.gd" id="1_int"]

[resource]
script = ExtResource("1_int")
interactable_id = &"{iid}"
title_key = "{esc(title)}"
inspect_text_key = "{esc(title)} — richiede intervento cinetico o strumento adeguato."
outcome_type = {outcome_type}
one_shot = true
reactive_world_tags = {{
&"{wtag}": {{
"min_rank": {min_rank},
"outcome_text_key": "{esc(outcome_txt)}",
"outcome_type": {outcome_type},
"sets_flag": &"resolved_{iid}",
"grants_obols": {10 if outcome_type == 1 else 0}
}}
}}
"""
        write_text(DATA / "interactables" / "ssot" / f"{iid}.tres", content)
        count += 1
    return count


# ==============================================================================
# 6. MEMORIES (30 Initial Operational Memories + 6 Core Memories)
# ==============================================================================
OPERATIONAL_MEMORY_DEFS = [
    # A (6)
    ("op_starter_weapon", "La Tua Arma Base", 0, ["starter_weapon"], []),
    ("op_starter_kit", "Il Tuo Strumento o Innesto Iniziale", 0, ["starter_kit"], []),
    ("op_weapon_bonesaw", "Sega da Ossa Chirurgica", 0, ["weapon_bonesaw"], []),
    ("op_weapon_nailgun", "Pistola a Chiodi Pneumatica", 0, ["weapon_nailgun"], []),
    ("op_armor_coat", "Camici & Cappotti Clinici Base", 0, ["armor_clinical_coat"], []),
    ("op_tools_lockpick", "Grimaldelli & Lampade ad Olio", 0, ["tool_brass_lockpick", "tool_oil_lamp"], []),
    # B (8)
    ("op_item_bandage", "Benda Sterile", 1, ["bandage"], []),
    ("op_item_suture", "Kit di Sutura Clinica", 1, ["suture_kit"], []),
    ("op_item_splint", "Stecca d'Ottone", 1, ["brass_splint"], []),
    ("op_item_morphine", "Fiala di Morfina", 1, ["morphine"], []),
    ("op_item_antidote", "Antidoto Polivalente", 1, ["antidote"], []),
    ("op_item_sedative", "Sedativo di Clorpromazina", 1, ["sedative"], []),
    ("op_item_ether", "Fiala d'Etere", 1, ["ether_vial"], []),
    ("op_item_inhaler", "Inalatore Anti-Spore", 1, ["anti_spore_inhaler"], []),
    # C (7)
    ("op_enemy_rat", "Ratto del Condotto", 2, ["enemy_rat", "test_rat_mutant"], []),
    ("op_enemy_hound", "Segugio Scorticato", 2, ["enemy_hound"], []),
    ("op_enemy_patient", "Paziente Suturato", 2, ["enemy_patient"], []),
    ("op_enemy_guard", "Guardia de La Tela", 2, ["enemy_guard"], []),
    ("op_enemy_sleepwalker", "Sonnambulo d'Etere", 2, ["enemy_sleepwalker"], []),
    ("op_enemy_sporebearer", "Portatore di Spore", 2, ["enemy_sporebearer"], []),
    ("op_enemy_nurse", "Infermiere d'Obitorio", 2, ["enemy_nurse"], []),
    # D (9)
    ("op_kinesis_base", "Grammatica della Tua Cinesi", 3, [], ["kinesis_base"]),
    ("op_combat_odds", "Valutazione di Mira & Distanza", 3, [], ["combat_odds"]),
    ("op_enemy_vitals", "Valutazione Integrità Arti Nemici", 3, [], ["enemy_vitals"]),
    ("op_self_organs", "Telemetria dei Tuoi 6 Organi", 3, [], ["self_organs"]),
    ("op_currency_oboli", "Valore degli Oboli", 3, [], ["currency_oboli"]),
    ("op_map_sector1", "Topografia del Settore 1", 3, [], ["map_sector1"]),
    ("op_lore_tela_rules", "Protocolli Base de La Tela", 3, [], ["lore_tela_rules"]),
    ("op_surgery_basics", "Riconoscimento Innesti Comuni", 3, [], ["surgery_basics"]),
    ("op_npc_elena_notes", "Note & Abitudini di Elena", 3, ["npc_elena_notes"], ["npc_elena_notes"]),
]

CORE_MEMORY_DEFS = [
    ("core_affection_elena", "Il Volto di Elena", "face_erasure, chiude finale affettivo", 1, True, 20.0, "face_erasure"),
    ("core_knowledge_craft", "Il Mestiere / La Mano Ferma", "Perdi bonus Origine e dialoghi tecnici", 4, False, 15.0, "craft_loss"),
    ("core_passion_promise", "La Prima Ferita / La Promessa", "Indebolisce [PASSION], apatia nei dialoghi", 2, False, 15.0, "apathy_lock"),
    ("core_space_home", "La Strada di Casa", "La mappa delle aree esplorate sbiadisce", 0, False, 15.0, "map_fade"),
    ("core_time_last_day", "L'Ultimo Giorno Prima de La Tela", "Orologio e cicli diventano illeggibili", 3, False, 15.0, "clock_erasure"),
    ("core_void_name", "Il Proprio Nome", "HUD diventa [SENZA NOME], forza finali di Dissoluzione", 5, False, 20.0, "nameless_hud"),
]


def generate_memories() -> tuple[int, int]:
    for mid, title, cat, ents, doms in OPERATIONAL_MEMORY_DEFS:
        content = f"""[gd_resource type="Resource" script_class="OperationalMemoryData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/operational_memory_data.gd" id="1_om"]

[resource]
script = ExtResource("1_om")
memory_id = &"{mid}"
title_key = "{esc(title)}"
description_key = "{esc(title)}"
category = {cat}
masked_entity_ids = {gd_strname_array(ents)}
masked_ui_domains = {gd_strname_array(doms)}
is_initial_baggage = true
is_strong_experience = false
is_burned = false
"""
        write_text(DATA / "memories" / "operational" / f"{mid}.tres", content)

    for cid, title, desc, tag, is_beloved, weight, amp in CORE_MEMORY_DEFS:
        content = f"""[gd_resource type="Resource" script_class="CoreMemoryData" load_steps=2 format=3]

[ext_resource type="Script" path="res://src/data/core_memory_data.gd" id="1_cm"]

[resource]
script = ExtResource("1_cm")
memory_id = &"{cid}"
title_key = "{esc(title)}"
description_key = "{esc(desc)}"
resonance_tag = {tag}
is_beloved_anchor = {"true" if is_beloved else "false"}
is_burned = false
forgetfulness_weight = {weight}
narrative_amputation_id = &"{amp}"
"""
        write_text(DATA / "memories" / "core" / f"{cid}.tres", content)

    return len(OPERATIONAL_MEMORY_DEFS), len(CORE_MEMORY_DEFS)


def main() -> None:
    kin_stats = generate_kinesis()
    graft_reg = generate_grafts()
    item_stats = generate_items()
    enemy_count = generate_enemies(graft_reg)
    int_count = generate_interactables(set(kin_stats["world_tags"]))
    op_count, core_count = generate_memories()

    print("=== SSOT .tres Database Generation Complete ===")
    print(f"Kinesis Schools:     {kin_stats['schools']}")
    print(f"Kinesis Spells:      {kin_stats['spells']} (expected 138)")
    print(f"Specializations:     {kin_stats['specializations']} (expected 90)")
    print(f"Grafts:              {len(graft_reg)}")
    print(f"Weapons:             {len(item_stats['weapons'])} (expected 28)")
    print(f"Armors:              {len(item_stats['armors'])} (expected 12)")
    print(f"Consumables:         {len(item_stats['consumables'])} (expected 25)")
    print(f"Relics:              {len(item_stats['relics'])} (expected 10)")
    print(f"Tools/Ammo/Mats:     {len(item_stats['tools'])}")
    print(f"Enemies:             {enemy_count} (expected 28 x 6 = 168 parts)")
    print(f"Interactables:       {int_count} (expected 36)")
    print(f"Operational Mems:    {op_count} (expected 30)")
    print(f"Core Memories:       {core_count} (expected 6)")


if __name__ == "__main__":
    main()
