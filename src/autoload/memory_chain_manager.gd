extends Node

## Manages the 30 Initial Operational Memories, Dynamic Discoveries, Permanent Amnesia ("???" Masking),
## Parasite Memory Conversion (2 Wrong Exo -> 1 Parasite), 6 Core Memories, and Vicarious Overcast
## (CATALOG_MEMORIES_ORIGINS.md — Zero Telomeres, Phase 2.5 Content Lock).

const AMNESIA_MASK: String = "???"
const VICARIOUS_OVERCAST_COST: float = 40.0
const PARASITE_EXO_RATIO: int = 2
const PARASITE_SELF_EROSION: float = 4.0
const PARASITE_CORRUPTION_GAIN: float = 3.0
const VICARIOUS_SELF_EROSION: float = 12.0
const VICARIOUS_CORRUPTION_GAIN: float = 10.0

signal operational_memories_initialized(count: int)
signal operational_memory_granted(memory_id: StringName)
signal operational_memory_burned(memory_id: StringName)
signal parasite_memories_changed(new_count: int)
signal core_memory_burned(memory_id: StringName, tag: GameEnums.ResonanceTag)
signal vicarious_overcast_executed(units_burned: float)

## Ordered list of all Operational Memories (30 initial + runtime discoveries).
var operational_memories: Array[OperationalMemoryData] = []
var _op_index: Dictionary = {}
var _entity_to_memory: Dictionary = {}
var _forgotten_entities: Dictionary = {}
var _forgotten_domains: Dictionary = {}
var parasite_memories: int = 0


func _ready() -> void:
	if operational_memories.is_empty():
		initialize_new_run_memories()


func reset_and_initialize(
	starter_weapon_id: StringName = &"weapon_autopsy_scalpel",
	starter_kit_id: StringName = &"starter_kit_default",
	beloved_name: String = "Elena"
) -> void:
	initialize_new_run_memories(starter_weapon_id, starter_kit_id, beloved_name)


