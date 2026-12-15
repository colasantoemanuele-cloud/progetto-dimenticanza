class_name MnemonicEtcher
extends Area2D

## Unlockable diegetic clinical save chair (ADR-001, ADR-013, ADR-028).
## Saves state via MetaSaveManager and recovers ONLY synaptic stress (NEVER Oblivion or Corruption).

signal etcher_used(etcher_id: StringName, slot_id: int)

@export var etcher_id: StringName = &"etcher_sector1_01"
@export var slot_id: int = 1
@export_range(0.0, 100.0, 1.0) var stress_recovery_amount: float = 45.0
@export var is_unlocked: bool = false


func _ready() -> void:
	add_to_group("interactable")
	if MetaSaveManager.is_etcher_unlocked(etcher_id):
		is_unlocked = true


func interact(player_pos: Vector2, scene_path: String) -> bool:
	is_unlocked = true
	MetaSaveManager.mark_etcher_unlocked(etcher_id)

	# ADR-001 & ADR-013: Mnemonic Etcher relieves synaptic stress ONLY; Oblivion & Corruption remain untouched.
	MindViceManager.recover_synaptic_stress(stress_recovery_amount)

	var saved: bool = MetaSaveManager.save_game(slot_id, player_pos, scene_path)
	if saved:
		etcher_used.emit(etcher_id, slot_id)
	return saved
