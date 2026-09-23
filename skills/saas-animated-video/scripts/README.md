# scripts/ — render & SFX for the camera-lab workflow

Reusable tooling for `/saas-animated-video`. The rig is a pure function of `t`, so it
exports headlessly with **zero HyperFrames** — just Chrome + ffmpeg.

## Render (headless capture)

```bash
bash scripts/render.sh rig.html out.mp4 [fps=60] [W=1920] [H=1080]
```

Drives `window.__seek(t)` frame-by-frame in headless Chrome, screenshots the `.stage-frame`
element, and encodes an MP4. Installs `puppeteer-core` once into `~/.cache/saas-video-render`
and uses your installed Google Chrome. For finer control call `capture.mjs` directly:

```bash
node scripts/capture.mjs --lab rig.html --out frames --fps 60 --el .stage-frame --scale 2
ffmpeg -y -framerate 60 -i frames/f%04d.png \
  -vf "scale=1920:1080:flags=lanczos,format=yuv420p" \
  -c:v libx264 -preset slow -crf 17 -movflags +faststart -r 60 out.mp4
```

Duration is read from `--total`, else `window.__duration` / `window.__TOTAL`, else the lab's
`#tcTot` readout, else 5.9s. Author a rig by copying `~/Desktop/Brain/Brain/raw/silky-camera-lab.html`.

## SFX spotting sheet → baked audio

Write a cue sheet (`offset_s | file.mp3 | gain | prefilter,`) keyed to the beat timeline `T`,
then bake it. Sounds come from the bundled, commercial-clear (Pixabay) library in
`/hyperframes-media` — no external calls.

```bash
bash scripts/bake-sfx.sh --video out.mp4 --out out-sfx.mp4 --cues cues.txt [--hold 0.9]
```

`--hold` freezes the last frame so trailing hits ring out. See `example-silky.cues.txt` for the
canonical shape (rise → settle → subtle typing → pop → ping → whooshes → shimmer → cinematic hero
whoosh on the morph → window snaps → resolve impact). Available sounds:

```
whoosh / whoosh-short / whoosh-cinematic · pop · ping · chime · sparkle · riser
click / click-soft · key-press · typing · impact-bass-1 / impact-bass-2 · notification
```

Processing idioms: `areverse` (a whoosh → a swell-in), `asetrate=48000*0.72,aresample=48000`
(pitch down = a heavier/downward hit), `lowpass=f=220` (soften an impact to a pillow thud),
low `gain` for subtle typing beds. Mix is summed then limited (`alimiter=limit=0.92`).