func initialize_new_run_memories(
	starter_weapon_id: StringName = &"weapon_autopsy_scalpel",
	starter_kit_id: StringName = &"starter_kit_default",
	beloved_name: String = "Elena"
) -> void:
	operational_memories.clear()
	_op_index.clear()
	_entity_to_memory.clear()
	_forgotten_entities.clear()
	_forgotten_domains.clear()
	parasite_memories = 0

	# --- A. Weapons & Common Equipment (6) ---
	_register_initial_op(
		&"op_starter_weapon", "Your Starting Weapon", GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[starter_weapon_id, &"starter_weapon"], []
	)
	_register_initial_op(
		&"op_starter_kit", "Your Starting Tool or Graft", GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[starter_kit_id, &"starter_kit"], []
	)
	_register_initial_op(
		&"op_weapon_bonesaw", "Surgical Bone Saw", GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[&"weapon_bonesaw"], []
	)
	_register_initial_op(
		&"op_weapon_nailgun", "Pneumatic Nailgun", GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[&"weapon_nailgun"], []
	)
	_register_initial_op(
		&"op_armor_coat", "Clinical Coats & Reinforced Smocks", GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[&"armor_clinical_coat", &"armor_morgue_coat", &"armor_waxed_apron"], []
	)
	_register_initial_op(
		&"op_tools_lockpick", "Lockpicks & Oil Lamps", GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[&"tool_brass_lockpick", &"tool_oil_lamp"], []
	)

	# --- B. Medicine, Vials & Chemical Roulette (8) ---
	_register_initial_op(
		&"op_item_bandage", "Sterile Bandage", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"bandage", &"item_bandage"], []
	)
	_register_initial_op(
		&"op_item_suture", "Clinical Suture Kit", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"suture_kit", &"item_suture"], []
	)
	_register_initial_op(
		&"op_item_splint", "Brass Splint", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"brass_splint", &"item_splint"], []
	)
	_register_initial_op(
		&"op_item_morphine", "Morphine Vial", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"morphine", &"item_morphine"], []
	)
	_register_initial_op(
		&"op_item_antidote", "Polyvalent Antidote", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"antidote", &"item_antidote"], []
	)
	_register_initial_op(
		&"op_item_sedative", "Chlorpromazine Sedative", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"sedative", &"item_sedative"], []
	)
	_register_initial_op(
		&"op_item_ether", "Ether Vial", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"ether_vial", &"item_ether"], []
	)
	_register_initial_op(
		&"op_item_inhaler", "Anti-Spore Inhaler", GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY,
		[&"anti_spore_inhaler", &"item_inhaler"], []
	)

	# --- C. Known Outer Ward Bestiary (7) ---
	_register_initial_op(
		&"op_enemy_rat", "Conduit Rat", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_rat", &"test_rat_mutant"], []
	)
	_register_initial_op(
		&"op_enemy_hound", "Flayed Hound", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_hound"], []
	)
	_register_initial_op(
		&"op_enemy_patient", "Sutured Patient", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_patient"], []
	)
	_register_initial_op(
		&"op_enemy_guard", "Warden of the Loom", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_guard"], []
	)
	_register_initial_op(
		&"op_enemy_sleepwalker", "Ether Sleepwalker", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_sleepwalker"], []
	)
	_register_initial_op(
		&"op_enemy_sporebearer", "Spore-Bearer", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_sporebearer"], []
	)
	_register_initial_op(
		&"op_enemy_nurse", "Morgue Orderly", GameEnums.OperationalMemoryCategory.BESTIARY,
		[&"enemy_nurse"], []
	)

	# --- D. World Reading, UI & Clinical Competencies (9) ---
	_register_initial_op(
		&"op_kinesis_base", "Grammar of Your Kinesis", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"kinesis_base"]
	)
	_register_initial_op(
		&"op_combat_odds", "Aim & Distance Appraisal", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"combat_odds"]
	)
	_register_initial_op(
		&"op_enemy_vitals", "Enemy Limb Integrity Appraisal", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"enemy_vitals"]
	)
	_register_initial_op(
		&"op_self_organs", "Telemetry of Your 6 Organs", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"self_organs"]
	)
	_register_initial_op(
		&"op_currency_oboli", "Value of Obols", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"currency_oboli"]
	)
	_register_initial_op(
		&"op_map_sector1", "Topography of Sector 1", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"map_sector1"]
	)
	_register_initial_op(
		&"op_lore_tela_rules", "Base Protocols of the Loom", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"lore_tela_rules"]
	)
	_register_initial_op(
		&"op_surgery_basics", "Common Graft Recognition", GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[], [&"surgery_basics"]
	)
	_register_initial_op(
		&"op_npc_elena_notes", "Notes & Habits of %s" % beloved_name, GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[&"npc_elena_notes"], [&"npc_elena_notes"]
	)

	operational_memories_initialized.emit(operational_memories.size())


func _register_initial_op(
	mem_id: StringName,
	title: String,
	cat: GameEnums.OperationalMemoryCategory,
	entities: Array[StringName],
	domains: Array[StringName]
) -> void:
	var m: OperationalMemoryData = OperationalMemoryData.new()
	m.memory_id = mem_id
	m.title_key = title
	m.description_key = title
	m.category = cat
	m.masked_entity_ids = entities
	m.masked_ui_domains = domains
	m.is_initial_baggage = true
	m.is_strong_experience = false
	m.is_burned = false
	operational_memories.append(m)
	_op_index[mem_id] = m
	for eid: StringName in entities:
		_entity_to_memory[eid] = mem_id


