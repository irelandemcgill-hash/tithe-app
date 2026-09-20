"use strict";

/**
 * refreshCooldown — the server-side per-member throttle on witnessCheck's
 * BILLED Plaid `transactionsRefresh` call.
 *
 * FD-127(4), PROPOSED 2026-09-20 — NOT YET RULED BY THE FOUNDER.
 *
 * `witnessCheck` (index.js) calls the billed `transactionsRefresh` whenever
 * the client passes `refresh: true` (the default). The only existing
 * throttle is on the DEVICE (`Tithe/Services/SettlementService.swift:249-263`,
 * `hasRecentBilledCheck`/`stampBilledCheck`), and it is not a duration: it
 * stamps ONE billed check per record per app FOREGROUND and the stamp is
 * cleared on every `.active` scenePhase transition
 * (`runWitnessMaintenance` → `clearBilledCheckStamps`, called from
 * `TitheApp.swift:1222`). A signed-in member with a linked bank can call the
 * raw callable directly — no app, no foreground, no device throttle at all —
 * and loop the billed refresh. Nobody's data is exposed and no money moves;
 * it is a bill, not a breach.
 *
 * This is a pure decision, tested standalone (mirrors `witnessRule.js`'s
 * shape and test convention). Pure: no network, no persistence, no clock of
 * its own — `now` and the stored stamp are both passed in as epoch seconds.
 */

/**
 * How long a member must wait between BILLED refreshes. FOUNDER-TUNABLE.
 *
 * Chosen INDEPENDENTLY of the device throttle — there is no device duration
 * to mirror (see the file header). Long enough that a legitimate single
 * foreground session (one claim tap) never issues a second billed call
 * inside it; short enough that a member who waits and taps "check again"
 * a minute later never notices it. A tighter loop than one call per minute
 * has no legitimate member story — the fastest real behavior is one claim
 * tap per obligation per foreground.
 */
const REFRESH_COOLDOWN_SECONDS = 60;

/**
 * Whether the BILLED `transactionsRefresh` call should be skipped because a
 * member already spent one inside the cooldown window.
 *
 * `lastBilledRefreshAt` is whatever is stored on the Plaid item doc
 * (`users/{uid}/plaidItems/{itemId}.lastBilledRefreshAt`, epoch seconds) — a
 * field ONLY this function ever writes (see index.js and
 * backend/firestore.rules:103-105, which denies all client read/write on
 * that collection). Absent, non-numeric or non-finite input never skips —
 * fails open to today's behavior rather than to a false throttle.
 */
function shouldSkipRefresh(lastBilledRefreshAt, nowSeconds) {
  if (typeof lastBilledRefreshAt !== "number" || !Number.isFinite(lastBilledRefreshAt)) {
    return false;
  }
  return (nowSeconds - lastBilledRefreshAt) < REFRESH_COOLDOWN_SECONDS;
}

module.exports = { REFRESH_COOLDOWN_SECONDS, shouldSkipRefresh };
