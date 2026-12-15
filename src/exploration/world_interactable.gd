class_name WorldInteractable
extends Area2D

## World-space environmental horror interactable backed by InteractableData (W08-C / Week 09B).
## Supports GOOD_MINOR, GOOD_MAJOR, NEUTRAL, BAD_IMMEDIATE, BAD_DELAYED outcomes,
## dynamic lore Operational Memory unlocks, and immersive-sim KinesisSpellData world_tags reactivity.

signal interacted(interactable_id: StringName, outcome_type: GameEnums.InteractionOutcomeType, result_text: String)
signal kinesis_applied(interactable_id: StringName, spell_id: StringName, matched_tag: StringName, outcome_type: GameEnums.InteractionOutcomeType)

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
	if MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"lore_tela_rules"):
		title = MemoryChainManager.AMNESIA_MASK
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

	# Unlock a lore Operational Memory for major discoveries or explicit lore interactables (Week 09B)
	var unlocked_lore: bool = false
	if MemoryChainManager != null and (
		data.outcome_type == GameEnums.InteractionOutcomeType.GOOD_MAJOR
		or String(data.interactable_id).begins_with("lore_")
	):
		unlocked_lore = MemoryChainManager.try_unlock_for_lore(
			data.interactable_id,
			title,
			LocalizationManager.translate_key(data.inspect_text_key)
		)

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
		"unlocked_lore_memory": unlocked_lore,
	}


## Immersive-sim out-of-combat Kinesis interaction via world_tags & Rank 1->3 (CATALOG_KINESIS.md, Week 09B).
func try_apply_kinesis_spell(
	spell: KinesisSpellData,
	rank: int = 1,
	chosen_op_memory_id: StringName = &""
) -> Dictionary:
	if data == null or spell == null:
		return { "ok": false, "reason": "INVALID_TARGET_OR_SPELL" }

	if not GameState.is_kinesis_awakened:
		return { "ok": false, "reason": "KINESIS_NOT_AWAKENED" }

	if is_consumed():
		return { "ok": false, "reason": "ALREADY_CONSUMED" }

	# Find matching world_tag in InteractableData.reactive_world_tags
	var matched_tag: StringName = &""
	var reaction: Dictionary = {}
	for wtag: StringName in spell.world_tags:
		if data.reactive_world_tags.has(wtag):
			matched_tag = wtag
			reaction = data.reactive_world_tags[wtag] as Dictionary
			break
		if data.reactive_world_tags.has(String(wtag)):
			matched_tag = wtag
			reaction = data.reactive_world_tags[String(wtag)] as Dictionary
			break

	if matched_tag.is_empty():
		return { "ok": false, "reason": "NO_MATCHING_WORLD_TAG" }

	var min_rank: int = int(reaction.get("min_rank", 1))
	var eff_rank: int = clampi(rank, 1, 3)
	if eff_rank < min_rank:
		return { "ok": false, "reason": "INSUFFICIENT_SPELL_RANK", "required_rank": min_rank }

	# Apply out-of-combat casting cost (Rank 2 halves cost; Rank 3 silent / zero extra side-effects)
	var rank_stats: Dictionary = spell.get_effective_stats_for_rank(eff_rank)
	var world_mult: float = float(rank_stats["world_cost_multiplier"])
	var is_silent: bool = bool(rank_stats["silent_world_use"])

	var burned_memory: bool = false
	if not chosen_op_memory_id.is_empty() and MemoryChainManager != null:
		if not MemoryChainManager.burn_operational_memory(chosen_op_memory_id):
			return { "ok": false, "reason": "INVALID_OPERATIONAL_MEMORY" }
		burned_memory = true
	else:
		# Out-of-combat Synaptic Stress / Corruption cost scaled by Rank
		var stress_cost: float = round(float(maxi(4, spell.buffer_cost)) * world_mult)
		if eff_rank >= 3:
			stress_cost = round(stress_cost * 0.5)
		MindViceManager.add_synaptic_stress(stress_cost)
		if spell.corruption_cost > 0.0 and eff_rank < 3:
			MindViceManager.add_corruption(spell.corruption_cost * world_mult)

	# Execute data-driven reaction outcome
	var outcome: GameEnums.InteractionOutcomeType = int(
		reaction.get("outcome_type", int(data.outcome_type))
	) as GameEnums.InteractionOutcomeType

	if data.one_shot or bool(reaction.get("consumes_interactable", true)):
		GameState.set_narrative_flag(_consumed_flag_key(), true)

	var flag_to_set: StringName = StringName(String(reaction.get("sets_flag", String(data.sets_flag))))
	if not flag_to_set.is_empty():
		GameState.set_narrative_flag(flag_to_set, true)

	var grant_obols: int = int(reaction.get("grants_obols", data.grants_obols))
	if grant_obols > 0:
		GameState.add_obols(grant_obols)

	var grant_item: StringName = StringName(String(reaction.get("grants_item_id", String(data.grants_item_id))))
	if not grant_item.is_empty():
		GameState.add_consumable(grant_item, 1)

	var dmg_hp: int = int(reaction.get("damage_hp", 0))
	if dmg_hp > 0:
		GameState.player_hp = maxi(1, GameState.player_hp - dmg_hp)

	var delay_flag: StringName = StringName(String(reaction.get("delayed_npc_hostility_flag", "")))
	if not delay_flag.is_empty() and not is_silent:
		GameState.set_narrative_flag(delay_flag, true)

	var lore_id: StringName = StringName(String(reaction.get("grants_lore_memory_id", "")))
	var unlocked_lore: bool = false
	if not lore_id.is_empty() and MemoryChainManager != null:
		unlocked_lore = MemoryChainManager.try_unlock_for_lore(
			lore_id,
			LocalizationManager.translate_key(String(reaction.get("lore_title_key", data.title_key)))
		)
	elif outcome == GameEnums.InteractionOutcomeType.GOOD_MAJOR and MemoryChainManager != null:
		unlocked_lore = MemoryChainManager.try_unlock_for_lore(
			StringName("lore_%s" % String(data.interactable_id)),
			LocalizationManager.translate_key(data.title_key)
		)

	var result_key: String = String(reaction.get("outcome_text_key", data.inspect_text_key))
	var result_text: String = LocalizationManager.translate_key(result_key)
	AudioManager.play_sfx(&"etcher_save" if outcome == GameEnums.InteractionOutcomeType.GOOD_MAJOR else &"ui_click", 0.05)

	kinesis_applied.emit(data.interactable_id, spell.spell_id, matched_tag, outcome)
	return {
		"ok": true,
		"matched_tag": matched_tag,
		"outcome": outcome,
		"text": result_text,
		"silent": is_silent,
		"burned_memory": burned_memory,
		"unlocked_lore_memory": unlocked_lore,
	}
