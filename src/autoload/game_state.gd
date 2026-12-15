extends Node

## Authoritative run state singleton for Progetto Dimenticanza (Phase 2.5 Content Lock — Week 09A).
## Owns BodyAnatomySystem, InventorySystem, Direct Clinical Intake initialization, and Run State.

const MAX_UNLOCKED_KINESIS: int = 2
const MAX_CORE_MEMORIES: int = 6

signal state_reset()
signal obols_changed(new_amount: int)
signal experience_buffer_changed(tag: GameEnums.ResonanceTag, new_amount: int)
signal exo_memories_changed(tag: GameEnums.ResonanceTag, new_amount: int)
signal core_memory_burned(memory_id: StringName, tag: GameEnums.ResonanceTag)
signal extraction_band_tuned(band: GameEnums.ExtractionBand)
signal kinesis_unlocked(kinesis_id: StringName)
signal implant_equipped(implant_id: StringName)
signal narrative_flag_changed(flag_key: StringName, value: Variant)
signal anatomy_changed()
signal clinical_intake_completed(origin_id: StringName, macro_school: GameEnums.MacroKinesisSchool, used_option_a: bool)
signal kinesis_awakened(macro_school: GameEnums.MacroKinesisSchool)

var obols: int = 0
var player_max_hp: int = 100
var player_hp: int = 100
var consumables: Dictionary = {}
var experience_buffer: Dictionary = {}
var core_memories: Array[CoreMemoryData] = []
var exo_memories: Dictionary = {}
var origin_data: OriginData = null
var extraction_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE
var selected_macro_school: GameEnums.MacroKinesisSchool = GameEnums.MacroKinesisSchool.BIOKINESIS
var is_kinesis_awakened: bool = false
var latent_kinesis: KinesisData = null
var unlocked_kinesis: Array[KinesisData] = []
var equipped_implants: Array[ImplantData] = []
var klotho_carried: bool = false
var narrative_flags: Dictionary = {}
var discovered_notes: Array[Dictionary] = []
var anatomy_system: BodyAnatomySystem = BodyAnatomySystem.new()
var inventory_system: InventorySystem = InventorySystem.new()


func _ready() -> void:
	_init_tag_dictionaries()
	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)


func _on_mind_vice_updated(_l: float, _luc: float, _f: float, _t: MindViceManager.ThresholdState) -> void:
	if anatomy_system != null:
		anatomy_system.sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, extraction_band)


func _init_tag_dictionaries() -> void:
	for tag_value: int in GameEnums.ResonanceTag.values():
		if not experience_buffer.has(tag_value):
			experience_buffer[tag_value] = 0
		if not exo_memories.has(tag_value):
			exo_memories[tag_value] = 0


func reset_state() -> void:
	obols = 0
	player_max_hp = 100
	player_hp = 100
	consumables.clear()
	experience_buffer.clear()
	exo_memories.clear()
	_init_tag_dictionaries()
	core_memories.clear()
	origin_data = null
	extraction_band = GameEnums.ExtractionBand.NONE
	selected_macro_school = GameEnums.MacroKinesisSchool.BIOKINESIS
	is_kinesis_awakened = false
	latent_kinesis = null
	unlocked_kinesis.clear()
	equipped_implants.clear()
	klotho_carried = false
	narrative_flags.clear()
	discovered_notes.clear()
	if anatomy_system == null:
		anatomy_system = BodyAnatomySystem.new()
	else:
		anatomy_system.reset_defaults()
	if inventory_system == null:
		inventory_system = InventorySystem.new()
	else:
		inventory_system.reset_defaults()
	state_reset.emit()


func initialize_from_origin(origin: OriginData) -> void:
	reset_state()
	if origin == null:
		return

	origin_data = origin
	obols = maxi(0, origin.starting_obols)
	obols_changed.emit(obols)

	for implant: ImplantData in origin.starting_implants:
		if implant != null:
			equip_implant(implant)

	if origin.can_snc_tune and origin.extraction_band != GameEnums.ExtractionBand.NONE:
		set_extraction_band(origin.extraction_band)