func build_default_core_memories(beloved_name: String = "Elena") -> Array[CoreMemoryData]:
	## Builds the exact 6 Core Memories from CATALOG_MEMORIES_ORIGINS.md Section 6.
	var defs: Array[Dictionary] = [
		{
			"id": &"core_affection_elena",
			"title": "The Face of %s" % beloved_name,
			"desc": "Her expression beside the ward gaslamp. Burning triggers face erasure and seals the affection ending.",
			"tag": GameEnums.ResonanceTag.AFFECTION,
			"beloved": true,
			"weight": 20.0,
			"amputation": &"face_erasure",
		},
		{
			"id": &"core_knowledge_craft",
			"title": "The Craft / Steady Hand",
			"desc": "Years of clinical training. Burning strips Origin technical bonuses and surgical dialogue insight.",
			"tag": GameEnums.ResonanceTag.KNOWLEDGE,
			"beloved": false,
			"weight": 15.0,
			"amputation": &"craft_loss",
		},
		{
			"id": &"core_passion_promise",
			"title": "The First Wound / The Promise",
			"desc": "The oath that kept you breathing. Burning dampens [PASSION] resonance and induces dialogue apathy.",
			"tag": GameEnums.ResonanceTag.PASSION,
			"beloved": false,
			"weight": 15.0,
			"amputation": &"apathy_lock",
		},
		{
			"id": &"core_space_home",
			"title": "The Road Home",
			"desc": "How the corridors used to connect. Burning fades explored map geometry.",
			"tag": GameEnums.ResonanceTag.SPACE,
			"beloved": false,
			"weight": 15.0,
			"amputation": &"map_fade",
		},
		{
			"id": &"core_time_last_day",
			"title": "The Last Day Before the Loom",
			"desc": "Before cycles began repeating. Burning renders clocks and temporal markers illegible.",
			"tag": GameEnums.ResonanceTag.TIME,
			"beloved": false,
			"weight": 15.0,
			"amputation": &"clock_erasure",
		},
		{
			"id": &"core_void_name",
			"title": "Your Own Name",
			"desc": "The syllables you answer to. Burning turns HUD identity into [NAMELESS] and forces Dissolution endings.",
			"tag": GameEnums.ResonanceTag.VOID,
			"beloved": false,
			"weight": 20.0,
			"amputation": &"nameless_hud",
		},
	]
	var out: Array[CoreMemoryData] = []
	for d: Dictionary in defs:
		var cm: CoreMemoryData = CoreMemoryData.new()
		cm.memory_id = d["id"] as StringName
		cm.title_key = String(d["title"])
		cm.description_key = String(d["desc"])
		cm.resonance_tag = int(d["tag"]) as GameEnums.ResonanceTag
		cm.is_beloved_anchor = bool(d["beloved"])
		cm.is_burned = false
		cm.forgetfulness_weight = float(d["weight"])
		cm.narrative_amputation_id = d["amputation"] as StringName
		out.append(cm)
	return out


## Dynamic acquisition of a new Operational Memory (items, bestiary, lore, strong experiences).
## Invariant: each concept unlocks AT MOST ONCE per run; burned memories can NEVER be re-learned.
func unlock_operational_memory(
	memory_id: StringName,
	title_key: String,
	category: GameEnums.OperationalMemoryCategory = GameEnums.OperationalMemoryCategory.DISCOVERY_EXPERIENCE,
	masked_entities: Array[StringName] = [],
	masked_domains: Array[StringName] = [],
	is_strong_experience: bool = false,
	description_key: String = ""
) -> bool:
	if memory_id.is_empty() or _op_index.has(memory_id):
		return false
	for eid: StringName in masked_entities:
		if _entity_to_memory.has(eid) or _forgotten_entities.has(eid):
			return false
	var m: OperationalMemoryData = OperationalMemoryData.new()
	m.memory_id = memory_id
	m.title_key = title_key
	m.description_key = description_key if not description_key.is_empty() else title_key
	m.category = category
	m.masked_entity_ids = masked_entities.duplicate()
	m.masked_ui_domains = masked_domains.duplicate()
	m.is_initial_baggage = false
	m.is_strong_experience = is_strong_experience
	m.is_burned = false
	operational_memories.append(m)
	_op_index[memory_id] = m
	for eid: StringName in masked_entities:
		_entity_to_memory[eid] = memory_id
	operational_memory_granted.emit(memory_id)
	return true


func grant_discovery_memory(
	memory_id: StringName,
	title_key: String,
	category: GameEnums.OperationalMemoryCategory = GameEnums.OperationalMemoryCategory.DISCOVERY_EXPERIENCE,
	masked_entities: Array[StringName] = [],
	masked_domains: Array[StringName] = [],
	is_strong_experience: bool = false
) -> bool:
	return unlock_operational_memory(
		memory_id, title_key, category, masked_entities, masked_domains, is_strong_experience
	)


