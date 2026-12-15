#!/usr/bin/env python3
"""
Masters dark ambient exploration, industrial combat bed (.ogg seamless loop, -14 LUFS)
and visceral .wav SFX via FFmpeg for Progetto Dimenticanza (W08-B — 0 EUR Local Pipeline).
"""

import shutil
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np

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
    """Wraps reverb/release tail past loop_sec back onto the start so loop seam has zero clicks."""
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

    edge = min(256, loop_samples // 100)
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


def master_music(stem: str) -> None:
    raw_wav = TMP_DIR / f"{stem}_raw.wav"
    fx_wav = TMP_DIR / f"{stem}_fx.wav"
    loop_wav = TMP_DIR / f"{stem}_loop.wav"
    out_ogg = MUSIC_OUT / f"{stem}.ogg"

    MUSIC_OUT.mkdir(parents=True, exist_ok=True)
    if not raw_wav.exists():
        print(f"ERROR: Missing raw music WAV {raw_wav}", file=sys.stderr)
        sys.exit(1)

    if stem == "bgm_exploration":
        # Deep cavernous dark ambient space, dark low-pass ceiling, sub warmth preserved
        af = "aecho=0.82:0.88:95|210:0.42|0.24,lowpass=f=2400,highpass=f=26"
        target_lufs = "-16"
    else:
        # Claustrophobic industrial combat chamber
        af = "aecho=0.80:0.82:52|118:0.28|0.16,lowpass=f=4800,highpass=f=26"
        target_lufs = "-14"

    run_cmd(["ffmpeg", "-y", "-i", str(raw_wav), "-af", af, str(fx_wav)])
    wrap_tail_for_seamless_loop(fx_wav, loop_wav, EXACT_LOOP_SEC)
    run_cmd([
        "ffmpeg", "-y", "-i", str(loop_wav),
        "-af", f"loudnorm=I={target_lufs}:TP=-1.5:LRA=12",
        "-c:a", "libvorbis", "-q:a", "5",
        str(out_ogg),
    ])
    print(f"[audio_convert] Mastered {out_ogg} ({EXACT_LOOP_SEC:.3f}s seamless loop, {target_lufs} LUFS)")


def master_sfx() -> None:
    SFX_OUT.mkdir(parents=True, exist_ok=True)
    raw_sfx_dir = TMP_DIR / "raw_sfx"
    for wav_file in sorted(raw_sfx_dir.glob("*.wav")):
        out_wav = SFX_OUT / wav_file.name
        if wav_file.stem in ("sfx_etcher_save", "sfx_overcast_burn", "sfx_part_break"):
            af = "aecho=0.85:0.75:44|94:0.26|0.14,lowpass=f=7500,alimiter=limit=0.92"
        elif wav_file.stem == "sfx_heartbeat":
            af = "lowpass=f=240,highpass=f=24,alimiter=limit=0.90"
        else:
            af = "lowpass=f=8500,alimiter=limit=0.92"
        run_cmd([
            "ffmpeg", "-y", "-i", str(wav_file),
            "-af", af,
            "-ar", str(SR), "-sample_fmt", "s16",
            str(out_wav),
        ])
        print(f"[audio_convert] Mastered {out_wav}")


def main() -> None:
    if not shutil.which("ffmpeg"):
        print("ERROR: ffmpeg not found in PATH", file=sys.stderr)
        sys.exit(1)

    master_music("bgm_exploration")
    master_music("bgm_combat")
    master_sfx()
    print("[audio_convert] All W08-B dark ambient music & visceral SFX mastered cleanly.")


if __name__ == "__main__":
    main()
