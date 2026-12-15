class_name CombatManager
extends Node

## 100% Solo frontal anatomical combat state machine (ADR-010, ADR-011, ADR-013, ADR-023, ADR-027 v2).
## Zero explicit enemy intents in UI, zero numeric limb HP in UI (descriptive states + Fractured hallucination),
## Multi-Spell Kinesis Grimoire, Break Refund (+1 AP, max 1/turn) on limb mutilation OR Resonance weakness.

enum CombatState {
	IDLE,
	PLAYER_TURN,
	ENEMY_TURN,
	VICTORY,
	DEFEAT,
	FLED,
}

enum PlayerAction {
	LIGHT_ATTACK,
	SEVERING_CUT,
	EXTRACT,
	MINOR_KINESIS,
	KINESIS_SPELL,
	USE_ITEM,
	GUARD,
	CHANGE_DISTANCE,
	FLEE,
	HEAVY_KINESIS,
	CHARGED_SNP_STRIKE,
	OVERCAST,
}

const MAX_AP_PER_TURN: int = 2
const DEFAULT_PLAYER_MAX_HP: int = 100
const LIGHT_ATTACK_BASE_DAMAGE: int = 10
const SEVERING_CUT_BASE_DAMAGE: int = 9
const SEVERING_CUT_LIMB_MULTIPLIER: float = 1.45
const CHARGED_SNP_BASE_DAMAGE: int = 24
const BLEED_DAMAGE_PER_TURN: int = 4
const ITEM_BANDAGE_HEAL: int = 28
const ITEM_SEDATIVE_HEAL: int = 12
const ITEM_SEDATIVE_STRESS_RECOVERY: float = 22.0
const ITEM_SUPPRESSOR_CORRUPTION_PURGE: float = 18.0
const ITEM_SUPPRESSOR_STRESS_RECOVERY: float = 10.0
const ITEM_HEAL_AMOUNT: int = 20
const ITEM_STRESS_RECOVERY: float = 15.0
const EXTRACTION_CORRUPTION_GAIN: float = 5.0
const DISSONANT_CORRUPTION_SPIKE: float = 12.0
const DISSONANT_STRESS_SPIKE: float = 10.0

const HALLUCINATED_STATE_KEYS: Array[String] = [
	"COMBAT_PART_HALLUC_0",
	"COMBAT_PART_HALLUC_1",
	"COMBAT_PART_HALLUC_2",
	"COMBAT_PART_HALLUC_3",
]

const HALLUCINATED_LIMB_KEYS: Array[String] = [
	"COMBAT_LIMB_HALLUC_0",
	"COMBAT_LIMB_HALLUC_1",
	"COMBAT_LIMB_HALLUC_2",
	"COMBAT_LIMB_HALLUC_3",
]

signal turn_started(turn_number: int, state: CombatState)
signal ap_changed(current_ap: int, max_ap: int)
signal part_damaged(slot: GameEnums.AnatomicalSlot, damage: int, remaining_hp: int, max_hp: int)
signal part_destroyed(slot: GameEnums.AnatomicalSlot)
signal break_refund_triggered(slot: GameEnums.AnatomicalSlot, reason: String)
signal overcast_executed(memory_id: StringName, kinesis_id: StringName, is_resonant: bool)
signal spell_cast(kinesis_id: StringName, spell_id: StringName)
signal combat_log_message(message: String)
signal combat_ended(final_state: CombatState)
signal player_hp_changed(current_hp: int, max_hp: int)
signal distance_changed(new_distance: GameEnums.CombatDistance)
signal intents_updated(displayed_intents: Dictionary)

