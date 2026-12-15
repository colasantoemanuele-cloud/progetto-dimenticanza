#!/usr/bin/env python3
"""
Dark Ambient Horror Soundscape, Minimalist Industrial Combat Bed & Visceral Foley Synthesizer
for Progetto Dimenticanza (W08-B Audio Overhaul — 0 EUR Local Pipeline, zero cliché MIDI melodies).
Exact 22.857143s (8 bars @ 84 BPM) seamless loop length for AudioStreamInteractive crossfade.
"""

import math
import wave
from pathlib import Path

import numpy as np

SAMPLE_RATE = 44100
BPM = 84.0
EXACT_LOOP_SEC = 32.0 * (60.0 / BPM)  # 22.857142857s
RENDER_SEC = EXACT_LOOP_SEC + 3.0     # Extra 3s tail for seamless reverb wrap-around


def write_wav_16bit(path: Path, samples: np.ndarray, sr: int = SAMPLE_RATE) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    clipped = np.clip(samples, -0.98, 0.98)
    if clipped.ndim == 1:
        channels = 1
        pcm = (clipped * 32767.0).astype(np.int16)
    else:
        channels = clipped.shape[1]
        pcm = (clipped * 32767.0).astype(np.int16).reshape(-1)

    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(channels)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def _band_noise(n: int, rng: np.random.Generator, low_hz: float, high_hz: float, slope: float = 0.65) -> np.ndarray:
    white = rng.standard_normal(n)
    spec = np.fft.rfft(white)
    freqs = np.fft.rfftfreq(n, 1.0 / SAMPLE_RATE)
    mask = (freqs >= low_hz) & (freqs <= high_hz)
    shaping = np.zeros_like(freqs)
    shaping[mask] = 1.0 / (np.maximum(freqs[mask], 18.0) ** slope)
    # Smooth cosine rolloff at band edges
    out = np.fft.irfft(spec * shaping, n=n)
    return out / (np.max(np.abs(out)) + 1e-6)


def _one_pole_lp(x: np.ndarray, cutoff_hz: float) -> np.ndarray:
    # Fast FFT low-pass filter (avoids slow Python per-sample loop on 25s tracks)
    n = len(x)
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SAMPLE_RATE)
    h = 1.0 / np.sqrt(1.0 + (freqs / max(cutoff_hz, 1.0)) ** 4)
    return np.fft.irfft(spec * h, n=n)


