class_name CombatManager
extends Node

## 100% Solo frontal anatomical combat state machine (ADR-010, ADR-011, ADR-013, ADR-023, ADR-027 v2, W08-C).
## 6 independent anatomical slots, deterministic Hit/Miss accuracy engine, lethal decapitation,
## ENEMY_INCAPACITATED final choice ([FINISH OFF] / [EXTRACT] / [LEAVE IT]), Multi-Spell Grimoire,
## and Break Refund (+1 AP, max 1/turn) on limb mutilation OR Resonance weakness.

enum CombatState {
	IDLE,
	PLAYER_TURN,
	ENEMY_TURN,
	ENEMY_INCAPACITATED,
	MORTALLY_WOUNDED,
	VICTORY,
	DEFEAT,
	FLED,
	SPARED_INCAPACITATED,
	CAPTURED,
}

enum PlayerAction {
	LIGHT_ATTACK,
	SEVERING_CUT,
	WIDE_CLEAVE,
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
	FINISH_OFF,
	LEAVE_IT,
}

const MAX_AP_PER_TURN: int = 2
const DEFAULT_PLAYER_MAX_HP: int = 100
const LIGHT_ATTACK_BASE_DAMAGE: int = 10
const LIGHT_ATTACK_ACCURACY: float = 0.85
const SEVERING_CUT_BASE_DAMAGE: int = 9
const SEVERING_CUT_ACCURACY: float = 0.78
const SEVERING_CUT_LIMB_MULTIPLIER: float = 1.45
const CHARGED_SNP_BASE_DAMAGE: int = 24
const CHARGED_SNP_ACCURACY: float = 0.80
const WIDE_CLEAVE_BASE_DAMAGE: int = 11
const WIDE_CLEAVE_ACCURACY: float = 0.82
const LEGACY_KINESIS_ACCURACY: float = 0.88
const STAGGERED_HEAD_BONUS: float = 0.25
const PRONE_HEAD_BONUS: float = 0.65
const BLEED_DAMAGE_PER_TURN: int = 4
const ITEM_BANDAGE_HEAL: int = 28
const ITEM_SEDATIVE_HEAL: int = 12
const ITEM_SEDATIVE_STRESS_RECOVERY: float = 22.0
const ITEM_SUPPRESSOR_CORRUPTION_PURGE: float = 18.0
const ITEM_SUPPRESSOR_STRESS_RECOVERY: float = 10.0
const ITEM_HEAL_AMOUNT: int = 20
const ITEM_STRESS_RECOVERY: float = 15.0
const EXTRACTION_CORRUPTION_GAIN: float = 5.0
const EXTRACTION_FAIL_STRESS_PENALTY: float = 5.0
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
signal attack_missed(attacker_is_player: bool, target_slot: GameEnums.AnatomicalSlot, action_id: StringName)
signal action_performed(action_id: StringName, target_slot: GameEnums.AnatomicalSlot, hit: bool, meta: Dictionary)
signal enemy_action_performed(part_slot: GameEnums.AnatomicalSlot, intent: EnemyAIController.PartIntent, hit: bool, damage: int)
signal enemy_incapacitated()
signal enemy_mortally_wounded()
signal enemy_decapitated()
signal extraction_resisted()
signal forced_tuning_executed(target_tag: GameEnums.ResonanceTag, shredded_fragments: Array[String])
signal surgical_loot_harvested(loot: Dictionary)
signal player_captured_non_lethally(enemy_id: StringName)
signal predator_extraction_attempted(enemy_id: StringName)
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
var extracted_while_incapacitated: bool = false
var enemy_is_fresh_corpse: bool = false
var enemy_brain_shredded: bool = false
var last_excision_loot: Dictionary = {}
var last_action_hit: bool = true
var last_extraction_succeeded: bool = false
var ai_controller: EnemyAIController = EnemyAIController.new()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func start_combat(enemy_template: EnemyData, starting_player_hp: int = DEFAULT_PLAYER_MAX_HP, max_player_hp_override: int = -1) -> void:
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
	var anatomy_max_hp: int = BodyAnatomySystem.BASE_HUMAN_MAX_HP
	if GameState.anatomy_system != null:
		anatomy_max_hp += GameState.anatomy_system.get_total_max_hp_bonus()
	if max_player_hp_override > 0:
		player_max_hp = maxi(1, max_player_hp_override)
		player_hp = clampi(starting_player_hp, 1, player_max_hp)
	elif starting_player_hp == DEFAULT_PLAYER_MAX_HP:
		player_max_hp = maxi(DEFAULT_PLAYER_MAX_HP, anatomy_max_hp)
		player_hp = player_max_hp
	else:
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
	extracted_while_incapacitated = false
	enemy_is_fresh_corpse = false
	enemy_brain_shredded = false
	last_excision_loot = {}
	last_action_hit = true
	last_extraction_succeeded = false

	if MemoryChainManager != null:
		MemoryChainManager.try_unlock_for_enemy(enemy_data)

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


func get_severed_leg_count() -> int:
	var count: int = 0
	for leg_slot: GameEnums.AnatomicalSlot in [GameEnums.AnatomicalSlot.LEFT_LEG, GameEnums.AnatomicalSlot.RIGHT_LEG]:
		var part: AnatomicalPartData = get_part(leg_slot)
		if part != null and (part.is_destroyed or get_part_hp(leg_slot) <= 0):
			count += 1
	return count


func is_enemy_staggered() -> bool:
	return get_severed_leg_count() == 1


func is_enemy_prone() -> bool:
	var has_any_leg: bool = (
		get_part(GameEnums.AnatomicalSlot.LEFT_LEG) != null
		or get_part(GameEnums.AnatomicalSlot.RIGHT_LEG) != null
	)
	if not has_any_leg:
		return false
	return not is_part_alive(GameEnums.AnatomicalSlot.LEFT_LEG) and not is_part_alive(GameEnums.AnatomicalSlot.RIGHT_LEG)