var state: CombatState = CombatState.IDLE
var turn_number: int = 0
var current_ap: int = 0
var break_refund_used_this_turn: bool = false
var player_max_hp: int = DEFAULT_PLAYER_MAX_HP
var player_hp: int = DEFAULT_PLAYER_MAX_HP
var player_bonus_armor: int = 0
var is_guarding: bool = false
var current_distance: GameEnums.CombatDistance = GameEnums.CombatDistance.MID
var enemy_data: EnemyData = null
var runtime_parts: Array[AnatomicalPartData] = []
var part_hp: Dictionary = {}
var part_bleed_turns: Dictionary = {}
var enemy_incinerated: bool = false
var enemy_bonus_armor: int = 0
var collapse_episode_active: bool = false
var ai_controller: EnemyAIController = EnemyAIController.new()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func start_combat(enemy_template: EnemyData, starting_player_hp: int = DEFAULT_PLAYER_MAX_HP) -> void:
	if enemy_template == null:
		return

	enemy_data = enemy_template.duplicate(false) as EnemyData
	runtime_parts.clear()
	part_hp.clear()
	part_bleed_turns.clear()

	for part_template: AnatomicalPartData in enemy_template.parts:
		if part_template == null:
			continue
		var part_copy: AnatomicalPartData = part_template.duplicate(true) as AnatomicalPartData
		part_copy.is_destroyed = false
		runtime_parts.append(part_copy)
		part_hp[part_copy.slot] = part_copy.max_hp
		part_bleed_turns[part_copy.slot] = 0

	enemy_data.parts = runtime_parts
	player_max_hp = maxi(1, starting_player_hp)
	player_hp = player_max_hp
	GameState.player_max_hp = player_max_hp
	GameState.player_hp = player_hp
	player_bonus_armor = 0
	current_distance = enemy_data.base_distance
	enemy_incinerated = false
	enemy_bonus_armor = 0
	is_guarding = false
	turn_number = 0
	collapse_episode_active = false

	player_hp_changed.emit(player_hp, player_max_hp)
	distance_changed.emit(current_distance)
	combat_log_message.emit("Confrontation begun: %s." % enemy_data.name_key)

	_begin_player_turn()


func _begin_player_turn() -> void:
	turn_number += 1
	state = CombatState.PLAYER_TURN
	is_guarding = false
	player_bonus_armor = 0
	break_refund_used_this_turn = false
	enemy_bonus_armor = 0

	if MindViceManager.get_threshold() == MindViceManager.ThresholdState.COLLAPSE:
		collapse_episode_active = true
		current_ap = 1
		combat_log_message.emit("BREAKDOWN EPISODE: Synaptic Collapse cuts cadence to 1 AP.")
	else:
		collapse_episode_active = false
		current_ap = MAX_AP_PER_TURN

	ai_controller.generate_intents(runtime_parts, part_hp, rng)
	var displayed: Dictionary = ai_controller.get_displayed_intents(MindViceManager.is_ui_lying(), rng)

	turn_started.emit(turn_number, state)
	ap_changed.emit(current_ap, MAX_AP_PER_TURN)
	intents_updated.emit(displayed)


func get_part(slot: GameEnums.AnatomicalSlot) -> AnatomicalPartData:
	for part: AnatomicalPartData in runtime_parts:
		if part != null and part.slot == slot:
			return part
	return null


func get_part_hp(slot: GameEnums.AnatomicalSlot) -> int:
	return int(part_hp.get(slot, 0))


func is_part_alive(slot: GameEnums.AnatomicalSlot) -> bool:
	var part: AnatomicalPartData = get_part(slot)
	return part != null and not part.is_destroyed and get_part_hp(slot) > 0


func is_part_bleeding(slot: GameEnums.AnatomicalSlot) -> bool:
	return int(part_bleed_turns.get(slot, 0)) > 0 and is_part_alive(slot)


## ADR-027 v2: Observable descriptive anatomical state key (zero numerical HP exposed to UI).
func get_part_condition_key(slot: GameEnums.AnatomicalSlot) -> String:
	var part: AnatomicalPartData = get_part(slot)
	if part == null or part.is_destroyed or get_part_hp(slot) <= 0:
		return "COMBAT_PART_SEVERED"
	var ratio: float = float(get_part_hp(slot)) / float(maxi(1, part.max_hp))
	if ratio > 0.75:
		return "COMBAT_PART_INTACT"
	if ratio > 0.34:
		return "COMBAT_PART_BRUISED"
	return "COMBAT_PART_MANGLED"


## ADR-013 & ADR-027 v2: Returns localized visual state; hallucinates when Lucidity <= 30% (FRACTURED).
func get_observed_part_state(slot: GameEnums.AnatomicalSlot) -> String:
	var part: AnatomicalPartData = get_part(slot)
	if part == null or part.is_destroyed or get_part_hp(slot) <= 0:
		return LocalizationManager.translate_key("COMBAT_PART_SEVERED")
	if MindViceManager.is_ui_lying():
		var idx: int = (int(slot) + maxi(1, turn_number)) % HALLUCINATED_STATE_KEYS.size()
		return LocalizationManager.translate_key(HALLUCINATED_STATE_KEYS[idx])
	var base_text: String = LocalizationManager.translate_key(get_part_condition_key(slot))
	if is_part_bleeding(slot) and not base_text.to_lower().contains("bleed") and not base_text.to_lower().contains("sanguin"):
		return "%s [Bleed]" % base_text
	return base_text


