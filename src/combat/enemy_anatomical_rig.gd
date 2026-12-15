class_name EnemyAnatomicalRig
extends Control

## 6-Limb modular dismemberable enemy rig for frontal anatomical combat (ADR-010, ADR-027 v2, W08-C).
## Independent layers: torso_base (with 100% protected tail), left_leg, right_leg, left_arm, right_arm, head
## + organic dark-crimson contour stumps + 6 independent hitboxes + lunge/miss/collapse/distance animations.

signal part_hovered(slot: GameEnums.AnatomicalSlot)
signal part_clicked(slot: GameEnums.AnatomicalSlot)

const DEFAULT_RIG_DIR: String = "res://assets/art/sprites/rigs/rat_mutant"

## Normalized (0..1) visual anchor rects on the 144x144 rig for reticle, VFX & blood burst placement.
const SLOT_RECTS_NORM: Dictionary = {
	GameEnums.AnatomicalSlot.HEAD: Rect2(0.32, 0.03, 0.36, 0.35),
	GameEnums.AnatomicalSlot.LEFT_ARM: Rect2(0.01, 0.18, 0.30, 0.56),
	GameEnums.AnatomicalSlot.RIGHT_ARM: Rect2(0.69, 0.18, 0.30, 0.56),
	GameEnums.AnatomicalSlot.TORSO: Rect2(0.31, 0.38, 0.38, 0.36),
	GameEnums.AnatomicalSlot.LEFT_LEG: Rect2(0.14, 0.72, 0.33, 0.26),
	GameEnums.AnatomicalSlot.RIGHT_LEG: Rect2(0.53, 0.72, 0.33, 0.26),
}

@onready var _layers_root: Control = $LayersRoot
@onready var _torso_layer: TextureRect = $LayersRoot/TorsoLayer
@onready var _left_leg_layer: TextureRect = $LayersRoot/LeftLegLayer
@onready var _right_leg_layer: TextureRect = $LayersRoot/RightLegLayer
@onready var _left_arm_layer: TextureRect = $LayersRoot/LeftArmLayer
@onready var _right_arm_layer: TextureRect = $LayersRoot/RightArmLayer
@onready var _head_layer: TextureRect = $LayersRoot/HeadLayer

@onready var _stump_torso: TextureRect = $LayersRoot/StumpTorsoOverlay
@onready var _stump_left_leg: TextureRect = $LayersRoot/StumpLeftLegOverlay
@onready var _stump_right_leg: TextureRect = $LayersRoot/StumpRightLegOverlay
@onready var _stump_left_arm: TextureRect = $LayersRoot/StumpLeftArmOverlay
@onready var _stump_right_arm: TextureRect = $LayersRoot/StumpRightArmOverlay
@onready var _stump_head: TextureRect = $LayersRoot/StumpHeadOverlay

@onready var _blood_particles: CPUParticles2D = $BloodParticles
@onready var _hitbox_head: Button = $Hitboxes/HitboxHead
@onready var _hitbox_left_arm: Button = $Hitboxes/HitboxLeftArm
@onready var _hitbox_right_arm: Button = $Hitboxes/HitboxRightArm
@onready var _hitbox_torso: Button = $Hitboxes/HitboxTorso
@onready var _hitbox_left_leg: Button = $Hitboxes/HitboxLeftLeg
@onready var _hitbox_right_leg: Button = $Hitboxes/HitboxRightLeg

var _aim_mode_active: bool = false
var _focused_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
var _severed_slots: Dictionary = {}
var _shake_time: float = 0.0
var _shake_strength: float = 0.0
var _hitstop_timer: float = 0.0
var _flash_timers: Dictionary = {}
var _base_layers_pos: Vector2 = Vector2.ZERO
var _motion_offset: Vector2 = Vector2.ZERO
var _motion_timer: float = 0.0
var _motion_duration: float = 0.0
var _motion_mode: StringName = &""
var _target_scale: float = 1.0
var _collapsed: bool = false


func _ready() -> void:
	_base_layers_pos = _layers_root.position
	_layers_root.pivot_offset = size * 0.5
	_wire_hitbox(_hitbox_head, GameEnums.AnatomicalSlot.HEAD)
	_wire_hitbox(_hitbox_left_arm, GameEnums.AnatomicalSlot.LEFT_ARM)
	_wire_hitbox(_hitbox_right_arm, GameEnums.AnatomicalSlot.RIGHT_ARM)
	_wire_hitbox(_hitbox_torso, GameEnums.AnatomicalSlot.TORSO)
	_wire_hitbox(_hitbox_left_leg, GameEnums.AnatomicalSlot.LEFT_LEG)
	_wire_hitbox(_hitbox_right_leg, GameEnums.AnatomicalSlot.RIGHT_LEG)
	load_rig(DEFAULT_RIG_DIR)
	reset_rig()


