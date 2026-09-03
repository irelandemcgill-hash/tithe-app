// Diff a simulator screenshot against its reference PNG.
//
//   npm i pixelmatch pngjs
//   node compare.mjs homeIdle
//   node compare.mjs --all
//
// Reads   build/shots/<node>.png   (from xcrun simctl io booted screenshot)
// Against ../reference/<node>.png
// Writes  build/diff/<node>.png    (differing pixels in magenta)
//
// Exit 1 if any screen is over threshold, so it can gate a commit.

import { readFile, writeFile, mkdir, readdir } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { resolve, join, basename } from 'node:path';
import { PNG } from 'pngjs';
import pixelmatch from 'pixelmatch';

const HERE = import.meta.dirname;
const REF = resolve(HERE, '..', 'reference');
const SHOTS = resolve(HERE, '..', '..', '..', 'build', 'shots');
const DIFF = resolve(HERE, '..', '..', '..', 'build', 'diff');

// Screens with placeholder photography get a looser bound.
const PHOTO = new Set(JSON.parse(
  existsSync(join(HERE, 'photo-screens.json')) ? await readFile(join(HERE, 'photo-screens.json'), 'utf8') : '[]'
));

// FD-11 (founder ruling, 2026-09-03): the gate widens from the original
// 1.0% (text) / 2.0% (photo) pair to photo/statement ≤4.5%, text/utility
// ≤2.5%. The ruling is explicit that the loop's attribution habit stays
// MANDATORY under the wider gate: any screen still over the OLD 1.0% floor
// — pass or fail under the new limit — must print a band-attribution
// REQUIRED notice (see the printBandAttribution call in the report loop
// below), so a widened threshold is never read as "stop looking." The
// notice does not itself fail the build; only crossing `limit(node)` does.
const BAND_ATTRIBUTION_FLOOR = 1.0;
const limit = node => (PHOTO.has(node) ? 4.5 : 2.5);

// --- Dynamic Island / status-bar mask (founder-approved 2026-09-02) ---------------------
// The reference PNGs are static design mockups: the status bar row (9:41, signal/wifi/
// battery glyphs) is hand-drawn and never renders a Dynamic Island. The simulator capture
// is the real iPhone 16 Pro chrome: it draws the actual black Dynamic Island capsule and a
// live battery glyph (e.g. the green charging icon), neither of which the mockup can match.
// This is expected, cosmetic OS-chrome noise, not a rendering defect in the app — the
// founder approved excluding it from the pixel diff on 2026-09-02.
//
// Bounds were measured, not guessed: a flood fill from a seed pixel inside the capsule on
// build/shots/homeIdle.png (1206x2622 device px, iPhone 16 Pro) over the region of pure
// RGB(0,0,0) pixels (the island is exactly black; the surrounding hero photo never is —
// its darkest pixels still carry a warm, non-neutral tint) found the capsule at
// x:[415,790] y:[42,151] device px. That's y-fraction 0.0158-0.0576 of the 2622px-tall
// capture. The exclusion below is expressed as a fraction of frame height so it applies
// to every screen/resolution in this comparison set, not just homeIdle's 804x1750 grid:
// full width, top 7% of the frame (~122px of 1750) — enough to cover the island plus the
// time/signal/wifi/battery glyphs on either side of it, with an 18px margin below the
// island's measured bottom before the next real content (the "Thursday, Aug 28" date
// label, confirmed to start at ref-row 138/1750) begins.
const MASK_TOP_FRACTION = 0.07;

