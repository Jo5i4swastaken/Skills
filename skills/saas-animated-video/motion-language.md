# Motion Language — the Zelios system

The style is a **system, not a set of effects**: a small vocabulary strictly repeated, driven by a camera, unified by blur, synced verbatim to the script. Absence of the system (flat fades, default eases, no camera, no depth) reads as below-average editing regardless of layout quality.

## 1. Camera first

- Every scene lives inside a perspective wrapper (`perspective` + a `.camera` div) doing a **slow dolly/drift** (~1–3% scale or 10–30px translate over the beat). Objects barely self-animate; the camera does the work.
- **Camera = a compounding rig, NOT one div.** Model the camera as a base framing plus **cumulative per-move deltas that SUM** (nested nulls in AE terms). A single flat camera div cannot overlap moves — and overlap is the mechanism the "silk" depends on.
- **Content-motivated framing.** Every move is justified by content: zoom to the word being typed, pan along the sentence, pull back to reveal the UI was on a device. Never "zoom in somewhere" for motion's sake. Land **dead-center on the focus**, measured by the focused element's OWN center (a left-aligned headline centered by its container lands off-center).
- **The camera does not roam inside a single element.** Present the line → HOLD → move to the next focus. During holds the camera hands off to on-screen animation (pop-in / type-on / DOF); it is not always moving.
- Camera moves between beats of the same chapter are **continuous** — the UI slides/zooms to its next framing rather than cutting. Sequential moves **overlap** (start the next before the previous fully settles) so velocity never returns to zero mid-sequence.
- Signature camera shots: zoom-dive INTO a screen until it fills frame; pull-back that reveals the UI was on a device; 3/4 tilt on forms; tunnel/corridor of devices; extreme macro on one control.
- HyperFrames: CSS 3D transforms on the camera rig, GSAP (or a pure `t`-driven solver); **pre-calculate coordinates — no tween-time measurement**, so every frame is a deterministic function of `t` (seek-safe / render-safe). See `motion-language.md` §10 and the reference rig for a worked `frameFor` + `camAt` solver.

## 2. Timing signature

**Element easing and camera easing are DIFFERENT — do not conflate them** (conflating them is what made the camera snap and read as slop).

**Elements** (text, chips, rows, toggles):
- **Aggressive ease-out**: arrive in 6–10 frames, settle long with residual drift (`expo.out`, `power4.out`; `expo.in` for exits).
- **Stagger everything**: 3–5 frame offsets per char/word/row/chip/toggle. Groups never animate simultaneously. Toggle cascades, chip pops, letter assembly — all staggered.

**Camera** (the "silky" formula — the hardest-won lesson of the whole study; full evidence: [[silky-smooth-camera]]):
- **Smoothness = ease shape + zero-velocity handoffs, NOT duration.** Short duration does not read as "fast" — it reads **RUSHED**. Do not chase smoothness by stretching time (it crawls) or speed by crushing time (it rushes).
- **Beat length = 1.0–1.5s per camera move.** Below ~0.8s = rushed; above ~1.5s = crawls. This band is both the floor for "not rushed" and the main lever for total runtime.
- **Ease by launch context.** A move that accelerates and decelerates mid-timeline → **smootherstep** (`p³(p(6p−15)+10)`, zero velocity at both ends). A move that **launches from a static/held camera → MUST ease-IN (smootherstep/`inout`), NEVER ease-out** — `ease-out` (`1−(1−p)³`) has *max* velocity at p=0 and snaps instantly from rest.
- **Overlap** sequential moves so they meet at ~zero velocity (smootherstep gives this free); only a whisper of overlap (~0.1s) — more overlap STACKS velocity and spikes the peak.
- **To shorten the total, cut a BEAT — never shorten a beat's duration.** Run camera motion concurrently with content and HOLD during secondary beats (see §1).
- Verify by measuring per-beat peak velocity (exclude neighbouring-move overlap); target a shared gentle peak across glides.
- **Banned everywhere**: bounce, elastic, back/overshoot eases; `repeat: -1`; symmetric ease-in-out on element entrances; spin/360° transitions.
- Hold beats: after a settle, let the camera breathe (scale 1.00→1.02) rather than freezing.