## W08-C: Transparent, deterministic accuracy calculation for player attacks.
func calculate_player_hit_chance(
	target_slot: GameEnums.AnatomicalSlot,
	base_accuracy: float,
	is_sure_hit: bool = false
) -> float:
	if is_sure_hit or state == CombatState.ENEMY_INCAPACITATED or state == CombatState.MORTALLY_WOUNDED:
		return 1.0
	var part: AnatomicalPartData = get_part(target_slot)
	var penalty: float = part.evasion_penalty if part != null else 0.0
	var anatomy_acc: float = GameState.anatomy_system.get_total_accuracy_bonus() if GameState.anatomy_system != null else 0.0
	var chance: float = base_accuracy + penalty + anatomy_acc
	if target_slot == GameEnums.AnatomicalSlot.HEAD:
		if is_enemy_prone():
			chance += PRONE_HEAD_BONUS
		elif is_enemy_staggered():
			chance += STAGGERED_HEAD_BONUS
	return clampf(chance, 0.05, 0.98)


## W08-C: Qualitative accuracy label key for Aim Mode (zero numerical HP or percentage clutter).
func get_qualitative_accuracy_key(
	target_slot: GameEnums.AnatomicalSlot,
	base_accuracy: float,
	is_sure_hit: bool = false
) -> String:
	if is_sure_hit or state == CombatState.ENEMY_INCAPACITATED:
		return "COMBAT_ACC_SURE"
	var chance: float = calculate_player_hit_chance(target_slot, base_accuracy, false)
	if target_slot == GameEnums.AnatomicalSlot.HEAD and is_enemy_prone():
		return "COMBAT_ACC_EXPOSED"
	if chance >= 0.85:
		return "COMBAT_ACC_EXPOSED" if target_slot == GameEnums.AnatomicalSlot.HEAD else "COMBAT_ACC_LIKELY"
	if chance >= 0.70:
		return "COMBAT_ACC_LIKELY"
	if chance >= 0.50:
		return "COMBAT_ACC_MODERATE"
	if chance >= 0.30:
		return "COMBAT_ACC_HARD"
	return "COMBAT_ACC_VERY_HARD"


## W08-C: Enemy attack accuracy (can miss! Reduced by GUARD, FAR distance, limb damage, or PRONE).
func calculate_enemy_hit_chance(part: AnatomicalPartData, intent: EnemyAIController.PartIntent) -> float:
	var base: float = 0.82
	match intent:
		EnemyAIController.PartIntent.SLASH:
			base = 0.82
		EnemyAIController.PartIntent.GRAB:
			base = 0.80
		EnemyAIController.PartIntent.PSYCHIC_CHARGE:
			base = 0.85
		EnemyAIController.PartIntent.CORRUPT_GAZE:
			base = 0.82
		_:
			return 1.0
	if is_guarding:
		base -= 0.25
	if current_distance == GameEnums.CombatDistance.FAR:
		base -= 0.20
	if part != null:
		var ratio: float = float(get_part_hp(part.slot)) / float(maxi(1, part.max_hp))
		if ratio <= 0.50:
			base -= 0.12
	if is_enemy_prone():
		base -= 0.15
	return clampf(base, 0.10, 0.95)


func _roll_hit(hit_chance: float) -> bool:
	if hit_chance >= 1.0:
		return true
	return rng.randf() < hit_chance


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
	if MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"enemy_vitals"):
		return MemoryChainManager.AMNESIA_MASK
	if MindViceManager.is_ui_lying():
		var idx: int = (int(slot) + maxi(1, turn_number)) % HALLUCINATED_STATE_KEYS.size()
		return LocalizationManager.translate_key(HALLUCINATED_STATE_KEYS[idx])
	var base_text: String = LocalizationManager.translate_key(get_part_condition_key(slot))
	if is_part_bleeding(slot) and not base_text.to_lower().contains("bleed") and not base_text.to_lower().contains("sanguin"):
		return "%s [Bleed]" % base_text
	return base_text


func get_observed_enemy_name() -> String:
	if enemy_data == null:
		return ""
	if MemoryChainManager != null:
		return MemoryChainManager.mask_entity_label(enemy_data.enemy_id, enemy_data.name_key)
	return enemy_data.name_key


func get_observed_accuracy_label(target_slot: GameEnums.AnatomicalSlot, base_accuracy: float, is_sure_hit: bool = false) -> String:
	if MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"combat_odds"):
		return "%s%%" % MemoryChainManager.AMNESIA_MASK
	return LocalizationManager.translate_key(get_qualitative_accuracy_key(target_slot, base_accuracy, is_sure_hit))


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
	if enemy_incinerated or enemy_brain_shredded:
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
	if GameState.anatomy_system != null:
		total += GameState.anatomy_system.get_total_damage_reduction()
	if GameState.inventory_system != null:
		total += GameState.inventory_system.get_total_equipment_dr()
	return total


func _get_active_weapon() -> WeaponData:
	if GameState.inventory_system != null:
		return GameState.inventory_system.equipped_weapon
	return null


func _get_weapon_base_damage(fallback: int) -> int:
	var w: WeaponData = _get_active_weapon()
	return w.base_damage if w != null else fallback


func _get_weapon_sever_mult(fallback: float) -> float:
	var w: WeaponData = _get_active_weapon()
	return w.sever_multiplier if w != null else fallback


