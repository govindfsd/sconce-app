#!/usr/bin/env bash
# Regenerates the mock camera media in internal/assets/media. Needs ffmpeg with libx264.
# The output is committed, so most developers never need to run this.
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)/internal/assets/media"
mkdir -p "$out/frames"
rm -f "$out"/frames/*.jpg
src="testsrc2=size=1280x720:rate=15:duration=8"
label="drawtext=text='Sconce mock camera':fontcolor=white:fontsize=36:box=1:boxcolor=black@0.5:x=24:y=24"

# WebRTC samples: H.264 Constrained Baseline, Annex B, one slice per frame, keyframe every 2 s.
enc() { # name width height fps kbps
  ffmpeg -loglevel error -y -f lavfi -i "$src" -vf "$label,scale=$2:$3,fps=$4" \
    -c:v libx264 -profile:v baseline -level 3.1 -pix_fmt yuv420p -x264-params "slices=1:keyint=$(( $4 * 2 )):min-keyint=$(( $4 * 2 )):scenecut=0:bframes=0" \
    -b:v "$5k" -maxrate "$5k" -bufsize "$(( $5 * 2 ))k" -an -f h264 "$out/live_$1.h264"
}
enc low 640 360 8 300
enc medium 960 540 12 600
enc high 1280 720 15 1200

# MJPEG frames for local live view and snapshots (640x360, 10 fps, 5 s loop).
ffmpeg -loglevel error -y -f lavfi -i "testsrc2=size=640x360:rate=10:duration=5" \
  -vf "drawtext=text='Sconce mock camera':fontcolor=white:fontsize=20:box=1:boxcolor=black@0.5:x=12:y=12" \
  -q:v 7 "$out/frames/%03d.jpg"

# Event clip: 10 s MP4 with moov atom first.
ffmpeg -loglevel error -y -f lavfi -i "testsrc2=size=960x540:rate=12:duration=10" \
  -vf "drawtext=text='Sconce mock event clip':fontcolor=white:fontsize=28:box=1:boxcolor=black@0.5:x=18:y=18" \
  -c:v libx264 -profile:v main -pix_fmt yuv420p -b:v 800k -movflags +faststart -an "$out/clip.mp4"

du -sh "$out"; ls "$out"