## ADR-013 & ADR-027 v2: Returns limb name; hallucinates unstable anatomical names when FRACTURED.
func get_observed_part_name(slot: GameEnums.AnatomicalSlot) -> String:
	var part: AnatomicalPartData = get_part(slot)
	if part == null:
		return "---"
	if MindViceManager.is_ui_lying() and not part.is_destroyed:
		var idx: int = (int(slot) + maxi(0, turn_number)) % HALLUCINATED_LIMB_KEYS.size()
		return LocalizationManager.translate_key(HALLUCINATED_LIMB_KEYS[idx])
	return part.name_key


## ADR-011: Intact Brain Rule — destroying HEAD (brain housing) or incinerating corpse disables extraction.
func is_enemy_brain_intact() -> bool:
	if enemy_incinerated:
		return false
	for part: AnatomicalPartData in runtime_parts:
		if part != null and part.is_brain_housing:
			if part.is_destroyed or get_part_hp(part.slot) <= 0:
				return false
	return true


func get_displayed_intents() -> Dictionary:
	return ai_controller.get_displayed_intents(MindViceManager.is_ui_lying(), rng)


func _get_implant_attack_bonus() -> int:
	var total: int = 0
	for implant: ImplantData in GameState.equipped_implants:
		if implant != null:
			total += implant.attack_bonus
	return total


func _get_implant_defense_bonus() -> int:
	var total: int = 0
	for implant: ImplantData in GameState.equipped_implants:
		if implant != null:
			total += implant.defense_bonus
	return total


func _can_spend_ap(cost: int) -> bool:
	return state == CombatState.PLAYER_TURN and current_ap >= cost


func _spend_ap(cost: int) -> void:
	current_ap = maxi(0, current_ap - cost)
	ap_changed.emit(current_ap, MAX_AP_PER_TURN)


func _try_grant_break_refund(slot: GameEnums.AnatomicalSlot, reason: String) -> void:
	if break_refund_used_this_turn:
		return
	break_refund_used_this_turn = true
	current_ap += 1
	break_refund_triggered.emit(slot, reason)
	ap_changed.emit(current_ap, MAX_AP_PER_TURN)
	combat_log_message.emit("BREAK REFUND (+1 AP): %s!" % reason)


func _apply_damage_to_part(
	slot: GameEnums.AnatomicalSlot,
	raw_damage: int,
	resonance_tag: int = AnatomicalPartData.NO_WEAKNESS,
	can_incinerate: bool = false,
	sever_multiplier: float = 1.0
) -> bool:
	var part: AnatomicalPartData = get_part(slot)
	if part == null or part.is_destroyed:
		return false

	var hit_weakness: bool = (
		resonance_tag != AnatomicalPartData.NO_WEAKNESS
		and part.weak_resonance_tag == resonance_tag
	)

	var effective_damage: float = float(raw_damage)
	if slot != GameEnums.AnatomicalSlot.TORSO and sever_multiplier > 1.0:
		effective_damage *= sever_multiplier
	if hit_weakness:
		effective_damage *= 1.5

	var total_armor: int = part.armor + enemy_bonus_armor
	var final_damage: int = maxi(1, int(round(effective_damage)) - total_armor)

	var remaining: int = maxi(0, get_part_hp(slot) - final_damage)
	part_hp[slot] = remaining
	part_damaged.emit(slot, final_damage, remaining, part.max_hp)

	if hit_weakness:
		combat_log_message.emit("Resonance vulnerability ruptured on %s!" % part.name_key)
		_try_grant_break_refund(slot, "Resonance vulnerability struck")

	if remaining <= 0:
		part.is_destroyed = true
		part_bleed_turns[slot] = 0
		ai_controller.clear_slot_intent(slot)
		part_destroyed.emit(slot)
		combat_log_message.emit("%s severed!" % part.name_key)
		if part.is_brain_housing:
			combat_log_message.emit("Cranial housing shattered — cerebral extraction impossible.")
		# ADR-027 v2: Severing/mutilating any anatomical part triggers Break Refund (max 1/turn).
		_try_grant_break_refund(slot, "Anatomical part severed")

	if can_incinerate:
		enemy_incinerated = true
		combat_log_message.emit("Thermal discharge scorches neural tissue — extraction blocked.")

	_check_victory()
	if state == CombatState.PLAYER_TURN:
		intents_updated.emit(get_displayed_intents())
	return true


