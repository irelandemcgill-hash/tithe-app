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

// --- Reference lip crop (Phase 9a Task 0(b), 2026-09-03) -------------------------------
// Every one of the 99 reference PNGs is 804 x 1750px. 804px is exactly 402pt @2x, but
// 1750px is 875pt — one point MORE than the 874pt design frame the capture script's own
// header claims to write ("402x874pt ... 804x1748px") and one point more than the
// simulator capture (1206 x 2622px = 402 x 874pt @3x). `phase8-report.md` §6.1 reported
// the discrepancy and left the tool alone; this is the fix.
//
// THE LIP IS TWO ROWS, BUT WHICH END IT SITS ON VARIES PER REFERENCE — measured, never
// assumed. The `[data-screen-label]` element the capture script shoots carries a 1px
// border, and depending on where the frame sits in its flow row the raster starts 1 CSS px
// (2 device rows @2x) above the frame's content box, or ends 1 CSS px below it.
//
//   reference/clarNormal.png   rows 0-1    page ground, rows 2..1749 frame   -> lip on TOP
//   reference/habProposal.png  rows 0..1747 frame, rows 1748-1749 page ground -> lip on BOTTOM
//
// A CENSUS of all 99 references (centre column x=402, first and last row whose pixel is the
// frame's own border ink rgb(29,21,21)) splits them 71 top-lip / 28 bottom-lip, and every
// one of the 99 yields exactly 1748 rows of frame — which is the census's own self-check.
// The 28 bottom-lip references are almost entirely this section's:
//
//   amountCause charityPicker clarHabits clarHabitsBound clarHabitsUnset fulfill habAdd
//   habAll habBind habCustom habEmpty habHold habHoldClear habLifted habNone habProposal
//   habQuizPace habQuizUnanswered habQuizValues habQuizWeighs habUnreadable habView
//   habViewBound habViewLight homeActiveBound ledger obDebtSettle obLapsed
//
// (This corrects BOTH the Phase 9a charter's "crop to the top 1748 rows" AND the first
// draft of this block, which measured `homeIdle`/`clarNormal` — two top-lip references —
// and generalised "the rows to drop are the TOP two" from them. On a bottom-lip reference
// a fixed top crop drops two rows of real frame AND keeps two rows of page ground, which
// is worse than not cropping at all: it introduces a 1pt error in the opposite direction
// on top of the 1pt error it was meant to remove.)
//
// A page-ground colour test cannot do this job: the ground is rgb(240,238,230) on some
// sheets and rgb(250,248,240) on others, and eight references straddle two flow columns
// and carry BOTH within a single row. The frame's own border ink is the invariant.
//
// WHY THE BORDER BOX AND NOT THE CONTENT BOX. Each reference actually has FOUR zones:
// a 2-row lip, a 2-row border stroke, 1744 rows of screen, and a 2-row border stroke. So
// the border box is 1748 rows (874pt) and the drawn screen inside it is 1744 (872pt),
// while the simulator shot is a flat 874pt of screen. Cropping to the CONTENT box was
// tried and is worse at its own best alignment than cropping to the border box
// (homeIdle 2.28 vs 2.21, clarNormal 3.20 vs 2.59), i.e. the sheet draws its 1px frame
// border INSET over the screen's own edge rather than outside it. Border box it is.
//
// CONFIRMED by a crop x shift sweep (`shiftprobe.mjs`): for each of four references the
// shot was resampled at every vertical offset from -3 to +3 reference rows against five
// croppings (none / top2 / bot2 / border box / content box), and in all four the border
// box's minimum IS the global minimum of the grid:
//
//   homeIdle       (top lip)     box -2: 2.21   best none 2.53   best bot2 2.47
//   clarNormal     (top lip)     box -1: 2.59   best none 2.48*  best bot2 2.68
//   habProposal    (bottom lip)  box -1: 2.41   best none 2.50   best top2 2.51
//   habQuizValues  (bottom lip)  box -2: 1.42   best none 1.67   best top2 1.52
//   (* clarNormal's uncropped -2 reading of 2.48 is 0.11 under the box minimum and is the
//      one exception; every other cell in that row is worse than the box's.)
//
// STATED HONESTLY — WHAT THE CROP DOES NOT FIX. The sweep's minima do not sit at zero
// shift: after cropping, every screen measured still wants a further -0.5 to -1.0pt, which
// is the "everything measures ~1-1.8pt high" residual the reports have carried since
// Phase 5. The crop removes the reference's framing error; the residual is on the BUILD
// side and survives it. An earlier draft of this block claimed the crop accounted for that
// 1.00pt via landmark arithmetic — it does not, and no shift is applied here to hide it.
//
// A CONSEQUENCE, ALSO STATED PLAINLY. Uncropped, a bottom-lip reference's off-by-one
// sampling ran in the OPPOSITE direction to that build-side residual and partly cancelled
// it. So at zero shift the correct crop makes a few bottom-lip screens read slightly WORSE
// than the wrong one did (habProposal 2.52 -> 2.65, habQuizValues 1.67 -> 1.90) even
// though the geometry is now right. Program-wide the crop is strongly positive: on one
// fixed set of 82 shots it moves the passing count 54 -> 59.
//
// This is a CROP, never a resample: no reference pixel is resampled, filtered or scaled.
// The lip and border rows outside the border box are discarded and the rest used verbatim.

