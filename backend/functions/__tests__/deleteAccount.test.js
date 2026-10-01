"use strict";

// deleteAccount — the account-deletion cascade, focused on the sharedMoments
// step added for the Community peer feed (J.2 override / spec §6): "deleting
// the account deletes every shared moment." sharedMoments is a TOP-LEVEL
// collection keyed by document id with an authorUID field (not a
// users/{uid} subcollection), so it needs its own query-then-batch-delete —
// the same pattern already used for inviteTokens and transferLookup just
// above it in index.js. This suite exercises that step in isolation from the
// rest of the (already-covered-elsewhere) deletion pipeline.

const admin = require("firebase-admin");
const fns = require("../index.js");

const db = admin.__fakeDb;
const UID = "user-delete-1";
const OTHER_UID = "user-delete-2";

function call(auth = { uid: UID }) {
  return fns.deleteAccount.run({ data: {}, auth, rawRequest: { ip: "203.0.113.9", headers: {} } });
}

beforeEach(() => {
  db.__reset();
});

describe("deleteAccount — sharedMoments cascade", () => {
  test("deletes every moment authored by the deleted account", async () => {
    db.__setDoc("sharedMoments/moment-a", { authorUID: UID, firstName: "Alex", durationMinutes: 25, pathLabel: "Future" });
    db.__setDoc("sharedMoments/moment-b", { authorUID: UID, firstName: "Alex", durationMinutes: 50, pathLabel: "Fitness" });

    await call();

    expect(db.__hasDoc("sharedMoments/moment-a")).toBe(false);
    expect(db.__hasDoc("sharedMoments/moment-b")).toBe(false);
  });

  test("never touches another member's moments", async () => {
    db.__setDoc("sharedMoments/mine", { authorUID: UID, firstName: "Alex", durationMinutes: 25, pathLabel: "Future" });
    db.__setDoc("sharedMoments/theirs", { authorUID: OTHER_UID, firstName: "Sam", durationMinutes: 30, pathLabel: "Philanthropy" });

    await call();

    expect(db.__hasDoc("sharedMoments/mine")).toBe(false);
    // Mutant that must die: a cascade that deletes by collection instead of
    // by authorUID filter would also remove this document.
    expect(db.__hasDoc("sharedMoments/theirs")).toBe(true);
  });

  test("no sharedMoments documents is a harmless no-op, not a failure", async () => {
    await expect(call()).resolves.toEqual({ success: true });
  });

  test("the cascade runs even when the member never shared anything, alongside the rest of the deletion", async () => {
    db.__setDoc(`users/${UID}`, { displayName: "Alex" });

    const result = await call();

    expect(result).toEqual({ success: true });
    expect(db.__hasDoc(`users/${UID}`)).toBe(false);
  });

  test("sign-in is required", async () => {
    await expect(call(null)).rejects.toMatchObject({ code: "unauthenticated" });
  });
});

// ---------------------------------------------------------------------------
// ENG-3 C-4 (register §T addendum 52): `witness` (bank transaction ids) was
// written by witnessCheck but missing from deleteAccount's subcollection list.
// The enumeration test ties the list to every users/{uid} subcollection
// index.js names, so the next new write site cannot repeat the gap.
// ---------------------------------------------------------------------------
const fs = require("fs");
const path = require("path");

describe("ENG-3 C-4 — every users/{uid} subcollection index.js touches is deleted", () => {
  const SRC = fs.readFileSync(path.join(__dirname, "..", "index.js"), "utf8");

  function deletionList() {
    const m = SRC.match(/const subcollections = \[([\s\S]*?)\];/);
    if (!m) throw new Error("deleteAccount's subcollections list not found in index.js");
    return [...m[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((x) => x[1]);
  }

  // Every way index.js names a users/{uid} subcollection: the chained
  // db.collection("users").doc(…).collection("<name>") form (whitespace and
  // line breaks collapsed), userRef.collection("<name>"), template paths
  // `users/${…}/<name>`, and trigger paths "users/{uid}/<name>/…".
  function namesTouchedInIndex() {
    const flat = SRC.replace(/\s+/g, "");
    const names = new Set();
    for (const m of flat.matchAll(/\.collection\("users"\)\.doc\([^()]*\)\.collection\("([A-Za-z0-9_]+)"\)/g)) names.add(m[1]);
    for (const m of flat.matchAll(/userRef\.collection\("([A-Za-z0-9_]+)"\)/g)) names.add(m[1]);
    for (const m of SRC.matchAll(/users\/\$\{[^}]+\}\/([A-Za-z0-9_]+)/g)) names.add(m[1]);
    for (const m of SRC.matchAll(/users\/\{[A-Za-z]+\}\/([A-Za-z0-9_]+)/g)) names.add(m[1]);
    return names;
  }

  test("the scanner is not vacuous: it finds the subcollections known to be written", () => {
    const found = namesTouchedInIndex();
    for (const known of ["plaidItems", "witness", "consents", "connections", "sessionEvents", "integrations"]) {
      expect(found).toContain(known);
    }
  });

  test("no users/{uid} subcollection named in index.js is missing from deleteAccount's list", () => {
    // *** NAMED MUTANT M-C4 — remove "witness" from the list. Dies here and below.
    const list = new Set(deletionList());
    const missing = [...namesTouchedInIndex()].filter((n) => !list.has(n));
    expect(missing).toEqual([]);
  });

  test("witness docs (bank transaction ids) do not survive account deletion", async () => {
    db.__setDoc(`users/${UID}/witness/ob-1`, { transactionID: "txn-1", amount: 25, wasPending: false });
    db.__setDoc(`users/${UID}/witness/ob-2`, { transactionID: "txn-2", amount: 10, wasPending: true });
    await call();
    expect(db.__listDocs(`users/${UID}/witness`)).toEqual([]);
  });
});
