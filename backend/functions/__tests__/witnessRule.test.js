"use strict";

// witnessRule — PARITY SUITE with the Swift original.
//
//   Swift rule:  Tithe/Services/WitnessRule.swift      (Slice 1, merged 6b1fdc3)
//   Swift pins:  TitheTests/WitnessRuleTests.swift     (28 pins)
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
// twenty-eight shared pins (21 until FD-123(a) added the wall-clock member stories).
//
// Units: `date` and `incurredAt` are epoch SECONDS (Plaid dates are parsed to
// epoch by the sync layer; Swift uses Date(timeIntervalSince1970:) — same
// number line).

const {
  WINDOW_DAYS,
  GRACE_DAYS,
  startOfUTCDay,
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

  // AMENDED 2026-09-19 under FD-123(a) (PROPOSED — the founder has not ruled).
  // This pin used to read "a credit before the obligation existed never
  // settles" with `INCURRED - 60`. That minute was exactly the defect: Plaid
  // dates are UTC midnight, so EVERY same-day transfer is "before" its exit.
  // The floor is now the calendar day before the exit's UTC day; the pin
  // therefore moves to a credit outside that floor. Its Swift twin moves with
  // it (WitnessRuleTests.swift).
  test("a credit dated before the grace floor never settles", () => {
    const beforeFloor = INCURRED - 2 * 86_400;
    expect(matches(fixture({ amount: -25, date: beforeFloor }))).toBe(false);
  });

  test("the grace floor is one calendar day before the exit's UTC day", () => {
    // FOUNDER-TUNABLE, in BOTH languages or neither.
    expect(GRACE_DAYS).toBe(1);
    const floor = startOfUTCDay(INCURRED) - GRACE_DAYS * 86_400;
    expect(matches(fixture({ amount: -25, date: floor }))).toBe(true);
    expect(matches(fixture({ amount: -25, date: floor - 1 }))).toBe(false);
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

// ---------------------------------------------------------------------------
// FD-123(a) — the member stories, in real wall-clock time.
//
// The 1970-epoch fixtures above cannot see this defect: they compare two bare
// numbers. The defect lives in the UNITS. `candidate.date` is UTC MIDNIGHT of
// Plaid's date-only field (transactionsSync.js:39-41,50); `incurredAt` is the
// exit's full timestamp (WitnessCheckService.swift:117 sends
// record.triggeredAt). So every same-day transfer is dated BEFORE the exit
// that caused it, and an evening exit in US time zones is already the next
// UTC day, which loses the member's own local day too.
//
// These stories are named for what the member did, not for the arithmetic.
// PROPOSED RULE, founder has not ruled: compare by calendar day with
// GRACE_DAYS of grace before the exit.
// ---------------------------------------------------------------------------

/** Plaid's date-only field, parsed exactly as transactionsSync does. */
const plaidDate = (yyyymmdd) => Date.parse(yyyymmdd) / 1000;
/** A wall-clock instant, the shape WitnessCheckService sends as incurredAt. */
const instant = (iso) => Date.parse(iso) / 1000;

describe("FD-123(a): the transfer the member made the same day", () => {
  const transfer = (date, overrides = {}) =>
    fixture({ amount: -25, date: plaidDate(date), ...overrides });

  test("exit 3 PM Eastern, transfer the same afternoon, settles", () => {
    // 2026-09-19 15:00 EDT = 19:00 UTC the same day. The transfer posts with
    // date 2026-09-19, which parses to 00:00 UTC — nineteen hours "before"
    // the exit under the old comparison.
    const exit = instant("2026-09-19T19:00:00Z");
    expect(settles(transfer("2026-09-19"), "acct-1", OBLIGATION, exit)).toBe(true);
  });

  test("exit 9 PM Eastern, transfer that same evening, settles", () => {
    // 2026-09-19 21:00 EDT = 2026-09-20 01:00 UTC. The exit has already
    // crossed into the next UTC day, so flooring `incurredAt` to its own UTC
    // day is NOT enough — the member's local date is a day earlier. This is
    // the case the grace day exists for.
    const exit = instant("2026-09-20T01:00:00Z");
    expect(settles(transfer("2026-09-19"), "acct-1", OBLIGATION, exit)).toBe(true);
  });

  test("exit 11:30 PM Pacific, transfer that same night, settles", () => {
    // 2026-09-19 23:30 PDT = 2026-09-20 06:30 UTC. The widest US offset; one
    // day of grace covers it with room to spare.
    const exit = instant("2026-09-20T06:30:00Z");
    expect(settles(transfer("2026-09-19"), "acct-1", OBLIGATION, exit)).toBe(true);
  });

  test("a transfer dated two days before the exit never settles", () => {
    // The floor is one day, not "any earlier credit of the right amount".
    const exit = instant("2026-09-19T19:00:00Z");
    expect(settles(transfer("2026-09-17"), "acct-1", OBLIGATION, exit)).toBe(false);
  });

  test("a transfer on the member's seventh day still settles", () => {
    // Exit 2026-09-19, seventh day 2026-09-26. The deadline needs no flooring:
    // the date-only field discards the hour, so an evening transfer on day
    // seven carries the same epoch as a morning one.
    const exit = instant("2026-09-19T19:00:00Z");
    expect(settles(transfer("2026-09-26"), "acct-1", OBLIGATION, exit)).toBe(true);
  });

  test("a transfer on the ninth day never settles", () => {
    const exit = instant("2026-09-19T19:00:00Z");
    expect(settles(transfer("2026-09-28"), "acct-1", OBLIGATION, exit)).toBe(false);
  });

  test("the grace day does not loosen account, amount or direction", () => {
    const exit = instant("2026-09-20T01:00:00Z");
    expect(settles(transfer("2026-09-19", { accountID: "checking" }),
                   "acct-1", OBLIGATION, exit)).toBe(false);
    expect(settles(transfer("2026-09-19", { amount: -24.99 }),
                   "acct-1", OBLIGATION, exit)).toBe(false);
    expect(settles(transfer("2026-09-19", { amount: 25 }),
                   "acct-1", OBLIGATION, exit)).toBe(false);
  });
});