## Direct Clinical Intake Initialization (CATALOG_MEMORIES_ORIGINS.md — Zero Questionnaire).
## Initializes Origin, Extraction Band, Macro-Kinesis School (3 Base Spells), Option A (Graft) vs Option B (0-Graft Tool),
## InventorySystem (starter weapon + armor), and MemoryChainManager (30 Operational Memories + 6 Core Memories).
func initialize_from_clinical_intake(
	origin: OriginData,
	macro_school: GameEnums.MacroKinesisSchool,
	use_option_a_graft: bool,
	option_a_graft_index: int = 0
) -> Dictionary:
	if origin == null:
		return { "ok": false, "reason": "NULL_ORIGIN" }

	reset_state()
	MindViceManager.reset_for_new_run()

	origin_data = origin
	selected_macro_school = macro_school
	obols = maxi(0, origin.starting_obols)
	obols_changed.emit(obols)

	if origin.can_snc_tune and origin.extraction_band != GameEnums.ExtractionBand.NONE:
		set_extraction_band(origin.extraction_band)
	else:
		extraction_band = GameEnums.ExtractionBand.NONE
		anatomy_system.sync_lobe_corruption_from_mind_vice(0.0, extraction_band)

	# 1. Starter Weapon & Baseline Clinical Coat (0 Grafts, 0 Corruption, 0 Dissociation)
	var starter_weapon: WeaponData = _build_starter_weapon(origin.starter_weapon_id, origin.starter_weapon_name)
	inventory_system.equip_weapon(starter_weapon)
	inventory_system.equip_armor(_build_starter_armor())

	# 2. Option A (Surgical Graft) vs Option B (Equivalent Tool — 0 Grafts Pure Human Run)
	var chosen_kit_id: StringName = origin.option_b_tool_id
	if use_option_a_graft and not origin.option_a_graft_ids.is_empty():
		var idx: int = clampi(option_a_graft_index, 0, origin.option_a_graft_ids.size() - 1)
		var graft_id: StringName = origin.option_a_graft_ids[idx]
		var graft_mod: BodyModificationData = anatomy_system.find_catalog_mod(graft_id)
		if graft_mod != null:
			anatomy_system.install_or_replace_mod(graft_mod, false, true)
			chosen_kit_id = graft_id
	else:
		var tool_item: ItemData = ItemData.new()
		tool_item.item_id = origin.option_b_tool_id
		tool_item.name_key = origin.option_b_label
		tool_item.description_key = origin.option_b_description
		tool_item.tier = 1
		tool_item.operational_memory_id = &"op_starter_kit"
		inventory_system.add_tool(origin.option_b_tool_id, 1, tool_item)

	# 3. Macro-Kinesis School + its 3 Base Spells (sealed until GameState.awaken_kinesis() — Week 09B prologue!)
	var starter_kinesis: KinesisData = build_macro_school_base_kinesis(macro_school)
	unlock_kinesis(starter_kinesis, false)
	is_kinesis_awakened = false

	# 4. 30 Initial Operational Memories + 6 Core Memories (MemoryChainManager)
	var beloved_name: String = origin.beloved_name_key if not origin.beloved_name_key.is_empty() else "Elena"
	MemoryChainManager.initialize_new_run_memories(origin.starter_weapon_id, chosen_kit_id, beloved_name)
	core_memories = MemoryChainManager.build_default_core_memories(beloved_name)

	# 5. Starter Clinical Supplies (synced across legacy dict + InventorySystem)
	add_consumable(&"bandage", 2)
	add_consumable(&"sedative", 1)

	set_narrative_flag(&"clinical_intake_completed", true)
	set_narrative_flag(&"pure_human_start", not use_option_a_graft)
	set_narrative_flag(&"kinesis_awakened", false)

	clinical_intake_completed.emit(origin.origin_id, macro_school, use_option_a_graft)
	return {
		"ok": true,
		"origin_id": origin.origin_id,
		"extraction_band": extraction_band,
		"macro_school": macro_school,
		"resonance_tag": GameEnums.get_tag_for_school(macro_school),
		"is_kinesis_awakened": is_kinesis_awakened,
		"used_option_a_graft": use_option_a_graft,
		"installed_graft_count": anatomy_system.get_installed_graft_count(),
		"operational_memories_count": MemoryChainManager.get_intact_operational_count(),
		"core_memories_count": core_memories.size(),
		"starter_weapon_id": starter_weapon.item_id,
		"chosen_kit_id": chosen_kit_id,
	}


