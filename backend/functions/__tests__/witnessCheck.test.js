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

function seedConsentedItem() {
  return db.doc(ITEM_PATH).set({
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
    await db.doc(ITEM_PATH).set({ accessToken: "access-1", itemId: "item-1", accountId: DEST });
    const res = await call();
    expect(res.outcome).toBe("notConsented");
    expect(plaidMocks.transactionsSync).not.toHaveBeenCalled();
    expect(plaidMocks.transactionsRefresh).not.toHaveBeenCalled();
  });

  test("no flag, but Plaid says transactions IS consented: the fact is written back, then the check proceeds", async () => {
    // Spec 3.2: the flag is set ONLY from backend-reported item state — and
    // /item/get IS that report. One ask, then the doc carries the fact.
    await db.doc(ITEM_PATH).set({ accessToken: "access-1", itemId: "item-1", accountId: DEST });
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

    plaidMocks.transactionsRefresh.mockRejectedValue(Object.assign(new Error("x"),
      { response: { data: { error_code: "PRODUCTS_NOT_SUPPORTED" } } }));
    onePage();
    expect((await call()).capability).toBe("refreshUnsupported");
  });

  test("no consent reports capability notConsented; no item reports noDestination", async () => {
    await db.doc(ITEM_PATH).set({ accessToken: "access-1", itemId: "item-1", accountId: DEST });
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
    await db.doc(ITEM_PATH).set({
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
