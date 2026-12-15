class_name BodyAnatomySystem
extends RefCounted

## 5-Layer Modular Organism, 6 Visceral Organs, 6 Cerebral Lobes, Face/Extremities Slots
## & Exo-Memory Assimilation Engine (ADR-033, ADR-034, W08-F).
## All mutation APIs (install_or_replace_mod, upgrade_extraction_mod, upgrade_kinesis_spell,
## upgrade_brain_lobe) remain intact for Phase 3 Surgical Tables/Clinics while the StatusMenu
## Inspector operates strictly in Read-Only mode.

const BASE_HUMAN_MAX_HP: int = 100
const EXO_ASSIMILATION_RATIO_THRESHOLD: float = 1.25
const ASSIMILATED_SELF_EROSION_PER_UNIT: float = 2.2
const ASSIMILATED_CAST_CORRUPTION_SPIKE: float = 3.5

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


func _make_mod(
	id: StringName,
	name_k: String,
	desc_k: String,
	layer: BodyModificationData.BodyLayer,
	slot: StringName,
	cyber: bool,
	bio: bool,
	tier_val: int,
	hp_b: int,
	acc_b: float,
	sev_b: float,
	dr_b: int,
	dissoc: float,
	cost: int,
	tint: Color,
	sub_reg: StringName = &"",
	plate: String = "",
	bleed_r: float = 0.0,
	toxin_r: float = 0.0,
	stress_rec: float = 0.0,
	cons_eff: float = 0.0
) -> BodyModificationData:
	var m: BodyModificationData = BodyModificationData.new()
	m.mod_id = id
	m.name_key = name_k
	m.description_key = desc_k
	m.layer = layer
	m.sub_region = sub_reg
	m.slot_id = slot
	m.plate_path = plate
	m.is_cybernetic = cyber
	m.is_biological = bio
	m.tier = tier_val
	m.max_hp_bonus = hp_b
	m.accuracy_bonus = acc_b
	m.sever_bonus = sev_b
	m.damage_reduction = dr_b
	m.bleed_resist = bleed_r
	m.toxin_resist = toxin_r
	m.stress_recovery_bonus = stress_rec
	m.consumable_efficacy_bonus = cons_eff
	m.dissociation_cost = dissoc
	m.obol_upgrade_cost = cost
	m.visual_tint = tint
	return m


