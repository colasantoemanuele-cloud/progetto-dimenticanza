# SPEC_VERTICAL_SLICE.md — Week 08: Playable 10-Minute Vertical Slice (Critical Production Gate)

> **Spec ID:** `SPEC-W08-VERTICAL-SLICE`  
> **Phase:** Phase 2 — Week 08 (Vertical Slice Integration & Emotional Proof)  
> **Branch:** `feat/week-08`  
> **ADRs Enforced:** `ADR-001`, `ADR-009`, `ADR-011`, `ADR-013`, `ADR-015`, `ADR-016`, `ADR-017`, `ADR-022`, `ADR-023`, `ADR-027`, `ADR-028`, `ADR-029`, `ADR-030`

---

## 1. Objective

Deliver an atmospheric, cohesive, standalone playable Vertical Slice (`application/run/main_scene = "res://scenes/vertical_slice/vs_hub_refuge.tscn"`) demonstrating the entire core emotional and systemic loop of *Progetto Dimenticanza* at `640x360` native crisp pixel art (`2x` `1280x720` playtest window):

1. **The Refuge (`scenes/vertical_slice/vs_hub_refuge.tscn`):**
   - Bio-punk gothic room with `CanvasTexture` (diffuse + Sobel normal map), `CanvasModulate` (`#1d1b29`), flickering amber gaslamp `PointLight2D` (`shadow_enabled = true`) + `LightOccluder2D` pillars, drifting dust `GPUParticles2D`, `WorldEnvironment` subtle glow, and `mind_vice_glitch.gdshader` screen overlay.
   - Interactive Beloved NPC (**Elena**) using `dialogue/vs_beloved_test.dialogue` on `scenes/ui/dialogue_balloon.tscn` with `portrait_beloved.png` + `face_erasure.gdshader`. Zero free Lucidity recovery (ADR-030).
2. **Sector 1 Conduit (`scenes/vertical_slice/vs_sector1_corridor.tscn`):**
   - Atmospheric conduit corridor with amber + bioluminescent mycopathy green `PointLight2D`s, `LightOccluder2D` shadows, `fog_drift.gdshader` miasma, spore `GPUParticles2D`, and synchronized 84 BPM `exploration` music via `AudioManager`.
   - Contains 1 `MnemonicEtcher` (`mnemonic_etcher.png` + `_n.png` + pulsing amber light + `sfx_etcher_save.wav`) and 1 visible patrolling `MapEnemy` (`rat_mutant_map.png` + `_n.png` -> `data/enemies/test_rat_mutant.tres`).
3. **Frontal Anatomical Combat (`scenes/combat/combat_scene.tscn`):**
   - Renders `rat_mutant_combat.png` + `_n.png`, transitions `AudioManager` seamlessly to `combat` (`AudioStreamInteractive` 0.8s crossfade), plays layered SFX on strikes/breaks/Overcast, and allows the player to sacrifice `data/memories/vs_beloved_memory.tres` in **Resonant Overcast (`0 AP`)** with Hematokinesis (`[AFFECTION]`).
4. **Emotional Payoff on Return to Refuge:**
   - Returning to `vs_hub_refuge.tscn` after burning `vs_beloved_memory.tres` triggers irreversible asymmetry: Elena's name is `[color=#a63232]???[/color]`, her `48x48` portrait is eroded by `face_erasure.gdshader` (`erasure_amount = 1.0`), `cap_dimenticanza` remains permanently elevated, and her dialogue reflects heartbreak while the protagonist fails to recognize her.

---

## 2. Automated Acceptance Criteria (`tests/integration/test_vertical_slice.gd`)

- End-to-end headless run covering Refuge (before Overcast) → Sector 1 Corridor → Mnemonic Etcher save (`user://test_tmp/`) → Combat (`combat` audio state) → Overcast burning `vs_beloved_memory.tres` → Victory (`exploration` audio state) → Return to Refuge (`is_speaker_forgotten("beloved") == true`, `???` speaker name, `erasure_amount > 0.8`, irreversible `cap_dimenticanza`).
- Full GUT regression suite (W01–W08) passes `100%`, `0 SCRIPT ERROR`, `0` orphan nodes, `0` critical warnings.
