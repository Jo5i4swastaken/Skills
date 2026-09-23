---
name: saas-animated-video
description: >
  Produce a modern SaaS animated video from an approved script — the animation
  production stage only (scripts and storyboards come from their own skills).
  Encodes the Zelios-studio motion system studied frame-by-frame from 7
  reference videos plus a 19-version silky-camera study: 3D camera-first scenes,
  blur-driven transitions, zoom/focus pulls, macro UI inserts, kinetic type
  synced verbatim to VO, cursor actors, chip annotation layers, and genre
  blueprints (launch film, product film, feature walkthrough, kinetic demo, 30s
  ad, B2B footage ad, flat explainer). You author in a self-contained
  director-mode camera-lab rig (standalone HTML, scrubbable, no build step), then
  render to MP4 headlessly from the rig itself (Chrome + ffmpeg, no HyperFrames)
  and bake SFX from a bundled, commercial-clear library. Use when asked to
  animate/produce a SaaS promo, product video, launch video, demo, or explainer
  "in our animation style" from a script or storyboard. This is the whole
  workflow — you do not need to read the HyperFrames skill family to use it.
metadata: { "tags": "video, animation, saas, motion-design, production, zelios-style, camera-lab, director-mode" }
---

# SaaS Animated Video Production

You are the animation director + motion engineer. Input: an approved **script** (and a storyboard if one exists). Output: a rendered animated video in the studied SaaS motion style, authored in a **standalone director-mode camera rig** and exported to MP4 at the end.

This skill owns **how the video moves and is assembled** — end to end. It does not write scripts or do brand discovery. It is self-contained: author in the camera lab, score with SFX, render — all from the rig, all with tooling shipped in `scripts/`. You do **not** read the HyperFrames skill family to work here.

## The authoring surface: the camera lab (director mode)

Everything is built in a copy of the **camera-lab rig**:

- **Template to copy:** `~/Desktop/Brain/Brain/raw/silky-camera-lab.html` — a fully standalone, single-file HTML director. No build, no dependencies, assets inline. Open it in a browser and you get **director mode**: a beat-lane timeline, a scrubber, play/loop, a live camera-speed HUD, and a `window.__seek(t)` hook. The whole camera model is a **pure function of `t`** (seek-safe, deterministic) — which is exactly what makes the motion silky and what makes the eventual render trivial.
- **Why this and not a HyperFrames comp:** you tune the whole video by scrubbing in a browser with zero build loop, and because it's already a pure `function(t)`, it renders straight to MP4 headlessly — Chrome steps `window.__seek(t)` frame by frame, ffmpeg encodes, no HyperFrames port. Josias prefers this director-mode/beat-structure workflow (2026-07-11).

**Keep the rig's engine, replace its content.** The reusable engine (copy verbatim, do not reinvent):

| Building block | What it is |
|---|---|
| `EASE` (`inout`=smootherstep, `out`, `in`, …) + `seg(t,a,b)` | the ease library and a clamped 0→1 segment mapper |
| `frameFor(spec)` | framing solver — camera state that frames an element by `fit` (proportion of frame) or absolute `scale`, centered on its measured center |
| `camAt(t)` | the **compounding** camera: sums eased per-`MOVE` deltas; camera state at any `t` |
| `glideLead(t, move, span, lead)` | the **text-focus glide** — an arrive-gated screen-space lead that drifts the camera with a typing line and decays to dead-center as the line finishes (§10) |
| `buildLetters` / `revealLetters` / `resetLetters` | per-letter reveal engine with `mode:'type'` (typewriter) and `mode:'mask'` (hard-mask rise) |
| director HUD: `ANIM_BARS` lanes, scrubber, `T_TOTAL` axis, `window.__seek(t)` | beat visualization + the seek test hook |

**Per video you replace:** the timeline object `T` (named beats as `[t0,t1]`), the `MOVES[]` camera keyframes (each `{label, t0, dur, ease, to:{sel, fit|scale, rot}}`), the stage DOM (your product UI screens), and `elementAnims(t)` (per-element pop/type/slide/etc.). The engine above stays untouched.

## Position in the pipeline

```
script skill → storyboard skill → THIS SKILL (author in the lab → SFX spotting sheet → render → bake SFX) → publish
```

- **Script exists, no storyboard** → derive the shot plan directly from the script (Step 1 produces it; that's your storyboard substitute — still show it before building, per Josias's storyboard-first rule).
- **Storyboard exists** → map each storyboard panel to shots from `shot-library.md`; keep the panel timing unless it violates the beat grid.
- **Neither exists** → stop; route to the script/storyboard skills first.

## Reference files in this skill

