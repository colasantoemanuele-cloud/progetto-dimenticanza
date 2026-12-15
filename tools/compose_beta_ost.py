#!/usr/bin/env python3
"""
High-craft Gothic Bio-Punk OST Composer (MIDI via mido) & Layered DSP SFX Synthesizer
for Progetto Dimenticanza (Week 07 — 0 EUR Local Pipeline).
BPM 84, D Phrygian / D Harmonic Minor, exact 8 bars (22.857143s) for seamless AudioStreamInteractive crossfade.
"""

import math
from pathlib import Path
from typing import List, Tuple

import mido
from mido import Message, MetaMessage, MidiFile, MidiTrack
import numpy as np

SAMPLE_RATE = 44100
BPM = 84
TPB = 480  # ticks per beat
BARS = 8
BEATS_PER_BAR = 4
TOTAL_BEATS = BARS * BEATS_PER_BAR  # 32 beats -> 22.8571428s
TOTAL_TICKS = TOTAL_BEATS * TPB
# Extra tail bar rendered so reverb/release decays naturally before seamless wrap-around
RENDER_BARS = BARS + 2


def write_wav_16bit(path: Path, samples: np.ndarray, sr: int = SAMPLE_RATE) -> None:
    import wave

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


def add_notes_to_track(
    track: MidiTrack,
    channel: int,
    program: int,
    notes: List[Tuple[int, int, int, int]],
    volume: int = 100,
    pan: int = 64,
    reverb_cc: int = 80,
) -> None:
    """notes: list of (start_tick, duration_tick, pitch, velocity)."""
    events: List[Tuple[int, int, Message]] = []
    if channel != 9:
        track.append(Message("program_change", channel=channel, program=program, time=0))
    track.append(Message("control_change", channel=channel, control=7, value=volume, time=0))
    track.append(Message("control_change", channel=channel, control=10, value=pan, time=0))
    track.append(Message("control_change", channel=channel, control=91, value=reverb_cc, time=0))

    for start_t, dur_t, pitch, vel in notes:
        s = max(0, int(start_t))
        e = max(s + 10, int(start_t + dur_t))
        p = max(0, min(127, int(pitch)))
        v = max(1, min(127, int(vel)))
        events.append((s, 1, Message("note_on", channel=channel, note=p, velocity=v, time=0)))
        events.append((e, 0, Message("note_off", channel=channel, note=p, velocity=0, time=0)))

    events.sort(key=lambda item: (item[0], item[1]))
    last_t = 0
    for t, _, msg in events:
        msg.time = t - last_t
        track.append(msg)
        last_t = t


