#!/usr/bin/env node
/**
 * Onboarding funnel report — operator-side reader for the flat
 * `telemetry_onboarding_*` fields written to each member's own Firestore
 * `users/{uid}` doc by `OnboardingFunnelTelemetry`
 * (Tithe/Services/ConsequenceTelemetry.swift). Prints a per-beat funnel
 * table in spine order (D15 flow order, 2026-08-29), plus completion count.
 *
 * Usage (live — same admin-credentials convention as backend/scripts/seed-community.js,
 * run from a machine with backend/functions/node_modules installed):
 *   GOOGLE_APPLICATION_CREDENTIALS=<service-account.json> node tools/funnel-report.mjs [--project <id>]
 *
 * Usage (fixture / dry-run — no network, no credentials, for local verification):
 *   node tools/funnel-report.mjs --fixture path/to/fixture.json
 *
 * Fixture format: a JSON array of plain objects, one per synthetic member
 * doc, each holding whichever `telemetry_onboarding_*` fields that member's
 * doc would carry in Firestore (see tools/funnel-report-fixture.example.json
 * for a worked example: a revisit case, a pre-auth-only shape, and a
 * completer).
 *
 * Semantics (read before trusting a number here):
 *   - Each `telemetry_onboarding_<beat>` counter counts VISITS, not unique
 *     members: revisiting a beat (back-and-forth navigation) increments it
 *     again. "Visits" below is a sum of that counter across all docs.
 *     "Members reached" is the count of docs with >=1 visit to that beat —
 *     that IS a unique-member count for reach.
 *   - `telemetry_onboarding_<beat>_dwell_s` is a per-doc ACCUMULATED total
 *     across every visit to that beat (coarse seconds, capped at 1800 per
 *     transition — see OnboardingFunnelTelemetry.dwellCapSeconds). This
 *     script never treats it as a single sample: per-doc mean dwell for a
 *     beat is dwell_s / visits for that doc, and the table reports the
 *     MEDIAN of that per-doc mean across members who reached the beat — not
 *     a raw average of the totals, which would be skewed by revisit counts.
 *   - DWELL IS ATTRIBUTED TO THE BEAT BEFORE THE ONE IT'S NAMED AFTER. The
 *     writer (`OnboardingFunnelTelemetry.recordBeat`) stamps
 *     `<to>_dwell_s` on ARRIVAL at `to`, with a value computed as time
 *     since the PREVIOUS transition — i.e. time spent on the screen the
 *     member was just on, not time spent at `to` itself. So the number
 *     shown in a beat's dwell column is really "how long members spent on
 *     the PRECEDING screen before reaching this one." This script does not
 *     attempt to re-attribute it to the preceding beat's own row (branch
 *     merge points — e.g. `paywall`, reached from `linkAccounts`,
 *     `fitnessConfig`, or `charityPicker` depending on path — would make a
 *     clean per-beat shift dishonest in its own way, mixing three
 *     different predecessors' dwell into one row). The column header says
 *     "Previous Beat" for exactly this reason: read each row's dwell as
 *     the answer to "how long did members spend on the step immediately
 *     before this one," not "how long did they spend here."
 *   - `telemetry_onboarding_complete` increments at most once per member by
 *     design (deduped client-side); "completions" below is a count of docs
 *     with that field >= 1, not a sum.
 *   - `telemetry_onboarding_manifesto` (and its dwell field) is
 *     STRUCTURALLY ALWAYS ZERO in production: `.manifesto` is the cold
 *     open, assigned directly to `currentScreen` at app init and on
 *     `reset()` (Tithe/OnboardingState.swift) — never via the
 *     `fireScreenTransition` path that triggers `recordBeat`. No routing
 *     edge in `nextScreen`/`previousScreen` transitions INTO `.manifesto`
 *     either. A bare "0" here would read as a telemetry gap; the report
 *     annotates this row explicitly instead. Per the dwell-attribution
 *     rule above, `thesis`'s dwell column (manifesto -> thesis is the only
 *     edge out of the cold open) IS the true "time spent on manifesto"
 *     figure.
 *
 * Any `telemetry_onboarding_*` field NOT in the known beat/complete set
 * (e.g. a new OnboardingScreen case added after this script was last
 * updated) is never silently dropped: it's called out in a loud
 * "UNRECOGNIZED FIELDS" section printed before the funnel table. That
 * section is a warning, not an error — the script still exits 0.
 */

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const require = createRequire(import.meta.url);

