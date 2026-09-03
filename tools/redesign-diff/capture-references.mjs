// Capture one reference PNG per screen from the HTML prototypes.
//
//   npm i playwright && npx playwright install chromium
//   node capture-references.mjs            # all sheets
//   node capture-references.mjs Home       # one sheet, by name fragment
//
// Writes ../reference/<nodeId>.png at 402x874pt, deviceScaleFactor 2 (804x1748px).
//
// Two quirks of the prototypes, both handled below:
//   1. Photography loads from a sidecar that file:// blocks — so we serve over HTTP.
//   2. Screen frames mount lazily; an off-screen frame screenshots blank. Every frame is
//      scrolled into view and given time to paint before capture.

import { createServer } from 'node:http';
import { readFile, mkdir, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { extname, join, resolve } from 'node:path';
import { chromium } from 'playwright';

const ROOT = resolve(import.meta.dirname, '..', '..');   // design_handoff_tithe_app/
const OUT = resolve(import.meta.dirname, '..', 'reference');
const PORT = 8137;
const FILTER = process.argv[2] || '';

const MIME = {
  '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff': 'font/woff', '.woff2': 'font/woff2',
};

const server = createServer(async (req, res) => {
  try {
    const path = decodeURIComponent(req.url.split('?')[0]);
    const file = join(ROOT, path === '/' ? 'index.html' : path);
    const body = await readFile(file);
    res.writeHead(200, { 'content-type': MIME[extname(file).toLowerCase()] || 'application/octet-stream' });
    res.end(body);
  } catch {
    res.writeHead(404).end('not found');
  }
});
await new Promise(r => server.listen(PORT, r));

const index = JSON.parse(await readFile(join(ROOT, '_claude_code', 'screen-index.json'), 'utf8'));
await mkdir(OUT, { recursive: true });

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1400, height: 950 }, deviceScaleFactor: 2 });
const report = [];

for (const [sheet, screens] of Object.entries(index)) {
  if (sheet.includes('All Flows')) continue;               // per-section sheets only
  if (FILTER && !sheet.toLowerCase().includes(FILTER.toLowerCase())) continue;

  await page.goto(`http://localhost:${PORT}/${encodeURIComponent(sheet)}`, { waitUntil: 'load' });
  await page.waitForTimeout(2500);                          // fonts + design-system bundle

  for (const { node, label } of screens) {
    const sel = `[data-screen-label="${label.replace(/"/g, '\\"')}"]`;
    const el = page.locator(sel).first();
    await el.evaluate(e => e.scrollIntoView({ block: 'center', behavior: 'instant' }));
    await page.waitForTimeout(700);                         // lazy mount + image decode
    await page.evaluate(() => document.querySelectorAll('[data-node]').forEach(n => {
      n.style.animation = 'none'; n.style.opacity = '1'; n.style.transform = 'none';
    }));
    await el.screenshot({ path: join(OUT, `${node}.png`) });
    report.push({ node, sheet, label });
    process.stdout.write(`${node} `);
  }
}

await browser.close();
server.close();
await writeFile(join(OUT, 'captured.json'), JSON.stringify(report, null, 2));
console.log(`\n${report.length} reference PNGs written to ${OUT}`);
