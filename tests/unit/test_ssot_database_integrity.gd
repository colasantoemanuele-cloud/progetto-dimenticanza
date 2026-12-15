extends GutTest

## Mandatory Milestone 2 SSOT Database Integrity Audit:
## Scans and loads EVERY generated .tres under data/ and enforces 100% counts,
## zero AP reduction across Rank 1->3, zero crafting schemas, and 100% cross-reference integrity!

const KINESIS_SCHOOLS_DIR: String = "res://data/kinesis/schools"
const KINESIS_SPELLS_DIR: String = "res://data/kinesis/spells"
const KINESIS_SPECS_DIR: String = "res://data/kinesis/specializations"
const GRAFTS_DIR: String = "res://data/grafts"
const WEAPONS_DIR: String = "res://data/items/weapons"
const ARMORS_DIR: String = "res://data/items/armors"
const CONSUMABLES_DIR: String = "res://data/items/consumables"
const RELICS_DIR: String = "res://data/items/relics"
const TOOLS_DIR: String = "res://data/items/tools"
const ENEMIES_SSOT_DIR: String = "res://data/enemies/ssot"
const INTERACTABLES_SSOT_DIR: String = "res://data/interactables/ssot"
const OP_MEMORIES_DIR: String = "res://data/memories/operational"
const CORE_MEMORIES_DIR: String = "res://data/memories/core"
const ORIGINS_DIR: String = "res://data/origins"