func _init_baseline_body_layers() -> void:
	var baseline: Array[BodyModificationData] = [
		# --- Layer 1: SKIN (Derma — Whole Body + Face/Hands/Feet independent slots) ---
		_make_mod(
			&"base_epidermis", "Human Epidermis",
			"Unmodified dermal tissue scarred by conduit humidity and surgical sutures.",
			BodyModificationData.BodyLayer.SKIN, &"epidermis",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"", "res://assets/art/ui/anatomy/body_skin.png"
		),
		# Face zoom (10 independent slots: 2 eyes, 2 ears, nose, tongue, 4 dentition slots)
		_make_mod(
			&"base_left_eye", "Left Eye (Organic)",
			"Mortal left ocular globe. Can be replaced independently with animal or optical grafts.",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.76, 0.80, 0.84, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_right_eye", "Right Eye (Organic)",
			"Mortal right ocular globe. Independently modifiable from the left eye.",
			BodyModificationData.BodyLayer.SKIN, &"right_eye",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.76, 0.80, 0.84, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_left_ear", "Left Ear (Auditory Pinna)",
			"Intact left external ear and tympanic membrane attuned to low conduit acoustics.",
			BodyModificationData.BodyLayer.SKIN, &"left_ear",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.82, 0.70, 0.62, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_right_ear", "Right Ear (Auditory Pinna)",
			"Intact right external ear. Supports independent acoustic or brass-diaphragm grafts.",
			BodyModificationData.BodyLayer.SKIN, &"right_ear",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.82, 0.70, 0.62, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_nose", "Nasal Cartilage & Olfactory Mucosa",
			"Baseline olfactory receptors capable of detecting rot, iron, and stagnant icore.",
			BodyModificationData.BodyLayer.SKIN, &"nose",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.82, 0.68, 0.60, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png", 0.0, 0.02
		),
		_make_mod(
			&"base_tongue", "Human Tongue & Taste Buds",
			"Unmodified lingual muscle governing speech articulation and chemical taste warning.",
			BodyModificationData.BodyLayer.SKIN, &"tongue",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.76, 0.34, 0.38, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_tooth_left_canine", "Left Canine Tooth",
			"Natural left upper cuspid. Independent socket for bio-punk fang or metallic implants.",
			BodyModificationData.BodyLayer.SKIN, &"tooth_left_canine",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.92, 0.89, 0.82, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_tooth_right_canine", "Right Canine Tooth",
			"Natural right upper cuspid. Independently swappable for venomous or serrated fangs.",
			BodyModificationData.BodyLayer.SKIN, &"tooth_right_canine",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.92, 0.89, 0.82, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_teeth_upper_arch", "Upper Dental Arch",
			"Mortal maxillary incisors and molars. Accepts surgical bone or steel dentition.",
			BodyModificationData.BodyLayer.SKIN, &"teeth_upper_arch",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.90, 0.86, 0.78, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"base_teeth_lower_arch", "Lower Dental Arch",
			"Mortal mandibular dentition. Can be reinforced independently of the upper arch.",
			BodyModificationData.BodyLayer.SKIN, &"teeth_lower_arch",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.90, 0.86, 0.78, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		# Hands zoom (2 independent slots)
		_make_mod(
			&"base_left_hand", "Left Hand (Organic)",
			"Natural left palm and phalanges. Governs off-hand grip and delicate extraction gestures.",
			BodyModificationData.BodyLayer.SKIN, &"left_hand",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"hands", "res://assets/art/ui/anatomy/skin/hands_zoom.png"
		),
		_make_mod(
			&"base_right_hand", "Right Hand (Organic)",
			"Natural dominant right hand. Primary weapon grip and anatomical cutting control.",
			BodyModificationData.BodyLayer.SKIN, &"right_hand",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"hands", "res://assets/art/ui/anatomy/skin/hands_zoom.png"
		),
		# Feet zoom (2 independent slots)
		_make_mod(
			&"base_left_foot", "Left Foot (Organic)",
			"Natural left tarsus and sole. Controls footing across slick blood and drainage grates.",
			BodyModificationData.BodyLayer.SKIN, &"left_foot",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"feet", "res://assets/art/ui/anatomy/skin/feet_zoom.png"
		),
		_make_mod(
			&"base_right_foot", "Right Foot (Organic)",
			"Natural right tarsus and sole. Independently supports prosthetic or talon grafts.",
			BodyModificationData.BodyLayer.SKIN, &"right_foot",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0),
			&"feet", "res://assets/art/ui/anatomy/skin/feet_zoom.png"
		),

		# --- Layer 2: MUSCLES ---
		_make_mod(
			&"base_muscles", "Natural Striated Musculature",
			"Baseline skeletal muscle fibers, flexor tendons, and shoulder torque chains.",
			BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.64, 0.22, 0.24, 1.0),
			&"", "res://assets/art/ui/anatomy/body_muscles.png"
		),

		# --- Layer 3: ORGANS (6 Selectable Visceral Organs with Individual Zoom Plates) ---
		_make_mod(
			&"base_heart", "Mortal Heart",
			"Unassisted four-chamber vascular pump. Governs Max HP vitality and arterial bleed resistance.",
			BodyModificationData.BodyLayer.ORGANS, &"heart",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.78, 0.20, 0.24, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/heart.png", 0.05, 0.0, 0.0, 0.0
		),
		_make_mod(
			&"base_lungs", "Mortal Lungs",
			"Unfiltered respiratory lobes exposed to conduit spores. Governs gas resistance and Synaptic Stress recovery.",
			BodyModificationData.BodyLayer.ORGANS, &"lungs",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.66, 0.34, 0.38, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/lungs.png", 0.0, 0.05, 0.05, 0.0
		),
		_make_mod(
			&"base_liver", "Mortal Liver",
			"Primary hepatic blood filter. Detoxifies sedatives, serums, and chemical Corruption spikes.",
			BodyModificationData.BodyLayer.ORGANS, &"liver",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.54, 0.20, 0.18, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/liver.png", 0.0, 0.10, 0.0, 0.0
		),
		_make_mod(
			&"base_stomach", "Mortal Stomach",
			"Gastric chamber processing bandages, stimulants, and emergency coagulants. Governs consumable efficacy.",
			BodyModificationData.BodyLayer.ORGANS, &"stomach",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.68, 0.42, 0.34, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/stomach.png", 0.0, 0.0, 0.0, 0.05
		),
		_make_mod(
			&"base_intestine", "Intestinal Tract",
			"Coiled visceral absorption tract. Resists parasitic infections, fungal rot, and visceral corruption.",
			BodyModificationData.BodyLayer.ORGANS, &"intestine",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.64, 0.38, 0.36, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/intestine.png", 0.0, 0.08, 0.0, 0.05
		),
		_make_mod(
			&"base_thyroid", "Thyroid Gland",
			"Cervical endocrine regulator governing metabolic cadence, targeting reactivity, and bodily stability.",
			BodyModificationData.BodyLayer.ORGANS, &"thyroid",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.76, 0.56, 0.36, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/thyroid.png", 0.0, 0.0, 0.05, 0.0
		),

		# --- Layer 4: BONES ---
		_make_mod(
			&"base_spine", "Vertebral Column & Skeletal Frame",
			"Baseline calcified skeleton and spinal axis supporting structural integrity and posture.",
			BodyModificationData.BodyLayer.BONES, &"spine",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.91, 0.87, 0.81, 1.0),
			&"", "res://assets/art/ui/anatomy/body_bones.png"
		),

		# --- Layer 5: NERVOUS SYSTEM (SNP Peripheral vs SNC Brain) ---
		_make_mod(
			&"base_snp_nerves", "Peripheral Nerve Plexus (SNP)",
			"Unaugmented peripheral sensory and motor nerves linking spine to limbs and weapons.",
			BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.84, 0.70, 0.40, 1.0),
			&"", "res://assets/art/ui/anatomy/body_nervous_snp.png"
		),
		_make_mod(
			&"base_extraction_graft", "Single-Band Extraction Graft (SNC)",
			"Irreversible surgical-organic neural band tuner anchored inside the limbic-brainstem core.",
			BodyModificationData.BodyLayer.NERVOUS_SNC, &"extraction_graft",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 12, Color(0.45, 0.84, 0.62, 1.0),
			&"", "res://assets/art/ui/anatomy/brain/limbic.png"
		),
	]
	for mod: BodyModificationData in baseline:
		installed_mods[mod.slot_id] = mod


