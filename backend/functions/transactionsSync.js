"use strict";

/**
 * transactionsSync — the witness's sync engine. Slice 3, Task 3.
 *
 * Drains /transactions/sync from a stored cursor, honoring the three
 * Plaid-documented mechanics (verified 2026-08-17, plan Task 3 correction):
 *
 *  · Pagination: pass each page's next_cursor into the next request; the
 *    drain ends when has_more is false. One page is never the batch.
 *  · TRANSACTIONS_SYNC_MUTATION_DURING_PAGINATION: the WHOLE loop restarts
 *    from the ORIGINAL cursor — everything collected before the restart is
 *    discarded. Bounded; then throw.
 *  · The final cursor is RETURNED, never persisted here — the caller stores
 *    it only after the full batch is processed. The engine touches no
 *    Firestore.
 *
 * The filter is the privacy boundary's first line: only CREDITS on the
 * DESTINATION account leave this function, mapped to the witness rule's
 * candidate shape. Everything else Plaid returned dies in this scope.
 */

/** How many times a mutation-interrupted drain restarts before giving up. */
const MAX_DRAIN_RESTARTS = 3;

/**
 * How many pages one drain may read before aborting. At Plaid's page sizes
 * this is far beyond any 30-day window; its real job is stopping a
 * pathological has_more:true stream from spinning a billed Cloud Function
 * until the platform kills it. Found by the Task 3 mutation pass — the
 * unbounded loop crashed the test process instead of failing a pin.
 */
const MAX_DRAIN_PAGES = 50;

function isMutationDuringPagination(err) {
  return err?.response?.data?.error_code === "TRANSACTIONS_SYNC_MUTATION_DURING_PAGINATION";
}

/** Plaid `date` is YYYY-MM-DD; UTC midnight epoch seconds — zone-free. */
function toEpochSeconds(dateString) {
  return Date.parse(dateString) / 1000;
}

function toCandidate(row) {
  return {
    transactionID: row.transaction_id,
    pendingTransactionID: row.pending_transaction_id ?? null,
    accountID: row.account_id,
    amount: row.amount,
    date: toEpochSeconds(row.date),
    isPending: row.pending === true,
  };
}

/**
 * Drain the item's transaction updates and reduce them to witness candidates.
 *
 * @param {object} plaidClient          The Plaid client (transactionsSync).
 * @param {string} accessToken          The Item's access token.
 * @param {string|null} storedCursor    The cursor persisted after the last
 *                                      full drain; null/absent = first sync.
 * @param {string} destinationAccountID Only this account's credits survive.
 * @returns {Promise<{candidates: object[], nextCursor: string, removedIds: string[]}>}
 */
async function syncCandidates(plaidClient, accessToken, storedCursor, destinationAccountID) {
  for (let attempt = 0; ; attempt++) {
    try {
      return await drainOnce(plaidClient, accessToken, storedCursor, destinationAccountID);
    } catch (err) {
      if (isMutationDuringPagination(err) && attempt < MAX_DRAIN_RESTARTS) {
        continue; // restart from the ORIGINAL cursor — collected pages are gone
      }
      throw err;
    }
  }
}

async function drainOnce(plaidClient, accessToken, storedCursor, destinationAccountID) {
  const candidates = [];
  const removedIds = [];
  let cursor = storedCursor ?? null;
  let hasMore = true;
  let lastCursor = null;
  let pages = 0;

  while (hasMore) {
    if (++pages > MAX_DRAIN_PAGES) {
      throw new Error(`transactionsSync: drain exceeded ${MAX_DRAIN_PAGES} pages — aborting`);
    }
    const request = { access_token: accessToken };
    if (cursor) request.cursor = cursor;

    const resp = await plaidClient.transactionsSync(request);
    const { added, modified, removed, next_cursor, has_more } = resp.data;

    for (const row of [...added, ...modified]) {
      // The filter: destination account, money in. A debit is never payment;
      // a credit into checking is not the member paying into savings.
      if (row.account_id !== destinationAccountID) continue;
      if (!(row.amount < 0)) continue;
      candidates.push(toCandidate(row));
    }
    for (const gone of removed) {
      if (gone.account_id === destinationAccountID) removedIds.push(gone.transaction_id);
    }

    lastCursor = next_cursor;
    cursor = next_cursor;
    hasMore = has_more;
  }

  return { candidates, nextCursor: lastCursor, removedIds };
}

module.exports = { syncCandidates, MAX_DRAIN_RESTARTS, MAX_DRAIN_PAGES };