const DEFAULT_PROJECT_ID = "tithe-app-192e5"; // matches backend/scripts/seed-community.js
const FIELD_PREFIX = "telemetry_onboarding_";
const COMPLETE_FIELD = `${FIELD_PREFIX}complete`;

// Spine order (D15 founder ruling, 2026-08-29 — see nextScreen(after:) in
// Tithe/OnboardingState.swift): the cold-open manifesto, then the linear
// pre-auth run through the audit and sign-in threshold, the permissions
// sequence, app selection, the method-specific branch (fitness config /
// amount -> link accounts or charity picker, as selected), then the shared
// tail. Beat keys are OnboardingFunnelTelemetry.beatKey(_:): the case name
// exactly as Swift spells it, lowercased, no separators.
const SPINE = [
  ["manifesto", "manifesto"],
  ["thesis", "thesis"],
  ["problem", "problem"],
  ["tagline", "tagline"],
  ["howitworks", "howItWorks"],
  ["redirect", "redirect"],
  ["pathconcrete", "pathConcrete"],
  ["thedeal", "theDeal"],
  ["algorithmaudit", "algorithmAudit"],
  ["signin", "signIn"],
  ["familycontrols", "familyControls"],
  ["appselection", "appSelection"],
  ["fitnessconfig", "fitnessConfig"], // branch: wellbeing
  ["amount", "amount"], // branch: future / cause
  ["linkaccounts", "linkAccounts"], // branch: future, after amount
  ["charitypicker", "charityPicker"], // branch: cause, after amount
  ["paywall", "paywall"],
  ["startingschedule", "startingSchedule"],
  ["celebration", "celebration"],
];

// Screens orphaned from the live flow via routing (nextScreen/previousScreen
// never reach them normally — see the case comments in OnboardingState.swift)
// but still enum cases OnboardingFunnelTelemetry can in principle record for
// (e.g. a DEBUG start-screen jump). Reported separately, and only if any
// visits are actually present, so a stray field doesn't get silently
// dropped but also doesn't clutter the spine table.
const ORPHANED = [
  ["intent", "intent"],
  ["kyccollection", "kycCollection"],
  ["healthkitpriming", "healthKitPriming"],
  ["notifications", "notifications"],
];

function parseArgs(argv) {
  const opts = { project: DEFAULT_PROJECT_ID, fixture: null, help: false };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "--fixture") {
      opts.fixture = argv[++i];
    } else if (arg === "--project") {
      opts.project = argv[++i];
    } else if (arg === "--help" || arg === "-h") {
      opts.help = true;
    } else {
      throw new Error(`Unknown argument: ${arg} (see header comment for usage)`);
    }
  }
  return opts;
}

function printHelp() {
  console.log(`Usage:
  GOOGLE_APPLICATION_CREDENTIALS=<service-account.json> node tools/funnel-report.mjs [--project <id>]
  node tools/funnel-report.mjs --fixture path/to/fixture.json`);
}

async function loadDocs(opts) {
  if (opts.fixture) {
    const raw = fs.readFileSync(path.resolve(opts.fixture), "utf8");
    const docs = JSON.parse(raw);
    if (!Array.isArray(docs)) {
      throw new Error(`Fixture must be a JSON array of doc field maps: ${opts.fixture}`);
    }
    return docs;
  }

  // Same convention as backend/scripts/seed-community.js: firebase-admin is
  // installed under backend/functions, not at the repo root, and
  // credentials come from GOOGLE_APPLICATION_CREDENTIALS (Application
  // Default Credentials) — never a hardcoded key in this script.
  const admin = require(path.join(__dirname, "../backend/functions/node_modules/firebase-admin"));
  if (admin.apps.length === 0) {
    admin.initializeApp({ projectId: opts.project });
  }
  const db = admin.firestore();
  const snapshot = await db.collection("users").get();
  return snapshot.docs.map((doc) => doc.data());
}