func _get_weapon_accuracy_mod() -> float:
	var w: WeaponData = _get_active_weapon()
	var relic_acc: float = GameState.inventory_system.get_total_relic_accuracy_bonus() if GameState.inventory_system != null else 0.0
	return (w.accuracy_modifier if w != null else 0.0) + relic_acc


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
	sever_multiplier: float = 1.0,
	check_end_states: bool = true,
	ignore_armor: bool = false
) -> bool:
	var part: AnatomicalPartData = get_part(slot)
	if part == null or part.is_destroyed:
		return false

	var hit_weakness: bool = (
		resonance_tag != AnatomicalPartData.NO_WEAKNESS
		and part.weak_resonance_tag == resonance_tag
	)

	var effective_damage: float = float(raw_damage)
	var anatomy_sever: float = GameState.anatomy_system.get_total_sever_bonus() if GameState.anatomy_system != null else 0.0
	var total_sever_mult: float = sever_multiplier + anatomy_sever
	if slot != GameEnums.AnatomicalSlot.TORSO and total_sever_mult > 1.0:
		effective_damage *= total_sever_mult
	if hit_weakness:
		effective_damage *= 1.5

	var total_armor: int = 0 if ignore_armor else (part.armor + enemy_bonus_armor)
	var final_damage: int = maxi(1, int(round(effective_damage)) - total_armor)

	var remaining: int = maxi(0, get_part_hp(slot) - final_damage)
	part_hp[slot] = remaining
	part_damaged.emit(slot, final_damage, remaining, part.max_hp)

	if hit_weakness:
		combat_log_message.emit("Resonance vulnerability ruptured on %s!" % part.name_key)
		_try_grant_break_refund(slot, "Resonance vulnerability struck")

	var was_decapitated: bool = false
	if remaining <= 0:
		part.is_destroyed = true
		part_bleed_turns[slot] = 0
		ai_controller.clear_slot_intent(slot)
		part_destroyed.emit(slot)
		combat_log_message.emit("%s severed!" % part.name_key)
		if part.is_brain_housing:
			was_decapitated = true
			combat_log_message.emit("FATAL DECAPITATION: Cranial housing shattered — cerebral extraction impossible.")
		# ADR-027 v2: Severing/mutilating any anatomical part triggers Break Refund (max 1/turn).
		_try_grant_break_refund(slot, "Anatomical part severed")

		if slot == GameEnums.AnatomicalSlot.LEFT_LEG or slot == GameEnums.AnatomicalSlot.RIGHT_LEG:
			if is_enemy_prone():
				combat_log_message.emit("Target collapses PRONE — Cranium is now EXPOSED!")
			elif is_enemy_staggered():
				combat_log_message.emit("Target STAGGERED — Cranium balance compromised.")

	if can_incinerate:
		enemy_incinerated = true
		combat_log_message.emit("Thermal discharge scorches neural tissue — extraction blocked.")

	if was_decapitated:
		enemy_decapitated.emit()
		_complete_victory("FATAL DECAPITATION")
		return true

	if check_end_states:
		_check_victory_or_incapacitated()
	if state == CombatState.PLAYER_TURN:
		intents_updated.emit(get_displayed_intents())
	return true


func perform_light_attack(target_slot: GameEnums.AnatomicalSlot) -> bool:
	if not _can_spend_ap(1) or not is_part_alive(target_slot):
		return false
	_spend_ap(1)
	var chance: float = calculate_player_hit_chance(target_slot, LIGHT_ATTACK_ACCURACY + _get_weapon_accuracy_mod(), false)
	if not _roll_hit(chance):
		last_action_hit = false
		combat_log_message.emit("Slash aimed at %s — MISS!" % get_part(target_slot).name_key)
		attack_missed.emit(true, target_slot, &"slash")
		action_performed.emit(&"slash", target_slot, false, {})
		return true
	last_action_hit = true
	var w: WeaponData = _get_active_weapon()
	var dmg: int = _get_weapon_base_damage(LIGHT_ATTACK_BASE_DAMAGE) + _get_implant_attack_bonus()
	var sev: float = _get_weapon_sever_mult(1.0)
	var incinerates: bool = w.can_incinerate_corpse if w != null else false
	combat_log_message.emit("Slash tears across %s." % get_part(target_slot).name_key)
	action_performed.emit(&"slash", target_slot, true, {})
	return _apply_damage_to_part(target_slot, dmg, AnatomicalPartData.NO_WEAKNESS, incinerates, sev)


func perform_severing_cut(target_slot: GameEnums.AnatomicalSlot) -> bool:
	if not _can_spend_ap(1) or not is_part_alive(target_slot):
		return false
	_spend_ap(1)
	var chance: float = calculate_player_hit_chance(target_slot, SEVERING_CUT_ACCURACY + _get_weapon_accuracy_mod(), false)
	if not _roll_hit(chance):
		last_action_hit = false
		combat_log_message.emit("Severing Cut misses %s!" % get_part(target_slot).name_key)
		attack_missed.emit(true, target_slot, &"severing_cut")
		action_performed.emit(&"severing_cut", target_slot, false, {})
		return true
	last_action_hit = true
	var dmg: int = maxi(1, _get_weapon_base_damage(SEVERING_CUT_BASE_DAMAGE)) + _get_implant_attack_bonus()
	var sev: float = maxf(SEVERING_CUT_LIMB_MULTIPLIER, _get_weapon_sever_mult(1.0) * 1.25)
	combat_log_message.emit("Severing Cut bites into %s." % get_part(target_slot).name_key)
	action_performed.emit(&"severing_cut", target_slot, true, {})
	return _apply_damage_to_part(
		target_slot,
		dmg,
		AnatomicalPartData.NO_WEAKNESS,
		false,
		sev
	)


func perform_charged_snp_strike(target_slot: GameEnums.AnatomicalSlot) -> bool:
	if not _can_spend_ap(2) or not is_part_alive(target_slot):
		return false
	_spend_ap(2)
	var chance: float = calculate_player_hit_chance(target_slot, CHARGED_SNP_ACCURACY, false)
	if not _roll_hit(chance):
		last_action_hit = false
		combat_log_message.emit("Charged SNP Blow whiffs past %s!" % get_part(target_slot).name_key)
		attack_missed.emit(true, target_slot, &"charged_snp")
		action_performed.emit(&"charged_snp", target_slot, false, {})
		return true
	last_action_hit = true
	var dmg: int = CHARGED_SNP_BASE_DAMAGE + (_get_implant_attack_bonus() * 2)
	combat_log_message.emit("Charged SNP Blow impacts %s." % get_part(target_slot).name_key)
	action_performed.emit(&"charged_snp", target_slot, true, {})
	return _apply_damage_to_part(target_slot, dmg)