## Registers a Strong Experience / Trauma Operational Memory (safe fuel that erases no UI/item knowledge).
func register_strong_experience(experience_id: StringName, title_key: String, description_key: String = "") -> bool:
	var mem_id: StringName = experience_id if String(experience_id).begins_with("op_exp_") else StringName("op_exp_%s" % String(experience_id))
	return unlock_operational_memory(
		mem_id,
		title_key,
		GameEnums.OperationalMemoryCategory.DISCOVERY_EXPERIENCE,
		[],
		[],
		true,
		description_key
	)


func try_unlock_for_item(item: ItemData) -> bool:
	if item == null or item.item_id.is_empty():
		return false
	if not item.operational_memory_id.is_empty() and _op_index.has(item.operational_memory_id):
		return false
	if _entity_to_memory.has(item.item_id) or _forgotten_entities.has(item.item_id):
		return false
	var cat: GameEnums.OperationalMemoryCategory = GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP
	if item is ConsumableData:
		cat = GameEnums.OperationalMemoryCategory.MEDICINE_ALCHEMY
	var mem_id: StringName = item.operational_memory_id if not item.operational_memory_id.is_empty() else StringName("op_item_%s" % String(item.item_id))
	return unlock_operational_memory(
		mem_id,
		item.name_key if not item.name_key.is_empty() else String(item.item_id),
		cat,
		[item.item_id],
		[]
	)


func try_unlock_for_graft(graft_id: StringName, graft_name: String = "") -> bool:
	if graft_id.is_empty():
		return false
	if _entity_to_memory.has(graft_id) or _forgotten_entities.has(graft_id):
		return false
	var mem_id: StringName = StringName("op_graft_%s" % String(graft_id))
	return unlock_operational_memory(
		mem_id,
		graft_name if not graft_name.is_empty() else String(graft_id),
		GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP,
		[graft_id],
		[]
	)


func try_unlock_for_enemy(enemy: EnemyData) -> bool:
	if enemy == null or enemy.enemy_id.is_empty():
		return false
	if not enemy.operational_memory_id.is_empty() and _op_index.has(enemy.operational_memory_id):
		return false
	if _entity_to_memory.has(enemy.enemy_id) or _forgotten_entities.has(enemy.enemy_id):
		return false
	var mem_id: StringName = enemy.operational_memory_id if not enemy.operational_memory_id.is_empty() else StringName("op_enemy_%s" % String(enemy.enemy_id))
	return unlock_operational_memory(
		mem_id,
		enemy.name_key if not enemy.name_key.is_empty() else String(enemy.enemy_id),
		GameEnums.OperationalMemoryCategory.BESTIARY,
		[enemy.enemy_id],
		[]
	)


func try_unlock_for_lore(lore_id: StringName, title_key: String, description_key: String = "") -> bool:
	if lore_id.is_empty():
		return false
	var mem_id: StringName = lore_id if String(lore_id).begins_with("op_lore_") else StringName("op_lore_%s" % String(lore_id))
	return unlock_operational_memory(
		mem_id,
		title_key,
		GameEnums.OperationalMemoryCategory.WORLD_UI_CLINICAL,
		[lore_id],
		[lore_id],
		false,
		description_key
	)


func serialize_state() -> Dictionary:
	var records: Array[Dictionary] = []
	for m: OperationalMemoryData in operational_memories:
		if m == null:
			continue
		var ents: Array[String] = []
		for e: StringName in m.masked_entity_ids:
			ents.append(String(e))
		var doms: Array[String] = []
		for d: StringName in m.masked_ui_domains:
			doms.append(String(d))
		records.append({
			"memory_id": String(m.memory_id),
			"title_key": m.title_key,
			"description_key": m.description_key,
			"category": int(m.category),
			"masked_entity_ids": ents,
			"masked_ui_domains": doms,
			"is_initial_baggage": m.is_initial_baggage,
			"is_strong_experience": m.is_strong_experience,
			"is_burned": m.is_burned,
		})
	return {
		"operational_memories": records,
		"parasite_memories": parasite_memories,
	}


