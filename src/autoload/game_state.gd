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
signal city_phase_changed(new_phase: GameEnums.CityPhase)
signal hub_location_changed(zone: GameEnums.CityZone, location_id: StringName)
signal aristocrat_standing_changed(trust: int, enmity: int)
signal civil_war_updated(stance: GameEnums.CivilWarStance, balance: int, outcome: GameEnums.CivilWarOutcome)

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

# --- Week 10: Hub "La Galleria" Persistent State ---
var city_phase: GameEnums.CityPhase = GameEnums.CityPhase.PHASE_1_ROTTEN_PEACE
var current_city_zone: GameEnums.CityZone = GameEnums.CityZone.MIDCITY
var current_hub_location_id: StringName = &"mid_refuge"
var aristocrat_trust: int = 0
var aristocrat_enmity: int = 0
var abattoir_discovered: bool = false
var abattoir_vip_access: bool = false
var elite_abattoir_uses: int = 0
var legal_venue_habituation: Dictionary = {}
var sin_venue_habituation: Dictionary = {}
var abattoir_habituation: int = 0
var hub_saturation_used: int = 0
var civil_war_stance: GameEnums.CivilWarStance = GameEnums.CivilWarStance.NONE
var war_balance: int = 0
var war_objectives_completed: Dictionary = {}
var civil_war_outcome: GameEnums.CivilWarOutcome = GameEnums.CivilWarOutcome.UNDECIDED
var papa_nero_location_id: StringName = &"mid_galleria_plaza"
var beloved_false_flag_clued: bool = false
var confiscated_equipment: Dictionary = {}
var hub_storage_items: Array[StringName] = []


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
	city_phase = GameEnums.CityPhase.PHASE_1_ROTTEN_PEACE
	current_city_zone = GameEnums.CityZone.MIDCITY
	current_hub_location_id = &"mid_refuge"
	aristocrat_trust = 0
	aristocrat_enmity = 0
	abattoir_discovered = false
	abattoir_vip_access = false
	elite_abattoir_uses = 0
	legal_venue_habituation.clear()
	sin_venue_habituation.clear()
	abattoir_habituation = 0
	hub_saturation_used = 0
	civil_war_stance = GameEnums.CivilWarStance.NONE
	war_balance = 0
	war_objectives_completed.clear()
	civil_war_outcome = GameEnums.CivilWarOutcome.UNDECIDED
	papa_nero_location_id = &"mid_galleria_plaza"
	beloved_false_flag_clued = false
	confiscated_equipment.clear()
	hub_storage_items.clear()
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


## Loads the authentic SSOT Macro-Kinesis School Resource from data/kinesis/schools/school_<slug>.tres
## (3 Base Spells + 5 Extraction-Path Spells + 15 Specializations from CATALOG_KINESIS.md).
static func build_macro_school_base_kinesis(school: GameEnums.MacroKinesisSchool) -> KinesisData:
	var slug: String = GameEnums.get_school_display_name(school).to_lower()
	var tres_path: String = "res://data/kinesis/schools/school_%s.tres" % slug
	if ResourceLoader.exists(tres_path):
		var loaded: KinesisData = ResourceLoader.load(tres_path) as KinesisData
		if loaded != null:
			var dup_kin: KinesisData = loaded.duplicate(false) as KinesisData
			var base_copy: Array[KinesisSpellData] = []
			for sp: KinesisSpellData in loaded.spells:
				if sp != null:
					base_copy.append(sp.duplicate(true) as KinesisSpellData)
			var path_copy: Array[KinesisSpellData] = []
			for sp: KinesisSpellData in loaded.extraction_path_spells:
				if sp != null:
					path_copy.append(sp.duplicate(true) as KinesisSpellData)
			dup_kin.spells = base_copy
			dup_kin.extraction_path_spells = path_copy
			return dup_kin

	var kin: KinesisData = KinesisData.new()
	kin.macro_school = school
	kin.resonance_tag = GameEnums.get_tag_for_school(school)
	kin.name_key = GameEnums.get_school_display_name(school)
	kin.kinesis_id = StringName("school_%s" % slug)
	kin.ap_cost_minor = 1
	kin.ap_cost_heavy = 2
	kin.buffer_cost = 8
	kin.base_damage = 14
	return kin


## Returns the active combat/world grimoire for a KinesisData: its 3 Base Spells plus
## the matching Tier-1 Extraction-Path Spell for the protagonist's ExtractionBand (if present).
func get_active_combat_spells_for_kinesis(kin: KinesisData) -> Array[KinesisSpellData]:
	var out: Array[KinesisSpellData] = []
	if kin == null:
		return out
	for sp: KinesisSpellData in kin.spells:
		if sp != null:
			out.append(sp)
	for psp: KinesisSpellData in kin.extraction_path_spells:
		if psp != null and psp.required_band == extraction_band:
			out.append(psp)
			break
	return out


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


