extends Node

## Dynamic BBCode dialogue & UI degradation middleware (ADR-001, ADR-009, ADR-013, ADR-020, CATALOG_CORRUPTION_LOBES.md).
## Strict gnostic bio-punk gothic tone — zero gamer jargon.
## Aligned to 4 Clinical Corruption thresholds (25/50/75%), MemoryChainManager "???" masking,
## and Inextractor clinical redaction blocks (██████).

const FORGOTTEN_TOKEN: String = "[color=#a63232]???[/color]"
const GLYPH_CORRUPTION: String = "░▒▓█"
const REDACT_BLOCK: String = "██████"
const CORRUPTION_MILD_THRESHOLD: float = 50.0
const CORRUPTION_SEVERE_THRESHOLD: float = 75.0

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
	"[PREY]",
	"[CARNE CALDA]",
	"[BLEED]",
	"[MARCIO]",
]

const INEXTRACTOR_EMOTIVE_WORDS: Array[String] = [
	"love", "amore", "fear", "paura", "pain", "dolore", "hope", "speranza",
	"beloved", "amata", "amato", "remember", "ricordi", "promise", "promessa",
	"mercy", "pieta", "pietà", "cry", "pianto", "warmth", "calore", "heart", "cuore",
]


func is_speaker_forgotten(speaker_id: String) -> bool:
	var key: String = speaker_id.strip_edges().to_lower()
	if key.is_empty():
		return false

	if MemoryChainManager != null and MemoryChainManager.is_entity_forgotten(StringName(key)):
		return true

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
	var entity_id: StringName = StringName(String(context.get("entity_id", "")))

	# 0. Operational Memory Amnesia ("???" masking via MemoryChainManager)
	if not entity_id.is_empty() and MemoryChainManager != null and MemoryChainManager.is_entity_forgotten(entity_id):
		text = FORGOTTEN_TOKEN

	# 1. [AFFECTION] Oblivion: erase forgotten Beloved name references into ???
	if is_speaker_forgotten("beloved") or (not speaker_id.is_empty() and is_speaker_forgotten(speaker_id)):
		if not speaker_name.is_empty():
			text = text.replace(speaker_name, FORGOTTEN_TOKEN)
		text = text.replace("Elena", FORGOTTEN_TOKEN)
		text = text.replace("Beloved", FORGOTTEN_TOKEN)

	# 2. [KNOWLEDGE] Oblivion: deterministically replace technical/long words with glyphs
	if is_knowledge_degraded():
		text = _apply_knowledge_glyphs(text)

	# 3. Extraction Band Corruption Filters (active >= 50% Fascia 1, >= 75% Fascia 2;
	# Druid Broca/Wernicke atrophy below 70% integrity also triggers pre-verbal degradation)
	var cor: float = MindViceManager.livello_corruzione
	var lang_integrity: float = GameState.anatomy_system.get_language_integrity() if GameState.anatomy_system != null else 100.0
	var druid_atrophy_active: bool = (
		GameState.extraction_band == GameEnums.ExtractionBand.LIMBIC_PREVERBAL
		and lang_integrity < 70.0
	)
	if cor >= CORRUPTION_MILD_THRESHOLD or druid_atrophy_active:
		var is_severe: bool = cor >= CORRUPTION_SEVERE_THRESHOLD or (druid_atrophy_active and lang_integrity < 55.0)
		match GameState.extraction_band:
			GameEnums.ExtractionBand.BETA_GAMMA:
				text = _apply_telepath_corruption(text, is_severe)
			GameEnums.ExtractionBand.THETA_DELTA:
				text = _apply_oneirophage_corruption(text, is_severe)
			GameEnums.ExtractionBand.POST_MORTEM:
				text = _apply_necromancer_corruption(text, is_severe)
			GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
				text = _apply_druid_corruption(text, is_severe)
			GameEnums.ExtractionBand.NONE:
				text = _apply_inextractor_corruption(text, is_severe)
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
		return "%s [i][color=#8d869e][ti sta mentendo — their pulse lies beneath the words][/color][/i]" % input_text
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
		return "%s [color=#6e7b74]...CAMPIONE — CADAVERE AMBULANTE...[/color] [color=#a63232][phantom incision throbs][/color]" % input_text
	return "%s [color=#6e7b74]...cold marble and formalin echo behind the ribs...[/color]" % input_text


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


## Inextractor (NONE) Clinical Redaction Filter (CATALOG_CORRUPTION_LOBES.md Section 3):
## Strips emotive language into ██████ blocks and clinical component labels.
func _apply_inextractor_corruption(input_text: String, is_severe: bool) -> String:
	var redacted: String = input_text
	var any_redacted: bool = false
	for word: String in INEXTRACTOR_EMOTIVE_WORDS:
		if redacted.to_lower().contains(word):
			redacted = redacted.replacen(word, REDACT_BLOCK)
			any_redacted = true
	if is_severe:
		if not any_redacted:
			var words: PackedStringArray = redacted.split(" ", false)
			if words.size() >= 2:
				words[words.size() - 1] = REDACT_BLOCK
				redacted = " ".join(words)
		return "[color=#a8a8a8][REGISTRO CLINICO] %s [COMPONENTE #03: SOSTITUIBILE][/color]" % redacted
	return "[color=#b5b5b5][UNITA' OSTILE / DATO] %s[/color]" % redacted
