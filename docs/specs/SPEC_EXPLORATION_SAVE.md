# SPEC_EXPLORATION_SAVE.md — Week 05: Top-Down 2D Exploration, Visible Enemies & Dual-Layer Mnemonic Etchers

> **Spec ID:** `SPEC-W05-EXPLORATION-SAVE`  
> **Phase:** Phase 2 — Week 05 (Exploration Loop & Dual-Layer Persistence)  
> **Branch:** `feat/week-05`  
> **ADRs Enforced:** `ADR-001`, `ADR-002`, `ADR-013`, `ADR-015`, `ADR-028`, `ADR-029`, `ADR-030`

---

## 1. Objective

Implement crisp `640x360` 8-direction Top-Down 2D exploration (`PlayerController`), visible patrolling enemies (`MapEnemy`), diegetic save chairs (`MnemonicEtcher`), dual-layer `user://` persistence (`MetaSaveManager`), full keyboard + Steam Deck/gamepad `InputMap`, and a leak-free map ↔ combat transition in `scenes/sectors/graybox_room.tscn`.

---

## 2. Input Map Specification (`project.godot`)

| Action | Keyboard Bindings | Gamepad / Steam Deck Bindings |
| :--- | :--- | :--- |
| `move_up` | `W`, `Up` | `D-Pad Up`, `Left Stick -Y` |
| `move_down` | `S`, `Down` | `D-Pad Down`, `Left Stick +Y` |
| `move_left` | `A`, `Left` | `D-Pad Left`, `Left Stick -X` |
| `move_right` | `D`, `Right` | `D-Pad Right`, `Left Stick +X` |
| `interact` | `E`, `Enter`, `Space` | `Joy Button A (0)` |
| `cancel` | `Escape` | `Joy Button B (1)` |

---

## 3. Dual-Layer Persistence (`src/autoload/meta_save_manager.gd`)

Strictly confined to `user://` (Steam-Safe Mandate). Any non-`user://` path override is rejected.

### Layer 1 — Diegetic Mnemonic Etcher Saves (`user://saves/slot_X.json`)
Persists:
- `GameState` (`obols`, `experience_buffer`, `exo_memories`, `extraction_band`, `core_memories` burned state, `klotho_carried`, `narrative_flags`)
- `MindViceManager` (`cap_dimenticanza` monotonic, `livello_corruzione`, `dissociazione_somatica`, `stress_sinaptico`)
- Exploration snapshot (`scene_path`, `player_position`, `defeated_enemies`, `unlocked_etchers`)

### Layer 2 — Persistent Eye Telemetry (`user://eye_telemetry.dat`)
Independent file that survives save deletion and reloads (ADR-028):
- `total_saves: int`
- `total_reloads: int`
- `total_deaths: int`
- `unclean_shutdowns: int` (incremented on boot if `session_active == true` from an `Alt+F4`/crash; cleared cleanly on `NOTIFICATION_WM_CLOSE_REQUEST`)
- `false_vacuum_instability: float`
- `session_active: bool`

Signals: `game_saved(slot_id, file_path)`, `game_loaded(slot_id, data)`, `eye_telemetry_updated(telemetry)`.

---

## 4. Exploration Entities (`src/exploration/`)

1. **`PlayerController`** (`CharacterBody2D`): 8-direction normalized movement at `95.0 px/s`, `set_movement_enabled(bool)`, interaction radius via `Area2D`, emits `interacted_with(target)` and `step_taken()`.
2. **`MapEnemy`** (`CharacterBody2D`): visible patrolling enemy (ADR-029 — zero invisible random encounters), `patrol_points`, vision cone (`vision_range`, `vision_angle_deg`), `enemy_data: EnemyData`, emits `encounter_triggered(enemy_id, enemy_data)`.
3. **`MnemonicEtcher`** (`Area2D`): unlockable clinical chair (ADR-028) that saves via `MetaSaveManager` and recovers **ONLY** `stress_sinaptico` (NEVER reduces `cap_dimenticanza` or `livello_corruzione`).

---

## 5. Map ↔ Combat Transition (`scenes/sectors/graybox_room.tscn`)

- Encounters pause player/enemy map movement and mount `scenes/combat/combat_scene.tscn` inside an overlay `CanvasLayer`.
- On `combat_ended`: overlay is freed (`queue_free()`), exploration resumes cleanly without memory/orphan leaks, and defeated enemies are deactivated and recorded in `MetaSaveManager`.