func _wire_hitbox(btn: Button, slot: GameEnums.AnatomicalSlot) -> void:
	if btn == null:
		return
	btn.mouse_entered.connect(_on_hitbox_hovered.bind(slot))
	btn.focus_entered.connect(_on_hitbox_hovered.bind(slot))
	btn.pressed.connect(_on_hitbox_clicked.bind(slot))


func _on_hitbox_hovered(slot: GameEnums.AnatomicalSlot) -> void:
	_focused_slot = slot
	part_hovered.emit(slot)
	queue_redraw()


func _on_hitbox_clicked(slot: GameEnums.AnatomicalSlot) -> void:
	_focused_slot = slot
	part_clicked.emit(slot)
	queue_redraw()


func load_rig(rig_dir: String = DEFAULT_RIG_DIR) -> void:
	_torso_layer.texture = _load_tex(rig_dir.path_join("torso_base.png"))
	_left_leg_layer.texture = _load_tex(rig_dir.path_join("left_leg.png"))
	_right_leg_layer.texture = _load_tex(rig_dir.path_join("right_leg.png"))
	_left_arm_layer.texture = _load_tex(rig_dir.path_join("left_arm.png"))
	_right_arm_layer.texture = _load_tex(rig_dir.path_join("right_arm.png"))
	_head_layer.texture = _load_tex(rig_dir.path_join("head.png"))

	_stump_torso.texture = _load_tex(rig_dir.path_join("stump_torso.png"))
	_stump_left_leg.texture = _load_tex(rig_dir.path_join("stump_left_leg.png"))
	_stump_right_leg.texture = _load_tex(rig_dir.path_join("stump_right_leg.png"))
	_stump_left_arm.texture = _load_tex(rig_dir.path_join("stump_left_arm.png"))
	_stump_right_arm.texture = _load_tex(rig_dir.path_join("stump_right_arm.png"))
	_stump_head.texture = _load_tex(rig_dir.path_join("stump_head.png"))


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return ResourceLoader.load(path) as Texture2D
	return null


func reset_rig() -> void:
	_severed_slots.clear()
	_flash_timers.clear()
	_shake_time = 0.0
	_hitstop_timer = 0.0
	_motion_timer = 0.0
	_motion_mode = &""
	_motion_offset = Vector2.ZERO
	_target_scale = 1.0
	_collapsed = false
	_layers_root.position = _base_layers_pos
	_layers_root.scale = Vector2.ONE
	_layers_root.rotation = 0.0
	_layers_root.modulate = Color.WHITE

	for slot_val: int in GameEnums.AnatomicalSlot.values():
		var slot: GameEnums.AnatomicalSlot = slot_val as GameEnums.AnatomicalSlot
		var layer: TextureRect = get_part_layer(slot)
		if layer != null:
			layer.visible = true
			layer.modulate = Color.WHITE
		var stump: TextureRect = get_stump_overlay(slot)
		if stump != null:
			stump.visible = false
	queue_redraw()


func get_part_layer(slot: GameEnums.AnatomicalSlot) -> TextureRect:
	match slot:
		GameEnums.AnatomicalSlot.HEAD:
			return _head_layer
		GameEnums.AnatomicalSlot.LEFT_ARM:
			return _left_arm_layer
		GameEnums.AnatomicalSlot.RIGHT_ARM:
			return _right_arm_layer
		GameEnums.AnatomicalSlot.TORSO:
			return _torso_layer
		GameEnums.AnatomicalSlot.LEFT_LEG:
			return _left_leg_layer
		GameEnums.AnatomicalSlot.RIGHT_LEG:
			return _right_leg_layer
	return null


func get_stump_overlay(slot: GameEnums.AnatomicalSlot) -> TextureRect:
	match slot:
		GameEnums.AnatomicalSlot.HEAD:
			return _stump_head
		GameEnums.AnatomicalSlot.LEFT_ARM:
			return _stump_left_arm
		GameEnums.AnatomicalSlot.RIGHT_ARM:
			return _stump_right_arm
		GameEnums.AnatomicalSlot.TORSO:
			return _stump_torso
		GameEnums.AnatomicalSlot.LEFT_LEG:
			return _stump_left_leg
		GameEnums.AnatomicalSlot.RIGHT_LEG:
			return _stump_right_leg
	return null