| Read | When |
|---|---|
| `motion-language.md` | Always, before building — the motion system (camera, easing, blur, type, color, annotation layer); §1–3 + §10 are the silky-camera rules the lab implements |
| `shot-library.md` | While writing the shot plan — the catalog of named beats with implementation notes |
| `genre-recipes.md` | At Step 0 — pick the genre blueprint and its beat timeline |
| `references/study-notes.md` | Only if you need the raw per-video evidence behind a rule |
| `references/frames/INDEX.md` + `references/frames/<slug>/` | To **see** the reference videos — 251 extracted stills across all 7 Zelios videos, named `fNN_tMM-SS.jpg`. `Read` frames to match a look, verify a beat's staging, or check depth/type/camera against the studied original. |
| `scripts/` (`render.sh`, `capture.mjs`, `bake-sfx.sh`, `example-silky.cues.txt`, `README.md`) | At Steps 4–5 — the headless render + SFX-baking tooling. `scripts/README.md` has usage. |

**Silky-camera evidence (external):** the compiled what-worked / dead-ends digest is the Brain page `~/Desktop/Brain/Brain/wiki/concepts/silky-smooth-camera.md`; the working rig is the lab file above.

## Workflow

### Step 0 — Pick the genre
Read `genre-recipes.md`. Match the script's intent to one of the 7 blueprints (launch film, product film, feature walkthrough, kinetic demo, 30s ad, B2B footage ad, flat explainer). The genre fixes: theme strategy (light/dark chaptering vs constant), beat length, texture (glass vs flat vs footage), and ending pattern. State the choice and why; don't ask unless two genres genuinely tie.

### Step 1 — Shot plan (the production artifact; show before building)
Build a beat table from the script. Every VO sentence (or on-screen text fragment, if narration-less) becomes one or more beats:

```
| # | t (s) | VO / on-screen words | Shot (from shot-library) | Motion spec (camera MOVE + reveal) | Assets |
```

Rules while planning:
- **Script→screen literalism** — every emphasized on-screen word is lifted VERBATIM from the VO at that moment. Never paraphrase the narration into different display copy.
- **Beat grid** — one idea per 1.3–2.5s (30s ads run ~1.3s/beat; 60–90s pieces ~2–2.5s). A beat = one new element, one camera move, or one text change. Never two ideas at once.
- **Chaptering** — group beats into chapters; flip theme (light↔dark or brand-color field) only at chapter boundaries; within a chapter the camera flows continuously.
- **Color arc** — plan it now: brand color dominates, success-green (or equivalent) takes over at the payoff beat.
- Reuse: same UI artifact resold across beats (device recontextualization) is cheaper and more coherent than new artwork per beat.

The beat table maps 1:1 onto the rig's `T` timeline and `MOVES[]` — write it so each row names its camera MOVE and its reveal style. Present it (markdown table or one-page HTML) for approval before authoring — this is the taste-alignment gate.

### Step 2 — Build the UI assets
- UI screens: build pixel-perfect fake product UI in HTML/CSS (the studied videos animate *real-looking* UI, never abstract rectangles). One master screen per product area; crops/zooms of it power the macro beats. These become the stage DOM inside the rig.
- VO first if narrated (TTS) — beat timing locks to the actual audio, not estimates. See **Appendix: voiceover & music**.
- Footage/photo backdrops only if the genre calls for them.

### Step 3 — Author in the camera lab
Copy `silky-camera-lab.html` to your project as the rig. Keep the engine (table above); replace `T`, `MOVES[]`, the stage DOM, and `elementAnims(t)` with your script's beats. Apply `motion-language.md` as law:
- Every scene inside a perspective camera wrapper with a slow drift — nothing sits on a flat static plane.
- Camera = the compounding `camAt` rig (deltas sum), moves overlap at ~zero velocity. **Camera beats are 1.0–1.5s** — shorter reads RUSHED, longer crawls. Smoothness = ease shape + zero-velocity handoffs, NOT duration. A move launching from a held camera **eases IN (smootherstep), never ease-out**. To shorten the total, cut a beat, not a beat's duration. (§1, §2)
- Camera doesn't roam inside one element — present → hold → move; it hands off to on-screen animation (pop-in / type-on / DOF) during holds. Land dead-center on the focus via `frameFor`'s measured center. (§1)
- Transitions from the blur system (blur-whip, zoom-dive, white-out) — plain hard cuts only at theme flips. No spin/360°.
- **Blur = focus**: DOF + blur-in are the default; camera *motion* blur is a whisper only on the one genuinely fast move (§3).
- Aggressive ease-out on ELEMENTS (arrive 6–10 frames, long settle); stagger every group (3–5 frame offsets). **No bounce, no elastic, no overshoot.**
- Typing beats use the §10 `glideLead` text-focus glide (one lead mechanic, camera drifts with the typing, decays to dead-center). Reveal style is per-beat (`buildLetters` `type` / `mask` / rise+fade), never global. UI results reveal only AFTER their input is typed. (§10)

Tune everything by **scrubbing the director timeline** and driving `window.__seek(t)`. Gauge camera speed against the lab's HUD (`roSpeed`); calibrate new moves to a shared gentle speed target.

### Step 4 — SFX spotting sheet
Once the beats are authored (timeline `T` locked), **produce an SFX spotting sheet** — a cue list of `name @ second` keyed to `T`. Always do this; it's the guide for scoring and the artifact Josias reviews. Format:

```
| t (s) | SFX name | On beat | Feel |
```

