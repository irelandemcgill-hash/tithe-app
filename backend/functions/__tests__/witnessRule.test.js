"use strict";

// witnessRule — PARITY SUITE with the Swift original.
//
//   Swift rule:  Tithe/Services/WitnessRule.swift      (Slice 1, merged 6b1fdc3)
//   Swift pins:  TitheTests/WitnessRuleTests.swift     (21 pins)
//   This port:   backend/functions/witnessRule.js      (Slice 3, Task 1)
//
// THE PARITY CONTRACT: every pin below mirrors a Swift pin one-for-one — same
// fixtures (1970-epoch instants), same boundaries, same refusals. A rule
// change that lands in one language without the other is a DRIFT BUG, and
// these twin suites exist to catch it. If you edit a pin here, edit its twin.
//
// Why a port exists at all: matching runs server-side (raw transaction
// history never leaves the function — parent spec), but the rule was born in
// Swift for exhaustive pure testing. Two implementations, one behavior,
// twenty-one shared pins.
//
// Units: `date` and `incurredAt` are epoch SECONDS (Plaid dates are parsed to
// epoch by the sync layer; Swift uses Date(timeIntervalSince1970:) — same
// number line).

const {
  WINDOW_DAYS,
  isMoneyIn,
  magnitude,
  settles,
  firstMatch,
  reconcile,
} = require("../witnessRule.js");

/** Mirror of WitnessCandidate.fixture in the Swift suite. */
function fixture(overrides = {}) {
  return {
    transactionID: "txn-1",
    pendingTransactionID: null,
    accountID: "acct-1",
    amount: -25,
    date: 1_760_000_000,
    isPending: false,
    ...overrides,
  };
}

// The obligation: $25, incurred at t=1_000_000 — same instants as Swift.
const INCURRED = 1_000_000;
const OBLIGATION = 25.0;

const matches = (candidate) =>
  settles(candidate, "acct-1", OBLIGATION, INCURRED);

describe("the candidate's shape (Swift pins 1-4)", () => {
  test("a credit is money in and a debit is not", () => {
    // Plaid's convention, preserved as received: POSITIVE is money OUT,
    // NEGATIVE is money IN. A credit into savings arrives negative.
    expect(isMoneyIn(fixture({ amount: -25 }))).toBe(true);
    expect(isMoneyIn(fixture({ amount: 25 }))).toBe(false);
  });

  test("the magnitude is the amount witnessed regardless of sign", () => {
    expect(magnitude(fixture({ amount: -25 }))).toBeCloseTo(25, 3);
  });

  test("a candidate knows whether it is the posted form of an earlier sighting", () => {
    expect(fixture().pendingTransactionID).toBeNull();
    expect(fixture({ pendingTransactionID: "pending-1" }).pendingTransactionID)
      .toBe("pending-1");
  });

  test("a match records what was witnessed and whether it had settled", () => {
    const match = firstMatch([fixture({ isPending: true, date: INCURRED + 3_600 })],
      "acct-1", "ob-1", OBLIGATION, INCURRED, new Set());
    expect(match).toEqual({
      obligationID: "ob-1",
      transactionID: "txn-1",
      amount: 25,
      wasPending: true,
    });
  });
});

describe("the window (Swift pin 5)", () => {
  test("the window is seven days and lives in one place", () => {
    // FOUNDER-TUNABLE — and tuned in BOTH languages or not at all.
    expect(WINDOW_DAYS).toBe(7);
  });
});