func perform_light_attack(target_slot: GameEnums.AnatomicalSlot) -> bool:
	if not _can_spend_ap(1) or not is_part_alive(target_slot):
		return false
	_spend_ap(1)
	var dmg: int = LIGHT_ATTACK_BASE_DAMAGE + _get_implant_attack_bonus()
	combat_log_message.emit("Slash aimed at %s." % get_part(target_slot).name_key)
	return _apply_damage_to_part(target_slot, dmg)


func perform_severing_cut(target_slot: GameEnums.AnatomicalSlot) -> bool:
	if not _can_spend_ap(1) or not is_part_alive(target_slot):
		return false
	_spend_ap(1)
	var dmg: int = SEVERING_CUT_BASE_DAMAGE + _get_implant_attack_bonus()
	combat_log_message.emit("Severing Cut tears into %s." % get_part(target_slot).name_key)
	return _apply_damage_to_part(
		target_slot,
		dmg,
		AnatomicalPartData.NO_WEAKNESS,
		false,
		SEVERING_CUT_LIMB_MULTIPLIER
	)


func perform_charged_snp_strike(target_slot: GameEnums.AnatomicalSlot) -> bool:
	if not _can_spend_ap(2) or not is_part_alive(target_slot):
		return false
	_spend_ap(2)
	var dmg: int = CHARGED_SNP_BASE_DAMAGE + (_get_implant_attack_bonus() * 2)
	combat_log_message.emit("Charged SNP Blow impacts %s." % get_part(target_slot).name_key)
	return _apply_damage_to_part(target_slot, dmg)


## ADR-003 & ADR-027 v2: Casts an individual KinesisSpellData from a Kinesis grimoire.
func perform_kinesis_spell(
	kinesis: KinesisData,
	spell: KinesisSpellData,
	target_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
) -> bool:
	if kinesis == null or spell == null:
		return false
	if spell.requires_target and not is_part_alive(target_slot):
		return false
	if not _can_spend_ap(spell.ap_cost):
		return false

	# Enforce ADR-003 (99% Rule) on experience buffer + exo-memories.
	var total_mem_cost: float = float(spell.buffer_cost)
	var exo_needed: int = 0
	var personal_needed: int = 0
	if total_mem_cost > 0.0:
		var avail_exo: float = float(GameState.get_exo_memory(kinesis.resonance_tag))
		var split: Dictionary = ExtractionSystem.calculate_cast_cost(total_mem_cost, avail_exo)
		exo_needed = int(floor(float(split["exo_used"])))
		personal_needed = int(ceil(float(split["personal_required"])))
		if GameState.get_experience(kinesis.resonance_tag) < personal_needed:
			combat_log_message.emit("Insufficient personal Buffer for %s." % LocalizationManager.translate_key(spell.name_key))
			return false
		if exo_needed > 0:
			GameState.spend_exo_memory(kinesis.resonance_tag, exo_needed)
		GameState.spend_experience(kinesis.resonance_tag, personal_needed)

	_spend_ap(spell.ap_cost)

	if spell.corruption_cost > 0.0:
		MindViceManager.add_corruption(spell.corruption_cost)

	if spell.heals_self > 0:
		player_hp = mini(player_max_hp, player_hp + spell.heals_self)
		GameState.player_hp = player_hp
		player_hp_changed.emit(player_hp, player_max_hp)

	if spell.self_armor_bonus > 0:
		player_bonus_armor += spell.self_armor_bonus

	var spell_label: String = LocalizationManager.translate_key(spell.name_key)
	spell_cast.emit(kinesis.kinesis_id, spell.spell_id)

	if not spell.requires_target:
		combat_log_message.emit(
			"%s invoked (+%d vitality, +%d armor)." % [spell_label, spell.heals_self, spell.self_armor_bonus]
		)
		return true

	combat_log_message.emit("%s strikes %s." % [spell_label, get_part(target_slot).name_key])
	var ok: bool = _apply_damage_to_part(
		target_slot,
		spell.base_damage,
		int(kinesis.resonance_tag),
		spell.can_incinerate_corpse,
		spell.sever_multiplier
	)
	if ok and spell.applies_bleed and is_part_alive(target_slot):
		part_bleed_turns[target_slot] = int(part_bleed_turns.get(target_slot, 0)) + 2
		combat_log_message.emit("%s begins hemorrhaging." % get_part(target_slot).name_key)
	return ok


