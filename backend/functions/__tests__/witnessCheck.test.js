"use strict";

// witnessCheck — the pipe assembled. Slice 3, Task 4.
//
// The §3.3 pin leads this file because it is the most important test in the
// slice: the consent copy promises "we keep that match and discard the rest",
// and here that is an ENUMERATED PROPERTY of the database, not a comment.

const admin = require("firebase-admin");
const fns = require("../index.js");
const plaidMocks = require("plaid").__plaidApiMocks;

const db = admin.__fakeDb;

const UID = "user-wc-1";
const ITEM_PATH = `users/${UID}/plaidItems/item-1`;
const DEST = "acct-dest";
const INCURRED = 1_000_000;

function plaidTxn(overrides = {}) {
  return {
    transaction_id: "txn-1",
    pending_transaction_id: null,
    account_id: DEST,
    amount: -25,
    date: "1970-01-12", // epoch 950400 < INCURRED? No — use explicit date below.
    pending: false,
    ...overrides,
  };
}

/** A credit that settles the standard $25 obligation: inside the window. */
function settlingTxn(overrides = {}) {
  // INCURRED=1_000_000 epoch sec = 1970-01-12T13:46:40Z. The rule compares
  // UTC-midnight epochs, so 1970-01-13 (1_036_800) is inside the 7-day window.
  return plaidTxn({ date: "1970-01-13", ...overrides });
}

function call(data = {}, auth = { uid: UID }) {
  return fns.witnessCheck.run({
    data: { obligationID: "ob-1", amount: 25, incurredAt: INCURRED, ...data },
    auth,
    rawRequest: {},
  });
}

// Every seeded item carries purpose: "destination" — ENG-3 C-1 (addendum 52):
// the witness watches only the newest destination item, so a seed without
// purpose is a LEGACY item and is not watched (pinned in the C-1 describe).
function seedConsentedItem() {
  return db.doc(ITEM_PATH).set({ purpose: "destination",
    accessToken: "access-1",
    itemId: "item-1",
    accountId: DEST,
    transactionsConsented: true,
  });
}

function onePage({ added = [], modified = [], removed = [] } = {}) {
  plaidMocks.transactionsSync.mockResolvedValueOnce({
    data: { added, modified, removed, next_cursor: "c-next", has_more: false },
  });
}

beforeEach(() => {
  db.__reset();
  for (const m of ["transactionsSync", "transactionsRefresh", "itemGet"]) {
    plaidMocks[m].mockReset();
  }
  plaidMocks.transactionsRefresh.mockResolvedValue({ data: { request_id: "r" } });
  plaidMocks.itemGet.mockResolvedValue({ data: { item: { consented_products: [] } } });
  db.doc(`users/${UID}`).set({ email: "wc@test" });
});

describe("§3.3 — match and discard, as a property of the database", () => {
  test("after a full match cycle the ONLY new documents are the match and the cursor", async () => {
    // Mutant that must die: persist candidates "for debugging". The consent
    // copy's fourth sentence is enforced HERE.
    await seedConsentedItem();
    const before = new Set(db.docs.keys());
    onePage({ added: [
      settlingTxn({ transaction_id: "match-me" }),
      settlingTxn({ transaction_id: "bystander-1", amount: -999 }),
      plaidTxn({ transaction_id: "bystander-2", amount: 4.5, date: "1970-01-13" }),
    ]});

    const res = await call();
    expect(res.outcome).toBe("match");

    const newPaths = [...db.docs.keys()].filter((p) => !before.has(p));
    expect(newPaths).toEqual([`users/${UID}/witness/ob-1`]);
    // The cursor rides the EXISTING item doc — an update, not a new doc.
    expect((await db.doc(ITEM_PATH).get()).data().transactionsCursor).toBe("c-next");
    // And no stored value anywhere contains the bystanders.
    const everything = JSON.stringify([...db.docs.entries()]);
    expect(everything).not.toContain("bystander-1");
    expect(everything).not.toContain("bystander-2");
  });

  test("a noMatch cycle persists the cursor and NOTHING else", async () => {
    await seedConsentedItem();
    const before = new Set(db.docs.keys());
    onePage({ added: [settlingTxn({ transaction_id: "wrong", amount: -999 })] });

    const res = await call();
    expect(res.outcome).toBe("noMatch");
    expect([...db.docs.keys()].filter((p) => !before.has(p))).toEqual([]);
    expect((await db.doc(ITEM_PATH).get()).data().transactionsCursor).toBe("c-next");
  });
});

