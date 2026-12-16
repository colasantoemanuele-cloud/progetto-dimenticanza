---
trigger: always_on
---
# Antigravity Permanent Rules — *Progetto Dimenticanza*

> **Authority:** Binding anti-hallucination and scope-protection rules derived from `docs/BIBLE_v1.1.md` (Single Source of Truth). Every AI agent operating in this repository MUST obey these rules without exception.

---

## 1. Spec-Driven Development (Spec-First Mandatory)

1. **No Code Without Spec:** Never write or modify any gameplay `.gd` script, `.tscn` scene, `.tres` resource schema, or `.gdshader` shader until a corresponding formal specification exists in `docs/specs/SPEC_*.md` and matches the current approved roadmap week.
2. **Scope Fence:** Never implement mechanics belonging to future weeks without explicit Creative Director approval (`Go/No-Go` gate).
3. **Bible Supremacy:** In case of ambiguity, `docs/BIBLE_v1.1.md` and the 32 ADRs in `AGENTS.md` override any assumption. If a contradiction is discovered, stop and ask the Creative Director.

---

## 2. Inviolable Game Design Guardrails (Anti-Hallucination)

1. **Strict Solo Combat (ADR-023, ADR-025):**
   - NEVER add combat companions, party members, summoned allies, or AI-controlled squad units.
   - The protagonist fights **100% alone**.
   - **Klotho (infant)** carried in the protective sling from the end of Act II is **never** a combat unit (only audio/visual/narrative reactivity).
2. **Zero XP / Zero Traditional Leveling (ADR-029):**
   - NEVER introduce Experience Points (XP), character levels, level-up screens, or enemy grind loops.
   - Progression is **100% diegetic** (SNP cybernetic implants, weapons, relics, awakened Kinesis within the SNC limit).
3. **SNC & Extraction Hard Limits (ADR-003, ADR-004, ADR-006, Phase 2.5 Content Lock):**
   - Mortal SNC limit: **max 1 Extraction Path (Single-Band Surgical-Organic Tuning)** + **1 chosen Macro-Kinesis School** (5-move final build: 3 Base + 1 Extraction Path + 1 Specialization Signature & Passive; `CATALOG_KINESIS.md`).
   - **Zero Telomeres / Mandatory Personal Cost:** Standard Kinesis cast burns `1 Operational Memory + 1 matching Exo-Memory` (or `1–2 Operational Memories` for Inextractor); Exo-Memories alone can NEVER pay 100% of a cast without personal memory or False Self assimilation (`CATALOG_MEMORIES_ORIGINS.md`).
   - **NEVER** add playable Technopaths or Psychometrists (no "clean" or infinite extraction sources), and **NEVER** add a Crafting system (`CATALOG_ITEMS_WEAPONS.md`).
   - **Inestrattore (*Il Paziente Zero*)** is physically barred from Extraction Tuning and cannot create Parasite Memories (can cast Kinesis purely via Operational Memories and supports a 0-Graft Pure Human Run alongside all 5 Origins).
   - **6 Playable Macro-Schools & 6 Tags (Phase 2.5 Content Lock):** `BIOKINESIS [AFFECTION]`, `ATMOKINESIS [PASSION]`, `SPACEKINESIS [SPACE]`, `CHRONOKINESIS [TIME]`, `MATERIOKINESIS [KNOWLEDGE]`, `VOIDKINESIS [VOID]`. (The Eye retains exclusive meta-timeline Chronokinesis authority.)
4. **Irreversible Oblivion & No Free Sanity Anchors (ADR-001, ADR-030):**
   - Core Memory sacrifice (`cap_dimenticanza` / Oblivion) is **permanent and irreversible**.
   - NEVER add free NPC sanity heals or free Lucidità anchors at the Refuge.
   - NEVER turn the game into a roguelike that resets memories on death, nor add invisible random encounters or empty open-world filler (enemies are visible on the map).

---

## 3. Narrative Tone, Terminology & English-First Rules (ADR-020, ADR-021, ADR-022)

1. **Zero Gamer Jargon in Diegetic Text:**
   - The meta-horror tone is strictly **gnostic, clinical, and unsettling** — NEVER parody or fourth-wall video-game slang.
   - **FORBIDDEN** in in-game dialogues, UI lore strings, letters, and meta-files: *"game", "video game", "player", "NPC", "save file", "save slot", "reload", "level", "XP", "HP", "MP", "party", "boss", "glitch", "developer", "code", "bug", "server crash"*.
   - **REQUIRED** diegetic vocabulary:
     - The simulated reality → **La Tela / The Loom**
     - Save states / timeline scars → **Le Incisioni / The Etchings**
     - The human behind the screen → **L'Osservatore / The Observer**
     - Currency → **Oboli / Obols**
     - Triad names (Greek transliteration, never Latinized): **Atropos** (she/her), **Lakhesis** (he/him), **Klotho** (they/them).
2. **English-First Architecture:**
   - All code identifiers, file paths, class names, signals, resource IDs, and translation keys MUST be written in **English**.
   - All player-facing text MUST go through Godot localization keys (`.csv`/`.po`) and `Dialogue Manager`, never hardcoded inline in scripts.

---

## 4. Meta-Horror File Safety Sandbox (Steam-Safe Mandate)

1. **Strict `user://` Boundary:**
   - All persistent saves (`user://saves/`), meta-telemetry (`user://eye_telemetry.dat`), meta-ending lock files (`user://cella_cronostasi.eye`, `user://true_vacuum.state`), and *Beyond the Loom* (*Oltre la Tela*) output artifacts MUST operate **exclusively** inside Godot's `user://` sandbox (or an explicitly authorized game-local directory).
   - **NEVER** read, write, modify, or delete OS system files, Windows Registry, `~/.bashrc`, user Desktop/Documents outside sanctioned scope, or executable binaries.
   - **NEVER** make unauthorized network calls or telemetry uploads.

---

## 5. Mandatory Verification & Legal Compliance

1. **GUT Headless Regression Gate:**
   - Before closing ANY task or committing code changes, run the full headless GUT test suite:
     ```bash
     ~/.local/bin/godot --headless --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json
     ```
   - Required result: **100% PASS, 0 `SCRIPT ERROR`, 0 critical warnings**. Failing tests block task completion.
2. **AI Asset Provenance Log:**
   - Every AI-generated or AI-assisted art, audio, or text asset added to the repository MUST be logged immediately in `LEGAL_AI_ASSET_LOG.csv` with verified commercial rights and Steam disclosure tier.