func _init_upgrade_catalog() -> void:
	available_mods = [
		_make_mod(
			&"mod_chitin_skin", "Chitinous Dermal Graft [BIO]",
			"Dense scar-keratin plates layered beneath skin. +12 Max HP, +1 Damage Reduction.",
			BodyModificationData.BodyLayer.SKIN, &"epidermis",
			false, true, 2, 12, 0.0, 0.0, 1, 0.0, 12, Color(0.46, 0.56, 0.48, 1.0),
			&"", "res://assets/art/ui/anatomy/body_skin.png"
		),
		_make_mod(
			&"mod_feline_left_eye", "Tapetum Nocturnal Eye [BIO]",
			"Mutated animal left eye spliced into the orbit. +6% Accuracy in darkness.",
			BodyModificationData.BodyLayer.SKIN, &"left_eye",
			false, true, 2, 0, 0.06, 0.0, 0, 0.0, 12, Color(0.84, 0.74, 0.34, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"mod_brass_right_eye", "Clockwork Iris Lens [CYBER]",
			"Precision brass optical lens in right orbit. +8% Accuracy (+4 Dissociation).",
			BodyModificationData.BodyLayer.SKIN, &"right_eye",
			true, false, 2, 0, 0.08, 0.0, 0, 4.0, 14, Color(0.76, 0.62, 0.34, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"mod_viper_left_canine", "Hollow Viper Fang [BIO]",
			"Venom-grooved serpent canine anchored in the left cuspid socket. +0.08 Sever Force.",
			BodyModificationData.BodyLayer.SKIN, &"tooth_left_canine",
			false, true, 2, 0, 0.0, 0.08, 0, 0.0, 10, Color(0.42, 0.74, 0.52, 1.0),
			&"face", "res://assets/art/ui/anatomy/skin/face_zoom.png"
		),
		_make_mod(
			&"mod_pneumatic_tendons", "Pneumatic Tendon Weave [CYBER]",
			"Brass-and-wire flexor actuators across shoulders. +8% Accuracy, +0.15 Sever Force (+8 Dissociation).",
			BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature",
			true, false, 2, 6, 0.08, 0.15, 0, 8.0, 14, Color(0.76, 0.62, 0.34, 1.0),
			&"", "res://assets/art/ui/anatomy/body_muscles.png"
		),
		_make_mod(
			&"mod_brass_heart", "Auxiliary Brass-Valve Heart [CYBER]",
			"Clockwork systolic assist spliced beside the aorta. +22 Max HP, +20% Bleed Resist (+6 Dissociation).",
			BodyModificationData.BodyLayer.ORGANS, &"heart",
			true, false, 2, 22, 0.0, 0.0, 0, 6.0, 16, Color(0.82, 0.64, 0.32, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/heart.png", 0.20, 0.0, 0.0, 0.0
		),
		_make_mod(
			&"mod_myco_filter_lungs", "Spore-Filter Bronchial Mesh [BIO]",
			"Symbiotic fibrous alveoli neutralizing airborne rot. +10 Max HP, +1 DR, +25% Toxin Resist.",
			BodyModificationData.BodyLayer.ORGANS, &"lungs",
			false, true, 2, 10, 0.0, 0.0, 1, 0.0, 12, Color(0.32, 0.68, 0.52, 1.0),
			&"", "res://assets/art/ui/anatomy/organs/lungs.png", 0.0, 0.25, 0.15, 0.0
		),
		_make_mod(
			&"mod_ossified_spine", "Ossified Marrow Brace [BIO]",
			"Calcified vertebral struts resisting crushing trauma. +16 Max HP, +2 Damage Reduction.",
			BodyModificationData.BodyLayer.BONES, &"spine",
			false, true, 2, 16, 0.0, 0.0, 2, 0.0, 15, Color(0.86, 0.80, 0.70, 1.0),
			&"", "res://assets/art/ui/anatomy/body_bones.png"
		),
		_make_mod(
			&"mod_myelin_conduit", "Reflexive Myelin Conduit [CYBER]",
			"Silver-insulated peripheral axons sharpening aim. +10% Accuracy, +0.10 Sever (+5 Dissociation).",
			BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes",
			true, false, 2, 0, 0.10, 0.10, 0, 5.0, 14, Color(0.54, 0.72, 0.84, 1.0),
			&"", "res://assets/art/ui/anatomy/body_nervous_snp.png"
		),
	]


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
			"desc": "Houses the Single-Band Extraction Graft, drives neural resonance odds, and mediates the primal trade-off against human language.",
			"plate": "res://assets/art/ui/anatomy/brain/limbic.png",
		},
		{
			"type": BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
			"id": &"cerebellum_brainstem",
			"name": "Cerebellum & Brainstem (Reflexes & Survival)",
			"desc": "Coordinates involuntary motor evasion, 0%-Lucidity Collapse survival thresholds, and autonomic cardiac/respiratory reflexes.",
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


func get_all_lobes_ordered() -> Array[BrainLobeData]:
	var out: Array[BrainLobeData] = []
	for lt: BrainLobeData.BrainLobeType in LOBE_ORDER:
		var lobe: BrainLobeData = get_lobe(lt)
		if lobe != null:
			out.append(lobe)
	return out


func get_mod_in_slot(slot_id: StringName) -> BodyModificationData:
	return installed_mods.get(slot_id, null) as BodyModificationData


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


func install_or_replace_mod(mod: BodyModificationData, pay_obols: bool = true) -> bool:
	if mod == null or mod.slot_id.is_empty():
		return false
	var current: BodyModificationData = get_mod_in_slot(mod.slot_id)
	if current != null and current.mod_id == mod.mod_id:
		return false
	if pay_obols and mod.obol_upgrade_cost > 0:
		if not GameState.spend_obols(mod.obol_upgrade_cost):
			return false

	var copy: BodyModificationData = mod.duplicate(true) as BodyModificationData
	installed_mods[copy.slot_id] = copy
	if copy.slot_id == &"extraction_graft":
		extraction_graft_tier = clampi(copy.tier, 1, 3)

	if copy.dissociation_cost > 0.0:
		MindViceManager.add_somatic_dissociation(copy.dissociation_cost)

	var prev_max: int = GameState.player_max_hp
	var new_max: int = BASE_HUMAN_MAX_HP + get_total_max_hp_bonus()
	GameState.player_max_hp = new_max
	if new_max > prev_max:
		GameState.player_hp = mini(new_max, GameState.player_hp + (new_max - prev_max))
	else:
		GameState.player_hp = mini(new_max, GameState.player_hp)

	GameState.anatomy_changed.emit()
	return true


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


func upgrade_kinesis_spell(spell_id: StringName, obol_cost: int = 10) -> bool:
	var target_spell: KinesisSpellData = _find_unlocked_spell(spell_id)
	if target_spell == null:
		return false
	var cur_rank: int = get_spell_rank(spell_id)
	if cur_rank >= 3:
		return false
	if obol_cost > 0 and not GameState.spend_obols(obol_cost):
		return false

	var next_rank: int = cur_rank + 1
	spell_ranks[spell_id] = next_rank
	if target_spell.base_damage > 0:
		target_spell.base_damage += 4
	if target_spell.heals_self > 0:
		target_spell.heals_self += 6
	if target_spell.self_armor_bonus > 0:
		target_spell.self_armor_bonus += 2
	if target_spell.sever_multiplier > 1.0:
		target_spell.sever_multiplier += 0.15
	target_spell.base_accuracy = minf(0.98, target_spell.base_accuracy + 0.04)
	if next_rank >= 3 and target_spell.buffer_cost > 2:
		target_spell.buffer_cost -= 1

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
	if obol_cost > 0 and not GameState.spend_obols(obol_cost):
		return false
	lobe.upgrade_level += 1
	sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
	GameState.anatomy_changed.emit()
	return true


## ADR-033: Asymmetric 6-lobe corruption & enhancement curves driven by MindVice corruption + ExtractionBand.
func sync_lobe_corruption_from_mind_vice(corruption: float, band: GameEnums.ExtractionBand) -> void:
	var c: float = clampf(corruption, 0.0, 100.0)
	var ratio: float = c / 100.0
	var luc_loss: float = clampf((100.0 - MindViceManager.get_current_lucidity()) / 100.0, 0.0, 1.0)

	var frontal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.FRONTAL)
	var temporal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.TEMPORAL)
	var parietal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.PARIETAL)
	var occipital: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.OCCIPITAL)
	var limbic: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.LIMBIC)
	var stem: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM)

	# 1. Frontal (Identity, Broca & Kinesis Control)
	frontal.integrity = clampf(100.0 - permanent_self_erosion - ratio * 15.0 + float(frontal.upgrade_level) * 5.0, 5.0, 100.0)
	frontal.broca_integrity = clampf(100.0 - ratio * 12.0 + float(frontal.upgrade_level) * 5.0, 8.0, 100.0)
	frontal.corruption_affinity = clampf(c * 0.45 + permanent_self_erosion * 0.6, 0.0, 100.0)
	frontal.sense_bonus = float(frontal.upgrade_level) * 0.02
	frontal.extraction_bonus = 0.0
	frontal.language_penalty = 0.0

	# 2. Temporal (Hippocampus, Amygdala & Wernicke)
	temporal.integrity = clampf(100.0 - ratio * 18.0 - minf(25.0, assimilated_exo_memories * 0.8) + float(temporal.upgrade_level) * 5.0, 10.0, 100.0)
	temporal.wernicke_integrity = clampf(100.0 - ratio * 14.0 + float(temporal.upgrade_level) * 5.0, 8.0, 100.0)
	temporal.corruption_affinity = clampf(c * 0.55 + assimilated_exo_memories * 1.4, 0.0, 100.0)
	temporal.sense_bonus = 0.0
	temporal.extraction_bonus = float(temporal.upgrade_level) * 0.03
	temporal.language_penalty = 0.0

	# 3. Parietal (Somatosensory — Aiming, Sever & Dissociation Tolerance)
	parietal.integrity = clampf(100.0 - ratio * 10.0 + float(parietal.upgrade_level) * 4.0, 20.0, 100.0)
	parietal.corruption_affinity = c * 0.40
	parietal.sense_bonus = float(parietal.upgrade_level) * 0.04
	parietal.sever_bonus = float(parietal.upgrade_level) * 0.05
	parietal.dissociation_tolerance = clampf(0.10 + float(parietal.upgrade_level) * 0.08, 0.0, 0.50)

	# 4. Occipital (Visual Cortex — Enemy states, Resonance, Secrets, Hallucinations)
	occipital.integrity = clampf(100.0 - ratio * 12.0 + float(occipital.upgrade_level) * 4.0, 18.0, 100.0)
	occipital.corruption_affinity = c * 0.42
	occipital.sense_bonus = float(occipital.upgrade_level) * 0.03
	occipital.hallucination_index = clampf(luc_loss * 0.85 - float(occipital.upgrade_level) * 0.06, 0.0, 1.0)

	# 5. Limbic (Extraction Core & Primal Trade-off)
	limbic.integrity = clampf(100.0 - ratio * 10.0 + float(limbic.upgrade_level) * 4.0, 20.0, 100.0)
	limbic.corruption_affinity = c * 0.50
	limbic.sense_bonus = 0.0
	limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05
	limbic.language_penalty = 0.0

	# 6. Cerebellum & Brainstem (Reflexes, Evasion & Collapse Survival)
	stem.integrity = clampf(100.0 - ratio * 8.0 + float(stem.upgrade_level) * 4.0, 25.0, 100.0)
	stem.corruption_affinity = c * 0.30
	stem.evasion_bonus = float(stem.upgrade_level) * 0.04
	stem.collapse_resistance = clampf(0.15 + float(stem.upgrade_level) * 0.12, 0.0, 0.65)

	# Asymmetric Extraction Band Trade-Offs (ADR-033)
	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			# Druid: Broca/Wernicke language atrophies sharply <-> Parietal/Occipital Senses & Limbic Instinct surge!
			frontal.broca_integrity = clampf(100.0 - ratio * 65.0 + float(frontal.upgrade_level) * 6.0, 8.0, 100.0)
			temporal.wernicke_integrity = clampf(100.0 - ratio * 62.0 + float(temporal.upgrade_level) * 6.0, 8.0, 100.0)
			limbic.language_penalty = clampf(ratio * 0.75, 0.0, 0.85)
			parietal.sense_bonus = float(parietal.upgrade_level) * 0.04 + ratio * 0.11
			parietal.sever_bonus = float(parietal.upgrade_level) * 0.05 + ratio * 0.10
			parietal.corruption_affinity = clampf(c * 0.85, 0.0, 100.0)
			occipital.sense_bonus = float(occipital.upgrade_level) * 0.03 + ratio * 0.07
			limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05 + ratio * 0.18
			limbic.corruption_affinity = clampf(c * 0.95, 0.0, 100.0)
			stem.evasion_bonus = float(stem.upgrade_level) * 0.04 + ratio * 0.06

		GameEnums.ExtractionBand.BETA_GAMMA:
			# Telepath: Frontal ego boundary erodes <-> Occipital & Parietal acuity sharpen
			frontal.integrity = clampf(frontal.integrity - ratio * 35.0, 5.0, 100.0)
			parietal.sense_bonus = float(parietal.upgrade_level) * 0.04 + ratio * 0.10
			occipital.sense_bonus = float(occipital.upgrade_level) * 0.03 + ratio * 0.08
			limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05 + ratio * 0.12

		GameEnums.ExtractionBand.THETA_DELTA:
			# Oneirophage: Temporal waking clarity blurs <-> Limbic dream resonance expands
			temporal.integrity = clampf(temporal.integrity - ratio * 38.0, 10.0, 100.0)
			occipital.hallucination_index = clampf(occipital.hallucination_index + ratio * 0.20, 0.0, 1.0)
			limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05 + ratio * 0.20

		GameEnums.ExtractionBand.POST_MORTEM:
			# Necromancer: Limbic emotional warmth dulls <-> Temporal & Parietal surgical precision rises
			limbic.integrity = clampf(100.0 - ratio * 45.0, 10.0, 100.0)
			parietal.sense_bonus = float(parietal.upgrade_level) * 0.04 + ratio * 0.12
			parietal.sever_bonus = float(parietal.upgrade_level) * 0.05 + ratio * 0.12
			temporal.extraction_bonus = float(temporal.upgrade_level) * 0.03 + ratio * 0.16

		_:
			pass

	sense_of_self = frontal.integrity


