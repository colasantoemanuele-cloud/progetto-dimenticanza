extends Node

## Data-driven UI Horror Director for Corruption >= 50% (CATALOG_CORRUPTION_LOBES.md Section 3).
## Drives unique visual & textual mutations across Band 1 (50-74% Mutated) and Band 2 (75-100% Overwritten)
## for all 5 Extraction Paths (Druid, Necromancer, Oneirophage, Telepath, Inextractor).
## Invariant: essential gameplay buttons ALWAYS remain clickable and legible at 1280x720.

signal horror_profile_updated(band: GameEnums.ExtractionBand, fascia: int, profile: Dictionary)

const REDACT_BLOCK: String = "██████"

var _last_fascia: int = 0
var _last_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE


func _ready() -> void:
	if MindViceManager != null and not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)


func _on_mind_vice_updated(_l: float, _luc: float, _f: float, _t: MindViceManager.ThresholdState) -> void:
	var fascia: int = get_active_fascia()
	var band: GameEnums.ExtractionBand = GameState.extraction_band if GameState != null else GameEnums.ExtractionBand.NONE
	if fascia != _last_fascia or band != _last_band:
		_last_fascia = fascia
		_last_band = band
		horror_profile_updated.emit(band, fascia, get_active_profile())


## Returns 0 (0-49% clean), 1 (50-74% UI Horror Band 1), or 2 (75-100% UI Horror Band 2).
func get_active_fascia(corruption_override: float = -1.0) -> int:
	var cor: float = corruption_override if corruption_override >= 0.0 else (MindViceManager.livello_corruzione if MindViceManager != null else 0.0)
	if cor >= 75.0:
		return 2
	if cor >= 50.0:
		return 1
	return 0


