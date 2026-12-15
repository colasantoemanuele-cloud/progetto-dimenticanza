extends Node

## Authoritative run state singleton for Progetto Dimenticanza.
## Enforces ADR-006 (max 1 extraction band, max 2 kinesis), ADR-029 (Zero XP), and ADR-032 (Single-Band Surgical Tuning).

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

var obols: int = 0
var player_max_hp: int = 100
var player_hp: int = 100
var consumables: Dictionary = {}
var experience_buffer: Dictionary = {}
var core_memories: Array[CoreMemoryData] = []
var exo_memories: Dictionary = {}
var origin_data: OriginData = null
var extraction_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE
var latent_kinesis: KinesisData = null
var unlocked_kinesis: Array[KinesisData] = []
var equipped_implants: Array[ImplantData] = []
var klotho_carried: bool = false
var narrative_flags: Dictionary = {}
var anatomy_system: BodyAnatomySystem = BodyAnatomySystem.new()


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
	latent_kinesis = null
	unlocked_kinesis.clear()
	equipped_implants.clear()
	klotho_carried = false
	narrative_flags.clear()
	if anatomy_system == null:
		anatomy_system = BodyAnatomySystem.new()
	else:
		anatomy_system.reset_defaults()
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


func _has_snc_blocking_implant() -> bool:
	for implant: ImplantData in equipped_implants:
		if implant != null and implant.blocks_snc_tuning:
			return true
	return false


func set_extraction_band(band: GameEnums.ExtractionBand) -> bool:
	if band == GameEnums.ExtractionBand.NONE:
		return false

	# ADR-032: The Shell (or SNC-blocking cybernetics) physically blocks extraction tuning.
	if origin_data != null and not origin_data.can_snc_tune:
		return false
	if _has_snc_blocking_implant():
		return false

	# ADR-006 & ADR-032: Single-Band Surgical Tuning is irreversible once scar-tuned.
	if extraction_band != GameEnums.ExtractionBand.NONE:
		return false

	extraction_band = band
	if anatomy_system != null:
		anatomy_system.sync_lobe_corruption_from_mind_vice(MindViceManager.livello_corruzione, extraction_band)
	extraction_band_tuned.emit(extraction_band)
	return true


func unlock_kinesis(kinesis: KinesisData) -> bool:
	if kinesis == null:
		return false

	# ADR-006: Mortal SNC limit of max 2 unlocked Kinesis.
	if unlocked_kinesis.size() >= MAX_UNLOCKED_KINESIS:
		return false

	for existing: KinesisData in unlocked_kinesis:
		if existing != null and existing.kinesis_id == kinesis.kinesis_id:
			return false

	unlocked_kinesis.append(kinesis)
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


func get_consumable_count(item_id: StringName) -> int:
	return int(consumables.get(item_id, 0))


func consume_item(item_id: StringName) -> bool:
	var current: int = get_consumable_count(item_id)
	if current <= 0:
		return false
	consumables[item_id] = current - 1
	return true
