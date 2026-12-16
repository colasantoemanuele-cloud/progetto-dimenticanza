class_name EnemyAIController
extends RefCounted

## Internal per-limb intent planner with Fractured/Collapse UI deception (ADR-010, ADR-013, ADR-027, W08-C).

enum PartIntent {
	NONE,
	SLASH,
	PSYCHIC_CHARGE,
	GRAB,
	DEFEND,
	CORRUPT_GAZE,
	ETHER_SYRINGE,
	STUN_BATON,
	PREDATOR_EXTRACT,
}

const OFFENSIVE_INTENTS: Array[PartIntent] = [
	PartIntent.SLASH,
	PartIntent.PSYCHIC_CHARGE,
	PartIntent.GRAB,
	PartIntent.CORRUPT_GAZE,
	PartIntent.ETHER_SYRINGE,
	PartIntent.STUN_BATON,
	PartIntent.PREDATOR_EXTRACT,
]

var _real_intents: Dictionary = {}
var _turn_cursor: int = 0


func generate_intents(
	parts: Array[AnatomicalPartData],
	part_hp_map: Dictionary,
	rng: RandomNumberGenerator = null
) -> Dictionary:
	_real_intents.clear()
	_turn_cursor += 1

	for part: AnatomicalPartData in parts:
		if part == null:
			continue
		var hp: int = int(part_hp_map.get(part.slot, 0))
		if part.is_destroyed or hp <= 0:
			_real_intents[part.slot] = PartIntent.NONE
			continue

		if part.available_intents.is_empty():
			_real_intents[part.slot] = PartIntent.NONE
		else:
			var idx: int = 0
			if rng != null:
				idx = rng.randi_range(0, part.available_intents.size() - 1)
			else:
				idx = (_turn_cursor + int(part.slot)) % part.available_intents.size()
			_real_intents[part.slot] = intent_from_name(part.available_intents[idx])

	return _real_intents.duplicate()


func get_real_intents() -> Dictionary:
	return _real_intents.duplicate()


func get_real_intent_for_slot(slot: GameEnums.AnatomicalSlot) -> PartIntent:
	return int(_real_intents.get(slot, PartIntent.NONE)) as PartIntent


## Returns true if any living enemy part still possesses at least one offensive intent.
func has_any_living_offensive_part(parts: Array[AnatomicalPartData], part_hp_map: Dictionary) -> bool:
	for part: AnatomicalPartData in parts:
		if part == null or part.is_destroyed or int(part_hp_map.get(part.slot, 0)) <= 0:
			continue
		for intent_name: StringName in part.available_intents:
			if intent_from_name(intent_name) in OFFENSIVE_INTENTS:
				return true
	return false


## When Lucidity <= 30% (is_ui_lying == true), distorts at least one active displayed intent
## without ever mutating _real_intents (ADR-013).
func get_displayed_intents(is_ui_lying: bool, rng: RandomNumberGenerator = null) -> Dictionary:
	var displayed: Dictionary = _real_intents.duplicate()
	if not is_ui_lying:
		return displayed

	var active_slots: Array[int] = []
	for slot_key: Variant in displayed.keys():
		var intent_val: int = int(displayed[slot_key])
		if intent_val != PartIntent.NONE:
			active_slots.append(int(slot_key))

	if active_slots.is_empty():
		return displayed

	var all_fake_candidates: Array[PartIntent] = [
		PartIntent.SLASH,
		PartIntent.PSYCHIC_CHARGE,
		PartIntent.GRAB,
		PartIntent.DEFEND,
		PartIntent.CORRUPT_GAZE,
	]

	for i: int in range(active_slots.size()):
		var slot_id: int = active_slots[i]
		var real_intent: PartIntent = int(displayed[slot_id]) as PartIntent
		var alternatives: Array[PartIntent] = []
		for candidate: PartIntent in all_fake_candidates:
			if candidate != real_intent:
				alternatives.append(candidate)

		if not alternatives.is_empty():
			var pick_idx: int = 0
			if rng != null:
				pick_idx = rng.randi_range(0, alternatives.size() - 1)
			else:
				pick_idx = (_turn_cursor + slot_id) % alternatives.size()
			displayed[slot_id] = alternatives[pick_idx]

	return displayed


func is_part_telegraphing_attack(slot: GameEnums.AnatomicalSlot) -> bool:
	var intent: PartIntent = get_real_intent_for_slot(slot)
	return intent in OFFENSIVE_INTENTS


func clear_slot_intent(slot: GameEnums.AnatomicalSlot) -> void:
	_real_intents[slot] = PartIntent.NONE


static func intent_from_name(intent_name: StringName) -> PartIntent:
	match String(intent_name).to_upper():
		"SLASH", "SHOOT":
			return PartIntent.SLASH
		"PSYCHIC_CHARGE":
			return PartIntent.PSYCHIC_CHARGE
		"GRAB":
			return PartIntent.GRAB
		"DEFEND":
			return PartIntent.DEFEND
		"CORRUPT_GAZE":
			return PartIntent.CORRUPT_GAZE
		"ETHER_SYRINGE":
			return PartIntent.ETHER_SYRINGE
		"STUN_BATON":
			return PartIntent.STUN_BATON
		"PREDATOR_EXTRACT":
			return PartIntent.PREDATOR_EXTRACT
		_:
			return PartIntent.NONE


static func intent_to_label(intent: PartIntent) -> String:
	match intent:
		PartIntent.SLASH:
			return "SLASH"
		PartIntent.PSYCHIC_CHARGE:
			return "PSYCHIC CHARGE"
		PartIntent.GRAB:
			return "GRAB"
		PartIntent.DEFEND:
			return "DEFEND"
		PartIntent.CORRUPT_GAZE:
			return "CORRUPT GAZE"
		PartIntent.ETHER_SYRINGE:
			return "ETHER SYRINGE"
		PartIntent.STUN_BATON:
			return "STUN BATON"
		PartIntent.PREDATOR_EXTRACT:
			return "PREDATOR EXTRACT"
		_:
			return "IDLE"


static func _default_intent_for_slot(slot: GameEnums.AnatomicalSlot) -> PartIntent:
	match slot:
		GameEnums.AnatomicalSlot.HEAD:
			return PartIntent.NONE
		GameEnums.AnatomicalSlot.LEFT_ARM, GameEnums.AnatomicalSlot.RIGHT_ARM:
			return PartIntent.SLASH
		GameEnums.AnatomicalSlot.TORSO:
			return PartIntent.DEFEND
		GameEnums.AnatomicalSlot.LEFT_LEG, GameEnums.AnatomicalSlot.RIGHT_LEG:
			return PartIntent.DEFEND
	return PartIntent.NONE
