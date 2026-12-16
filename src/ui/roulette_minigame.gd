class_name RouletteMinigame
extends Control

## Playable European Roulette (0-36) for "Bisca della Ruota d'Ottone" (Sin of Greed — Week 10).
## Supports Red/Black (2x), Even/Odd (2x), Dozens (3x), and Straight 0-36 (36x),
## real Obol wagering (masked "???" if op_currency_oboli burned), recent history strip,
## high-stakes Operational Memory generation, and pickpocket/ambush risk.

enum BetType {
	RED = 0,
	BLACK = 1,
	EVEN = 2,
	ODD = 3,
	DOZEN_1 = 4,
	DOZEN_2 = 5,
	DOZEN_3 = 6,
	STRAIGHT = 7,
}

const RED_NUMBERS: Array[int] = [
	1, 3, 5, 7, 9, 12, 14, 16, 18,
	19, 21, 23, 25, 27, 30, 32, 34, 36,
]
const HIGH_STAKE_THRESHOLD: int = 20
const PICKPOCKET_RISK_CHANCE: float = 0.25

signal spin_resolved(result: Dictionary)
signal closed()

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var current_bet_type: BetType = BetType.RED
var current_straight_number: int = 17
var current_wager: int = 10
var recent_numbers: Array[int] = []
var spin_count: int = 0

var _obols_label: Label = null
var _wheel_label: Label = null
var _history_label: Label = null
var _wager_label: Label = null
var _straight_label: Label = null
var _result_label: Label = null
var _bet_buttons: Dictionary = {}


func _ready() -> void:
	rng.randomize()
	_build_ui()
	refresh_ui()


static func is_red(number: int) -> bool:
	return number in RED_NUMBERS


static func is_black(number: int) -> bool:
	return number >= 1 and number <= 36 and not (number in RED_NUMBERS)


static func get_payout_multiplier(bet_type: BetType) -> int:
	match bet_type:
		BetType.RED, BetType.BLACK, BetType.EVEN, BetType.ODD:
			return 2
		BetType.DOZEN_1, BetType.DOZEN_2, BetType.DOZEN_3:
			return 3
		BetType.STRAIGHT:
			return 36
	return 0


static func evaluate_bet_win(bet_type: BetType, straight_number: int, winning_number: int) -> bool:
	if winning_number < 0 or winning_number > 36:
		return false
	match bet_type:
		BetType.RED:
			return is_red(winning_number)
		BetType.BLACK:
			return is_black(winning_number)
		BetType.EVEN:
			return winning_number > 0 and (winning_number % 2 == 0)
		BetType.ODD:
			return winning_number > 0 and (winning_number % 2 == 1)
		BetType.DOZEN_1:
			return winning_number >= 1 and winning_number <= 12
		BetType.DOZEN_2:
			return winning_number >= 13 and winning_number <= 24
		BetType.DOZEN_3:
			return winning_number >= 25 and winning_number <= 36
		BetType.STRAIGHT:
			return winning_number == clampi(straight_number, 0, 36)
	return false