## W08-C: Explicit multi-part cleave (2 AP, is_multi_part_cleave = true) sweeping living arms or legs.
func perform_wide_cleave(primary_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.LEFT_ARM) -> bool:
	if not _can_spend_ap(2):
		return false
	var targets: Array[GameEnums.AnatomicalSlot] = []
	if primary_slot == GameEnums.AnatomicalSlot.LEFT_LEG or primary_slot == GameEnums.AnatomicalSlot.RIGHT_LEG:
		for s: GameEnums.AnatomicalSlot in [GameEnums.AnatomicalSlot.LEFT_LEG, GameEnums.AnatomicalSlot.RIGHT_LEG]:
			if is_part_alive(s):
				targets.append(s)
	else:
		for s: GameEnums.AnatomicalSlot in [GameEnums.AnatomicalSlot.LEFT_ARM, GameEnums.AnatomicalSlot.RIGHT_ARM]:
			if is_part_alive(s):
				targets.append(s)
	if targets.is_empty():
		if is_part_alive(primary_slot):
			targets.append(primary_slot)
		elif is_part_alive(GameEnums.AnatomicalSlot.TORSO):
			targets.append(GameEnums.AnatomicalSlot.TORSO)
		else:
			return false

	_spend_ap(2)
	var dmg: int = WIDE_CLEAVE_BASE_DAMAGE + _get_implant_attack_bonus()
	var any_hit: bool = false
	for slot: GameEnums.AnatomicalSlot in targets:
		var chance: float = calculate_player_hit_chance(slot, WIDE_CLEAVE_ACCURACY, false)
		if _roll_hit(chance):
			any_hit = true
			combat_log_message.emit("Wide Cleave slashes %s." % get_part(slot).name_key)
			_apply_damage_to_part(slot, dmg, AnatomicalPartData.NO_WEAKNESS, false, 1.1, false)
		else:
			combat_log_message.emit("Wide Cleave misses %s." % get_part(slot).name_key)
			attack_missed.emit(true, slot, &"wide_cleave")
	last_action_hit = any_hit
	action_performed.emit(&"wide_cleave", targets[0], any_hit, { "multi_part": true })
	_check_victory_or_incapacitated()
	if state == CombatState.PLAYER_TURN:
		intents_updated.emit(get_displayed_intents())
	return true


## ADR-003, ADR-027 v2 & Week 09B: Casts an individual KinesisSpellData.
## Enforces GameState.is_kinesis_awakened and integrates MemoryChainManager Hybrid / Pure Personal / Parasite cast economy.
func perform_kinesis_spell(
	kinesis: KinesisData,
	spell: KinesisSpellData,
	target_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO,
	chosen_op_memory_ids: Array[StringName] = [],
	use_parasite: bool = false,
	prefer_hybrid_exo: bool = true
) -> bool:
	if kinesis == null or spell == null:
		return false
	if not GameState.is_kinesis_awakened:
		combat_log_message.emit("Kinesis remains sealed until the Awakening.")
		return false
	if spell.requires_target and not is_part_alive(target_slot):
		return false
	if not _can_spend_ap(spell.ap_cost):
		return false

	# Phase 2.5 MemoryChainManager economy (active when operational memories / parasite passed OR clinical intake run)
	var use_memory_chain: bool = (
		not chosen_op_memory_ids.is_empty()
		or use_parasite
		or bool(GameState.get_narrative_flag(&"clinical_intake_completed", false))
	)
	if use_memory_chain and MemoryChainManager != null:
		var payment: Dictionary = MemoryChainManager.pay_cast_cost(
			kinesis.resonance_tag,
			spell.ap_cost,
			chosen_op_memory_ids,
			use_parasite,
			prefer_hybrid_exo
		)
		if not bool(payment.get("ok", false)):
			combat_log_message.emit("Cannot channel %s: %s." % [LocalizationManager.translate_key(spell.name_key), String(payment.get("reason", "INSUFFICIENT_MEMORIES"))])
			return false
	else:
		# Legacy W04-W08 Buffer + 99% Exo + ADR-034 False Self fallback for non-intake unit tests
		var total_mem_cost: float = float(spell.buffer_cost)
		if total_mem_cost > 0.0:
			var avail_exo: float = float(GameState.get_exo_memory(kinesis.resonance_tag))
			var avail_assim: float = GameState.anatomy_system.assimilated_exo_memories if GameState.anatomy_system != null else 0.0
			var split: Dictionary = ExtractionSystem.calculate_cast_cost(total_mem_cost, avail_exo, avail_assim)
			var exo_needed: int = int(floor(float(split["exo_used"])))
			var personal_needed: int = int(ceil(float(split["personal_required"])))
			var avail_personal: int = GameState.get_experience(kinesis.resonance_tag)
			if avail_personal >= personal_needed:
				if exo_needed > 0:
					GameState.spend_exo_memory(kinesis.resonance_tag, exo_needed)
				GameState.spend_experience(kinesis.resonance_tag, personal_needed)
			elif GameState.anatomy_system != null and float(avail_personal) + GameState.anatomy_system.assimilated_exo_memories >= float(personal_needed):
				var shortfall: float = float(personal_needed - avail_personal)
				if exo_needed > 0:
					GameState.spend_exo_memory(kinesis.resonance_tag, exo_needed)
				if avail_personal > 0:
					GameState.spend_experience(kinesis.resonance_tag, avail_personal)
				GameState.anatomy_system.consume_assimilated_exo_for_cast(shortfall)
				combat_log_message.emit("FALSE SELF: Assimilated Exo-Memories paid the personal cost (Sense of Self eroded).")
			else:
				combat_log_message.emit("Insufficient personal Buffer for %s." % LocalizationManager.translate_key(spell.name_key))
				return false

	_spend_ap(spell.ap_cost)

	if spell.corruption_cost > 0.0:
		MindViceManager.add_corruption(spell.corruption_cost)

	var spell_label: String = LocalizationManager.translate_key(spell.name_key)
	spell_cast.emit(kinesis.kinesis_id, spell.spell_id)

	if not spell.requires_target:
		if spell.heals_self > 0:
			player_hp = mini(player_max_hp, player_hp + spell.heals_self)
			GameState.player_hp = player_hp
			player_hp_changed.emit(player_hp, player_max_hp)
		if spell.self_armor_bonus > 0:
			player_bonus_armor += spell.self_armor_bonus
		last_action_hit = true
		action_performed.emit(spell.spell_id, target_slot, true, { "kinesis": kinesis.kinesis_id })
		combat_log_message.emit(
			"%s invoked (+%d vitality, +%d armor)." % [spell_label, spell.heals_self, spell.self_armor_bonus]
		)
		return true

	# Roll accuracy for targeted spell
	var chance: float = calculate_player_hit_chance(target_slot, spell.base_accuracy, spell.is_sure_hit)
	if not _roll_hit(chance):
		last_action_hit = false
		combat_log_message.emit("%s misses %s!" % [spell_label, get_part(target_slot).name_key])
		attack_missed.emit(true, target_slot, spell.spell_id)
		action_performed.emit(spell.spell_id, target_slot, false, { "kinesis": kinesis.kinesis_id })
		return true

	last_action_hit = true
	if spell.heals_self > 0:
		player_hp = mini(player_max_hp, player_hp + spell.heals_self)
		GameState.player_hp = player_hp
		player_hp_changed.emit(player_hp, player_max_hp)
	if spell.self_armor_bonus > 0:
		player_bonus_armor += spell.self_armor_bonus

	combat_log_message.emit("%s strikes %s." % [spell_label, get_part(target_slot).name_key])
	action_performed.emit(spell.spell_id, target_slot, true, { "kinesis": kinesis.kinesis_id })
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
	if not GameState.is_kinesis_awakened:
		combat_log_message.emit("Kinesis remains sealed until the Awakening.")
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
	var chance: float = calculate_player_hit_chance(target_slot, LEGACY_KINESIS_ACCURACY, false)
	if not _roll_hit(chance):
		last_action_hit = false
		combat_log_message.emit("%s misses %s!" % [kinesis.name_key, get_part(target_slot).name_key])
		attack_missed.emit(true, target_slot, kinesis.kinesis_id)
		action_performed.emit(&"legacy_kinesis", target_slot, false, {})
		return true

	last_action_hit = true
	var dmg: int = int(round(float(kinesis.base_damage) * (1.75 if is_heavy else 1.0)))
	var incinerate: bool = is_heavy and kinesis.can_incinerate_corpse
	combat_log_message.emit(
		"%s %s cast on %s." % [
			"Heavy" if is_heavy else "Minor",
			kinesis.name_key,
			get_part(target_slot).name_key,
		]
	)
	action_performed.emit(&"legacy_kinesis", target_slot, true, {})
	return _apply_damage_to_part(target_slot, dmg, int(kinesis.resonance_tag), incinerate)


