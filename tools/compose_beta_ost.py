#!/usr/bin/env python3
"""
2-Layer Generative Dark Ambient Horror Soundscape, Minimalist Industrial Combat Bed,
10 Non-Repetitive Exploration Ambient Cues & Visceral Foley Synthesizer for Progetto Dimenticanza (W08-D).
0 EUR Local DSP + FFmpeg Pipeline — zero cliché melodies, zero ear fatigue.
"""

import wave
from pathlib import Path
import numpy as np

SAMPLE_RATE = 44100
BPM = 84.0
EXACT_LOOP_SEC = 32.0 * (60.0 / BPM)  # 22.857142857s seamless loop for AudioStreamInteractive
RENDER_SEC = EXACT_LOOP_SEC + 3.0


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
    out = np.fft.irfft(spec * shaping, n=n)
    return out / (np.max(np.abs(out)) + 1e-6)


def _one_pole_lp(x: np.ndarray, cutoff_hz: float) -> np.ndarray:
    n = len(x)
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SAMPLE_RATE)
    h = 1.0 / np.sqrt(1.0 + (freqs / max(cutoff_hz, 1.0)) ** 4)
    return np.fft.irfft(spec * h, n=n)


def synthesize_exploration_sub_ambient_bed(out_path: Path) -> None:
    """
    Layer 1 (W08-D): Ultra-subtle desolate sub-ambient bed (38-54 Hz slow breathing drone
    + cold low-pass cavern air draft). Zero melody, zero rhythm, zero recognizable event spikes
    so Layer 2 randomized ambient cues carry all atmospheric variation without loop fatigue.
    """
    rng = np.random.default_rng(80841)
    n = int(round(RENDER_SEC * SAMPLE_RATE))
    t = np.linspace(0.0, RENDER_SEC, n, endpoint=False)

    # Very slow, barely perceptible tidal breath across the full 22.85s span
    breath_l = 0.52 + 0.48 * (0.5 + 0.5 * np.sin(2.0 * np.pi * (t / EXACT_LOOP_SEC) - 0.4))
    breath_r = 0.52 + 0.48 * (0.5 + 0.5 * np.sin(2.0 * np.pi * (t / EXACT_LOOP_SEC) + 0.5))

    # Deep 39..53 Hz desolate subterranean sub-drone
    drift = 3.6 * np.sin(2.0 * np.pi * (t / EXACT_LOOP_SEC))
    ph_l = 2.0 * np.pi * np.cumsum((44.0 + drift) / SAMPLE_RATE)
    ph_r = 2.0 * np.pi * np.cumsum((44.6 + drift * 0.92) / SAMPLE_RATE)
    sub_l = (0.68 * np.sin(ph_l) + 0.14 * np.sin(ph_l * 1.498)) * breath_l
    sub_r = (0.68 * np.sin(ph_r) + 0.14 * np.sin(ph_r * 1.502)) * breath_r

    # Cold distant cavernous air draft (strictly low-pass filtered, featureless & lonely)
    air_l = _band_noise(n, rng, 42.0, 260.0, slope=1.2) * 0.24
    air_r = _band_noise(n, rng, 46.0, 240.0, slope=1.2) * 0.24

    left = _one_pole_lp(sub_l * 0.65 + air_l, 340.0)
    right = _one_pole_lp(sub_r * 0.65 + air_r, 340.0)
    stereo = np.stack([left, right], axis=1)
    peak = np.max(np.abs(stereo)) + 1e-6
    write_wav_16bit(out_path, (stereo / peak) * 0.72)