// --- Rounded-frame corner mask (controller ruling 2026-09-03) --------------------------
// Same class as the founder-approved island mask above: OS/mockup chrome that the app cannot
// render and that taxes every screen equally.
//
// The reference PNGs are captured from a `border-radius:40px; overflow:hidden` element, so
// their four corners show the handoff page's own ground (measured rgb(240,238,230) on most
// sheets, rgb(250,248,240) on the paper ones). The simulator frame is square, so those same
// pixels carry app content. Phase 6 §6.2 measured the resulting floor at 0.189%-0.200% of the
// frame on all 17 of its screens; §12.4 recorded that it has been silently included in every
// number this program has ever reported.
//
// Geometry was measured, not guessed, on reference/{shieldEnded,homeIdle,conseqConfirm}.png
// (all identical, 804x1750px):
//   * the frame's top edge sits at ref row 2 — rows 0-1 are page ground across the full
//     width, i.e. the 1750px raster carries an 874pt frame (1748px @2x) plus a 2px lip;
//   * left/right/bottom edges are flush with the raster;
//   * the corner arc is a true circle of radius 80px = 40pt @2x. Fit against the measured
//     top-left profile with centre (80, 82): row 2 -> first ink x=79 (predicted 80.0),
//     row 10 -> x=45 (predicted 45.1), row 82 -> x=0 (predicted 0.0). Bottom-left with
//     centre (80, 1670): row 1681 -> x=0 (predicted 0.8), row 1682 -> x=1 (predicted 1.0).
//
// Note the top two corners already sit inside the island band (rows 0-122), so in practice
// this mask adds the BOTTOM two corners: 2 x r^2 x (1 - pi/4) = 2747px = 0.195% of the frame,
// which is exactly the floor §6.2 measured. The mask is written for all four corners anyway —
// it is the correct region, and it stays correct if MASK_TOP_FRACTION ever changes.
const FRAME_PT = { width: 402, height: 874, radius: 40 };

/// Boolean mask of every pixel that is NOT inside the reference's rounded frame, plus the
/// island band. `true` = excluded from the diff. Returns the mask and its component counts so
/// the report can print them (a silent mask is the failure mode this printout exists to stop).
function buildMask(width, height) {
  const scale = width / FRAME_PT.width;               // 2 for the 804px-wide references
  const radius = FRAME_PT.radius * scale;             // 80px
  const top = height - Math.round(FRAME_PT.height * scale); // 1750 - 1748 = 2
  const islandBottomY = Math.round(height * MASK_TOP_FRACTION);

  const mask = new Uint8Array(width * height);
  let island = 0, corner = 0;

  for (let y = 0; y < islandBottomY; y++) {
    for (let x = 0; x < width; x++) { mask[y * width + x] = 1; island++; }
  }

  // Outside the rounded rect: the lip above `top`, and the four corner lunes. Pixel centres.
  for (let y = 0; y < height; y++) {
    const py = y + 0.5;
    const cy = py < top + radius ? top + radius : (py > height - radius ? height - radius : null);
    for (let x = 0; x < width; x++) {
      const i = y * width + x;
      if (mask[i]) continue;
      const px = x + 0.5;
      let outside = py < top;
      if (!outside && cy !== null) {
        const cx = px < radius ? radius : (px > width - radius ? width - radius : null);
        if (cx !== null) {
          const dx = px - cx, dy = py - cy;
          outside = dx * dx + dy * dy > radius * radius;
        }
      }
      if (outside) { mask[i] = 1; corner++; }
    }
  }
  return { mask, island, corner, total: island + corner };
}

async function load(p) {
  return PNG.sync.read(await readFile(p));
}

// Simulator captures at device pixels (1206x2622 on iPhone 16 Pro); references are 804x1748.
// Rather than resample, compare on the reference grid by nearest-neighbour sampling.
function resampleTo(src, w, h) {
  const out = new PNG({ width: w, height: h });
  for (let y = 0; y < h; y++) {
    const sy = Math.min(src.height - 1, Math.round((y * src.height) / h));
    for (let x = 0; x < w; x++) {
      const sx = Math.min(src.width - 1, Math.round((x * src.width) / w));
      const s = (sy * src.width + sx) * 4, d = (y * w + x) * 4;
      out.data[d] = src.data[s]; out.data[d + 1] = src.data[s + 1];
      out.data[d + 2] = src.data[s + 2]; out.data[d + 3] = src.data[s + 3];
    }
  }
  return out;
}