## ADR-001, ADR-009, ADR-027, Week 09B: Overcast costs 0 AP, is ALWAYS Sure-Hit, ignores Guard/armor,
## x2 damage & sever, permanently burns a Core Memory, raises Oblivion & False Vacuum Instability.
func perform_overcast(
	memory: CoreMemoryData,
	kinesis: KinesisData,
	target_slot: GameEnums.AnatomicalSlot
) -> bool:
	if state != CombatState.PLAYER_TURN:
		return false
	if not GameState.is_kinesis_awakened:
		combat_log_message.emit("Kinesis remains sealed until the Awakening.")
		return false
	if memory == null or memory.is_burned or kinesis == null or not is_part_alive(target_slot):
		return false

	var burned_via_state: bool = GameState.burn_core_memory(memory.memory_id)
	if not burned_via_state:
		memory.is_burned = true
	MindViceManager.add_forgetfulness(memory.forgetfulness_weight)
	if MetaSaveManager != null:
		MetaSaveManager.add_instability(0.08)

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

	last_action_hit = true
	overcast_executed.emit(memory.memory_id, kinesis.kinesis_id, is_resonant)
	action_performed.emit(&"overcast", target_slot, true, { "resonant": is_resonant })
	return _apply_damage_to_part(
		target_slot,
		dmg,
		int(kinesis.resonance_tag),
		kinesis.can_incinerate_corpse,
		2.0,
		true,
		true
	)


## Vicarious Overcast (False Self — ADR-034, CATALOG_MEMORIES_ORIGINS.md):
## Burns 40 Assimilated Exo-Memories instead of a Core Memory (-12% Sense of Self, +10% Corruption).
func perform_vicarious_overcast(
	kinesis: KinesisData,
	target_slot: GameEnums.AnatomicalSlot
) -> bool:
	if state != CombatState.PLAYER_TURN:
		return false
	if not GameState.is_kinesis_awakened:
		combat_log_message.emit("Kinesis remains sealed until the Awakening.")
		return false
	if kinesis == null or not is_part_alive(target_slot) or MemoryChainManager == null:
		return false

	var vic: Dictionary = MemoryChainManager.execute_vicarious_overcast()
	if not bool(vic.get("ok", false)):
		combat_log_message.emit("Vicarious Overcast unavailable: requires 40 Assimilated Exo-Memories.")
		return false
	if MetaSaveManager != null:
		MetaSaveManager.add_instability(0.06)

	var dmg_mult: float = 2.0 + (GameState.anatomy_system.get_assimilated_damage_bonus() if GameState.anatomy_system != null else 0.0)
	var dmg: int = int(round(float(kinesis.base_damage) * dmg_mult))
	last_action_hit = true
	combat_log_message.emit("VICARIOUS OVERCAST [0 AP]: 40 Assimilated Exo-Memories incinerated — False Self erupts!")
	overcast_executed.emit(&"vicarious_assimilated", kinesis.kinesis_id, true)
	action_performed.emit(&"overcast", target_slot, true, { "resonant": true, "vicarious": true })
	return _apply_damage_to_part(
		target_slot,
		dmg,
		int(kinesis.resonance_tag),
		kinesis.can_incinerate_corpse,
		2.0,
		true,
		true
	)


func get_extraction_success_chance() -> float:
	if enemy_data == null:
		return 0.0
	var is_helpless: bool = (
		state == CombatState.ENEMY_INCAPACITATED
		or state == CombatState.MORTALLY_WOUNDED
		or enemy_is_fresh_corpse
	)
	var anatomy_bonus: float = GameState.anatomy_system.get_total_extraction_bonus() if GameState.anatomy_system != null else 0.0
	return ExtractionSystem.calculate_extraction_chance(
		runtime_parts,
		part_hp,
		is_helpless,
		enemy_data.biology_state,
		is_enemy_staggered(),
		is_enemy_prone(),
		anatomy_bonus
	)


