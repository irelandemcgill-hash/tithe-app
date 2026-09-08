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
