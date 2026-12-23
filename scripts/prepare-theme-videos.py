#!/usr/bin/env python3
"""Prepare official Omarchy theme videos for the J81's software renderer."""

import pathlib
import subprocess
import sys

src_root = pathlib.Path(sys.argv[1]).resolve()
out_root = pathlib.Path(sys.argv[2]).resolve()
out_root.mkdir(parents=True, exist_ok=True)
paths = sorted(p for p in src_root.glob('*/backgrounds/*/*.mp4') if p.is_file())
if not paths:
    raise SystemExit(f'No theme videos found under {src_root}')

for src in paths:
    rel = src.relative_to(src_root)
    dst = out_root / rel
    dst.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            'ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-i', str(src),
            '-map', '0:v:0', '-an', '-sn', '-dn',
            '-vf', 'fps=12,scale=960:960:force_original_aspect_ratio=decrease:force_divisible_by=2',
            '-c:v', 'libx264', '-preset', 'veryfast', '-tune', 'fastdecode',
            '-profile:v', 'baseline', '-level', '3.1', '-crf', '28',
            '-pix_fmt', 'yuv420p', '-movflags', '+faststart', str(dst),
        ],
        check=True,
    )
    print(rel, flush=True)

with (out_root/'manifest.tsv').open('w') as manifest:
    for video in sorted(out_root.glob('*/backgrounds/*/*.mp4')):
        fields = subprocess.check_output(
            [
                'ffprobe', '-v', 'error', '-select_streams', 'v:0',
                '-show_entries', 'stream=codec_name,width,height,avg_frame_rate',
                '-of', 'csv=p=0', str(video),
            ],
            text=True,
        ).strip()
        manifest.write(f'{video.relative_to(out_root)}\t{fields}\n')
print(f'converted={len(paths)}', flush=True)