## Unseals the chosen Macro-Kinesis School after the physical-only prologue event (ADR-032 / Week 09B).
func awaken_kinesis() -> bool:
	if is_kinesis_awakened:
		return false
	if unlocked_kinesis.is_empty():
		unlock_kinesis(build_macro_school_base_kinesis(selected_macro_school), false)
	is_kinesis_awakened = true
	set_narrative_flag(&"kinesis_awakened", true)
	kinesis_awakened.emit(selected_macro_school)
	return true


static func _build_starter_weapon(weapon_id: StringName, weapon_name: String) -> WeaponData:
	var w: WeaponData = WeaponData.new()
	w.item_id = weapon_id if not weapon_id.is_empty() else &"weapon_autopsy_scalpel"
	w.name_key = weapon_name if not weapon_name.is_empty() else "Autopsy Scalpel"
	w.operational_memory_id = &"op_starter_weapon"
	w.tier = 1
	w.valid_distances = [GameEnums.CombatDistance.MELEE]
	match w.item_id:
		&"weapon_autopsy_scalpel":
			w.base_damage = 9
			w.sever_multiplier = 1.3
			w.accuracy_modifier = 0.12
			w.special_effect_tags = [&"bleed", &"preserve_cranium"]
		&"weapon_light_blade":
			w.base_damage = 10
			w.sever_multiplier = 1.2
			w.accuracy_modifier = 0.08
		&"weapon_brass_stiletto":
			w.base_damage = 9
			w.sever_multiplier = 1.0
			w.armor_penetration = 0.40
			w.accuracy_modifier = 0.10
		&"weapon_harvest_sickle":
			w.base_damage = 12
			w.sever_multiplier = 1.4
			w.special_effect_tags = [&"anti_organic", &"tendon_cut"]
		&"weapon_heavy_brass_wrench":
			w.base_damage = 13
			w.sever_multiplier = 0.6
			w.special_effect_tags = [&"stagger", &"preserve_cranium"]
		_:
			w.base_damage = 10
			w.sever_multiplier = 1.0
	return w


static func _build_starter_armor() -> ArmorData:
	var a: ArmorData = ArmorData.new()
	a.item_id = &"armor_clinical_coat"
	a.name_key = "Reinforced Clinical Coat"
	a.operational_memory_id = &"op_armor_coat"
	a.tier = 1
	a.damage_reduction = 1
	a.evasion_modifier = 0.0
	a.quick_pocket_bonus = 1
	return a


