"use strict";

// transactionsSync — the sync engine. Slice 3, Task 3.
//
// Cursor-driven /transactions/sync with pagination, the mid-drain mutation
// restart (Plaid: "the entire pagination request loop must be restarted
// beginning with the cursor for the first page"), and the candidate filter:
// only CREDITS on the DESTINATION account leave this function. The engine
// touches no Firestore — it returns {candidates, nextCursor, removedIds} and
// the caller persists the cursor after the full drain.

const { syncCandidates, MAX_DRAIN_RESTARTS } = require("../transactionsSync.js");
const plaidMocks = require("plaid").__plaidApiMocks;

const DEST = "acct-dest";

/** A Plaid transaction row, minimally. */
function txn(overrides = {}) {
  return {
    transaction_id: "txn-1",
    pending_transaction_id: null,
    account_id: DEST,
    amount: -25,          // Plaid convention: negative = money IN
    date: "2026-08-15",
    pending: false,
    ...overrides,
  };
}

function page({ added = [], modified = [], removed = [], next_cursor, has_more }) {
  return { data: { added, modified, removed, next_cursor, has_more } };
}

function mutationError() {
  const err = new Error("mutation during pagination");
  err.response = { data: { error_code: "TRANSACTIONS_SYNC_MUTATION_DURING_PAGINATION" } };
  return err;
}

const client = () => require("plaid").__plaidApiMocks;

beforeEach(() => {
  plaidMocks.transactionsSync.mockReset();
});

describe("pagination", () => {
  test("drains every page until has_more is false", async () => {
    // Mutant that must die: read one page — the silent-truncation killer.
    plaidMocks.transactionsSync
      .mockResolvedValueOnce(page({ added: [txn({ transaction_id: "t1" })],
                                    next_cursor: "c1", has_more: true }))
      .mockResolvedValueOnce(page({ added: [txn({ transaction_id: "t2" })],
                                    next_cursor: "c2", has_more: true }))
      .mockResolvedValueOnce(page({ added: [txn({ transaction_id: "t3" })],
                                    next_cursor: "c3", has_more: false }));

    const out = await syncCandidates(client(), "access-1", "c0", DEST);
    expect(plaidMocks.transactionsSync).toHaveBeenCalledTimes(3);
    expect(out.candidates.map((c) => c.transactionID)).toEqual(["t1", "t2", "t3"]);
  });

  test("threads the cursor page to page and returns the LAST next_cursor", async () => {
    // Mutant that must die: return the first page's cursor — the batch would
    // replay forever.
    plaidMocks.transactionsSync
      .mockResolvedValueOnce(page({ next_cursor: "c1", has_more: true }))
      .mockResolvedValueOnce(page({ next_cursor: "c2", has_more: false }));

    const out = await syncCandidates(client(), "access-1", "c0", DEST);
    expect(plaidMocks.transactionsSync.mock.calls[0][0]).toMatchObject({ cursor: "c0" });
    expect(plaidMocks.transactionsSync.mock.calls[1][0]).toMatchObject({ cursor: "c1" });
    expect(out.nextCursor).toBe("c2");
  });

  test("an absent stored cursor means first sync — no cursor field is sent", async () => {
    plaidMocks.transactionsSync.mockResolvedValueOnce(
      page({ next_cursor: "c1", has_more: false }));

    await syncCandidates(client(), "access-1", null, DEST);
    expect(plaidMocks.transactionsSync.mock.calls[0][0]).not.toHaveProperty("cursor");
    expect(plaidMocks.transactionsSync.mock.calls[0][0]).toMatchObject({ access_token: "access-1" });
  });
});

