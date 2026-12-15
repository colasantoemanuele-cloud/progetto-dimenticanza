class_name MapEnemy
extends CharacterBody2D

## Visible patrolling enemy in Top-Down 2D maps (ADR-015, ADR-029 — zero random invisible encounters).

signal encounter_triggered(enemy_id: StringName, enemy_data: EnemyData)

@export var enemy_id: StringName = &"sector1_rat_01"
@export var enemy_data: EnemyData = null
@export var patrol_points: Array[Vector2] = []
@export var move_speed: float = 42.0
@export var vision_range: float = 72.0
@export_range(15.0, 180.0, 1.0) var vision_angle_deg: float = 75.0
@export var contact_distance: float = 18.0

var is_active: bool = true
var is_defeated: bool = false
var facing_direction: Vector2 = Vector2.LEFT
var _patrol_index: int = 0
var _encounter_fired: bool = false


func _ready() -> void:
	if MetaSaveManager.is_enemy_defeated(enemy_id):
		mark_defeated()


func set_active(active: bool) -> void:
	is_active = active
	if not is_active:
		velocity = Vector2.ZERO


func mark_defeated() -> void:
	is_defeated = true
	is_active = false
	_encounter_fired = true
	visible = false
	set_physics_process(false)
	var col: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col != null:
		col.set_deferred("disabled", true)


func _physics_process(_delta: float) -> void:
	if not is_active or is_defeated or _encounter_fired:
		return

	_step_patrol()
	_check_player_detection()


func _step_patrol() -> void:
	if patrol_points.is_empty():
		velocity = Vector2.ZERO
		return
	var target: Vector2 = patrol_points[_patrol_index]
	var to_target: Vector2 = target - global_position
	if to_target.length() <= 4.0:
		_patrol_index = (_patrol_index + 1) % patrol_points.size()
		velocity = Vector2.ZERO
		return
	facing_direction = to_target.normalized()
	velocity = facing_direction * move_speed
	move_and_slide()
	global_position = global_position.round()


func can_see_target(target_pos: Vector2) -> bool:
	var to_target: Vector2 = target_pos - global_position
	var dist: float = to_target.length()
	if dist <= contact_distance:
		return true
	if dist > vision_range:
		return false
	var dir: Vector2 = to_target / maxf(dist, 0.001)
	var half_angle_rad: float = deg_to_rad(vision_angle_deg * 0.5)
	return facing_direction.normalized().dot(dir) >= cos(half_angle_rad)


func _check_player_detection() -> void:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	for p: Node in players:
		if p is Node2D and can_see_target((p as Node2D).global_position):
			trigger_encounter()
			return


func trigger_encounter() -> bool:
	if is_defeated or _encounter_fired or enemy_data == null:
		return false
	_encounter_fired = true
	is_active = false
	velocity = Vector2.ZERO
	encounter_triggered.emit(enemy_id, enemy_data)
	return true


func reset_encounter_lock() -> void:
	if not is_defeated:
		_encounter_fired = false
		is_active = true
