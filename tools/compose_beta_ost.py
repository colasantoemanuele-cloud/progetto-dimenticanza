#!/usr/bin/env python3
"""
3-Layer Dark Ambient Horror Music Composer for Progetto Dimenticanza (W08-E).
Uses mido + FluidSynth (/usr/share/sounds/sf2/FluidR3_GM.sf2) + DSP:
  - Layer 1: bgm_exploration_raw.wav (48s seamless D Phrygian dark ambient strings, contrabass,
             spectral pad & solemn cathedral organ chords — continuous desolate horror music!)
  - Layer 2: bgm_tension_layer_raw.wav (48s parallel synchronized metallic drone, dark tremolo
             strings & sub-harmonic tension pulse)
  - Combat:  bgm_combat_raw.wav (oppressive dark industrial combat bed)
"""

import shutil
import subprocess
import sys
import wave
from pathlib import Path
import mido
import numpy as np

SAMPLE_RATE = 44100
SOUNDFONT = Path("/usr/share/sounds/sf2/FluidR3_GM.sf2")
EXPLORATION_LOOP_SEC = 48.0  # 12 bars @ 60 BPM (4 beats/bar = 48 beats = 48.000s)
BPM_EXPLORATION = 60
TICKS_PER_BEAT = 480


def write_wav_16bit(path: Path, samples: np.ndarray, sr: int = SAMPLE_RATE) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    clipped = np.clip(samples, -0.98, 0.98)
    if clipped.ndim == 1:
        ch = 1
        pcm = (clipped * 32767.0).astype(np.int16)
    else:
        ch = clipped.shape[1]
        pcm = (clipped * 32767.0).astype(np.int16).reshape(-1)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(ch)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def render_midi_with_fluidsynth(midi_path: Path, out_wav: Path) -> None:
    if not SOUNDFONT.exists() or not shutil.which("fluidsynth"):
        raise RuntimeError(f"FluidSynth or SoundFont missing: {SOUNDFONT}")
    cmd = [
        "fluidsynth",
        "-ni",
        "-F", str(out_wav),
        "-r", str(SAMPLE_RATE),
        "-g", "0.75",
        "-R", "1",  # built-in reverb on
        "-C", "1",  # subtle chorus on
        str(SOUNDFONT),
        str(midi_path),
    ]
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"FluidSynth failed:\n{proc.stderr}")


def _add_note_events(events: list, beat_start: float, beat_dur: float, channel: int, note: int, vel: int) -> None:
    t0 = int(round(beat_start * TICKS_PER_BEAT))
    t1 = int(round((beat_start + beat_dur) * TICKS_PER_BEAT))
    events.append((t0, mido.Message("note_on", channel=channel, note=note, velocity=vel)))
    events.append((t1, mido.Message("note_off", channel=channel, note=note, velocity=0)))


def _write_midi(path: Path, tempo_bpm: int, program_map: dict[int, int], events: list) -> None:
    mid = mido.MidiFile(ticks_per_beat=TICKS_PER_BEAT)
    track = mido.MidiTrack()
    mid.tracks.append(track)
    track.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(tempo_bpm), time=0))
    for ch, prog in program_map.items():
        track.append(mido.Message("program_change", channel=ch, program=prog, time=0))
        track.append(mido.Message("control_change", channel=ch, control=91, value=105, time=0))  # deep reverb send
        track.append(mido.Message("control_change", channel=ch, control=74, value=48, time=0))   # warm dark cutoff

    # Sort events chronologically (note_off before note_on at same tick)
    events.sort(key=lambda e: (e[0], 0 if e[1].type == "note_off" else 1))
    last_tick = 0
    for tick, msg in events:
        delta = max(0, tick - last_tick)
        track.append(msg.copy(time=delta))
        last_tick = tick
    # Add 3-second reverb tail before end_of_track
    track.append(mido.MetaMessage("end_of_track", time=TICKS_PER_BEAT * 4))
    mid.save(str(path))