describe("the consent guard — reading without consent must be impossible", () => {
  test("no consent flag and Plaid reports none: notConsented, and NEITHER refresh nor sync was called", async () => {
    // Mutant that must die: sync anyway. This is the one thing the product
    // must never do.
    await db.doc(ITEM_PATH).set({ purpose: "destination", accessToken: "access-1", itemId: "item-1", accountId: DEST });
    const res = await call();
    expect(res.outcome).toBe("notConsented");
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
  });

  test("no flag, but Plaid says transactions IS consented: the fact is written back, then the check proceeds", async () => {
    // Spec 3.2: the flag is set ONLY from backend-reported item state — and
    // /item/get IS that report. One ask, then the doc carries the fact.
    await db.doc(ITEM_PATH).set({ purpose: "destination", accessToken: "access-1", itemId: "item-1", accountId: DEST });
    plaidMocks.itemGet.mockResolvedValue({
      data: { item: { consented_products: ["auth", "transactions"] } },
    });
    onePage({ added: [settlingTxn()] });

    const res = await call();
    expect(res.outcome).toBe("match");
    expect((await db.doc(ITEM_PATH).get()).data().transactionsConsented).toBe(true);
  });

  test("with the flag already true, Plaid is not re-asked about consent", async () => {
    await seedConsentedItem();
    onePage();
    await call();
    expect(plaidMocks.itemGet).not.toHaveBeenCalled();
  });

  test("unauthenticated calls reject before any Plaid or Firestore read", async () => {
    await expect(call({}, null)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
    expect(plaidMocks.itemGet).not.toHaveBeenCalled();
  });

  test("no linked item at all: notConsented", async () => {
    const res = await call();
    expect(res.outcome).toBe("notConsented");
  });
});

describe("the request is validated at the boundary", () => {
  test("a missing or non-positive amount is refused before Plaid", async () => {
    await seedConsentedItem();
    for (const amount of [undefined, 0, -25, "25", NaN]) {
      await expect(call({ amount })).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("a missing obligationID or incurredAt is refused", async () => {
    await seedConsentedItem();
    await expect(call({ obligationID: undefined })).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(call({ incurredAt: undefined })).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("the client cannot supply a window — the server's law governs", async () => {
    // A client-widened window would let an unrelated same-amount transfer
    // match. windowDays in the request is ignored: a credit beyond the
    // server's 7-day window stays unmatched no matter what the client asks.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ date: "1970-02-01" })] }); // far outside
    const res = await call({ windowDays: 3650 });
    expect(res.outcome).toBe("noMatch");
  });
});

describe("refresh is best-effort", () => {
  test("PRODUCTS_NOT_SUPPORTED is flagged and the sync still runs", async () => {
    await seedConsentedItem();
    const err = new Error("unsupported");
    err.response = { data: { error_code: "PRODUCTS_NOT_SUPPORTED" } };
    plaidMocks.transactionsRefresh.mockRejectedValue(err);
    onePage({ added: [settlingTxn()] });

    const res = await call();
    expect(res.outcome).toBe("match");
    expect(res.refreshUnsupported).toBe(true);
    expect(plaidMocks.transactionsSync).toHaveBeenCalled();
  });
});

describe("boundaries this slice refuses to cross", () => {
  test("a match settles NOTHING — no consequence doc is created or touched", async () => {
    // Slice 4's boundary, pinned here so it cannot creep in silently.
    await seedConsentedItem();
    onePage({ added: [settlingTxn()] });
    await call();
    const paths = [...db.docs.keys()];
    expect(paths.filter((p) => p.includes("/consequences/"))).toEqual([]);
  });

  test("one transfer cannot settle a second obligation across calls", async () => {
    // The spent-set is PERSISTED via the witness collection, not memory.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "the-one" })] });
    const first = await call({ obligationID: "ob-1" });
    expect(first.outcome).toBe("match");

    onePage({ added: [settlingTxn({ transaction_id: "the-one" })] });
    const second = await call({ obligationID: "ob-2" });
    expect(second.outcome).toBe("noMatch");
  });
});

describe("Slice 4 deltas — refresh flag, capability, reconcile", () => {
  test("refresh:false drains the cursor without calling transactionsRefresh", async () => {
    // The free auto-check. Mutant that must die: refresh regardless of the flag.
    await seedConsentedItem();
    onePage({ added: [settlingTxn()] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("match");
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsSync).toHaveBeenCalled();
  });

  test("the default still refreshes (the billed manual check)", async () => {
    await seedConsentedItem();
    onePage();
    await call();
    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(1);
  });

  test("every response carries the capability the client must not infer", async () => {
    await seedConsentedItem();
    onePage();
    expect((await call()).capability).toBe("available");

    // AMENDED 2026-09-20 under FD-127(4) (PROPOSED — the founder has not
    // ruled). The refresh cooldown (refreshCooldown.js) now skips the second
    // call's billed refresh outright unless the clock has moved past
    // REFRESH_COOLDOWN_SECONDS — which, in a synchronous test, it otherwise
    // never would. This pin is about the capability SHAPE, not call timing,
    // so the clock is advanced past the cooldown to keep exercising the
    // PRODUCTS_NOT_SUPPORTED path the pin exists for. See
    // "the server-side refresh cooldown" describe block below for the
    // cooldown's own pins, including the case this amendment steps around
    // (a second call inside the cooldown skips the billed refresh).
    const { REFRESH_COOLDOWN_SECONDS } = require("../refreshCooldown.js");
    const realNow = Date.now;
    Date.now = () => realNow() + (REFRESH_COOLDOWN_SECONDS + 1) * 1000;
    try {
      plaidMocks.transactionsRefresh.mockRejectedValue(Object.assign(new Error("x"),
        { response: { data: { error_code: "PRODUCTS_NOT_SUPPORTED" } } }));
      onePage();
      expect((await call()).capability).toBe("refreshUnsupported");
    } finally {
      Date.now = realNow;
    }
  });

  test("no consent reports capability notConsented; no item reports noDestination", async () => {
    await db.doc(ITEM_PATH).set({ purpose: "destination", accessToken: "access-1", itemId: "item-1", accountId: DEST });
    expect((await call()).capability).toBe("notConsented");
    db.__reset();
    db.doc(`users/${UID}`).set({ email: "wc@test" });
    expect((await call()).capability).toBe("noDestination");
  });

  test("a pending match whose posted form disagrees is WITHDRAWN — and the doc is removed", async () => {
    // §3.3 still holds: withdrawal removes a document, it never adds one.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    expect((await call()).outcome).toBe("match");
    const before = new Set(db.docs.keys());

    onePage({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    amount: -19, pending: false })] });
    const res = await call();
    expect(res.outcome).toBe("withdrawn");
    expect(res.match).toBeUndefined();
    expect(db.docs.has(`users/${UID}/witness/ob-1`)).toBe(false);
    expect([...db.docs.keys()].filter((p) => !before.has(p))).toEqual([]);
  });

  test("a pending match whose posted form agrees is UPDATED to the posted id", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    await call();
    onePage({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    pending: false })] });
    const res = await call();
    expect(res.outcome).toBe("updated");
    const doc = (await db.doc(`users/${UID}/witness/ob-1`).get()).data();
    expect(doc.transactionID).toBe("post-1");
    expect(doc.wasPending).toBe(false);
  });

  test("an item flagged for relink reports capability itemDisconnected and touches no Plaid endpoint", async () => {
    // Mutant that must die: ignore the relink flag.
    await seedConsentedItem();
    await db.doc(`users/${UID}`).set({
      email: "wc@test", plaidNeedsRelink: true, plaidRelinkItemId: "item-1",
    });
    const res = await call();
    expect(res.outcome).toBe("notConsented");
    expect(res.capability).toBe("itemDisconnected");
    expect(plaidMocks.itemGet).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("a consented item with no destination account reports noDestination, not an error", async () => {
    // The member linked, consented, and never picked the savings account the
    // obligation is supposed to land in. That is a STRUCTURAL fact about the
    // witness — the thing Ruling C's attestation exists for — so it comes back
    // as a capability the client can act on, never as a thrown callable error
    // the sheet can only render as "that didn't go through".
    // Mutant that must die: throw failed-precondition here.
    await db.doc(ITEM_PATH).set({ purpose: "destination",
      accessToken: "access-1", itemId: "item-1", transactionsConsented: true,
      // accountId deliberately absent
    });
    const res = await call();
    expect(res).toEqual({ outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" });
    // And nothing was spent at Plaid to learn it.
    expect(plaidMocks.itemGet).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("reconcile persists the witness-doc mutation before the cursor — a failed write leaves the cursor un-advanced", async () => {
    // Mutant that must die: restore the old order (cursor before the doc
    // write). A doc-write failure must never leave the batch's progress
    // marker advanced past the row it failed to record.
    await seedConsentedItem();
    plaidMocks.transactionsSync.mockResolvedValueOnce({
      data: { added: [settlingTxn({ transaction_id: "pend-1", pending: true })],
              modified: [], removed: [], next_cursor: "c-1", has_more: false },
    });
    expect((await call()).outcome).toBe("match");
    expect((await db.doc(ITEM_PATH).get()).data().transactionsCursor).toBe("c-1");

    plaidMocks.transactionsSync.mockResolvedValueOnce({
      data: { added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    amount: -19, pending: false })],
              modified: [], removed: [], next_cursor: "c-2", has_more: false },
    });
    db.__failNextWrite(`users/${UID}/witness/ob-1`, new Error("boom"));
    await expect(call()).rejects.toMatchObject({ code: "internal" });
    expect((await db.doc(ITEM_PATH).get()).data().transactionsCursor).toBe("c-1");
  });
});

// ---------------------------------------------------------------------------
// FD-123(c) — one call checks ALL of the member's outstanding obligations
// before the cursor advances. PROPOSED; see
// .planning/proposals/2026-09-19-witness-all-obligations.md.
//
// The defect these pins exist for: candidates live only in this function's
// memory (transactionsSync.js:96-112) while the cursor is persisted on EVERY
// outcome (index.js noMatch path). Checking obligation A therefore drains and
// discards the credit that would have settled obligation B — permanently,
// because /transactions/sync never re-delivers a row it has already reported.
// ---------------------------------------------------------------------------
describe("FD-123(c) — all outstanding obligations, one drain", () => {
  /** The whole-list form of a request: the legacy triple names the PRIMARY. */
  function callAll(primary, obligations, extra = {}) {
    return fns.witnessCheck.run({
      data: { ...primary, obligations, ...extra },
      auth: { uid: UID },
      rawRequest: {},
    });
  }

  const A = { obligationID: "ob-A", amount: 25, incurredAt: INCURRED };
  const B = { obligationID: "ob-B", amount: 40, incurredAt: INCURRED + 86_400 };

  test("the credit that settles the OTHER obligation is not discarded by this call", async () => {
    // The two-obligation scenario, verbatim from FD-123(c): A=$25, B=$40, and
    // the member moved $40 for B. Checking A must not throw B's evidence away.
    //
    // *** NAMED MUTANT (c1) — advance the cursor after matching only the
    // primary obligation (i.e. drop the loop and keep firstMatch for one):
    // B's result becomes noMatch here and stays noMatch forever. Dies.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "the-40", amount: -40 })] });

    const res = await callAll(A, [A, B]);

    expect(res.outcome).toBe("noMatch");                    // A, the primary, is unpaid
    expect(res.results["ob-A"].outcome).toBe("noMatch");
    expect(res.results["ob-B"].outcome).toBe("match");      // B's credit was seen
    expect(res.results["ob-B"].match.transactionID).toBe("the-40");
    expect((await db.doc(`users/${UID}/witness/ob-B`).get()).data().transactionID).toBe("the-40");
    // The cursor moved exactly once, after every obligation was considered.
    expect((await db.doc(ITEM_PATH).get()).data().transactionsCursor).toBe("c-next");
  });

  test("a match recorded for another obligation is returned on ITS own later check", async () => {
    // The durable half. The cursor has moved past the transaction, so a fresh
    // drain can never see it again — the stored match must answer for it.
    //
    // *** NAMED MUTANT (c2) — delete the stored-match replay (fall through to
    // firstMatch): B's second check returns noMatch although the server
    // witnessed and recorded the transfer. Dies here.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "the-40", amount: -40 })] });
    await callAll(A, [A, B]);

    onePage();  // a later drain: nothing new at all
    const res = await callAll(B, [B, A]);
    expect(res.outcome).toBe("match");
    expect(res.match).toEqual({ obligationID: "ob-B", transactionID: "the-40",
                                amount: 40, wasPending: false });
  });

  test("same-amount twins: one credit settles exactly one, the earlier-incurred", async () => {
    // Deterministic order is the rule, not luck: earliest incurredAt first.
    await seedConsentedItem();
    const early = { obligationID: "ob-late-id", amount: 25, incurredAt: INCURRED };
    const late = { obligationID: "ob-aaa-id", amount: 25, incurredAt: INCURRED + 86_400 };
    onePage({ added: [settlingTxn({ transaction_id: "one-25" })] });

    const res = await callAll(late, [late, early]);
    expect(res.results["ob-late-id"].outcome).toBe("match");   // incurred first
    expect(res.results["ob-aaa-id"].outcome).toBe("noMatch");
    expect(res.outcome).toBe("noMatch");                       // the primary is `late`
    expect(db.docs.has(`users/${UID}/witness/ob-aaa-id`)).toBe(false);
  });

  test("§3.3 holds across the whole list: the only new documents are matches", async () => {
    // The privacy property, re-enumerated for the multi-obligation shape.
    // Mutant that must die: stash the drained candidates "so the next call can
    // use them".
    await seedConsentedItem();
    const before = new Set(db.docs.keys());
    onePage({ added: [
      settlingTxn({ transaction_id: "the-25" }),
      settlingTxn({ transaction_id: "the-40", amount: -40 }),
      settlingTxn({ transaction_id: "bystander-3", amount: -999 }),
    ]});

    await callAll(A, [A, B]);

    const newPaths = [...db.docs.keys()].filter((p) => !before.has(p)).sort();
    expect(newPaths).toEqual([`users/${UID}/witness/ob-A`, `users/${UID}/witness/ob-B`]);
    expect(JSON.stringify([...db.docs.entries()])).not.toContain("bystander-3");
  });

  test("a legacy single-obligation request behaves exactly as it does today", async () => {
    // An installed build that knows nothing about `obligations` must be
    // untouched — same outcome, same match, same cursor.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "the-one" })] });
    const res = await call();
    expect(res.outcome).toBe("match");
    expect(res.match).toEqual({ obligationID: "ob-1", transactionID: "the-one",
                                amount: 25, wasPending: false });
    expect((await db.doc(ITEM_PATH).get()).data().transactionsCursor).toBe("c-next");
    expect([...db.docs.keys()].filter((p) => p.includes("/witness/")))
      .toEqual([`users/${UID}/witness/ob-1`]);
  });

  test("pending -> posted reconcile still works with the list present", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    expect((await callAll(A, [A, B])).results["ob-A"].outcome).toBe("match");

    onePage({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    pending: false })] });
    const res = await callAll(A, [A, B]);
    expect(res.outcome).toBe("updated");
    expect(res.match.transactionID).toBe("post-1");
    const doc = (await db.doc(`users/${UID}/witness/ob-A`).get()).data();
    expect(doc.wasPending).toBe(false);
  });

  test("a withdrawal inside the list still REMOVES a document and never adds one", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    await callAll(A, [A, B]);
    const before = new Set(db.docs.keys());

    onePage({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1",
                                    amount: -19, pending: false })] });
    const res = await callAll(A, [A, B]);
    expect(res.outcome).toBe("withdrawn");
    expect(res.match).toBeUndefined();
    expect(db.docs.has(`users/${UID}/witness/ob-A`)).toBe(false);
    expect([...db.docs.keys()].filter((p) => !before.has(p))).toEqual([]);
  });

  test("one transfer still settles one obligation, across calls as well as within one", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "the-one" })] });
    const twin = { obligationID: "ob-twin", amount: 25, incurredAt: INCURRED + 86_400 };
    expect((await callAll(A, [A, twin])).results["ob-A"].outcome).toBe("match");

    onePage({ added: [settlingTxn({ transaction_id: "the-one" })] });
    expect((await callAll(twin, [twin])).outcome).toBe("noMatch");
  });

  test("a malformed obligations list is refused at the boundary, before Plaid", async () => {
    // Trust boundary: the client supplies WHAT to check and nothing else. A
    // list is member data, so it is validated exactly as the triple is.
    await seedConsentedItem();
    const bad = [
      "not-an-array",
      [{ obligationID: "", amount: 25, incurredAt: INCURRED }],
      [{ obligationID: "ob-x", amount: 0, incurredAt: INCURRED }],
      [{ obligationID: "ob-x", amount: 25, incurredAt: "soon" }],
      [{ obligationID: "ob-x", amount: 25 }],
      new Array(26).fill(A),
    ];
    for (const obligations of bad) {
      await expect(callAll(A, obligations)).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("the list cannot widen the server's window, and cannot name another member's obligation shape", async () => {
    // The list is WHAT, never HOW: a windowDays riding along is ignored as
    // before, and an entry outside the window simply does not match.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ date: "1970-02-01", amount: -40 })] });
    const res = await callAll(A, [A, B], { windowDays: 3650 });
    expect(res.results["ob-B"].outcome).toBe("noMatch");
  });
});

// ---------------------------------------------------------------------------
// FD-127(4) — a server-side cooldown on the BILLED transactionsRefresh call.
// PROPOSED; see .planning/proposals/2026-09-20-witness-refresh-cooldown.md.
//
// The pure decision (REFRESH_COOLDOWN_SECONDS, shouldSkipRefresh) is pinned
// standalone in refreshCooldown.test.js. These pins are the WIRING: the
// stamp is written to a location the client cannot touch
// (users/{uid}/plaidItems/{itemId}.lastBilledRefreshAt —
// backend/firestore.rules:103-105 denies all client read/write there), it is
// read before the refresh call, and — the property that matters most to a
// member — being inside the cooldown must NEVER refuse the witness check
// itself: the sync/match still runs, only the billed refresh is skipped.
// ---------------------------------------------------------------------------
describe("FD-127(4) — the server-side refresh cooldown", () => {
  const { REFRESH_COOLDOWN_SECONDS } = require("../refreshCooldown.js");

  test("first call in a while: refresh runs, and the item doc is stamped", async () => {
    await seedConsentedItem();
    onePage();
    await call();
    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(1);
    const stamp = (await db.doc(ITEM_PATH).get()).data().lastBilledRefreshAt;
    expect(typeof stamp).toBe("number");
    expect(Math.abs(stamp - Math.floor(Date.now() / 1000))).toBeLessThan(5);
  });

  test("a second refresh:true call inside the cooldown skips the BILLED call — but still matches", async () => {
    // *** NAMED MUTANT (cooldown-1) — call transactionsRefresh unconditionally
    // (drop the shouldSkipRefresh guard): transactionsRefresh would be called
    // twice here instead of once. Dies.
    await seedConsentedItem();
    onePage();
    await call(); // spends the cooldown

    onePage({ added: [settlingTxn()] });
    const res = await call();

    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(1); // not 2
    // The member-visible effect of being inside the cooldown is NOTHING: the
    // read-only sync/match still ran and still found the transfer.
    expect(res.outcome).toBe("match");
  });

  test("once the cooldown has elapsed, the next refresh:true call bills again", async () => {
    await seedConsentedItem();
    onePage();
    await call();
    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(1);

    const realNow = Date.now;
    Date.now = () => realNow() + (REFRESH_COOLDOWN_SECONDS + 1) * 1000;
    try {
      onePage();
      await call({ obligationID: "ob-2" });
    } finally {
      Date.now = realNow;
    }
    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(2);
  });

  test("refresh:false (the free auto-check) neither reads nor spends the cooldown", async () => {
    await seedConsentedItem();
    onePage({ added: [settlingTxn()] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("match");
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect((await db.doc(ITEM_PATH).get()).data().lastBilledRefreshAt).toBeUndefined();
  });

  test("the client cannot pre-seed or clear its own cooldown — the field is never accepted from request.data", async () => {
    // The rules already deny this at the database (plaidItems: read,write:
    // false), but the callable must not read a client-supplied override
    // either, since a lenient boundary here would make the rules moot for
    // this one field.
    await seedConsentedItem();
    onePage();
    await call({ lastBilledRefreshAt: 0 });
    expect(plaidMocks.transactionsRefresh).toHaveBeenCalledTimes(1); // ran anyway — the field was ignored, not honored
  });
});

// ---------------------------------------------------------------------------
// ENG-3 C-1 (register §T addendum 52): the witness watches the newest
// DESTINATION item and never falls back to the source. Before the fix the
// newest item of ANY purpose was watched, so a later source link moved the
// witness onto checking.
// ---------------------------------------------------------------------------
describe("ENG-3 C-1 — the witness watches the newest DESTINATION item", () => {
  const { Timestamp } = admin.firestore;
  const SOURCE_PATH = `users/${UID}/plaidItems/item-src`;
  const NOT_WATCHED = { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };

  function seedSource(createdAtMs, extra = {}) {
    db.__setDoc(SOURCE_PATH, {
      accessToken: "access-src", itemId: "item-src", accountId: "acct-checking",
      purpose: "source", transactionsConsented: true, createdAt: Timestamp.fromMillis(createdAtMs), ...extra,
    });
  }
  function seedDestination(createdAtMs) {
    db.__setDoc(ITEM_PATH, {
      accessToken: "access-1", itemId: "item-1", accountId: DEST,
      purpose: "destination", transactionsConsented: true, createdAt: Timestamp.fromMillis(createdAtMs),
    });
  }

  test("a NEWER source item does not displace the older destination", async () => {
    // *** NAMED MUTANT M-C1a — the unfiltered selector newestPlaidItem(itemsSnap). Dies here.
    seedDestination(1_000);
    seedSource(2_000);
    onePage({ added: [settlingTxn()] });
    const res = await call();
    expect(res.outcome).toBe("match");
    expect(plaidMocks.transactionsSync).toHaveBeenCalledWith(
      expect.objectContaining({ access_token: "access-1" }));
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalledWith(
      expect.objectContaining({ access_token: "access-src" }));
  });

  test("two destination items: the NEWER one is watched, the older never touched (P2-2)", async () => {
    // *** NAMED MUTANT M-C1c — select the OLDEST destination item. Dies here.
    db.__setDoc(`users/${UID}/plaidItems/item-old`, {
      accessToken: "access-old", itemId: "item-old", accountId: DEST,
      purpose: "destination", transactionsConsented: true, createdAt: Timestamp.fromMillis(1_000),
    });
    seedDestination(2_000);
    onePage({ added: [settlingTxn()] });
    const res = await call();
    expect(res.outcome).toBe("match");
    const tokens = plaidMocks.transactionsSync.mock.calls.map(([req]) => req.access_token);
    expect(tokens).toEqual(["access-1"]);
  });

  test("only a source item: noDestination, never a fallback to the source, and Plaid untouched", async () => {
    // *** NAMED MUTANT M-C1b — fall back to newestPlaidItem when no destination exists. Dies here.
    seedSource(2_000);
    expect(await call()).toEqual(NOT_WATCHED);
    expect(plaidMocks.itemGet).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("a legacy item with no purpose is not watched (addendum 52; her production check counts these)", async () => {
    db.__setDoc(ITEM_PATH, { accessToken: "access-1", itemId: "item-1", accountId: DEST,
                             transactionsConsented: true });
    expect(await call()).toEqual(NOT_WATCHED);
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
  });

  test("a relink flag on the SOURCE does not block the destination's check", async () => {
    seedDestination(1_000);
    seedSource(2_000);
    await db.doc(`users/${UID}`).set({ email: "wc@test", plaidNeedsRelink: true, plaidRelinkItemId: "item-src" });
    onePage({ added: [settlingTxn()] });
    const res = await call();
    expect(res.capability).toBe("available");
    expect(res.outcome).toBe("match");
  });
});

// ---------------------------------------------------------------------------
// ENG-3 C-2 (register §T addendum 52): Plaid reports a pending transaction
// that never posts (cancelled, reversed) in `removed`. transactionsSync.js
// already returns removedIds; witnessCheck now consumes them — but only for a
// stored PENDING match with NO posted form in the same drain, because Plaid
// also removes the pending id when it posts.
// ---------------------------------------------------------------------------
describe("ENG-3 C-2 — Plaid's `removed` withdraws a pending match", () => {
  async function storePendingMatch() {
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "pend-1", pending: true })] });
    expect((await call()).outcome).toBe("match");
  }
  function drain({ added = [], removed = [], next = "c-after" } = {}) {
    plaidMocks.transactionsSync.mockResolvedValueOnce({
      data: { added, modified: [], removed, next_cursor: next, has_more: false },
    });
  }

  test("pending match, its id in `removed`, no posted form: withdrawn, doc deleted, cursor advanced", async () => {
    // *** NAMED MUTANT M-C2a — delete the removedIds branch. Dies here.
    await storePendingMatch();
    const before = new Set(db.docs.keys());
    drain({ removed: [{ transaction_id: "pend-1", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("withdrawn");
    expect(res.results["ob-1"]).toEqual({ outcome: "withdrawn" });
    expect(res.match).toBeUndefined();
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
    expect([...db.docs.keys()].filter((p) => !before.has(p))).toEqual([]);
    expect(db.__getDoc(ITEM_PATH).transactionsCursor).toBe("c-after");
  });

  test("pending id in `removed` WITH its agreeing posted form in the same drain: updated, never withdrawn", async () => {
    // Plaid removes the pending id when it posts. A removal alone is not a reversal.
    // *** NAMED MUTANT M-C2b — the report's literal placement (removal check
    // BEFORE the posted-form lookup). Dies here.
    await storePendingMatch();
    drain({
      removed: [{ transaction_id: "pend-1", account_id: DEST }],
      added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1", pending: false })],
    });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("updated");
    expect(db.__getDoc(`users/${UID}/witness/ob-1`).transactionID).toBe("post-1");
  });

  test("a POSTED match is not withdrawn by `removed` (the converted scope is pending only)", async () => {
    // *** NAMED MUTANT M-C2c — apply the removal check to any stored match. Dies here.
    await seedConsentedItem();
    onePage({ added: [settlingTxn({ transaction_id: "post-9" })] });
    expect((await call()).outcome).toBe("match");
    drain({ removed: [{ transaction_id: "post-9", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("match");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(true);
  });

  test("a removal of some OTHER transaction leaves the pending match standing", async () => {
    await storePendingMatch();
    drain({ removed: [{ transaction_id: "someone-else", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("noMatch");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(true);
  });

  // P1-1 (review of the C-2 commit): Plaid's docs say a posted row RARELY
  // arrives without `pending_transaction_id`. The pending id is in `removed`,
  // the posted row is in `added`, and nothing links them. Withdrawing before
  // firstMatch would mark a member who paid as withdrawn.
  test("pending id in `removed` with an UNLINKED posted row that settles: match on the posted row, never withdrawn", async () => {
    // *** NAMED MUTANT M-P1a — an unconditional `continue` in the removal branch. Dies here.
    await storePendingMatch();
    drain({
      removed: [{ transaction_id: "pend-1", account_id: DEST }],
      added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: null, pending: false })],
    });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("match");
    expect(res.results["ob-1"].outcome).toBe("match");
    expect(res.match).toEqual(expect.objectContaining({ transactionID: "post-1", wasPending: false }));
    const doc = db.__getDoc(`users/${UID}/witness/ob-1`);
    expect(doc.transactionID).toBe("post-1");
    expect(doc.wasPending).toBe(false);
  });

  test("pending id in `removed` with an unlinked posted row of a DIFFERENT amount: withdrawn, doc deleted", async () => {
    await storePendingMatch();
    drain({
      removed: [{ transaction_id: "pend-1", account_id: DEST }],
      added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: null, pending: false, amount: -30 })],
    });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("withdrawn");
    expect(res.results["ob-1"]).toEqual({ outcome: "withdrawn" });
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
  });

  test("a pending row added AND removed in the same drain, no stored match: noMatch, no doc", async () => {
    // *** NAMED MUTANT M-P1b — the fresh match reads `candidates`, not `live`. Dies here.
    await seedConsentedItem();
    drain({
      added: [settlingTxn({ transaction_id: "pend-x", pending: true })],
      removed: [{ transaction_id: "pend-x", account_id: DEST }],
    });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("noMatch");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
  });

  // ENG-3 review X1: the withdraw guard must read the LIVE list. A pending row
  // added AND removed in this drain is not live money; if the guard read
  // `candidates` it would count pend-z as settling ob-1 and fall through to a
  // fresh match instead of withdrawing.
  test("pending match removed, and a NEW same-amount pending added AND removed in the same drain: withdrawn, doc deleted", async () => {
    // *** NAMED MUTANT M-X1 — the withdraw guard's firstMatch reads `candidates`, not `live`. Dies here.
    await storePendingMatch();
    drain({
      added: [settlingTxn({ transaction_id: "pend-z", pending: true })],
      removed: [
        { transaction_id: "pend-1", account_id: DEST },
        { transaction_id: "pend-z", account_id: DEST },
      ],
    });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("withdrawn");
    expect(res.results["ob-1"]).toEqual({ outcome: "withdrawn" });
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
  });

  // S-1 (register §T addendum 62): a match held on a still-pending row keeps that row. Neither
  // posted nor removed in this drain → noMatch, doc kept; never a fresh firstMatch, which could
  // only find ANOTHER obligation's credit (its own pending id is spent).
  function callAll(primary, obligations, extra = {}) {
    return fns.witnessCheck.run({
      data: { ...primary, obligations, ...extra },
      auth: { uid: UID },
      rawRequest: {},
    });
  }
  const OB1 = { obligationID: "ob-1", amount: 25, incurredAt: INCURRED };
  const OB2 = { obligationID: "ob-2", amount: 25, incurredAt: INCURRED + 3_600 };

  test("S-1: a held pending match does not take a newer obligation's same-amount credit", async () => {
    // *** NAMED MUTANT M-S1a — delete the S-1 guard (fall through to firstMatch). Dies here.
    await storePendingMatch();                                  // ob-1 held on pend-1
    drain({ added: [settlingTxn({ transaction_id: "pend-2", pending: true })] });
    const res = await callAll(OB2, [OB2, OB1], { refresh: false });  // the member's check for ob-2
    expect(res.results["ob-1"]).toEqual({ outcome: "noMatch" });
    expect(res.outcome).toBe("match");                          // ob-2, the primary, gets its own payment
    expect(res.match).toEqual(expect.objectContaining({ obligationID: "ob-2", transactionID: "pend-2" }));
    expect(db.__getDoc(`users/${UID}/witness/ob-1`).transactionID).toBe("pend-1");
    expect(db.__getDoc(`users/${UID}/witness/ob-2`).transactionID).toBe("pend-2");
  });

  test("S-1: alone, a held pending match answers noMatch and keeps its doc", async () => {
    // `other-25` is an unlinked POSTED same-amount row with the pending id NOT removed: the
    // plan's G5 shape. S-1 keeps the pending match; Plaid documents the removal arriving in
    // the same update as its posted row, which P1-1 then resolves.
    await storePendingMatch();
    drain({ added: [settlingTxn({ transaction_id: "other-25", pending: false })] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("noMatch");
    expect(res.match).toBeUndefined();
    const doc = db.__getDoc(`users/${UID}/witness/ob-1`);
    expect(doc.transactionID).toBe("pend-1");
    expect(doc.wasPending).toBe(true);
    expect(db.__getDoc(ITEM_PATH).transactionsCursor).toBe("c-after");   // the cursor still advances
  });

  test("S-1: after a kept noMatch, the posted form still reconciles the match", async () => {
    await storePendingMatch();
    drain();                                                    // nothing new: kept
    expect((await call({ refresh: false })).outcome).toBe("noMatch");
    drain({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: "pend-1", pending: false })] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("updated");
    expect(db.__getDoc(`users/${UID}/witness/ob-1`).transactionID).toBe("post-1");
  });

  // S-1 KNOWN LIMIT (plan G5, corrected 2026-10-03; her ruling R1, register §T addendum 63).
  // If Plaid delivered an UNLINKED posted row in one update and the pending removal in a
  // LATER one, P1-1 cannot see the posted row (it reads this drain only), and C-2 withdraws a
  // paid obligation. Plaid documents the pair "within the same overall update". This pins the
  // accepted behaviour so any change to it is deliberate; R2 in the plan is the fix if the split
  // is ever seen.
  test("S-1 known limit (R1): a split update withdraws; this is pinned, not endorsed", async () => {
    await storePendingMatch();
    drain({ added: [settlingTxn({ transaction_id: "post-1", pending_transaction_id: null, pending: false })] });
    expect((await call({ refresh: false })).outcome).toBe("noMatch");   // update 1: posted row, no removal
    drain({ removed: [{ transaction_id: "pend-1", account_id: DEST }] });
    const res = await call({ refresh: false });                         // update 2: the removal alone
    expect(res.outcome).toBe("withdrawn");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
  });

  test("S-1: after a kept noMatch, a later removal still withdraws", async () => {
    await storePendingMatch();
    drain();
    expect((await call({ refresh: false })).outcome).toBe("noMatch");
    drain({ removed: [{ transaction_id: "pend-1", account_id: DEST }] });
    const res = await call({ refresh: false });
    expect(res.outcome).toBe("withdrawn");
    expect(db.__hasDoc(`users/${UID}/witness/ob-1`)).toBe(false);
  });
});
