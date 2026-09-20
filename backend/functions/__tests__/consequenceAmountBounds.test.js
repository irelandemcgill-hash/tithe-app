"use strict";

// consequenceAmountBounds — pure decision for FD-127(7): `consequences` is a
// client-writable collection (backend/firestore.rules:99-101, `allow read,
// write: if request.auth.uid == uid`) and onConsequenceRecord
// (index.js:891-...) adds the client's `data.amount` straight to the
// community aggregate's `totalRedirectedAllTime` with no upper bound. A
// member's own token can write `{ amount: 999999999, method: "savings" }`
// into their own consequences subcollection and inflate the totals every
// other member sees — reachable only by a raw API call, no breach of the
// auth boundary.
//
// The fix bounds the amount the trigger will COUNT to the same range the
// app itself ever produces: TitheAmountPolicy.floor/cap
// (Tithe/Services/OnboardingStore.swift:26-27, "$10" floor / "$200" cap,
// re-ruled founder F2a 2026-08-13). No invented number — these are the
// literals scripts/ship-check.sh's "Amount clamp literals" check already
// guards on the client side.
//
// Pure, tested standalone, same convention as witnessRule.js/refreshCooldown.js.

const {
  AMOUNT_FLOOR,
  AMOUNT_CAP,
  isValidConsequenceAmount,
} = require("../consequenceAmountBounds.js");

describe("the bounds mirror the app's own amount policy", () => {
  test("FOUNDER-TUNABLE (must move with Tithe/Services/OnboardingStore.swift:26-27, TitheAmountPolicy)", () => {
    expect(AMOUNT_FLOOR).toBe(10);
    expect(AMOUNT_CAP).toBe(200);
  });
});

describe("isValidConsequenceAmount", () => {
  test("a number inside the app's own range is valid", () => {
    expect(isValidConsequenceAmount(10)).toBe(true);
    expect(isValidConsequenceAmount(200)).toBe(true);
    expect(isValidConsequenceAmount(25)).toBe(true);
  });

  test("outside the range, either direction, is invalid", () => {
    expect(isValidConsequenceAmount(9.99)).toBe(false);
    expect(isValidConsequenceAmount(200.01)).toBe(false);
    expect(isValidConsequenceAmount(999_999_999)).toBe(false);
    expect(isValidConsequenceAmount(0)).toBe(false);
    expect(isValidConsequenceAmount(-25)).toBe(false);
  });

  test("non-finite or non-number input is invalid, never coerced", () => {
    // *** NAMED MUTANT (bounds-1) — drop the Number.isFinite guard: Infinity
    // would satisfy `>= floor` and pass through as a "valid" amount. Dies.
    expect(isValidConsequenceAmount(Infinity)).toBe(false);
    expect(isValidConsequenceAmount(-Infinity)).toBe(false);
    expect(isValidConsequenceAmount(NaN)).toBe(false);
    expect(isValidConsequenceAmount("25")).toBe(false);
    expect(isValidConsequenceAmount(null)).toBe(false);
    expect(isValidConsequenceAmount(undefined)).toBe(false);
  });
});
