# SPEC_VERTICAL_SLICE.md — Week 08 / W08-C: Environmental Horror, 3-Tier Interactables & Combat Polish

> **Spec ID:** `SPEC-W08C-VERTICAL-SLICE`  
> **Phase:** Phase 2 — Week 08-C (Rich Bio-Punk Gothic Rooms, 3-Tier WorldInteractable Engine, 6-Limb Combat & VFX)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-009`, `ADR-010`, `ADR-011`, `ADR-013`, `ADR-015`, `ADR-016`, `ADR-017`, `ADR-022`, `ADR-023`, `ADR-027 (v2)`, `ADR-028`, `ADR-029`, `ADR-030`

---

## 1. Objective

Elevate the playable Vertical Slice (`res://scenes/vertical_slice/vs_hub_refuge.tscn` -> `res://scenes/vertical_slice/vs_sector1_corridor.tscn` -> `res://scenes/combat/combat_scene.tscn`) with rich bio-punk gothic room architecture, a data-driven 3-tier exploration interaction engine (`GOOD`, `NEUTRAL`, `BAD`), and complete W08-C combat depth:

1. **Rich Gothic Bio-Punk Architecture (End of Empty Rooms & Repeated Floor):**
   - Upgraded `assets/art/tiles/sector1_tileset.png` (+ `_n.png`, `256x128`, 40-color Master Palette) cleanly separating:
     - **Perimeter gothic walls** (stone arches, oxidized brass pipes, organic cables, cracks, alcoves)
     - **8 distinct non-repeating floor variants** (cracked flagstones, iron grates, dark ichor puddles, dried blood, floor cables, stone rubble, brass trim, damp moss/spores) composed tile-by-tile rather than stretching a single repeated sheet.
   - Recessed **steel-and-stone gothic arched portals** with filtering doorway light replacing flat colored rectangles.
   - Dedicated bio-punk horror prop sprites (`assets/art/props/sector1_props.png` + `_n.png`) with `StaticBody2D` collision shapes and `LightOccluder2D` shadow casters: rusted operating table, cracked glass specimen vat, hanging chains, medical supply crate, flickering gaslamp stands, slumped corpse against the wall, fingernail stone graffiti, sealed clinical reliquary, pulsing mycopathy serum growth, and Elena's side table with personal locket.
   - Preserves W08-B readable lighting invariants (`CanvasModulate.color.v >= 0.25`, every `PointLight2D.height > 0.0`, personal Player lantern, Zero-HUD default exploration with `StatusMenu` on `Tab`/`Esc`).

2. **Data-Driven 3-Tier `WorldInteractable` Engine:**
   - Resource schema: `src/data/interactable_data.gd` (`class_name InteractableData extends Resource`)
   - World node: `src/exploration/world_interactable.gd` (`class_name WorldInteractable extends Area2D`)
   - Enum `InteractionOutcomeType`: `GOOD_MINOR`, `GOOD_MAJOR`, `NEUTRAL`, `BAD_IMMEDIATE`, `BAD_DELAYED`.
   - Supported fields: `interactable_id`, `title_key`, `inspect_text_key`, `locked_text_key`, `consumed_text_key`, `outcome_type`, `required_flag: StringName`, `sets_flag: StringName`, `grants_obols: int`, `grants_item_id: StringName`, `grants_memory_tag: int`, `grants_experience_amount: int`, `damage_hp: int`, `corruption_delta: float`, `status_effect: StringName`, `delayed_npc_hostility_flag: StringName`, `one_shot: bool`.
   - **6 Distinct Vertical Slice Interactables (Refuge & Sector 1 Corridor):**
     1. **Good Minor (Refuge):** *Pried Surgical Kit* (`refuge_surgical_kit`) -> lore text + `1x Field Bandage` & `+6 Obols`.
     2. **Good Major — 2-Step Chain (Corridor -> Refuge):**
        - Step 1 (Corridor): *Slumped Corpse — Jammed Brass Valve Key* (`corridor_corpse_key`) -> extracts brass key and sets `has_brass_reliquary_key = true`.
        - Step 2 (Refuge): *Sealed Clinical Reliquary* (`refuge_sealed_reliquary`, `required_flag = &"has_brass_reliquary_key"`) -> unlocks deep lore secret + `+25 Obols` + permanent `[KNOWLEDGE]` resonance bonus (`+18` buffer) + sets `reliquary_unlocked = true`.
     3. **Neutral (Refuge):** *Clouded Glass Condenser* (`refuge_condenser`) -> visceral atmospheric description, zero gain or harm.
     4. **Neutral (Corridor):** *Fingernail-Scratched Stone* (`corridor_graffiti`) -> unsettling lore detail etched into masonry.
     5. **Bad Immediate (Corridor):** *Pulsing Mycopathy Vial* (`corridor_myco_vial`) -> touching/opening deals `12 HP` trauma + `+10.0` Corruption + `bleed` status flag.
     6. **Bad Delayed (Refuge):** *Elena's Personal Locket* (`refuge_elena_locket`) -> prying into it despite warning silently sets `elena_trust_broken = true`, shifting Elena's future dialogue in `dialogue/vs_beloved_test.dialogue` to a cold, suspicious, hostile reaction.

3. **W08-C Combat Arena & Audio Additions:**
   - Full `SPEC_COMBAT.md` W08-C implementation (6-limb rig with protected tail & realistic dark-crimson gore stumps, Hit/Miss accuracy + lethal decapitation + `ENEMY_INCAPACITATED` final choice, Extractor requirements banner, separated `DIST: | MIND:` top bar, `CombatVFXController`).
   - New foley SFX: `assets/audio/sfx/sfx_miss.wav` registered in `AudioManager` and logged in `LEGAL_AI_ASSET_LOG.csv`.

---

## 2. Automated Acceptance Criteria (`tests/`)

- `test_combat_ap.gd`, `test_combat_loop.gd`, `test_vertical_slice.gd`, `test_pipeline_audio_shaders.gd` verify:
  1. 6 independent anatomical slots (`LEFT_ARM` does not destroy `RIGHT_ARM`; `LEFT_LEG` does not destroy `RIGHT_LEG` or affect tail layer).
  2. Deterministic accuracy & miss (seeded RNG): standing `HEAD` shot has low probability and misses on high rolls; severing both legs applies `PRONE` and boosts `HEAD` hit rate; enemy attacks can miss; `is_sure_hit` actions always hit.
  3. Lethal decapitation kills immediately and blocks Extraction; severing both arms triggers `ENEMY_INCAPACITATED` enabling `[FINISH OFF]` or `[LEAVE IT]`.
  4. `WorldInteractable`: all 5 `InteractionOutcomeType` values (`GOOD_MINOR`, 2-step `GOOD_MAJOR`, `NEUTRAL`, `BAD_IMMEDIATE`, `BAD_DELAYED` setting `elena_trust_broken`).
  5. Combat UI top bar cleanly separates `DIST:` and `MIND:`, Extractor Banner exposes band + requirements, and `CombatVFXController` handles all actions with zero leaks.
  6. All W08-B lighting, Zero-HUD, StatusMenu, audio, shader, and `LEGAL_AI_ASSET_LOG.csv` invariants remain green (`100% PASS`, `0 SCRIPT ERROR`, `0` orphan nodes).