## Builds a Macro-Kinesis School Resource with its 3 Base Spells from CATALOG_KINESIS.md Section 1.
static func build_macro_school_base_kinesis(school: GameEnums.MacroKinesisSchool) -> KinesisData:
	var kin: KinesisData = KinesisData.new()
	kin.macro_school = school
	kin.resonance_tag = GameEnums.get_tag_for_school(school)
	kin.name_key = GameEnums.get_school_display_name(school)
	kin.kinesis_id = StringName("school_%s" % kin.name_key.to_lower())
	kin.ap_cost_minor = 1
	kin.ap_cost_heavy = 2
	kin.buffer_cost = 8
	kin.base_damage = 14

	var s1: KinesisSpellData = KinesisSpellData.new()
	var s2: KinesisSpellData = KinesisSpellData.new()
	var s3: KinesisSpellData = KinesisSpellData.new()
	for sp: KinesisSpellData in [s1, s2, s3]:
		sp.macro_school = school
		sp.spell_tier = GameEnums.SpellTier.BASE

	match school:
		GameEnums.MacroKinesisSchool.BIOKINESIS:
			s1.spell_id = &"bio_blood_lance"; s1.name_key = "Lancia Ematica"; s1.ap_cost = 1; s1.base_damage = 13; s1.applies_bleed = true; s1.world_tags = [&"suture_flesh"]
			s2.spell_id = &"bio_dislocation"; s2.name_key = "Lussazione"; s2.ap_cost = 2; s2.base_damage = 14; s2.sever_multiplier = 1.5; s2.world_tags = [&"squeeze_vent"]
			s3.spell_id = &"bio_visceral_siphon"; s3.name_key = "Sifone Viscerale"; s3.ap_cost = 1; s3.base_damage = 10; s3.heals_self = 14; s3.corruption_cost = 4.0; s3.world_tags = [&"analyze_blood"]
		GameEnums.MacroKinesisSchool.ATMOKINESIS:
			s1.spell_id = &"atmo_thermal_pulse"; s1.name_key = "Impulso Termico"; s1.ap_cost = 1; s1.base_damage = 12; s1.world_tags = [&"power_circuit"]
			s2.spell_id = &"atmo_barometric_wave"; s2.name_key = "Onda Barometrica"; s2.ap_cost = 2; s2.base_damage = 16; s2.world_tags = [&"clear_spores", &"breach_wall"]
			s3.spell_id = &"atmo_pressurized_veil"; s3.name_key = "Velo Pressurizzato"; s3.ap_cost = 1; s3.base_damage = 0; s3.self_armor_bonus = 4; s3.requires_target = false; s3.world_tags = [&"resist_miasma"]
		GameEnums.MacroKinesisSchool.SPACEKINESIS:
			s1.spell_id = &"space_vector_yank"; s1.name_key = "Strappo Vettoriale"; s1.ap_cost = 1; s1.base_damage = 11; s1.world_tags = [&"pull_distant"]
			s2.spell_id = &"space_monomolecular_plane"; s2.name_key = "Piano Monomolecolare"; s2.ap_cost = 2; s2.base_damage = 15; s2.sever_multiplier = 1.75; s2.world_tags = [&"cut_metal"]
			s3.spell_id = &"space_gravitational_vice"; s3.name_key = "Morsa Gravitazionale"; s3.ap_cost = 1; s3.base_damage = 10; s3.world_tags = [&"press_plate", &"drop_rigging"]
		GameEnums.MacroKinesisSchool.CHRONOKINESIS:
			s1.spell_id = &"chrono_senescence"; s1.name_key = "Senescenza"; s1.ap_cost = 1; s1.base_damage = 11; s1.world_tags = [&"corrode_lock"]
			s2.spell_id = &"chrono_local_stasis"; s2.name_key = "Stasi Locale"; s2.ap_cost = 2; s2.base_damage = 8; s2.is_sure_hit = true; s2.world_tags = [&"freeze_corpse", &"halt_trap"]
			s3.spell_id = &"chrono_split_second"; s3.name_key = "Frazione di Secondo"; s3.ap_cost = 1; s3.base_damage = 0; s3.requires_target = false; s3.world_tags = [&"slow_patrol"]
		GameEnums.MacroKinesisSchool.MATERIOKINESIS:
			s1.spell_id = &"materio_suture_wire"; s1.name_key = "Filo di Sutura"; s1.ap_cost = 1; s1.base_damage = 11; s1.world_tags = [&"pick_lock", &"repair_valve"]
			s2.spell_id = &"materio_vitreous_laceration"; s2.name_key = "Lacerazione Vitrea"; s2.ap_cost = 2; s2.base_damage = 17; s2.world_tags = [&"shatter_case"]
			s3.spell_id = &"materio_brass_temper"; s3.name_key = "Tempra d'Ottone"; s3.ap_cost = 1; s3.base_damage = 0; s3.self_armor_bonus = 5; s3.requires_target = false; s3.world_tags = [&"weld_door"]
		GameEnums.MacroKinesisSchool.VOIDKINESIS:
			s1.spell_id = &"void_silent_cut"; s1.name_key = "Taglio Silente"; s1.ap_cost = 1; s1.base_damage = 12; s1.world_tags = [&"silence_zone"]
			s2.spell_id = &"void_motor_amnesia"; s2.name_key = "Amnesia Motoria"; s2.ap_cost = 2; s2.base_damage = 10; s2.world_tags = [&"erase_suspicion"]
			s3.spell_id = &"void_gaze"; s3.name_key = "Sguardo del Vuoto"; s3.ap_cost = 1; s3.base_damage = 13; s3.corruption_cost = 4.0; s3.world_tags = [&"reveal_void"]

	kin.spells = [s1, s2, s3]
	return kin


