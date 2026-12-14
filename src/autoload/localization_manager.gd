extends Node

## English-first localization singleton (ADR-022).

const DEFAULT_LOCALE: String = "en"

signal locale_changed(new_locale: String)

var _current_locale: String = DEFAULT_LOCALE


func _ready() -> void:
	set_locale(DEFAULT_LOCALE)


func set_locale(locale: String) -> void:
	var normalized: String = locale.strip_edges()
	if normalized.is_empty():
		normalized = DEFAULT_LOCALE
	_current_locale = normalized
	TranslationServer.set_locale(_current_locale)
	locale_changed.emit(_current_locale)


func get_current_locale() -> String:
	return _current_locale


func translate_key(key: String) -> String:
	if key.is_empty():
		return ""
	return String(TranslationServer.translate(StringName(key)))
