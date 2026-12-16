extends Node

## Dual-Layer Persistence & Meta-Telemetry singleton (ADR-001, ADR-002, ADR-028, Week 09B JSON v2).
## Strictly confined to user:// sandbox (Steam-Safe Mandate).

const DEFAULT_STORAGE_ROOT: String = "user://"
const SAVES_SUBDIR: String = "saves"
const TELEMETRY_FILENAME: String = "eye_telemetry.dat"
const SAVE_SCHEMA_VERSION: int = 2

signal game_saved(slot_id: int, file_path: String)
signal game_loaded(slot_id: int, data: Dictionary)
signal eye_telemetry_updated(telemetry: Dictionary)

var _storage_root: String = DEFAULT_STORAGE_ROOT
var defeated_enemies: Array[String] = []
var unlocked_etchers: Array[String] = []
var current_scene_path: String = ""
var last_saved_player_position: Vector2 = Vector2.ZERO

var eye_telemetry: Dictionary = {
	"total_saves": 0,
	"total_reloads": 0,
	"total_deaths": 0,
	"unclean_shutdowns": 0,
	"false_vacuum_instability": 0.0,
	"session_active": false,
}


func _ready() -> void:
	check_and_mark_session_start()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		mark_clean_shutdown()


func set_storage_root(new_root: String) -> bool:
	var trimmed: String = new_root.strip_edges()
	if not trimmed.begins_with("user://"):
		return false
	if not trimmed.ends_with("/"):
		trimmed += "/"
	_storage_root = trimmed
	return true


func get_storage_root() -> String:
	return _storage_root


func get_save_file_path(slot_id: int) -> String:
	return "%s%s/slot_%d.json" % [_storage_root, SAVES_SUBDIR, maxi(1, slot_id)]


func get_telemetry_file_path() -> String:
	return "%s%s" % [_storage_root, TELEMETRY_FILENAME]


func reset_runtime_exploration_tracking() -> void:
	defeated_enemies.clear()
	unlocked_etchers.clear()
	current_scene_path = ""
	last_saved_player_position = Vector2.ZERO


func check_and_mark_session_start() -> void:
	_load_telemetry_from_disk()
	if bool(eye_telemetry.get("session_active", false)):
		eye_telemetry["unclean_shutdowns"] = int(eye_telemetry.get("unclean_shutdowns", 0)) + 1
		eye_telemetry["false_vacuum_instability"] = float(eye_telemetry.get("false_vacuum_instability", 0.0)) + 0.15
	eye_telemetry["session_active"] = true
	_save_telemetry_to_disk()
	eye_telemetry_updated.emit(eye_telemetry.duplicate(true))


func mark_clean_shutdown() -> void:
	eye_telemetry["session_active"] = false
	_save_telemetry_to_disk()


func record_death() -> void:
	_load_telemetry_from_disk()
	eye_telemetry["total_deaths"] = int(eye_telemetry.get("total_deaths", 0)) + 1
	eye_telemetry["false_vacuum_instability"] = float(eye_telemetry.get("false_vacuum_instability", 0.0)) + 0.10
	_save_telemetry_to_disk()
	eye_telemetry_updated.emit(eye_telemetry.duplicate(true))


func add_instability(delta: float) -> void:
	if delta <= 0.0:
		return
	_load_telemetry_from_disk()
	eye_telemetry["false_vacuum_instability"] = float(eye_telemetry.get("false_vacuum_instability", 0.0)) + delta
	_save_telemetry_to_disk()
	eye_telemetry_updated.emit(eye_telemetry.duplicate(true))


func mark_enemy_defeated(enemy_id: StringName) -> void:
	var key: String = String(enemy_id)
	if not key.is_empty() and not (key in defeated_enemies):
		defeated_enemies.append(key)


func is_enemy_defeated(enemy_id: StringName) -> bool:
	return String(enemy_id) in defeated_enemies


func mark_etcher_unlocked(etcher_id: StringName) -> void:
	var key: String = String(etcher_id)
	if not key.is_empty() and not (key in unlocked_etchers):
		unlocked_etchers.append(key)


func is_etcher_unlocked(etcher_id: StringName) -> bool:
	return String(etcher_id) in unlocked_etchers


