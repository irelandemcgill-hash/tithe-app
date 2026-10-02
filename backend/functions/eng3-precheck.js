#!/usr/bin/env node
/**
 * ENG-3 pre-deploy checks (register §T addendum 59; backend/functions/PENDING-DEPLOY-ENG3.md, step 1).
 *
 * READ ONLY. It never writes, deletes, or calls Plaid. It prints counts and the uids that need a
 * look. Founder-run against production with her own credentials; the agent never runs it.
 *
 * Run from backend/functions, signed in with credentials that can read Firestore and Auth for
 * tithe-app-192e5 (for example `gcloud auth application-default login`):
 *
 *   GOOGLE_CLOUD_PROJECT=tithe-app-192e5 node eng3-precheck.js
 *
 * Check A (C-1): after the deploy, the witness watches only a bank link whose purpose is
 * "destination". It counts the members who would lose watching:
 *   A1. members with at least one bank link but no "destination" link;
 *   A2. bank links whose purpose is missing or is neither "source" nor "destination".
 * Check B (C-4): match records (`witness`) left under a uid with no user document, and whether
 * each such uid still has a sign-in account.
 */
const admin = require("firebase-admin");

admin.initializeApp({ projectId: process.env.GOOGLE_CLOUD_PROJECT || "tithe-app-192e5" });
const db = admin.firestore();

const uidOf = (doc) => doc.ref.parent.parent.id;

async function checkA() {
  const items = await db.collectionGroup("plaidItems").get();
  const byUser = new Map();
  let oddPurpose = 0;
  const oddUids = new Set();
  for (const doc of items.docs) {
    const uid = uidOf(doc);
    const purpose = doc.get("purpose");
    if (!byUser.has(uid)) byUser.set(uid, { destination: false });
    if (purpose === "destination") byUser.get(uid).destination = true;
    if (purpose !== "source" && purpose !== "destination") {
      oddPurpose += 1;
      oddUids.add(uid);
    }
  }
  const noDestination = [...byUser].filter(([, v]) => !v.destination).map(([uid]) => uid);
  console.log(`A. bank links read: ${items.size}, across ${byUser.size} members`);
  console.log(`A1. members with links but no "destination" link: ${noDestination.length}`);
  if (noDestination.length) console.log(`    uids: ${noDestination.join(", ")}`);
  console.log(`A2. links with a missing or unknown purpose: ${oddPurpose}`);
  if (oddUids.size) console.log(`    uids: ${[...oddUids].join(", ")}`);
}

async function checkB() {
  const witness = await db.collectionGroup("witness").get();
  const uids = [...new Set(witness.docs.map(uidOf))];
  const orphaned = [];
  for (const uid of uids) {
    const user = await db.collection("users").doc(uid).get();
    if (!user.exists) orphaned.push(uid);
  }
  console.log(`B. match records read: ${witness.size}, across ${uids.length} members`);
  console.log(`B1. members with match records but no user document: ${orphaned.length}`);
  for (const uid of orphaned) {
    let auth = "sign-in account STILL EXISTS (not deleted; leave alone)";
    try {
      await admin.auth().getUser(uid);
    } catch (err) {
      auth = err.code === "auth/user-not-found" ? "no sign-in account (account was deleted)" : `could not check: ${err.code}`;
    }
    const count = witness.docs.filter((d) => uidOf(d) === uid).length;
    console.log(`    ${uid}: ${count} record(s); ${auth}`);
  }
}

(async () => {
  await checkA();
  await checkB();
  console.log("Read only: nothing was changed.");
  process.exit(0);
})().catch((err) => {
  console.error("Check failed (nothing was changed):", err.message);
  process.exit(1);
});
