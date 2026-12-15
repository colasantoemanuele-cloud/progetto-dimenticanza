class_name BodyAnatomySystem
extends RefCounted

## 5-Layer Modular Organism, 6-Segment Regional Grafts (0.25 / 1.5), 6 Visceral Organs,
## 6 Cerebral Lobes + 6 Cortical SNC Slots, U-Curve Saturation/Apotheosis Solver,
## Asymmetric Lobe Corruption Curves (5 Bands), and Exo-Memory Assimilation Engine
## (CATALOG_ANATOMY_GRAFTS.md, CATALOG_CORRUPTION_LOBES.md, ADR-033, ADR-034).

const BASE_HUMAN_MAX_HP: int = 100
const EXO_ASSIMILATION_RATIO_DEFAULT: float = 1.25
const EXO_ASSIMILATION_RATIO_THRESHOLD: float = EXO_ASSIMILATION_RATIO_DEFAULT
const EXO_ASSIMILATION_RATIO_ONEIROPHAGE: float = 1.00
const EXO_ASSIMILATION_EXCESS_SHARE: float = 0.20
const ASSIMILATED_SELF_EROSION_PER_CAST: float = 4.0
const ASSIMILATED_CAST_CORRUPTION_SPIKE: float = 3.0

const LOBE_BOOST_PER_CORRUPTION_PCT: float = 0.0035 # +0.35% per 1% Corruption (max +35%)
const LOBE_ATROPHY_PER_CORRUPTION_PCT: float = 0.50 # -0.50% integrity per 1% Corruption
const LOBE_RANK3_BLOCK_CORRUPTION: float = 50.0

const U_CURVE_SAFE_MAX_EXCESS: float = 3.0
const U_CURVE_SATURATION_G2_MIN: float = 7.0
const U_CURVE_CLASS_SYNERGY_BONUS: float = 0.10
const APOTHEOSIS_STANDARD_MIN_GRAFTS: int = 10
const APOTHEOSIS_COSMIC_MIN_GRAFTS: int = 8

const MODULAR_LAYERS: Array[BodyModificationData.BodyLayer] = [
	BodyModificationData.BodyLayer.SKIN,
	BodyModificationData.BodyLayer.MUSCLES,
	BodyModificationData.BodyLayer.BONES,
	BodyModificationData.BodyLayer.NERVOUS_SNP,
]

const MODULAR_SEGMENTS: Array[GameEnums.AnatomicalSlot] = [
	GameEnums.AnatomicalSlot.HEAD,
	GameEnums.AnatomicalSlot.TORSO,
	GameEnums.AnatomicalSlot.LEFT_ARM,
	GameEnums.AnatomicalSlot.RIGHT_ARM,
	GameEnums.AnatomicalSlot.LEFT_LEG,
	GameEnums.AnatomicalSlot.RIGHT_LEG,
]

const ORGAN_SLOTS: Array[StringName] = [
	&"heart",
	&"lungs",
	&"liver",
	&"stomach",
	&"intestine",
	&"thyroid",
]

const FACE_SLOTS: Array[StringName] = [
	&"left_eye",
	&"right_eye",
	&"left_ear",
	&"right_ear",
	&"nose",
	&"tongue",
	&"tooth_left_canine",
	&"tooth_right_canine",
	&"teeth_upper_arch",
	&"teeth_lower_arch",
]

const HAND_SLOTS: Array[StringName] = [
	&"left_hand",
	&"right_hand",
]

const FOOT_SLOTS: Array[StringName] = [
	&"left_foot",
	&"right_foot",
]

const CORTICAL_SLOTS: Array[StringName] = [
	&"cortex_frontal",
	&"cortex_temporal",
	&"cortex_parietal",
	&"cortex_occipital",
	&"cortex_limbic",
	&"cortex_cerebellum_brainstem",
]

const LOBE_ORDER: Array[BrainLobeData.BrainLobeType] = [
	BrainLobeData.BrainLobeType.FRONTAL,
	BrainLobeData.BrainLobeType.TEMPORAL,
	BrainLobeData.BrainLobeType.PARIETAL,
	BrainLobeData.BrainLobeType.OCCIPITAL,
	BrainLobeData.BrainLobeType.LIMBIC,
	BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
]

var installed_mods: Dictionary = {}
var available_mods: Array[BodyModificationData] = []
var lobes: Dictionary = {}
var spell_ranks: Dictionary = {}
var extraction_graft_tier: int = 1
var assimilated_exo_memories: float = 0.0
var sense_of_self: float = 100.0
var permanent_self_erosion: float = 0.0


func _init() -> void:
	reset_defaults()


func reset_defaults() -> void:
	installed_mods.clear()
	available_mods.clear()
	lobes.clear()
	spell_ranks.clear()
	extraction_graft_tier = 1
	assimilated_exo_memories = 0.0
	sense_of_self = 100.0
	permanent_self_erosion = 0.0

	_init_baseline_body_layers()
	_init_upgrade_catalog()
	_init_brain_lobes()


static func get_layer_prefix(layer: BodyModificationData.BodyLayer) -> String:
	match layer:
		BodyModificationData.BodyLayer.SKIN:
			return "skin"
		BodyModificationData.BodyLayer.MUSCLES:
			return "muscles"
		BodyModificationData.BodyLayer.BONES:
			return "bones"
		BodyModificationData.BodyLayer.NERVOUS_SNP:
			return "snp"
		BodyModificationData.BodyLayer.ORGANS:
			return "organs"
		BodyModificationData.BodyLayer.NERVOUS_SNC:
			return "snc"
	return "skin"


static func make_regional_slot_id(layer: BodyModificationData.BodyLayer, segment: GameEnums.AnatomicalSlot) -> StringName:
	return StringName("%s_%s" % [get_layer_prefix(layer), String(GameEnums.get_slot_key(segment))])


static func get_cortical_slot_for_lobe(lobe_type: BrainLobeData.BrainLobeType) -> StringName:
	match lobe_type:
		BrainLobeData.BrainLobeType.FRONTAL:
			return &"cortex_frontal"
		BrainLobeData.BrainLobeType.TEMPORAL:
			return &"cortex_temporal"
		BrainLobeData.BrainLobeType.PARIETAL:
			return &"cortex_parietal"
		BrainLobeData.BrainLobeType.OCCIPITAL:
			return &"cortex_occipital"
		BrainLobeData.BrainLobeType.LIMBIC:
			return &"cortex_limbic"
		BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM:
			return &"cortex_cerebellum_brainstem"
	return &"cortex_frontal"


func _make_mod(
	id: StringName,
	name_k: String,
	desc_k: String,
	layer: BodyModificationData.BodyLayer,
	slot: StringName,
	g_type: GameEnums.GraftType,
	baseline: bool,
	tier_val: int,
	hp_b: int,
	acc_b: float,
	sev_b: float,
	dr_b: int,
	cor_c: float,
	dissoc: float,
	cost: int,
	tint: Color,
	sub_reg: StringName = &"",
	plate: String = "",
	bleed_r: float = 0.0,
	toxin_r: float = 0.0,
	stress_rec: float = 0.0,
	cons_eff: float = 0.0,
	regional: bool = false,
	full_layer: bool = false,
	target_lobe_val: int = -1
) -> BodyModificationData:
	var m: BodyModificationData = BodyModificationData.new()
	m.mod_id = id
	m.name_key = name_k
	m.description_key = desc_k
	m.graft_type = g_type
	m.is_baseline_human = baseline
	m.layer = layer
	m.sub_region = sub_reg
	m.slot_id = slot
	m.is_regional_capable = regional
	m.is_full_layer = full_layer
	m.target_lobe = target_lobe_val
	m.plate_path = plate
	m.tier = tier_val
	m.max_hp_bonus = hp_b
	m.accuracy_bonus = acc_b
	m.sever_bonus = sev_b
	m.damage_reduction = dr_b
	m.bleed_resist = bleed_r
	m.toxin_resist = toxin_r
	m.stress_recovery_bonus = stress_rec
	m.consumable_efficacy_bonus = cons_eff
	m.corruption_cost = cor_c
	m.dissociation_cost = dissoc
	m.obol_upgrade_cost = cost
	m.visual_tint = tint
	return m