def compose_exploration_dark_ambient_midi(tmp_dir: Path) -> Path:
    """
    48-second continuous D Phrygian / D minor dark ambient orchestral composition:
    - Ch 0: Contrabass (GM 43) — deep held pedal tones (D2=38, Eb2=39, C2=36, A1=33)
    - Ch 1: Cello (GM 42) — mournful slow dissonant dyads & sustained suspended harmonies
    - Ch 2: Slow Strings Ensemble (GM 49) — lush desolate swelling chords (minor-2nd & b6 tension)
    - Ch 3: Sweep Atmospheric Pad (GM 95) — ghostly dark cathedral air bed
    - Ch 4: Church Organ (GM 19) — rare solemn low chords fading in & out slowly
    """
    programs = {
        0: 43,  # Contrabass
        1: 42,  # Cello
        2: 49,  # String Ensemble 2 (Slow)
        3: 95,  # Pad 8 (Sweep)
        4: 19,  # Church Organ
    }
    ev: list = []

    # Continuous Contrabass foundation across all 48 beats (overlapping 8-beat legato pedals)
    bass_prog = [
        (0.0, 12.2, 38, 66),   # D2
        (12.0, 12.2, 39, 62),  # Eb2 (Phrygian b2 dread)
        (24.0, 12.2, 36, 60),  # C2
        (36.0, 12.2, 33, 64),  # A1 -> leads seamlessly back into D2
    ]
    for b0, dur, n, v in bass_prog:
        _add_note_events(ev, b0, dur, 0, n, v)

    # Sustained Cello harmonies (slow overlapping intervals: fifths, minor 2nds, minor 6ths)
    cello_phrases = [
        (0.0, 16.0, [45, 50], 54),      # A2 + D3
        (8.0, 10.0, [51], 44),          # Eb3 slow dissonant suspension
        (16.0, 14.0, [46, 51], 52),     # Bb2 + Eb3
        (26.0, 12.0, [45, 53], 48),     # A2 + F3
        (34.0, 14.0, [45, 50, 51], 46), # A2 + D3 + Eb3 haunting cluster before loop wrap
    ]
    for b0, dur, notes, v in cello_phrases:
        for n in notes:
            _add_note_events(ev, b0, dur, 1, n, v)

    # Slow Strings Ensemble breathing swells (continuous desolate harmonic wash)
    string_chords = [
        (0.0, 12.5, [50, 57, 65], 42),   # Dm (D3, A3, F4)
        (12.0, 12.5, [51, 58, 62], 40),  # EbMaj7 (Phrygian tension)
        (24.0, 12.5, [48, 55, 63], 38),  # Cm desolate descent
        (36.0, 12.5, [45, 52, 58], 40),  # A(b9) eerie suspension returning to Dm
    ]
    for b0, dur, notes, v in string_chords:
        for n in notes:
            _add_note_events(ev, b0, dur, 2, n, v)

    # Spectral Sweep Pad continuous glue across entire 48s
    _add_note_events(ev, 0.0, 24.5, 3, 50, 44)  # D3
    _add_note_events(ev, 0.0, 24.5, 3, 57, 36)  # A3
    _add_note_events(ev, 24.0, 24.5, 3, 48, 42) # C3
    _add_note_events(ev, 24.0, 24.5, 3, 55, 36) # G3

    # Rare solemn low Church Organ notes drifting in slowly (3 appearances in 48s)
    organ_swells = [
        (4.0, 9.0, [38, 50], 34),   # Low D2 + D3
        (20.0, 8.5, [39, 51], 32),  # Low Eb2 + Eb3
        (38.0, 9.0, [33, 45], 34),  # Low A1 + A2
    ]
    for b0, dur, notes, v in organ_swells:
        for n in notes:
            _add_note_events(ev, b0, dur, 4, n, v)

    midi_path = tmp_dir / "bgm_exploration.mid"
    _write_midi(midi_path, BPM_EXPLORATION, programs, ev)
    out_wav = tmp_dir / "bgm_exploration_raw.wav"
    render_midi_with_fluidsynth(midi_path, out_wav)
    return out_wav