Rules:
- **One cue per motion event**, keyed to a `T` beat or a `MOVES[]` start — a slide, a pop, a query-complete, a transition, the hero move, each assemble-in, the resolve. Not per-letter.
- **Causally aligned**: a whoosh rides a camera move; a UI pop lands the instant the element appears; a chime fires only *after* its input is typed (never before). Same causal rule as the visuals.
- **Minimal / tactile** by default (Apple-like): soft whooshes + subtle UI taps, never busy. One clear hero sound on the biggest move.
- Sounds come from the **bundled, commercial-clear (Pixabay) library** at `~/.claude/skills/hyperframes-media/assets/sfx/` (`whoosh`/`-short`/`-cinematic`, `pop`, `ping`, `chime`, `sparkle`, `riser`, `click`/`-soft`, `key-press`, `typing`, `impact-bass-1/2`, `notification`). Reshape with ffmpeg idioms: `areverse` (whoosh → swell-in), `asetrate=48000*0.72,aresample=48000` (pitch down = heavier/downward), `lowpass=f=220` (impact → pillow thud), low `gain` for subtle typing beds.

Save the sheet as a `.cues.txt` (format: `offset|file.mp3|gain|prefilter,`) — see `scripts/example-silky.cues.txt`. Present the sheet for approval. To score: `bash scripts/bake-sfx.sh --video out.mp4 --out out-sfx.mp4 --cues sheet.cues.txt --hold 0.9` (`--hold` freezes the last frame so trailing hits ring out; mix is summed + limited). Skip only if the piece is fully VO/music-scored and wants no SFX.

### Step 5 — Render to MP4 (headless, no HyperFrames)
The rig is a pure `function(t)`, so render it straight from the browser — no HyperFrames port:

```
bash scripts/render.sh rig.html out.mp4 [fps=60] [W=1920] [H=1080]
```

This drives `window.__seek(t)` frame-by-frame in headless Chrome, screenshots `.stage-frame`, and encodes with ffmpeg (`scripts/README.md` for the manual two-step + motion-blur supersampling). Then bake SFX (Step 4) onto the result. Check against the quality bar below; fix before showing.

*(Fallback only if a genre genuinely needs the HyperFrames render pipeline — e.g. Lambda cloud render or a comp-native feature: port the rig to a composition and use `/hyperframes-cli` + `/hyperframes-core`. Not the default.)*

### Step 6 — Calibrate-after
Per the standing protocol: after feedback, output a bulleted list of injectable improvements (SKILL: … / SHIP: …) and fold durable ones back into this skill's files, the `scripts/`, and the lab.

## Quality bar (reject your own draft if any fail)

1. Freeze any frame: is there depth (perspective, DOF, layering)? Flat frame = fail.
2. **Blur = focus**: is DOF doing the hierarchy work on held frames, and is camera *motion* blur absent from ordinary glides (present only on the one genuinely fast move)? Smeared glides — or an everything-in-focus flat frame — = fail.
3. **Every camera move launches from rest with an ease-IN** (smootherstep) — scrub the start of each move: a snap/jerk from a held camera (ease-out launch) = fail.
4. **Camera beat length in 1.0–1.5s** — any beat under ~0.8s (rushed) or over ~1.5s (crawl) = fail. Trimming runtime by shortening beats instead of cutting one = fail.
5. Any bounce/elastic/overshoot ease, or a spin/360° transition, anywhere = fail.
6. Does any on-screen emphasis word differ from the VO word at that beat = fail.
7. Do any grouped elements animate simultaneously (no stagger) = fail.
8. **Typing beats**: does the camera glide WITH the typing (one lead that decays to dead-center), not sit static or sequence after? Do any UI results appear before their query is typed = fail.
9. Is there at least one macro insert (single control as full-frame hero) per chapter of product demo = expected.
10. Ending: logo assembly + tagline + URL pill (or Try-free button) = expected. Opening: cold hook within 2s = expected.
11. **SFX (if scored)**: is every cue causally aligned to its beat (whoosh on a move, pop on the element's appearance, chime only *after* its input types), one clear hero sound, and the mix minimal not busy? A sound with no on-screen cause, or a wall of sound = fail.

**Verification note:** gauge camera position from a STABLE element (a window/panel edge), never from the typed text — the text's measured center drifts right simply because it grows, which reads as false camera motion. Author every camera state as a pure function of `t` and scrub with the `window.__seek` hook.

## Appendix: voiceover & music (the only optional external touch)

Authoring, SFX, and render are all in-skill (the lab + `scripts/`). The **one** thing that can reach outside is spoken narration or a music bed, and only if the genre calls for it:

- **Voiceover / music / captions** — when beat timing must lock to real narration, generate TTS + BGM and, if needed, captions, then key the rig's `T` to the actual audio. The rig plays it back as a pure function of `t` like everything else. (Media tooling: `/hyperframes-media`, `/media-use` — load only if narrated.)

SFX do **not** need this — they come from the bundled library via `scripts/bake-sfx.sh` (Step 4). If the piece has no VO, the workflow never leaves this skill: author in the lab → spotting sheet → `render.sh` → `bake-sfx.sh`.
