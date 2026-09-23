#!/bin/bash
# Bake an SFX spotting sheet into a video: each cue → a real sound, placed at its second,
# mixed (summed + limited), muxed onto the video. Optional end-hold so the last hit rings.
#
# Usage:
#   bake-sfx.sh --video in.mp4 --out out.mp4 --cues cues.txt [--sfxdir DIR] [--hold 0.9]
#
# cues.txt — one cue per line:   offset_s | file.mp3 | gain | prefilter(optional, trailing comma)
#   0.00|whoosh-short.mp3|0.85|
#   0.46|impact-bass-1.mp3|0.40|atrim=0:0.7,asetpts=PTS-STARTPTS,lowpass=f=220,
#   2.12|whoosh-short.mp3|0.32|areverse,lowpass=f=1400,
#   3.90|whoosh-short.mp3|0.42|asetrate=48000*0.72,aresample=48000,
# Blank lines and lines starting with # are ignored.
#
# Default --sfxdir is the bundled, commercial-clear (Pixabay) library shipped with
# /hyperframes-media: ~/.claude/skills/hyperframes-media/assets/sfx
set -euo pipefail

VIDEO="" OUT="" CUES="" HOLD="0.9"
SFXDIR="$HOME/.claude/skills/hyperframes-media/assets/sfx"
while [ $# -gt 0 ]; do case "$1" in
  --video) VIDEO="$2"; shift 2;; --out) OUT="$2"; shift 2;;
  --cues) CUES="$2"; shift 2;; --sfxdir) SFXDIR="$2"; shift 2;;
  --hold) HOLD="$2"; shift 2;; *) echo "unknown arg: $1"; exit 1;; esac; done
: "${VIDEO:?--video required}" "${OUT:?--out required}" "${CUES:?--cues required}"

WORK="$(mktemp -d)"; CUEWAV="$WORK/cues"; mkdir -p "$CUEWAV"
VDUR="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$VIDEO")"
TOTAL="$(awk "BEGIN{print $VDUR + $HOLD + 0.3}")"   # audio bed length (trimmed at mux)

i=0; INPUTS=()
while IFS='|' read -r off file gain filt; do
  [ -z "${off// }" ] && continue
  case "$off" in \#*) continue;; esac
  ms=$(awk "BEGIN{printf \"%d\", $off*1000}")
  out="$CUEWAV/c$(printf '%02d' $i).wav"
  ffmpeg -y -i "$SFXDIR/$file" \
    -af "aresample=48000,aformat=channel_layouts=stereo,${filt}volume=${gain},adelay=${ms}|${ms}" \
    -ar 48000 -ac 2 "$out" -loglevel error
  INPUTS+=("-i" "$out"); i=$((i+1))
done < "$CUES"
[ "$i" -eq 0 ] && { echo "no cues parsed from $CUES"; exit 1; }

ffmpeg -y "${INPUTS[@]}" \
  -filter_complex "amix=inputs=${i}:normalize=0:duration=longest,alimiter=limit=0.92,aresample=48000,atrim=0:${TOTAL}" \
  -ar 48000 -ac 2 "$WORK/master.wav" -loglevel error

# end-hold (freeze last frame) so trailing hits ring out, then mux
ffmpeg -y -i "$VIDEO" -vf "tpad=stop_mode=clone:stop_duration=${HOLD}" \
  -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p "$WORK/hold.mp4" -loglevel error
ffmpeg -y -i "$WORK/hold.mp4" -i "$WORK/master.wav" -map 0:v:0 -map 1:a:0 \
  -c:v copy -c:a aac -b:a 256k -shortest -movflags +faststart "$OUT" -loglevel error
rm -rf "$WORK"
echo "baked $i cues → $OUT"
ffmpeg -i "$OUT" -af volumedetect -f null - 2>&1 | grep -E 'mean_volume|max_volume'
