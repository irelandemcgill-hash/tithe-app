"use strict";

/**
 * witnessRule — the Node port of the witness matching rule.
 *
 *   Swift original: Tithe/Services/WitnessRule.swift   (Slice 1, 6b1fdc3)
 *   Parity suite:   __tests__/witnessRule.test.js  ⇄  TitheTests/WitnessRuleTests.swift
 *
 * THE PARITY CONTRACT: this file and the Swift rule implement ONE behavior.
 * Every change lands in both languages with its twin pins, or in neither.
 *
 * Decides whether an observed credit is the transfer that settles a given
 * obligation. Pure: no network, no persistence, no clock of its own.
 * Tithe never initiates, transmits, holds, or instructs (founder ruling H).
 * This rule reads a movement the member already made at their own bank.
 *
 * Units: dates are epoch SECONDS. Plaid's sign convention is preserved as
 * received — POSITIVE is money OUT, NEGATIVE is money IN.
 */

/**
 * How long after incurring an obligation a settling transfer will be
 * recognised. FOUNDER-TUNABLE — change this one number, IN BOTH LANGUAGES.
 *
 * Seven days covers "I'll do it this weekend" without widening the collision
 * surface: stakes are $10–$200 in $5 steps, so an unrelated transfer of the
 * identical amount is plausible rather than theoretical.
 */
const WINDOW_DAYS = 7;

/**
 * How far BEFORE the obligation a candidate may be dated and still settle it.
 * FOUNDER-TUNABLE — change this one number, IN BOTH LANGUAGES.
 *
 * PROPOSED (FD-123(a), 2026-09-19) — NOT YET RULED BY THE FOUNDER.
 *
 * Why a whole day rather than flooring `incurredAt` to its own UTC day:
 * Plaid's `date` is the BANK's local posting date, and an exit at 9 PM
 * Eastern is already the NEXT UTC day, so flooring alone still rejects the
 * transfer the member made that same evening. One day covers every US zone.
 *
 * THE COST, stated plainly: a credit of the identical amount into the
 * destination account dated the day BEFORE the exit can now settle it. What
 * still holds it down — exact-amount match in $5 steps, destination-account
 * match, and the persisted `alreadySpent` set (index.js:309-317) so one
 * transfer settles one obligation.
 */
const GRACE_DAYS = 1;

/**
 * UTC midnight of the day containing `epochSeconds`.
 *
 * Plaid candidates are ALREADY on this grid (transactionsSync.js:39-41 parses
 * a date-only string). `incurredAt` is a full timestamp. Putting both on one
 * grid is the whole fix: without it the comparison is a timestamp against a
 * midnight and every same-day transfer loses.
 */
function startOfUTCDay(epochSeconds) {
  return Math.floor(epochSeconds / 86_400) * 86_400;
}

/** A negative amount is money arriving — Plaid's convention, not intuition's. */
function isMoneyIn(candidate) {
  return candidate.amount < 0;
}

/** The amount witnessed, regardless of sign. */
function magnitude(candidate) {
  return Math.abs(candidate.amount);
}

/**
 * Whether one candidate settles one obligation.
 *
 * Deliberately NOT matched on merchant name, category or description: those
 * are institution-dependent, unstable between pending and posted, and
 * matching on them would make the rule work at some banks and fail silently
 * at others.
 */
function settles(candidate, destinationAccountID, obligationAmount, incurredAt) {
  // Plaid returns transactions for EVERY account on the Item. A member whose
  // checking and savings are at the same bank has both here, so a credit
  // arriving in CHECKING of the right amount would otherwise settle an
  // obligation the member never paid into savings.
  if (candidate.accountID !== destinationAccountID) return false;
  if (!isMoneyIn(candidate)) return false;
  if (Math.abs(magnitude(candidate) - obligationAmount) >= 0.005) return false;
  // By CALENDAR DAY, with grace — not by timestamp. See GRACE_DAYS.
  const earliestAllowed = startOfUTCDay(incurredAt) - GRACE_DAYS * 86_400;
  if (candidate.date < earliestAllowed) return false;
  // The deadline is deliberately NOT floored: candidates arrive at UTC
  // midnight, so `incurredAt + 7d` already admits exactly the seventh UTC day
  // whatever hour the exit happened, and flooring it would change no real
  // candidate's verdict. Smallest diff wins.
  const deadline = incurredAt + WINDOW_DAYS * 86_400;
  return candidate.date <= deadline;
}

/**
 * The earliest qualifying credit as a match object, or null.
 *
 * `alreadySpent` (a Set of transaction ids) carries the ids that settled
 * other obligations. One transfer settles one obligation — without this, a
 * single $25 movement would clear an entire backlog of $25 stakes.
 */
function firstMatch(candidates, destinationAccountID, obligationID,
                    obligationAmount, incurredAt, alreadySpent) {
  const qualifying = candidates
    .filter((candidate) => {
      // BOTH ids, not just one. When a PENDING sighting settled an obligation
      // and its POSTED form arrives, the posted row carries a different
      // transactionID — checking only that id would let the same transfer
      // settle a second obligation.
      if (alreadySpent.has(candidate.transactionID)) return false;
      if (candidate.pendingTransactionID &&
          alreadySpent.has(candidate.pendingTransactionID)) return false;
      return true;
    })
    .filter((c) => settles(c, destinationAccountID, obligationAmount, incurredAt));

  if (qualifying.length === 0) return null;

  const earliest = qualifying.reduce((a, b) => (b.date < a.date ? b : a));
  return {
    obligationID,
    transactionID: earliest.transactionID,
    amount: magnitude(earliest),
    wasPending: earliest.isPending,
  };
}

/**
 * Resolves a posted transaction against a match made while it was pending.
 *
 * Plaid sets `pending_transaction_id` on the posted form. Ignoring it would
 * witness one transfer twice: once pending, once posted.
 *
 * Returns {kind:"updated", match} | {kind:"withdrawn"} | {kind:"unchanged"}.
 */
function reconcile(existing, posted) {
  if (posted.pendingTransactionID !== existing.transactionID) {
    return { kind: "unchanged" };
  }
  if (!isMoneyIn(posted) ||
      Math.abs(magnitude(posted) - existing.amount) >= 0.005) {
    // The posted form contradicts the sighting — the obligation re-surfaces,
    // the same integrity-bound pattern SettlementService already uses.
    return { kind: "withdrawn" };
  }
  return {
    kind: "updated",
    match: {
      obligationID: existing.obligationID,
      transactionID: posted.transactionID,
      amount: magnitude(posted),
      wasPending: false,
    },
  };
}

module.exports = { WINDOW_DAYS, GRACE_DAYS, startOfUTCDay, isMoneyIn, magnitude,
                   settles, firstMatch, reconcile };