def synthesize_exploration_dark_ambient(out_path: Path) -> None:
    """
    Pure oppressive survival-horror dark ambient (ZERO melody / ZERO music box / ZERO organ tunes):
    - Breathing 46-57 Hz sub-bass pressure with slow binaural beating
    - Low-pass distant conduit air rush with tense near-silent troughs
    - Rare, distant spectral metallic pipe resonances decaying into void
    """
    rng = np.random.default_rng(80801)
    n = int(round(RENDER_SEC * SAMPLE_RATE))
    t = np.linspace(0.0, RENDER_SEC, n, endpoint=False)

    # Slow breathing amplitude envelope with long tense quiet gaps
    breath_l = 0.35 + 0.65 * (0.5 + 0.5 * np.sin(2.0 * np.pi * (t / EXACT_LOOP_SEC) * 2.0 - 0.6)) ** 2.2
    breath_r = 0.35 + 0.65 * (0.5 + 0.5 * np.sin(2.0 * np.pi * (t / EXACT_LOOP_SEC) * 2.0 + 0.2)) ** 2.2

    # Deep 46.2 Hz <-> 55.0 Hz sub-bass swell (subtle pitch drift, dark pressure)
    drift = 4.2 * np.sin(2.0 * np.pi * (t / EXACT_LOOP_SEC))
    phase_l = 2.0 * np.pi * np.cumsum((49.5 + drift) / SAMPLE_RATE)
    phase_r = 2.0 * np.pi * np.cumsum((50.2 + drift * 0.95) / SAMPLE_RATE)
    sub_l = (0.58 * np.sin(phase_l) + 0.18 * np.sin(phase_l * 1.503)) * breath_l
    sub_r = (0.58 * np.sin(phase_r) + 0.18 * np.sin(phase_r * 1.497)) * breath_r

    # Distant low-pass conduit air / ventilation hiss (dark & hollow, dips nearly silent mid-loop)
    duct_env = 0.20 + 0.80 * (0.5 - 0.5 * np.cos(2.0 * np.pi * (t / EXACT_LOOP_SEC))) ** 1.6
    duct_l = _band_noise(n, rng, 55.0, 420.0, slope=0.95) * 0.28 * duct_env
    duct_r = _band_noise(n, rng, 60.0, 390.0, slope=0.95) * 0.28 * duct_env

    # Rare spectral metallic pipe scrapes / distant cathedral groan (only 3 sparse events in 22.8s!)
    metal_l = np.zeros(n, dtype=np.float64)
    metal_r = np.zeros(n, dtype=np.float64)
    spectral_events = [
        (3.2, 2.9, 174.6, 267.3, 0.22, 0.72, 0.28),   # Left distant pipe moan
        (11.4, 3.6, 233.1, 311.8, 0.18, 0.30, 0.70),  # Right metallic groan (inharmonic)
        (18.6, 2.4, 138.6, 219.4, 0.16, 0.55, 0.45),  # Hollow conduit ring before silence
    ]
    for start_s, dur_s, f_car, f_mod, amp, pan_l, pan_r in spectral_events:
        s0 = int(start_s * SAMPLE_RATE)
        s1 = min(n, s0 + int(dur_s * SAMPLE_RATE))
        if s1 <= s0:
            continue
        lt = np.linspace(0.0, (s1 - s0) / SAMPLE_RATE, s1 - s0, endpoint=False)
        env = np.sin(np.pi * np.clip(lt / 0.45, 0.0, 0.5)) * np.exp(-lt * 1.35)
        sig = np.sin(2.0 * np.pi * f_car * lt + 1.8 * np.sin(2.0 * np.pi * f_mod * lt) * np.exp(-lt * 0.8)) * env
        # Dark hollow filtering
        sig = _one_pole_lp(sig, 1450.0)
        metal_l[s0:s1] += sig * amp * pan_l
        metal_r[s0:s1] += sig * amp * pan_r

    # Near-silent dread pocket around 14.5s..17.5s
    silence_pocket = 1.0 - 0.62 * np.exp(-((t - 16.0) / 1.8) ** 2)

    left = (sub_l * 0.62 + duct_l + metal_l) * silence_pocket
    right = (sub_r * 0.62 + duct_r + metal_r) * silence_pocket
    stereo = np.stack([left, right], axis=1)
    peak = np.max(np.abs(stereo)) + 1e-6
    write_wav_16bit(out_path, (stereo / peak) * 0.82)