function median(nums) {
  if (nums.length === 0) return null;
  const sorted = [...nums].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 0 ? (sorted[mid - 1] + sorted[mid]) / 2 : sorted[mid];
}

/** Per-beat aggregate across all docs. See header comment for the honesty
 * rules this follows (visits vs. members reached, per-doc mean dwell). */
function aggregateBeat(docs, beatKey) {
  const reachField = `${FIELD_PREFIX}${beatKey}`;
  const dwellField = `${reachField}_dwell_s`;
  let totalVisits = 0;
  let membersReached = 0;
  const perDocMeanDwell = [];

  for (const doc of docs) {
    const visits = Number(doc[reachField]) || 0;
    if (visits <= 0) continue;
    membersReached += 1;
    totalVisits += visits;
    const dwellTotal = Number(doc[dwellField]) || 0;
    perDocMeanDwell.push(dwellTotal / visits);
  }

  return {
    totalVisits,
    membersReached,
    medianMeanDwell: median(perDocMeanDwell),
  };
}

function countCompletions(docs) {
  return docs.filter((doc) => (Number(doc[COMPLETE_FIELD]) || 0) >= 1).length;
}

/** Every `telemetry_onboarding_*` field name this script knows how to place
 * in a table: every SPINE/ORPHANED beat's reach field and its `_dwell_s`
 * companion, plus the completion field. Used to detect fields the script
 * would otherwise silently drop — see `findUnrecognizedFields`. */
function knownFieldSet() {
  const known = new Set([COMPLETE_FIELD]);
  for (const [beatKey] of [...SPINE, ...ORPHANED]) {
    known.add(`${FIELD_PREFIX}${beatKey}`);
    known.add(`${FIELD_PREFIX}${beatKey}_dwell_s`);
  }
  return known;
}

/** Scans every doc for `telemetry_onboarding_*` fields not in `known` — a
 * future OnboardingScreen case, a renamed field, or a typo would otherwise
 * vanish from this report with zero diagnostic. Returns a Map of field name
 * -> { total, docsPresent } (a generic numeric total across docs, and how
 * many docs carry a nonzero value), so an operator can see something is
 * there even though this script doesn't know what it means yet. */
function findUnrecognizedFields(docs, known) {
  const found = new Map();
  for (const doc of docs) {
    for (const key of Object.keys(doc)) {
      if (!key.startsWith(FIELD_PREFIX) || known.has(key)) continue;
      const value = Number(doc[key]) || 0;
      const entry = found.get(key) || { total: 0, docsPresent: 0 };
      entry.total += value;
      if (value > 0) entry.docsPresent += 1;
      found.set(key, entry);
    }
  }
  return found;
}

function formatDwell(seconds) {
  if (seconds === null) return "—";
  return Number.isInteger(seconds) ? String(seconds) : seconds.toFixed(1);
}

function renderTable(rows, headers) {
  const widths = headers.map((h, i) => Math.max(h.length, ...rows.map((r) => String(r[i]).length)));
  const line = (cells) => cells.map((c, i) => String(c).padEnd(widths[i])).join("  ");
  const sep = widths.map((w) => "-".repeat(w)).join("  ");
  return [line(headers), sep, ...rows.map(line)].join("\n");
}

function buildSpineRows(docs, spine) {
  return spine
    .map(([beatKey, caseName]) => {
      const { totalVisits, membersReached, medianMeanDwell } = aggregateBeat(docs, beatKey);
      return { beatKey, caseName, totalVisits, membersReached, medianMeanDwell };
    });
}