def compose_tension_layer_midi(tmp_dir: Path) -> Path:
    """
    Layer 2 (W08-E): 48-second synchronized reactive tension layer:
    - Ch 0: Tremolo Strings (GM 44) — anxious bow-tremolo minor-2nd & tritone clusters
    - Ch 1: Metallic Pad (GM 93) — cold metallic cathedral tension drone
    - Ch 2: Bowed Pad (GM 92) — high eerie spectral whine
    Plus subtle DSP sub-harmonic pulse blended beneath.
    """
    programs = {
        0: 44,  # Tremolo Strings
        1: 93,  # Pad 6 (Metallic)
        2: 92,  # Pad 5 (Bowed)
    }
    ev: list = []

    # Continuous trembling dissonant strings matching the 48-beat harmonic structure of Layer 1
    trem_sections = [
        (0.0, 12.2, [50, 51], 56),      # D3 + Eb3 tight minor-2nd grind
        (12.0, 12.2, [51, 56], 58),     # Eb3 + Ab3 dark fourth/tritone feel
        (24.0, 12.2, [48, 54], 58),     # C3 + Gb3 tritone
        (36.0, 12.2, [45, 46, 51], 60), # A2 + Bb2 + Eb3 escalating dread
    ]
    for b0, dur, notes, v in trem_sections:
        for n in notes:
            _add_note_events(ev, b0, dur, 0, n, v)

    # Cold metallic cathedral drone throughout
    _add_note_events(ev, 0.0, 24.2, 1, 38, 62)  # D2
    _add_note_events(ev, 24.0, 24.2, 1, 39, 62) # Eb2

    # Eerie high bowed tension partials
    _add_note_events(ev, 6.0, 14.0, 2, 69, 40)  # A4
    _add_note_events(ev, 22.0, 16.0, 2, 70, 42) # Bb4
    _add_note_events(ev, 36.0, 12.0, 2, 68, 40) # Ab4

    midi_path = tmp_dir / "bgm_tension_layer.mid"
    _write_midi(midi_path, BPM_EXPLORATION, programs, ev)
    synth_wav = tmp_dir / "bgm_tension_synth.wav"
    render_midi_with_fluidsynth(midi_path, synth_wav)

    # Blend subtle synchronized sub-harmonic pulse (44 Hz / 1.5 Hz slow pulse) beneath the FluidSynth render
    with wave.open(str(synth_wav), "rb") as wf:
        ch = wf.getnchannels()
        frames = wf.readframes(wf.getnframes())
    data = np.frombuffer(frames, dtype=np.int16).astype(np.float32) / 32768.0
    data = data.reshape(-1, ch)
    n = len(data)
    t = np.linspace(0.0, n / SAMPLE_RATE, n, endpoint=False)
    pulse = (0.45 + 0.55 * (0.5 + 0.5 * np.sin(2.0 * np.pi * 0.75 * t)) ** 2.0)
    sub = (0.18 * np.sin(2.0 * np.pi * 44.0 * t) + 0.08 * np.sin(2.0 * np.pi * 46.6 * t)) * pulse
    blended = data + sub[:, None]
    peak = np.max(np.abs(blended)) + 1e-6
    out_wav = tmp_dir / "bgm_tension_layer_raw.wav"
    write_wav_16bit(out_wav, (blended / peak) * 0.86)
    return out_wav


def main() -> None:
    tmp_dir = Path("/tmp/dimenticanza_audio_build")
    tmp_dir.mkdir(parents=True, exist_ok=True)
    exp_wav = compose_exploration_dark_ambient_midi(tmp_dir)
    tens_wav = compose_tension_layer_midi(tmp_dir)
    print(f"[compose_beta_ost] W08-E FluidSynth 48s music rendered: {exp_wav.name}, {tens_wav.name}")


if __name__ == "__main__":
    main()