# ==============================================================================
# WEEK 10 — HUB "LA GALLERIA" STATE HELPERS & SERIALIZATION
# ==============================================================================

func set_city_phase(new_phase: GameEnums.CityPhase) -> void:
	if city_phase == new_phase:
		return
	city_phase = new_phase
	city_phase_changed.emit(city_phase)


func set_hub_location(zone: GameEnums.CityZone, location_id: StringName) -> void:
	current_city_zone = zone
	current_hub_location_id = location_id
	hub_location_changed.emit(current_city_zone, current_hub_location_id)


func add_aristocrat_trust(delta: int) -> void:
	aristocrat_trust = maxi(0, aristocrat_trust + delta)
	if aristocrat_trust >= 50:
		abattoir_vip_access = true
		abattoir_discovered = true
	aristocrat_standing_changed.emit(aristocrat_trust, aristocrat_enmity)


func add_aristocrat_enmity(delta: int) -> void:
	aristocrat_enmity = maxi(0, aristocrat_enmity + delta)
	aristocrat_standing_changed.emit(aristocrat_trust, aristocrat_enmity)


func is_core_memory_tag_burned(tag: GameEnums.ResonanceTag) -> bool:
	for cm: CoreMemoryData in core_memories:
		if cm != null and cm.resonance_tag == tag and cm.is_burned:
			return true
	return false


func serialize_hub_state() -> Dictionary:
	var storage_arr: Array[String] = []
	for sid: StringName in hub_storage_items:
		storage_arr.append(String(sid))
	return {
		"city_phase": int(city_phase),
		"current_city_zone": int(current_city_zone),
		"current_hub_location_id": String(current_hub_location_id),
		"aristocrat_trust": aristocrat_trust,
		"aristocrat_enmity": aristocrat_enmity,
		"abattoir_discovered": abattoir_discovered,
		"abattoir_vip_access": abattoir_vip_access,
		"elite_abattoir_uses": elite_abattoir_uses,
		"legal_venue_habituation": legal_venue_habituation.duplicate(true),
		"sin_venue_habituation": sin_venue_habituation.duplicate(true),
		"abattoir_habituation": abattoir_habituation,
		"hub_saturation_used": hub_saturation_used,
		"civil_war_stance": int(civil_war_stance),
		"war_balance": war_balance,
		"war_objectives_completed": war_objectives_completed.duplicate(true),
		"civil_war_outcome": int(civil_war_outcome),
		"papa_nero_location_id": String(papa_nero_location_id),
		"beloved_false_flag_clued": beloved_false_flag_clued,
		"hub_storage_items": storage_arr,
	}


func deserialize_hub_state(data: Dictionary) -> void:
	if data.is_empty():
		return
	city_phase = int(data.get("city_phase", 0)) as GameEnums.CityPhase
	current_city_zone = int(data.get("current_city_zone", 0)) as GameEnums.CityZone
	current_hub_location_id = StringName(String(data.get("current_hub_location_id", "mid_refuge")))
	aristocrat_trust = int(data.get("aristocrat_trust", 0))
	aristocrat_enmity = int(data.get("aristocrat_enmity", 0))
	abattoir_discovered = bool(data.get("abattoir_discovered", false))
	abattoir_vip_access = bool(data.get("abattoir_vip_access", false))
	elite_abattoir_uses = int(data.get("elite_abattoir_uses", 0))
	legal_venue_habituation = (data.get("legal_venue_habituation", data.get("legal_experience_habituation", {})) as Dictionary).duplicate(true)
	sin_venue_habituation = (data.get("sin_venue_habituation", data.get("sin_experience_habituation", {})) as Dictionary).duplicate(true)
	abattoir_habituation = int(data.get("abattoir_habituation", 0))
	hub_saturation_used = int(data.get("hub_saturation_used", 0))
	civil_war_stance = int(data.get("civil_war_stance", 0)) as GameEnums.CivilWarStance
	war_balance = clampi(int(data.get("war_balance", 0)), -100, 100)
	war_objectives_completed = (data.get("war_objectives_completed", {}) as Dictionary).duplicate(true)
	civil_war_outcome = int(data.get("civil_war_outcome", 0)) as GameEnums.CivilWarOutcome
	papa_nero_location_id = StringName(String(data.get("papa_nero_location_id", "mid_galleria_plaza")))
	beloved_false_flag_clued = bool(data.get("beloved_false_flag_clued", false))
	hub_storage_items.clear()
	for entry: Variant in (data.get("hub_storage_items", []) as Array):
		hub_storage_items.append(StringName(String(entry)))