const DWELL_COLUMN_HEADER = "Median Dwell on Previous Beat (s)";

/** `.manifesto` is structurally unrecordable (see header comment) — its
 * reach and dwell fields are always 0 in production, not a telemetry gap.
 * Render it with an explicit annotation instead of a bare, alarming "0". */
function renderRow(row) {
  if (row.beatKey === "manifesto") {
    return [
      `${row.caseName} *`,
      `${row.totalVisits} (structural, see *)`,
      `${row.membersReached} (structural, see *)`,
      "n/a — see *",
    ];
  }
  return [row.caseName, row.totalVisits, row.membersReached, formatDwell(row.medianMeanDwell)];
}

const MANIFESTO_FOOTNOTE =
  "\n* manifesto: reach is structurally always 0 in production — the cold\n" +
  "  open is assigned directly to currentScreen at app init and on reset()\n" +
  "  (Tithe/OnboardingState.swift), never through the recordBeat path, and no\n" +
  "  routing edge transitions INTO .manifesto either. This is not a telemetry\n" +
  "  gap. Dwell is stamped on arrival (see header comment), so there is no\n" +
  "  'preceding beat' dwell value that means anything for the cold open —\n" +
  "  thesis's dwell figure above (manifesto -> thesis is the only edge out)\n" +
  "  IS the true time-spent-on-manifesto number.";

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  if (opts.help) {
    printHelp();
    return;
  }

  const docs = await loadDocs(opts);
  console.log(`Onboarding funnel report — ${docs.length} member doc(s) analyzed`);
  console.log(opts.fixture ? `Source: fixture ${opts.fixture}` : `Source: Firestore project ${opts.project}, collection "users"`);
  console.log(
    'NOTE: dwell is stamped on ARRIVAL — a beat\'s dwell column is time spent on the PRECEDING screen, not on the beat itself. See header comment for detail.'
  );
  console.log("");

  // Loud, first thing printed: a field this script doesn't recognize is a
  // silent-drop hazard (new OnboardingScreen case, renamed field, typo) —
  // surface it before the tables that would otherwise make the report look
  // complete. Non-fatal: this is a warning, not an error (exit code stays 0).
  const unrecognized = findUnrecognizedFields(docs, knownFieldSet());
  if (unrecognized.size > 0) {
    console.log("=".repeat(72));
    console.log("!! UNRECOGNIZED FIELDS — not in this script's known beat/complete set !!");
    console.log("   Likely a new OnboardingScreen case, a renamed field, or a typo.");
    console.log("   Update SPINE/ORPHANED in tools/funnel-report.mjs to account for it.");
    console.log("=".repeat(72));
    console.log(
      renderTable(
        [...unrecognized.entries()]
          .sort((a, b) => a[0].localeCompare(b[0]))
          .map(([field, { total, docsPresent }]) => [field, total, docsPresent]),
        ["Field", "Visit Total", "Docs Present"]
      )
    );
    console.log("");
  }

  const spineRows = buildSpineRows(docs, SPINE);
  const spineTable = renderTable(
    spineRows.map(renderRow),
    ["Beat", "Visits (total)", "Members Reached", DWELL_COLUMN_HEADER]
  );
  console.log(spineTable);
  console.log(MANIFESTO_FOOTNOTE);

  const orphanRows = buildSpineRows(docs, ORPHANED).filter((r) => r.totalVisits > 0);
  if (orphanRows.length > 0) {
    console.log("\nOther screens observed (orphaned from the live flow — see OnboardingState.swift routing):");
    console.log(
      renderTable(
        orphanRows.map(renderRow),
        ["Beat", "Visits (total)", "Members Reached", DWELL_COLUMN_HEADER]
      )
    );
  }

  const completions = countCompletions(docs);
  console.log(`\nCompletions (telemetry_onboarding_complete >= 1): ${completions} of ${docs.length} doc(s)`);
}

main().catch((err) => {
  console.error("funnel-report failed:", err.message);
  process.exit(1);
});