async function one(node) {
  const refPath = join(REF, `${node}.png`);
  const shotPath = join(SHOTS, `${node}.png`);
  if (!existsSync(refPath)) return { node, error: 'no reference — run capture-references.mjs' };
  if (!existsSync(shotPath)) return { node, error: 'no screenshot — capture the simulator first' };

  const ref = await load(refPath);
  let shot = await load(shotPath);
  if (shot.width !== ref.width || shot.height !== ref.height) shot = resampleTo(shot, ref.width, ref.height);

  // Apply the masks (island band + rounded-frame corners): overwrite every masked pixel in
  // `shot` with the corresponding `ref` pixel so pixelmatch sees identical data there —
  // masked pixels are counted as matching and never appear in the diff image.
  const m = buildMask(ref.width, ref.height);
  for (let p = 0; p < m.mask.length; p++) {
    if (!m.mask[p]) continue;
    const i = p * 4;
    shot.data[i] = ref.data[i]; shot.data[i + 1] = ref.data[i + 1];
    shot.data[i + 2] = ref.data[i + 2]; shot.data[i + 3] = ref.data[i + 3];
  }

  const diff = new PNG({ width: ref.width, height: ref.height });
  const changed = pixelmatch(ref.data, shot.data, diff.data, ref.width, ref.height, {
    threshold: 0.1, diffColor: [255, 0, 255], alpha: 0.25,
  });
  const pct = (changed / (ref.width * ref.height)) * 100;
  await mkdir(DIFF, { recursive: true });
  await writeFile(join(DIFF, `${node}.png`), PNG.sync.write(diff));
  return { node, pct, pass: pct < limit(node), mask: m };
}

const args = process.argv.slice(2);
const nodes = args[0] === '--all'
  ? (await readdir(SHOTS)).filter(f => f.endsWith('.png')).map(f => basename(f, '.png'))
  : args;

if (!nodes.length) { console.error('usage: node compare.mjs <nodeId> | --all'); process.exit(2); }

// FD-11: whenever a screen's diff is over the old 1.0% floor, the loop must
// attribute the residual band(s) to a named cause (mask edge, chrome noise,
// real regression, etc.) before the result is accepted — required
// regardless of whether the wider `limit(node)` still passes it.
function printBandAttribution(node) {
  console.log(`${''.padEnd(20)} ⚠ band-attribution REQUIRED (FD-11) — diff exceeds ${BAND_ATTRIBUTION_FLOOR.toFixed(1)}%; name the residual band's cause before accepting ${node}`);
}

let failed = 0;
let needsAttribution = 0;
for (const n of nodes) {
  const r = await one(n);
  if (r.error) { console.log(`${n.padEnd(20)} ${r.error}`); failed++; continue; }
  // The masked pixel count is printed on every row so the mask can never be silent: a reader
  // can see exactly how many pixels were excluded and in which of the two bands.
  const px = v => v.toLocaleString('en-US');
  const maskCol = `mask ${px(r.mask.total)}px (island ${px(r.mask.island)} + corner ${px(r.mask.corner)})`;
  console.log(`${n.padEnd(20)} ${r.pct.toFixed(2)}%  ${(r.pass ? '✓' : `✗ over ${limit(n).toFixed(1)}%`).padEnd(14)} ${maskCol}`);
  if (r.pct > BAND_ATTRIBUTION_FLOOR) {
    printBandAttribution(n);
    needsAttribution++;
  }
  if (!r.pass) failed++;
}
console.log(failed ? `\n${failed} screen(s) not passing.` : '\nAll screens within threshold.');
if (needsAttribution) console.log(`${needsAttribution} screen(s) require band attribution (FD-11, >${BAND_ATTRIBUTION_FLOOR.toFixed(1)}%).`);
process.exit(failed ? 1 : 0);