func get_active_profile(
	band_override: int = -1,
	corruption_override: float = -1.0
) -> Dictionary:
	var band: GameEnums.ExtractionBand = (
		band_override as GameEnums.ExtractionBand
		if band_override >= 0
		else (GameState.extraction_band if GameState != null else GameEnums.ExtractionBand.NONE)
	)
	var fascia: int = get_active_fascia(corruption_override)
	if fascia == 0:
		return {
			"fascia": 0,
			"band": band,
			"border_style": &"clean",
			"tint": Color(1.0, 1.0, 1.0, 1.0),
			"header_override": "",
			"command_replacements": {},
			"phantom_buttons": [],
			"pulse_heartbeat": false,
			"mute_ui_clicks": false,
			"delay_wound_alerts": false,
			"mimic_core_font": false,
			"redact_emotional_words": false,
		}

	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL: # Druid
			if fascia == 1:
				return {
					"fascia": 1,
					"band": band,
					"border_style": &"mycelium_veins",
					"tint": Color(0.84, 0.96, 0.86, 1.0),
					"header_override": "",
					"command_replacements": {
						"physical": "SBRANA",
						"extract": "PREDA",
						"items": "SANGUE",
					},
					"phantom_buttons": [],
					"pulse_heartbeat": false,
					"mute_ui_clicks": false,
					"delay_wound_alerts": false,
					"mimic_core_font": false,
					"redact_emotional_words": false,
				}
			return {
				"fascia": 2,
				"band": band,
				"border_style": &"breathing_ichor_mycelium",
				"tint": Color(0.76, 0.94, 0.78, 1.0),
				"header_override": "[CARNE CALDA] — PREDATORE",
				"command_replacements": {
					"physical": "SBRANA [CARNE]",
					"extract": "DIVORA [PREDA]",
					"items": "SANGUE [MARCIO]",
				},
				"phantom_buttons": [],
				"pulse_heartbeat": true,
				"mute_ui_clicks": false,
				"delay_wound_alerts": false,
				"mimic_core_font": false,
				"redact_emotional_words": false,
			}

		GameEnums.ExtractionBand.POST_MORTEM: # Necromancer
			if fascia == 1:
				return {
					"fascia": 1,
					"band": band,
					"border_style": &"formalin_sutures",
					"tint": Color(0.84, 0.90, 0.88, 1.0),
					"header_override": "",
					"command_replacements": {
						"items": "CONSERVANTI",
					},
					"phantom_buttons": [],
					"pulse_heartbeat": false,
					"mute_ui_clicks": false,
					"delay_wound_alerts": true,
					"mimic_core_font": false,
					"redact_emotional_words": false,
				}
			return {
				"fascia": 2,
				"band": band,
				"border_style": &"morgue_skull_overlay",
				"tint": Color(0.76, 0.84, 0.82, 1.0),
				"header_override": "CAMPIONE — CADAVERE AMBULANTE",
				"command_replacements": {
					"items": "CONSERVANTI",
					"physical": "SEZIONA",
					"tactics": "RIGOR",
				},
				"phantom_buttons": [],
				"pulse_heartbeat": false,
				"mute_ui_clicks": false,
				"delay_wound_alerts": true,
				"mimic_core_font": false,
				"redact_emotional_words": false,
			}

		GameEnums.ExtractionBand.THETA_DELTA: # Oneirophage
			if fascia == 1:
				return {
					"fascia": 1,
					"band": band,
					"border_style": &"fever_dream_blur",
					"tint": Color(0.92, 0.84, 0.98, 1.0),
					"header_override": "",
					"command_replacements": {},
					"phantom_buttons": ["SVEGLIATI", "CEDI IL CORPO"],
					"pulse_heartbeat": false,
					"mute_ui_clicks": false,
					"delay_wound_alerts": false,
					"mimic_core_font": true,
					"redact_emotional_words": false,
				}
			return {
				"fascia": 2,
				"band": band,
				"border_style": &"lucid_hallucination_bleed",
				"tint": Color(0.86, 0.74, 0.98, 1.0),
				"header_override": "PAZIENTE #09 — SOGNANDO",
				"command_replacements": {
					"overcast": "SVEGLIATI",
				},
				"phantom_buttons": ["SVEGLIATI", "CEDI IL CORPO", "[E] ASCOLTA IL MURO"],
				"pulse_heartbeat": true,
				"mute_ui_clicks": false,
				"delay_wound_alerts": false,
				"mimic_core_font": true,
				"redact_emotional_words": false,
			}

		GameEnums.ExtractionBand.BETA_GAMMA: # Telepath
			if fascia == 1:
				return {
					"fascia": 1,
					"band": band,
					"border_style": &"intrusive_whisper_backdrop",
					"tint": Color(0.88, 0.88, 0.98, 1.0),
					"header_override": "",
					"command_replacements": {},
					"phantom_buttons": [],
					"pulse_heartbeat": false,
					"mute_ui_clicks": false,
					"delay_wound_alerts": false,
					"mimic_core_font": false,
					"redact_emotional_words": false,
					"parasitic_whisper": "[ti sta mentendo]",
				}
			return {
				"fascia": 2,
				"band": band,
				"border_style": &"neural_filaments_vibrate",
				"tint": Color(0.82, 0.84, 1.0, 1.0),
				"header_override": "SORGENTE COGNITIVA — SOVRACCARICO",
				"command_replacements": {
					"extract": "SCAVA [ti sta mentendo]",
				},
				"phantom_buttons": [],
				"pulse_heartbeat": true,
				"mute_ui_clicks": false,
				"delay_wound_alerts": false,
				"mimic_core_font": false,
				"redact_emotional_words": false,
				"parasitic_whisper": "[ti sta mentendo]",
			}

		_: # Inextractor (NONE)
			if fascia == 1:
				return {
					"fascia": 1,
					"band": band,
					"border_style": &"clinical_grey_strip",
					"tint": Color(0.82, 0.82, 0.82, 1.0),
					"header_override": "UNITA' OPERATIVA",
					"command_replacements": {
						"physical": "NEUTRALIZZA UNITA' OSTILE",
					},
					"phantom_buttons": [],
					"pulse_heartbeat": false,
					"mute_ui_clicks": false,
					"delay_wound_alerts": false,
					"mimic_core_font": false,
					"redact_emotional_words": false,
				}
			return {
				"fascia": 2,
				"band": band,
				"border_style": &"clinical_redacted_shell",
				"tint": Color(0.74, 0.74, 0.74, 1.0),
				"header_override": "COMPONENTE #03: SOSTITUIBILE",
				"command_replacements": {
					"physical": "ELIMINA UNITA' OSTILE",
					"items": "MANUTENZIONE",
					"overcast": REDACT_BLOCK,
				},
				"phantom_buttons": [],
				"pulse_heartbeat": false,
				"mute_ui_clicks": true,
				"delay_wound_alerts": false,
				"mimic_core_font": false,
				"redact_emotional_words": true,
			}


func decorate_command_label(command_id: String, default_label: String) -> String:
	var profile: Dictionary = get_active_profile()
	var replacements: Dictionary = profile.get("command_replacements", {}) as Dictionary
	if replacements.has(command_id):
		return String(replacements[command_id])
	return default_label


func should_mute_ui_clicks() -> bool:
	return bool(get_active_profile().get("mute_ui_clicks", false))