func deserialize_state(payload: Dictionary) -> void:
	operational_memories.clear()
	_op_index.clear()
	_entity_to_memory.clear()
	_forgotten_entities.clear()
	_forgotten_domains.clear()
	parasite_memories = int(payload.get("parasite_memories", 0))

	var records: Array = payload.get("operational_memories", []) as Array
	for r_var: Variant in records:
		if not (r_var is Dictionary):
			continue
		var r: Dictionary = r_var as Dictionary
		var m: OperationalMemoryData = OperationalMemoryData.new()
		m.memory_id = StringName(String(r.get("memory_id", "")))
		m.title_key = String(r.get("title_key", ""))
		m.description_key = String(r.get("description_key", ""))
		m.category = int(r.get("category", 0)) as GameEnums.OperationalMemoryCategory
		m.is_initial_baggage = bool(r.get("is_initial_baggage", false))
		m.is_strong_experience = bool(r.get("is_strong_experience", false))
		m.is_burned = bool(r.get("is_burned", false))
		for e_var: Variant in (r.get("masked_entity_ids", []) as Array):
			var eid: StringName = StringName(String(e_var))
			m.masked_entity_ids.append(eid)
			_entity_to_memory[eid] = m.memory_id
			if m.is_burned:
				_forgotten_entities[eid] = true
		for d_var: Variant in (r.get("masked_ui_domains", []) as Array):
			var did: StringName = StringName(String(d_var))
			m.masked_ui_domains.append(did)
			if m.is_burned:
				_forgotten_domains[did] = true
		operational_memories.append(m)
		_op_index[m.memory_id] = m


func get_operational_memory(memory_id: StringName) -> OperationalMemoryData:
	return _op_index.get(memory_id, null) as OperationalMemoryData


func get_intact_operational_memories() -> Array[OperationalMemoryData]:
	var out: Array[OperationalMemoryData] = []
	for m: OperationalMemoryData in operational_memories:
		if m != null and not m.is_burned:
			out.append(m)
	return out


func get_intact_operational_count() -> int:
	return get_intact_operational_memories().size()


func get_burned_operational_count() -> int:
	var count: int = 0
	for m: OperationalMemoryData in operational_memories:
		if m != null and m.is_burned:
			count += 1
	return count


## Irreversibly burns an Operational Memory for the remainder of the run.
func burn_operational_memory(memory_id: StringName) -> bool:
	var m: OperationalMemoryData = get_operational_memory(memory_id)
	if m == null or m.is_burned:
		return false
	m.is_burned = true
	for eid: StringName in m.masked_entity_ids:
		_forgotten_entities[eid] = true
	for did: StringName in m.masked_ui_domains:
		_forgotten_domains[did] = true
	operational_memory_burned.emit(memory_id)
	return true


## "Smemorato, non cieco" Amnesia Masking API (CATALOG_MEMORIES_ORIGINS.md).
func is_entity_forgotten(entity_id: StringName) -> bool:
	return bool(_forgotten_entities.get(entity_id, false))


func is_domain_forgotten(domain_id: StringName) -> bool:
	return bool(_forgotten_domains.get(domain_id, false))


func mask_entity_label(entity_id: StringName, real_text: String, visual_appearance: String = "") -> String:
	if not is_entity_forgotten(entity_id):
		return real_text
	if not visual_appearance.is_empty():
		return "%s (%s)" % [AMNESIA_MASK, visual_appearance]
	return AMNESIA_MASK


func mask_domain_value(domain_id: StringName, real_value: String, suffix: String = "") -> String:
	if not is_domain_forgotten(domain_id):
		return "%s%s" % [real_value, suffix]
	return "%s%s" % [AMNESIA_MASK, suffix]