func perform_extract(mode: ExtractionSystem.ExtractionMode = ExtractionSystem.ExtractionMode.TACTICAL_INDUCTION) -> bool:
	if enemy_data == null:
		return false
	var is_helpless_window: bool = (
		state == CombatState.ENEMY_INCAPACITATED
		or state == CombatState.MORTALLY_WOUNDED
	)
	if is_helpless_window:
		if extracted_while_incapacitated:
			combat_log_message.emit("Neural residue already drained from immobilized target.")
			return false
	elif not _can_spend_ap(1):
		return false

	var check: Dictionary = ExtractionSystem.can_extract_from(
		GameState.extraction_band,
		enemy_data.biology_state,
		is_enemy_brain_intact()
	)
	if not bool(check["allowed"]):
		last_extraction_succeeded = false
		combat_log_message.emit("Extraction denied: %s." % String(check["reason"]))
		return false

	if is_helpless_window:
		extracted_while_incapacitated = true
	else:
		_spend_ap(1)

	var chance: float = get_extraction_success_chance()
	if not _roll_hit(chance):
		last_action_hit = false
		last_extraction_succeeded = false
		MindViceManager.add_synaptic_stress(EXTRACTION_FAIL_STRESS_PENALTY)
		extraction_resisted.emit()
		action_performed.emit(&"extract_resisted", GameEnums.AnatomicalSlot.HEAD, false, {})
		combat_log_message.emit("Extraction resisted! Target thrashes free (+%d Synaptic Stress)." % int(EXTRACTION_FAIL_STRESS_PENALTY))
		intents_updated.emit(get_displayed_intents())
		return true

	var cor_discount: float = GameState.anatomy_system.get_extraction_corruption_discount() if GameState.anatomy_system != null else 0.0
	var base_cor_gain: float = maxf(1.0, EXTRACTION_CORRUPTION_GAIN - cor_discount)
	var school_tag: GameEnums.ResonanceTag = GameEnums.get_tag_for_school(GameState.selected_macro_school)
	var yield_bonus: float = 0.0
	if GameState.inventory_system != null:
		for relic: RelicData in GameState.inventory_system.get_active_relics():
			yield_bonus += relic.extraction_yield_bonus

	var any_bleeding: bool = false
	for slot_k: Variant in part_bleed_turns.keys():
		if int(part_bleed_turns[slot_k]) > 0:
			any_bleeding = true
			break
	var tactical_ctx: Dictionary = {
		"is_bleeding_or_agonizing": any_bleeding,
		"is_trapped_or_prone": is_enemy_prone(),
		"is_stasis_or_exhausted": false,
	}

	var outcome: Dictionary = ExtractionSystem.resolve_extraction_outcome(
		mode,
		enemy_data.exo_memory_yield,
		enemy_data.exo_memory_tag,
		school_tag,
		base_cor_gain,
		tactical_ctx,
		yield_bonus
	)

	var granted_tag: GameEnums.ResonanceTag = int(outcome["granted_tag"]) as GameEnums.ResonanceTag
	var granted_yield: int = int(outcome["yield_amount"])
	var total_cor: float = float(outcome["corruption_gain"])
	var total_stress: float = float(outcome["stress_gain"])

	GameState.add_exo_memory(granted_tag, granted_yield)
	MindViceManager.add_corruption(total_cor)
	if total_stress > 0.0:
		MindViceManager.add_synaptic_stress(total_stress)

	if bool(outcome["destroys_victim_brain"]):
		enemy_brain_shredded = true
		var fragments: Array[String] = []
		for f_var: Variant in (outcome.get("shredded_fragments", []) as Array):
			fragments.append(String(f_var))
		forced_tuning_executed.emit(granted_tag, fragments)
		combat_log_message.emit(
			"FORCED TUNING: Shredded victim cortex for +%d [%s] (+%d Cor, +%d Stress) — brain irreversibly ruined." % [
				granted_yield,
				GameEnums.ResonanceTag.keys()[granted_tag],
				int(total_cor),
				int(total_stress),
			]
		)
	else:
		combat_log_message.emit(
			"Extracted +%d [%s] Exo-Memory (+%d Corruption)." % [
				granted_yield,
				GameEnums.ResonanceTag.keys()[granted_tag],
				int(total_cor),
			]
		)

	last_action_hit = true
	last_extraction_succeeded = true
	action_performed.emit(&"extract", GameEnums.AnatomicalSlot.HEAD, true, { "band": GameState.extraction_band, "mode": mode })
	intents_updated.emit(get_displayed_intents())
	return true


## W08-D Fix 2: 0 AP clean coup-de-grâce from ENEMY_INCAPACITATED or MORTALLY_WOUNDED.
## Preserves intact brain & marks FRESH_CORPSE (keeping window open for POST_MORTEM Necromancer extraction!).
func perform_finish_off() -> bool:
	if state != CombatState.ENEMY_INCAPACITATED and state != CombatState.MORTALLY_WOUNDED:
		return false
	var torso: AnatomicalPartData = get_part(GameEnums.AnatomicalSlot.TORSO)
	if torso != null and not torso.is_destroyed:
		part_hp[GameEnums.AnatomicalSlot.TORSO] = 0
		torso.is_destroyed = true
		part_destroyed.emit(GameEnums.AnatomicalSlot.TORSO)
	if enemy_data != null:
		enemy_data.biology_state = GameEnums.TargetBiologyState.FRESH_CORPSE
	enemy_is_fresh_corpse = true
	last_action_hit = true
	action_performed.emit(&"finish_off", GameEnums.AnatomicalSlot.TORSO, true, {})

	# Necromancer POST_MORTEM opportunity: keep window open on FRESH_CORPSE if not yet extracted!
	if (
		GameState.extraction_band == GameEnums.ExtractionBand.POST_MORTEM
		and is_enemy_brain_intact()
		and not extracted_while_incapacitated
	):
		state = CombatState.MORTALLY_WOUNDED
		combat_log_message.emit("Coup-de-grace delivered — Fresh Corpse ready for Post-Mortem Extraction.")
		enemy_mortally_wounded.emit()
		return true

	_complete_victory("CLEAN COUP DE GRACE (Brain Preserved)")
	return true