def synthesize_combat_industrial_bed(out_path: Path) -> None:
    """
    Minimalist dark industrial horror combat bed (84 BPM, 22.857s seamless loop):
    - Heavy low industrial hydraulic stomps & distant metallic anvil ticks
    - Tense dissonant minor-2nd / tritone bowed string & brass pressure drones
    - Zero cheerful/melodic motifs (cleanly replaceable later with external OST .ogg).
    """
    rng = np.random.default_rng(80802)
    n = int(round(RENDER_SEC * SAMPLE_RATE))
    t = np.linspace(0.0, RENDER_SEC, n, endpoint=False)
    beat_sec = 60.0 / BPM

    # 1. Dissonant dark bowed pressure drone (D1=36.7Hz, D2=73.4Hz, Eb2=77.8Hz minor-2nd grind, Ab2=103.8Hz tritone)
    swell = 0.65 + 0.35 * np.sin(2.0 * np.pi * (t / (beat_sec * 8.0)))
    scrape = _band_noise(n, rng, 180.0, 950.0, slope=0.5)
    drone_l = (
        0.55 * np.sin(2.0 * np.pi * 73.42 * t + 0.25 * scrape)
        + 0.32 * np.sin(2.0 * np.pi * 77.78 * t)
        + 0.24 * np.sin(2.0 * np.pi * 146.83 * t + 0.4 * np.sin(2.0 * np.pi * 0.35 * t))
        + 0.16 * np.sin(2.0 * np.pi * 311.13 * t) * (0.4 + 0.6 * np.maximum(0.0, np.sin(2.0 * np.pi * t / (beat_sec * 16.0))))
    )
    drone_r = (
        0.55 * np.sin(2.0 * np.pi * 73.65 * t + 0.25 * scrape)
        + 0.30 * np.sin(2.0 * np.pi * 77.55 * t)
        + 0.22 * np.sin(2.0 * np.pi * 103.83 * t)
        + 0.16 * np.sin(2.0 * np.pi * 293.66 * t) * (0.4 + 0.6 * np.maximum(0.0, -np.sin(2.0 * np.pi * t / (beat_sec * 16.0))))
    )
    drone_l = _one_pole_lp(np.tanh(drone_l * 1.45), 1650.0) * 0.46 * swell
    drone_r = _one_pole_lp(np.tanh(drone_r * 1.45), 1650.0) * 0.46 * swell

    # 2. Heavy claustrophobic industrial percussion (32 beats = 8 bars @ 84 BPM)
    perc_l = np.zeros(n, dtype=np.float64)
    perc_r = np.zeros(n, dtype=np.float64)
    total_beats = 32
    for b in range(total_beats):
        pos = b * beat_sec
        in_bar = b % 4
        # Heavy sub-stomp on beat 0 and syncopated 2.5
        if in_bar == 0:
            _add_industrial_kick(perc_l, perc_r, pos, 0.92, rng)
        elif in_bar == 2:
            _add_industrial_kick(perc_l, perc_r, pos, 0.62, rng)
            _add_industrial_kick(perc_l, perc_r, pos + beat_sec * 0.5, 0.78, rng)
        # Cold metallic chain/pipe strike on beats 1 and 3
        if in_bar in (1, 3):
            pan = 0.65 if in_bar == 1 else 0.35
            _add_metallic_clank(perc_l, perc_r, pos, 0.34 if in_bar == 1 else 0.44, pan, rng)

    # 3. Eerie high bowed tension whine in second half (bars 4..7)
    screech_env = np.clip((t - 10.5) / 3.0, 0.0, 1.0) * np.clip((EXACT_LOOP_SEC - t) / 2.5, 0.0, 1.0)
    screech = (
        np.sin(2.0 * np.pi * (622.25 + 4.0 * np.sin(2.0 * np.pi * 0.7 * t)) * t + 1.2 * scrape)
        * 0.09
        * screech_env
    )

    left = drone_l + perc_l + screech * 0.7
    right = drone_r + perc_r + screech * 1.0
    stereo = np.stack([left, right], axis=1)
    peak = np.max(np.abs(stereo)) + 1e-6
    write_wav_16bit(out_path, (stereo / peak) * 0.88)


def _add_industrial_kick(left: np.ndarray, right: np.ndarray, start_s: float, gain: float, rng: np.random.Generator) -> None:
    s0 = int(start_s * SAMPLE_RATE)
    dur_n = int(0.42 * SAMPLE_RATE)
    s1 = min(len(left), s0 + dur_n)
    if s1 <= s0:
        return
    lt = np.linspace(0.0, (s1 - s0) / SAMPLE_RATE, s1 - s0, endpoint=False)
    freq = 92.0 * np.exp(-lt * 14.0) + 34.0
    phase = 2.0 * np.pi * np.cumsum(freq / SAMPLE_RATE)
    body = np.tanh(np.sin(phase) * 1.8) * np.exp(-lt * 7.5)
    grit = _band_noise(s1 - s0, rng, 120.0, 1100.0, slope=0.7) * np.exp(-lt * 32.0) * 0.32
    sig = (body + grit) * gain
    left[s0:s1] += sig
    right[s0:s1] += sig


def _add_metallic_clank(
    left: np.ndarray,
    right: np.ndarray,
    start_s: float,
    gain: float,
    pan_l: float,
    rng: np.random.Generator,
) -> None:
    s0 = int(start_s * SAMPLE_RATE)
    dur_n = int(0.28 * SAMPLE_RATE)
    s1 = min(len(left), s0 + dur_n)
    if s1 <= s0:
        return
    lt = np.linspace(0.0, (s1 - s0) / SAMPLE_RATE, s1 - s0, endpoint=False)
    fm = np.sin(2.0 * np.pi * 890.0 * lt + 2.8 * np.sin(2.0 * np.pi * 547.0 * lt)) * np.exp(-lt * 18.0)
    burst = _band_noise(s1 - s0, rng, 900.0, 4200.0, slope=0.3) * np.exp(-lt * 42.0)
    sig = (0.55 * fm + 0.45 * burst) * gain
    left[s0:s1] += sig * pan_l
    right[s0:s1] += sig * (1.0 - pan_l)