## ADR-034: Ratio of total held Exo-Memories vs intact personal Core Memories + personal Buffer weight.
func get_exo_to_personal_ratio() -> float:
	var total_exo: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		total_exo += float(GameState.get_exo_memory(tag_val as GameEnums.ResonanceTag))

	var intact_core_weight: float = 0.0
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and not mem.is_burned:
			intact_core_weight += 12.0

	var total_personal_buf: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		total_personal_buf += float(GameState.get_experience(tag_val as GameEnums.ResonanceTag)) * 0.25

	var personal_mass: float = maxf(10.0, intact_core_weight + total_personal_buf)
	return total_exo / personal_mass


## ADR-034: Converts excess Exo-Memories into False Self assimilated_exo_memories when ratio >= 1.25.
func process_exo_assimilation() -> float:
	var ratio: float = get_exo_to_personal_ratio()
	if ratio < EXO_ASSIMILATION_RATIO_THRESHOLD:
		return 0.0

	var newly_assimilated: float = 0.0
	for tag_val: int in GameEnums.ResonanceTag.values():
		var tag: GameEnums.ResonanceTag = tag_val as GameEnums.ResonanceTag
		var avail: int = GameState.get_exo_memory(tag)
		if avail <= 0:
			continue
		var take: int = maxi(1, int(floor(float(avail) * 0.25)))
		if GameState.spend_exo_memory(tag, take):
			newly_assimilated += float(take)

	if newly_assimilated > 0.0:
		assimilated_exo_memories += newly_assimilated
		MindViceManager.add_corruption(minf(12.0, newly_assimilated * 0.35))
		sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
		GameState.anatomy_changed.emit()

	return newly_assimilated


