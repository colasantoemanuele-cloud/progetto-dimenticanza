class_name AbattoirEscapeController
extends Control

## Playable Zero-Softlock Detention Wing Escape Sequence (scenes/hub/abattoir_escape.tscn — Week 10).
## 1. BOUND: Break leather straps via Pure Strength (always available!), Graft Bypass, or Awakened Kinesis.
## 2. LOCKER: Recover 100% of confiscated equipment (weapon, armor, relics, consumables).
## 3. EXIT: Optional revenge loot or silent escape via one-way up_service_drain -> slum_scrap_alley.

enum EscapeStage {
	BOUND = 0,
	LOCKER = 1,
	EXIT = 2,
	COMPLETED = 3,
}

signal escape_completed(destination_id: StringName)

var current_stage: EscapeStage = EscapeStage.BOUND
var revenge_taken: bool = false

var _stage_label: Label = null
var _narrative_label: Label = null
var _actions_box: VBoxContainer = null
var _status_label: Label = null


func _ready() -> void:
	_build_ui()
	refresh_ui()


func start_escape_sequence() -> void:
	current_stage = EscapeStage.BOUND
	revenge_taken = false
	refresh_ui()


func attempt_break_free(method: StringName) -> Dictionary:
	if current_stage != EscapeStage.BOUND:
		return { "ok": false, "reason": "NOT_BOUND" }
	var res: Dictionary = AbattoirAndCaptureSystem.execute_strap_escape(method)
	if bool(res.get("ok", false)):
		current_stage = EscapeStage.LOCKER
		if _status_label != null:
			_status_label.text = String(res.get("message", ""))
		refresh_ui()
	return res


func attempt_recover_locker() -> Dictionary:
	if current_stage != EscapeStage.LOCKER:
		return { "ok": false, "reason": "NOT_AT_LOCKER" }
	var res: Dictionary = AbattoirAndCaptureSystem.recover_confiscated_equipment()
	current_stage = EscapeStage.EXIT
	if _status_label != null:
		_status_label.text = String(res.get("message", "Armadietto sequestri svuotato: sei pronto alla fuga."))
	refresh_ui()
	return res


func attempt_revenge_on_orderly() -> Dictionary:
	if current_stage != EscapeStage.EXIT or revenge_taken:
		return { "ok": false, "reason": "REVENGE_UNAVAILABLE" }
	revenge_taken = true
	GameState.add_obols(15)
	GameState.add_aristocrat_enmity(15)
	if _status_label != null:
		_status_label.text = "Metti fuori combattimento l'inserviente del Mattatoio (+15 Oboli, +15 Ostilità Aristocratica)."
	refresh_ui()
	return { "ok": true, "obols_gained": 15, "enmity_added": 15 }


func attempt_drain_escape() -> Dictionary:
	if current_stage != EscapeStage.EXIT:
		return { "ok": false, "reason": "LOCKER_NOT_CLEARED" }
	var res: Dictionary = AbattoirAndCaptureSystem.complete_drain_escape()
	current_stage = EscapeStage.COMPLETED
	if _status_label != null:
		_status_label.text = String(res.get("message", ""))
	refresh_ui()
	escape_completed.emit(&"slum_scrap_alley")
	return res


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.02, 0.02, 0.96)
	add_child(bg)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 140.0
	panel.offset_top = 64.0
	panel.offset_right = -140.0
	panel.offset_bottom = -64.0
	add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.text = "ALA DETENZIONE — IL MATTATOIO DEI RICCHI (FUGA)"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.88, 0.30, 0.28, 1.0))
	vbox.add_child(title)

	_stage_label = Label.new()
	_stage_label.add_theme_font_size_override("font_size", 16)
	_stage_label.add_theme_color_override("font_color", Color(0.86, 0.72, 0.42, 1.0))
	vbox.add_child(_stage_label)

	_narrative_label = Label.new()
	_narrative_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narrative_label.add_theme_font_size_override("font_size", 16)
	vbox.add_child(_narrative_label)

	_actions_box = VBoxContainer.new()
	_actions_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_actions_box.add_theme_constant_override("separation", 10)
	vbox.add_child(_actions_box)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_color_override("font_color", Color(0.75, 0.85, 0.70, 1.0))
	vbox.add_child(_status_label)


func refresh_ui() -> void:
	if _actions_box == null:
		return
	for c: Node in _actions_box.get_children():
		if c is CanvasItem:
			(c as CanvasItem).visible = false
		c.queue_free()

	match current_stage:
		EscapeStage.BOUND:
			_stage_label.text = "FASE 1/3 — LEGATO AL TAVOLO OPERATORIO"
			_narrative_label.text = (
				"Ti risvegli stordito dall'etere, legato con cinghie di cuoio nel sotterraneo bianco del Mattatoio. "
				+ "Un Ricordo Operativo traumatico ti si è inciso nella mente ('Le cinghie di cuoio nel mattatoio'). "
				+ "Scegli come liberarti:"
			)
			var avail: Array[StringName] = AbattoirAndCaptureSystem.get_available_escape_methods()
			_add_action_btn(
				"FORZA FISICA PURA — Strappa la fibbia (Sempre disponibile, -8 HP / +8 Stress)",
				attempt_break_free.bind(&"strength_pure_human")
			)
			if &"graft_bypass" in avail:
				_add_action_btn(
					"INNESTO CHIRURGICO — Recidi le cinghie senza danni (0 costi)",
					attempt_break_free.bind(&"graft_bypass")
				)
			if &"kinesis_world_tag" in avail:
				_add_action_btn(
					"CINESI RISVEGLIATA — Spezza i rivetti d'acciaio (+4 Stress)",
					attempt_break_free.bind(&"kinesis_world_tag")
				)

		EscapeStage.LOCKER:
			_stage_label.text = "FASE 2/3 — ARMADIETTO SEQUESTRI"
			_narrative_label.text = "Sei libero dalle cinghie. Nell'anticamera vedi l'armadietto metallico con le tue armi, armature, reliquie e fiale confiscate."
			_add_action_btn(
				"RECUPERA INTEGRALMENTE L'EQUIPAGGIAMENTO SEQUESTRATO",
				attempt_recover_locker
			)

		EscapeStage.EXIT:
			_stage_label.text = "FASE 3/3 — CONDOTTO DI SCARICO DI SERVIZIO"
			_narrative_label.text = "Hai recuperato il tuo equipaggiamento. Un inserviente è di spalle vicino allo scivolo metallico che porta giù nei Bassifondi."
			if not revenge_taken:
				_add_action_btn(
					"VENDETTA SULL'INSERVIENTE — Mettilo fuori combattimento (+15 Oboli, +15 Ostilità)",
					attempt_revenge_on_orderly
				)
			_add_action_btn(
				"FUGGI DAL CONDOTTO DI SCARICO (Senso Unico -> Vicolo degli Scarti, Bassifondi)",
				attempt_drain_escape
			)

		EscapeStage.COMPLETED:
			_stage_label.text = "FUGA COMPLETATA"
			_narrative_label.text = "Sei riemerso nel Vicolo degli Scarti nei Bassifondi con tutto il tuo equipaggiamento intatto."


func _add_action_btn(txt: String, cb: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = txt
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size = Vector2(0, 44)
	btn.pressed.connect(cb)
	_actions_box.add_child(btn)
