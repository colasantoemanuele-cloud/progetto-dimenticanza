class_name PlayerController
extends CharacterBody2D

## Crisp 640x360 Top-Down 8-direction exploration controller (ADR-015, ADR-029).

signal interacted_with(target: Node)
signal step_taken()

@export var move_speed: float = 95.0
@export var step_interval: float = 0.32
@export var footsteps_enabled: bool = false

var movement_enabled: bool = true
var facing_direction: Vector2 = Vector2.DOWN
var _step_timer: float = 0.0
var _nearby_interactables: Array[Node] = []

@onready var _interaction_area: Area2D = get_node_or_null("InteractionArea") as Area2D
@onready var _visual_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var _lantern_light: PointLight2D = get_node_or_null("LanternLight") as PointLight2D

var _lantern_phase: float = 0.0


func _ready() -> void:
	if _interaction_area != null:
		if not _interaction_area.area_entered.is_connected(_on_interaction_area_entered):
			_interaction_area.area_entered.connect(_on_interaction_area_entered)
		if not _interaction_area.area_exited.is_connected(_on_interaction_area_exited):
			_interaction_area.area_exited.connect(_on_interaction_area_exited)


func _process(delta: float) -> void:
	if _lantern_light != null:
		_lantern_phase += delta
		_lantern_light.energy = 1.25 + sin(_lantern_phase * 4.3) * 0.04 + cos(_lantern_phase * 9.1) * 0.02


func get_lantern_light() -> PointLight2D:
	return _lantern_light


func set_movement_enabled(enabled: bool) -> void:
	movement_enabled = enabled
	if not movement_enabled:
		velocity = Vector2.ZERO


func is_movement_enabled() -> bool:
	return movement_enabled


func _physics_process(delta: float) -> void:
	if not movement_enabled:
		velocity = Vector2.ZERO
		return

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vec.length() > 0.01:
		facing_direction = input_vec.normalized()
		velocity = facing_direction * move_speed
		if footsteps_enabled:
			_step_timer += delta
			if _step_timer >= step_interval:
				_step_timer = 0.0
				step_taken.emit()
		_update_sprite_animation(true)
	else:
		velocity = Vector2.ZERO
		_step_timer = 0.0
		_update_sprite_animation(false)

	move_and_slide()
	global_position = global_position.round()


func _unhandled_input(event: InputEvent) -> void:
	if not movement_enabled:
		return
	if event.is_action_pressed("interact"):
		if trigger_interact():
			get_viewport().set_input_as_handled()


func trigger_interact() -> bool:
	var target: Node = get_nearest_interactable()
	if target == null:
		return false
	interacted_with.emit(target)
	return true


func get_nearest_interactable() -> Node:
	var best: Node = null
	var best_dist_sq: float = INF
	for candidate: Node in _nearby_interactables:
		if not is_instance_valid(candidate):
			continue
		if candidate is Node2D:
			var dist_sq: float = global_position.distance_squared_to((candidate as Node2D).global_position)
			if dist_sq < best_dist_sq:
				best_dist_sq = dist_sq
				best = candidate
	return best


func has_nearby_interactable() -> bool:
	return get_nearest_interactable() != null


func _on_interaction_area_entered(area: Area2D) -> void:
	if area != null and area.is_in_group("interactable"):
		if not (area in _nearby_interactables):
			_nearby_interactables.append(area)


func _on_interaction_area_exited(area: Area2D) -> void:
	_nearby_interactables.erase(area)


func _update_sprite_animation(is_moving: bool) -> void:
	if _visual_sprite == null or _visual_sprite.hframes <= 1 or _visual_sprite.vframes <= 1:
		return
	var row: int = 0
	if absf(facing_direction.y) >= absf(facing_direction.x):
		row = 0 if facing_direction.y >= 0.0 else 3
	else:
		row = 1 if facing_direction.x < 0.0 else 2
	var col: int = 0
	if is_moving:
		var cycle: int = int(Time.get_ticks_msec() / 160) % _visual_sprite.hframes
		col = cycle
	_visual_sprite.frame_coords = Vector2i(col, mini(row, _visual_sprite.vframes - 1))