func _has_snc_blocking_implant() -> bool:
	for implant: ImplantData in equipped_implants:
		if implant != null and implant.blocks_snc_tuning:
			return true
	return false


func set_extraction_band(band: GameEnums.ExtractionBand) -> bool:
	if band == GameEnums.ExtractionBand.NONE:
		return false

	if origin_data != null and not origin_data.can_snc_tune:
		return false
	if _has_snc_blocking_implant():
		return false
	if extraction_band != GameEnums.ExtractionBand.NONE:
		return false

	extraction_band = band
	if anatomy_system != null:
		anatomy_system.sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, extraction_band)
	extraction_band_tuned.emit(extraction_band)
	return true


func unlock_kinesis(kinesis: KinesisData, auto_awaken: bool = true) -> bool:
	if kinesis == null:
		return false
	if unlocked_kinesis.size() >= MAX_UNLOCKED_KINESIS:
		return false
	for existing: KinesisData in unlocked_kinesis:
		if existing != null and existing.kinesis_id == kinesis.kinesis_id:
			return false
	unlocked_kinesis.append(kinesis)
	if auto_awaken:
		is_kinesis_awakened = true
	kinesis_unlocked.emit(kinesis.kinesis_id)
	return true


func burn_core_memory(memory_id: StringName) -> bool:
	for memory: CoreMemoryData in core_memories:
		if memory != null and memory.memory_id == memory_id:
			if memory.is_burned:
				return false
			memory.is_burned = true
			core_memory_burned.emit(memory.memory_id, memory.resonance_tag)
			return true
	return false


func add_experience(tag: GameEnums.ResonanceTag, amount: int) -> void:
	if amount <= 0:
		return
	var current: int = int(experience_buffer.get(tag, 0))
	experience_buffer[tag] = current + amount
	experience_buffer_changed.emit(tag, int(experience_buffer[tag]))


func spend_experience(tag: GameEnums.ResonanceTag, amount: int) -> bool:
	if amount < 0:
		return false
	var current: int = int(experience_buffer.get(tag, 0))
	if current < amount:
		return false
	experience_buffer[tag] = current - amount
	experience_buffer_changed.emit(tag, int(experience_buffer[tag]))
	return true


func get_experience(tag: GameEnums.ResonanceTag) -> int:
	return int(experience_buffer.get(tag, 0))


func add_exo_memory(tag: GameEnums.ResonanceTag, amount: int) -> void:
	if amount <= 0:
		return
	var current: int = int(exo_memories.get(tag, 0))
	exo_memories[tag] = current + amount
	exo_memories_changed.emit(tag, int(exo_memories[tag]))
	if anatomy_system != null:
		anatomy_system.process_exo_assimilation()


func spend_exo_memory(tag: GameEnums.ResonanceTag, amount: int) -> bool:
	if amount < 0:
		return false
	var current: int = int(exo_memories.get(tag, 0))
	if current < amount:
		return false
	exo_memories[tag] = current - amount
	exo_memories_changed.emit(tag, int(exo_memories[tag]))
	return true


func get_exo_memory(tag: GameEnums.ResonanceTag) -> int:
	return int(exo_memories.get(tag, 0))


