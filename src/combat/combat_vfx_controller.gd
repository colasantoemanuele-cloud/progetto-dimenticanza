class_name CombatVFXController
extends Control

## Dedicated per-action combat visual animation controller (W08-C).
## Renders distinct gothic pixel/vector combat animations for every physical attack,
## all 4 Hematokinesis spells (+ Telekinesis), all 4 Extraction bands, Overcast,
## Items, Guard, Distance shift, Enemy Lunge + Claw slash, and MISS sidestep + floating text.
## Blocks combat input briefly while is_animating == true (0.35s..0.65s); resolves instantly
## when instant_vfx == true (automatic in headless GUT test mode).

signal animation_finished(effect_id: StringName)

const COL_STEEL: Color = Color(0.84, 0.88, 0.92, 1.0)
const COL_CRIMSON: Color = Color(0.84, 0.18, 0.22, 1.0)
const COL_DARK_BLOOD: Color = Color(0.45, 0.08, 0.12, 1.0)
const COL_BRASS: Color = Color(0.92, 0.74, 0.36, 1.0)
const COL_EMERALD: Color = Color(0.42, 0.82, 0.60, 1.0)
const COL_INDIGO: Color = Color(0.56, 0.42, 0.86, 1.0)
const COL_DREAM: Color = Color(0.68, 0.44, 0.78, 1.0)
const COL_SPECTRAL: Color = Color(0.64, 0.88, 0.92, 1.0)
const COL_IVORY: Color = Color(0.94, 0.90, 0.82, 1.0)

var instant_vfx: bool = false
var is_animating: bool = false

var _active_effect: StringName = &""
var _elapsed: float = 0.0
var _duration: float = 0.0
var _target_pos: Vector2 = Vector2(640.0, 260.0)
var _origin_pos: Vector2 = Vector2(640.0, 620.0)
var _meta: Dictionary = {}
var _active_effects_count: int = 0
var _floating_label: Label = null
var _floating_timer: float = 0.0
var _floating_start_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	instant_vfx = (DisplayServer.get_name() == "headless")
	_floating_label = Label.new()
	_floating_label.visible = false
	_floating_label.add_theme_font_size_override("font_size", 20)
	_floating_label.add_theme_color_override("font_color", COL_IVORY)
	_floating_label.add_theme_color_override("font_shadow_color", Color(0.04, 0.03, 0.06, 0.95))
	_floating_label.add_theme_constant_override("shadow_offset_x", 1)
	_floating_label.add_theme_constant_override("shadow_offset_y", 1)
	_floating_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_floating_label)


func get_played_effects_count() -> int:
	return _active_effects_count


func get_active_effect() -> StringName:
	return _active_effect


func play_effect(
	effect_id: StringName,
	target_pos: Vector2 = Vector2(640.0, 260.0),
	meta: Dictionary = {}
) -> void:
	_active_effects_count += 1
	_active_effect = effect_id
	_target_pos = target_pos
	_origin_pos = Vector2(size.x * 0.5 if size.x > 0.0 else 640.0, (size.y if size.y > 0.0 else 720.0) - 92.0)
	_meta = meta.duplicate()
	_elapsed = 0.0
	_duration = _duration_for_effect(effect_id)

	if effect_id == &"miss":
		_show_floating_text("MISS", target_pos + Vector2(-18.0, -18.0), COL_BRASS)
	elif effect_id == &"extract_resisted":
		_show_floating_text("RESISTED", target_pos + Vector2(-30.0, -24.0), COL_CRIMSON)
	elif effect_id == &"overcast":
		_show_floating_text("OVERCAST", target_pos + Vector2(-34.0, -32.0), COL_CRIMSON)
	elif effect_id == &"coagulate" or effect_id == &"item":
		_show_floating_text("+VITALITY", _origin_pos + Vector2(-32.0, -34.0), COL_EMERALD)
	elif effect_id == &"guard":
		_show_floating_text("GUARD", _origin_pos + Vector2(-22.0, -34.0), COL_BRASS)

	if instant_vfx or DisplayServer.get_name() == "headless":
		is_animating = false
		_elapsed = _duration
		_active_effect = &""
		if _floating_label != null:
			_floating_label.visible = false
		queue_redraw()
		animation_finished.emit(effect_id)
		return

	is_animating = true
	queue_redraw()