func place_bet_and_spin(
	bet_type: BetType = current_bet_type,
	wager: int = current_wager,
	straight_number: int = current_straight_number,
	forced_number: int = -1,
	forced_risk_roll: float = -1.0
) -> Dictionary:
	if wager <= 0:
		return { "ok": false, "reason": "INVALID_WAGER" }
	if GameState.obols < wager:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }

	GameState.spend_obols(wager)
	spin_count += 1

	var winning: int = clampi(forced_number, 0, 36) if forced_number >= 0 else rng.randi_range(0, 36)
	recent_numbers.push_front(winning)
	if recent_numbers.size() > 10:
		recent_numbers.pop_back()

	var won: bool = evaluate_bet_win(bet_type, straight_number, winning)
	var mult: int = get_payout_multiplier(bet_type)
	var payout: int = wager * mult if won else 0
	if payout > 0:
		GameState.add_obols(payout)

	# High stakes (>= 20 Obols) can forge a Greed Operational Memory if Synaptic Saturation allows
	var memory_generated: bool = false
	var mem_id: StringName = &""
	if wager >= HIGH_STAKE_THRESHOLD and HubEconomyManager.get_remaining_saturation() > 0 and MemoryChainManager != null:
		GameState.hub_saturation_used += 1
		mem_id = StringName("greed_roulette_spin_%d" % spin_count)
		memory_generated = MemoryChainManager.register_strong_experience(
			mem_id,
			"Febbre della Ruota d'Ottone (#%d)" % winning,
			"Il ronzio dell'avorio mentre rischiavi tutto sulla Ruota d'Ottone."
		)

	# Pickpocket / ambush risk on the casino floor
	var r_roll: float = forced_risk_roll if forced_risk_roll >= 0.0 else rng.randf()
	var pickpocket_triggered: bool = (r_roll < PICKPOCKET_RISK_CHANCE)
	var stolen_obols: int = 0
	if pickpocket_triggered and GameState.obols > 0:
		stolen_obols = mini(GameState.obols, maxi(5, int(round(float(wager) * 0.25))))
		GameState.spend_obols(stolen_obols)

	var color_name: String = "VERDE (0)" if winning == 0 else ("ROSSO" if is_red(winning) else "NERO")
	var res: Dictionary = {
		"ok": true,
		"winning_number": winning,
		"color": color_name,
		"bet_type": bet_type,
		"wager": wager,
		"won": won,
		"multiplier": mult,
		"payout": payout,
		"memory_generated": memory_generated,
		"memory_id": mem_id,
		"pickpocket_triggered": pickpocket_triggered,
		"stolen_obols": stolen_obols,
	}

	if _wheel_label != null:
		_wheel_label.text = "[ %02d — %s ]" % [winning, color_name]
		_wheel_label.add_theme_color_override(
			"font_color",
			Color(0.32, 0.85, 0.45, 1.0) if winning == 0 else (Color(0.92, 0.30, 0.30, 1.0) if is_red(winning) else Color(0.86, 0.86, 0.90, 1.0))
		)
	if _result_label != null:
		var obols_txt: String = _format_obols(payout)
		var base_msg: String = "VINCITA! +%s Oboli (x%d)" % [obols_txt, mult] if won else "PERSO. La Ruota d'Ottone trattiene la posta."
		if memory_generated:
			base_msg += "  |  +1 Ricordo Operativo di Avarizia!"
		if pickpocket_triggered and stolen_obols > 0:
			base_msg += "  |  BORSEGGIO AL TAVOLO (-%s Oboli)!" % _format_obols(stolen_obols)
		_result_label.text = base_msg

	refresh_ui()
	spin_resolved.emit(res)
	return res