func perform_kinesis(
	kinesis: KinesisData,
	target_slot: GameEnums.AnatomicalSlot,
	is_heavy: bool = false
) -> bool:
	if kinesis == null or not is_part_alive(target_slot):
		return false
	var ap_cost: int = kinesis.ap_cost_heavy if is_heavy else kinesis.ap_cost_minor
	if not _can_spend_ap(ap_cost):
		return false

	# Enforce ADR-003 (99% Rule) on experience buffer + exo-memories.
	var total_mem_cost: float = float(kinesis.buffer_cost) * (1.5 if is_heavy else 1.0)
	var avail_exo: float = float(GameState.get_exo_memory(kinesis.resonance_tag))
	var split: Dictionary = ExtractionSystem.calculate_cast_cost(total_mem_cost, avail_exo)
	var exo_needed: int = int(floor(float(split["exo_used"])))
	var personal_needed: int = int(ceil(float(split["personal_required"])))

	if GameState.get_experience(kinesis.resonance_tag) < personal_needed:
		combat_log_message.emit("Insufficient personal Buffer for %s (need %d)." % [kinesis.name_key, personal_needed])
		return false

	if exo_needed > 0:
		GameState.spend_exo_memory(kinesis.resonance_tag, exo_needed)
	GameState.spend_experience(kinesis.resonance_tag, personal_needed)

	_spend_ap(ap_cost)
	var dmg: int = int(round(float(kinesis.base_damage) * (1.75 if is_heavy else 1.0)))
	var incinerate: bool = is_heavy and kinesis.can_incinerate_corpse
	combat_log_message.emit(
		"%s %s cast on %s." % [
			"Heavy" if is_heavy else "Minor",
			kinesis.name_key,
			get_part(target_slot).name_key,
		]
	)
	return _apply_damage_to_part(target_slot, dmg, int(kinesis.resonance_tag), incinerate)


## ADR-001, ADR-009, ADR-027: Overcast costs 0 AP, permanently burns a Core Memory, and increases Oblivion.
func perform_overcast(
	memory: CoreMemoryData,
	kinesis: KinesisData,
	target_slot: GameEnums.AnatomicalSlot
) -> bool:
	if state != CombatState.PLAYER_TURN:
		return false
	if memory == null or memory.is_burned or kinesis == null or not is_part_alive(target_slot):
		return false

	var burned_via_state: bool = GameState.burn_core_memory(memory.memory_id)
	if not burned_via_state:
		memory.is_burned = true
	MindViceManager.add_forgetfulness(memory.forgetfulness_weight)

	var is_resonant: bool = (memory.resonance_tag == kinesis.resonance_tag)
	var dmg: int = 0
	if is_resonant:
		dmg = int(round(float(kinesis.base_damage) * 2.5))
		combat_log_message.emit(
			"RESONANT OVERCAST [0 AP]: '%s' erased forever — %s erupts!" % [
				memory.title_key,
				kinesis.name_key,
			]
		)
	else:
		dmg = int(round(float(kinesis.base_damage) * 1.3))
		MindViceManager.add_corruption(DISSONANT_CORRUPTION_SPIKE)
		MindViceManager.add_synaptic_stress(DISSONANT_STRESS_SPIKE)
		combat_log_message.emit(
			"DISSONANT OVERCAST [0 AP]: '%s' erased — synaptic recoil!" % memory.title_key
		)

	overcast_executed.emit(memory.memory_id, kinesis.kinesis_id, is_resonant)
	return _apply_damage_to_part(
		target_slot,
		dmg,
		int(kinesis.resonance_tag),
		kinesis.can_incinerate_corpse
	)


func perform_extract() -> bool:
	if not _can_spend_ap(1) or enemy_data == null:
		return false

	var check: Dictionary = ExtractionSystem.can_extract_from(
		GameState.extraction_band,
		enemy_data.biology_state,
		is_enemy_brain_intact()
	)
	if not bool(check["allowed"]):
		combat_log_message.emit("Extraction denied: %s." % String(check["reason"]))
		return false

	_spend_ap(1)
	GameState.add_exo_memory(enemy_data.exo_memory_tag, enemy_data.exo_memory_yield)
	MindViceManager.add_corruption(EXTRACTION_CORRUPTION_GAIN)
	combat_log_message.emit(
		"Extracted +%d Exo-Memory (+%d Corruption)." % [
			enemy_data.exo_memory_yield,
			int(EXTRACTION_CORRUPTION_GAIN),
		]
	)
	intents_updated.emit(get_displayed_intents())
	return true


