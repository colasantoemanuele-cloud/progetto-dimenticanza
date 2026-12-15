# SPEC_DIALOGUE_FILTER.md — Week 06: Dialogue Manager, Localization & Dynamic UI Degradation

> **Spec ID:** `SPEC-W06-DIALOGUE-FILTER`  
> **Phase:** Phase 2 — Week 06 (Narrative Pipeline & Diegetic Text Decay)  
> **Branch:** `feat/week-06`  
> **ADRs Enforced:** `ADR-001`, `ADR-009`, `ADR-013`, `ADR-020`, `ADR-022`, `ADR-029`, `ADR-032`

---

## 1. Objective

Integrate Dialogue Manager `4.2.0` with a custom `640x360` gothic bio-punk balloon (`scenes/ui/dialogue_balloon.tscn`), English-first CSV localization (`dialogue/translations/strings.csv`), and the `DialogueFilter` Autoload that dynamically degrades names and dialogue lines based on irreversible Oblivion and Extraction Band Corruption.

---

## 2. `DialogueFilter` Specification (`src/autoload/dialogue_filter.gd`)

### Public API
- `is_speaker_forgotten(speaker_id: String) -> bool`
- `is_knowledge_degraded() -> bool`
- `filter_speaker_name(speaker_id: String, raw_name: String) -> String`
- `filter_line(raw_text: String, context: Dictionary = {}) -> String`

### Degradation Rules
1. **`[AFFECTION]` Oblivion (ADR-001 / ADR-009):**
   - When the `CoreMemoryData` anchored to `speaker_id` (`is_beloved_anchor == true` for `"beloved"`, or matching `memory_id`) has `is_burned == true`:
     - `is_speaker_forgotten(speaker_id)` returns `true`.
     - `filter_speaker_name()` returns `[color=#a63232]???[/color]`.
     - Direct nominal references in `filter_line()` are replaced with `[color=#a63232]???[/color]`.
2. **`[KNOWLEDGE]` Oblivion (ADR-009):**
   - When any `CoreMemoryData` with `resonance_tag == KNOWLEDGE` has `is_burned == true`, `filter_line()` deterministically replaces long/technical tokens (skipping BBCode tags) with corrupted block glyphs (`░▒▓█`).
3. **4 Extraction Band Corruption Filters (ADR-013 / ADR-032):**
   - Active when `MindViceManager.livello_corruzione >= 35.0` (mild) and intensifies at `>= 65.0` (severe):
     - `BETA_GAMMA` (Telepath): injects dim italic paranoid overlapping whispers.
     - `THETA_DELTA` (Oneirophage): substitutes key words with dream/false-memory rewrites.
     - `POST_MORTEM` (Necromancer): appends funerary echoes and phantom-pain tremors.
     - `LIMBIC_PREVERBAL` (Druid): replaces portions of human speech with primal pre-verbal markers (`[THREAT]`, `[PREY]`, `[FLEE]`, `[BLEED]`).
4. **Strict Gnostic Lexicon (ADR-020):** Zero gamer jargon in any filtered text or localization entry.

---

## 3. Localization (`dialogue/translations/strings.csv`)

- Format: `keys,en,it` (English-first fallback `"en"`).
- Imported by Godot as `.en.translation` and `.it.translation` and registered in `project.godot`.
- Runtime switching via `LocalizationManager.set_locale("en")` / `set_locale("it")` immediately updates `TranslationServer.translate()`.

---

## 4. Custom Dialogue Balloon (`scenes/ui/dialogue_balloon.tscn`)

- Calibrated for `640x360` native viewport: compact lower box (`608x100`), `48x48` portrait frame supporting `face_erasure.gdshader`, BBCode `RichTextLabel`, oxidized brass border (`#8f723d`), obsidian background (`#0b0a10`), full keyboard (`E`/`Enter`/`Space`/`Arrows`) and gamepad (`A`/`D-Pad`) navigation.