## W08-D Fix 2: 0 AP close-out from MORTALLY_WOUNDED -> VICTORY with Obols & permanent map neutralization.
func perform_end_mortally_wounded_encounter() -> bool:
	if state != CombatState.MORTALLY_WOUNDED:
		return false
	_complete_victory("TARGET NEUTRALIZED")
	return true


## W08-D Fix 1: 0 AP spare/leave from ENEMY_INCAPACITATED (or MORTALLY_WOUNDED) -> SPARED_INCAPACITATED!
## Permanently neutralizes enemy in world map so it NEVER re-triggers combat or regrows limbs.
func perform_leave_it() -> bool:
	if state != CombatState.ENEMY_INCAPACITATED and state != CombatState.MORTALLY_WOUNDED:
		return false
	state = CombatState.SPARED_INCAPACITATED
	action_performed.emit(&"leave_it", GameEnums.AnatomicalSlot.TORSO, true, {})
	combat_log_message.emit("Left the maimed creature agonizing in the dark.")
	combat_ended.emit(state)
	return true


func perform_guard() -> bool:
	if not _can_spend_ap(1):
		return false
	_spend_ap(1)
	is_guarding = true
	action_performed.emit(&"guard", GameEnums.AnatomicalSlot.TORSO, true, {})
	combat_log_message.emit("Defensive stance assumed (50% physical mitigation, -25% enemy accuracy).")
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
	# Data-driven ConsumableData path via InventorySystem when registered (CATALOG_ITEMS_WEAPONS.md)
	if GameState.inventory_system != null and GameState.inventory_system.get_item_definition(item_id) is ConsumableData:
		var use_res: Dictionary = GameState.inventory_system.consume_registered_item(item_id)
		if not bool(use_res.get("ok", false)):
			combat_log_message.emit("Supply exhausted.")
			return false
		if GameState.get_consumable_count(item_id) > 0:
			GameState.consumables[item_id] = maxi(0, GameState.get_consumable_count(item_id) - 1)
		_spend_ap(1)
		player_hp = GameState.player_hp
		player_hp_changed.emit(player_hp, player_max_hp)
		var item_def: ItemData = GameState.inventory_system.get_item_definition(item_id)
		var display_name: String = GameState.inventory_system.get_display_name(item_def)
		combat_log_message.emit("Used %s (Hepatic Toxicity: %d%%)." % [display_name, int(round(GameState.inventory_system.hepatic_toxicity))])
		action_performed.emit(&"item", GameEnums.AnatomicalSlot.TORSO, true, { "item_id": item_id })
		intents_updated.emit(get_displayed_intents())
		return true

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
	action_performed.emit(&"item", GameEnums.AnatomicalSlot.TORSO, true, { "item_id": item_id })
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
	action_performed.emit(&"item", GameEnums.AnatomicalSlot.TORSO, true, { "item_id": &"sedative" })
	combat_log_message.emit("Applied clinical sedative (+%d vitality)." % ITEM_HEAL_AMOUNT)
	intents_updated.emit(get_displayed_intents())
	return true