## Parasite Memory conversion: 2 Wrong-Tag Exo-Memories -> 1 Parasite Memory (blocked for Inextractor).
func convert_wrong_exo_to_parasite(
	wrong_tag: GameEnums.ResonanceTag,
	player_school_tag: GameEnums.ResonanceTag
) -> bool:
	if GameState.extraction_band == GameEnums.ExtractionBand.NONE:
		return false
	if wrong_tag == player_school_tag:
		return false
	if GameState.get_exo_memory(wrong_tag) < PARASITE_EXO_RATIO:
		return false
	if not GameState.spend_exo_memory(wrong_tag, PARASITE_EXO_RATIO):
		return false
	parasite_memories += 1
	parasite_memories_changed.emit(parasite_memories)
	return true


## Computes how many Operational Memories must be sacrificed for a given cast mode.
## - Inextractor (NONE): 1 (1 AP) / 2 (2 AP)
## - Extraction Paths Hybrid (with matching Exo): 1
## - Extraction Paths Pure Personal (0 Exo or player opts to save Exo): 2 (1 AP) / 3 (2 AP)
func get_required_operational_count(
	ap_cost: int,
	use_hybrid_exo: bool,
	is_inextractor: bool = false
) -> int:
	var clamped_ap: int = clampi(ap_cost, 1, 2)
	if is_inextractor:
		return clamped_ap
	if use_hybrid_exo:
		return 1
	return 2 if clamped_ap == 1 else 3


## Spends cast cost according to Phase 2.5 + Optional Exo-Memory economy:
## - Inextractor: 1 Op (1 AP) / 2 Op (2 AP), no Exo/Parasite.
## - Extraction Paths Hybrid: 1 Op (or 1 Parasite) + 1 matching Exo.
## - Extraction Paths Pure Personal (when 0 Exo or prefer_hybrid_exo == false): 2 Op (1 AP) / 3 Op (2 AP).
func pay_cast_cost(
	school_tag: GameEnums.ResonanceTag,
	ap_cost: int,
	chosen_op_memory_ids: Array[StringName] = [],
	use_parasite: bool = false,
	prefer_hybrid_exo: bool = true
) -> Dictionary:
	var is_inextractor: bool = (GameState.extraction_band == GameEnums.ExtractionBand.NONE)

	# 1. Inextractor: specialized pure personal cast (1 Op for 1 AP, 2 Op for 2 AP; no Exo/Parasite)
	if is_inextractor:
		if use_parasite:
			return { "ok": false, "reason": "INEXTRACTOR_NO_PARASITE" }
		var needed_inex: int = get_required_operational_count(ap_cost, false, true)
		var validated_inex: Array[StringName] = _validate_unique_intact_ids(chosen_op_memory_ids, needed_inex)
		if validated_inex.size() < needed_inex:
			return { "ok": false, "reason": "INSUFFICIENT_OPERATIONAL_MEMORIES", "required": needed_inex }
		for mid: StringName in validated_inex:
			burn_operational_memory(mid)
		return {
			"ok": true,
			"mode": &"inextractor_pure",
			"burned_operational_ids": validated_inex,
			"exo_spent": 0,
			"parasite_spent": 0,
		}

	# 2. Extraction Paths — Parasite Memory substitution (1 Parasite + 1 matching Exo)
	if use_parasite:
		if GameState.get_exo_memory(school_tag) < 1:
			return { "ok": false, "reason": "INSUFFICIENT_MATCHING_EXO_MEMORY" }
		if parasite_memories < 1:
			return { "ok": false, "reason": "NO_PARASITE_MEMORY" }
		GameState.spend_exo_memory(school_tag, 1)
		parasite_memories -= 1
		parasite_memories_changed.emit(parasite_memories)
		if GameState.anatomy_system != null:
			GameState.anatomy_system.erode_sense_of_self(PARASITE_SELF_EROSION)
		MindViceManager.add_corruption(PARASITE_CORRUPTION_GAIN)
		return {
			"ok": true,
			"mode": &"parasite_hybrid",
			"burned_operational_ids": [],
			"exo_spent": 1,
			"parasite_spent": 1,
		}

	# 3. Extraction Paths — Hybrid Mode (1 Operational + 1 matching Exo) when requested and Exo available
	var has_matching_exo: bool = GameState.get_exo_memory(school_tag) >= 1
	if prefer_hybrid_exo and has_matching_exo:
		var validated_hyb: Array[StringName] = _validate_unique_intact_ids(chosen_op_memory_ids, 1)
		if validated_hyb.is_empty():
			return { "ok": false, "reason": "NO_OPERATIONAL_MEMORY_SELECTED", "required": 1 }
		GameState.spend_exo_memory(school_tag, 1)
		burn_operational_memory(validated_hyb[0])
		return {
			"ok": true,
			"mode": &"hybrid",
			"burned_operational_ids": validated_hyb,
			"exo_spent": 1,
			"parasite_spent": 0,
		}

	# 4. Extraction Paths — Pure Personal Mode (0 Exo or player chose Pure): 2 Op (1 AP) / 3 Op (2 AP)
	var needed_pure: int = get_required_operational_count(ap_cost, false, false)
	var validated_pure: Array[StringName] = _validate_unique_intact_ids(chosen_op_memory_ids, needed_pure)
	if validated_pure.size() < needed_pure:
		return { "ok": false, "reason": "INSUFFICIENT_OPERATIONAL_MEMORIES", "required": needed_pure }
	for mid: StringName in validated_pure:
		burn_operational_memory(mid)
	return {
		"ok": true,
		"mode": &"pure_personal",
		"burned_operational_ids": validated_pure,
		"exo_spent": 0,
		"parasite_spent": 0,
	}


