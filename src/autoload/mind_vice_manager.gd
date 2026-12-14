extends Node

## The Mind Vice singleton — single 3-force bar (ADR-001, ADR-013).
## [ CORRUPTION / DISSOCIATION | CURRENT LUCIDITY | VOID (OBLIVION) ]

const MIN_VALUE: float = 0.0
const MAX_VALUE: float = 100.0
const THRESHOLD_LUCID_MIN: float = 60.0
const THRESHOLD_CRACKED_MIN: float = 30.0

enum ThresholdState {
	LUCID,
	CRACKED,
	FRACTURED,
	COLLAPSE,
}

signal mind_vice_updated(left_pressure: float, lucidity: float, forgetfulness: float, threshold: ThresholdState)
signal threshold_changed(old_state: ThresholdState, new_state: ThresholdState)
signal collapse_triggered()
signal empty_shell_reached()

var _allow_internal_reset: bool = false
var _last_threshold: ThresholdState = ThresholdState.LUCID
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

var livello_corruzione: float = 0.0:
	set(value):
		livello_corruzione = clampf(value, MIN_VALUE, MAX_VALUE)

var dissociazione_somatica: float = 0.0:
	set(value):
		dissociazione_somatica = clampf(value, MIN_VALUE, MAX_VALUE)

var stress_sinaptico: float = 0.0:
	set(value):
		stress_sinaptico = clampf(value, MIN_VALUE, MAX_VALUE)


func reset_for_new_run() -> void:
	_allow_internal_reset = true
	cap_dimenticanza = 0.0
	_allow_internal_reset = false
	livello_corruzione = 0.0
	dissociazione_somatica = 0.0
	stress_sinaptico = 0.0
	_last_threshold = ThresholdState.LUCID
	_empty_shell_emitted = false
	_emit_state_update(false)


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
	livello_corruzione = clampf(livello_corruzione + delta, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)


func purge_corruption(amount: float) -> void:
	if amount <= 0.0:
		return
	# Purging corruption NEVER alters irreversible cap_dimenticanza (ADR-001).
	livello_corruzione = clampf(livello_corruzione - amount, MIN_VALUE, MAX_VALUE)
	_emit_state_update(true)


func add_somatic_dissociation(delta: float) -> void:
	if delta <= 0.0:
		return
	dissociazione_somatica = clampf(dissociazione_somatica + delta, MIN_VALUE, MAX_VALUE)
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


func _emit_state_update(check_transitions: bool) -> void:
	var new_threshold: ThresholdState = get_threshold()
	var old_threshold: ThresholdState = _last_threshold
	_last_threshold = new_threshold

	mind_vice_updated.emit(
		get_left_pressure(),
		get_current_lucidity(),
		cap_dimenticanza,
		new_threshold
	)

	if check_transitions and new_threshold != old_threshold:
		threshold_changed.emit(old_threshold, new_threshold)
		if new_threshold == ThresholdState.COLLAPSE:
			collapse_triggered.emit()