## 3. Blur is the master variable

**Blur = FOCUS, not camera speed** (Josias's single strongest correction). DOF + blur-in are the DEFAULT and do most of the work; camera *motion* blur is near-invisible — a whisper only on the one genuinely fast move (e.g. a zoom-out morph), never smeared across ordinary camera glides. Renders that lean on velocity/directional blur read as amateur.

| Blur type | Meaning | Use | Weight |
|---|---|---|---|
| DOF (gaussian on non-focus layers) | Hierarchy / focus | Blur the whole UI except the focused card; blur backdrops behind heroes; even **words of one sentence at different focus depths**. A pop-in element pulls the rest into DOF. | **Default — primary** |
| Blur-in | Entrance | Element arrives blurred → snaps crisp at settle | **Default** |
| Blur-out / white-out | Exit / transition | Dive-into-screen overexposes to white; pull-back recedes into depth fog | As transition calls |
| Directional/motion blur | Velocity | ONLY on the single genuinely fast move; peak blur coincides with peak velocity. Near-zero on normal glides. | **Sparing — whisper only** |

Implementation: `hyperframes-animation/techniques.md` §14 — velocity-mapped anisotropic SVG blur (`feGaussianBlur` via `attr:{stdDeviation:"40,0"}`) + supersample render (`-f 240` → ffmpeg `tmix=frames=8`). Keep entrance blur ≥22 on small text or don't whip small text. Exit-before-enter overlap ≤3 frames at peak smear.

## 4. Typography

- Base: bold neutral sans (Inter-class), tight leading, sentence-case or caps for banners.
- **Two-tone color coding**: the key word of each line gets the brand color, the rest stays near-black/white ("Turn **Books**", "Step 1 / **Project Details**").
- Optional **italic-serif accent** on the emotive word ("You *create it*", "Lovio *generates*") — premium-film genre only.
- **Type-on with caret** for prompts/inputs (techniques §7); variant: trailing characters fade toward the caret.
- **Highlighter swipe**: brand-color box sweeps behind a key phrase.
- Mixed-scale lines: tiny qualifier + giant keyword ("will you **create**").
- Kinetic entrances: words arrive with baseline offset + blur, staggered; NEVER typewriter-blink the whole line.
- Logo endings: letters assemble with stagger, or light-sweep reveal.

## 5. Color & theme architecture

- **Chaptering**: alternate light scenes ↔ dark scenes (or full-bleed brand-color fields) at chapter boundaries. Within a chapter, one theme.
- **Breathing backgrounds**: radial/aurora gradients that slowly move; never a flat static fill on hero beats (flat-explainer genre excepted — it uses flat brand fields deliberately).
- **Color arc**: brand color owns the body; success color (green) takes over at the payoff (checkmark draws itself → next text beat carries the green). Plan the arc in the shot plan.
- Accent glows: neon rim-light traces on badge pills; under-glows beneath CTAs; screen-glow when UI floats on dark.

## 6. The annotation layer (chips, pills, badges)

Floating white/black rounded pills with icon + label, popping in staggered next to UI or over footage:
- ✓ feature chips ("✓ Invoice"), role chips ("✓ Project Managers"), labeled callout cards with avatar chips.
- Badge pill with sparkle + descriptor under logos ("✦ AI-powered payment assistant").
- **URL pill** as the closing CTA (dark pill, types on: "product.io"), optionally a brand-color "Try free" button.
- Micro-confirms: small green pills near the cursor ("Link Copied!"), green check circles.

## 7. Cursor as actor

The product is *performed*, not screenshotted:
- Colored arrow cursors + avatar chips = named actors (different colors per persona: PM orange, CFO yellow…).
- Hand cursor clicks buttons, drags blocks, picks dropdown options; selected states flash brand color.
- Form-fill choreography: fields fill sequentially, each value flashing a brand-tint sweep, synced to VO listing the fields.
- Simulated states get their own beats: uploading %, "Generating… 65%", "Done" + confetti, approval rows checking off.

## 8. Audio contract

- Kinetic emphasis text/banners = **verbatim VO words at that timestamp**.
- Narration-less pieces: on-screen kinetic fragments carry the entire script; write them as VO-grade copy.
- Beat boundaries land on VO sentence boundaries (or musical hits if narration-less). Generate VO before locking timings.

## 9. Depth props & environments (genre-dependent)

- Glass/premium genres: frosted-glass UI panels (backdrop-blur), aurora backdrops, photoreal environments (concrete/plants/sky/hills) hosting UI, surreal device placements, 3D glyph props (giant `{ }`), abstract 3D beat near the end (bloom/flower).
- Flat explainer: flat vector fields, orbit diagrams, chat-bubble choreography, rounded road/pipe curves as background shapes.
- Footage genres: real footage full-bleed with chip overlays, diagonal split-screen wipes, brand glyph composited into the scene, UI floating over blurred footage.

## 10. Text-focus glide & reveal vocabulary (Bricks/Spotlight study)

Derived frame-by-frame from a 19-version rig reproducing the Bricks smooth-camera technique. Full evidence + dead ends: [[silky-smooth-camera]]. Reference implementation: `~/Desktop/Brain/Brain/raw/silky-camera-lab.html` (deterministic, seek-safe; `frameFor` solver + `camAt` + `glideLead`).

**Text-focus glide — ONE mechanic for every typing beat.** The camera arrives framing the text, then a typing-tied lead sits it on the line's START and decays to 0 as the line finishes — one continuous, monotonic drift landing dead-center exactly as typing ends. Use the *same* helper on every typed beat:
- `glideLead(t, move, span, lead)` — the camera sits `lead` (≈0.09 of frame width) LEFT of the focus at type-start, eases right (smootherstep), settles at 0 as the line completes. The drift is **subtle (~100px), not a full caret chase**.
- Do NOT add a separate screen-space "lead" term while the framing zoom aims at the line's center — the two fight and the camera wobbles ("starts left, jerks left"). One term, arriving at the text, decaying to center.
- Camera motion and typing run **concurrently**, never sequenced.

**Reveal vocabulary is per-BEAT, not global** — pick the reveal per beat; never apply one globally:
- **Typewriter** — chars pop in left→right via display-collapse (unrevealed chars occupy no width) + a caret appended last that rides the type position. Drive the blink deterministically from `t` (`(((t−start)*1.7)%1)<0.55 ? 1 : 0.12`), fade it at line end — a real CSS blink animation is NOT seek-safe. For prompts, queries, headlines being "typed."
- **Hard-mask rise** — each letter wrapped in an `overflow:hidden` mask, inner letter starts `translateY(112%)` (clipped below the baseline) and rises to 0, **no fade**. For a single emphatic payoff line. Size the mask to the natural line box so descenders aren't clipped at rest.
- **Kinetic rise+fade** — baseline offset + opacity + blur, staggered (§4) — the general-purpose entrance for non-typed text.

**UI reveal must be causally ordered to its input.** A search panel's results follow the typed query — they never precede it. Gate the result block to begin only once the first *related* word is typed, and grow it in (measured height 0→natural + a per-row cascade) rather than fading the whole panel at once. Reserve the panel's framing for its full height (measure once, before the reveal) so the camera target stays stable.

**Environment continuity & no spin.** The background/wallpaper never fades to black — it stays behind everything (occluded only when zoomed in) so the final composition sits on the original environment. Floating windows use a drop shadow, not a white outline. No 360° spin — the finale is a clean zoom-out morph.
