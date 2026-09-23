#!/bin/bash
# End-to-end headless render for a camera-lab rig: capture frames → encode MP4.
# Zero HyperFrames. Uses your installed Chrome + ffmpeg.
#
# Usage: render.sh <rig.html> <out.mp4> [fps=60] [W=1920] [H=1080]
set -euo pipefail
LAB_IN="${1:?usage: render.sh <rig.html> <out.mp4> [fps] [W] [H]}"
OUT="${2:?output .mp4 required}"
FPS="${3:-60}"; W="${4:-1920}"; H="${5:-1080}"
DIR="$(cd "$(dirname "$0")" && pwd)"
LAB="$(cd "$(dirname "$LAB_IN")" && pwd)/$(basename "$LAB_IN")"
WORK="$(mktemp -d)"
CACHE="$HOME/.cache/saas-video-render"   # puppeteer-core cached here so we install once

mkdir -p "$CACHE"
if [ ! -d "$CACHE/node_modules/puppeteer-core" ]; then
  echo "installing puppeteer-core (one time) ..."
  (cd "$CACHE" && npm init -y >/dev/null 2>&1 && npm i puppeteer-core@23 >/dev/null 2>&1)
fi
cp "$DIR/capture.mjs" "$CACHE/capture.mjs"   # run from cache so the bare import resolves

node "$CACHE/capture.mjs" --lab "$LAB" --out "$WORK/frames" --fps "$FPS"
ffmpeg -y -framerate "$FPS" -i "$WORK/frames/f%04d.png" \
  -vf "scale=${W}:${H}:flags=lanczos,format=yuv420p" \
  -c:v libx264 -preset slow -crf 17 -movflags +faststart -r "$FPS" "$OUT" -loglevel error
rm -rf "$WORK"
echo "rendered → $OUT"
ffprobe -v error -show_entries format=duration:stream=width,height -of default=noprint_wrappers=1 "$OUT"
