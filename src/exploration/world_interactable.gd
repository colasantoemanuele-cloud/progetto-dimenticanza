class_name WorldInteractable
extends Area2D

## World-space environmental horror interactable backed by InteractableData (W08-C).
## Evaluates required_flag for multi-step GOOD_MAJOR chains, tracks one_shot state in GameState,
## and applies GOOD / NEUTRAL / BAD_IMMEDIATE / BAD_DELAYED consequences cleanly.

signal interacted(interactable_id: StringName, outcome_type: GameEnums.InteractionOutcomeType, result_text: String)

@export var data: InteractableData = null


func _ready() -> void:
	add_to_group("interactable")


func get_interactable_id() -> StringName:
	return data.interactable_id if data != null else StringName(name)


func _consumed_flag_key() -> StringName:
	return StringName("interacted_%s" % String(get_interactable_id()))


func is_consumed() -> bool:
	if data == null or not data.one_shot:
		return false
	return bool(GameState.get_narrative_flag(_consumed_flag_key(), false))


func is_locked() -> bool:
	if data == null or data.required_flag.is_empty():
		return false
	return not bool(GameState.get_narrative_flag(data.required_flag, false))


func get_prompt_text() -> String:
	if data == null:
		return LocalizationManager.translate_key("UI_INTERACT_PROMPT")
	var title: String = LocalizationManager.translate_key(data.title_key)
	return "[E] %s" % title


func interact() -> Dictionary:
	if data == null:
		return {
			"executed": false,
			"locked": false,
			"already_consumed": false,
			"outcome": GameEnums.InteractionOutcomeType.NEUTRAL,
			"title": "",
			"text": "",
		}

	var title: String = LocalizationManager.translate_key(data.title_key)

	# 1. One-shot already consumed check
	if is_consumed():
		var consumed_msg: String = LocalizationManager.translate_key(
			data.consumed_text_key if not data.consumed_text_key.is_empty() else data.inspect_text_key
		)
		AudioManager.play_sfx(&"ui_click", 0.05)
		return {
			"executed": false,
			"locked": false,
			"already_consumed": true,
			"outcome": data.outcome_type,
			"title": title,
			"text": consumed_msg,
		}

	# 2. Multi-step required_flag gate (e.g. Sealed Reliquary requiring Brass Valve Key)
	if is_locked():
		var locked_msg: String = LocalizationManager.translate_key(
			data.locked_text_key if not data.locked_text_key.is_empty() else data.inspect_text_key
		)
		AudioManager.play_sfx(&"ui_click", 0.06)
		return {
			"executed": false,
			"locked": true,
			"already_consumed": false,
			"outcome": data.outcome_type,
			"title": title,
			"text": locked_msg,
		}

	# 3. Execute outcome according to taxonomy
	if data.one_shot:
		GameState.set_narrative_flag(_consumed_flag_key(), true)

	if not data.sets_flag.is_empty():
		GameState.set_narrative_flag(data.sets_flag, true)

	if data.grants_obols > 0:
		GameState.add_obols(data.grants_obols)

	if not data.grants_item_id.is_empty():
		GameState.add_consumable(data.grants_item_id, 1)

	if data.grants_memory_tag >= 0:
		var tag: GameEnums.ResonanceTag = data.grants_memory_tag as GameEnums.ResonanceTag
		GameState.add_experience(tag, maxi(1, data.grants_experience_amount))

	if data.damage_hp > 0:
		GameState.player_hp = maxi(1, GameState.player_hp - data.damage_hp)

	if data.corruption_delta > 0.0:
		MindViceManager.add_corruption(data.corruption_delta)
	elif data.corruption_delta < 0.0:
		MindViceManager.purge_corruption(absf(data.corruption_delta))

	if not data.status_effect.is_empty():
		GameState.set_narrative_flag(StringName("status_%s" % String(data.status_effect)), true)

	if not data.delayed_npc_hostility_flag.is_empty():
		GameState.set_narrative_flag(data.delayed_npc_hostility_flag, true)

	match data.outcome_type:
		GameEnums.InteractionOutcomeType.BAD_IMMEDIATE:
			AudioManager.play_sfx(&"hit_flesh", 0.06)
		GameEnums.InteractionOutcomeType.GOOD_MAJOR:
			AudioManager.play_sfx(&"etcher_save", 0.04)
		_:
			AudioManager.play_sfx(&"ui_click", 0.05)

	var text: String = LocalizationManager.translate_key(data.inspect_text_key)
	GameState.add_discovered_note(data.interactable_id, title, text)
	interacted.emit(data.interactable_id, data.outcome_type, text)
	return {
		"executed": true,
		"locked": false,
		"already_consumed": false,
		"outcome": data.outcome_type,
		"title": title,
		"text": text,
	}
