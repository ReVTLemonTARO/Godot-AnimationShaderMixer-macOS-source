#!/usr/bin/env python3
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


def run(cmd: list[str]) -> None:
    print("+ " + " ".join(cmd), flush=True)
    subprocess.run(cmd, check=True)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Encode transparent WebM, ProRes 4444 MOV, and size-capped GIF from PNG frames.")
    parser.add_argument("--input-dir", required=True)
    parser.add_argument("--prefix", default="frame_")
    parser.add_argument("--fps", type=int, default=24)
    parser.add_argument("--output-dir", required=True)
    parser.add_argument("--max-gif-mb", type=float, default=8.0)
    parser.add_argument("--gif-min-scale-before-fps", type=float, default=0.75)
    parser.add_argument("--gif-min-fps", type=int, default=8)
    parser.add_argument("--gif-fixed-fps", type=int, default=0)
    parser.add_argument("--ffmpeg", default="ffmpeg")
    parser.add_argument("--basename", default="mixed")
    parser.add_argument("--start-number", type=int, default=0)
    return parser.parse_args()


def encode_webm(ffmpeg: str, pattern: str, fps: int, out: Path, start_number: int) -> None:
    run([
        ffmpeg, "-y",
        "-framerate", str(fps),
        "-start_number", str(start_number),
        "-i", pattern,
        "-c:v", "libvpx-vp9",
        "-pix_fmt", "yuva420p",
        "-auto-alt-ref", "0",
        "-b:v", "0",
        "-crf", "28",
        str(out),
    ])


def encode_mov(ffmpeg: str, pattern: str, fps: int, out: Path, start_number: int) -> None:
    run([
        ffmpeg, "-y",
        "-framerate", str(fps),
        "-start_number", str(start_number),
        "-i", pattern,
        "-c:v", "prores_ks",
        "-profile:v", "4",
        "-pix_fmt", "yuva444p10le",
        str(out),
    ])


def encode_gif_attempt(
    ffmpeg: str,
    pattern: str,
    source_fps: int,
    output_fps: int,
    scale: float,
    colors: int,
    out: Path,
    start_number: int,
) -> None:
    vf_scale = f"scale=iw*{scale}:ih*{scale}:flags=lanczos"
    with tempfile.TemporaryDirectory() as tmp:
        palette = Path(tmp) / "palette.png"
        run([
            ffmpeg, "-y",
            "-framerate", str(source_fps),
            "-start_number", str(start_number),
            "-i", pattern,
            "-vf", f"fps={output_fps},{vf_scale},palettegen=max_colors={colors}:reserve_transparent=1:stats_mode=diff",
            str(palette),
        ])
        run([
            ffmpeg, "-y",
            "-framerate", str(source_fps),
            "-start_number", str(start_number),
            "-i", pattern,
            "-i", str(palette),
            "-lavfi", f"fps={output_fps},{vf_scale}[x];[x][1:v]paletteuse=dither=sierra2_4a:diff_mode=rectangle",
            str(out),
        ])


def encode_gif_capped(
    ffmpeg: str,
    pattern: str,
    base_fps: int,
    out: Path,
    max_bytes: int,
    start_number: int,
    min_scale_before_fps: float,
    min_fps: int,
    fixed_fps: int,
) -> tuple[int, float, int, int]:
    colors_steps = [256, 192, 128, 96, 64, 48, 32]
    scale_steps = [1.0, 0.875, 0.75, 0.625, 0.5, 0.375, 0.25]
    fps_steps = [fixed_fps if fixed_fps > 0 else base_fps]

    if fixed_fps <= 0:
        for divisor in [2, 3, 4]:
            next_fps = max(min_fps, round(base_fps / divisor))
            if next_fps not in fps_steps:
                fps_steps.append(next_fps)

    attempt = 0
    best_tmp = out.with_suffix(".best.gif")
    best_size = 0

    protected_scales = [scale for scale in scale_steps if scale >= min_scale_before_fps]
    fallback_scales = [scale for scale in scale_steps if scale < min_scale_before_fps]
    scale_groups = [protected_scales, fallback_scales]

    # Keep resolution above the threshold before sacrificing FPS. If that still fails,
    # continue into smaller scales as a last resort.
    for scales in scale_groups:
        if not scales:
            continue
        for fps in fps_steps:
            for scale in scales:
                for colors in colors_steps:
                    attempt += 1
                    tmp_out = out.with_suffix(f".attempt-{attempt}.gif")
                    encode_gif_attempt(ffmpeg, pattern, base_fps, fps, scale, colors, tmp_out, start_number)
                    size = tmp_out.stat().st_size
                    print(f"gif attempt {attempt}: fps={fps} scale={scale} colors={colors} size={size}", flush=True)

                    if best_size == 0 or size < best_size:
                        shutil.copyfile(tmp_out, best_tmp)
                        best_size = size

                    if size <= max_bytes:
                        tmp_out.replace(out)
                        cleanup_attempts(out)
                        if best_tmp.exists():
                            best_tmp.unlink()
                        return attempt, fps, scale, colors

                    tmp_out.unlink(missing_ok=True)

    shutil.copyfile(best_tmp, out)
    best_tmp.unlink(missing_ok=True)
    cleanup_attempts(out)
    return attempt, fps_steps[-1], scale_steps[-1], colors_steps[-1]


def cleanup_attempts(out: Path) -> None:
    for path in out.parent.glob(out.stem + ".attempt-*.gif"):
        path.unlink(missing_ok=True)


def main() -> int:
    args = parse_args()
    ffmpeg = args.ffmpeg
    if shutil.which(ffmpeg) is None:
        print(f"ffmpeg not found: {ffmpeg}", file=sys.stderr)
        return 127

    input_dir = Path(args.input_dir)
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    frames = sorted(input_dir.glob(f"{args.prefix}*.png"))
    if not frames:
        print(f"No PNG frames found: {input_dir / (args.prefix + '*.png')}", file=sys.stderr)
        return 2

    pattern = str(input_dir / f"{args.prefix}%05d.png")
    webm = output_dir / f"{args.basename}.webm"
    mov = output_dir / f"{args.basename}.mov"
    gif = output_dir / f"{args.basename}.gif"
    max_bytes = int(args.max_gif_mb * 1024 * 1024)

    encode_webm(ffmpeg, pattern, args.fps, webm, args.start_number)
    encode_mov(ffmpeg, pattern, args.fps, mov, args.start_number)
    attempts, gif_fps, gif_scale, gif_colors = encode_gif_capped(
        ffmpeg,
        pattern,
        args.fps,
        gif,
        max_bytes,
        args.start_number,
        args.gif_min_scale_before_fps,
        args.gif_min_fps,
        args.gif_fixed_fps,
    )

    print("outputs:")
    print(f"  webm: {webm}")
    print(f"  mov:  {mov}")
    print(f"  gif:  {gif}")
    print(f"gif settings: attempts={attempts} fps={gif_fps} scale={gif_scale} colors={gif_colors}")
    if gif.stat().st_size > max_bytes:
        print(f"warning: GIF is still over target ({gif.stat().st_size} > {max_bytes}).")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
