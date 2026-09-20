"use strict";

// onConsequenceRecord — the community-aggregate trigger, and FD-127(7)'s fix.
//
// PROPOSED; see .planning/proposals/2026-09-20-community-totals-cap.md.
//
// The pure bound (AMOUNT_FLOOR/AMOUNT_CAP, isValidConsequenceAmount) is
// pinned standalone in consequenceAmountBounds.test.js. These pins are the
// WIRING: a client-writable `consequences` doc (firestore.rules:99-101) with
// an amount outside the app's own $10-$200 range must not move
// totalRedirectedAllTime or the shard delta at all — logged, not counted —
// while a normal in-range record keeps working exactly as before.
//
// Rides the same in-process harness as rollupStats.test.js: index.js loads
// unmodified with firebase-admin mapped to the fake, and the Firestore
// trigger runs via `.run(event)`.

const admin = require("firebase-admin");
const fns = require("../index.js");

const db = admin.__fakeDb;
const AGG_PATH = "community/aggregate";

function consequenceEvent(uid, consequenceId, data) {
  return {
    params: { uid, consequenceId },
    data: { data: () => data },
  };
}

async function aggregate() {
  const snap = await db.doc(AGG_PATH).get();
  return snap.exists ? snap.data() : null;
}

beforeEach(() => {
  db.__reset();
});

describe("a valid in-range amount counts, exactly as before", () => {
  test("a $25 savings consequence adds to totalRedirectedAllTime and the savings breakdown", async () => {
    await fns.onConsequenceRecord.run(
      consequenceEvent("u1", "c1", { amount: 25, method: "savings" })
    );
    const agg = await aggregate();
    expect(agg.totalRedirectedAllTime).toBe(25);
    expect(agg.redirectBreakdown.savings).toBe(1);
  });

  test("the floor and the cap themselves are valid — inclusive boundaries", async () => {
    await fns.onConsequenceRecord.run(consequenceEvent("u1", "c-floor", { amount: 10, method: "savings" }));
    await fns.onConsequenceRecord.run(consequenceEvent("u1", "c-cap", { amount: 200, method: "savings" }));
    expect((await aggregate()).totalRedirectedAllTime).toBe(210);
  });
});

describe("FD-127(7) — an amount outside the app's own range is ignored, not counted", () => {
  test("a wildly out-of-bounds amount with no recognized method leaves NOTHING countable — no aggregate doc at all", async () => {
    // *** NAMED MUTANT (bounds-2) — restore the old guard
    // `Number.isFinite(rawAmount) && rawAmount > 0` in place of
    // isValidConsequenceAmount: this amount (positive, finite) would pass
    // and totalRedirectedAllTime would become 999999999. Dies.
    await fns.onConsequenceRecord.run(
      consequenceEvent("u1", "c-huge", { amount: 999_999_999, method: "unrecognized-method" })
    );
    const agg = await aggregate();
    // The pre-existing early-return still holds: amount === null (rejected
    // by the bound) AND method === null (not a recognized alias) means
    // nothing countable, so no aggregate doc is even created.
    expect(agg).toBeNull();
  });

  test("an out-of-bounds amount is ignored even when the method is recognized and DOES still count", async () => {
    await fns.onConsequenceRecord.run(
      consequenceEvent("u1", "c-huge2", { amount: 999_999_999, method: "savings" })
    );
    const agg = await aggregate();
    expect(agg.totalRedirectedAllTime).toBe(0);
    expect(agg.redirectBreakdown.savings).toBe(1); // the method bucket is unaffected by this fix
  });

  test("a negative or zero amount is ignored (unchanged from before)", async () => {
    await fns.onConsequenceRecord.run(consequenceEvent("u1", "c-neg", { amount: -25, method: "savings" }));
    await fns.onConsequenceRecord.run(consequenceEvent("u1", "c-zero", { amount: 0, method: "savings" }));
    expect((await aggregate()).totalRedirectedAllTime).toBe(0);
  });

  test("Infinity and NaN are ignored, never coerced into a huge or zero total", async () => {
    await fns.onConsequenceRecord.run(consequenceEvent("u1", "c-inf", { amount: Infinity, method: "savings" }));
    await fns.onConsequenceRecord.run(consequenceEvent("u1", "c-nan", { amount: NaN, method: "savings" }));
    expect((await aggregate()).totalRedirectedAllTime).toBe(0);
  });

  test("a fitness/wellbeing record with no amount at all is unaffected — the pre-existing goal-based path", async () => {
    await fns.onConsequenceRecord.run(
      consequenceEvent("u1", "c-fit", { method: "fitness" })
    );
    const agg = await aggregate();
    expect(agg.totalRedirectedAllTime).toBe(0);
    expect(agg.redirectBreakdown.fitness).toBe(1);
  });
});