func _format_obols(amount: int) -> String:
	if MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"currency_oboli"):
		return "???"
	return str(amount)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.04, 0.04, 0.95)
	add_child(bg)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 110.0
	panel.offset_top = 48.0
	panel.offset_right = -110.0
	panel.offset_bottom = -48.0
	add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Header
	var header: HBoxContainer = HBoxContainer.new()
	var title: Label = Label.new()
	title.text = "BISCA DELLA RUOTA D'OTTONE — ROULETTE EUROPEA (0–36)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.86, 0.72, 0.42, 1.0))
	header.add_child(title)

	_obols_label = Label.new()
	_obols_label.add_theme_font_size_override("font_size", 18)
	_obols_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55, 1.0))
	header.add_child(_obols_label)

	var close_btn: Button = Button.new()
	close_btn.text = "ESCI [ESC]"
	close_btn.pressed.connect(func() -> void: closed.emit())
	header.add_child(close_btn)
	vbox.add_child(header)

	# Wheel Display + History
	_wheel_label = Label.new()
	_wheel_label.text = "[ RUOTA PRONTA — 0..36 ]"
	_wheel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wheel_label.add_theme_font_size_override("font_size", 32)
	_wheel_label.add_theme_color_override("font_color", Color(0.86, 0.72, 0.42, 1.0))
	vbox.add_child(_wheel_label)

	_history_label = Label.new()
	_history_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_history_label.add_theme_font_size_override("font_size", 14)
	_history_label.add_theme_color_override("font_color", Color(0.75, 0.72, 0.68, 1.0))
	vbox.add_child(_history_label)

	# Bet Type Grid
	var bet_grid: GridContainer = GridContainer.new()
	bet_grid.columns = 4
	bet_grid.add_theme_constant_override("h_separation", 10)
	bet_grid.add_theme_constant_override("v_separation", 8)
	var bet_defs: Array[Array] = [
		[BetType.RED, "ROSSO (x2)"],
		[BetType.BLACK, "NERO (x2)"],
		[BetType.EVEN, "PARI (x2)"],
		[BetType.ODD, "DISPARI (x2)"],
		[BetType.DOZEN_1, "1ª DOZZINA 1-12 (x3)"],
		[BetType.DOZEN_2, "2ª DOZZINA 13-24 (x3)"],
		[BetType.DOZEN_3, "3ª DOZZINA 25-36 (x3)"],
		[BetType.STRAIGHT, "NUMERO SECCO (x36)"],
	]
	for bd: Array in bet_defs:
		var bt: BetType = bd[0] as BetType
		var btn: Button = Button.new()
		btn.text = String(bd[1])
		btn.custom_minimum_size = Vector2(0, 40)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_on_select_bet_type.bind(bt))
		bet_grid.add_child(btn)
		_bet_buttons[bt] = btn
	vbox.add_child(bet_grid)

	# Straight Number Selector Row
	var straight_row: HBoxContainer = HBoxContainer.new()
	straight_row.add_theme_constant_override("separation", 10)
	var s_dec: Button = Button.new()
	s_dec.text = "- Numero"
	s_dec.pressed.connect(func() -> void: current_straight_number = (current_straight_number + 36) % 37; refresh_ui())
	var s_inc: Button = Button.new()
	s_inc.text = "+ Numero"
	s_inc.pressed.connect(func() -> void: current_straight_number = (current_straight_number + 1) % 37; refresh_ui())
	_straight_label = Label.new()
	_straight_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_straight_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	straight_row.add_child(s_dec)
	straight_row.add_child(_straight_label)
	straight_row.add_child(s_inc)
	vbox.add_child(straight_row)

	# Wager Row
	var wager_row: HBoxContainer = HBoxContainer.new()
	wager_row.add_theme_constant_override("separation", 10)
	for amt: int in [5, 10, 20, 50]:
		var wbtn: Button = Button.new()
		wbtn.text = "Punta %d" % amt
		wbtn.pressed.connect(_on_select_wager.bind(amt))
		wager_row.add_child(wbtn)
	_wager_label = Label.new()
	_wager_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wager_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	wager_row.add_child(_wager_label)
	vbox.add_child(wager_row)

	# Spin Button
	var spin_btn: Button = Button.new()
	spin_btn.text = "GIRA LA RUOTA D'OTTONE"
	spin_btn.custom_minimum_size = Vector2(0, 50)
	spin_btn.pressed.connect(func() -> void: place_bet_and_spin())
	vbox.add_child(spin_btn)

	_result_label = Label.new()
	_result_label.text = "Puntate >= 20 Oboli generano un Ricordo Operativo (se Saturazione disponibile). Attenzione ai borseggiatori."
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.add_theme_color_override("font_color", Color(0.88, 0.82, 0.72, 1.0))
	vbox.add_child(_result_label)


func _on_select_bet_type(bt: BetType) -> void:
	current_bet_type = bt
	refresh_ui()


func _on_select_wager(amt: int) -> void:
	current_wager = amt
	refresh_ui()


func refresh_ui() -> void:
	if _obols_label == null:
		return
	_obols_label.text = "OBOLI: %s" % _format_obols(GameState.obols)
	_wager_label.text = "Puntata attiva: %s Oboli" % _format_obols(current_wager)
	_straight_label.text = "Numero Secco selezionato: %02d" % current_straight_number
	var hist_parts: PackedStringArray = PackedStringArray()
	for n: int in recent_numbers:
		hist_parts.append("%02d" % n)
	_history_label.text = "Storico Ruota: %s" % (" · ".join(hist_parts) if not hist_parts.is_empty() else "Nessun giro")
	for bt_v: Variant in _bet_buttons.keys():
		var btn: Button = _bet_buttons[bt_v] as Button
		btn.modulate = Color(1.0, 0.90, 0.55, 1.0) if (bt_v as BetType) == current_bet_type else Color(0.75, 0.75, 0.75, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
