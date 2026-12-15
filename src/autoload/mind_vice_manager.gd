extends Node

## The Mind Vice singleton — single 3-force bar (ADR-001, ADR-013, CATALOG_CORRUPTION_LOBES.md).
## [ CORRUPTION / DISSOCIATION | CURRENT LUCIDITY | VOID (OBLIVION) ]
## Includes Permanent Threshold Scars (25%, 50%, 75%), 4 Clinical Corruption Stages, and Somatic Rejection.

const MIN_VALUE: float = 0.0
const MAX_VALUE: float = 100.0
const THRESHOLD_LUCID_MIN: float = 60.0
const THRESHOLD_CRACKED_MIN: float = 30.0

const CORRUPTION_SCAR_TIER_1: float = 25.0
const CORRUPTION_SCAR_TIER_2: float = 50.0
const CORRUPTION_SCAR_TIER_3: float = 75.0
const BASE_SOMATIC_REJECTION_THRESHOLD: float = 70.0
const PROPRIOCEPTIVE_ANCHOR_THRESHOLD: float = 95.0

enum ThresholdState {
	LUCID,
	CRACKED,
	FRACTURED,
	COLLAPSE,
}

signal mind_vice_updated(left_pressure: float, lucidity: float, forgetfulness: float, threshold: ThresholdState)
signal threshold_changed(old_state: ThresholdState, new_state: ThresholdState)
signal corruption_scar_locked(new_floor: float)
signal corruption_stage_changed(old_stage: GameEnums.CorruptionStage, new_stage: GameEnums.CorruptionStage)
signal collapse_triggered()
signal empty_shell_reached()

var _allow_internal_reset: bool = false
var _last_threshold: ThresholdState = ThresholdState.LUCID
var _last_corruption_stage: GameEnums.CorruptionStage = GameEnums.CorruptionStage.STABLE
var _empty_shell_emitted: bool = false

## Permanent Oblivion advancing from the right (strictly monotonic increasing, ADR-001).
var cap_dimenticanza: float = 0.0:
	set(value):
		if _allow_internal_reset:
			cap_dimenticanza = clampf(value, MIN_VALUE, MAX_VALUE)
			return
		var clamped: float = clampf(value, MIN_VALUE, MAX_VALUE)
		if clamped > cap_dimenticanza:
			cap_dimenticanza = clamped

## Permanent Threshold Scar floor (25%, 50%, 75% — CATALOG_CORRUPTION_LOBES.md Section 5).
## Standard corruption purges cannot lower livello_corruzione below corruption_floor.
var corruption_floor: float = 0.0:
	set(value):
		if _allow_internal_reset:
			corruption_floor = clampf(value, MIN_VALUE, CORRUPTION_SCAR_TIER_3)
			return
		corruption_floor = clampf(value, MIN_VALUE, CORRUPTION_SCAR_TIER_3)

var livello_corruzione: float = 0.0:
	set(value):
		if _allow_internal_reset:
			livello_corruzione = clampf(value, MIN_VALUE, MAX_VALUE)
			return
		var clamped: float = clampf(value, corruption_floor, MAX_VALUE)
		livello_corruzione = clamped
		_update_corruption_scar_floor(clamped)

var dissociazione_somatica: float = 0.0:
	set(value):
		dissociazione_somatica = clampf(value, MIN_VALUE, MAX_VALUE)

var stress_sinaptico: float = 0.0:
	set(value):
		stress_sinaptico = clampf(value, MIN_VALUE, MAX_VALUE)


func reset_for_new_run() -> void:
	_allow_internal_reset = true
	cap_dimenticanza = 0.0
	corruption_floor = 0.0
	livello_corruzione = 0.0
	_allow_internal_reset = false
	dissociazione_somatica = 0.0
	stress_sinaptico = 0.0
	_last_threshold = ThresholdState.LUCID
	_last_corruption_stage = GameEnums.CorruptionStage.STABLE
	_empty_shell_emitted = false
	_emit_state_update(false)


func _update_corruption_scar_floor(current_corruption: float) -> void:
	var target_floor: float = corruption_floor
	if current_corruption >= CORRUPTION_SCAR_TIER_3:
		target_floor = maxf(target_floor, CORRUPTION_SCAR_TIER_3)
	elif current_corruption >= CORRUPTION_SCAR_TIER_2:
		target_floor = maxf(target_floor, CORRUPTION_SCAR_TIER_2)
	elif current_corruption >= CORRUPTION_SCAR_TIER_1:
		target_floor = maxf(target_floor, CORRUPTION_SCAR_TIER_1)
	if target_floor > corruption_floor:
		corruption_floor = target_floor
		corruption_scar_locked.emit(corruption_floor)


func get_corruption_stage() -> GameEnums.CorruptionStage:
	if livello_corruzione >= CORRUPTION_SCAR_TIER_3:
		return GameEnums.CorruptionStage.OVERWRITTEN
	if livello_corruzione >= CORRUPTION_SCAR_TIER_2:
		return GameEnums.CorruptionStage.MUTATED
	if livello_corruzione >= CORRUPTION_SCAR_TIER_1:
		return GameEnums.CorruptionStage.INFILTRATED
	return GameEnums.CorruptionStage.STABLE


