# Zelios reference frames — visual library

Extracted stills from all 7 Zelios "Animated Video Production" reference videos —
the same corpus documented in `../study-notes.md`. Use these to **see** the actual
composition, depth, type treatment, and beat staging when planning or matching a
shot. The written beat analysis is in `../study-notes.md` (per-video, timestamped);
the pixels are here.

## How to use
- Each video has its own folder: `frames/<NN-slug>/`.
- Frame files are named `fNN_tMM-SS.jpg` — `NN` = chronological index, `MM-SS` =
  the timestamp in the source video. So `f14_t00-13.jpg` is the 14th frame, at 0:13.
- Each folder has a `frames.md` manifest (file → timestamp) so you can jump straight
  to a beat you read about in `study-notes.md`.
- Frames are 768px wide (on-screen UI text is legible). `Read` any frame path to view it.

## Videos

| Folder | Video | ID | Dur | Genre | Frames |
|--------|-------|----|-----|-------|--------|
| `01-allfred-howto` | How To Video for SaaS \| Allfred | `EvW87bqM968` | 86s | feature walkthrough / how-to | 43 |
| `02-lovio-launch` | AI SaaS Product Launch Video Ad \| Lovio | `z9Zt8-PdZ4g` | 73s | cinematic launch film | 37 |
| `03-lovio-product` | Best AI Product Video for SaaS \| Lovio | `pZv7me6dFns` | 53s | premium product film | 27 |
| `04-ibanpay-fintech` | SaaS Demo Video Example (Fintech) | `wwIt5ZvROrs` | 48s | narration-less kinetic demo (quality bar) | 39 |
| `05-langease-launch` | Best SaaS Product Launch Ad \| LangEase | `SgmuplXU2iY` | 33s | 30s punchy launch ad | 30 |
| `06-langease-b2b` | B2B Corporate Video Ad \| LangEase | `-uHLJY66PDM` | 32s | B2B footage + demo ad | 38 |
| `07-storetrack-explainer` | Product Explainer Video for SaaS \| StoreTrack | `M8tXsQ34f30` | 73s | flat-design explainer | 37 |

**Total: 251 frames (~5.4 MB).**

## Sampling notes
- `01`, `02`, `03`, `07` — uniform sample, 1 frame / 2s (their smooth continuous-camera
  transitions have few hard cuts, so scene detection under-samples them).
- `04`, `05`, `06` — scene-aware sample (hard-cut-heavy; near-duplicates dropped).
- Source: `yt-dlp` + `ffmpeg`, ≤720p. No video files are kept here — stills only.

To regenerate or extend, re-run `/watch` on the IDs above and copy frames back into
these folders (see the extraction scripts approach in study-notes provenance).
