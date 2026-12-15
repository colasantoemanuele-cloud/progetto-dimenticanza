class_name BodyAnatomySystem
extends RefCounted

## 5-Layer Modular Organism, Cerebral Lobes & Exo-Memory Assimilation Engine (ADR-033, ADR-034).
## Manages SKIN / MUSCLES / ORGANS / BONES / NERVOUS (SNP & SNC), asymmetric lobe corruption
## per Extraction Band, extraction graft & spell upgrades, and False Self exo-assimilation.

const BASE_HUMAN_MAX_HP: int = 100
const EXO_ASSIMILATION_RATIO_THRESHOLD: float = 1.25
const ASSIMILATED_SELF_EROSION_PER_UNIT: float = 2.2
const ASSIMILATED_CAST_CORRUPTION_SPIKE: float = 3.5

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
	tint: Color
) -> BodyModificationData:
	var m: BodyModificationData = BodyModificationData.new()
	m.mod_id = id
	m.name_key = name_k
	m.description_key = desc_k
	m.layer = layer
	m.slot_id = slot
	m.is_cybernetic = cyber
	m.is_biological = bio
	m.tier = tier_val
	m.max_hp_bonus = hp_b
	m.accuracy_bonus = acc_b
	m.sever_bonus = sev_b
	m.damage_reduction = dr_b
	m.dissociation_cost = dissoc
	m.obol_upgrade_cost = cost
	m.visual_tint = tint
	return m


func _init_baseline_body_layers() -> void:
	var baseline: Array[BodyModificationData] = [
		_make_mod(
			&"base_epidermis", "Human Epidermis",
			"Unmodified dermal tissue scarred by conduit humidity.",
			BodyModificationData.BodyLayer.SKIN, &"epidermis",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.83, 0.71, 0.64, 1.0)
		),
		_make_mod(
			&"base_muscles", "Natural Musculature",
			"Baseline striated muscle fibers and tendons.",
			BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.64, 0.22, 0.24, 1.0)
		),
		_make_mod(
			&"base_heart", "Mortal Heart",
			"Unassisted four-chamber vascular pump.",
			BodyModificationData.BodyLayer.ORGANS, &"heart",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.76, 0.20, 0.24, 1.0)
		),
		_make_mod(
			&"base_lungs", "Mortal Lungs",
			"Unfiltered respiratory lobes exposed to conduit spores.",
			BodyModificationData.BodyLayer.ORGANS, &"lungs",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.66, 0.34, 0.36, 1.0)
		),
		_make_mod(
			&"base_spine", "Vertebral Column",
			"Baseline skeletal frame supporting motor posture.",
			BodyModificationData.BodyLayer.BONES, &"spine",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.91, 0.87, 0.81, 1.0)
		),
		_make_mod(
			&"base_snp_nerves", "Peripheral Nerve Plexus (SNP)",
			"Unaugmented peripheral sensory and motor nerves.",
			BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 0, Color(0.84, 0.70, 0.40, 1.0)
		),
		_make_mod(
			&"base_extraction_graft", "Single-Band Extraction Graft (SNC)",
			"Irreversible surgical-organic neural band tuner anchored at the brainstem.",
			BodyModificationData.BodyLayer.NERVOUS_SNC, &"extraction_graft",
			false, true, 1, 0, 0.0, 0.0, 0, 0.0, 12, Color(0.45, 0.84, 0.62, 1.0)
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
			false, true, 2, 12, 0.0, 0.0, 1, 0.0, 12, Color(0.46, 0.56, 0.48, 1.0)
		),
		_make_mod(
			&"mod_pneumatic_tendons", "Pneumatic Tendon Weave [CYBER]",
			"Brass-and-wire flexor actuators across shoulders. +8% Accuracy, +0.15 Sever Force (+8 Dissociation).",
			BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature",
			true, false, 2, 6, 0.08, 0.15, 0, 8.0, 14, Color(0.76, 0.62, 0.34, 1.0)
		),
		_make_mod(
			&"mod_brass_heart", "Auxiliary Brass-Valve Heart [CYBER]",
			"Clockwork systolic assist spliced beside the aorta. +22 Max HP (+6 Dissociation).",
			BodyModificationData.BodyLayer.ORGANS, &"heart",
			true, false, 2, 22, 0.0, 0.0, 0, 6.0, 16, Color(0.82, 0.64, 0.32, 1.0)
		),
		_make_mod(
			&"mod_myco_filter_lungs", "Spore-Filter Bronchial Mesh [BIO]",
			"Symbiotic fibrous alveoli neutralizing airborne rot. +10 Max HP, +1 Damage Reduction.",
			BodyModificationData.BodyLayer.ORGANS, &"lungs",
			false, true, 2, 10, 0.0, 0.0, 1, 0.0, 12, Color(0.32, 0.68, 0.52, 1.0)
		),
		_make_mod(
			&"mod_ossified_spine", "Ossified Marrow Brace [BIO]",
			"Calcified vertebral struts resisting crushing trauma. +16 Max HP, +2 Damage Reduction.",
			BodyModificationData.BodyLayer.BONES, &"spine",
			false, true, 2, 16, 0.0, 0.0, 2, 0.0, 15, Color(0.86, 0.80, 0.70, 1.0)
		),
		_make_mod(
			&"mod_myelin_conduit", "Reflexive Myelin Conduit [CYBER]",
			"Silver-insulated peripheral axons sharpening aim. +10% Accuracy, +0.10 Sever (+5 Dissociation).",
			BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes",
			true, false, 2, 0, 0.10, 0.10, 0, 5.0, 14, Color(0.54, 0.72, 0.84, 1.0)
		),
	]


