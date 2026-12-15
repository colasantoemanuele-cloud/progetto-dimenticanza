extends Node

## Dynamic BBCode dialogue & UI degradation middleware (ADR-001, ADR-009, ADR-013, ADR-020, ADR-032).
## Strict gnostic bio-punk gothic tone — zero gamer jargon.

const FORGOTTEN_TOKEN: String = "[color=#a63232]???[/color]"
const GLYPH_CORRUPTION: String = "░▒▓█"
const CORRUPTION_MILD_THRESHOLD: float = 35.0
const CORRUPTION_SEVERE_THRESHOLD: float = 65.0

const ONEIROPHAGE_REWRITES: Dictionary = {
	"corridor": "waking ward",
	"corridoio": "reparto del sonno",
	"light": "sedated glow",
	"luce": "bagliore sedato",
	"safe": "asleep",
	"al sicuro": "addormentato",
	"remember": "dreamed once",
	"ricordi": "hai sognato",
	"blood": "warm ether",
	"sangue": "etere tiepido",
}

const DRUID_PRIMAL_TAGS: Array[String] = [
	"[THREAT]",
	"[PREY]",
	"[FLEE]",
	"[BLEED]",
]


func is_speaker_forgotten(speaker_id: String) -> bool:
	var key: String = speaker_id.strip_edges().to_lower()
	if key.is_empty():
		return false

	for mem: CoreMemoryData in GameState.core_memories:
		if mem == null or not mem.is_burned:
			continue
		if mem.is_beloved_anchor and (key == "beloved" or key == "elena" or key == "speaker_beloved" or key == "mem_beloved_anchor"):
			return true
		if String(mem.memory_id).to_lower() == key:
			return true
	return false


func is_knowledge_degraded() -> bool:
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and mem.is_burned and mem.resonance_tag == GameEnums.ResonanceTag.KNOWLEDGE:
			return true
	return false


func filter_speaker_name(speaker_id: String, raw_name: String) -> String:
	var resolved: String = LocalizationManager.translate_key(raw_name)
	if is_speaker_forgotten(speaker_id):
		return FORGOTTEN_TOKEN
	if is_knowledge_degraded() and resolved.length() > 6:
		return "%s%s" % [resolved.substr(0, 3), GLYPH_CORRUPTION]
	return resolved


func filter_line(raw_text: String, context: Dictionary = {}) -> String:
	var text: String = LocalizationManager.translate_key(raw_text)
	var speaker_id: String = String(context.get("speaker_id", ""))
	var speaker_name: String = String(context.get("speaker_name", ""))

	# 1. [AFFECTION] Oblivion: erase forgotten Beloved name references into ???
	if is_speaker_forgotten("beloved") or (not speaker_id.is_empty() and is_speaker_forgotten(speaker_id)):
		if not speaker_name.is_empty():
			text = text.replace(speaker_name, FORGOTTEN_TOKEN)
		text = text.replace("Elena", FORGOTTEN_TOKEN)
		text = text.replace("Beloved", FORGOTTEN_TOKEN)

	# 2. [KNOWLEDGE] Oblivion: deterministically replace technical/long words with glyphs
	if is_knowledge_degraded():
		text = _apply_knowledge_glyphs(text)

	# 3. Extraction Band Corruption Filters (active >= 35.0 mild, >= 65.0 severe;
	# ADR-033: Druid Broca/Wernicke atrophy below 65% integrity also amplifies pre-verbal degradation!)
	var cor: float = MindViceManager.livello_corruzione
	var lang_integrity: float = GameState.anatomy_system.get_language_integrity() if GameState.anatomy_system != null else 100.0
	var druid_atrophy_active: bool = (
		GameState.extraction_band == GameEnums.ExtractionBand.LIMBIC_PREVERBAL
		and lang_integrity < 65.0
	)
	if cor >= CORRUPTION_MILD_THRESHOLD or druid_atrophy_active:
		var is_severe: bool = cor >= CORRUPTION_SEVERE_THRESHOLD or (druid_atrophy_active and lang_integrity < 42.0)
		match GameState.extraction_band:
			GameEnums.ExtractionBand.BETA_GAMMA:
				text = _apply_telepath_corruption(text, is_severe)
			GameEnums.ExtractionBand.THETA_DELTA:
				text = _apply_oneirophage_corruption(text, is_severe)
			GameEnums.ExtractionBand.POST_MORTEM:
				text = _apply_necromancer_corruption(text, is_severe)
			GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
				text = _apply_druid_corruption(text, is_severe)
			_:
				pass

	return text


func _apply_knowledge_glyphs(input_text: String) -> String:
	var words: PackedStringArray = input_text.split(" ", false)
	var out: Array[String] = []
	var replaced_count: int = 0
	for i: int in range(words.size()):
		var w: String = words[i]
		var is_bbcode: bool = w.contains("[") or w.contains("]")
		if not is_bbcode and w.length() >= 6 and (i % 3 == 0 or replaced_count == 0):
			out.append(GLYPH_CORRUPTION)
			replaced_count += 1
		else:
			out.append(w)
	if replaced_count == 0 and not out.is_empty():
		out[out.size() - 1] = GLYPH_CORRUPTION
	return " ".join(out)


func _apply_telepath_corruption(input_text: String, is_severe: bool) -> String:
	if is_severe:
		return "%s [i][color=#8d869e](they are hiding something... their pulse lies beneath the words)[/color][/i]" % input_text
	return "%s [i][color=#8d869e](they are hiding something...)[/color][/i]" % input_text


func _apply_oneirophage_corruption(input_text: String, is_severe: bool) -> String:
	var rewritten: String = input_text
	for src_key: Variant in ONEIROPHAGE_REWRITES.keys():
		var src: String = String(src_key)
		var dst: String = String(ONEIROPHAGE_REWRITES[src_key])
		rewritten = rewritten.replacen(src, dst)
	if is_severe:
		return "%s [i][color=#7c6e8f]—or did you only dream this quiet ward?[/color][/i]" % rewritten
	return "%s [i][color=#7c6e8f](the memory tastes like ether)[/color][/i]" % rewritten


func _apply_necromancer_corruption(input_text: String, is_severe: bool) -> String:
	if is_severe:
		return "%s [color=#6e7b74]...cold marble echoes beneath the sternum...[/color] [color=#a63232][phantom incision throbs][/color]" % input_text
	return "%s [color=#6e7b74]...a cold echo answers from behind the ribs...[/color]" % input_text


func _apply_druid_corruption(input_text: String, is_severe: bool) -> String:
	var words: PackedStringArray = input_text.split(" ", false)
	var out: Array[String] = []
	var stride: int = 2 if is_severe else 4
	for i: int in range(words.size()):
		var w: String = words[i]
		if not w.contains("[") and (i % stride == 0):
			var tag: String = DRUID_PRIMAL_TAGS[i % DRUID_PRIMAL_TAGS.size()]
			out.append("[color=#74c69d]%s[/color]" % tag)
		else:
			out.append(w)
	return " ".join(out)