func _show_floating_text(txt: String, pos: Vector2, col: Color) -> void:
	if _floating_label == null:
		return
	_floating_label.text = txt
	_floating_label.add_theme_color_override("font_color", col)
	_floating_label.position = pos
	_floating_start_pos = pos
	_floating_label.modulate = Color.WHITE
	_floating_label.visible = true
	_floating_timer = 0.55


func _duration_for_effect(effect_id: StringName) -> float:
	match effect_id:
		&"slash":
			return 0.36
		&"severing_cut", &"wide_cleave", &"finish_off":
			return 0.48
		&"charged_snp":
			return 0.54
		&"blood_lance", &"kinetic_snap":
			return 0.42
		&"coagulate", &"spatial_ward", &"item", &"guard":
			return 0.44
		&"arterial_rupture", &"vector_shear":
			return 0.54
		&"crimson_siphon":
			return 0.56
		&"extract":
			return 0.58
		&"overcast":
			return 0.65
		&"enemy_attack":
			return 0.48
		&"miss":
			return 0.38
		&"extract_resisted":
			return 0.42
		&"distance":
			return 0.35
		_:
			return 0.38


func _process(delta: float) -> void:
	if _floating_timer > 0.0 and _floating_label != null:
		_floating_timer = maxf(0.0, _floating_timer - delta)
		var ft: float = 1.0 - (_floating_timer / 0.55)
		_floating_label.position = _floating_start_pos + Vector2(0.0, -roundf(ft * 20.0))
		_floating_label.modulate.a = clampf(1.0 - ft * ft, 0.0, 1.0)
		if _floating_timer <= 0.0:
			_floating_label.visible = false

	if not is_animating:
		return

	_elapsed += delta
	if _elapsed >= _duration:
		var finished_id: StringName = _active_effect
		is_animating = false
		_active_effect = &""
		queue_redraw()
		animation_finished.emit(finished_id)
		return
	queue_redraw()