func perform_guard() -> bool:
	if not _can_spend_ap(1):
		return false
	_spend_ap(1)
	is_guarding = true
	combat_log_message.emit("Defensive stance assumed (50% physical mitigation).")
	return true


func perform_flee() -> bool:
	if not _can_spend_ap(1) or enemy_data == null:
		return false
	if enemy_data.is_boss:
		combat_log_message.emit("No escape from this threshold.")
		return false
	_spend_ap(1)
	state = CombatState.FLED
	combat_log_message.emit("Withdrew back into the shadow of the conduit.")
	combat_ended.emit(state)
	return true


func perform_use_consumable(item_id: StringName) -> bool:
	if not _can_spend_ap(1):
		return false
	if not GameState.consume_item(item_id):
		combat_log_message.emit("Supply exhausted.")
		return false
	_spend_ap(1)
	match item_id:
		&"bandage":
			player_hp = mini(player_max_hp, player_hp + ITEM_BANDAGE_HEAL)
			GameState.player_hp = player_hp
			player_hp_changed.emit(player_hp, player_max_hp)
			combat_log_message.emit("Bound wounds with Field Bandage (+%d vitality)." % ITEM_BANDAGE_HEAL)
		&"sedative":
			player_hp = mini(player_max_hp, player_hp + ITEM_SEDATIVE_HEAL)
			GameState.player_hp = player_hp
			player_hp_changed.emit(player_hp, player_max_hp)
			MindViceManager.recover_synaptic_stress(ITEM_SEDATIVE_STRESS_RECOVERY)
			combat_log_message.emit("Injected Clinical Sedative (+%d vitality, eased stress)." % ITEM_SEDATIVE_HEAL)
		&"neuro_suppressor":
			MindViceManager.purge_corruption(ITEM_SUPPRESSOR_CORRUPTION_PURGE)
			MindViceManager.recover_synaptic_stress(ITEM_SUPPRESSOR_STRESS_RECOVERY)
			combat_log_message.emit("Neuro-Suppressor purged neural Corruption (Oblivion endures).")
		_:
			player_hp = mini(player_max_hp, player_hp + ITEM_HEAL_AMOUNT)
			GameState.player_hp = player_hp
			player_hp_changed.emit(player_hp, player_max_hp)
			MindViceManager.recover_synaptic_stress(ITEM_STRESS_RECOVERY)
			combat_log_message.emit("Applied clinical compound.")
	intents_updated.emit(get_displayed_intents())
	return true


func perform_use_item() -> bool:
	if not _can_spend_ap(1):
		return false
	_spend_ap(1)
	player_hp = mini(player_max_hp, player_hp + ITEM_HEAL_AMOUNT)
	GameState.player_hp = player_hp
	player_hp_changed.emit(player_hp, player_max_hp)
	MindViceManager.recover_synaptic_stress(ITEM_STRESS_RECOVERY)
	combat_log_message.emit("Applied clinical sedative (+%d vitality)." % ITEM_HEAL_AMOUNT)
	intents_updated.emit(get_displayed_intents())
	return true


func perform_change_distance(target_distance: GameEnums.CombatDistance) -> bool:
	if not _can_spend_ap(1) or target_distance == current_distance:
		return false
	_spend_ap(1)
	current_distance = target_distance
	distance_changed.emit(current_distance)
	combat_log_message.emit("Repositioned to %s range." % _distance_label(current_distance))
	return true


func end_player_turn() -> void:
	if state != CombatState.PLAYER_TURN:
		return
	state = CombatState.ENEMY_TURN
	turn_started.emit(turn_number, state)
	_execute_enemy_turn()