/// The frame's own 1px border stroke, as it rasterises at 2x on the centre column.
const FRAME_BORDER_INK = [29, 21, 21];

/// First and last row of the frame within `img`, found by its border ink on the centre
/// column. Returns `null` when the ink is not found at all, so a caller can fail loudly
/// rather than silently diffing an unaligned pair.
function measureFrameRows(img) {
  const cx = img.width >> 1;
  const isBorder = y => {
    const i = (y * img.width + cx) * 4;
    return img.data[i] === FRAME_BORDER_INK[0]
        && img.data[i + 1] === FRAME_BORDER_INK[1]
        && img.data[i + 2] === FRAME_BORDER_INK[2];
  };
  let top = -1, bottom = -1;
  for (let y = 0; y < img.height; y++) if (isBorder(y)) { top = y; break; }
  for (let y = img.height - 1; y >= 0; y--) if (isBorder(y)) { bottom = y; break; }
  if (top < 0 || bottom < top) return null;
  return { top, bottom };
}

/// Drop `top` rows off the top and `bottom` rows off the bottom. Pure row-slice; pixel data
/// is copied verbatim.
function cropRows(img, top, bottom) {
  if (top <= 0 && bottom <= 0) return img;
  const out = new PNG({ width: img.width, height: img.height - top - bottom });
  const stride = img.width * 4;
  img.data.copy(out.data, 0, top * stride, (img.height - bottom) * stride);
  return out;
}

/// Crop a reference down to exactly the design frame, or explain why it could not.
function cropReferenceToFrame(img) {
  const expected = Math.round(FRAME_PT.height * (img.width / FRAME_PT.width));
  if (img.height === expected) return { img, top: 0, bottom: 0 };
  const rows = measureFrameRows(img);
  if (!rows) {
    return { error: `reference is ${img.height}px, expected ${expected}px, and the frame's `
                  + `border ink was not found on the centre column — cannot align` };
  }
  const measured = rows.bottom - rows.top + 1;
  if (measured !== expected) {
    return { error: `reference frame measures ${measured}px (rows ${rows.top}..${rows.bottom}) `
                  + `but the ${FRAME_PT.height}pt design frame is ${expected}px — cannot align` };
  }
  return { img: cropRows(img, rows.top, img.height - 1 - rows.bottom),
           top: rows.top, bottom: img.height - 1 - rows.bottom };
}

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

  const refRaw = await load(refPath);
  const cropped = cropReferenceToFrame(refRaw);
  if (cropped.error) return { node, error: cropped.error };
  const ref = cropped.img;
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
  return { node, pct, pass: pct < limit(node), mask: m,
           cropTop: cropped.top, cropBottom: cropped.bottom, refHeight: ref.height };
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
  // The crop is printed on every row for the same reason the mask is: a silent
  // reference edit is the failure mode these two columns exist to stop.
  const cropCol = `crop ${r.cropTop}t/${r.cropBottom}b -> ref ${r.refHeight}px`;
  console.log(`${n.padEnd(20)} ${r.pct.toFixed(2)}%  ${(r.pass ? '✓' : `✗ over ${limit(n).toFixed(1)}%`).padEnd(14)} ${cropCol}  ${maskCol}`);
  if (r.pct > BAND_ATTRIBUTION_FLOOR) {
    printBandAttribution(n);
    needsAttribution++;
  }
  if (!r.pass) failed++;
}
console.log(failed ? `\n${failed} screen(s) not passing.` : '\nAll screens within threshold.');
if (needsAttribution) console.log(`${needsAttribution} screen(s) require band attribution (FD-11, >${BAND_ATTRIBUTION_FLOOR.toFixed(1)}%).`);
process.exit(failed ? 1 : 0);