func _draw() -> void:
	if not is_animating or _duration <= 0.0:
		return

	var t: float = clampf(_elapsed / _duration, 0.0, 1.0)
	var fade: float = sin(t * PI)
	var p: Vector2 = _target_pos

	match _active_effect:
		&"slash":
			# Fast diagonal metallic slash + spark at limb
			var a: Vector2 = p + Vector2(-28.0, -24.0)
			var b: Vector2 = p + Vector2(28.0, 24.0)
			var tip: Vector2 = a.lerp(b, clampf(t * 1.6, 0.0, 1.0))
			var tail: Vector2 = a.lerp(b, clampf((t - 0.22) * 1.4, 0.0, 1.0))
			draw_line(tail, tip, Color(COL_STEEL.r, COL_STEEL.g, COL_STEEL.b, fade), 3.0)
			draw_line(tail + Vector2(0, 2), tip + Vector2(0, 2), Color(COL_IVORY.r, COL_IVORY.g, COL_IVORY.b, fade * 0.7), 1.0)
			if t > 0.25:
				for i: int in range(6):
					var ang: float = float(i) * (TAU / 6.0) + 0.4
					var d: float = (t - 0.25) * 28.0
					draw_line(p + Vector2.from_angle(ang) * (d * 0.4), p + Vector2.from_angle(ang) * d, Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, fade), 1.5)

		&"severing_cut", &"finish_off":
			# Heavy crimson-white horizontal cleave + directional arterial spray
			var a: Vector2 = p + Vector2(-46.0, -4.0)
			var b: Vector2 = p + Vector2(46.0, 6.0)
			var tip: Vector2 = a.lerp(b, clampf(t * 1.8, 0.0, 1.0))
			draw_line(a, tip, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade), 5.0)
			draw_line(a, tip, Color(COL_IVORY.r, COL_IVORY.g, COL_IVORY.b, fade * 0.9), 2.0)
			for i: int in range(8):
				var spread: float = -0.7 + float(i) * 0.2
				var dist: float = t * (20.0 + float((i * 7) % 18))
				var sp: Vector2 = p + Vector2(cos(spread) * dist, sin(spread) * dist + t * t * 14.0)
				draw_rect(Rect2(sp.round(), Vector2(3, 3)), Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade))

		&"wide_cleave":
			# Wide sweeping arc across upper/lower limbs
			var r: float = 52.0
			draw_arc(p, r, PI * 0.85, PI * 0.85 + PI * 1.3 * minf(1.0, t * 1.5), 18, Color(COL_STEEL.r, COL_STEEL.g, COL_STEEL.b, fade), 3.0)
			draw_arc(p, r - 4.0, PI * 0.9, PI * 0.9 + PI * 1.2 * minf(1.0, t * 1.5), 16, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade * 0.85), 2.0)

		&"charged_snp":
			# Brass-gold kinetic charge + expanding shockwave ring
			if t < 0.35:
				var ct: float = t / 0.35
				var cr: float = lerpf(28.0, 6.0, ct)
				draw_arc(p, cr, 0.0, TAU, 20, Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, ct), 2.5)
			else:
				var st: float = (t - 0.35) / 0.65
				var sr: float = lerpf(8.0, 56.0, st)
				var sa: float = 1.0 - st
				draw_arc(p, sr, 0.0, TAU, 24, Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, sa), 3.0)
				draw_arc(p, sr * 0.65, 0.0, TAU, 20, Color(COL_IVORY.r, COL_IVORY.g, COL_IVORY.b, sa * 0.8), 2.0)

		&"blood_lance":
			# Fast arterial crimson spear flying from player dock to target limb + splash
			var head_p: Vector2 = _origin_pos.lerp(p, clampf(t * 1.8, 0.0, 1.0))
			var tail_p: Vector2 = _origin_pos.lerp(p, clampf(t * 1.8 - 0.35, 0.0, 1.0))
			draw_line(tail_p, head_p, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade), 4.0)
			draw_line(tail_p, head_p, Color(COL_IVORY.r, COL_IVORY.g, COL_IVORY.b, fade * 0.7), 1.5)
			if t >= 0.45:
				var st: float = (t - 0.45) / 0.55
				for i: int in range(7):
					var ang: float = float(i) * (TAU / 7.0)
					var bp: Vector2 = p + Vector2.from_angle(ang) * (st * 24.0)
					draw_rect(Rect2(bp.round(), Vector2(3, 3)), Color(COL_DARK_BLOOD.r, COL_DARK_BLOOD.g, COL_DARK_BLOOD.b, 1.0 - st))

		&"coagulate":
			# Defensive crimson-brass circular pulse around player bottom edge + rising droplets
			var rad: float = lerpf(24.0, 92.0, t)
			draw_arc(_origin_pos, rad, PI, TAU, 24, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade * 0.85), 3.0)
			draw_arc(_origin_pos, rad * 0.82, PI, TAU, 20, Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, fade * 0.8), 2.0)
			for i: int in range(10):
				var px: float = 80.0 + float(i) * 52.0
				var py: float = 315.0 - t * (34.0 + float((i * 11) % 24))
				draw_rect(Rect2(Vector2(px, py).round(), Vector2(3, 3)), Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade))

		&"arterial_rupture":
			# Branching pulsing vein cracks bursting outward from inside target limb
			for i: int in range(8):
				var ang: float = float(i) * (TAU / 8.0) + 0.2
				var r1: float = t * 18.0
				var r2: float = t * 38.0
				var mid: Vector2 = p + Vector2.from_angle(ang + 0.18) * r1
				var tip: Vector2 = p + Vector2.from_angle(ang - 0.12) * r2
				draw_line(p, mid, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade), 2.5)
				draw_line(mid, tip, Color(COL_DARK_BLOOD.r, COL_DARK_BLOOD.g, COL_DARK_BLOOD.b, fade), 1.5)
			draw_circle(p, lerpf(4.0, 16.0, t), Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade * 0.55))

		&"crimson_siphon":
			# Stream of blood droplets flowing from enemy limb down toward player HP/dock
			for i: int in range(10):
				var prog: float = clampf(t * 1.4 - float(i) * 0.06, 0.0, 1.0)
				if prog <= 0.0 or prog >= 1.0:
					continue
				var curve_off: float = sin(prog * PI) * (18.0 if i % 2 == 0 else -18.0)
				var dp: Vector2 = p.lerp(_origin_pos, prog) + Vector2(curve_off, 0.0)
				draw_rect(Rect2(dp.round(), Vector2(4, 4)), Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, sin(prog * PI)))

		&"kinetic_snap", &"vector_shear", &"legacy_kinesis":
			# Spatial distortion rings / vector shear cross
			var sr: float = lerpf(42.0, 8.0, t)
			draw_arc(p, sr, 0.0, TAU, 18, Color(COL_STEEL.r, COL_STEEL.g, COL_STEEL.b, fade), 2.0)
			draw_line(p + Vector2(-sr, 0), p + Vector2(sr, 0), Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, fade), 1.5)
			draw_line(p + Vector2(0, -sr), p + Vector2(0, sr), Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, fade), 1.5)

		&"spatial_ward", &"guard":
			# Brass defensive barrier frame along viewport border
			var border_col: Color = Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, fade * 0.85)
			var w: float = size.x if size.x > 0.0 else 1280.0
			var h: float = size.y if size.y > 0.0 else 720.0
			draw_rect(Rect2(6, 30, w - 12, h - 78), border_col, false, 3.0)
			draw_arc(_origin_pos, lerpf(28.0, 68.0, t), PI, TAU, 20, border_col, 2.0)

		&"extract":
			# 4 distinct visual signatures by ExtractionBand!
			var band: GameEnums.ExtractionBand = int(_meta.get("band", GameEnums.ExtractionBand.LIMBIC_PREVERBAL)) as GameEnums.ExtractionBand
			match band:
				GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
					# Druid: emerald-amber synaptic tendrils curling into cranium
					for i: int in range(6):
						var ang: float = float(i) * (TAU / 6.0) + t * 2.4
						var start_pt: Vector2 = p + Vector2.from_angle(ang) * lerpf(54.0, 6.0, t)
						var mid_pt: Vector2 = p + Vector2.from_angle(ang + 0.5) * lerpf(28.0, 3.0, t)
						draw_line(start_pt, mid_pt, Color(COL_EMERALD.r, COL_EMERALD.g, COL_EMERALD.b, fade), 2.0)
						draw_line(mid_pt, p, Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, fade), 1.5)
				GameEnums.ExtractionBand.BETA_GAMMA:
					# Telepath: concentric indigo-violet wave rings radiating from cranium
					for i: int in range(3):
						var rr: float = fmod(t * 60.0 + float(i) * 18.0, 56.0)
						draw_arc(p, rr, 0.0, TAU, 24, Color(COL_INDIGO.r, COL_INDIGO.g, COL_INDIGO.b, fade), 2.0)
				GameEnums.ExtractionBand.THETA_DELTA:
					# Oneirophage: violet dream mist spiraling inward into cranium
					for i: int in range(9):
						var ang: float = float(i) * (TAU / 9.0) - t * 3.0
						var dist: float = lerpf(48.0, 4.0, t)
						draw_circle(p + Vector2.from_angle(ang) * dist, 5.0, Color(COL_DREAM.r, COL_DREAM.g, COL_DREAM.b, fade * 0.6))
				GameEnums.ExtractionBand.POST_MORTEM:
					# Necromancer: pale-cyan spectral filament rising upward from skull
					for i: int in range(5):
						var fx: float = p.x + sin(t * 8.0 + float(i)) * 10.0 + float(i - 2) * 5.0
						var fy: float = p.y - t * (48.0 + float(i) * 6.0)
						draw_line(Vector2(fx, p.y), Vector2(fx, fy), Color(COL_SPECTRAL.r, COL_SPECTRAL.g, COL_SPECTRAL.b, fade * 0.85), 2.0)

		&"overcast":
			# Obsidian-crimson negative flash + glowing burned memory embers dissolving
			var w: float = size.x if size.x > 0.0 else 1280.0
			var h: float = size.y if size.y > 0.0 else 720.0
			draw_rect(Rect2(0, 0, w, h), Color(0.28, 0.03, 0.06, fade * 0.48))
			draw_arc(p, lerpf(10.0, 84.0, t), 0.0, TAU, 28, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade), 4.0)
			for i: int in range(18):
				var ang: float = float(i) * 0.37 + t * 0.9
				var dist: float = t * (45.0 + float((i * 17) % 60))
				var ep: Vector2 = p + Vector2(cos(ang) * dist, sin(ang) * dist - t * 24.0)
				draw_rect(Rect2(ep.round(), Vector2(3, 3)), Color(COL_BRASS.r, COL_BRASS.g, COL_BRASS.b, 1.0 - t))

		&"item":
			# Warm healing amber/emerald glow around player bottom HUD
			var rad: float = lerpf(18.0, 74.0, t)
			draw_arc(_origin_pos, rad, PI, TAU, 20, Color(COL_EMERALD.r, COL_EMERALD.g, COL_EMERALD.b, fade * 0.85), 3.0)

		&"enemy_attack":
			# 3 diagonal crimson claw/bite scratches across viewport + red border flash
			var w: float = size.x if size.x > 0.0 else 1280.0
			var h: float = size.y if size.y > 0.0 else 720.0
			draw_rect(Rect2(0, 0, w, h), Color(0.55, 0.04, 0.08, fade * 0.28))
			draw_rect(Rect2(2, 2, w - 4, h - 4), Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade * 0.9), false, 4.0)
			var prog: float = clampf(t * 1.7, 0.0, 1.0)
			for i: int in range(3):
				var offset: float = float(i - 1) * 18.0
				var s0: Vector2 = Vector2(210.0 + offset, 90.0)
				var s1: Vector2 = Vector2(430.0 + offset, 225.0)
				draw_line(s0, s0.lerp(s1, prog), Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade), 4.0)
				draw_line(s0, s0.lerp(s1, prog), Color(COL_IVORY.r, COL_IVORY.g, COL_IVORY.b, fade * 0.7), 1.5)

		&"miss":
			# Quick pale air-whoosh arc beside target
			draw_arc(p + Vector2(18.0, 0.0), 22.0, -0.9, 0.9, 12, Color(COL_STEEL.r, COL_STEEL.g, COL_STEEL.b, fade * 0.65), 2.0)

		&"extract_resisted":
			# Jagged synaptic rejection burst around cranium (crimson + indigo shatter lines)
			var rr: float = lerpf(8.0, 38.0, t)
			draw_arc(p, rr, 0.0, TAU, 16, Color(COL_CRIMSON.r, COL_CRIMSON.g, COL_CRIMSON.b, fade), 2.5)
			for i: int in range(6):
				var ang: float = float(i) * (TAU / 6.0) + 0.3
				draw_line(p + Vector2.from_angle(ang) * (rr * 0.3), p + Vector2.from_angle(ang) * (rr * 1.15), Color(COL_INDIGO.r, COL_INDIGO.g, COL_INDIGO.b, fade), 2.0)

		_:
			pass