func _init_baseline_body_layers() -> void:
	var baseline: Array[BodyModificationData] = [
		# --- Layer 1: SKIN whole-body alias + Face/Hands/Feet independent slots ---
		_make_mod(
			&"base_epidermis", "Human Epidermis",
			"Unmodified dermal tissue scarred by conduit humidity and surgical sutures.",
			BodyModificationData.BodyLayer.SKIN, &"epidermis",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"", "res://assets/art/ui/anatomy/body_skin.png"
		),
		_make_mod(
			&"base_left_eye", "Left Eye (Organic)",
			"Mortal left ocular globe. Can be replaced independently with grafts.",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.76, 0.80, 0.84, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_right_eye", "Right Eye (Organic)",
			"Mortal right ocular globe. Independently modifiable from the left eye.",
			BodyModificationData.BodyLayer.SKIN, &"right_eye",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.76, 0.80, 0.84, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_left_ear", "Left Ear (Auditory Pinna)",
			"Intact left external ear and tympanic membrane attuned to low conduit acoustics.",
			BodyModificationData.BodyLayer.SKIN, &"left_ear",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.82, 0.70, 0.62, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_right_ear", "Right Ear (Auditory Pinna)",
			"Intact right external ear. Supports independent acoustic or brass-diaphragm grafts.",
			BodyModificationData.BodyLayer.SKIN, &"right_ear",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.82, 0.70, 0.62, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_nose", "Nasal Cartilage & Olfactory Mucosa",
			"Baseline olfactory receptors capable of detecting rot, iron, and stagnant icore.",
			BodyModificationData.BodyLayer.SKIN, &"nose",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.82, 0.68, 0.60, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png", 0.0, 0.02
		),
		_make_mod(
			&"base_tongue", "Human Tongue & Taste Buds",
			"Unmodified lingual muscle governing speech articulation and chemical taste warning.",
			BodyModificationData.BodyLayer.SKIN, &"tongue",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.76, 0.34, 0.38, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_tooth_left_canine", "Left Canine Tooth",
			"Natural left upper cuspid. Independent socket for fang or metallic grafts.",
			BodyModificationData.BodyLayer.SKIN, &"tooth_left_canine",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.92, 0.89, 0.82, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_tooth_right_canine", "Right Canine Tooth",
			"Natural right upper cuspid. Independently swappable for venomous or serrated fangs.",
			BodyModificationData.BodyLayer.SKIN, &"tooth_right_canine",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.92, 0.89, 0.82, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_teeth_upper_arch", "Upper Dental Arch",
			"Mortal maxillary incisors and molars.",
			BodyModificationData.BodyLayer.SKIN, &"teeth_upper_arch",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.90, 0.86, 0.78, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_teeth_lower_arch", "Lower Dental Arch",
			"Mortal mandibular dentition.",
			BodyModificationData.BodyLayer.SKIN, &"teeth_lower_arch",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.90, 0.86, 0.78, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_left_hand", "Left Hand (Organic)",
			"Natural left palm and phalanges.",
			BodyModificationData.BodyLayer.SKIN, &"left_hand",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"hands", "res://assets/art/ui/anatomy/skin/hands_zoom.png"
		),
		_make_mod(
			&"base_right_hand", "Right Hand (Organic)",
			"Natural dominant right hand.",
			BodyModificationData.BodyLayer.SKIN, &"right_hand",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"hands", "res://assets/art/ui/anatomy/skin/hands_zoom.png"
		),
		_make_mod(
			&"base_left_foot", "Left Foot (Organic)",
			"Natural left tarsus and sole.",
			BodyModificationData.BodyLayer.SKIN, &"left_foot",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"feet", "res://assets/art/ui/anatomy/skin/feet_zoom.png"
		),
		_make_mod(
			&"base_right_foot", "Right Foot (Organic)",
			"Natural right tarsus and sole.",
			BodyModificationData.BodyLayer.SKIN, &"right_foot",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"feet", "res://assets/art/ui/anatomy/skin/feet_zoom.png"
		),
		# --- Layer 2: MUSCLES ---
		_make_mod(
			&"base_muscles", "Natural Striated Musculature",
			"Baseline skeletal muscle fibers, flexor tendons, and shoulder torque chains.",
			BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.64, 0.22, 0.24, 1.0),
			&"", "res://assets/art/ui/anatomy/body_muscles.png"
		),
		# --- Layer 3: ORGANS (6 Selectable Visceral Organs) ---
		_make_mod(
			&"base_heart", "Mortal Heart",
			"Unassisted four-chamber vascular pump.",
			BodyModificationData.BodyLayer.ORGANS, &"heart",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.78, 0.20, 0.24, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/heart.png", 0.05, 0.0, 0.0, 0.0
		),
		_make_mod(
			&"base_lungs", "Mortal Lungs",
			"Unfiltered respiratory lobes exposed to conduit spores.",
			BodyModificationData.BodyLayer.ORGANS, &"lungs",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.66, 0.34, 0.38, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/lungs.png", 0.0, 0.05, 0.05, 0.0
		),
		_make_mod(
			&"base_liver", "Mortal Liver",
			"Primary hepatic blood filter.",
			BodyModificationData.BodyLayer.ORGANS, &"liver",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.54, 0.20, 0.18, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/liver.png", 0.0, 0.10, 0.0, 0.0
		),
		_make_mod(
			&"base_stomach", "Mortal Stomach",
			"Gastric chamber processing bandages, stimulants, and emergency coagulants.",
			BodyModificationData.BodyLayer.ORGANS, &"stomach",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.68, 0.42, 0.34, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/stomach.png", 0.0, 0.0, 0.0, 0.05
		),
		_make_mod(
			&"base_intestine", "Intestinal Tract",
			"Coiled visceral absorption tract.",
			BodyModificationData.BodyLayer.ORGANS, &"intestine",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.64, 0.38, 0.36, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/intestine.png", 0.0, 0.08, 0.0, 0.05
		),
		_make_mod(
			&"base_thyroid", "Thyroid Gland",
			"Cervical endocrine regulator governing metabolic cadence.",
			BodyModificationData.BodyLayer.ORGANS, &"thyroid",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.76, 0.56, 0.36, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/thyroid.png", 0.0, 0.0, 0.05, 0.0
		),
		# --- Layer 4: BONES ---
		_make_mod(
			&"base_spine", "Vertebral Column & Skeletal Frame",
			"Baseline calcified skeleton and spinal axis.",
			BodyModificationData.BodyLayer.BONES, &"spine",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.91, 0.87, 0.81, 1.0),
			&"", "res://assets/art/ui/anatomy/body_bones.png"
		),
		# --- Layer 5: NERVOUS SYSTEM (SNP + SNC Extraction Graft) ---
		_make_mod(
			&"base_snp_nerves", "Peripheral Nerve Plexus (SNP)",
			"Unaugmented peripheral sensory and motor nerves.",
			BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.84, 0.70, 0.40, 1.0),
			&"", "res://assets/art/ui/anatomy/body_nervous_snp.png"
		),
		_make_mod(
			&"base_extraction_graft", "Single-Band Extraction Graft (SNC)",
			"Irreversible surgical-organic neural band tuner anchored inside the limbic-brainstem core.",
			BodyModificationData.BodyLayer.NERVOUS_SNC, &"extraction_graft",
			GameEnums.GraftType.BIO, true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 12, Color(0.45, 0.84, 0.62, 1.0),
			&"", "res://assets/art/ui/anatomy/brain/limbic.png"
		),
	]
	for mod: BodyModificationData in baseline:
		installed_mods[mod.slot_id] = mod

	# 6-segment baseline slots for modular layers (SKIN, MUSCLES, BONES, SNP)
	for layer_val: BodyModificationData.BodyLayer in MODULAR_LAYERS:
		for seg: GameEnums.AnatomicalSlot in MODULAR_SEGMENTS:
			var r_slot: StringName = make_regional_slot_id(layer_val, seg)
			var r_mod: BodyModificationData = _make_mod(
				StringName("base_%s" % String(r_slot)),
				"Human %s (%s)" % [get_layer_prefix(layer_val).capitalize(), String(GameEnums.get_slot_key(seg)).capitalize()],
				"Unmodified mortal anatomical segment.",
				layer_val,
				r_slot,
				GameEnums.GraftType.BIO,
				true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
				&"segment", "", 0.0, 0.0, 0.0, 0.0, true, false
			)
			r_mod.segment = seg
			installed_mods[r_slot] = r_mod

	# 6 baseline cortical SNC lobe slots
	for lobe_type: BrainLobeData.BrainLobeType in LOBE_ORDER:
		var c_slot: StringName = get_cortical_slot_for_lobe(lobe_type)
		var c_mod: BodyModificationData = _make_mod(
			StringName("base_%s" % String(c_slot)),
			"Unmodified Cortex (%s)" % String(c_slot),
			"Natural cortical tissue free of surgical or anomalous grafts.",
			BodyModificationData.BodyLayer.NERVOUS_SNC,
			c_slot,
			GameEnums.GraftType.BIO,
			true, 1, 0, 0.0, 0.0, 0, 0.0, 0.0, 0, Color(0.75, 0.68, 0.72, 1.0),
			&"cortex", "", 0.0, 0.0, 0.0, 0.0, false, false, int(lobe_type)
		)
		installed_mods[c_slot] = c_mod