func get_slot_local_center(slot: GameEnums.AnatomicalSlot) -> Vector2:
	var norm_rect: Rect2 = SLOT_RECTS_NORM.get(slot, Rect2(0.3, 0.3, 0.4, 0.4)) as Rect2
	return Vector2(
		(norm_rect.position.x + norm_rect.size.x * 0.5) * size.x,
		(norm_rect.position.y + norm_rect.size.y * 0.5) * size.y
	)


func get_slot_stage_position(slot: GameEnums.AnatomicalSlot) -> Vector2:
	return global_position + get_slot_local_center(slot)


func set_distance_scale(dist: GameEnums.CombatDistance) -> void:
	match dist:
		GameEnums.CombatDistance.MELEE:
			_target_scale = 1.14
		GameEnums.CombatDistance.FAR:
			_target_scale = 0.80
		_:
			_target_scale = 1.0
	if DisplayServer.get_name() == "headless":
		_layers_root.scale = Vector2(_target_scale, _target_scale)


func get_target_distance_scale() -> float:
	return _target_scale


func play_lunge() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_motion_mode = &"lunge"
	_motion_duration = 0.34
	_motion_timer = _motion_duration


func play_sidestep_miss() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_motion_mode = &"miss_dodge"
	_motion_duration = 0.28
	_motion_timer = _motion_duration


func play_death_collapse() -> void:
	_collapsed = true
	if DisplayServer.get_name() == "headless":
		_layers_root.modulate = Color(0.55, 0.45, 0.48, 0.72)
		return
	_motion_mode = &"collapse"
	_motion_duration = 0.55
	_motion_timer = _motion_duration


func set_aim_mode(active: bool, focused_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO) -> void:
	_aim_mode_active = active
	_focused_slot = focused_slot
	queue_redraw()


func set_focused_slot(slot: GameEnums.AnatomicalSlot) -> void:
	_focused_slot = slot
	queue_redraw()


func get_focused_slot() -> GameEnums.AnatomicalSlot:
	return _focused_slot


func is_slot_severed(slot: GameEnums.AnatomicalSlot) -> bool:
	return bool(_severed_slots.get(slot, false))


func play_hit_feedback(slot: GameEnums.AnatomicalSlot) -> void:
	_flash_timers[slot] = 0.16
	var layer: TextureRect = get_part_layer(slot)
	if layer != null and layer.visible:
		layer.modulate = Color(1.65, 0.42, 0.42, 1.0)
	_shake_time = 0.18
	_shake_strength = 3.5
	_hitstop_timer = 0.05
	_emit_blood_burst(slot, 14)


func apply_part_severed(slot: GameEnums.AnatomicalSlot) -> void:
	_severed_slots[slot] = true
	var layer: TextureRect = get_part_layer(slot)
	if layer != null:
		if slot == GameEnums.AnatomicalSlot.TORSO:
			layer.modulate = Color(0.55, 0.32, 0.34, 1.0)
		else:
			layer.visible = false
	var stump: TextureRect = get_stump_overlay(slot)
	if stump != null:
		stump.visible = true
	_shake_time = 0.28
	_shake_strength = 5.5
	_hitstop_timer = 0.05
	_emit_blood_burst(slot, 26)
	queue_redraw()


func _emit_blood_burst(slot: GameEnums.AnatomicalSlot, particle_count: int) -> void:
	if _blood_particles == null or DisplayServer.get_name() == "headless":
		return
	_blood_particles.position = get_slot_local_center(slot)
	_blood_particles.amount = particle_count
	_blood_particles.restart()
	_blood_particles.emitting = true