func get_somatic_rejection_threshold() -> float:
	if GameState != null and GameState.anatomy_system != null:
		if GameState.anatomy_system.has_passive_tag(&"proprioceptive_anchor"):
			return PROPRIOCEPTIVE_ANCHOR_THRESHOLD
	return BASE_SOMATIC_REJECTION_THRESHOLD


func is_somatic_rejection_active() -> bool:
	return dissociazione_somatica >= get_somatic_rejection_threshold()


func get_left_pressure() -> float:
	var max_left: float = maxf(MIN_VALUE, MAX_VALUE - cap_dimenticanza)
	return clampf(livello_corruzione + dissociazione_somatica, MIN_VALUE, max_left)


func get_current_lucidity() -> float:
	return clampf(MAX_VALUE - cap_dimenticanza - get_left_pressure() - stress_sinaptico, MIN_VALUE, MAX_VALUE)


func get_threshold() -> ThresholdState:
	var lucidity: float = get_current_lucidity()
	if lucidity <= 0.0:
		return ThresholdState.COLLAPSE
	if lucidity <= THRESHOLD_CRACKED_MIN:
		return ThresholdState.FRACTURED
	if lucidity <= THRESHOLD_LUCID_MIN:
		return ThresholdState.CRACKED
	return ThresholdState.LUCID


func is_ui_lying() -> bool:
	var state: ThresholdState = get_threshold()
	return state == ThresholdState.FRACTURED or state == ThresholdState.COLLAPSE


func get_threshold_label(state: ThresholdState = ThresholdState.LUCID) -> String:
	match state:
		ThresholdState.LUCID:
			return "LUCID"
		ThresholdState.CRACKED:
			return "CRACKED"
		ThresholdState.FRACTURED:
			return "FRACTURED"
		ThresholdState.COLLAPSE:
			return "COLLAPSE"
	return "LUCID"


func add_forgetfulness(delta: float) -> void:
	if delta <= 0.0:
		return
	cap_dimenticanza = clampf(cap_dimenticanza + delta, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)
	if cap_dimenticanza >= MAX_VALUE and not _empty_shell_emitted:
		_empty_shell_emitted = true
		empty_shell_reached.emit()


func add_corruption(delta: float) -> void:
	if delta <= 0.0:
		return
	livello_corruzione = clampf(livello_corruzione + delta, corruption_floor, MAX_VALUE)
	_emit_state_update(true)


func purge_corruption(amount: float) -> void:
	if amount <= 0.0:
		return
	# Purging corruption NEVER alters irreversible cap_dimenticanza (ADR-001)
	# AND respects permanent Threshold Scars (corruption_floor: 25%, 50%, 75%).
	livello_corruzione = clampf(livello_corruzione - amount, corruption_floor, MAX_VALUE)
	_emit_state_update(true)


## Removes 1 tier of permanent Threshold Scar (75 -> 50 -> 25 -> 0) via radical surgery (+Dissociation)
## or Core Memory cauterization (CATALOG_CORRUPTION_LOBES.md Section 5).
func remove_corruption_scar_tier(via_radical_surgery: bool = true, dissociation_cost: float = 15.0) -> bool:
	if corruption_floor <= 0.0:
		return false
	if corruption_floor >= CORRUPTION_SCAR_TIER_3:
		corruption_floor = CORRUPTION_SCAR_TIER_2
	elif corruption_floor >= CORRUPTION_SCAR_TIER_2:
		corruption_floor = CORRUPTION_SCAR_TIER_1
	else:
		corruption_floor = 0.0

	if via_radical_surgery and dissociation_cost > 0.0:
		dissociazione_somatica = clampf(dissociazione_somatica + dissociation_cost, MIN_VALUE, MAX_VALUE)

	_emit_state_update(true)
	return true


func add_somatic_dissociation(delta: float) -> void:
	if delta <= 0.0:
		return
	dissociazione_somatica = clampf(dissociazione_somatica + delta, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)


func purge_somatic_dissociation(amount: float) -> void:
	if amount <= 0.0:
		return
	dissociazione_somatica = clampf(dissociazione_somatica - amount, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)


func add_synaptic_stress(delta: float) -> void:
	if delta <= 0.0:
		return
	stress_sinaptico = clampf(stress_sinaptico + delta, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)


func recover_synaptic_stress(amount: float) -> void:
	if amount <= 0.0:
		return
	stress_sinaptico = clampf(stress_sinaptico - amount, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)


## Alias used by GameState out-of-combat consumable recovery.
func recover_stress(amount: float) -> void:
	recover_synaptic_stress(amount)


func _emit_state_update(check_transitions: bool) -> void:
	var new_threshold: ThresholdState = get_threshold()
	var old_threshold: ThresholdState = _last_threshold
	_last_threshold = new_threshold

	var new_stage: GameEnums.CorruptionStage = get_corruption_stage()
	var old_stage: GameEnums.CorruptionStage = _last_corruption_stage
	_last_corruption_stage = new_stage

	mind_vice_updated.emit(
		get_left_pressure(),
		get_current_lucidity(),
		cap_dimenticanza,
		new_threshold
	)

	if check_transitions and new_stage != old_stage:
		corruption_stage_changed.emit(old_stage, new_stage)

	if check_transitions and new_threshold != old_threshold:
		threshold_changed.emit(old_threshold, new_threshold)
		if new_threshold == ThresholdState.COLLAPSE:
			collapse_triggered.emit()