func can_extract() -> bool:
	if origin_data != null and not origin_data.can_snc_tune:
		return false
	if _has_snc_blocking_implant():
		return false
	return extraction_band != GameEnums.ExtractionBand.NONE


func add_obols(amount: int) -> void:
	if amount <= 0:
		return
	obols += amount
	obols_changed.emit(obols)


func spend_obols(amount: int) -> bool:
	if amount < 0 or obols < amount:
		return false
	obols -= amount
	obols_changed.emit(obols)
	return true


func equip_implant(implant: ImplantData) -> bool:
	if implant == null:
		return false
	for existing: ImplantData in equipped_implants:
		if existing != null and existing.implant_id == implant.implant_id:
			return false
	equipped_implants.append(implant)
	implant_equipped.emit(implant.implant_id)
	return true


func set_narrative_flag(flag_key: StringName, value: Variant) -> void:
	narrative_flags[flag_key] = value
	narrative_flag_changed.emit(flag_key, value)


func get_narrative_flag(flag_key: StringName, default_value: Variant = null) -> Variant:
	return narrative_flags.get(flag_key, default_value)


func add_consumable(item_id: StringName, amount: int = 1) -> void:
	if amount <= 0:
		return
	var current: int = int(consumables.get(item_id, 0))
	consumables[item_id] = current + amount
	if inventory_system != null:
		inventory_system.add_consumable(item_id, amount)


func get_consumable_count(item_id: StringName) -> int:
	return int(consumables.get(item_id, 0))


func consume_item(item_id: StringName) -> bool:
	var current: int = get_consumable_count(item_id)
	if current <= 0:
		return false
	consumables[item_id] = current - 1
	if inventory_system != null and inventory_system.get_consumable_count(item_id) > 0:
		inventory_system.consumables[item_id] = inventory_system.get_consumable_count(item_id) - 1
	return true


func use_consumable_out_of_combat(item_id: StringName) -> String:
	if get_consumable_count(item_id) <= 0:
		return ""
	var efficacy_mult: float = 1.0 + (anatomy_system.get_total_consumable_efficacy_bonus() if anatomy_system != null else 0.0)
	match item_id:
		&"bandage":
			if player_hp >= player_max_hp:
				return "Vitality is already intact."
			if not consume_item(item_id):
				return ""
			var heal: int = int(round(30.0 * efficacy_mult))
			player_hp = mini(player_max_hp, player_hp + heal)
			anatomy_changed.emit()
			return "Applied Surgical Bandage (+%d Vitality)." % heal
		&"sedative":
			if MindViceManager.stress_sinaptico <= 0.0:
				return "Synaptic Stress is already calm."
			if not consume_item(item_id):
				return ""
			var soothe: float = round(25.0 * efficacy_mult)
			MindViceManager.recover_stress(soothe)
			anatomy_changed.emit()
			return "Ingested Clinical Sedative (-%d Synaptic Stress)." % int(soothe)
		_:
			return "Cannot be applied outside of combat."


func add_discovered_note(note_id: StringName, title: String, body: String) -> void:
	for existing: Dictionary in discovered_notes:
		if existing.get("id", &"") == note_id:
			existing["title"] = title
			existing["body"] = body
			return
	discovered_notes.append({
		"id": note_id,
		"title": title,
		"body": body,
	})


func get_key_items_list() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if bool(get_narrative_flag(&"has_brass_valve_key", false)):
		items.append({
			"id": &"brass_valve_key",
			"name": "Seized Brass Valve Key",
			"desc": "Recovered from a stiff corpse in Sector 1 Corridor. Fits the Sealed Reliquary inside the Refuge.",
		})
	if bool(get_narrative_flag(&"reliquary_unlocked", false)):
		items.append({
			"id": &"reliquary_seal_shard",
			"name": "Unsealed Reliquary Ledger",
			"desc": "Clinical record etched beneath the brass reliquary, bearing dates that predate the current cycle.",
		})
	return items
