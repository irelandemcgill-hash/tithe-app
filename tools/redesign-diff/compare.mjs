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

// --- Reference registration (registration round, 2026-09-07) ---------------------------
// Supersedes the "Reference lip crop" block. The crop this file used to apply landed the
// reference on the frame's BORDER BOX; the screen the simulator shoots starts one CSS px
// lower than that, so every node compared 1pt misregistered in the vertical. The nav-chrome
// geometry round measured that residual from the app side and handed it here. It is measured
// again below, from the tool side, and fixed.
//
// WHAT A REFERENCE PNG ACTUALLY CONTAINS — measured, three ways, on homeIdle /
// shieldConfirm / setHistory (2026-09-07).
//
// (a) THE LIVE DOM, rendered through the same server, viewport and waits
//     capture-references.mjs uses. The `[data-screen-label]` element is
//     `width:402px;height:874px;border:1px solid rgba(30,21,21,0.14);overflow:hidden` under
//     the sheet's `box-sizing:border-box`, so:
//         border box  402 x 874      clientLeft/clientTop  1 / 1
//         content box 400 x 872      padding  0
//     and the imported screen inside it (the `<dc-import hint-size="402px,874px">` subtree)
//     measures, in the frame's own border-box coordinates:
//         top 1   left 0   402 x 874
//     — i.e. it is its full 402pt WIDE and sits flush with the border box's left edge (the
//     1px left border is painted OVER its first column), but it is pushed DOWN one px by the
//     top border and then clipped at 874. That asymmetry is the whole defect.
//
// (b) THE RASTER'S OWN PIXELS. Playwright shoots the element's bounding box, so the PNG is
//     the BORDER box plus a rounding lip. Column/row profiles of the first and last six of
//     each (`zzr-profile.mjs`):
//         rows 0-1     page ground rgb(240,238,230) / rgb(250,248,240)   the lip
//         rows 2-3     frame border ink rgb(29,21,21)
//         rows 4..1747 the screen                                        1744 rows = 872pt
//         rows 1748-9  frame border ink                                  (over screen 872..873)
//         cols 0-1     frame border ink  |  cols 2..801 screen  |  cols 802-3 border ink
//     804 = 402pt @2x with NOTHING left over, and 1748 border-box rows = 874pt @2x with
//     nothing left over: the scale is exactly 2 px/pt on both axes. There is no misfit to
//     resample away, only a truncation (below).
//
// (c) LANDMARKS, reference vs build (`zzr-landmark2.mjs`, ink box top / box mid / luminance
//     centroid; build 3x, reference 2x). Deltas are ref-minus-build, in points:
//                                          OLD (border box)      NEW (screen origin)
//       shieldConfirm  Tithe wordmark svg   top +1.00 mid +1.00   top 0.00 mid  0.00 cen +0.17
//       setHistory     back chevron svg     top +0.67 mid +1.00   top -0.33 mid 0.00 cen +0.01
//       homeIdle       "Thursday, Aug 28"   top  0.00 cen +0.12   top -1.00 cen -0.88
//     The two GEOMETRIC landmarks (svg artwork, no font metrics on either side) register to
//     0.00pt at the new origin and carried the full 1pt error at the old one. homeIdle's only
//     top-anchored landmark is a text run and reads the other way; a per-100pt-band shift
//     sweep (`zzr-bandshift.mjs`) separates the two causes — homeIdle's 70-170, 170-270 and
//     270-370pt bands ALL minimise at the new origin (1.09%, 0.03%, 0.17%) and its whole-frame
//     minimum is there too (2.15% -> 1.30%), so the screen is registered and that one label is
//     drawn ~0.9pt low by the BUILD. Stated rather than hidden: this crop does not fix it.
//
// (d) THE HORIZONTAL AXIS carries the same 1px border and needs NO crop, because the border
//     overpaints the screen instead of displacing it (see (a): the screen is left:0, 402 wide,
//     inside a 400-wide content box). A column-shift sweep (`zzr-colshift.mjs`) over the
//     top-registered band puts the minimum at shift 0 on all three measured nodes —
//     homeIdle 1.07% at 0 against 5.39% / 4.87% at ±1 — so cropping columns would CREATE a
//     horizontal error. No column is cropped. The four columns of border ink that overpaint
//     the screen's own edges are left in the diff as the honest cost they are.
//
// SO THE CROP IS: find the frame's border box by its border ink on the centre column (as
// before — the lip is on the TOP of 71 references and the BOTTOM of 28, and a page-ground
// colour test cannot tell them apart because the ground is two different creams and eight
// references carry both in one row), then take the 1744 rows that start ONE CSS PX below the
// border box's top edge. That is the screen's own origin, and 872 of its 874 points.
//
// WHAT IS GIVEN UP, PLAINLY. The frame clips the screen at border-box 874 = screen 873, and
// its bottom border stroke overpaints screen 872..873, so the reference has never held the
// screen's last 2pt in a comparable form. Under the old border-box crop those 2pt WERE
// compared — against the wrong rows, since everything was 1pt out. They are now dropped, the
// same way the lip, the island band and the corner lunes are dropped: 402 x 2pt of the frame
// that the reference cannot answer for. The compared grid is 804 x 1744 (402 x 872pt).
//
// The shot is handled symmetrically and WITHOUT a resample of the reference: it is sampled to
// the frame's full 804 x 1748 at the exact integer 2 px/pt, then its bottom 4 rows are sliced
// off so both sides hold screen points 0..872 at the same scale with the same origin.
//
// This is a CROP, never a resample: no reference pixel is resampled, filtered or scaled.

