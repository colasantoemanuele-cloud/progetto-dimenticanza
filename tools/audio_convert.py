#!/usr/bin/env python3
"""
Masters W08-D 2-layer generative horror audio:
  - assets/audio/music/bgm_exploration.ogg (-19 LUFS ultra-subtle sub-ambient bed)
  - assets/audio/music/bgm_combat.ogg (-14 LUFS oppressive dark industrial bed)
  - assets/audio/ambient/amb_01.ogg .. amb_10.ogg (cavernous dark reverb randomizable cues)
via FFmpeg (0 EUR Local Pipeline).
"""

import shutil
import subprocess
import sys
import wave
from pathlib import Path
import numpy as np

TMP_DIR = Path("/tmp/dimenticanza_audio_build")
MUSIC_OUT = Path("assets/audio/music")
AMBIENT_OUT = Path("assets/audio/ambient")
EXACT_LOOP_SEC = 32.0 * (60.0 / 84.0)
SR = 44100


def run_cmd(cmd: list[str]) -> None:
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if proc.returncode != 0:
        print(f"ERROR running {' '.join(cmd)}:\n{proc.stderr}", file=sys.stderr)
        sys.exit(proc.returncode)


def wrap_tail_for_seamless_loop(in_wav: Path, out_wav: Path, loop_sec: float) -> None:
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
        af = "aecho=0.80:0.90:140|310:0.45|0.28,lowpass=f=480,highpass=f=24"
        target_lufs = "-19"
    else:
        af = "aecho=0.80:0.82:54|122:0.28|0.16,lowpass=f=3600,highpass=f=24"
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


def master_ambient_cues() -> None:
    AMBIENT_OUT.mkdir(parents=True, exist_ok=True)
    raw_amb_dir = TMP_DIR / "raw_ambient"
    for wav_file in sorted(raw_amb_dir.glob("amb_*.wav")):
        out_ogg = AMBIENT_OUT / f"{wav_file.stem}.ogg"
        # Long cavernous gothic reverb + dark low-pass ceiling + soft edge fade
        af = "aecho=0.80:0.88:125|280|470:0.46|0.30|0.18,lowpass=f=2400,highpass=f=28,loudnorm=I=-20:TP=-2.0:LRA=14"
        run_cmd([
            "ffmpeg", "-y", "-i", str(wav_file),
            "-af", af,
            "-c:a", "libvorbis", "-q:a", "4",
            str(out_ogg),
        ])
        print(f"[audio_convert] Mastered ambient cue {out_ogg}")


def main() -> None:
    if not shutil.which("ffmpeg"):
        print("ERROR: ffmpeg not found in PATH", file=sys.stderr)
        sys.exit(1)

    master_music("bgm_exploration")
    master_music("bgm_combat")
    master_ambient_cues()
    print("[audio_convert] All W08-D 2-layer generative ambient & industrial combat assets mastered.")


if __name__ == "__main__":
    main()