func perform_change_distance(target_distance: GameEnums.CombatDistance) -> bool:
	if not _can_spend_ap(1) or target_distance == current_distance:
		return false
	_spend_ap(1)
	current_distance = target_distance
	distance_changed.emit(current_distance)
	action_performed.emit(&"distance", GameEnums.AnatomicalSlot.TORSO, true, { "distance": current_distance })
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
		if intent == EnemyAIController.PartIntent.NONE:
			continue

		if intent == EnemyAIController.PartIntent.DEFEND:
			enemy_bonus_armor += 3
			combat_log_message.emit("%s braces its hide." % part.name_key)
			enemy_action_performed.emit(part.slot, intent, true, 0)
			continue

		# W08-C: Enemy offensive actions roll accuracy and CAN MISS!
		var enemy_chance: float = calculate_enemy_hit_chance(part, intent)
		if not _roll_hit(enemy_chance):
			combat_log_message.emit("%s lunges — MISS!" % part.name_key)
			attack_missed.emit(false, part.slot, &"enemy_attack")
			enemy_action_performed.emit(part.slot, intent, false, 0)
			continue

		match intent:
			EnemyAIController.PartIntent.SLASH:
				var dmg: int = maxi(1, 12 - def_bonus)
				if is_guarding:
					dmg = maxi(1, int(floor(float(dmg) * 0.5)))
				enemy_action_performed.emit(part.slot, intent, true, dmg)
				_damage_player(dmg, "%s tears across you (-%d vitality)." % [part.name_key, dmg])
			EnemyAIController.PartIntent.PSYCHIC_CHARGE:
				var dmg: int = maxi(1, 6 - def_bonus)
				if is_guarding:
					dmg = maxi(1, int(floor(float(dmg) * 0.5)))
				MindViceManager.add_synaptic_stress(12.0)
				enemy_action_performed.emit(part.slot, intent, true, dmg)
				_damage_player(dmg, "%s unleashes synaptic pressure (-%d vitality)." % [part.name_key, dmg])
			EnemyAIController.PartIntent.GRAB:
				var dmg: int = maxi(1, 5 - def_bonus)
				if is_guarding:
					dmg = maxi(1, int(floor(float(dmg) * 0.5)))
				if current_distance != GameEnums.CombatDistance.MELEE:
					current_distance = GameEnums.CombatDistance.MELEE
					distance_changed.emit(current_distance)
				enemy_action_performed.emit(part.slot, intent, true, dmg)
				_damage_player(dmg, "%s drags you to MELEE (-%d vitality)." % [part.name_key, dmg])
			EnemyAIController.PartIntent.CORRUPT_GAZE:
				MindViceManager.add_corruption(10.0)
				MindViceManager.add_synaptic_stress(6.0)
				enemy_action_performed.emit(part.slot, intent, true, 0)
				combat_log_message.emit("%s fixes a festering gaze on your mind." % part.name_key)
			EnemyAIController.PartIntent.ETHER_SYRINGE:
				var dmg_e: int = maxi(1, 7 - def_bonus)
				if is_guarding:
					dmg_e = maxi(1, int(floor(float(dmg_e) * 0.5)))
				MindViceManager.add_synaptic_stress(14.0)
				enemy_action_performed.emit(part.slot, intent, true, dmg_e)
				_damage_player(dmg_e, "%s drives an ether syringe into your neck (-%d vitality, sedation)." % [part.name_key, dmg_e])
			EnemyAIController.PartIntent.STUN_BATON:
				var dmg_s: int = maxi(1, 9 - def_bonus)
				if is_guarding:
					dmg_s = maxi(1, int(floor(float(dmg_s) * 0.5)))
				MindViceManager.add_synaptic_stress(8.0)
				enemy_action_performed.emit(part.slot, intent, true, dmg_s)
				_damage_player(dmg_s, "%s jolts you with a shock baton (-%d vitality)." % [part.name_key, dmg_s])
			EnemyAIController.PartIntent.PREDATOR_EXTRACT:
				var dmg_p: int = maxi(1, 4 - def_bonus)
				MindViceManager.add_synaptic_stress(12.0)
				MindViceManager.add_corruption(4.0)
				predator_extraction_attempted.emit(enemy_data.enemy_id if enemy_data != null else &"")
				enemy_action_performed.emit(part.slot, intent, true, dmg_p)
				_damage_player(dmg_p, "%s forces an illicit EXTRACT probe into your temples (-%d vitality, +4%% Cor)!" % [part.name_key, dmg_p])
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
				ai_controller.clear_slot_intent(part.slot)
				part_destroyed.emit(part.slot)
				combat_log_message.emit("%s collapses from blood loss!" % part.name_key)
				if part.is_brain_housing:
					enemy_decapitated.emit()
					_complete_victory("BLEEDING DECAPITATION")
					return
			_check_victory_or_incapacitated()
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
		if enemy_data != null and enemy_data.archetype_role == &"non_lethal_captor":
			# Non-lethal Aristocratic Captor defeat -> NO Game Over! Sedation & Capture to Abattoir Detention.
			player_hp = 15
			GameState.player_hp = player_hp
			state = CombatState.CAPTURED
			combat_log_message.emit("SEDATED & CAPTURED: Leather straps close around your wrists.")
			player_captured_non_lethally.emit(enemy_data.enemy_id)
			combat_ended.emit(state)
			return
		state = CombatState.DEFEAT
		combat_log_message.emit("DEFEAT: Consciousness severed.")
		combat_ended.emit(state)


func _check_victory_or_incapacitated() -> void:
	if (
		state == CombatState.VICTORY
		or state == CombatState.DEFEAT
		or state == CombatState.FLED
		or state == CombatState.SPARED_INCAPACITATED
	):
		return

	var torso: AnatomicalPartData = get_part(GameEnums.AnatomicalSlot.TORSO)
	var torso_dead: bool = (torso != null and torso.is_destroyed)
	var all_dead: bool = true
	for part: AnatomicalPartData in runtime_parts:
		if part != null and not part.is_destroyed:
			all_dead = false
			break

	if torso_dead or all_dead:
		# W08-D Fix 2: If HEAD/brain is still intact, enter MORTALLY_WOUNDED extraction window instead of abrupt Victory!
		if is_enemy_brain_intact():
			state = CombatState.MORTALLY_WOUNDED
			combat_log_message.emit("MORTALLY WOUNDED: Target collapses — brain intact for guaranteed Extraction or coup-de-grace.")
			enemy_mortally_wounded.emit()
			return
		_complete_victory("TARGET NEUTRALIZED")
		return

	# W08-C: Check ENEMY_INCAPACITATED — Head & Torso alive, yet ALL offensive anatomical parts destroyed!
	var head_alive: bool = is_part_alive(GameEnums.AnatomicalSlot.HEAD)
	var torso_alive: bool = is_part_alive(GameEnums.AnatomicalSlot.TORSO)
	if head_alive and torso_alive and _had_any_offensive_part():
		if not ai_controller.has_any_living_offensive_part(runtime_parts, part_hp):
			state = CombatState.ENEMY_INCAPACITATED
			combat_log_message.emit("ENEMY INCAPACITATED: All offensive limbs severed — choose its fate.")
			enemy_incapacitated.emit()


func _had_any_offensive_part() -> bool:
	for part: AnatomicalPartData in runtime_parts:
		if part == null:
			continue
		for intent_name: StringName in part.available_intents:
			if EnemyAIController.intent_from_name(intent_name) in EnemyAIController.OFFENSIVE_INTENTS:
				return true
	return false


func _complete_victory(reason: String) -> void:
	state = CombatState.VICTORY
	# Evaluate Surgical Excision Loot on the 6 enemy parts (CATALOG_BESTIARY_INTERACTABLES.md)
	if enemy_data != null:
		var clean_thresh: float = GameState.inventory_system.get_excision_clean_threshold() if GameState.inventory_system != null else SurgicalLootSystem.DEFAULT_CLEAN_THRESHOLD
		last_excision_loot = SurgicalLootSystem.evaluate_enemy_excision(
			enemy_data,
			part_hp,
			enemy_incinerated,
			clean_thresh
		)
		if GameState.inventory_system != null:
			SurgicalLootSystem.grant_excision_loot_to_inventory(last_excision_loot, GameState.inventory_system)
		surgical_loot_harvested.emit(last_excision_loot)

	if enemy_data != null and enemy_data.obol_reward > 0:
		GameState.add_obols(enemy_data.obol_reward)
		combat_log_message.emit(
			"VICTORY (%s): %s felled (+%d Obols)." % [reason, get_observed_enemy_name(), enemy_data.obol_reward]
		)
	else:
		combat_log_message.emit("VICTORY: %s." % reason)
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