func save_game(slot_id: int = 1, player_pos: Vector2 = Vector2.ZERO, scene_path: String = "") -> bool:
	var saves_dir: String = "%s%s" % [_storage_root, SAVES_SUBDIR]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saves_dir))

	if not scene_path.is_empty():
		current_scene_path = scene_path
	last_saved_player_position = player_pos

	var core_mem_records: Array[Dictionary] = []
	for mem: CoreMemoryData in GameState.core_memories:
		if mem == null:
			continue
		core_mem_records.append({
			"memory_id": String(mem.memory_id),
			"title_key": mem.title_key,
			"description_key": mem.description_key,
			"resonance_tag": int(mem.resonance_tag),
			"is_beloved_anchor": mem.is_beloved_anchor,
			"is_burned": mem.is_burned,
			"forgetfulness_weight": mem.forgetfulness_weight,
			"narrative_amputation_id": String(mem.narrative_amputation_id),
		})

	var payload: Dictionary = {
		"version": SAVE_SCHEMA_VERSION,
		"slot_id": maxi(1, slot_id),
		"scene_path": current_scene_path,
		"player_position": { "x": player_pos.x, "y": player_pos.y },
		"defeated_enemies": defeated_enemies.duplicate(),
		"unlocked_etchers": unlocked_etchers.duplicate(),
		"game_state": {
			"obols": GameState.obols,
			"player_hp": GameState.player_hp,
			"player_max_hp": GameState.player_max_hp,
			"origin_id": String(GameState.origin_data.origin_id) if GameState.origin_data != null else "",
			"extraction_band": int(GameState.extraction_band),
			"selected_macro_school": int(GameState.selected_macro_school),
			"is_kinesis_awakened": GameState.is_kinesis_awakened,
			"experience_buffer": _stringify_int_dict(GameState.experience_buffer),
			"exo_memories": _stringify_int_dict(GameState.exo_memories),
			"core_memories": core_mem_records,
			"klotho_carried": GameState.klotho_carried,
			"narrative_flags": GameState.narrative_flags.duplicate(true),
		},
		"mind_vice": {
			"cap_dimenticanza": MindViceManager.cap_dimenticanza,
			"corruption_floor": MindViceManager.corruption_floor,
			"livello_corruzione": MindViceManager.livello_corruzione,
			"dissociazione_somatica": MindViceManager.dissociazione_somatica,
			"stress_sinaptico": MindViceManager.stress_sinaptico,
		},
		"memory_chain": MemoryChainManager.serialize_state() if MemoryChainManager != null else {},
		"inventory": GameState.inventory_system.serialize_state() if GameState.inventory_system != null else {},
		"anatomy": GameState.anatomy_system.serialize_state() if GameState.anatomy_system != null else {},
		"hub_galleria": GameState.serialize_hub_state(),
	}

	var path: String = get_save_file_path(slot_id)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()

	_load_telemetry_from_disk()
	eye_telemetry["total_saves"] = int(eye_telemetry.get("total_saves", 0)) + 1
	eye_telemetry["false_vacuum_instability"] = float(eye_telemetry.get("false_vacuum_instability", 0.0)) + 0.02
	_save_telemetry_to_disk()

	eye_telemetry_updated.emit(eye_telemetry.duplicate(true))
	game_saved.emit(slot_id, path)
	return true


