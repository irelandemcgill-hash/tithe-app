"use strict";

// refreshCooldown — pure decision for FD-127(4): witnessCheck's BILLED
// Plaid transactionsRefresh call has no server-side throttle today, so a
// signed-in member with a linked bank can loop the raw callable and run up
// a Plaid bill with no breach of any boundary (their own token, their own
// obligation). This is the smallest fix: a per-member cooldown the function
// itself writes to a location the client cannot touch
// (backend/firestore.rules:103-105 denies ALL client read/write on
// users/{uid}/plaidItems/{itemId}), checked before the refresh call.
//
// Deliberately pure: no network, no persistence, no clock of its own — same
// shape as witnessRule.js, tested the same way (see witnessRule.test.js).

const {
  REFRESH_COOLDOWN_SECONDS,
  shouldSkipRefresh,
} = require("../refreshCooldown.js");

describe("the cooldown constant", () => {
  test("FOUNDER-TUNABLE — 60 seconds, chosen independently of the device", () => {
    // The device throttle (SettlementService.swift:249-263) is NOT a
    // time-based value: it stamps ONE billed check per record per app
    // FOREGROUND and clears the stamp on every `.active` scenePhase
    // transition (runWitnessMaintenance → clearBilledCheckStamps,
    // TitheApp.swift:1222). There is no numeric duration on the device to
    // mirror. This constant is therefore chosen independently: long enough
    // that no legitimate single foreground session issues a second billed
    // call inside it, short enough that it is invisible to a member who
        // waits and re-checks normally.
    expect(REFRESH_COOLDOWN_SECONDS).toBe(60);
  });
});

describe("shouldSkipRefresh", () => {
  test("no prior stamp: never skip", () => {
    expect(shouldSkipRefresh(null, 1_000)).toBe(false);
    expect(shouldSkipRefresh(undefined, 1_000)).toBe(false);
  });

  test("a non-numeric or non-finite stamp: never skip (fail open to the pre-existing behavior)", () => {
    expect(shouldSkipRefresh("not-a-number", 1_000)).toBe(false);
    expect(shouldSkipRefresh(NaN, 1_000)).toBe(false);
  });

  test("inside the cooldown: skip", () => {
    expect(shouldSkipRefresh(1_000, 1_000 + REFRESH_COOLDOWN_SECONDS - 1)).toBe(true);
  });

  test("exactly at the cooldown boundary: no longer skip", () => {
    expect(shouldSkipRefresh(1_000, 1_000 + REFRESH_COOLDOWN_SECONDS)).toBe(false);
  });

  test("well past the cooldown: never skip", () => {
    expect(shouldSkipRefresh(1_000, 1_000 + 3_600)).toBe(false);
  });

  test("a stamp in the future (clock skew) does not skip forever — treated as expired once past cooldown from now", () => {
    // Defensive: a clock anomaly must not be able to wedge the cooldown open.
    expect(shouldSkipRefresh(5_000, 1_000)).toBe(true); // still "recent" by the raw diff
    expect(shouldSkipRefresh(5_000, 5_000 + REFRESH_COOLDOWN_SECONDS)).toBe(false);
  });
});