func _init_brain_lobes() -> void:
	var defs: Array[Dictionary] = [
		{
			"type": BrainLobeData.BrainLobeType.FRONTAL_IDENTITY,
			"name": "Frontal Lobe (Identity / Self)",
			"desc": "Governs executive will and Sense of Self. Eroded by Exo-Memory Assimilation.",
		},
		{
			"type": BrainLobeData.BrainLobeType.LANGUAGE_BROCA_WERNICKE,
			"name": "Language Lobe (Broca / Wernicke)",
			"desc": "Governs human syntax and speech. Atrophies under Druid Limbic Corruption.",
		},
		{
			"type": BrainLobeData.BrainLobeType.TEMPORAL_HIPPOCAMPUS,
			"name": "Temporal / Hippocampus (Memories)",
			"desc": "Separates Internal Core Memories from foreign Exo-Memories.",
		},
		{
			"type": BrainLobeData.BrainLobeType.PARIETAL_OCCIPITAL_SENSES,
			"name": "Parietal-Occipital (Senses)",
			"desc": "Spatial targeting and sensory acuity. Sharpens combat Accuracy.",
		},
		{
			"type": BrainLobeData.BrainLobeType.LIMBIC_INSTINCT,
			"name": "Limbic Core & Brainstem (Instinct)",
			"desc": "Primal threat response and Extraction resonance stability.",
		},
	]
	for d: Dictionary in defs:
		var lobe: BrainLobeData = BrainLobeData.new()
		lobe.lobe_type = int(d["type"]) as BrainLobeData.BrainLobeType
		lobe.name_key = String(d["name"])
		lobe.description_key = String(d["desc"])
		lobe.upgrade_level = 0
		lobe.integrity = 100.0
		lobe.corruption_affinity = 0.0
		lobes[lobe.lobe_type] = lobe


func get_mod_in_slot(slot_id: StringName) -> BodyModificationData:
	return installed_mods.get(slot_id, null) as BodyModificationData


func get_mods_for_layer(layer: BodyModificationData.BodyLayer) -> Array[BodyModificationData]:
	var out: Array[BodyModificationData] = []
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null and mod.layer == layer:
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

	# Sync GameState player max HP cleanly while healing the gained delta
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