def synthesize_combat_industrial_bed(out_path: Path) -> None:
    """
    Oppressive dark industrial combat bed (84 BPM, 22.857s seamless loop — W08-D extra dark):
    Heavy subterranean hydraulic impacts, dissonant minor-2nd & tritone pressure drones,
    zero cheerful or melodic hooks.
    """
    rng = np.random.default_rng(80842)
    n = int(round(RENDER_SEC * SAMPLE_RATE))
    t = np.linspace(0.0, RENDER_SEC, n, endpoint=False)
    beat_sec = 60.0 / BPM

    swell = 0.62 + 0.38 * np.sin(2.0 * np.pi * (t / (beat_sec * 8.0)))
    scrape = _band_noise(n, rng, 120.0, 720.0, slope=0.65)
    drone_l = (
        0.62 * np.sin(2.0 * np.pi * 65.41 * t + 0.28 * scrape)      # C2
        + 0.36 * np.sin(2.0 * np.pi * 69.30 * t)                    # Db2 minor-2nd grind
        + 0.24 * np.sin(2.0 * np.pi * 92.50 * t)                    # Gb2 tritone dread
    )
    drone_r = (
        0.62 * np.sin(2.0 * np.pi * 65.65 * t + 0.28 * scrape)
        + 0.34 * np.sin(2.0 * np.pi * 69.05 * t)
        + 0.22 * np.sin(2.0 * np.pi * 130.81 * t + 0.35 * np.sin(2.0 * np.pi * 0.32 * t))
    )
    drone_l = _one_pole_lp(np.tanh(drone_l * 1.55), 1100.0) * 0.50 * swell
    drone_r = _one_pole_lp(np.tanh(drone_r * 1.55), 1100.0) * 0.50 * swell

    perc_l = np.zeros(n, dtype=np.float64)
    perc_r = np.zeros(n, dtype=np.float64)
    for b in range(32):
        pos = b * beat_sec
        in_bar = b % 4
        if in_bar == 0:
            _add_industrial_kick(perc_l, perc_r, pos, 0.94, rng)
        elif in_bar == 2:
            _add_industrial_kick(perc_l, perc_r, pos, 0.58, rng)
            _add_industrial_kick(perc_l, perc_r, pos + beat_sec * 0.5, 0.80, rng)
        if in_bar in (1, 3):
            pan = 0.68 if in_bar == 1 else 0.32
            _add_metallic_clank(perc_l, perc_r, pos, 0.32 if in_bar == 1 else 0.42, pan, rng)

    left = drone_l + perc_l
    right = drone_r + perc_r
    stereo = np.stack([left, right], axis=1)
    peak = np.max(np.abs(stereo)) + 1e-6
    write_wav_16bit(out_path, (stereo / peak) * 0.88)


def _add_industrial_kick(left: np.ndarray, right: np.ndarray, start_s: float, gain: float, rng: np.random.Generator) -> None:
    s0 = int(start_s * SAMPLE_RATE)
    dur_n = int(0.45 * SAMPLE_RATE)
    s1 = min(len(left), s0 + dur_n)
    if s1 <= s0:
        return
    lt = np.linspace(0.0, (s1 - s0) / SAMPLE_RATE, s1 - s0, endpoint=False)
    freq = 86.0 * np.exp(-lt * 13.0) + 30.0
    phase = 2.0 * np.pi * np.cumsum(freq / SAMPLE_RATE)
    body = np.tanh(np.sin(phase) * 1.95) * np.exp(-lt * 7.2)
    grit = _band_noise(s1 - s0, rng, 100.0, 880.0, slope=0.75) * np.exp(-lt * 30.0) * 0.28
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
    fm = np.sin(2.0 * np.pi * 640.0 * lt + 3.1 * np.sin(2.0 * np.pi * 419.0 * lt)) * np.exp(-lt * 17.0)
    burst = _band_noise(s1 - s0, rng, 600.0, 2800.0, slope=0.45) * np.exp(-lt * 40.0)
    sig = (0.55 * fm + 0.45 * burst) * gain
    left[s0:s1] += sig * pan_l
    right[s0:s1] += sig * (1.0 - pan_l)