func load_game(slot_id: int = 1) -> Dictionary:
	var path: String = get_save_file_path(slot_id)
	if not FileAccess.file_exists(path):
		return {}

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return {}
	var data: Dictionary = parsed as Dictionary

	# 1. Restore GameState
	var gs: Dictionary = data.get("game_state", {}) as Dictionary
	GameState.reset_state()
	GameState.obols = int(gs.get("obols", 0))
	GameState.player_max_hp = int(gs.get("player_max_hp", 100))
	GameState.player_hp = clampi(int(gs.get("player_hp", GameState.player_max_hp)), 1, GameState.player_max_hp)
	var saved_band: int = int(gs.get("extraction_band", 0))
	if saved_band != int(GameEnums.ExtractionBand.NONE):
		GameState.set_extraction_band(saved_band as GameEnums.ExtractionBand)
	GameState.selected_macro_school = int(gs.get("selected_macro_school", 0)) as GameEnums.MacroKinesisSchool
	GameState.is_kinesis_awakened = bool(gs.get("is_kinesis_awakened", false))
	var saved_origin_id: String = String(gs.get("origin_id", ""))
	if not saved_origin_id.is_empty():
		var origin_path: String = "res://data/origins/%s.tres" % saved_origin_id
		if ResourceLoader.exists(origin_path):
			GameState.origin_data = ResourceLoader.load(origin_path) as OriginData
	if gs.has("selected_macro_school"):
		GameState.unlock_kinesis(GameState.build_macro_school_base_kinesis(GameState.selected_macro_school), false)
	GameState.klotho_carried = bool(gs.get("klotho_carried", false))

	var exp_dict: Dictionary = gs.get("experience_buffer", {}) as Dictionary
	for k: Variant in exp_dict.keys():
		GameState.experience_buffer[int(k)] = int(exp_dict[k])
	var exo_dict: Dictionary = gs.get("exo_memories", {}) as Dictionary
	for k: Variant in exo_dict.keys():
		GameState.exo_memories[int(k)] = int(exo_dict[k])

	var flags_dict: Dictionary = gs.get("narrative_flags", {}) as Dictionary
	for k: Variant in flags_dict.keys():
		GameState.narrative_flags[StringName(str(k))] = flags_dict[k]

	var mem_list: Array = gs.get("core_memories", []) as Array
	for entry_var: Variant in mem_list:
		if not (entry_var is Dictionary):
			continue
		var entry: Dictionary = entry_var as Dictionary
		var mem: CoreMemoryData = CoreMemoryData.new()
		mem.memory_id = StringName(String(entry.get("memory_id", "")))
		mem.title_key = String(entry.get("title_key", ""))
		mem.description_key = String(entry.get("description_key", ""))
		mem.resonance_tag = int(entry.get("resonance_tag", 0)) as GameEnums.ResonanceTag
		mem.is_beloved_anchor = bool(entry.get("is_beloved_anchor", false))
		mem.is_burned = bool(entry.get("is_burned", false))
		mem.forgetfulness_weight = float(entry.get("forgetfulness_weight", 15.0))
		mem.narrative_amputation_id = StringName(String(entry.get("narrative_amputation_id", "")))
		GameState.core_memories.append(mem)

	# 2. Restore MindViceManager (preserving ADR-001 irreversible oblivion cap + Threshold Scars)
	var mv: Dictionary = data.get("mind_vice", {}) as Dictionary
	var saved_oblivion: float = float(mv.get("cap_dimenticanza", 0.0))
	var effective_oblivion: float = maxf(MindViceManager.cap_dimenticanza, saved_oblivion)
	MindViceManager.reset_for_new_run()
	if effective_oblivion > 0.0:
		MindViceManager.add_forgetfulness(effective_oblivion)
	var saved_floor: float = float(mv.get("corruption_floor", 0.0))
	if saved_floor > 0.0:
		MindViceManager.corruption_floor = saved_floor
	MindViceManager.add_corruption(float(mv.get("livello_corruzione", 0.0)))
	MindViceManager.add_somatic_dissociation(float(mv.get("dissociazione_somatica", 0.0)))
	MindViceManager.add_synaptic_stress(float(mv.get("stress_sinaptico", 0.0)))

	# 3. Restore JSON v2 subsystems (MemoryChainManager, InventorySystem, BodyAnatomySystem)
	if MemoryChainManager != null and data.has("memory_chain"):
		var mc: Dictionary = data.get("memory_chain", {}) as Dictionary
		if not mc.is_empty():
			MemoryChainManager.deserialize_state(mc)

	if GameState.inventory_system != null and data.has("inventory"):
		var inv: Dictionary = data.get("inventory", {}) as Dictionary
		if not inv.is_empty():
			GameState.inventory_system.deserialize_state(inv)
			GameState.consumables = GameState.inventory_system.consumables.duplicate()

	if GameState.anatomy_system != null and data.has("anatomy"):
		var anat: Dictionary = data.get("anatomy", {}) as Dictionary
		if not anat.is_empty():
			GameState.anatomy_system.deserialize_state(anat)

	if data.has("hub_galleria"):
		var hub_data: Dictionary = data.get("hub_galleria", {}) as Dictionary
		if not hub_data.is_empty():
			GameState.deserialize_hub_state(hub_data)

	# 4. Restore exploration tracking
	current_scene_path = String(data.get("scene_path", ""))
	var pos_dict: Dictionary = data.get("player_position", {}) as Dictionary
	last_saved_player_position = Vector2(float(pos_dict.get("x", 0.0)), float(pos_dict.get("y", 0.0)))

	defeated_enemies.clear()
	for enemy_entry: Variant in (data.get("defeated_enemies", []) as Array):
		defeated_enemies.append(String(enemy_entry))

	unlocked_etchers.clear()
	for etcher_entry: Variant in (data.get("unlocked_etchers", []) as Array):
		unlocked_etchers.append(String(etcher_entry))

	# 5. Layer 2 telemetry update (persists independently across reloads!)
	_load_telemetry_from_disk()
	eye_telemetry["total_reloads"] = int(eye_telemetry.get("total_reloads", 0)) + 1
	eye_telemetry["false_vacuum_instability"] = float(eye_telemetry.get("false_vacuum_instability", 0.0)) + 0.05
	_save_telemetry_to_disk()

	eye_telemetry_updated.emit(eye_telemetry.duplicate(true))
	game_loaded.emit(slot_id, data)
	return data


func get_telemetry() -> Dictionary:
	return eye_telemetry.duplicate(true)


func _load_telemetry_from_disk() -> void:
	var path: String = get_telemetry_file_path()
	if not FileAccess.file_exists(path):
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		eye_telemetry["total_saves"] = int(d.get("total_saves", 0))
		eye_telemetry["total_reloads"] = int(d.get("total_reloads", 0))
		eye_telemetry["total_deaths"] = int(d.get("total_deaths", 0))
		eye_telemetry["unclean_shutdowns"] = int(d.get("unclean_shutdowns", 0))
		eye_telemetry["false_vacuum_instability"] = float(d.get("false_vacuum_instability", 0.0))
		eye_telemetry["session_active"] = bool(d.get("session_active", false))


func _save_telemetry_to_disk() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_storage_root))
	var path: String = get_telemetry_file_path()
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(eye_telemetry, "\t"))
	file.close()


func reset_telemetry_for_tests() -> void:
	eye_telemetry = {
		"total_saves": 0,
		"total_reloads": 0,
		"total_deaths": 0,
		"unclean_shutdowns": 0,
		"false_vacuum_instability": 0.0,
		"session_active": false,
	}


static func _stringify_int_dict(source: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in source.keys():
		out[str(k)] = int(source[k])
	return out
