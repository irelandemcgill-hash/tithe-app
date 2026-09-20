"use strict";

/**
 * consequenceAmountBounds — the trigger-side guard on `onConsequenceRecord`.
 *
 * FD-127(7), PROPOSED 2026-09-20 — NOT YET RULED BY THE FOUNDER.
 *
 * `users/{uid}/consequences/{consequenceId}` is client-writable
 * (backend/firestore.rules:99-101: `allow read, write: if
 * request.auth.uid == uid`), and `onConsequenceRecord` (index.js) adds
 * `data.amount`, as written, to the community aggregate's
 * `totalRedirectedAllTime` with no upper bound — checked today only for
 * `Number.isFinite(...) && > 0`. A member's own token can write an
 * arbitrary amount into their own subcollection and inflate a total every
 * other member sees. No auth boundary is crossed; the amount itself is the
 * defect.
 *
 * The bounds here are NOT invented: they are the app's own stake range,
 * `TitheAmountPolicy.floor`/`.cap` (Tithe/Services/OnboardingStore.swift:26-27,
 * $10 floor / $200 cap, founder ruling F2a re-ruled 2026-08-13) — the same
 * literals `scripts/ship-check.sh`'s "Amount clamp literals" check guards on
 * the client side. A real member consequence can never carry an amount
 * outside this range; anything outside it did not come from the app.
 *
 * Pure: no network, no persistence, no clock. Mirrors the shape and test
 * convention of witnessRule.js / refreshCooldown.js.
 */

/**
 * FOUNDER-TUNABLE, but not independently — this pair must move WITH
 * `TitheAmountPolicy.floor`/`.cap` (`Tithe/Services/OnboardingStore.swift:26-27`)
 * if the founder ever changes the app's own stake range. There is no shared
 * source between the two languages for this one pair of numbers (unlike
 * `WINDOW_DAYS`/`GRACE_DAYS`, which has a Swift twin); a change to one side
 * without the other silently narrows or widens what the trigger accepts.
 */
const AMOUNT_FLOOR = 10;
const AMOUNT_CAP = 200;

/**
 * Whether `amount` is a value the app itself could have produced for a
 * savings/charity consequence. Deliberately strict: a non-number, NaN, or
 * an infinity must never be coerced into passing.
 */
function isValidConsequenceAmount(amount) {
  return typeof amount === "number" &&
    Number.isFinite(amount) &&
    amount >= AMOUNT_FLOOR &&
    amount <= AMOUNT_CAP;
}

module.exports = { AMOUNT_FLOOR, AMOUNT_CAP, isValidConsequenceAmount };
