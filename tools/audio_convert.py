#!/usr/bin/env python3
"""
Renders MIDI scores via FluidSynth (FluidR3_GM.sf2) and masters seamless loop .ogg music (-14 LUFS)
+ polished .wav SFX via FFmpeg for Progetto Dimenticanza (Week 07 — 0 EUR Local Pipeline).
"""

import shutil
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np

SF2_PATH = Path("/usr/share/sounds/sf2/FluidR3_GM.sf2")
TMP_DIR = Path("/tmp/dimenticanza_audio_build")
MUSIC_OUT = Path("assets/audio/music")
SFX_OUT = Path("assets/audio/sfx")
EXACT_LOOP_SEC = 32.0 * (60.0 / 84.0)  # 8 bars at 84 BPM = 22.857142857s
SR = 44100


def run_cmd(cmd: list[str]) -> None:
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if proc.returncode != 0:
        print(f"ERROR running {' '.join(cmd)}:\n{proc.stderr}", file=sys.stderr)
        sys.exit(proc.returncode)


def wrap_tail_for_seamless_loop(in_wav: Path, out_wav: Path, loop_sec: float) -> None:
    """Wraps reverb/release tail past loop_sec back onto the start so loop seam has zero clicks or cutoff."""
    with wave.open(str(in_wav), "rb") as wf:
        ch = wf.getnchannels()
        sr = wf.getframerate()
        frames = wf.readframes(wf.getnframes())
    data = np.frombuffer(frames, dtype=np.int16).astype(np.float32) / 32768.0
    data = data.reshape(-1, ch)

    loop_samples = int(round(loop_sec * sr))
    if len(data) < loop_samples:
        padded = np.zeros((loop_samples, ch), dtype=np.float32)
        padded[: len(data)] = data
        loop_buf = padded
    else:
        loop_buf = data[:loop_samples].copy()
        tail = data[loop_samples:]
        tail_len = min(len(tail), loop_samples // 3)
        if tail_len > 0:
            fade = np.linspace(1.0, 0.0, tail_len, dtype=np.float32)[:, None]
            loop_buf[:tail_len] += tail[:tail_len] * fade

    # Tiny 8ms micro-declick envelope only at exact boundary edges if needed
    edge = min(128, loop_samples // 100)
    ramp_in = np.linspace(0.0, 1.0, edge, dtype=np.float32)[:, None]
    ramp_out = np.linspace(1.0, 0.0, edge, dtype=np.float32)[:, None]
    loop_buf[:edge] *= 0.15 + 0.85 * ramp_in
    loop_buf[-edge:] *= 0.15 + 0.85 * ramp_out

    pcm = (np.clip(loop_buf, -0.98, 0.98) * 32767.0).astype(np.int16)
    with wave.open(str(out_wav), "wb") as wf:
        wf.setnchannels(ch)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def render_and_master_music(stem: str) -> None:
    midi_path = TMP_DIR / "midi" / f"{stem}.mid"
    raw_wav = TMP_DIR / f"{stem}_raw.wav"
    fx_wav = TMP_DIR / f"{stem}_fx.wav"
    loop_wav = TMP_DIR / f"{stem}_loop.wav"
    out_ogg = MUSIC_OUT / f"{stem}.ogg"

    MUSIC_OUT.mkdir(parents=True, exist_ok=True)

    # 1. FluidSynth render using FluidR3_GM.sf2
    run_cmd([
        "fluidsynth", "-ni", "-g", "0.85", "-r", str(SR),
        "-F", str(raw_wav), str(SF2_PATH), str(midi_path),
    ])

    # 2. FFmpeg cathedral reverb + analog warmth
    run_cmd([
        "ffmpeg", "-y", "-i", str(raw_wav),
        "-af", "aecho=0.8:0.86:55|112:0.32|0.18,lowpass=f=6800,highpass=f=28",
        str(fx_wav),
    ])

    # 3. Seamless reverb tail wrap-around to exact 8-bar loop length
    wrap_tail_for_seamless_loop(fx_wav, loop_wav, EXACT_LOOP_SEC)

    # 4. EBU R128 -14 LUFS loudness normalization & Ogg Vorbis export
    run_cmd([
        "ffmpeg", "-y", "-i", str(loop_wav),
        "-af", "loudnorm=I=-14:TP=-1.5:LRA=11",
        "-c:a", "libvorbis", "-q:a", "5",
        str(out_ogg),
    ])
    print(f"[audio_convert] Mastered {out_ogg} ({EXACT_LOOP_SEC:.3f}s seamless loop, -14 LUFS)")


def master_sfx() -> None:
    SFX_OUT.mkdir(parents=True, exist_ok=True)
    raw_sfx_dir = TMP_DIR / "raw_sfx"
    for wav_file in sorted(raw_sfx_dir.glob("*.wav")):
        out_wav = SFX_OUT / wav_file.name
        # Subtle clinical stone chamber echo for longer SFX, crisp clean mastering for micro-clicks
        if wav_file.stem in ("sfx_etcher_save", "sfx_overcast_burn", "sfx_part_break"):
            af = "aecho=0.85:0.75:42|88:0.25|0.14,lowpass=f=8500,alimiter=limit=0.92"
        else:
            af = "lowpass=f=9000,alimiter=limit=0.92"
        run_cmd([
            "ffmpeg", "-y", "-i", str(wav_file),
            "-af", af,
            "-ar", str(SR), "-sample_fmt", "s16",
            str(out_wav),
        ])
        print(f"[audio_convert] Mastered {out_wav}")


def main() -> None:
    if not shutil.which("fluidsynth"):
        print("ERROR: fluidsynth not found in PATH", file=sys.stderr)
        sys.exit(1)
    if not shutil.which("ffmpeg"):
        print("ERROR: ffmpeg not found in PATH", file=sys.stderr)
        sys.exit(1)
    if not SF2_PATH.exists():
        print(f"ERROR: SoundFont missing at {SF2_PATH}", file=sys.stderr)
        sys.exit(1)

    render_and_master_music("bgm_exploration")
    render_and_master_music("bgm_combat")
    master_sfx()
    print("[audio_convert] All music & SFX mastered cleanly.")


if __name__ == "__main__":
    main()