func _process(delta: float) -> void:
	if _hitstop_timer > 0.0:
		_hitstop_timer = maxf(0.0, _hitstop_timer - delta)
		return

	_layers_root.pivot_offset = size * 0.5
	var cur_s: float = lerpf(_layers_root.scale.x, _target_scale, clampf(delta * 8.0, 0.0, 1.0))
	if _motion_mode != &"collapse":
		_layers_root.scale = Vector2(cur_s, cur_s)

	_motion_offset = Vector2.ZERO
	if _motion_timer > 0.0:
		_motion_timer = maxf(0.0, _motion_timer - delta)
		var prog: float = 1.0 - (_motion_timer / maxf(0.001, _motion_duration))
		match _motion_mode:
			&"lunge":
				var pulse: float = sin(prog * PI)
				_motion_offset = Vector2(0.0, roundf(pulse * 18.0))
				var s: float = _target_scale + pulse * 0.14
				_layers_root.scale = Vector2(s, s)
			&"miss_dodge":
				var dodge: float = sin(prog * PI)
				_motion_offset = Vector2(roundf(dodge * 18.0), 0.0)
			&"collapse":
				var ease_p: float = prog * prog
				_motion_offset = Vector2(0.0, roundf(ease_p * 34.0))
				_layers_root.rotation = lerpf(0.0, 0.14, ease_p)
				_layers_root.modulate = Color.WHITE.lerp(Color(0.45, 0.28, 0.30, 0.55), ease_p)
		if _motion_timer <= 0.0 and _motion_mode != &"collapse":
			_motion_mode = &""
			_layers_root.scale = Vector2(_target_scale, _target_scale)

	var shake_off: Vector2 = Vector2.ZERO
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		if _shake_time > 0.0:
			var amp: float = _shake_strength * (_shake_time / 0.25)
			shake_off = Vector2(
				roundf(randf_range(-amp, amp)),
				roundf(randf_range(-amp, amp))
			)

	_layers_root.position = _base_layers_pos + _motion_offset + shake_off

	var expired: Array[GameEnums.AnatomicalSlot] = []
	for slot_key: Variant in _flash_timers.keys():
		var slot: GameEnums.AnatomicalSlot = int(slot_key) as GameEnums.AnatomicalSlot
		var rem: float = float(_flash_timers[slot_key]) - delta
		var layer: TextureRect = get_part_layer(slot)
		if rem <= 0.0:
			expired.append(slot)
			if layer != null and not is_slot_severed(slot):
				layer.modulate = Color.WHITE
		else:
			_flash_timers[slot_key] = rem
			if layer != null and layer.visible:
				var t: float = clampf(rem / 0.16, 0.0, 1.0)
				layer.modulate = Color.WHITE.lerp(Color(1.65, 0.38, 0.38, 1.0), t)
	for s: GameEnums.AnatomicalSlot in expired:
		_flash_timers.erase(s)

	if _aim_mode_active:
		queue_redraw()


func _draw() -> void:
	if not _aim_mode_active:
		return

	var norm_rect: Rect2 = SLOT_RECTS_NORM.get(_focused_slot, Rect2(0.31, 0.38, 0.38, 0.36)) as Rect2
	var r: Rect2 = Rect2(
		roundf(norm_rect.position.x * size.x),
		roundf(norm_rect.position.y * size.y),
		roundf(norm_rect.size.x * size.x),
		roundf(norm_rect.size.y * size.y)
	)
	var is_severed: bool = is_slot_severed(_focused_slot)
	var col: Color = Color(0.55, 0.22, 0.22, 0.75) if is_severed else Color(0.88, 0.68, 0.30, 0.95)
	var corner: float = 8.0
	var w: float = 2.0

	# Top-left
	draw_line(r.position, r.position + Vector2(corner, 0), col, w)
	draw_line(r.position, r.position + Vector2(0, corner), col, w)
	# Top-right
	var tr: Vector2 = Vector2(r.end.x, r.position.y)
	draw_line(tr, tr + Vector2(-corner, 0), col, w)
	draw_line(tr, tr + Vector2(0, corner), col, w)
	# Bottom-left
	var bl: Vector2 = Vector2(r.position.x, r.end.y)
	draw_line(bl, bl + Vector2(corner, 0), col, w)
	draw_line(bl, bl + Vector2(0, -corner), col, w)
	# Bottom-right
	draw_line(r.end, r.end + Vector2(-corner, 0), col, w)
	draw_line(r.end, r.end + Vector2(0, -corner), col, w)

	# Center crimson crosshair
	var c: Vector2 = r.get_center().round()
	var dot_col: Color = Color(0.85, 0.18, 0.22, 0.95)
	draw_line(c + Vector2(-5, 0), c + Vector2(-2, 0), dot_col, 1.0)
	draw_line(c + Vector2(2, 0), c + Vector2(5, 0), dot_col, 1.0)
	draw_line(c + Vector2(0, -5), c + Vector2(0, -2), dot_col, 1.0)
	draw_line(c + Vector2(0, 2), c + Vector2(0, 5), dot_col, 1.0)