def compose_exploration_midi(out_path: Path) -> None:
    """'The Loom's Corridor' — Church Organ, Contrabass, Music Box, Haunted Piano, Distant Choir (D Phrygian)."""
    mid = MidiFile(ticks_per_beat=TPB)
    tempo_track = MidiTrack()
    tempo_track.append(MetaMessage("set_tempo", tempo=mido.bpm2tempo(BPM), time=0))
    tempo_track.append(MetaMessage("time_signature", numerator=4, denominator=4, time=0))
    mid.tracks.append(tempo_track)

    # Chord progression over 8 bars (each 2 bars): Dm(add9) -> Eb(maj7)/D -> Gm/D -> A7(b9)/D
    organ_notes: List[Tuple[int, int, int, int]] = []
    bass_notes: List[Tuple[int, int, int, int]] = []
    choir_notes: List[Tuple[int, int, int, int]] = []

    chords = [
        (0, [38, 50, 53, 57, 64]),       # Bar 0-1: Dm(add9)
        (8 * TPB, [38, 51, 55, 58, 62]), # Bar 2-3: EbMaj7/D (Phrygian shadow)
        (16 * TPB, [38, 50, 55, 58, 62]),# Bar 4-5: Gm/D
        (24 * TPB, [38, 49, 55, 58, 61]),# Bar 6-7: A7b9/D (unresolved gothic tension)
    ]
    for start_t, pitches in chords:
        dur = 8 * TPB - 30
        for idx, p in enumerate(pitches):
            organ_notes.append((start_t, dur, p, 58 if idx < 2 else 46))
        # Deep bowed contrabass pedal + fifth swell
        bass_notes.append((start_t, 4 * TPB - 20, 38, 72))
        bass_notes.append((start_t + 4 * TPB, 4 * TPB - 20, 38 if start_t != 8 * TPB else 39, 64))

    # Distant choir swell enters bars 4-8
    choir_chords = [
        (16 * TPB, [62, 67, 70]),  # Gm
        (24 * TPB, [61, 64, 69]),  # A major over D pedal
    ]
    for start_t, pitches in choir_chords:
        for p in pitches:
            choir_notes.append((start_t + 60, 8 * TPB - 120, p, 44))

    # Sparse spectral Music Box + Detuned Piano motif (humanized timing & velocity)
    motif = [
        # Bar 0-1
        (0.0, 1.5, 74, 58), (1.5, 1.0, 77, 50), (3.0, 1.5, 76, 54),
        (5.0, 2.0, 74, 48), (7.0, 1.0, 69, 44),
        # Bar 2-3 (Phrygian Eb drop)
        (8.0, 1.5, 75, 62), (9.5, 1.0, 74, 52), (11.0, 2.0, 70, 56),
        (13.5, 1.5, 69, 46), (15.0, 1.0, 67, 42),
        # Bar 4-5
        (16.0, 1.5, 74, 60), (17.5, 1.0, 79, 54), (19.0, 2.0, 77, 52),
        (21.5, 1.5, 75, 48), (23.0, 1.0, 74, 44),
        # Bar 6-7 (harmonic minor C# sting)
        (24.0, 2.0, 73, 64), (26.0, 1.5, 74, 56), (28.0, 2.0, 76, 50),
        (30.0, 1.5, 73, 46),
    ]
    music_box_notes: List[Tuple[int, int, int, int]] = []
    piano_notes: List[Tuple[int, int, int, int]] = []
    for i, (beat, dur_b, pitch, vel) in enumerate(motif):
        jitter = int(math.sin(i * 2.1) * 14)
        st = int(beat * TPB) + jitter
        dt = int(dur_b * TPB)
        music_box_notes.append((st, dt, pitch, vel))
        # Soft piano shadow an octave lower on key downbeats
        if i % 2 == 0:
            piano_notes.append((st + 18, dt + TPB // 2, pitch - 12, max(32, vel - 12)))

    t_organ = MidiTrack()
    add_notes_to_track(t_organ, 0, 19, organ_notes, volume=86, pan=64, reverb_cc=105)
    mid.tracks.append(t_organ)

    t_bass = MidiTrack()
    add_notes_to_track(t_bass, 1, 43, bass_notes, volume=92, pan=58, reverb_cc=75)
    mid.tracks.append(t_bass)

    t_box = MidiTrack()
    add_notes_to_track(t_box, 2, 10, music_box_notes, volume=78, pan=78, reverb_cc=115)
    mid.tracks.append(t_box)

    t_piano = MidiTrack()
    add_notes_to_track(t_piano, 3, 0, piano_notes, volume=72, pan=48, reverb_cc=110)
    mid.tracks.append(t_piano)

    t_choir = MidiTrack()
    add_notes_to_track(t_choir, 4, 52, choir_notes, volume=70, pan=64, reverb_cc=120)
    mid.tracks.append(t_choir)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    mid.save(str(out_path))


def compose_combat_midi(out_path: Path) -> None:
    """'Anatomical Vice' — Same BPM 84 & D Phrygian root for seamless crossfade, urgent strings + timpani + industrial percussion."""
    mid = MidiFile(ticks_per_beat=TPB)
    tempo_track = MidiTrack()
    tempo_track.append(MetaMessage("set_tempo", tempo=mido.bpm2tempo(BPM), time=0))
    tempo_track.append(MetaMessage("time_signature", numerator=4, denominator=4, time=0))
    mid.tracks.append(tempo_track)

    organ_notes: List[Tuple[int, int, int, int]] = []
    strings_notes: List[Tuple[int, int, int, int]] = []
    pizz_notes: List[Tuple[int, int, int, int]] = []
    timpani_notes: List[Tuple[int, int, int, int]] = []
    drum_notes: List[Tuple[int, int, int, int]] = []

    # Aggressive D Phrygian dark organ chords with minor-2nd crush
    chords = [
        (0, [38, 45, 50, 53]),
        (8 * TPB, [38, 39, 51, 55]),
        (16 * TPB, [38, 43, 50, 58]),
        (24 * TPB, [37, 45, 49, 58]),
    ]
    for st, pitches in chords:
        for p in pitches:
            organ_notes.append((st, 8 * TPB - 20, p, 78))

    # Relentless 8th/16th pizzicato ostinato (D3 - D3 - Eb3 - D3 - F3 - D3 - C#3 - D3)
    ostinato_pitches = [50, 50, 51, 50, 53, 50, 49, 50]
    for step in range(TOTAL_BEATS * 2):  # 64 eighth notes
        st = step * (TPB // 2)
        p = ostinato_pitches[step % len(ostinato_pitches)]
        if step >= 32:
            p += 12 if (step % 4 == 2) else 0
        vel = 96 if (step % 4 == 0) else (80 if step % 2 == 0 else 66)
        pizz_notes.append((st, TPB // 3, p, vel))

    # Tense high sustained dissonant string swells (D5 <-> Eb5 <-> C#5)
    string_lines = [
        (0, 4 * TPB, 74, 72), (4 * TPB, 4 * TPB, 75, 78),
        (8 * TPB, 4 * TPB, 70, 76), (12 * TPB, 4 * TPB, 69, 70),
        (16 * TPB, 4 * TPB, 77, 82), (20 * TPB, 4 * TPB, 75, 84),
        (24 * TPB, 4 * TPB, 73, 88), (28 * TPB, 4 * TPB, 74, 86),
    ]
    for st, dur, p, vel in string_lines:
        strings_notes.append((st, dur - 20, p, vel))
        strings_notes.append((st, dur - 20, p - 12, vel - 12))

    # Brooding Timpani + Claustrophobic Industrial Percussion (Channel 9)
    for bar in range(BARS):
        bt = bar * 4 * TPB
        # Timpani on beat 1, syncopated 2.5, beat 4
        timpani_notes.append((bt, TPB // 2, 38, 108))
        timpani_notes.append((bt + int(2.5 * TPB), TPB // 2, 38 if bar % 2 == 0 else 39, 92))
        timpani_notes.append((bt + 3 * TPB + TPB // 2, TPB // 2, 45, 84))

        # Drums: 36 Bass Drum, 37 Side Stick (metallic click), 41 Low Floor Tom, 42 Closed Hat
        drum_notes.append((bt, TPB // 4, 36, 108))
        drum_notes.append((bt + TPB, TPB // 4, 37, 74))
        drum_notes.append((bt + 2 * TPB, TPB // 4, 41, 96))
        drum_notes.append((bt + int(2.5 * TPB), TPB // 4, 36, 90))
        drum_notes.append((bt + 3 * TPB, TPB // 4, 37, 82))
        for eighth in range(8):
            drum_notes.append((bt + eighth * (TPB // 2), TPB // 6, 42, 52 if eighth % 2 == 0 else 38))

    t_organ = MidiTrack()
    add_notes_to_track(t_organ, 0, 19, organ_notes, volume=84, pan=64, reverb_cc=95)
    mid.tracks.append(t_organ)

    t_str = MidiTrack()
    add_notes_to_track(t_str, 1, 48, strings_notes, volume=86, pan=54, reverb_cc=95)
    mid.tracks.append(t_str)

    t_pizz = MidiTrack()
    add_notes_to_track(t_pizz, 2, 45, pizz_notes, volume=96, pan=74, reverb_cc=70)
    mid.tracks.append(t_pizz)

    t_timp = MidiTrack()
    add_notes_to_track(t_timp, 3, 47, timpani_notes, volume=102, pan=60, reverb_cc=90)
    mid.tracks.append(t_timp)

    t_drum = MidiTrack()
    add_notes_to_track(t_drum, 9, 0, drum_notes, volume=94, pan=64, reverb_cc=75)
    mid.tracks.append(t_drum)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    mid.save(str(out_path))


def _pink_noise(n: int, rng: np.random.Generator) -> np.ndarray:
    white = rng.standard_normal(n)
    # 1/f spectral shaping via FFT
    spec = np.fft.rfft(white)
    freqs = np.fft.rfftfreq(n, 1.0 / SAMPLE_RATE)
    scale = 1.0 / np.maximum(freqs, 20.0) ** 0.55
    pink = np.fft.irfft(spec * scale, n=n)
    return pink / (np.max(np.abs(pink)) + 1e-6)


def _one_pole_lp(x: np.ndarray, cutoff_hz: float) -> np.ndarray:
    rc = 1.0 / (2.0 * math.pi * cutoff_hz)
    dt = 1.0 / SAMPLE_RATE
    alpha = dt / (rc + dt)
    out = np.zeros_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc += alpha * (x[i] - acc)
        out[i] = acc
    return out


def synthesize_all_sfx(raw_sfx_dir: Path) -> None:
    """Synthesizes 7 layered bio-punk gothic SFX using filtered noise, FM metallic overtones, and sub-bass drops."""
    raw_sfx_dir.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(20261215)

    # 1. sfx_step.wav — Damp stone footstep (gravel burst + low heel thump)
    n = int(0.18 * SAMPLE_RATE)
    t = np.linspace(0, 0.18, n, endpoint=False)
    gravel = _one_pole_lp(_pink_noise(n, rng), 1400.0) * np.exp(-t * 36.0)
    thump = np.sin(2.0 * np.pi * (115.0 * np.exp(-t * 14.0)) * t) * np.exp(-t * 28.0)
    step = 0.55 * gravel + 0.65 * thump
    write_wav_16bit(raw_sfx_dir / "sfx_step.wav", step * 0.85)

    # 2. sfx_ui_click.wav — Oxidized brass mechanical switch latch
    n = int(0.11 * SAMPLE_RATE)
    t = np.linspace(0, 0.11, n, endpoint=False)
    fm = np.sin(2.0 * np.pi * 1680.0 * t + 1.8 * np.sin(2.0 * np.pi * 490.0 * t)) * np.exp(-t * 62.0)
    latch = _one_pole_lp(_pink_noise(n, rng), 2600.0) * np.exp(-t * 85.0)
    click = 0.55 * fm + 0.45 * latch
    write_wav_16bit(raw_sfx_dir / "sfx_ui_click.wav", click * 0.8)

    # 3. sfx_etcher_save.wav — Synaptic discharge + vacuum-tube hum + cathedral brass chime
    dur = 1.65
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    hum = (np.sin(2.0 * np.pi * 73.42 * t) + 0.5 * np.sin(2.0 * np.pi * 146.83 * t)) * np.exp(-t * 1.4)
    chime = (
        np.sin(2.0 * np.pi * 293.66 * t + 0.9 * np.sin(2.0 * np.pi * 440.0 * t) * np.exp(-t * 3.0))
        * np.exp(-t * 2.1)
    )
    spark = _one_pole_lp(_pink_noise(n, rng), 3200.0) * np.exp(-np.abs(t - 0.08) * 35.0)
    etcher = 0.42 * hum + 0.45 * chime + 0.35 * spark
    write_wav_16bit(raw_sfx_dir / "sfx_etcher_save.wav", etcher * 0.85)

    # 4. sfx_hit_flesh.wav — Heavy visceral impact + sub-thump + organic crunch
    dur = 0.36
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    sub = np.sin(2.0 * np.pi * (95.0 * np.exp(-t * 9.0) + 32.0) * t) * np.exp(-t * 11.0)
    crunch = _one_pole_lp(_pink_noise(n, rng), 1900.0) * np.exp(-t * 20.0)
    wet_snap = np.sin(2.0 * np.pi * 410.0 * t + 2.5 * _pink_noise(n, rng)) * np.exp(-t * 48.0)
    hit = 0.65 * sub + 0.55 * crunch + 0.25 * wet_snap
    write_wav_16bit(raw_sfx_dir / "sfx_hit_flesh.wav", hit * 0.88)

    # 5. sfx_part_break.wav — Bone/brass fracture + deep sub-drop + metallic ring
    dur = 0.72
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    snap = _one_pole_lp(_pink_noise(n, rng), 3800.0) * np.exp(-t * 30.0)
    drop = np.sin(2.0 * np.pi * (120.0 * np.exp(-t * 5.0) + 28.0) * t) * np.exp(-t * 4.5)
    ring = np.sin(2.0 * np.pi * 880.0 * t + 3.2 * np.sin(2.0 * np.pi * 311.13 * t)) * np.exp(-t * 6.5)
    brk = 0.50 * snap + 0.60 * drop + 0.35 * ring
    write_wav_16bit(raw_sfx_dir / "sfx_part_break.wav", brk * 0.88)

    # 6. sfx_overcast_burn.wav — Psychic tear + distorted dissonant organ chord + hollow suction
    dur = 1.85
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    # Reverse-like swell then violent tear at t=0.35s
    env_swell = np.where(t < 0.35, (t / 0.35) ** 2.2, np.exp(-(t - 0.35) * 2.0))
    dissonance = (
        np.sin(2.0 * np.pi * 146.83 * t)
        + 0.8 * np.sin(2.0 * np.pi * 155.56 * t)  # D3 + Eb3 minor 2nd clash
        + 0.6 * np.sin(2.0 * np.pi * 277.18 * t)  # C#4
        + 0.4 * np.sin(2.0 * np.pi * 73.42 * t)
    )
    distorted = np.tanh(dissonance * 1.9) * env_swell
    tear_noise = _one_pole_lp(_pink_noise(n, rng), 2400.0) * np.exp(-np.abs(t - 0.35) * 7.0)
    overcast = 0.62 * distorted + 0.48 * tear_noise
    write_wav_16bit(raw_sfx_dir / "sfx_overcast_burn.wav", overcast * 0.86)

    # 7. sfx_dialogue_blip.wav — Warm hushed clinical telegraph tick
    dur = 0.055
    n = int(dur * SAMPLE_RATE)
    t = np.linspace(0, dur, n, endpoint=False)
    tick = np.sin(2.0 * np.pi * 540.0 * t) * np.exp(-t * 85.0)
    soft_noise = _one_pole_lp(_pink_noise(n, rng), 900.0) * np.exp(-t * 95.0)
    blip = 0.55 * tick + 0.35 * soft_noise
    write_wav_16bit(raw_sfx_dir / "sfx_dialogue_blip.wav", blip * 0.72)


def main() -> None:
    tmp_dir = Path("/tmp/dimenticanza_audio_build")
    midi_dir = tmp_dir / "midi"
    sfx_dir = tmp_dir / "raw_sfx"

    compose_exploration_midi(midi_dir / "bgm_exploration.mid")
    compose_combat_midi(midi_dir / "bgm_combat.mid")
    synthesize_all_sfx(sfx_dir)
    print(f"[compose_beta_ost] MIDI & raw layered SFX written to {tmp_dir}")


if __name__ == "__main__":
    main()