/// The frame's own 1px border stroke, as it rasterises at 2x on the centre column.
const FRAME_BORDER_INK = [29, 21, 21];

/// First and last row of the frame's BORDER BOX within `img`, found by its border ink on the
/// centre column. Returns `null` when the ink is not found at all, so a caller can fail loudly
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

/// Register a reference onto the imported screen's own origin, or explain why it could not.
/// Returns the cropped image, the rows taken off each end, and `frameTopRow` — where the
/// frame's border box now sits in the cropped grid (always negative), which the mask needs.
function registerReferenceToScreen(img) {
  const scale = img.width / FRAME_PT.width;                    // 2 for the 804px references
  const frameRows = Math.round(FRAME_PT.height * scale);       // 1748: the border box
  const borderPx = Math.round(scale);                          // the 1px border, in device rows
  const rows = measureFrameRows(img);
  if (!rows) {
    return { error: `the frame's border ink was not found on the centre column of a `
                  + `${img.width}x${img.height} reference — cannot align` };
  }
  const measured = rows.bottom - rows.top + 1;
  if (measured !== frameRows) {
    return { error: `reference frame measures ${measured}px (rows ${rows.top}..${rows.bottom}) `
                  + `but the ${FRAME_PT.height}pt design frame is ${frameRows}px — cannot align` };
  }
  // The screen starts one CSS px below the border box's top edge and is clipped at its
  // bottom edge; its last comparable row is the one above the bottom border stroke.
  const top = rows.top + borderPx;
  const height = frameRows - 2 * borderPx;                     // 1744 = 872pt
  if (top + height > img.height) {
    return { error: `the screen's ${height} rows do not fit below row ${top} in a `
                  + `${img.height}px reference — cannot align` };
  }
  return { img: cropRows(img, top, img.height - top - height),
           top, bottom: img.height - top - height, frameTopRow: -borderPx };
}

/// Boolean mask of every pixel that is NOT inside the reference's rounded frame, plus the
/// island band. `true` = excluded from the diff. Returns the mask and its component counts so
/// the report can print them (a silent mask is the failure mode this printout exists to stop).
///
/// `frameTopRow` is where the frame's BORDER BOX top edge sits in this (screen-registered)
/// grid — negative, because the grid starts one CSS px below it. Both the island band and the
/// corner arcs are anchored to the border box, so they cover exactly the physical region they
/// covered before the registration change; only the grid they are expressed in moved.
function buildMask(width, height, frameTopRow) {
  const scale = width / FRAME_PT.width;               // 2 for the 804px-wide references
  const radius = FRAME_PT.radius * scale;             // 80px
  const frameHeight = Math.round(FRAME_PT.height * scale);  // 1748
  const top = frameTopRow;                            // -2: the border box's own top edge
  const bottom = frameTopRow + frameHeight;           // 1746, i.e. below the 1744-row grid
  const islandBottomY = frameTopRow + Math.round(frameHeight * MASK_TOP_FRACTION);

  const mask = new Uint8Array(width * height);
  let island = 0, corner = 0;

  for (let y = Math.max(0, top); y < Math.min(height, islandBottomY); y++) {
    for (let x = 0; x < width; x++) { mask[y * width + x] = 1; island++; }
  }

  // Outside the rounded rect: anything above/below the border box, and the four corner
  // lunes. Pixel centres.
  for (let y = 0; y < height; y++) {
    const py = y + 0.5;
    const cy = py < top + radius ? top + radius : (py > bottom - radius ? bottom - radius : null);
    for (let x = 0; x < width; x++) {
      const i = y * width + x;
      if (mask[i]) continue;
      const px = x + 0.5;
      let outside = py < top || py > bottom;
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
  const reg = registerReferenceToScreen(refRaw);
  if (reg.error) return { node, error: reg.error };
  const ref = reg.img;

  // The shot is sampled to the frame's FULL height at the reference's own exact 2 px/pt and
  // only then sliced to the reference's rows, so the sampling scale stays an exact integer
  // ratio and the two sides share an origin. Sampling straight to `ref.height` would stretch
  // 874pt of build over 872pt of grid and re-introduce a drifting error.
  const scale = ref.width / FRAME_PT.width;
  const frameRows = Math.round(FRAME_PT.height * scale);
  let shot = await load(shotPath);
  if (shot.width !== ref.width || shot.height !== frameRows) shot = resampleTo(shot, ref.width, frameRows);
  if (shot.height !== ref.height) shot = cropRows(shot, 0, shot.height - ref.height);

  // Apply the masks (island band + rounded-frame corners): overwrite every masked pixel in
  // `shot` with the corresponding `ref` pixel so pixelmatch sees identical data there —
  // masked pixels are counted as matching and never appear in the diff image.
  const m = buildMask(ref.width, ref.height, reg.frameTopRow);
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
           cropTop: reg.top, cropBottom: reg.bottom, refHeight: ref.height };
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
  // The registration crop is printed on every row for the same reason the mask is: a
  // silent reference edit is the failure mode these two columns exist to stop. `4t/2b`
  // is a top-lip reference, `2t/4b` a bottom-lip one; both leave the same 1744 rows of
  // screen, starting at the screen's own origin (see the registration block above).
  const cropCol = `crop ${r.cropTop}t/${r.cropBottom}b -> screen ${r.refHeight}px`;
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