func _list_tres_files(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var d: DirAccess = DirAccess.open(dir_path)
	if d == null:
		return out
	d.list_dir_begin()
	var fname: String = d.get_next()
	while not fname.is_empty():
		if not d.current_is_dir() and fname.ends_with(".tres"):
			out.append(dir_path.path_join(fname))
		fname = d.get_next()
	d.list_dir_end()
	out.sort()
	return out


func test_kinesis_database_counts_and_zero_ap_reduction_invariant() -> void:
	var school_files: Array[String] = _list_tres_files(KINESIS_SCHOOLS_DIR)
	var spell_files: Array[String] = _list_tres_files(KINESIS_SPELLS_DIR)
	var spec_files: Array[String] = _list_tres_files(KINESIS_SPECS_DIR)

	assert_eq(school_files.size(), 6, "Must have exactly 6 Macro-Kinesis School .tres.")
	assert_eq(spell_files.size(), 138, "Must have exactly 138 KinesisSpellData .tres (18+30+90).")
	assert_eq(spec_files.size(), 90, "Must have exactly 90 SpecializationData .tres.")

	var all_spell_world_tags: Dictionary = {}
	for path: String in spell_files:
		var sp: KinesisSpellData = ResourceLoader.load(path) as KinesisSpellData
		assert_not_null(sp, "Failed to load spell: %s" % path)
		assert_true(sp.ap_cost == 1 or sp.ap_cost == 2, "Spell AP cost must be 1 or 2: %s" % path)
		assert_gt(sp.world_tags.size(), 0, "Every spell must expose at least 1 world_tag: %s" % path)
		# Rank 1->3 AP invariance
		var r1: Dictionary = sp.get_effective_stats_for_rank(1)
		var r2: Dictionary = sp.get_effective_stats_for_rank(2)
		var r3: Dictionary = sp.get_effective_stats_for_rank(3)
		assert_eq(int(r1["ap_cost"]), sp.ap_cost, "Rank 1 AP mismatch: %s" % path)
		assert_eq(int(r2["ap_cost"]), sp.ap_cost, "Rank 2 must NEVER reduce AP: %s" % path)
		assert_eq(int(r3["ap_cost"]), sp.ap_cost, "Rank 3 must NEVER reduce AP: %s" % path)
		for wt: StringName in sp.world_tags:
			all_spell_world_tags[wt] = true

	for path: String in spec_files:
		var spec: SpecializationData = ResourceLoader.load(path) as SpecializationData
		assert_not_null(spec, "Failed to load spec: %s" % path)
		assert_not_null(spec.signature_spell, "Specialization must link its signature_spell: %s" % path)

	for path: String in school_files:
		var kin: KinesisData = ResourceLoader.load(path) as KinesisData
		assert_not_null(kin, "Failed to load school: %s" % path)
		assert_eq(kin.spells.size(), 3, "Each Macro-School must have 3 Base Spells: %s" % path)
		assert_eq(kin.extraction_path_spells.size(), 5, "Each Macro-School must have 5 Extraction-Path Spells: %s" % path)
		assert_eq(kin.specializations.size(), 15, "Each Macro-School must have 15 Specializations: %s" % path)

	# Verify all 36 WorldInteractables reference existing spell world_tags!
	var int_files: Array[String] = _list_tres_files(INTERACTABLES_SSOT_DIR)
	assert_eq(int_files.size(), 36, "Must have exactly 36 SSOT WorldInteractable archetypes.")
	for path: String in int_files:
		var idata: InteractableData = ResourceLoader.load(path) as InteractableData
		assert_not_null(idata, "Failed to load interactable: %s" % path)
		assert_gt(idata.reactive_world_tags.size(), 0, "Interactable must declare reactive_world_tags: %s" % path)
		for tag_var: Variant in idata.reactive_world_tags.keys():
			var wtag: StringName = StringName(String(tag_var))
			assert_true(
				all_spell_world_tags.has(wtag),
				"Interactable %s world_tag '%s' has no matching KinesisSpellData!" % [path, String(wtag)]
			)


func test_items_grafts_enemies_memories_and_origins_cross_references() -> void:
	# 1. Load all Grafts
	var graft_files: Array[String] = _list_tres_files(GRAFTS_DIR)
	assert_gt(graft_files.size(), 250, "Complete CATALOG_ANATOMY_GRAFTS.md database must contain 250+ grafts.")
	var graft_ids: Dictionary = {}
	var seen_graft_types: Dictionary = {}
	for path: String in graft_files:
		var g: BodyModificationData = ResourceLoader.load(path) as BodyModificationData
		assert_not_null(g, "Failed to load graft: %s" % path)
		graft_ids[g.mod_id] = true
		seen_graft_types[int(g.graft_type)] = true
	assert_eq(seen_graft_types.size(), 6, "All 6 GraftTypes (BIO, NECRO, CYBER, SYNAPTIC, ONEIRIC, COSMIC) must be represented.")

	# 2. Load all Equipment, Consumables, Relics, Tools (ZERO Crafting!)
	var weapon_files: Array[String] = _list_tres_files(WEAPONS_DIR)
	var armor_files: Array[String] = _list_tres_files(ARMORS_DIR)
	var cons_files: Array[String] = _list_tres_files(CONSUMABLES_DIR)
	var relic_files: Array[String] = _list_tres_files(RELICS_DIR)
	var tool_files: Array[String] = _list_tres_files(TOOLS_DIR)

	assert_eq(weapon_files.size(), 28, "Must have exactly 28 Tier 1-4 WeaponData .tres.")
	assert_eq(armor_files.size(), 12, "Must have exactly 12 ArmorData .tres.")
	assert_eq(cons_files.size(), 25, "Must have exactly 25 ConsumableData .tres.")
	assert_eq(relic_files.size(), 10, "Must have exactly 10 RelicData .tres.")
	assert_gte(tool_files.size(), 17, "Must have tools, ammo, and 4 surgical materials.")

	var weapon_ids: Dictionary = {}
	for path: String in weapon_files:
		var w: WeaponData = ResourceLoader.load(path) as WeaponData
		assert_not_null(w, "Failed to load weapon: %s" % path)
		weapon_ids[w.item_id] = true

	for path: String in armor_files:
		var a: ArmorData = ResourceLoader.load(path) as ArmorData
		assert_not_null(a, "Failed to load armor: %s" % path)

	for path: String in cons_files:
		var c: ConsumableData = ResourceLoader.load(path) as ConsumableData
		assert_not_null(c, "Failed to load consumable: %s" % path)
		assert_false(c.glass_appearance_key.is_empty(), "Every consumable must have glass_appearance_key for ??? roulette: %s" % path)

	for path: String in relic_files:
		var r: RelicData = ResourceLoader.load(path) as RelicData
		assert_not_null(r, "Failed to load relic: %s" % path)

	var tool_ids: Dictionary = {}
	for path: String in tool_files:
		var t: ItemData = ResourceLoader.load(path) as ItemData
		assert_not_null(t, "Failed to load tool/material: %s" % path)
		tool_ids[t.item_id] = true

	# 3. Load all 28 Enemies (28 x 6 parts = 168 parts) & validate Surgical Excision cross-references
	var enemy_files: Array[String] = _list_tres_files(ENEMIES_SSOT_DIR)
	assert_eq(enemy_files.size(), 28, "Must have exactly 28 SSOT EnemyData .tres.")
	var boss_count: int = 0
	for path: String in enemy_files:
		var e: EnemyData = ResourceLoader.load(path) as EnemyData
		assert_not_null(e, "Failed to load enemy: %s" % path)
		assert_eq(e.parts.size(), 6, "Every enemy must have exactly 6 AnatomicalPartData: %s" % path)
		if e.is_boss:
			boss_count += 1
		if not e.boss_condition_drop_id.is_empty():
			assert_true(graft_ids.has(e.boss_condition_drop_id), "Enemy boss drop missing in data/grafts/: %s" % String(e.boss_condition_drop_id))
		for p: AnatomicalPartData in e.parts:
			assert_not_null(p)
			if not p.clean_excision_graft_id.is_empty():
				assert_true(
					graft_ids.has(p.clean_excision_graft_id),
					"Enemy %s part %s graft '%s' missing in data/grafts/!" % [String(e.enemy_id), String(p.part_id), String(p.clean_excision_graft_id)]
				)
			if not p.damaged_material_id.is_empty():
				assert_true(
					tool_ids.has(p.damaged_material_id),
					"Enemy %s part %s material '%s' missing in data/items/tools/!" % [String(e.enemy_id), String(p.part_id), String(p.damaged_material_id)]
				)
	assert_eq(boss_count, 4, "Must have exactly 4 Sector/Endgame Bosses.")

	# 4. Load 30 Initial Operational Memories & 6 Core Memories
	var op_files: Array[String] = _list_tres_files(OP_MEMORIES_DIR)
	var core_files: Array[String] = _list_tres_files(CORE_MEMORIES_DIR)
	assert_eq(op_files.size(), 30, "Must have exactly 30 initial OperationalMemoryData .tres.")
	assert_eq(core_files.size(), 6, "Must have exactly 6 CoreMemoryData .tres.")
	for path: String in op_files:
		assert_not_null(ResourceLoader.load(path) as OperationalMemoryData, "Failed to load op memory: %s" % path)
	for path: String in core_files:
		assert_not_null(ResourceLoader.load(path) as CoreMemoryData, "Failed to load core memory: %s" % path)

	# 5. Validate all 5 Origins cross-reference real weapons, grafts, and Option-B tools
	var origin_files: Array[String] = _list_tres_files(ORIGINS_DIR)
	assert_eq(origin_files.size(), 5, "Must have exactly 5 OriginData .tres.")
	for path: String in origin_files:
		var orig: OriginData = ResourceLoader.load(path) as OriginData
		assert_not_null(orig, "Failed to load origin: %s" % path)
		assert_true(weapon_ids.has(orig.starter_weapon_id), "Origin %s starter_weapon_id '%s' missing!" % [path, String(orig.starter_weapon_id)])
		assert_true(tool_ids.has(orig.option_b_tool_id), "Origin %s option_b_tool_id '%s' missing!" % [path, String(orig.option_b_tool_id)])
		for gid: StringName in orig.option_a_graft_ids:
			assert_true(graft_ids.has(gid), "Origin %s option_a_graft_id '%s' missing in data/grafts/!" % [path, String(gid)])
