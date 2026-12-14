# SPEC_MIND_VICE.md — Week 03: The Mind Vice, Single-Band Surgical Extraction & 99% Rule

> **Spec ID:** `SPEC-W03-MIND-VICE`  
> **Phase:** Phase 1 — Week 03 (Core Horror Mechanics)  
> **Branch:** `feat/week-03`  
> **ADRs Enforced:** `ADR-001`, `ADR-003`, `ADR-004`, `ADR-011`, `ADR-013`, `ADR-032`

---

## 1. Objective

Implement the dual horror spiral (**Oblivion vs. Corruption**) via `MindViceManager`, the pure domain rules of `ExtractionSystem` (99% Exo-Memory Rule & Single-Band Surgical Matrix + Intact Brain Rule), and the crisp `640x360` graybox UI widget `scenes/ui/mind_vice_bar.tscn`.

---

## 2. The Mind Vice Formula (`src/autoload/mind_vice_manager.gd`)

A single normalized `0.0`–`100.0` bar compressed from both sides:

```text
[ CORRUPTION + DISSOCIATION |  CURRENT LUCIDITY  | STRESS | VOID (OBLIVION) ]
  ---- advances from LEFT ->    <- living space ->         <- permanent RIGHT
```

### State Variables
- `cap_dimenticanza: float` (`0.0`–`100.0`): Permanent Oblivion advancing from the right (**ADR-001**). Strictly monotonic increasing — setter and `add_forgetfulness()` reject or ignore any reduction. Only `reset_for_new_run()` resets it for a new playthrough. Reaching `100.0` emits `empty_shell_reached`.
- `livello_corruzione: float` (`0.0`–`100.0`): Reversible only via expensive purges (`purge_corruption()`). Never affects `cap_dimenticanza`.
- `dissociazione_somatica: float` (`0.0`–`100.0`): Added by SNP cybernetic implants (`add_somatic_dissociation()`).
- `stress_sinaptico: float` (`0.0`–`100.0`): Temporary pressure inside the living band; recoverable via Mnemonic Etchers/rest/consumables (`recover_synaptic_stress()`).

### Equations
- `left_pressure = clampf(livello_corruzione + dissociazione_somatica, 0.0, 100.0 - cap_dimenticanza)`
- `lucidity = clampf(100.0 - cap_dimenticanza - left_pressure - stress_sinaptico, 0.0, 100.0)`

### Thresholds (`enum ThresholdState`)
| Threshold | Lucidity Range | `is_ui_lying()` | Gameplay Effect |
| :--- | :---: | :---: | :--- |
| `LUCID` | `61.0` – `100.0` | `false` | Clear UI and honest enemy intents. |
| `CRACKED` | `31.0` – `60.0` | `false` | Audio/visual disturbance, higher buffer friction. |
| `FRACTURED` | `> 0.0` – `30.0` | `true` | Lying UI bars and falsified enemy telegraphed intents. |
| `COLLAPSE` | `0.0` | `true` | 1-turn Breakdown Episode (`collapse_triggered`). |

### Signals
- `mind_vice_updated(left_pressure: float, lucidity: float, forgetfulness: float, threshold: ThresholdState)`
- `threshold_changed(old_state: ThresholdState, new_state: ThresholdState)`
- `collapse_triggered()`
- `empty_shell_reached()`

---

## 3. Extraction & 99% Exo-Memory Rule (`src/systems/extraction_system.gd`)

### 3.1 99% Exo-Memory Rule (ADR-003)
`ExtractionSystem.calculate_cast_cost(total_cost: float, available_exo: float) -> Dictionary`:
- Returns `{ "exo_used": float, "personal_required": float, "max_exo_allowed": float }`.
- When `total_cost <= 0.0`: all fields return `0.0`.
- When `total_cost > 0.0`:
  - `min_personal = maxf(1.0, total_cost * 0.01)`
  - `max_exo_allowed = maxf(0.0, minf(total_cost * 0.99, total_cost - min_personal))`
  - `exo_used = clampf(maxf(0.0, available_exo), 0.0, max_exo_allowed)`
  - `personal_required = maxf(min_personal, total_cost - exo_used)`
- Guarantee: `exo_used <= total_cost * 0.99` and `personal_required >= max(1.0, total_cost * 0.01)` (never 100% exo-funded).

### 3.2 Single-Band Surgical Matrix & Intact Brain Rule (ADR-011, ADR-032)
`ExtractionSystem.can_extract_from(band, target_state, brain_intact) -> Dictionary` (`{ "allowed": bool, "reason": String }`):

| Band \ Target | `AWAKE_HUMAN` | `SLEEPING_OR_COMA_HUMAN` | `FRESH_CORPSE` | `ANIMAL` | `AUTOMATON_NON_SENTIENT` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `NONE` (*The Shell*) | `false` | `false` | `false` | `false` | `false` |
| `BETA_GAMMA` (Telepath) | **`true`** | `false` | `false` | `false` | `false` |
| `THETA_DELTA` (Oneirophage) | `false` | **`true`** | `false` | `false` | `false` |
| `POST_MORTEM` (Necromancer) | `false` | `false` | **`true`** | `false` | `false` |
| `LIMBIC_PREVERBAL` (Druid) | `false` | `false` | `false` | **`true`** | `false` |

- If `brain_intact == false`, **EVERY** cell evaluates to `false` (`reason = "BRAIN_DESTROYED_OR_INCINERATED"`).

---

## 4. UI Widget (`scenes/ui/mind_vice_bar.tscn` + `src/ui/mind_vice_bar.gd`)

- Pixel-crisp graybox bar sized for `640x360` (`280x22` px minimum).
- Three visual regions: Left crimson/dark-violet (`Corruption + Dissociation`), Center warm amber/ivory (`Lucidity`), Right obsidian black (`Oblivion / Void`), plus crisp state label (`LUCID`, `CRACKED`, `FRACTURED`, `COLLAPSE`).
- Subscribes automatically to `MindViceManager.mind_vice_updated` in `_ready()`.