def synthesize_ambient_cue_pool(raw_amb_dir: Path) -> None:
    """
    Layer 2 (W08-D): 10 radically distinct desolate & anxiety-inducing ambient cues
    scheduled randomly with 4.5s-15.0s silence gaps by AudioManager.
    """
    raw_amb_dir.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(20260804)

    def _stereo_pan(mono: np.ndarray, pan_l: float) -> np.ndarray:
        peak = np.max(np.abs(mono)) + 1e-6
        m = (mono / peak) * 0.84
        return np.stack([m * pan_l, m * (1.0 - pan_l)], axis=1)

    # amb_01: Distant dissonant bowed contrabass scrape (5.2s)
    dur = 5.2
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * np.clip(t / 1.8, 0.0, 0.5)) * np.exp(-np.maximum(0.0, t - 1.2) * 0.72)
    bow = _band_noise(n, rng, 80.0, 520.0, slope=0.7)
    s1 = (0.65 * np.sin(2.0 * np.pi * 55.0 * t + 0.9 * bow) + 0.42 * np.sin(2.0 * np.pi * 58.27 * t)) * env
    write_wav_16bit(raw_amb_dir / "amb_01.wav", _stereo_pan(_one_pole_lp(np.tanh(s1 * 1.6), 900.0), 0.66))

    # amb_02: Heavy structural iron groan / bulkhead creak (4.4s)
    dur = 4.4
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * np.clip(t / 0.9, 0.0, 0.5)) * np.exp(-t * 0.85)
    pitch = 168.0 - 46.0 * (t / dur) + 12.0 * np.sin(2.0 * np.pi * 2.1 * t)
    ph = 2.0 * np.pi * np.cumsum(pitch / SAMPLE_RATE)
    s2 = np.sin(ph + 2.6 * np.sin(ph * 1.414) * np.exp(-t * 0.4)) * env
    write_wav_16bit(raw_amb_dir / "amb_02.wav", _stereo_pan(_one_pole_lp(s2, 1200.0), 0.34))

    # amb_03: Hollow subterranean conduit pipe echo (3.8s)
    dur = 3.8
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.exp(-t * 1.35) * (1.0 - np.exp(-t * 45.0))
    s3 = (
        0.55 * np.sin(2.0 * np.pi * 196.0 * t + 1.4 * np.sin(2.0 * np.pi * 311.1 * t) * np.exp(-t * 2.2))
        + 0.30 * _band_noise(n, rng, 160.0, 620.0, slope=0.6) * np.exp(-t * 3.8)
    ) * env
    write_wav_16bit(raw_amb_dir / "amb_03.wav", _stereo_pan(_one_pole_lp(s3, 1400.0), 0.72))

    # amb_04: Spectral bowed glass / vitreous resonance (5.0s)
    dur = 5.0
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * np.clip(t / 2.2, 0.0, 0.5)) * np.exp(-np.maximum(0.0, t - 1.5) * 0.8)
    s4 = (
        0.55 * np.sin(2.0 * np.pi * 523.25 * t + 0.08 * np.sin(2.0 * np.pi * 1.3 * t))
        + 0.40 * np.sin(2.0 * np.pi * 554.37 * t)
        + 0.18 * np.sin(2.0 * np.pi * 784.0 * t)
    ) * env
    write_wav_16bit(raw_amb_dir / "amb_04.wav", _stereo_pan(_one_pole_lp(s4, 1650.0), 0.40))

    # amb_05: Deep solitary cavern water drip with cavernous dark tail (3.2s)
    dur = 3.2
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    drip_f = 480.0 + 380.0 * (1.0 - np.exp(-t * 42.0))
    drip_ph = 2.0 * np.pi * np.cumsum(drip_f / SAMPLE_RATE)
    drip1 = np.sin(drip_ph) * np.exp(-t * 28.0)
    t2 = np.maximum(0.0, t - 0.62)
    drip2 = np.sin(2.0 * np.pi * 620.0 * t2) * np.exp(-t2 * 32.0) * (t >= 0.62) * 0.45
    ring = np.sin(2.0 * np.pi * 145.0 * t) * np.exp(-t * 1.9) * 0.18
    write_wav_16bit(raw_amb_dir / "amb_05.wav", _stereo_pan(drip1 + drip2 + ring, 0.60))

    # amb_06: Cold mechanical pneumatic air sigh (4.2s)
    dur = 4.2
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * np.clip(t / 1.1, 0.0, 0.5)) * np.exp(-np.maximum(0.0, t - 0.8) * 1.05)
    sigh = _band_noise(n, rng, 110.0, 980.0, slope=0.85) * env
    valve = np.sin(2.0 * np.pi * 240.0 * t) * np.exp(-t * 14.0) * 0.20
    write_wav_16bit(raw_amb_dir / "amb_06.wav", _stereo_pan(_one_pole_lp(sigh + valve, 1100.0), 0.30))

    # amb_07: Isolated muffled sub-bass thump behind stone walls (3.0s)
    dur = 3.0
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    thump1 = np.tanh(np.sin(2.0 * np.pi * (62.0 * np.exp(-t * 9.0) + 28.0) * t) * 1.8) * np.exp(-t * 5.2)
    t2 = np.maximum(0.0, t - 0.85)
    thump2 = np.tanh(np.sin(2.0 * np.pi * (54.0 * np.exp(-t2 * 8.0) + 26.0) * t2) * 1.6) * np.exp(-t2 * 4.5) * (t >= 0.85) * 0.55
    write_wav_16bit(raw_amb_dir / "amb_07.wav", _stereo_pan(_one_pole_lp(thump1 + thump2, 220.0), 0.52))

    # amb_08: Distant metallic chain / blade scrape (3.6s)
    dur = 3.6
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * np.clip(t / 0.5, 0.0, 0.5)) * np.exp(-t * 1.15)
    metal = (
        np.sin(2.0 * np.pi * (920.0 - 180.0 * t / dur) * t + 3.4 * np.sin(2.0 * np.pi * 613.0 * t))
        * 0.55
        + _band_noise(n, rng, 700.0, 2600.0, slope=0.4) * 0.35
    ) * env
    write_wav_16bit(raw_amb_dir / "amb_08.wav", _stereo_pan(_one_pole_lp(metal, 1950.0), 0.74))

    # amb_09: Phantom cathedral pipe-organ minor-2nd swell fading into void (5.8s)
    dur = 5.8
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = (np.sin(np.pi * np.clip(t / 2.6, 0.0, 0.5)) ** 1.6) * np.exp(-np.maximum(0.0, t - 2.0) * 0.65)
    organ = (
        0.52 * np.sin(2.0 * np.pi * 110.0 * t)
        + 0.38 * np.sin(2.0 * np.pi * 116.54 * t)   # Bb2 minor-2nd against A2
        + 0.25 * np.sin(2.0 * np.pi * 220.0 * t)
        + 0.14 * np.sin(2.0 * np.pi * 329.63 * t)
    ) * env
    write_wav_16bit(raw_amb_dir / "amb_09.wav", _stereo_pan(_one_pole_lp(organ, 950.0), 0.48))

    # amb_10: Faint bio-electric synaptic crackle / distant whisper static (3.4s)
    dur = 3.4
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * np.clip(t / 0.8, 0.0, 0.5)) * np.exp(-t * 0.95)
    whisper = _band_noise(n, rng, 320.0, 1900.0, slope=0.55) * (0.45 + 0.55 * np.sin(2.0 * np.pi * 7.5 * t) ** 2)
    crackle_pulses = (rng.random(n) > 0.9992).astype(np.float64) * rng.uniform(-0.8, 0.8, n)
    s10 = (0.58 * whisper + 0.42 * crackle_pulses) * env
    write_wav_16bit(raw_amb_dir / "amb_10.wav", _stereo_pan(_one_pole_lp(s10, 2100.0), 0.36))


def main() -> None:
    tmp_dir = Path("/tmp/dimenticanza_audio_build")
    amb_dir = tmp_dir / "raw_ambient"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    synthesize_exploration_sub_ambient_bed(tmp_dir / "bgm_exploration_raw.wav")
    synthesize_combat_industrial_bed(tmp_dir / "bgm_combat_raw.wav")
    synthesize_ambient_cue_pool(amb_dir)
    print(f"[compose_beta_ost] W08-D sub-ambient bed, industrial combat bed & 10 ambient cues written to {tmp_dir}")


if __name__ == "__main__":
    main()
