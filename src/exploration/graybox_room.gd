class_name GrayboxRoom
extends Node2D

## Graybox 640x360 Top-Down exploration test room with leak-free map <-> combat transitions (ADR-015, ADR-028).

const COMBAT_SCENE: PackedScene = preload("res://scenes/combat/combat_scene.tscn")

signal combat_started(enemy_id: StringName)
signal combat_finished(enemy_id: StringName, final_state: CombatManager.CombatState)

@onready var player: PlayerController = $Player
@onready var etcher: MnemonicEtcher = $MnemonicEtcher
@onready var map_enemy: MapEnemy = $MapEnemy
@onready var combat_layer: CanvasLayer = $CombatOverlayLayer
@onready var status_label: Label = $HudLayer/StatusLabel

var _active_combat_scene: CombatScene = null
var _active_enemy_ref: MapEnemy = null


func _ready() -> void:
	player.add_to_group("player")
	player.interacted_with.connect(_on_player_interacted)
	map_enemy.encounter_triggered.connect(_on_enemy_encounter_triggered)
	etcher.etcher_used.connect(_on_etcher_used)
	if status_label != null:
		status_label.text = "SECTOR 1 GRAYBOX  |  [WASD/D-Pad] Move  [E/A] Interact"


func _on_player_interacted(target: Node) -> void:
	if target is MnemonicEtcher:
		var chair: MnemonicEtcher = target as MnemonicEtcher
		chair.interact(player.global_position, scene_file_path)


func _on_etcher_used(etcher_id: StringName, slot_id: int) -> void:
	if status_label != null:
		status_label.text = "ETCHED [%s -> Slot %d] | Stress relieved, Oblivion remains." % [String(etcher_id), slot_id]


func _on_enemy_encounter_triggered(enemy_id: StringName, enemy_data: EnemyData) -> void:
	start_combat_overlay(map_enemy, enemy_id, enemy_data)


func start_combat_overlay(enemy_node: MapEnemy, enemy_id: StringName, enemy_data: EnemyData) -> CombatScene:
	if _active_combat_scene != null:
		return _active_combat_scene

	_active_enemy_ref = enemy_node
	player.set_movement_enabled(false)
	if enemy_node != null:
		enemy_node.set_active(false)

	var instance: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	instance.auto_start_demo = false
	instance.default_enemy = enemy_data
	combat_layer.add_child(instance)
	instance.start_encounter(enemy_data)

	_active_combat_scene = instance
	instance.get_combat_manager().combat_ended.connect(_on_combat_ended.bind(enemy_id))
	combat_started.emit(enemy_id)
	return instance


func _on_combat_ended(final_state: CombatManager.CombatState, enemy_id: StringName) -> void:
	if final_state == CombatManager.CombatState.VICTORY:
		MetaSaveManager.mark_enemy_defeated(enemy_id)
		if _active_enemy_ref != null and is_instance_valid(_active_enemy_ref):
			_active_enemy_ref.mark_defeated()
	elif final_state == CombatManager.CombatState.DEFEAT:
		MetaSaveManager.record_death()
		if _active_enemy_ref != null and is_instance_valid(_active_enemy_ref):
			_active_enemy_ref.reset_encounter_lock()
	else:
		if _active_enemy_ref != null and is_instance_valid(_active_enemy_ref):
			_active_enemy_ref.reset_encounter_lock()

	close_combat_overlay()
	combat_finished.emit(enemy_id, final_state)


func close_combat_overlay() -> void:
	if _active_combat_scene != null and is_instance_valid(_active_combat_scene):
		combat_layer.remove_child(_active_combat_scene)
		_active_combat_scene.queue_free()
	_active_combat_scene = null
	_active_enemy_ref = null
	player.set_movement_enabled(true)


func is_in_combat() -> bool:
	return _active_combat_scene != null and is_instance_valid(_active_combat_scene)
