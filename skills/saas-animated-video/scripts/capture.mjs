#!/usr/bin/env node
// Headless frame capture for a camera-lab rig (the /saas-animated-video authoring surface).
// Drives window.__seek(t) frame-by-frame in headless Chrome and screenshots ONE element
// into a PNG sequence — deterministic, exactly what the scrubber shows. Feed to ffmpeg.
//
// Why this exists: the rig is a pure function of t (seek-safe), so a browser can be stepped
// frame by frame and captured. No HyperFrames, no build — the whole video exports from the lab.
//
// Usage:
//   npm i puppeteer-core            # once, in the project (uses your installed Chrome)
//   node capture.mjs --lab rig.html [--out frames] [--fps 60] [--el .stage-frame]
//                    [--scale 2] [--total <seconds>] [--chrome <path>]
//
// Duration resolution order: --total  →  window.__duration / window.__TOTAL  →  #tcTot text  →  5.9
// Then encode, e.g.:
//   ffmpeg -y -framerate 60 -i frames/f%04d.png \
//     -vf "scale=1920:1080:flags=lanczos,format=yuv420p" \
//     -c:v libx264 -preset slow -crf 17 -movflags +faststart -r 60 out.mp4

import puppeteer from 'puppeteer-core';
import { mkdirSync, existsSync, rmSync } from 'node:fs';
import { resolve } from 'node:path';

function arg(name, def) {
  const i = process.argv.indexOf(`--${name}`);
  return i >= 0 && process.argv[i + 1] ? process.argv[i + 1] : def;
}

const LAB = arg('lab', '');
if (!LAB) { console.error('ERROR: --lab <file.html> is required'); process.exit(1); }
const LAB_URL = 'file://' + resolve(LAB);
const OUT = resolve(arg('out', 'frames'));
const FPS = parseInt(arg('fps', '60'), 10);
const EL = arg('el', '.stage-frame');
const SCALE = parseFloat(arg('scale', '2'));
const TOTAL_ARG = arg('total', '');
const CHROME = arg('chrome',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome');

if (existsSync(OUT)) rmSync(OUT, { recursive: true, force: true });
mkdirSync(OUT, { recursive: true });

const browser = await puppeteer.launch({
  executablePath: CHROME,
  headless: 'shell',
  args: ['--no-sandbox', '--force-color-profile=srgb', '--hide-scrollbars', '--disable-gpu'],
});
const page = await browser.newPage();
await page.setViewport({ width: 1240, height: 900, deviceScaleFactor: SCALE });
await page.goto(LAB_URL, { waitUntil: 'networkidle0' });
await page.waitForFunction('typeof window.__seek === "function"', { timeout: 15000 });

// Director-HUD overlays live INSIDE the stage frame but are not part of the video —
// strip them for capture: the scene tag (.letterbox-label) and anything marked data-hud-only.
await page.evaluate(() => {
  document.querySelectorAll('.letterbox-label, [data-hud-only]')
    .forEach((el) => { el.style.display = 'none'; });
});

const T_TOTAL = TOTAL_ARG ? parseFloat(TOTAL_ARG) : await page.evaluate(() => {
  if (typeof window.__duration === 'number') return window.__duration;
  if (typeof window.__TOTAL === 'number') return window.__TOTAL;
  const el = document.getElementById('tcTot');   // lab's timecode-total readout
  return el ? parseFloat(el.textContent) : 5.9;
});
console.log('T_TOTAL =', T_TOTAL, 'fps =', FPS, 'element =', EL);

const frameEl = await page.$(EL);
if (!frameEl) { console.error(`ERROR: element "${EL}" not found`); await browser.close(); process.exit(1); }
console.log('box', await frameEl.boundingBox());

const total = Math.round(T_TOTAL * FPS);
for (let i = 0; i <= total; i++) {
  const t = Math.min(i / FPS, T_TOTAL);
  await page.evaluate((tt) => window.__seek(tt), t);
  await frameEl.screenshot({ path: `${OUT}/f${String(i).padStart(4, '0')}.png` });
  if (i % 30 === 0) console.log(`frame ${i}/${total}  t=${t.toFixed(3)}`);
}
console.log('captured', total + 1, 'frames →', OUT);
await browser.close();
