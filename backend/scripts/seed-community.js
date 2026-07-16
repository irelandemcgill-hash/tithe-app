#!/usr/bin/env node
/**
 * Seed / update the communityPosts collection (Community light V1, Decision #17).
 *
 * Founder-run, from backend/functions (where firebase-admin is installed):
 *   GOOGLE_APPLICATION_CREDENTIALS=<service-account.json> \
 *     node ../scripts/seed-community.js
 *
 * Idempotent: documents are keyed by slug and overwritten in place, so
 * re-running after editing community-seed.json is the publish flow — no app
 * release, no rules change. Client writes to this collection are denied by
 * firestore.rules; only this Admin-SDK path writes.
 */

const path = require("path");
const fs = require("fs");
const admin = require(path.join(__dirname, "../functions/node_modules/firebase-admin"));

admin.initializeApp({ projectId: "tithe-app-192e5" });

const seedPath = path.join(__dirname, "community-seed.json");
const pieces = JSON.parse(fs.readFileSync(seedPath, "utf8"));

if (!Array.isArray(pieces) || pieces.length === 0) {
  console.error("community-seed.json is empty or malformed — refusing to run.");
  process.exit(1);
}

const db = admin.firestore();

(async () => {
  const batch = db.batch();
  for (const p of pieces) {
    if (!p.slug || !p.title || !p.body || typeof p.order !== "number") {
      console.error(`Malformed piece: ${JSON.stringify(p).slice(0, 80)}…`);
      process.exit(1);
    }
    // batch.set overwrites whole docs: publishedAt resets on ALL pieces
    // every run. Harmless today (nothing reads it for ordering/display);
    // switch to merge + conditional stamp before building any
    // freshness/"new" feature on this field.
    batch.set(db.collection("communityPosts").doc(p.slug), {
      slug: p.slug,
      title: p.title,
      body: p.body,
      dayAnchor: p.dayAnchor ?? null,
      order: p.order,
      publishedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
  console.log(`Seeded ${pieces.length} communityPosts:`);
  for (const p of pieces) console.log(`  ${String(p.order).padStart(2)}  ${p.slug}${p.dayAnchor ? `  (${p.dayAnchor})` : "  (evergreen)"}`);
  process.exit(0);
})().catch((err) => {
  console.error("Seed failed:", err.message);
  process.exit(1);
});