## ADR-033: Asymmetric lobe corruption & enhancement curves driven by MindVice corruption + ExtractionBand.
func sync_lobe_corruption_from_mind_vice(corruption: float, band: GameEnums.ExtractionBand) -> void:
	var c: float = clampf(corruption, 0.0, 100.0)
	var ratio: float = c / 100.0

	var frontal: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.FRONTAL_IDENTITY)
	var lang: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.LANGUAGE_BROCA_WERNICKE)
	var hippo: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.TEMPORAL_HIPPOCAMPUS)
	var senses: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.PARIETAL_OCCIPITAL_SENSES)
	var limbic: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.LIMBIC_INSTINCT)

	# Baseline values incorporating lobe upgrade ranks
	frontal.integrity = clampf(100.0 - permanent_self_erosion - ratio * 15.0 + float(frontal.upgrade_level) * 5.0, 5.0, 100.0)
	frontal.corruption_affinity = clampf(c * 0.45 + permanent_self_erosion * 0.6, 0.0, 100.0)
	frontal.sense_bonus = float(frontal.upgrade_level) * 0.02
	frontal.extraction_bonus = 0.0
	frontal.language_penalty = 0.0

	lang.integrity = clampf(100.0 - ratio * 12.0 + float(lang.upgrade_level) * 5.0, 10.0, 100.0)
	lang.corruption_affinity = c * 0.35
	lang.sense_bonus = 0.0
	lang.extraction_bonus = 0.0
	lang.language_penalty = 0.0

	hippo.integrity = clampf(100.0 - ratio * 18.0 - minf(25.0, assimilated_exo_memories * 0.8) + float(hippo.upgrade_level) * 5.0, 10.0, 100.0)
	hippo.corruption_affinity = clampf(c * 0.55 + assimilated_exo_memories * 1.4, 0.0, 100.0)
	hippo.sense_bonus = 0.0
	hippo.extraction_bonus = float(hippo.upgrade_level) * 0.03

	senses.integrity = clampf(100.0 - ratio * 10.0 + float(senses.upgrade_level) * 4.0, 20.0, 100.0)
	senses.corruption_affinity = c * 0.40
	senses.sense_bonus = float(senses.upgrade_level) * 0.04
	senses.extraction_bonus = 0.0

	limbic.integrity = clampf(100.0 - ratio * 10.0 + float(limbic.upgrade_level) * 4.0, 20.0, 100.0)
	limbic.corruption_affinity = c * 0.50
	limbic.sense_bonus = 0.0
	limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05

	# Asymmetric Extraction Band Trade-Offs (ADR-033)
	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			# Druid: Broca/Wernicke language atrophies sharply <-> Senses & Limbic Instinct surge!
			lang.integrity = clampf(100.0 - ratio * 65.0 + float(lang.upgrade_level) * 6.0, 8.0, 100.0)
			lang.corruption_affinity = clampf(c * 0.95, 0.0, 100.0)
			lang.language_penalty = clampf(ratio * 0.75, 0.0, 0.85)
			senses.sense_bonus = float(senses.upgrade_level) * 0.04 + ratio * 0.16
			senses.corruption_affinity = clampf(c * 0.85, 0.0, 100.0)
			limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05 + ratio * 0.18
			limbic.corruption_affinity = clampf(c * 0.95, 0.0, 100.0)

		GameEnums.ExtractionBand.BETA_GAMMA:
			# Telepath: Frontal ego boundary erodes <-> Language & Senses sharpen
			frontal.integrity = clampf(frontal.integrity - ratio * 35.0, 5.0, 100.0)
			lang.sense_bonus = ratio * 0.08
			senses.sense_bonus = float(senses.upgrade_level) * 0.04 + ratio * 0.14
			limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05 + ratio * 0.12

		GameEnums.ExtractionBand.THETA_DELTA:
			# Oneirophage: Hippocampus waking clarity blurs <-> Limbic dream resonance expands
			hippo.integrity = clampf(hippo.integrity - ratio * 38.0, 10.0, 100.0)
			limbic.extraction_bonus = float(limbic.upgrade_level) * 0.05 + ratio * 0.20

		GameEnums.ExtractionBand.POST_MORTEM:
			# Necromancer: Limbic emotional warmth dulls <-> Temporal & Parietal surgical precision rises
			limbic.integrity = clampf(100.0 - ratio * 45.0, 10.0, 100.0)
			senses.sense_bonus = float(senses.upgrade_level) * 0.04 + ratio * 0.15
			hippo.extraction_bonus = float(hippo.upgrade_level) * 0.03 + ratio * 0.16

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
	return total


func get_total_damage_reduction() -> int:
	var total: int = 0
	for mod_var: Variant in installed_mods.values():
		var mod: BodyModificationData = mod_var as BodyModificationData
		if mod != null:
			total += mod.damage_reduction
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
	var lang: BrainLobeData = get_lobe(BrainLobeData.BrainLobeType.LANGUAGE_BROCA_WERNICKE)
	return lang.integrity if lang != null else 100.0


func get_body_horror_intensity() -> float:
	var cor_ratio: float = MindViceManager.livello_corruzione / 100.0
	var dissoc_ratio: float = MindViceManager.dissociazione_somatica / 100.0
	var self_loss: float = (100.0 - sense_of_self) / 100.0
	return clampf(maxf(cor_ratio, maxf(dissoc_ratio * 0.8, self_loss)), 0.0, 1.0)