describe("the mid-drain mutation restart (Plaid-documented)", () => {
  test("restarts the WHOLE drain from the original cursor, then succeeds", async () => {
    // Mutant that must die: restart from the failed page's cursor — Plaid
    // says the loop restarts "beginning with the cursor for the first page".
    plaidMocks.transactionsSync
      .mockResolvedValueOnce(page({ added: [txn({ transaction_id: "stale" })],
                                    next_cursor: "c1", has_more: true }))
      .mockRejectedValueOnce(mutationError())
      .mockResolvedValueOnce(page({ added: [txn({ transaction_id: "fresh" })],
                                    next_cursor: "c9", has_more: false }));

    const out = await syncCandidates(client(), "access-1", "c0", DEST);

    const cursors = plaidMocks.transactionsSync.mock.calls.map((c) => c[0].cursor);
    expect(cursors).toEqual(["c0", "c1", "c0"]);
    // The stale pre-restart page is DISCARDED — only the fresh drain counts.
    expect(out.candidates.map((c) => c.transactionID)).toEqual(["fresh"]);
    expect(out.nextCursor).toBe("c9");
  });

  test("a drain that never ends is aborted, not billed forever", async () => {
    // Found BY the mutation pass: the resume-at-current mutant crashed the
    // Node process instead of failing a pin — which means a pathological
    // has_more:true stream would spin a production Cloud Function until the
    // platform killed it. The engine bounds the drain.
    plaidMocks.transactionsSync.mockResolvedValue(
      page({ next_cursor: "c-again", has_more: true }));
    await expect(syncCandidates(client(), "access-1", "c0", DEST))
      .rejects.toThrow(/drain exceeded/i);
  });

  test("gives up after bounded restarts rather than looping forever", async () => {
    plaidMocks.transactionsSync.mockRejectedValue(mutationError());
    await expect(syncCandidates(client(), "access-1", "c0", DEST))
      .rejects.toThrow(/mutation/i);
    expect(plaidMocks.transactionsSync.mock.calls.length)
      .toBeLessThanOrEqual(MAX_DRAIN_RESTARTS + 1);
  });
});

describe("the candidate filter — only destination credits leave this function", () => {
  test("keeps credits on the destination account; drops debits and other accounts", async () => {
    // Mutants that must die: keep debits (a withdrawal reads as payment);
    // keep other accounts (checking activity reads as savings payment).
    plaidMocks.transactionsSync.mockResolvedValueOnce(page({
      added: [
        txn({ transaction_id: "keep", amount: -25 }),
        txn({ transaction_id: "debit", amount: 25 }),
        txn({ transaction_id: "elsewhere", amount: -25, account_id: "acct-checking" }),
      ],
      next_cursor: "c1", has_more: false,
    }));

    const out = await syncCandidates(client(), "access-1", "c0", DEST);
    expect(out.candidates.map((c) => c.transactionID)).toEqual(["keep"]);
  });

  test("modified rows are candidates too — an edited amount must re-face the rule", async () => {
    plaidMocks.transactionsSync.mockResolvedValueOnce(page({
      modified: [txn({ transaction_id: "mod-1", amount: -25 })],
      next_cursor: "c1", has_more: false,
    }));
    const out = await syncCandidates(client(), "access-1", "c0", DEST);
    expect(out.candidates.map((c) => c.transactionID)).toEqual(["mod-1"]);
  });

  test("removed ids on the destination account propagate; others do not", async () => {
    plaidMocks.transactionsSync.mockResolvedValueOnce(page({
      removed: [
        { transaction_id: "gone-dest", account_id: DEST },
        { transaction_id: "gone-elsewhere", account_id: "acct-checking" },
      ],
      next_cursor: "c1", has_more: false,
    }));
    const out = await syncCandidates(client(), "access-1", "c0", DEST);
    expect(out.removedIds).toEqual(["gone-dest"]);
  });

  test("maps Plaid rows to the rule's candidate shape — dates as UTC-midnight epoch", async () => {
    plaidMocks.transactionsSync.mockResolvedValueOnce(page({
      added: [txn({ transaction_id: "t1", pending_transaction_id: "p1",
                    amount: -42.5, date: "2026-08-15", pending: true })],
      next_cursor: "c1", has_more: false,
    }));
    const out = await syncCandidates(client(), "access-1", "c0", DEST);
    expect(out.candidates[0]).toEqual({
      transactionID: "t1",
      pendingTransactionID: "p1",
      accountID: DEST,
      amount: -42.5,
      date: Date.parse("2026-08-15") / 1000, // UTC midnight, zone-free
      isPending: true,
    });
  });
});