func _validate_unique_intact_ids(candidates: Array[StringName], required_count: int) -> Array[StringName]:
	var unique_ids: Array[StringName] = []
	for mid: StringName in candidates:
		var mem: OperationalMemoryData = get_operational_memory(mid)
		if mem == null or mem.is_burned or mid in unique_ids:
			return []
		unique_ids.append(mid)
		if unique_ids.size() >= required_count:
			break
	if unique_ids.size() < required_count:
		return []
	return unique_ids


## Standard Core Memory Overcast: burns 1 Core Memory permanently, adds Oblivion cap & Instability.
func execute_core_overcast(core_memory_id: StringName) -> Dictionary:
	var target: CoreMemoryData = null
	for cm: CoreMemoryData in GameState.core_memories:
		if cm != null and cm.memory_id == core_memory_id and not cm.is_burned:
			target = cm
			break
	if target == null:
		return { "ok": false, "reason": "CORE_MEMORY_UNAVAILABLE" }

	GameState.burn_core_memory(core_memory_id)
	MindViceManager.add_forgetfulness(target.forgetfulness_weight)
	core_memory_burned.emit(target.memory_id, target.resonance_tag)
	return {
		"ok": true,
		"memory_id": target.memory_id,
		"resonance_tag": target.resonance_tag,
		"forgetfulness_added": target.forgetfulness_weight,
		"amputation_id": target.narrative_amputation_id,
	}


## Vicarious Overcast (False Self — ADR-034): burns 40 Assimilated Exo-Memories instead of a Core Memory.
func execute_vicarious_overcast() -> Dictionary:
	if GameState.anatomy_system == null:
		return { "ok": false, "reason": "NO_ANATOMY_SYSTEM" }
	if GameState.anatomy_system.assimilated_exo_memories < VICARIOUS_OVERCAST_COST:
		return { "ok": false, "reason": "INSUFFICIENT_ASSIMILATED_EXO" }

	GameState.anatomy_system.assimilated_exo_memories = maxf(
		0.0,
		GameState.anatomy_system.assimilated_exo_memories - VICARIOUS_OVERCAST_COST
	)
	GameState.anatomy_system.erode_sense_of_self(VICARIOUS_SELF_EROSION)
	MindViceManager.add_corruption(VICARIOUS_CORRUPTION_GAIN)
	vicarious_overcast_executed.emit(VICARIOUS_OVERCAST_COST)
	return {
		"ok": true,
		"assimilated_burned": VICARIOUS_OVERCAST_COST,
		"self_erosion": VICARIOUS_SELF_EROSION,
		"corruption_added": VICARIOUS_CORRUPTION_GAIN,
	}