func _init_upgrade_catalog() -> void:
	available_mods = [
		# Origin Option-A starter grafts (CATALOG_MEMORIES_ORIGINS.md)
		_make_mod(
			&"graft_bone_phalanges", "Sharpened Bone Phalanges [NECRO]",
			"Calcified ossuary fingers acting as an integrated field scalpel. +0.10 Sever Force (+7 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"right_hand",
			GameEnums.GraftType.NECRO, false, 1, 0, 0.04, 0.10, 0, 7.0, 0.0, 12, Color(0.84, 0.80, 0.72, 1.0),
			&"hands", "res://assets/art/ui/anatomy/skin/hands_zoom.png"
		),
		_make_mod(
			&"graft_vitrified_eye", "Vitrified Morgue Eye [NECRO]",
			"Preserves necroscopic clarity: spots fresh corpses behind doors and unmasks feigned death (+6 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			GameEnums.GraftType.NECRO, false, 1, 0, 0.05, 0.0, 0, 6.0, 0.0, 12, Color(0.60, 0.72, 0.68, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"graft_mercury_iris", "Liquid Mercury Iris [ONEIRIC]",
			"Reveals Theta-Delta vulnerabilities and dream fractures in living targets (+6 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			GameEnums.GraftType.ONEIRIC, false, 1, 0, 0.05, 0.0, 0, 6.0, 0.0, 12, Color(0.68, 0.56, 0.82, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"graft_silver_cornea", "Silver-Filament Cornea [SYNAPTIC]",
			"Reads micro-expressions and deceit in dialogues (+4 Diss, +3 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			GameEnums.GraftType.SYNAPTIC, false, 1, 0, 0.06, 0.0, 0, 3.0, 4.0, 12, Color(0.76, 0.82, 0.90, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"graft_hound_mucosa", "Hound Olfactory Mucosa [BIO]",
			"Detects blood trails and chemical traps behind sealed doors (+5 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"nose",
			GameEnums.GraftType.BIO, false, 1, 0, 0.04, 0.0, 0, 5.0, 0.0, 12, Color(0.48, 0.72, 0.52, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png", 0.0, 0.10
		),
		_make_mod(
			&"graft_brass_diaphragm_eye", "Brass Diaphragm Optic [CYBER]",
			"Precision iris shutter: +8% accuracy on small limbs and HEAD (+7 Diss).",
			BodyModificationData.BodyLayer.SKIN, &"right_eye",
			GameEnums.GraftType.CYBER, false, 1, 0, 0.08, 0.0, 0, 0.0, 7.0, 14, Color(0.78, 0.62, 0.34, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		# Standard catalog upgrades
		_make_mod(
			&"mod_chitin_skin", "Chitinous Dermal Plates [BIO]",
			"Dense keratin plates layered beneath skin. +14 Max HP, +1 DR (+6 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"epidermis",
			GameEnums.GraftType.BIO, false, 2, 14, 0.0, 0.0, 1, 6.0, 0.0, 12, Color(0.46, 0.56, 0.48, 1.0),
			&"", "res://assets/art/ui/anatomy/body_skin.png", 0.0, 0.0, 0.0, 0.0, true, true
		),
		_make_mod(
			&"mod_feline_left_eye", "Tapetum Nocturnal Eye [BIO]",
			"Mutated feline eye spliced into the left orbit. +6% Accuracy in darkness (+4 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			GameEnums.GraftType.BIO, false, 2, 0, 0.06, 0.0, 0, 4.0, 0.0, 12, Color(0.84, 0.74, 0.34, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"mod_brass_right_eye", "Clockwork Iris Lens [CYBER]",
			"Precision brass optical lens in right orbit. +8% Accuracy (+4 Diss).",
			BodyModificationData.BodyLayer.SKIN, &"right_eye",
			GameEnums.GraftType.CYBER, false, 2, 0, 0.08, 0.0, 0, 0.0, 4.0, 14, Color(0.76, 0.62, 0.34, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"mod_viper_left_canine", "Hollow Viper Fang [BIO]",
			"Venom-grooved serpent canine anchored in the left cuspid socket. +0.08 Sever (+5 Cor).",
			BodyModificationData.BodyLayer.SKIN, &"tooth_left_canine",
			GameEnums.GraftType.BIO, false, 2, 0, 0.0, 0.08, 0, 5.0, 0.0, 10, Color(0.42, 0.74, 0.52, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"mod_pneumatic_tendons", "Pneumatic Tendon Actuators [CYBER]",
			"Brass-and-wire flexor actuators across musculature. +10% Accuracy, +0.22 Sever (+12 Diss).",
			BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature",
			GameEnums.GraftType.CYBER, false, 2, 6, 0.10, 0.22, 0, 0.0, 12.0, 14, Color(0.76, 0.62, 0.34, 1.0),
			&"", "res://assets/art/ui/anatomy/body_muscles.png", 0.0, 0.0, 0.0, 0.0, true, true
		),
		_make_mod(
			&"mod_brass_heart", "Brass Systolic Valve Heart [CYBER]",
			"Clockwork systolic assist spliced beside the aorta. +22 Max HP, +20% Bleed Resist (+6 Diss).",
			BodyModificationData.BodyLayer.ORGANS, &"heart",
			GameEnums.GraftType.CYBER, false, 2, 22, 0.0, 0.0, 0, 0.0, 6.0, 16, Color(0.82, 0.64, 0.32, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/heart.png", 0.20, 0.0, 0.0, 0.0
		),
		_make_mod(
			&"mod_myco_filter_lungs", "Anti-Spore Fibrous Alveoli [BIO]",
			"Symbiotic fibrous alveoli neutralizing airborne rot. +10 Max HP, +1 DR, +25% Toxin Resist (+5 Cor).",
			BodyModificationData.BodyLayer.ORGANS, &"lungs",
			GameEnums.GraftType.BIO, false, 2, 10, 0.0, 0.0, 1, 5.0, 0.0, 12, Color(0.32, 0.68, 0.52, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/lungs.png", 0.0, 0.25, 0.15, 0.0
		),
		_make_mod(
			&"mod_ossified_spine", "Dense Ossified Marrow [BIO]",
			"Calcified vertebral struts resisting crushing trauma. +20 Max HP, +2 DR (+8 Cor).",
			BodyModificationData.BodyLayer.BONES, &"spine",
			GameEnums.GraftType.BIO, false, 2, 20, 0.0, 0.0, 2, 8.0, 0.0, 15, Color(0.86, 0.80, 0.70, 1.0),
			&"", "res://assets/art/ui/anatomy/body_bones.png", 0.0, 0.0, 0.0, 0.0, true, true
		),
		_make_mod(
			&"mod_myelin_conduit", "Silver Axonal Conduits [CYBER]",
			"Silver-insulated peripheral axons sharpening aim. +12% Accuracy, +0.10 Sever (+5 Diss).",
			BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes",
			GameEnums.GraftType.CYBER, false, 2, 0, 0.12, 0.10, 0, 0.0, 5.0, 14, Color(0.54, 0.72, 0.84, 1.0),
			&"", "res://assets/art/ui/anatomy/body_nervous_snp.png", 0.0, 0.0, 0.0, 0.0, true, true
		),
	]


func find_catalog_mod(mod_id: StringName) -> BodyModificationData:
	for mod: BodyModificationData in available_mods:
		if mod != null and mod.mod_id == mod_id:
			return mod
	return null


func _init_brain_lobes() -> void:
	var defs: Array[Dictionary] = [
		{
			"type": BrainLobeData.BrainLobeType.FRONTAL,
			"id": &"frontal",
			"name": "Frontal Lobe (Identity, Broca & Kinesis Control)",
			"desc": "Governs Sense of Self, Broca's speech production, Synaptic Stress resistance, and disciplined Kinesis channeling.",
			"plate": "res://assets/art/ui/anatomy/brain/frontal.png",
		},
		{
			"type": BrainLobeData.BrainLobeType.TEMPORAL,
			"id": &"temporal",
			"name": "Temporal Lobe (Hippocampus, Amygdala & Wernicke)",
			"desc": "Separates Internal Core Memories from foreign Exo-Memories, regulates Exo-Assimilation, and processes Wernicke speech comprehension.",
			"plate": "res://assets/art/ui/anatomy/brain/temporal.png",
		},
		{
			"type": BrainLobeData.BrainLobeType.PARIETAL,
			"id": &"parietal",
			"name": "Parietal Lobe (Somatosensory Cortex)",
			"desc": "Spatial body-mapping and anatomical precision. Governs limb targeting Accuracy, Sever Force, and Somatic Dissociation tolerance.",
			"plate": "res://assets/art/ui/anatomy/brain/parietal.png",
		},
		{
			"type": BrainLobeData.BrainLobeType.OCCIPITAL,
			"id": &"occipital",
			"name": "Occipital Lobe (Visual Cortex)",
			"desc": "Reads enemy anatomical integrity, detects Resonance weaknesses, spots environmental secrets, and resists visual hallucinations.",
			"plate": "res://assets/art/ui/anatomy/brain/occipital.png",
		},
		{
			"type": BrainLobeData.BrainLobeType.LIMBIC,
			"id": &"limbic",
			"name": "Limbic System (Neural Extraction Core)",
			"desc": "Houses the Single-Band Extraction Graft, drives neural resonance odds, and mediates primal instincts.",
			"plate": "res://assets/art/ui/anatomy/brain/limbic.png",
		},
		{
			"type": BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
			"id": &"cerebellum_brainstem",
			"name": "Cerebellum & Brainstem (Reflexes & Survival)",
			"desc": "Coordinates involuntary motor evasion, 0%-Lucidity Collapse survival thresholds, and autonomic reflexes.",
			"plate": "res://assets/art/ui/anatomy/brain/cerebellum_brainstem.png",
		},
	]
	for d: Dictionary in defs:
		var lobe: BrainLobeData = BrainLobeData.new()
		lobe.lobe_type = int(d["type"]) as BrainLobeData.BrainLobeType
		lobe.lobe_id = d["id"] as StringName
		lobe.name_key = String(d["name"])
		lobe.description_key = String(d["desc"])
		lobe.plate_path = String(d["plate"])
		lobe.upgrade_level = 0
		lobe.integrity = 100.0
		lobe.broca_integrity = 100.0
		lobe.wernicke_integrity = 100.0
		lobe.corruption_affinity = 0.0
		lobes[lobe.lobe_type] = lobe


func get_organ_slots() -> Array[StringName]:
	return ORGAN_SLOTS.duplicate()


func get_face_slots() -> Array[StringName]:
	return FACE_SLOTS.duplicate()


func get_hand_slots() -> Array[StringName]:
	return HAND_SLOTS.duplicate()


func get_foot_slots() -> Array[StringName]:
	return FOOT_SLOTS.duplicate()


func get_cortical_slots() -> Array[StringName]:
	return CORTICAL_SLOTS.duplicate()


func get_all_lobes_ordered() -> Array[BrainLobeData]:
	var out: Array[BrainLobeData] = []
	for lt: BrainLobeData.BrainLobeType in LOBE_ORDER:
		var lobe: BrainLobeData = get_lobe(lt)
		if lobe != null:
			out.append(lobe)
	return out


func get_mod_in_slot(slot_id: StringName) -> BodyModificationData:
	return installed_mods.get(slot_id, null) as BodyModificationData


func get_regional_mod(layer: BodyModificationData.BodyLayer, segment: GameEnums.AnatomicalSlot) -> BodyModificationData:
	return get_mod_in_slot(make_regional_slot_id(layer, segment))


func get_cortical_mod(lobe_type: BrainLobeData.BrainLobeType) -> BodyModificationData:
	return get_mod_in_slot(get_cortical_slot_for_lobe(lobe_type))


func get_mods_for_layer(layer: BodyModificationData.BodyLayer) -> Array[BodyModificationData]:
	var out: Array[BodyModificationData] = []
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and mod.layer == layer:
			out.append(mod)
	return out


func get_mods_for_sub_region(layer: BodyModificationData.BodyLayer, sub_region: StringName) -> Array[BodyModificationData]:
	var out: Array[BodyModificationData] = []
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and mod.layer == layer and mod.sub_region == sub_region:
			out.append(mod)
	return out


func get_available_upgrades_for_layer(layer: BodyModificationData.BodyLayer) -> Array[BodyModificationData]:
	var out: Array[BodyModificationData] = []
	for mod: BodyModificationData in available_mods:
		if mod == null or mod.layer != layer:
			continue
		var current: BodyModificationData = get_mod_in_slot(mod.slot_id)
		if current != null and current.mod_id == mod.mod_id:
			continue
		out.append(mod)
	return out


func get_lobe(lobe_type: BrainLobeData.BrainLobeType) -> BrainLobeData:
	return lobes.get(lobe_type, null) as BrainLobeData


func has_passive_tag(tag: StringName) -> bool:
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and not mod.is_baseline_human and tag in mod.passive_tags:
			return true
	return false


## Installs a single-segment regional graft on SKIN / MUSCLES / BONES / SNP (25% costs, 0.25 U-Curve weight).
func install_regional_graft(
	mod: BodyModificationData,
	segment: GameEnums.AnatomicalSlot,
	pay_obols: bool = true,
	apply_physiological_costs: bool = true
) -> bool:
	if mod == null or not (mod.layer in MODULAR_LAYERS):
		return false

	var r_slot: StringName = make_regional_slot_id(mod.layer, segment)
	var current: BodyModificationData = get_mod_in_slot(r_slot)
	if current != null and not current.is_baseline_human and current.mod_id == mod.mod_id:
		return false

	var regional_obol_cost: int = maxi(1, int(round(float(mod.obol_upgrade_cost) * 0.25))) if mod.obol_upgrade_cost > 0 else 0
	if pay_obols and regional_obol_cost > 0:
		if not GameState.spend_obols(regional_obol_cost):
			return false

	var copy: BodyModificationData = mod.duplicate(true) as BodyModificationData
	copy.is_baseline_human = false
	copy.is_regional_capable = true
	copy.is_full_layer = false
	copy.segment = segment
	copy.slot_id = r_slot
	copy.sub_region = &"segment"
	# Scale bonuses proportionally if mod was originally defined as full-layer
	if mod.is_full_layer:
		copy.max_hp_bonus = int(round(float(mod.max_hp_bonus) * 0.25))
		copy.accuracy_bonus = mod.accuracy_bonus * 0.25
		copy.sever_bonus = mod.sever_bonus * 0.25
		copy.damage_reduction = maxi(0, int(floor(float(mod.damage_reduction) * 0.25)))
		copy.corruption_cost = mod.corruption_cost * 0.25
		copy.dissociation_cost = mod.dissociation_cost * 0.25
		copy.instability_cost = mod.instability_cost * 0.25
		copy.self_erosion_cost = mod.self_erosion_cost * 0.25

	installed_mods[r_slot] = copy

	if apply_physiological_costs:
		_apply_graft_costs(copy)
	_recompute_player_max_hp()
	GameState.anatomy_changed.emit()
	return true


## Installs a full-layer graft (6/6 segments = 1.5 U-Curve weight), organ, face/extremity, or cortical SNC graft.
func install_or_replace_mod(
	mod: BodyModificationData,
	pay_obols: bool = true,
	apply_physiological_costs: bool = true
) -> bool:
	if mod == null or mod.slot_id.is_empty():
		return false

	# Cortical SNC graft auto-routing if target_lobe >= 0
	var target_slot: StringName = mod.slot_id
	if mod.layer == BodyModificationData.BodyLayer.NERVOUS_SNC and mod.target_lobe >= 0:
		target_slot = get_cortical_slot_for_lobe(mod.target_lobe as BrainLobeData.BrainLobeType)

	var current: BodyModificationData = get_mod_in_slot(target_slot)
	if current != null and current.mod_id == mod.mod_id and not current.is_baseline_human:
		return false
	if pay_obols and mod.obol_upgrade_cost > 0:
		if not GameState.spend_obols(mod.obol_upgrade_cost):
			return false

	var copy: BodyModificationData = mod.duplicate(true) as BodyModificationData
	copy.is_baseline_human = false
	copy.slot_id = target_slot

	if copy.layer in MODULAR_LAYERS and copy.sub_region == &"" and (
		target_slot == &"epidermis"
		or target_slot == &"upper_musculature"
		or target_slot == &"spine"
		or target_slot == &"peripheral_reflexes"
	):
		copy.is_full_layer = true
		installed_mods[target_slot] = copy
		# Populate all 6 segments with synchronized non-additive segment markers so U-Curve knows 6/6 are filled
		for seg: GameEnums.AnatomicalSlot in MODULAR_SEGMENTS:
			var seg_slot: StringName = make_regional_slot_id(copy.layer, seg)
			var seg_copy: BodyModificationData = copy.duplicate(true) as BodyModificationData
			seg_copy.slot_id = seg_slot
			seg_copy.segment = seg
			seg_copy.sub_region = &"segment_full_mirror"
			seg_copy.is_regional_capable = true
			seg_copy.is_full_layer = false
			seg_copy.max_hp_bonus = 0
			seg_copy.accuracy_bonus = 0.0
			seg_copy.sever_bonus = 0.0
			seg_copy.damage_reduction = 0
			seg_copy.consumable_efficacy_bonus = 0.0
			installed_mods[seg_slot] = seg_copy
	else:
		installed_mods[target_slot] = copy

	if target_slot == &"extraction_graft":
		extraction_graft_tier = clampi(copy.tier, 1, 3)

	if apply_physiological_costs:
		_apply_graft_costs(copy)

	_recompute_player_max_hp()
	GameState.anatomy_changed.emit()
	return true


func _apply_graft_costs(mod: BodyModificationData) -> void:
	if mod.corruption_cost > 0.0 and MindViceManager != null:
		MindViceManager.add_corruption(mod.corruption_cost)
	if mod.dissociation_cost > 0.0 and MindViceManager != null:
		MindViceManager.add_somatic_dissociation(mod.dissociation_cost)
	if mod.self_erosion_cost > 0.0:
		erode_sense_of_self(mod.self_erosion_cost)
	if mod.instability_cost > 0.0 and MetaSaveManager != null:
		var cur_instab: float = float(MetaSaveManager.eye_telemetry.get("false_vacuum_instability", 0.0))
		MetaSaveManager.eye_telemetry["false_vacuum_instability"] = cur_instab + mod.instability_cost


func _recompute_player_max_hp() -> void:
	if GameState == null:
		return
	var prev_max: int = GameState.player_max_hp
	var relic_hp: int = GameState.inventory_system.get_total_relic_max_hp_bonus() if GameState.inventory_system != null else 0
	var new_max: int = BASE_HUMAN_MAX_HP + get_total_max_hp_bonus() + relic_hp
	GameState.player_max_hp = new_max
	if new_max > prev_max:
		GameState.player_hp = mini(new_max, GameState.player_hp + (new_max - prev_max))
	else:
		GameState.player_hp = mini(new_max, GameState.player_hp)


## Counts non-baseline installed grafts (0 for a Pure Human Run).
func get_installed_graft_count() -> int:
	var count: int = 0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod == null or mod.is_baseline_human:
			continue
		if mod.sub_region == &"segment_full_mirror":
			continue
		count += 1
	return count


## U-Curve Solver (CATALOG_ANATOMY_GRAFTS.md Section 0.2 & 0.3):
## - Regional segment = 0.25 pts; Full modular layer (6/6) = 1.5 pts; Organ/Face/Hand/Foot/Cortical = 1.0 pt.
## - Safe Zone (1-3 net excess, +10% class synergy), Saturation I (4-6), Saturation II (7+),
##   Chimera Compensation (other types subtract 1:1 from excess),
##   Apotheosis (100% purity: >=10 grafts across >=4 layers + >=3 organs + >=2 face/extremities, or >=8 pure COSMIC).
func evaluate_graft_u_curve(player_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE) -> Dictionary:
	var points_by_type: Dictionary = {}
	for gt: int in GameEnums.GraftType.values():
		points_by_type[gt] = 0.0

	var total_graft_units: int = 0
	var layers_covered: Dictionary = {}
	var organs_covered: Dictionary = {}
	var face_extremities_covered: int = 0

	for slot_var: Variant in installed_mods.keys():
		var slot_id: StringName = slot_var as StringName
		var mod: BodyModificationData = installed_mods[slot_id] as BodyModificationData
		if mod == null or mod.is_baseline_human:
			continue
		if mod.sub_region == &"segment_full_mirror":
			continue

		var weight: float = mod.get_u_curve_weight()
		var gt_int: int = int(mod.graft_type)
		points_by_type[gt_int] = float(points_by_type.get(gt_int, 0.0)) + weight
		total_graft_units += 1
		layers_covered[int(mod.layer)] = true

		if mod.layer == BodyModificationData.BodyLayer.ORGANS and slot_id in ORGAN_SLOTS:
			organs_covered[slot_id] = true
		elif slot_id in FACE_SLOTS or slot_id in HAND_SLOTS or slot_id in FOOT_SLOTS:
			face_extremities_covered += 1

	var dominant_type: GameEnums.GraftType = GameEnums.GraftType.BIO
	var dominant_points: float = 0.0
	var total_points: float = 0.0
	for gt_int: int in points_by_type.keys():
		var pts: float = float(points_by_type[gt_int])
		total_points += pts
		if pts > dominant_points:
			dominant_points = pts
			dominant_type = gt_int as GameEnums.GraftType

	var other_points: float = maxf(0.0, total_points - dominant_points)
	var excess: float = maxf(0.0, dominant_points - other_points)

	var zone: StringName = &"ZERO_GRAFTS"
	var apotheosis_active: bool = false
	var apotheosis_title: String = ""
	var saturation_grade: int = 0
	var class_synergy_bonus: float = 0.0

	if total_graft_units > 0:
		var is_pure: bool = (other_points <= 0.0001)
		if is_pure:
			if dominant_type == GameEnums.GraftType.COSMIC and total_graft_units >= APOTHEOSIS_COSMIC_MIN_GRAFTS:
				apotheosis_active = true
			elif (
				dominant_type != GameEnums.GraftType.COSMIC
				and total_graft_units >= APOTHEOSIS_STANDARD_MIN_GRAFTS
				and layers_covered.size() >= 4
				and organs_covered.size() >= 3
				and face_extremities_covered >= 2
			):
				apotheosis_active = true

		if apotheosis_active:
			zone = &"APOTHEOSIS"
			apotheosis_title = _get_apotheosis_title(dominant_type)
		elif excess >= U_CURVE_SATURATION_G2_MIN:
			zone = &"SATURATION_GRADE_2"
			saturation_grade = 2
		elif excess > U_CURVE_SAFE_MAX_EXCESS:
			zone = &"SATURATION_GRADE_1"
			saturation_grade = 1
		else:
			zone = &"SAFE_ZONE"

		if (zone == &"SAFE_ZONE" or zone == &"APOTHEOSIS") and GameEnums.get_synergy_band_for_graft(dominant_type) == int(player_band):
			class_synergy_bonus = U_CURVE_CLASS_SYNERGY_BONUS

	return {
		"zone": zone,
		"dominant_type": dominant_type,
		"dominant_points": dominant_points,
		"other_points": other_points,
		"excess": excess,
		"saturation_grade": saturation_grade,
		"class_synergy_bonus": class_synergy_bonus,
		"apotheosis_active": apotheosis_active,
		"apotheosis_title": apotheosis_title,
		"total_graft_units": total_graft_units,
		"layers_covered": layers_covered.size(),
		"organs_covered": organs_covered.size(),
		"face_extremities_covered": face_extremities_covered,
		"points_by_type": points_by_type,
	}


static func _get_apotheosis_title(g_type: GameEnums.GraftType) -> String:
	match g_type:
		GameEnums.GraftType.BIO:
			return "Apex Simbiotico"
		GameEnums.GraftType.NECRO:
			return "Revenant Perfetto"
		GameEnums.GraftType.CYBER:
			return "Automa Sovrano"
		GameEnums.GraftType.SYNAPTIC:
			return "Corteccia Esposta"
		GameEnums.GraftType.ONEIRIC:
			return "Sognatore Lucido"
		GameEnums.GraftType.COSMIC:
			return "Osservatore Esterno"
	return ""


## Asymmetric 6-Lobe Boosted/Atrophied Classification (CATALOG_CORRUPTION_LOBES.md Section 2).
static func get_boosted_lobes_for_band(band: GameEnums.ExtractionBand) -> Array[BrainLobeData.BrainLobeType]:
	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL: # Druid
			return [
				BrainLobeData.BrainLobeType.PARIETAL,
				BrainLobeData.BrainLobeType.OCCIPITAL,
				BrainLobeData.BrainLobeType.LIMBIC,
			]
		GameEnums.ExtractionBand.POST_MORTEM: # Necromancer
			return [
				BrainLobeData.BrainLobeType.LIMBIC,
				BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
			]
		GameEnums.ExtractionBand.THETA_DELTA: # Oneirophage
			return [
				BrainLobeData.BrainLobeType.TEMPORAL,
				BrainLobeData.BrainLobeType.OCCIPITAL,
			]
		GameEnums.ExtractionBand.BETA_GAMMA: # Telepath
			return [
				BrainLobeData.BrainLobeType.FRONTAL,
				BrainLobeData.BrainLobeType.PARIETAL,
			]
		GameEnums.ExtractionBand.NONE: # Inextractor
			return [
				BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
				BrainLobeData.BrainLobeType.PARIETAL,
			]
	return []


static func get_atrophied_lobes_for_band(band: GameEnums.ExtractionBand) -> Array[BrainLobeData.BrainLobeType]:
	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL: # Druid
			return [
				BrainLobeData.BrainLobeType.FRONTAL,
				BrainLobeData.BrainLobeType.TEMPORAL,
			]
		GameEnums.ExtractionBand.POST_MORTEM: # Necromancer
			return [
				BrainLobeData.BrainLobeType.FRONTAL,
				BrainLobeData.BrainLobeType.PARIETAL,
			]
		GameEnums.ExtractionBand.THETA_DELTA: # Oneirophage
			return [
				BrainLobeData.BrainLobeType.FRONTAL,
				BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
			]
		GameEnums.ExtractionBand.BETA_GAMMA: # Telepath
			return [
				BrainLobeData.BrainLobeType.TEMPORAL,
				BrainLobeData.BrainLobeType.OCCIPITAL,
			]
		GameEnums.ExtractionBand.NONE: # Inextractor
			return [
				BrainLobeData.BrainLobeType.LIMBIC,
				BrainLobeData.BrainLobeType.TEMPORAL,
			]
	return []


func is_lobe_rank3_blocked(lobe_type: BrainLobeData.BrainLobeType) -> bool:
	var band: GameEnums.ExtractionBand = GameState.extraction_band if GameState != null else GameEnums.ExtractionBand.NONE
	var cor: float = MindViceManager.livello_corruzione if MindViceManager != null else 0.0
	return cor >= LOBE_RANK3_BLOCK_CORRUPTION and (lobe_type in get_atrophied_lobes_for_band(band))


func upgrade_extraction_mod(obol_cost: int = 12) -> bool:
	if extraction_graft_tier >= 3:
		return false
	if obol_cost > 0 and not GameState.spend_obols(obol_cost):
		return false
	extraction_graft_tier += 1
	var graft: BodyModificationData = get_mod_in_slot(&"extraction_graft")
	if graft != null:
		graft.tier = extraction_graft_tier
		graft.name_key = "Single-Band Extraction Graft [Tier %d/3]" % extraction_graft_tier
	GameState.anatomy_changed.emit()
	return true


func get_spell_rank(spell_id: StringName) -> int:
	return int(spell_ranks.get(spell_id, 1))


## Rank 1 -> Rank 3 Spell Upgrade (CATALOG_KINESIS.md Section 0).
## Invariant: ap_cost is NEVER reduced!
func upgrade_kinesis_spell(spell_id: StringName, obol_cost: int = 10) -> bool:
	var target_spell: KinesisSpellData = _find_unlocked_spell(spell_id)
	if target_spell == null:
		return false
	var cur_rank: int = get_spell_rank(spell_id)
	if cur_rank >= 3:
		return false

	var next_rank: int = cur_rank + 1
	# Rank 2 requires Frontal Lobe integrity >= 50%
	var frontal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.FRONTAL)
	if next_rank == 2 and frontal != null and frontal.integrity < 50.0:
		return false
	# Rank 3 requires pertinent Lobe upgrade_level >= 2 and not blocked by atrophy
	if next_rank == 3:
		var req_lobe: BrainLobeData = get_lobe(target_spell.required_lobe)
		if req_lobe != null and req_lobe.upgrade_level < 2:
			return false
		if is_lobe_rank3_blocked(target_spell.required_lobe):
			return false

	if obol_cost > 0 and not GameState.spend_obols(obol_cost):
		return false

	var original_ap: int = target_spell.ap_cost
	spell_ranks[spell_id] = next_rank
	if next_rank == 2:
		if target_spell.buffer_cost > 0:
			target_spell.buffer_cost = maxi(1, int(round(float(target_spell.buffer_cost) * (1.0 - target_spell.rank_2_buffer_discount))))
		if target_spell.corruption_cost > 0.0:
			target_spell.corruption_cost = maxf(0.0, target_spell.corruption_cost * (1.0 - target_spell.rank_2_corruption_discount))
		if target_spell.base_damage > 0:
			target_spell.base_damage = int(round(float(target_spell.base_damage) * target_spell.rank_2_power_multiplier))
		elif target_spell.sever_multiplier > 1.0:
			target_spell.sever_multiplier *= target_spell.rank_2_power_multiplier
		target_spell.base_accuracy = minf(1.0, target_spell.base_accuracy + target_spell.rank_2_accuracy_bonus)
	target_spell.ap_cost = original_ap # Hard invariant enforcement

	GameState.anatomy_changed.emit()
	return true


func _find_unlocked_spell(spell_id: StringName) -> KinesisSpellData:
	for kin: KinesisData in GameState.unlocked_kinesis:
		if kin == null:
			continue
		for sp: KinesisSpellData in kin.spells:
			if sp != null and sp.spell_id == spell_id:
				return sp
	return null


func upgrade_brain_lobe(lobe_type: BrainLobeData.BrainLobeType, obol_cost: int = 12) -> bool:
	var lobe: BrainLobeData = get_lobe(lobe_type)
	if lobe == null or lobe.upgrade_level >= 3:
		return false
	if lobe.upgrade_level == 2 and is_lobe_rank3_blocked(lobe_type):
		return false
	if obol_cost > 0 and not GameState.spend_obols(obol_cost):
		return false
	lobe.upgrade_level += 1
	sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
	GameState.anatomy_changed.emit()
	return true


## Exact Asymmetric 6-Lobe Curves (CATALOG_CORRUPTION_LOBES.md Section 2):
## Boosted: +0.35% efficacy per 1% Corruption (max +35%).
## Atrophied: -0.50% integrity per 1% Corruption (blocks Rank 3 if Corruption >= 50%).
func sync_lobe_corruption_from_mind_vice(corruption: float, band: GameEnums.ExtractionBand) -> void:
	var c: float = clampf(corruption, 0.0, 100.0)
	var boost_bonus: float = minf(0.35, c * LOBE_BOOST_PER_CORRUPTION_PCT)
	var atrophy_drop: float = c * LOBE_ATROPHY_PER_CORRUPTION_PCT
	var luc_loss: float = clampf((100.0 - MindViceManager.get_current_lucidity()) / 100.0, 0.0, 1.0)

	var boosted: Array[BrainLobeData.BrainLobeType] = get_boosted_lobes_for_band(band)
	var atrophied: Array[BrainLobeData.BrainLobeType] = get_atrophied_lobes_for_band(band)

	for lt: BrainLobeData.BrainLobeType in LOBE_ORDER:
		var lobe: BrainLobeData = get_lobe(lt)
		if lobe == null:
			continue
		var is_boosted: bool = lt in boosted
		var is_atrophied: bool = lt in atrophied

		var base_integrity: float = 100.0 + float(lobe.upgrade_level) * 4.0
		if is_atrophied:
			lobe.integrity = clampf(base_integrity - atrophy_drop, 5.0, 100.0)
		else:
			lobe.integrity = clampf(base_integrity - c * 0.10, 20.0, 100.0)

		if is_boosted:
			lobe.corruption_affinity = clampf(boost_bonus * 100.0, 0.0, 35.0)
		else:
			lobe.corruption_affinity = 0.0

		# Reset per-lobe stat outputs cleanly
		lobe.sense_bonus = 0.0
		lobe.sever_bonus = 0.0
		lobe.extraction_bonus = 0.0
		lobe.evasion_bonus = 0.0
		lobe.language_penalty = 0.0

		match lt:
			BrainLobeData.BrainLobeType.FRONTAL:
				lobe.integrity = clampf(lobe.integrity - permanent_self_erosion, 0.0, 100.0)
				lobe.broca_integrity = clampf(100.0 - (atrophy_drop if is_atrophied else c * 0.10) + float(lobe.upgrade_level) * 4.0, 5.0, 100.0)
				lobe.sense_bonus = float(lobe.upgrade_level) * 0.02 + (boost_bonus * 0.30 if is_boosted else 0.0)
			BrainLobeData.BrainLobeType.TEMPORAL:
				lobe.wernicke_integrity = clampf(100.0 - (atrophy_drop if is_atrophied else c * 0.10) + float(lobe.upgrade_level) * 4.0, 5.0, 100.0)
				lobe.extraction_bonus = float(lobe.upgrade_level) * 0.03 + (boost_bonus * 0.50 if is_boosted else 0.0)
			BrainLobeData.BrainLobeType.PARIETAL:
				lobe.sense_bonus = float(lobe.upgrade_level) * 0.04 + (boost_bonus * 0.40 if is_boosted else 0.0)
				lobe.sever_bonus = float(lobe.upgrade_level) * 0.05 + (boost_bonus * 0.40 if is_boosted else 0.0)
				lobe.dissociation_tolerance = clampf(0.10 + float(lobe.upgrade_level) * 0.08 + (boost_bonus * 0.30 if is_boosted else 0.0), 0.0, 0.60)
			BrainLobeData.BrainLobeType.OCCIPITAL:
				lobe.sense_bonus = float(lobe.upgrade_level) * 0.03 + (boost_bonus * 0.35 if is_boosted else 0.0)
				lobe.hallucination_index = clampf(luc_loss * 0.85 - float(lobe.upgrade_level) * 0.06, 0.0, 1.0)
			BrainLobeData.BrainLobeType.LIMBIC:
				lobe.extraction_bonus = float(lobe.upgrade_level) * 0.05 + (boost_bonus * 0.60 if is_boosted else 0.0)
				if band == GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
					lobe.language_penalty = clampf((atrophy_drop / 100.0) * 1.4, 0.0, 0.85)
			BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM:
				lobe.evasion_bonus = float(lobe.upgrade_level) * 0.04 + (boost_bonus * 0.35 if is_boosted else 0.0)
				lobe.collapse_resistance = clampf(0.15 + float(lobe.upgrade_level) * 0.12 + (boost_bonus * 0.30 if is_boosted else 0.0), 0.0, 0.75)

	sense_of_self = clampf(100.0 - permanent_self_erosion, 0.0, 100.0)


func erode_sense_of_self(amount: float) -> void:
	if amount <= 0.0:
		return
	var reduction: float = 0.0
	if GameState != null and GameState.inventory_system != null:
		for relic: RelicData in GameState.inventory_system.get_active_relics():
			reduction += relic.self_erosion_reduction
	var effective: float = amount * clampf(1.0 - reduction, 0.1, 1.0)
	permanent_self_erosion = clampf(permanent_self_erosion + effective, 0.0, 100.0)
	sense_of_self = clampf(100.0 - permanent_self_erosion, 0.0, 100.0)
	if MindViceManager != null and GameState != null:
		sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
		GameState.anatomy_changed.emit()


func get_sense_of_self_stage() -> GameEnums.SenseOfSelfStage:
	if sense_of_self >= 75.0:
		return GameEnums.SenseOfSelfStage.INTACT
	if sense_of_self >= 50.0:
		return GameEnums.SenseOfSelfStage.INFILTRATION
	if sense_of_self >= 25.0:
		return GameEnums.SenseOfSelfStage.FALSE_SELF
	return GameEnums.SenseOfSelfStage.EGO_DISSOLVED


func get_assimilated_damage_bonus() -> float:
	if get_sense_of_self_stage() == GameEnums.SenseOfSelfStage.FALSE_SELF or get_sense_of_self_stage() == GameEnums.SenseOfSelfStage.EGO_DISSOLVED:
		return 0.15
	return 0.0


func get_exo_assimilation_threshold() -> float:
	if GameState != null and GameState.extraction_band == GameEnums.ExtractionBand.THETA_DELTA:
		return EXO_ASSIMILATION_RATIO_ONEIROPHAGE
	return EXO_ASSIMILATION_RATIO_DEFAULT


## ADR-034 & CATALOG_CORRUPTION_LOBES.md Section 4:
## ExoRatio = total_exo_memories / (intact_core_memories * 20.0 + personal_buffer)
func get_exo_to_personal_ratio() -> float:
	var total_exo: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		total_exo += float(GameState.get_exo_memory(tag_val as GameEnums.ResonanceTag))

	var intact_core_count: int = 0
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and not mem.is_burned:
			intact_core_count += 1

	var total_personal_buf: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		total_personal_buf += float(GameState.get_experience(tag_val as GameEnums.ResonanceTag))

	var personal_mass: float = maxf(1.0, float(intact_core_count) * 20.0 + total_personal_buf)
	return total_exo / personal_mass


## Converts 20% of excess Exo-Memories into assimilated_exo_memories when ExoRatio >= 1.25 (1.00 Oneirophage).
func process_exo_assimilation() -> float:
	var threshold: float = get_exo_assimilation_threshold()
	var total_exo: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		total_exo += float(GameState.get_exo_memory(tag_val as GameEnums.ResonanceTag))

	var intact_core_count: int = 0
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and not mem.is_burned:
			intact_core_count += 1
	var total_personal_buf: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		total_personal_buf += float(GameState.get_experience(tag_val as GameEnums.ResonanceTag))
	var personal_mass: float = maxf(1.0, float(intact_core_count) * 20.0 + total_personal_buf)

	var ratio: float = total_exo / personal_mass
	if ratio < threshold:
		return 0.0

	var excess_exo: float = maxf(1.0, total_exo - (threshold * personal_mass))
	var to_convert: int = maxi(1, int(ceil(excess_exo * EXO_ASSIMILATION_EXCESS_SHARE)))
	var newly_assimilated: float = 0.0

	for tag_val: int in GameEnums.ResonanceTag.values():
		if to_convert <= 0:
			break
		var tag: GameEnums.ResonanceTag = tag_val as GameEnums.ResonanceTag
		var avail: int = GameState.get_exo_memory(tag)
		if avail <= 0:
			continue
		var take: int = mini(avail, to_convert)
		if GameState.spend_exo_memory(tag, take):
			newly_assimilated += float(take)
			to_convert -= take

	if newly_assimilated > 0.0:
		assimilated_exo_memories += newly_assimilated
		MindViceManager.add_corruption(minf(12.0, newly_assimilated * 0.35))
		sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
		GameState.anatomy_changed.emit()

	return newly_assimilated


## Uses assimilated Exo-Memories to pay personal spell quota (-4% Sense of Self, +3% Corruption).
func consume_assimilated_exo_for_cast(required_personal: float) -> float:
	if required_personal <= 0.0 or assimilated_exo_memories <= 0.0:
		return 0.0
	var used: float = minf(required_personal, assimilated_exo_memories)
	assimilated_exo_memories = maxf(0.0, assimilated_exo_memories - used)
	erode_sense_of_self(ASSIMILATED_SELF_EROSION_PER_CAST)
	MindViceManager.add_corruption(ASSIMILATED_CAST_CORRUPTION_SPIKE)
	sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
	GameState.anatomy_changed.emit()
	return used


func get_total_max_hp_bonus() -> int:
	var total: int = 0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and not mod.is_baseline_human:
			total += mod.max_hp_bonus
	return total


func get_total_accuracy_bonus() -> float:
	var total: float = 0.0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and not mod.is_baseline_human:
			total += mod.accuracy_bonus
	for lobe_var: Variant in lobes.values():
		var lobe: BrainLobeData = lobe_var as BrainLobeData
		if lobe != null:
			total += lobe.sense_bonus
	return total


func get_total_sever_bonus() -> float:
	var total: float = 0.0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and not mod.is_baseline_human:
			total += mod.sever_bonus
	for lobe_var: Variant in lobes.values():
		var lobe: BrainLobeData = lobe_var as BrainLobeData
		if lobe != null:
			total += lobe.sever_bonus
	return total


func get_total_damage_reduction() -> int:
	var total: int = 0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and not mod.is_baseline_human:
			total += mod.damage_reduction
	return total


func get_total_consumable_efficacy_bonus() -> float:
	var total: float = 0.0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null:
			total += mod.consumable_efficacy_bonus
	return total


func get_total_extraction_bonus() -> float:
	var graft_bonus: float = float(maxi(0, extraction_graft_tier - 1)) * 0.10
	var lobe_bonus: float = 0.0
	for lobe_var: Variant in lobes.values():
		var lobe: BrainLobeData = lobe_var as BrainLobeData
		if lobe != null:
			lobe_bonus += lobe.extraction_bonus
	return graft_bonus + lobe_bonus


func get_extraction_corruption_discount() -> float:
	return float(maxi(0, extraction_graft_tier - 1)) * 1.0


func get_language_integrity() -> float:
	var frontal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.FRONTAL)
	var temporal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.TEMPORAL)
	var broca: float = frontal.broca_integrity if frontal != null else 100.0
	var wernicke: float = temporal.wernicke_integrity if temporal != null else 100.0
	return minf(broca, wernicke)


func get_tissue_corruption_pct(slot_id: StringName) -> float:
	var mod: BodyModificationData = get_mod_in_slot(slot_id)
	var base_cor: float = MindViceManager.livello_corruzione
	if mod != null and mod.graft_type == GameEnums.GraftType.CYBER:
		return clampf(base_cor * 0.45 + MindViceManager.dissociazione_somatica * 0.75, 0.0, 100.0)
	return clampf(base_cor * 0.90 + (100.0 - sense_of_self) * 0.25, 0.0, 100.0)


func get_body_horror_intensity() -> float:
	var cor_ratio: float = MindViceManager.livello_corruzione / 100.0
	var dissoc_ratio: float = MindViceManager.dissociazione_somatica / 100.0
	var self_loss: float = (100.0 - sense_of_self) / 100.0
	return clampf(maxf(cor_ratio, maxf(dissoc_ratio * 0.8, self_loss)), 0.0, 1.0)


func serialize_state() -> Dictionary:
	var mods_list: Array[Dictionary] = []
	for slot_var: Variant in installed_mods.keys():
		var slot_id: StringName = slot_var as StringName
		var mod: BodyModificationData = installed_mods[slot_id] as BodyModificationData
		if mod == null or mod.is_baseline_human or mod.sub_region == &"segment_full_mirror":
			continue
		var ptags: Array[String] = []
		for pt: StringName in mod.passive_tags:
			ptags.append(String(pt))
		mods_list.append({
			"mod_id": String(mod.mod_id),
			"name_key": mod.name_key,
			"description_key": mod.description_key,
			"graft_type": int(mod.graft_type),
			"layer": int(mod.layer),
			"sub_region": String(mod.sub_region),
			"slot_id": String(slot_id),
			"is_regional_capable": mod.is_regional_capable,
			"is_full_layer": mod.is_full_layer,
			"segment": int(mod.segment),
			"target_lobe": mod.target_lobe,
			"tier": mod.tier,
			"max_hp_bonus": mod.max_hp_bonus,
			"accuracy_bonus": mod.accuracy_bonus,
			"evasion_bonus": mod.evasion_bonus,
			"sever_bonus": mod.sever_bonus,
			"damage_reduction": mod.damage_reduction,
			"corruption_cost": mod.corruption_cost,
			"dissociation_cost": mod.dissociation_cost,
			"passive_tags": ptags,
		})

	var lobe_levels: Dictionary = {}
	for lt: BrainLobeData.BrainLobeType in LOBE_ORDER:
		var lobe: BrainLobeData = get_lobe(lt)
		if lobe != null:
			lobe_levels[str(int(lt))] = lobe.upgrade_level

	var ranks_out: Dictionary = {}
	for sid: Variant in spell_ranks.keys():
		ranks_out[String(sid)] = int(spell_ranks[sid])

	return {
		"installed_grafts": mods_list,
		"lobe_levels": lobe_levels,
		"spell_ranks": ranks_out,
		"extraction_graft_tier": extraction_graft_tier,
		"assimilated_exo_memories": assimilated_exo_memories,
		"permanent_self_erosion": permanent_self_erosion,
	}


func deserialize_state(payload: Dictionary) -> void:
	reset_defaults()
	extraction_graft_tier = clampi(int(payload.get("extraction_graft_tier", 1)), 1, 3)
	assimilated_exo_memories = float(payload.get("assimilated_exo_memories", 0.0))
	permanent_self_erosion = float(payload.get("permanent_self_erosion", 0.0))

	var lobe_levels: Dictionary = payload.get("lobe_levels", {}) as Dictionary
	for k: Variant in lobe_levels.keys():
		var lt: BrainLobeData.BrainLobeType = int(k) as BrainLobeData.BrainLobeType
		var lobe: BrainLobeData = get_lobe(lt)
		if lobe != null:
			lobe.upgrade_level = clampi(int(lobe_levels[k]), 0, 3)

	var ranks_in: Dictionary = payload.get("spell_ranks", {}) as Dictionary
	for k: Variant in ranks_in.keys():
		spell_ranks[StringName(String(k))] = clampi(int(ranks_in[k]), 1, 3)

	for m_var: Variant in (payload.get("installed_grafts", []) as Array):
		if not (m_var is Dictionary):
			continue
		var md: Dictionary = m_var as Dictionary
		var mod: BodyModificationData = BodyModificationData.new()
		mod.mod_id = StringName(String(md.get("mod_id", "")))
		mod.name_key = String(md.get("name_key", ""))
		mod.description_key = String(md.get("description_key", ""))
		mod.graft_type = int(md.get("graft_type", 0)) as GameEnums.GraftType
		mod.is_baseline_human = false
		mod.layer = int(md.get("layer", 0)) as BodyModificationData.BodyLayer
		mod.sub_region = StringName(String(md.get("sub_region", "")))
		mod.slot_id = StringName(String(md.get("slot_id", "")))
		mod.is_regional_capable = bool(md.get("is_regional_capable", false))
		mod.is_full_layer = bool(md.get("is_full_layer", false))
		mod.segment = int(md.get("segment", 0)) as GameEnums.AnatomicalSlot
		mod.target_lobe = int(md.get("target_lobe", -1))
		mod.tier = int(md.get("tier", 1))
		mod.max_hp_bonus = int(md.get("max_hp_bonus", 0))
		mod.accuracy_bonus = float(md.get("accuracy_bonus", 0.0))
		mod.evasion_bonus = float(md.get("evasion_bonus", 0.0))
		mod.sever_bonus = float(md.get("sever_bonus", 0.0))
		mod.damage_reduction = int(md.get("damage_reduction", 0))
		mod.corruption_cost = float(md.get("corruption_cost", 0.0))
		mod.dissociation_cost = float(md.get("dissociation_cost", 0.0))
		for pt_var: Variant in (md.get("passive_tags", []) as Array):
			mod.passive_tags.append(StringName(String(pt_var)))
		if mod.is_regional_capable and not mod.is_full_layer and mod.sub_region == &"segment":
			install_regional_graft(mod, mod.segment, false, false)
		else:
			install_or_replace_mod(mod, false, false)

	sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