## ADR-034: Uses assimilated Exo-Memories to pay personal spell quota, permanently eroding Sense of Self & spiking Corruption.
func consume_assimilated_exo_for_cast(required_personal: float) -> float:
	if required_personal <= 0.0 or assimilated_exo_memories <= 0.0:
		return 0.0
	var used: float = minf(required_personal, assimilated_exo_memories)
	assimilated_exo_memories = maxf(0.0, assimilated_exo_memories - used)
	permanent_self_erosion = minf(95.0, permanent_self_erosion + used * ASSIMILATED_SELF_EROSION_PER_UNIT)
	MindViceManager.add_corruption(ASSIMILATED_CAST_CORRUPTION_SPIKE)
	sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, GameState.extraction_band)
	GameState.anatomy_changed.emit()
	return used


func get_total_max_hp_bonus() -> int:
	var total: int = 0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null:
			total += mod.max_hp_bonus
	return total


func get_total_accuracy_bonus() -> float:
	var total: float = 0.0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null:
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
		if mod != null:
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
		if mod != null:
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
	if mod != null and mod.is_cybernetic:
		return clampf(base_cor * 0.45 + MindViceManager.dissociazione_somatica * 0.75, 0.0, 100.0)
	return clampf(base_cor * 0.90 + (100.0 - sense_of_self) * 0.25, 0.0, 100.0)


func get_body_horror_intensity() -> float:
	var cor_ratio: float = MindViceManager.livello_corruzione / 100.0
	var dissoc_ratio: float = MindViceManager.dissociazione_somatica / 100.0
	var self_loss: float = (100.0 - sense_of_self) / 100.0
	return clampf(maxf(cor_ratio, maxf(dissoc_ratio * 0.8, self_loss)), 0.0, 1.0)