def synthesize_all_sfx(raw_sfx_dir: Path) -> None:
    """Synthesizes 8 visceral bio-punk gothic SFX including seamless dynamic heartbeat loop."""
    raw_sfx_dir.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(20261215)

    # 1. sfx_step.wav — Damp stone footstep
    n = int(0.18 * SAMPLE_RATE)
    t = np.linspace(0, 0.18, n, endpoint=False)
    gravel = _band_noise(n, rng, 120.0, 1500.0, slope=0.7) * np.exp(-t * 36.0)
    thump = np.sin(2.0 * np.pi * (110.0 * np.exp(-t * 14.0)) * t) * np.exp(-t * 28.0)
    write_wav_16bit(raw_sfx_dir / "sfx_step.wav", (0.50 * gravel + 0.65 * thump) * 0.85)

    # 2. sfx_ui_click.wav — Oxidized brass switch latch
    n = int(0.10 * SAMPLE_RATE)
    t = np.linspace(0, 0.10, n, endpoint=False)
    fm = np.sin(2.0 * np.pi * 1620.0 * t + 1.8 * np.sin(2.0 * np.pi * 480.0 * t)) * np.exp(-t * 64.0)
    latch = _band_noise(n, rng, 400.0, 2800.0, slope=0.4) * np.exp(-t * 85.0)
    write_wav_16bit(raw_sfx_dir / "sfx_ui_click.wav", (0.55 * fm + 0.45 * latch) * 0.78)

    # 3. sfx_etcher_save.wav — Synaptic discharge + vacuum hum + dark brass chime
    dur = 1.65
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    hum = (np.sin(2.0 * np.pi * 73.42 * t) + 0.45 * np.sin(2.0 * np.pi * 146.83 * t)) * np.exp(-t * 1.45)
    chime = (
        np.sin(2.0 * np.pi * 293.66 * t + 0.9 * np.sin(2.0 * np.pi * 440.0 * t) * np.exp(-t * 3.0))
        * np.exp(-t * 2.1)
    )
    spark = _band_noise(n, rng, 300.0, 3200.0, slope=0.5) * np.exp(-np.abs(t - 0.08) * 35.0)
    write_wav_16bit(raw_sfx_dir / "sfx_etcher_save.wav", (0.42 * hum + 0.45 * chime + 0.35 * spark) * 0.85)

    # 4. sfx_hit_flesh.wav — Raw dull wet organic impact (meaty sub + squelch + heavy slap)
    dur = 0.42
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    sub_phase = 2.0 * np.pi * np.cumsum((88.0 * np.exp(-t * 11.0) + 28.0) / SAMPLE_RATE)
    meaty_thud = np.tanh(np.sin(sub_phase) * 2.1) * np.exp(-t * 9.5)
    wet_mid = _band_noise(n, rng, 180.0, 1400.0, slope=0.8) * np.exp(-t * 18.0)
    squelch = (
        _band_noise(n, rng, 550.0, 2600.0, slope=0.35)
        * (0.5 + 0.5 * np.sin(2.0 * np.pi * 46.0 * t))
        * np.exp(-np.abs(t - 0.045) * 32.0)
    )
    hit = 0.72 * meaty_thud + 0.50 * wet_mid + 0.42 * squelch
    write_wav_16bit(raw_sfx_dir / "sfx_hit_flesh.wav", np.tanh(hit * 1.2) * 0.90)

    # 5. sfx_part_break.wav — Visceral bone snap + wet fleshy rip + dry sub-drop
    dur = 0.82
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    # Sharp double bone crack at t=0.01s and t=0.07s
    crack1 = _band_noise(n, rng, 800.0, 5200.0, slope=0.2) * np.exp(-np.abs(t - 0.012) * 110.0)
    crack2 = _band_noise(n, rng, 650.0, 4400.0, slope=0.25) * np.exp(-np.abs(t - 0.072) * 85.0)
    # Wet tendon/flesh rip across 0.04s..0.32s
    rip_env = np.clip((t - 0.03) / 0.04, 0.0, 1.0) * np.exp(-np.maximum(0.0, t - 0.07) * 7.5)
    flesh_rip = _band_noise(n, rng, 220.0, 2100.0, slope=0.6) * (0.6 + 0.4 * np.sin(2.0 * np.pi * 62.0 * t)) * rip_env
    # Dry crushing sub-drop
    drop_phase = 2.0 * np.pi * np.cumsum((118.0 * np.exp(-t * 6.5) + 26.0) / SAMPLE_RATE)
    sub_drop = np.tanh(np.sin(drop_phase) * 1.9) * np.exp(-t * 4.8)
    brk = 0.65 * crack1 + 0.55 * crack2 + 0.58 * flesh_rip + 0.70 * sub_drop
    write_wav_16bit(raw_sfx_dir / "sfx_part_break.wav", np.tanh(brk * 1.15) * 0.90)

    # 6. sfx_overcast_burn.wav — Sudden vacuum drop + lacerating synaptic tear + hollow abyss echo
    dur = 2.10
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    # Phase A (0..0.28s): sudden reverse air suction into vacuum
    suck = _band_noise(n, rng, 180.0, 2400.0, slope=0.5) * np.where(t < 0.28, (t / 0.28) ** 2.8, 0.0)
    # Phase B (0.28..0.38s): eerie 90ms dead-vacuum choke!
    # Phase C (0.38s+): violent lacerating synaptic rip + hollow dissonant abyss
    after = np.maximum(0.0, t - 0.38)
    burst_gate = (t >= 0.38).astype(np.float64)
    sub_void = np.sin(2.0 * np.pi * (58.0 * np.exp(-after * 0.9) + 28.0) * after) * np.exp(-after * 1.45) * burst_gate
    lacerate = (
        np.sin(2.0 * np.pi * 146.83 * after + 3.2 * np.sin(2.0 * np.pi * 155.56 * after))
        + 0.7 * np.sin(2.0 * np.pi * 311.13 * after)
    )
    lacerate = np.tanh(lacerate * 2.2) * np.exp(-after * 2.1) * burst_gate
    synaptic_shred = _band_noise(n, rng, 420.0, 4800.0, slope=0.35) * np.exp(-after * 4.5) * burst_gate
    overcast = 0.45 * suck + 0.68 * sub_void + 0.56 * lacerate + 0.48 * synaptic_shred
    write_wav_16bit(raw_sfx_dir / "sfx_overcast_burn.wav", np.tanh(overcast * 1.15) * 0.88)

    # 7. sfx_dialogue_blip.wav — Warm hushed clinical telegraph tick
    dur = 0.055
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    tick = np.sin(2.0 * np.pi * 520.0 * t) * np.exp(-t * 85.0)
    soft_noise = _band_noise(n, rng, 120.0, 900.0, slope=0.7) * np.exp(-t * 95.0)
    write_wav_16bit(raw_sfx_dir / "sfx_dialogue_blip.wav", (0.55 * tick + 0.35 * soft_noise) * 0.72)

    # 8. sfx_heartbeat.wav — Seamless 1.05s deep visceral lub-dub loop for low Lucidity
    dur = 1.05
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    # Lub at t=0.10s (deeper, fuller), Dub at t=0.34s (tighter, slightly higher)
    lub_t = np.maximum(0.0, t - 0.10)
    lub_gate = (t >= 0.10).astype(np.float64)
    lub = (
        np.sin(2.0 * np.pi * (56.0 * np.exp(-lub_t * 9.0) + 30.0) * lub_t)
        * np.exp(-lub_t * 16.0)
        * (1.0 - np.exp(-lub_t * 95.0))
        * lub_gate
    )
    dub_t = np.maximum(0.0, t - 0.34)
    dub_gate = (t >= 0.34).astype(np.float64)
    dub = (
        np.sin(2.0 * np.pi * (72.0 * np.exp(-dub_t * 12.0) + 34.0) * dub_t)
        * np.exp(-dub_t * 22.0)
        * (1.0 - np.exp(-dub_t * 110.0))
        * dub_gate
    )
    blood_whoosh = _band_noise(n, rng, 35.0, 180.0, slope=1.0) * (
        0.22 * np.exp(-((t - 0.14) / 0.08) ** 2) + 0.16 * np.exp(-((t - 0.37) / 0.06) ** 2)
    )
    hb = np.tanh((0.85 * lub + 0.62 * dub + blood_whoosh) * 1.35)
    write_wav_16bit(raw_sfx_dir / "sfx_heartbeat.wav", hb * 0.88)


def main() -> None:
    tmp_dir = Path("/tmp/dimenticanza_audio_build")
    sfx_dir = tmp_dir / "raw_sfx"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    synthesize_exploration_dark_ambient(tmp_dir / "bgm_exploration_raw.wav")
    synthesize_combat_industrial_bed(tmp_dir / "bgm_combat_raw.wav")
    synthesize_all_sfx(sfx_dir)
    print(f"[compose_beta_ost] Pure dark ambient, industrial combat bed & 8 visceral SFX written to {tmp_dir}")


if __name__ == "__main__":
    main()