describe("matching one candidate (Swift pins 6-13)", () => {
  test("a credit of the right amount inside the window settles", () => {
    expect(matches(fixture({ amount: -25, date: INCURRED + 3_600 }))).toBe(true);
  });

  test("a credit into a different account never settles", () => {
    // Plaid returns transactions for EVERY account on the Item. Money
    // arriving in checking is not the member paying into savings.
    expect(matches(fixture({ accountID: "some-other-account", amount: -25,
                             date: INCURRED + 3_600 }))).toBe(false);
  });

  test("a debit of the right amount never settles", () => {
    expect(matches(fixture({ amount: 25, date: INCURRED + 3_600 }))).toBe(false);
  });

  test("an amount that does not match to the cent never settles", () => {
    expect(matches(fixture({ amount: -24.99, date: INCURRED + 3_600 }))).toBe(false);
    expect(matches(fixture({ amount: -30, date: INCURRED + 3_600 }))).toBe(false);
  });

  test("a credit before the obligation existed never settles", () => {
    expect(matches(fixture({ amount: -25, date: INCURRED - 60 }))).toBe(false);
  });

  test("a credit beyond the window never settles", () => {
    const justPast = INCURRED + WINDOW_DAYS * 86_400 + 1;
    expect(matches(fixture({ amount: -25, date: justPast }))).toBe(false);
  });

  test("the window boundary is inclusive", () => {
    // A member who pays on day seven has paid.
    const lastMoment = INCURRED + WINDOW_DAYS * 86_400;
    expect(matches(fixture({ amount: -25, date: lastMoment }))).toBe(true);
  });

  test("a credit at the exact moment of the obligation settles", () => {
    expect(matches(fixture({ amount: -25, date: INCURRED }))).toBe(true);
  });
});

describe("choosing among candidates (Swift pins 14-18)", () => {
  test("the earliest qualifying credit wins", () => {
    const early = fixture({ transactionID: "early", amount: -25, date: INCURRED + 3_600 });
    const late = fixture({ transactionID: "late", amount: -25, date: INCURRED + 90_000 });

    const match = firstMatch([late, early], "acct-1", "ob-1",
      OBLIGATION, INCURRED, new Set());
    expect(match.transactionID).toBe("early");
  });

  test("a transaction that already settled something cannot settle another", () => {
    // One transfer settles one obligation — otherwise a single $25 movement
    // clears a whole backlog.
    const candidate = fixture({ transactionID: "txn-1", amount: -25, date: INCURRED + 3_600 });
    expect(firstMatch([candidate], "acct-1", "ob-2",
      OBLIGATION, INCURRED, new Set(["txn-1"]))).toBeNull();
  });

  test("the posted form of an already-spent pending sighting cannot settle another", () => {
    // The pending sighting "pending-1" settled ob-1; its posted form arrives
    // under a DIFFERENT transactionID. The same transfer, seen twice, still
    // settles once.
    const posted = fixture({ transactionID: "posted-1",
                             pendingTransactionID: "pending-1",
                             amount: -25, date: INCURRED + 3_600 });
    expect(firstMatch([posted], "acct-1", "ob-2",
      OBLIGATION, INCURRED, new Set(["pending-1"]))).toBeNull();
  });

  test("no qualifying candidate produces no match", () => {
    expect(firstMatch([fixture({ amount: 25 })], "acct-1", "ob-1",
      OBLIGATION, INCURRED, new Set())).toBeNull();
  });

  test("a match on a pending sighting is marked provisional", () => {
    const pending = fixture({ amount: -25, date: INCURRED + 3_600, isPending: true });
    expect(firstMatch([pending], "acct-1", "ob-1",
      OBLIGATION, INCURRED, new Set()).wasPending).toBe(true);
  });
});

describe("pending becomes posted — one sighting, not two (Swift pins 19-21)", () => {
  const existing = { obligationID: "ob-1", transactionID: "pending-1",
                     amount: 25, wasPending: true };

  test("the posted form of a known sighting updates the match rather than duplicating it", () => {
    const posted = fixture({ transactionID: "posted-1",
                             pendingTransactionID: "pending-1",
                             amount: -25, isPending: false });
    expect(reconcile(existing, posted)).toEqual({
      kind: "updated",
      match: { obligationID: "ob-1", transactionID: "posted-1",
               amount: 25, wasPending: false },
    });
  });

  test("a posted amount that no longer matches withdraws the match", () => {
    // The obligation re-surfaces — the same integrity-bound pattern
    // SettlementService already uses.
    const posted = fixture({ transactionID: "posted-1",
                             pendingTransactionID: "pending-1",
                             amount: -19, isPending: false });
    expect(reconcile(existing, posted)).toEqual({ kind: "withdrawn" });
  });

  test("a posted transaction unrelated to the match leaves it alone", () => {
    const unrelated = fixture({ transactionID: "posted-9",
                                pendingTransactionID: "pending-9",
                                amount: -25, isPending: false });
    expect(reconcile(existing, unrelated)).toEqual({ kind: "unchanged" });
  });
});
