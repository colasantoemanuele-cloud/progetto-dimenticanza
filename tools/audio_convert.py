#!/usr/bin/env python3
"""
Masters W08-E 3-layer horror music pipeline via FFmpeg:
  - Layer 1: assets/audio/music/bgm_exploration.ogg (48.000s seamless loop, -16 LUFS cathedral dark ambient)
  - Layer 2: assets/audio/music/bgm_tension_layer.ogg (48.000s synchronized reactive tension layer, -14 LUFS)
Preserves existing bgm_combat.ogg and assets/audio/ambient/amb_01..10.ogg (Layer 3).
"""

import shutil
import subprocess
import sys
import wave
from pathlib import Path
import numpy as np

TMP_DIR = Path("/tmp/dimenticanza_audio_build")
MUSIC_OUT = Path("assets/audio/music")
EXPLORATION_LOOP_SEC = 48.0
SR = 44100


def run_cmd(cmd: list[str]) -> None:
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if proc.returncode != 0:
        print(f"ERROR running {' '.join(cmd)}:\n{proc.stderr}", file=sys.stderr)
        sys.exit(proc.returncode)


def wrap_tail_for_seamless_loop(in_wav: Path, out_wav: Path, loop_sec: float) -> None:
    """Wraps cathedral reverb tail seamlessly onto loop start + cosine edge crossfade (zero clicks)."""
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
        tail_len = min(len(tail), loop_samples // 4)
        if tail_len > 0:
            fade = np.linspace(1.0, 0.0, tail_len, dtype=np.float32)[:, None]
            loop_buf[:tail_len] += tail[:tail_len] * fade

    # Smooth 40ms boundary crossfade to guarantee zero clicks
    edge = min(int(0.04 * sr), loop_samples // 100)
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, edge, dtype=np.float32))[:, None]
    loop_buf[:edge] = loop_buf[:edge] * ramp + loop_buf[-edge:] * (1.0 - ramp)

    peak = float(np.max(np.abs(loop_buf))) + 1e-6
    if peak > 0.96:
        loop_buf = (loop_buf / peak) * 0.94

    pcm = (np.clip(loop_buf, -0.98, 0.98) * 32767.0).astype(np.int16)
    with wave.open(str(out_wav), "wb") as wf:
        wf.setnchannels(ch)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def master_track(stem: str, af: str, target_lufs: str) -> None:
    raw_wav = TMP_DIR / f"{stem}_raw.wav"
    fx_wav = TMP_DIR / f"{stem}_fx.wav"
    loop_wav = TMP_DIR / f"{stem}_loop.wav"
    out_ogg = MUSIC_OUT / f"{stem}.ogg"

    MUSIC_OUT.mkdir(parents=True, exist_ok=True)
    if not raw_wav.exists():
        print(f"ERROR: Missing raw track {raw_wav}", file=sys.stderr)
        sys.exit(1)

    run_cmd(["ffmpeg", "-y", "-i", str(raw_wav), "-af", af, str(fx_wav)])
    wrap_tail_for_seamless_loop(fx_wav, loop_wav, EXPLORATION_LOOP_SEC)
    run_cmd([
        "ffmpeg", "-y", "-i", str(loop_wav),
        "-af", f"loudnorm=I={target_lufs}:TP=-1.5:LRA=11",
        "-c:a", "libvorbis", "-q:a", "5",
        str(out_ogg),
    ])
    print(f"[audio_convert] Mastered {out_ogg} ({EXPLORATION_LOOP_SEC:.1f}s seamless loop, {target_lufs} LUFS)")


def main() -> None:
    if not shutil.which("ffmpeg"):
        print("ERROR: ffmpeg not found in PATH", file=sys.stderr)
        sys.exit(1)

    # Layer 1: Warm analog dark cathedral reverb + gentle dark rolloff (-16 LUFS)
    master_track(
        "bgm_exploration",
        "aecho=0.82:0.88:115|260|440:0.44|0.28|0.16,lowpass=f=2200,highpass=f=26,vibrato=f=0.18:d=0.08",
        "-16",
    )
    # Layer 2: Synchronized cold metallic tension & sub-harmonic drone (-14 LUFS)
    master_track(
        "bgm_tension_layer",
        "aecho=0.80:0.85:90|215:0.40|0.22,lowpass=f=2800,highpass=f=24",
        "-14",
    )
    print("[audio_convert] W08-E Layer 1 + Layer 2 dark ambient music tracks mastered cleanly.")


if __name__ == "__main__":
    main()