func _execute_enemy_turn() -> void:
	var real_intents: Dictionary = ai_controller.get_real_intents()
	var def_bonus: int = _get_implant_defense_bonus() + player_bonus_armor

	for part: AnatomicalPartData in runtime_parts:
		if part == null or part.is_destroyed or get_part_hp(part.slot) <= 0:
			continue
		var intent: EnemyAIController.PartIntent = int(
			real_intents.get(part.slot, EnemyAIController.PartIntent.NONE)
		) as EnemyAIController.PartIntent
		match intent:
			EnemyAIController.PartIntent.SLASH:
				var dmg: int = maxi(1, 12 - def_bonus)
				if is_guarding:
					dmg = maxi(1, int(floor(float(dmg) * 0.5)))
				_damage_player(dmg, "%s tears across you (-%d vitality)." % [part.name_key, dmg])
			EnemyAIController.PartIntent.PSYCHIC_CHARGE:
				var dmg: int = maxi(1, 6 - def_bonus)
				if is_guarding:
					dmg = maxi(1, int(floor(float(dmg) * 0.5)))
				MindViceManager.add_synaptic_stress(12.0)
				_damage_player(dmg, "%s unleashes synaptic pressure (-%d vitality)." % [part.name_key, dmg])
			EnemyAIController.PartIntent.GRAB:
				var dmg: int = maxi(1, 5 - def_bonus)
				if is_guarding:
					dmg = maxi(1, int(floor(float(dmg) * 0.5)))
				if current_distance != GameEnums.CombatDistance.MELEE:
					current_distance = GameEnums.CombatDistance.MELEE
					distance_changed.emit(current_distance)
				_damage_player(dmg, "%s drags you to MELEE (-%d vitality)." % [part.name_key, dmg])
			EnemyAIController.PartIntent.DEFEND:
				enemy_bonus_armor += 3
				combat_log_message.emit("%s braces its hide." % part.name_key)
			EnemyAIController.PartIntent.CORRUPT_GAZE:
				MindViceManager.add_corruption(10.0)
				MindViceManager.add_synaptic_stress(6.0)
				combat_log_message.emit("%s fixes a festering gaze on your mind." % part.name_key)
			_:
				pass

		if state != CombatState.ENEMY_TURN:
			return

	# Process Bleed hemorrhage on living enemy parts
	for part: AnatomicalPartData in runtime_parts:
		if part == null or part.is_destroyed:
			continue
		var bleed_rem: int = int(part_bleed_turns.get(part.slot, 0))
		if bleed_rem > 0:
			part_bleed_turns[part.slot] = bleed_rem - 1
			var new_hp: int = maxi(0, get_part_hp(part.slot) - BLEED_DAMAGE_PER_TURN)
			part_hp[part.slot] = new_hp
			part_damaged.emit(part.slot, BLEED_DAMAGE_PER_TURN, new_hp, part.max_hp)
			combat_log_message.emit("%s bleeds profusely." % part.name_key)
			if new_hp <= 0:
				part.is_destroyed = true
				part_bleed_turns[part.slot] = 0
				part_destroyed.emit(part.slot)
				combat_log_message.emit("%s collapses from blood loss!" % part.name_key)
			_check_victory()
			if state != CombatState.ENEMY_TURN:
				return

	if state == CombatState.ENEMY_TURN:
		_begin_player_turn()


func _damage_player(amount: int, log_text: String) -> void:
	player_hp = maxi(0, player_hp - amount)
	GameState.player_hp = player_hp
	player_hp_changed.emit(player_hp, player_max_hp)
	combat_log_message.emit(log_text)
	if player_hp <= 0:
		state = CombatState.DEFEAT
		combat_log_message.emit("DEFEAT: Consciousness severed.")
		combat_ended.emit(state)


func _check_victory() -> void:
	var torso: AnatomicalPartData = get_part(GameEnums.AnatomicalSlot.TORSO)
	var torso_dead: bool = (torso != null and torso.is_destroyed)
	var all_dead: bool = true
	for part: AnatomicalPartData in runtime_parts:
		if part != null and not part.is_destroyed:
			all_dead = false
			break

	if torso_dead or all_dead:
		state = CombatState.VICTORY
		if enemy_data != null and enemy_data.obol_reward > 0:
			GameState.add_obols(enemy_data.obol_reward)
			combat_log_message.emit(
				"VICTORY: %s felled (+%d Obols)." % [enemy_data.name_key, enemy_data.obol_reward]
			)
		else:
			combat_log_message.emit("VICTORY: Target neutralized.")
		combat_ended.emit(state)


static func _distance_label(dist: GameEnums.CombatDistance) -> String:
	match dist:
		GameEnums.CombatDistance.MELEE:
			return "MELEE"
		GameEnums.CombatDistance.MID:
			return "MID"
		GameEnums.CombatDistance.FAR:
			return "FAR"
	return "MID"
