require("dotenv").config();
const { onCall, onRequest, HttpsError } = require("firebase-functions/v2/https");
const { onDocumentWritten, onDocumentCreated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const crypto = require("crypto");
const admin = require("firebase-admin");

// App Store reviewer UID — kept perpetually in-session for demo purposes.
//
// SETUP STEPS:
// 1. Create a Firebase Auth account for the reviewer in Firebase Console > Authentication
//    (e.g., reviewer@takeyourtithe.tithe with a known password)
// 2. Copy the UID from the Firebase Console
// 3. Replace "APP_STORE_REVIEWER_UID" below with the actual UID
// 4. Pre-seed reviewer data in Firestore Console:
//    - Create doc: users/{REVIEWER_UID} → { displayName: "App Review", isInSession: true }
//    - Create 2-3 docs in: users/{REVIEWER_UID}/connections/{friendId} → { displayName: "...", connectedAt: Timestamp.now() }
//    - Ensure stats/global has non-zero values (totalHours, totalSessions, etc.)
// 5. Deploy: cd backend && firebase deploy --only functions,hosting,firestore:rules
//
// AASA VALIDATION (after deploy):
//   curl -I https://app.takeyourtithe.com/.well-known/apple-app-site-association
//   → Should return Content-Type: application/json
//   curl "https://app-site-association.cdn-apple.com/a/v1/app.takeyourtithe.com"
//   → Verify Apple CDN has cached the AASA file
const REVIEWER_UID = "2B6YWlf387Wxif7CaCBzKYTlsxq1";

// Aggregate-presence exclusion (Community spec §2.1, Decision #28): demo and
// reviewer accounts NEVER count toward practicingThisWeek. Excluded by UID —
// never by displayName, which is member-editable and unreliable.
// "reviewerAppStore001" is the April-seeded placeholder doc id (from the
// one-time seedReviewerData, removed 2026-04-13) — belt-and-braces should
// that residual doc ever gain a lastSessionAt. Future demo accounts go here.
const PRESENCE_EXCLUDED_UIDS = new Set([REVIEWER_UID, "reviewerAppStore001"]);
const { Configuration, PlaidApi, PlaidEnvironments } = require("plaid");

admin.initializeApp();
const db = admin.firestore();

// ── Launch kill-switch (Jul 25 branch — .planning/gtm/DWOLLA-BRANCH-OPTIONS-MEMO.md) ──
// The savings/.future rail can be turned off server-side with no binary
// change: set { savingsEnabled: false } on Firestore doc `config/launch`.
// An ABSENT doc or field means ENABLED — adopting this code changes nothing
// until someone deliberately writes `false`. Enforced below in the two
// Dwolla callables (authoritative — covers stale clients) and mirrored to
// the iOS UI via getLaunchConfig so the app stops OFFERING the path.
async function isSavingsEnabled() {
  try {
    const snap = await db.doc("config/launch").get();
    // FAIL CLOSED (inverted 2026-07-24, founder-authorized). Previously an
    // absent doc/field meant ENABLED, and the doc was never written — so the
    // savings rail (and with it Screen9A's SSN/DOB collection) was live in
    // production while the published Privacy Policy stated the opposite.
    // A money path must require deliberate enablement, never inherit it from
    // a missing config. Only an explicit `savingsEnabled: true` turns it on.
    return snap.get("savingsEnabled") === true;
  } catch (err) {
    // Fail closed on read failure too: a Firestore blip must never be the
    // reason money movement or identity collection becomes reachable.
    // NOTE: revisit this default when savings genuinely activates — at that
    // point an outage taking the rail down is the worse failure, and the doc
    // will exist with an explicit value either way.
    console.error("[Tithe] isSavingsEnabled read failed (failing closed):", err.message);
    return false;
  }
}

// Picks the most recently linked plaidItem doc from a snapshot. Re-linking
// appends a new doc per itemId and nothing deletes superseded ones, so any
// limit(1)-without-order read is a wrong-account hazard (2026-07 payments
// review R2): a funding source could be minted from a dead account, or the
// balance check could read the stale one. In-memory sort — NOT orderBy —
// because Firestore orderBy EXCLUDES docs missing the field, and legacy
// items may predate createdAt.
function newestPlaidItem(snap) {
  if (snap.empty) return null;
  return snap.docs.reduce((best, doc) => {
    const t = doc.get("createdAt")?.toMillis?.() ?? 0;
    const bt = best.get("createdAt")?.toMillis?.() ?? 0;
    return t >= bt ? doc : best;
  });
}

// ENG-3 C-1 (register §T addendum 52): the witness watches the DESTINATION —
// the account the member moves the money INTO. Newest-by-createdAt alone let a
// later source link (or a Settings "Change" on checking) silently move the
// witness onto checking. No fallback to any other Item: an empty result is
// the truthful "noDestination". Legacy items without `purpose` are not
// watched (her read-only production count precedes the deploy).
function newestDestinationItem(snap) {
  const docs = snap.docs.filter((d) => d.get("purpose") === "destination");
  return newestPlaidItem({ empty: docs.length === 0, docs });
}

/**
 * getLaunchConfig — read by the iOS app at startup to decide whether the
 * savings path is offered in onboarding. A callable (not a client Firestore
 * read) so no security-rules change is needed. Unauthenticated by design:
 * it returns a single non-sensitive presentation flag.
 */
exports.getLaunchConfig = onCall(
  { region: "us-central1" },
  async () => ({ savingsEnabled: await isSavingsEnabled() })
);

// Plaid client configuration
const plaidConfig = new Configuration({
  basePath:
    process.env.PLAID_ENV === "production"
      ? PlaidEnvironments.production
      : PlaidEnvironments.sandbox,
  baseOptions: {
    headers: {
      "PLAID-CLIENT-ID": process.env.PLAID_CLIENT_ID,
      "PLAID-SECRET": process.env.PLAID_SECRET,
      "Plaid-Version": "2020-09-14",
    },
  },
});

const plaidClient = new PlaidApi(plaidConfig);

const {
  buildLinkTokenRequest,
  buildRelinkTokenRequest,
  buildTransactionsConsentTokenRequest,
} = require("./linkTokenRequest.js");

/**
 * Create a Plaid Link token for the iOS app.
 *
 * The request shape lives in linkTokenRequest.js (pure, table-tested):
 * auth required; transactions required-if-supported; transactions capped at
 * the 30-day privacy floor. Witness Slice 2, Task 1. `identity` was dropped
 * 2026-09-19 (register §T addendum 4) — see linkTokenRequest.js.
 *
 * Callable — Firebase Auth verified automatically.
 * Response: { linkToken: string }
 */
exports.createLinkToken = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const userId = request.auth.uid;

    try {
      const tokenRequest = buildLinkTokenRequest(userId, process.env);

      const response = await plaidClient.linkTokenCreate(tokenRequest);

      return { linkToken: response.data.link_token };
    } catch (error) {
      console.error("Error creating link token:", error.message);
      throw new Error("Failed to create link token");
    }
  }
);

const { firstMatch, reconcile } = require("./witnessRule.js");
const { syncCandidates } = require("./transactionsSync.js");
const { shouldSkipRefresh } = require("./refreshCooldown.js");
const { AMOUNT_FLOOR, AMOUNT_CAP, isValidConsequenceAmount } = require("./consequenceAmountBounds.js");

/**
 * witnessCheck — the witness's one act. Slice 3, Task 4; extended Slice 4,
 * Task 6 with the `refresh` flag, `capability`, and pending→posted reconcile.
 *
 * The member says "I made the transfer for this obligation"; Tithe looks,
 * read-only, and answers match | noMatch | notConsented | updated | withdrawn.
 * Ruling H holds: nothing here moves, holds, or instructs — and nothing here
 * SETTLES either; wiring a match to ConsequenceRecord is out of this slice.
 *
 * The §3.3 property, enforced by witnessCheck.test.js as an enumeration of
 * the database: after a full cycle the only new document is the match
 * (users/{uid}/witness/{obligationID}); candidates die in this function.
 * A withdrawal REMOVES that document — it never adds one.
 *
 * Trust boundary: the client supplies WHAT to check (obligationID, amount,
 * incurredAt — the member's own obligation) but never HOW: the matching
 * window is the server's law (witnessRule.WINDOW_DAYS), and consent is
 * Plaid's fact (consented_products via /item/get, written back to the item
 * doc once true — the backend-reported authority of Slice 2's spec §3.2).
 * `refresh` (default true) is the one client-controlled knob: false skips
 * the billed transactionsRefresh call for the free auto-check while the
 * cursor-driven sync still runs.
 *
 * `capability` is computed here, from facts the function already has, and
 * carried on EVERY response — the client must never infer it.
 *
 * FD-123(c), PROPOSED 2026-09-19 — NOT YET RULED BY THE FOUNDER.
 * `obligations` (optional) is the member's WHOLE outstanding list, and every
 * entry is matched against ONE drain before the cursor advances. The defect it
 * closes: candidates live only in this function's memory
 * (transactionsSync.js:96-112) while the cursor is persisted on every outcome,
 * so checking obligation A used to discard obligation B's credit for good —
 * /transactions/sync never re-delivers a row it has already reported.
 * Obligations live on the DEVICE (ConsequenceStore, a UserDefaults blob), so
 * the server cannot enumerate them itself; the client supplies the list, which
 * is still WHAT to check and never HOW.
 *
 * Response: { outcome: "match"|"noMatch"|"notConsented"|"updated"|"withdrawn",
 *             refreshUnsupported: bool,
 *             capability: "available"|"notConsented"|"refreshUnsupported"|
 *                         "noDestination"|"itemDisconnected",
 *             match?,
 *             results?: { [obligationID]: { outcome, match? } } }
 * The top-level `outcome`/`match` are the PRIMARY obligation's — the legacy
 * triple — so an installed build that has never heard of `obligations` reads
 * exactly the response it reads today.
 */

/**
 * How many obligations one call may carry. A member with more than this many
 * unsettled money obligations is already far outside the product's shape; the
 * cap is here because the list is client-supplied and the loop is billed.
 */
const MAX_OBLIGATIONS_PER_CALL = 25;

/** The one validator, used for the legacy triple and for every list entry. */
function validateObligation(ob, where) {
  if (typeof ob?.obligationID !== "string" || ob.obligationID.length === 0) {
    throw new HttpsError("invalid-argument", `obligationID is required (${where})`);
  }
  if (typeof ob.amount !== "number" || !Number.isFinite(ob.amount) || ob.amount <= 0) {
    throw new HttpsError("invalid-argument", `amount must be a positive number (${where})`);
  }
  if (typeof ob.incurredAt !== "number" || !Number.isFinite(ob.incurredAt)) {
    throw new HttpsError("invalid-argument", `incurredAt must be an epoch-seconds number (${where})`);
  }
  return { obligationID: ob.obligationID, amount: ob.amount, incurredAt: ob.incurredAt };
}
exports.witnessCheck = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const userId = request.auth.uid;

    const { obligationID, amount, incurredAt, obligations, refresh = true } = request.data ?? {};
    const primary = validateObligation({ obligationID, amount, incurredAt }, "primary");
    // Deliberately NOT read: request.data.windowDays. See trust boundary above.

    // FD-123(c): the whole list, primary first, deduped by id, then ordered
    // EARLIEST INCURRED FIRST so a same-amount pair settles deterministically
    // (the obligation that has been open longest wins the transfer).
    if (obligations !== undefined &&
        (!Array.isArray(obligations) || obligations.length > MAX_OBLIGATIONS_PER_CALL)) {
      throw new HttpsError("invalid-argument",
        `obligations must be an array of at most ${MAX_OBLIGATIONS_PER_CALL} entries`);
    }
    const byID = new Map([[primary.obligationID, primary]]);
    for (const entry of obligations ?? []) {
      const ob = validateObligation(entry, "obligations[]");
      if (!byID.has(ob.obligationID)) byID.set(ob.obligationID, ob);
    }
    const toCheck = [...byID.values()].sort((a, b) =>
      a.incurredAt - b.incurredAt || (a.obligationID < b.obligationID ? -1 : 1));

    try {
      let capability = "available";

      const itemsSnap = await db
        .collection("users").doc(userId).collection("plaidItems").get();
      const itemDoc = newestDestinationItem(itemsSnap);
      if (!itemDoc) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };
      }
      const item = itemDoc.data();

      // Item disconnected — the Plaid webhook already told us (ITEM_ERROR /
      // ITEM_LOGIN_REQUIRED) and flagged the user doc. Report the precise
      // reason as a capability and touch NOTHING at Plaid: itemGet,
      // transactionsRefresh, and transactionsSync would all fail with the
      // same ITEM_LOGIN_REQUIRED anyway.
      const userSnap = await db.doc(`users/${userId}`).get();
      const userFacts = userSnap.exists ? userSnap.data() : {};
      if (userFacts.plaidNeedsRelink === true && userFacts.plaidRelinkItemId === item.itemId) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "itemDisconnected" };
      }

      // Consent guard — no consent, no transaction calls, full stop.
      let consented = item.transactionsConsented === true;
      if (!consented) {
        const itemResp = await plaidClient.itemGet({ access_token: item.accessToken });
        const consentedProducts = itemResp.data.item?.consented_products ?? [];
        if (consentedProducts.includes("transactions")) {
          // Plaid reported it; the doc now carries the fact (spec 3.2).
          await itemDoc.ref.update({ transactionsConsented: true });
          consented = true;
        }
      }
      if (!consented) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "notConsented" };
      }
      if (!item.accountId) {
        return { outcome: "notConsented", refreshUnsupported: false, capability: "noDestination" };
      }

      // Refresh — best-effort latency collapse; never a reason to fail. The
      // caller may skip it entirely (refresh:false) for the free auto-check.
      //
      // FD-127(4), PROPOSED 2026-09-20 — NOT YET RULED BY THE FOUNDER. The
      // ONLY throttle on this billed call used to be on the device
      // (SettlementService.swift, one per record per foreground) — nothing
      // stopped a signed-in member with a linked bank from calling this
      // callable directly, in a loop, and running up a Plaid bill. Deliberately
      // NOT read from request.data (see validateObligation's trust boundary
      // above): the stamp lives only on the item doc, which the client cannot
      // write (firestore.rules:103-105). Being inside the cooldown skips ONLY
      // the billed call — the read-only sync/match below always runs, so the
      // member is never refused a witness check, just occasionally one that
      // is up to REFRESH_COOLDOWN_SECONDS staler than it could have been.
      let refreshUnsupported = false;
      if (refresh) {
        const nowSeconds = Math.floor(Date.now() / 1000);
        if (!shouldSkipRefresh(item.lastBilledRefreshAt, nowSeconds)) {
          try {
            await plaidClient.transactionsRefresh({ access_token: item.accessToken });
          } catch (err) {
            if (err?.response?.data?.error_code === "PRODUCTS_NOT_SUPPORTED") {
              refreshUnsupported = true;
              capability = "refreshUnsupported";
            } else {
              console.warn("[witnessCheck] refresh failed (continuing to sync):", err.message);
            }
          }
          // Stamped whether the call succeeded or failed — a failing/rate-limited
          // refresh must not become a reason to retry it every call either.
          await itemDoc.ref.update({ lastBilledRefreshAt: nowSeconds });
        }
      }

      const { candidates, nextCursor, removedIds } = await syncCandidates(
        plaidClient, item.accessToken, item.transactionsCursor ?? null, item.accountId);
      // ENG-3 C-2: the destination-account transaction ids Plaid REMOVED in
      // this drain (transactionsSync.js). Read only by the pending branch below.
      const removedSet = new Set(removedIds ?? []);
      // P1-1: a row Plaid removed in this same drain is not live money and
      // must never be matched fresh (pending added then removed in one drain).
      const live = candidates.filter((c) => !removedSet.has(c.transactionID));

      // One transfer settles one obligation — the spent-set is PERSISTED.
      // Read ONCE for the whole list, and kept current inside the loop so a
      // credit consumed by the first obligation cannot also settle the second.
      const witnessCol = db.collection("users").doc(userId).collection("witness");
      const witnessSnap = await witnessCol.get();
      const alreadySpent = new Set();
      const existingByID = new Map();
      witnessSnap.forEach((d) => {
        const w = d.data();
        existingByID.set(d.id, w);
        if (w.transactionID) alreadySpent.add(w.transactionID);
        if (w.pendingTransactionID) alreadySpent.add(w.pendingTransactionID);
      });

      // EVERY obligation is resolved against this ONE drain before the cursor
      // moves. The witness-doc mutations land FIRST and the cursor LAST —
      // always persisted after the drain, regardless of outcome, but only once
      // the doc writes have actually landed. A failure between the two leaves
      // the cursor un-advanced, so the batch simply re-drains next check and
      // the writes are idempotent on retry. Reversed, a doc-write failure
      // AFTER the cursor moved would strand the row forever — the next drain
      // no longer carries it. That ordering is what FD-123(c) is about.
      const results = {};
      for (const ob of toCheck) {
        const existing = existingByID.get(ob.obligationID);

        // Reconcile, BEFORE firstMatch: a stored match made while pending may
        // have its posted form arrive in this same drain. Resolve it first —
        // the posted row must never also be treated as a fresh candidate.
        if (existing && existing.wasPending) {
          const posted = candidates.find((c) => c.pendingTransactionID === existing.transactionID);
          if (posted) {
            const verdict = reconcile(
              { obligationID: ob.obligationID, transactionID: existing.transactionID,
                amount: existing.amount, wasPending: true }, posted);
            if (verdict.kind === "withdrawn") {
              // §3.3 still holds: this REMOVES a document, it never adds one.
              await witnessCol.doc(ob.obligationID).delete();
              results[ob.obligationID] = { outcome: "withdrawn" };
              continue;
            }
            if (verdict.kind === "updated") {
              await witnessCol.doc(ob.obligationID).set({
                transactionID: verdict.match.transactionID,
                pendingTransactionID: posted.pendingTransactionID ?? null,
                amount: verdict.match.amount,
                wasPending: false,
                matchedAt: admin.firestore.FieldValue.serverTimestamp(),
              });
              alreadySpent.add(verdict.match.transactionID);
              results[ob.obligationID] = { outcome: "updated", match: verdict.match };
              continue;
            }
            // "unchanged" is unreachable here, for the pre-patch reason:
            // `posted` was found by matching pendingTransactionID ===
            // existing.transactionID, which is the exact condition reconcile()
            // checks before ever returning it.
          }
          // ENG-3 C-2 (register §T addendum 52): no posted form in this drain,
          // and Plaid REMOVED the pending row we matched — the transfer was
          // cancelled or reversed before it posted. Checked only AFTER the
          // posted-form lookup: Plaid also removes the pending id when it
          // posts, so a removal alone is not a reversal. Same shape as the
          // contradiction branch above; §3.3 holds (removes a document, never
          // adds one).
          //
          // P1-1: Plaid's docs say the posted row RARELY lacks
          // pending_transaction_id. Then the pending id is in `removed`, the
          // posted row is in `added`, and nothing links them. So the stale
          // pending doc goes, but the obligation is withdrawn ONLY when no
          // live row settles it; otherwise it falls through to the fresh
          // match below, which records the posted row with outcome "match".
          if (removedSet.has(existing.transactionID)) {
            await witnessCol.doc(ob.obligationID).delete();
            if (!firstMatch(live, item.accountId, ob.obligationID, ob.amount,
                            ob.incurredAt, alreadySpent)) {
              results[ob.obligationID] = { outcome: "withdrawn" };
              continue;
            }
          }
          // S-1 (founder conversion, register §T addendum 62): neither posted
          // nor removed in this drain, so the transfer we matched is still
          // pending. Keep the stored match and answer noMatch. A fresh
          // firstMatch here could only find another row than our pending one
          // (its id is spent), and the list is resolved oldest first, so it
          // would take the payment of a newer obligation the member just made.
          // The posted form (above) or the removal (C-2) resolves it on a
          // later drain that carries this obligation. Known limit (plan G5,
          // corrected): if Plaid delivers an UNLINKED posted row in one update
          // and the pending removal in a later one, P1-1 cannot see the posted
          // row (it reads this drain only), and C-2 withdraws. Plaid documents
          // the pair "within the same overall update". Reached with the
          // pending id removed only when a live row settles it (P1-1): that
          // falls through to the match below.
          if (!removedSet.has(existing.transactionID)) {
            results[ob.obligationID] = { outcome: "noMatch" };
            continue;
          }
        } else if (existing && existing.transactionID) {
          // The stored match REPLAY. Without it FD-123(c) is only half closed:
          // a match recorded for an obligation the client did not ask about is
          // unreachable afterwards, because the cursor has moved past the
          // transaction and no drain will ever carry it again. It also makes
          // every match recoverable when a response is lost in flight.
          results[ob.obligationID] = {
            outcome: "match",
            match: { obligationID: ob.obligationID, transactionID: existing.transactionID,
                     amount: existing.amount, wasPending: false },
          };
          continue;
        }

        const match = firstMatch(
          live, item.accountId, ob.obligationID, ob.amount, ob.incurredAt, alreadySpent);
        if (!match) {
          results[ob.obligationID] = { outcome: "noMatch" };
          continue;
        }

        const matched = live.find((c) => c.transactionID === match.transactionID);
        await witnessCol.doc(ob.obligationID).set({
          transactionID: match.transactionID,
          pendingTransactionID: matched?.pendingTransactionID ?? null,
          amount: match.amount,
          wasPending: match.wasPending,
          matchedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        alreadySpent.add(match.transactionID);
        if (matched?.pendingTransactionID) alreadySpent.add(matched.pendingTransactionID);
        results[ob.obligationID] = { outcome: "match", match };
      }

      if (nextCursor) {
        await itemDoc.ref.update({ transactionsCursor: nextCursor });
      }

      // The legacy shape is the PRIMARY obligation's, unchanged.
      const head = results[primary.obligationID];
      const response = { outcome: head.outcome, refreshUnsupported, capability, results };
      if (head.match) response.match = head.match;
      return response;
    } catch (error) {
      if (error instanceof HttpsError) throw error;
      console.error("[witnessCheck] error:", error.message);
      throw new HttpsError("internal", "Witness check failed");
    }
  }
);

// NOTE: The legacy Plaid-based `initiateTransfer` export was removed (2026-05-31),
// and the Dwolla me-to-me rail that replaced it was itself deleted entirely on
// 2026-08-06 (`7c93a00`) after being priced out. Under Ruling H (2026-08-13) Tithe
// moves no money at all: the member transfers between their own accounts and Tithe
// witnesses it afterward, read-only, via Plaid Transactions (see
// .planning/specs/2026-08-13-witness-design.md). No transfer callable exists, ever.

/**
 * Exchange a public token for an access token and store it securely.
 * The access_token NEVER leaves the server.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { publicToken: string }
 * Response: { success: true }
 */
exports.exchangePublicToken = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const userId = request.auth.uid;
    const { publicToken, purpose, accountId } = request.data;
    if (!publicToken) {
      throw new Error("publicToken is required");
    }

    try {
      const response = await plaidClient.itemPublicTokenExchange({
        public_token: publicToken,
      });

      const accessToken = response.data.access_token;
      const itemId = response.data.item_id;

      // Store securely in Firestore — access_token never sent to client.
      // purpose: "source" (checking) or "destination" (savings) — used by Dwolla funding source creation.
      // accountId: the Plaid account_id the user selected in Link. REQUIRED downstream —
      // processorTokenCreate (Dwolla funding source) targets this specific account, and
      // witnessCheck needs it to know which account to watch. (identityMatch used to
      // target it too; Identity was dropped 2026-09-19, register §T addendum 4.)
      // itemPublicTokenExchange does NOT return it, so the client must
      // send it from Link's onSuccess metadata. A missing accountId breaks funding-source
      // creation in production (sandbox masks it via mock-token fallbacks).
      const itemData = {
        accessToken: accessToken,
        itemId: itemId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      if (purpose) {
        itemData.purpose = purpose; // "source" or "destination"
      }
      if (accountId) {
        itemData.accountId = accountId;
      } else {
        console.warn(
          `[Tithe] exchangePublicToken: no accountId for user ${userId} (purpose=${purpose || "n/a"}). ` +
          "Funding-source creation will fail in production."
        );
      }

      await db.collection("users").doc(userId).collection("plaidItems").doc(itemId).set(itemData);

      return { success: true, itemId: itemId };
    } catch (error) {
      console.error("Error exchanging public token:", error.message);
      throw new Error("Failed to exchange token");
    }
  }
);

/**
 * verifyAccountOwnership — no longer performs an ownership check. Retained as a
 * no-op so installed builds keep working.
 *
 * Founder ruling 2026-09-19, verbatim: "D-B2 yes, drop Identity" (register §T
 * addendum 4; FD-122(b)). Tithe's Plaid Production account has Auth and
 * Transactions enabled; Identity and Identity Match are not enabled, so the
 * Identity Match call this function used to make could never have succeeded
 * there. Sandbox offers every product, which is why it looked healthy.
 *
 * Why it stays exported: an installed app build calls it on every source link
 * (Tithe/Screens/Redesign/Integration/LinkAccountsHandoff.swift:50). Removing
 * the export would turn a harmless no-op into a client-visible error on the
 * first screen of the money path.
 *
 * Why the shape is this one: the iOS caller
 * (BankConnectionService.swift:351-356) logs at .error level on a falsy
 * `success`, so `success: true` is what keeps a dropped check quiet; `sandbox`
 * is deliberately NOT reused because claiming sandbox in Production would be a
 * lie. `performed: false` states the truth for anyone reading a log or a
 * response by hand. Nothing is written to Firestore: no reader of
 * `identityVerified` / `identityMatchScores` exists anywhere in backend/, Tithe/
 * or TitheTests/ — firestore.rules only names them on its client-write
 * deny-list, which guards legacy documents and needs no writer. A dropped check
 * must never be recorded as a cleared one.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { purpose?: "source" | "destination" } — accepted and ignored.
 * Response: { success: true, performed: false, isMatch: null, scores: null }
 */
exports.verifyAccountOwnership = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    return { success: true, performed: false, isMatch: null, scores: null };
  }
);

/**
 * Create a Plaid Link token in "update mode" for an existing connection.
 *
 * Two variants, chosen by the client (shapes live in linkTokenRequest.js,
 * pure and table-tested — witness Slice 2, Task 2):
 *  · default — routine re-authentication (ITEM_LOGIN_REQUIRED: bank revoked
 *    access, password changed, etc.). Carries no consent request.
 *  · data.requestTransactionsConsent === true — asks the Item for the
 *    Transactions consent (additional_consented_products, 30-day floor),
 *    invoked from the D1 prompt at the member's next obligation.
 *
 * Callable — Firebase Auth verified automatically.
 * Response: { linkToken: string }
 */
exports.createRelinkToken = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const userId = request.auth.uid;

    try {
      // Load existing access_token from Firestore (newest item — re-links
      // append, they don't replace; see newestPlaidItem)
      const itemsSnap = await db
        .collection("users")
        .doc(userId)
        .collection("plaidItems")
        .get();

      const relinkItem = newestPlaidItem(itemsSnap);
      if (!relinkItem) {
        throw new Error("No linked account found for user");
      }

      const accessToken = relinkItem.data().accessToken;

      const tokenRequest =
        request.data && request.data.requestTransactionsConsent === true
          ? buildTransactionsConsentTokenRequest(userId, accessToken, process.env)
          : buildRelinkTokenRequest(userId, accessToken, process.env);

      const response = await plaidClient.linkTokenCreate(tokenRequest);
      return { linkToken: response.data.link_token };
    } catch (error) {
      console.error("[Tithe] createRelinkToken error:", error.message);
      throw new Error("Failed to create relink token");
    }
  }
);





// ─────────────────────────────────────────────────────────────────────────────
// Community Tab Cloud Functions
// ─────────────────────────────────────────────────────────────────────────────

// ── Community aggregate (V2 foundation, July 2026 brief) ────────────────────
// /community/aggregate is a SINGLE Firestore doc, server-computed only (client
// writes denied in firestore.rules): activeUsersNow, totalRedirectedAllTime,
// totalSessionsCompleted, redirectBreakdown {savings, charity, fitness},
// causeBreakdown {[causeKey]: Int}. Incremented from the same trigger points
// that feed the stats shards (onSessionEvent / onConsequenceRecord).
//
// IDEMPOTENCY (hard rule): Firestore triggers are at-least-once, so every
// increment runs inside a transaction guarded by a dedupe marker. Markers
// live in the TOP-LEVEL /aggregateProcessed/{markerId} collection — a
// deliberate choice over a subcollection under /community/aggregate: a
// top-level collection keeps the aggregate doc's subtree clean and gives a
// single obvious collection group to attach a Firestore TTL policy to for
// marker cleanup (each marker stores processedAt for exactly that purpose).
// markerId = "<kind>_<uid>_<triggerDocId>" — the trigger's document id,
// prefixed so ids can never collide across users or trigger kinds.
//
// The pre-existing stats/global sharded-counter increments are applied INSIDE
// the same guarded transaction (tx.set with FieldValue.increment), so they
// gain the same exactly-once property without restructuring rollupStats.
//
// NOTE on activeUsersNow drift: a "start" with no matching "end" (app killed
// mid-session) inflates the gauge until that user's next end event clamps at
// the decrement. stats/global.liveMemberCount (rollupStats, isInSession query)
// remains the authoritative live count; activeUsersNow is a cheap real-time
// approximation for the V2 community surface.
const COMMUNITY_AGGREGATE_PATH = "community/aggregate";
const AGGREGATE_PROCESSED_COLLECTION = "aggregateProcessed";

// Coerces whatever is currently stored at /community/aggregate into the full
// schema with zeros for anything missing — this is the initialize-on-first-
// write path: the very first transaction sees a missing doc and creates it.
function normalizeCommunityAggregate(raw) {
  const d = raw || {};
  const rb = d.redirectBreakdown || {};
  return {
    activeUsersNow: Number(d.activeUsersNow) || 0,
    totalRedirectedAllTime: Number(d.totalRedirectedAllTime) || 0,
    totalSessionsCompleted: Number(d.totalSessionsCompleted) || 0,
    redirectBreakdown: {
      savings: Number(rb.savings) || 0,
      charity: Number(rb.charity) || 0,
      fitness: Number(rb.fitness) || 0,
    },
    causeBreakdown:
      d.causeBreakdown && typeof d.causeBreakdown === "object"
        ? { ...d.causeBreakdown }
        : {},
  };
}

/**
 * applyCommunityAggregateOnce — exactly-once wrapper for trigger increments.
 *
 * Transaction: (a) read the dedupe marker; if present, no-op (duplicate
 * at-least-once delivery). (b) If absent, read + normalize the aggregate doc
 * (creating-from-zeros semantics when it doesn't exist yet), call `apply`,
 * then write the marker (with processedAt for future TTL cleanup) and the new
 * aggregate state in the same commit — so the marker and the increments land
 * atomically or not at all.
 *
 * `apply(tx, aggregate)` returns the next aggregate state; it may also stage
 * additional writes on `tx` (the stats shard increments ride along here).
 * Reads all happen before writes, per the Firestore transaction contract.
 */
async function applyCommunityAggregateOnce(markerId, apply) {
  const aggRef = db.doc(COMMUNITY_AGGREGATE_PATH);
  const markerRef = db.collection(AGGREGATE_PROCESSED_COLLECTION).doc(markerId);
  await db.runTransaction(async (tx) => {
    const markerSnap = await tx.get(markerRef);
    if (markerSnap.exists) {
      console.log(`[Tithe] aggregate marker ${markerId} already processed — skipping (at-least-once duplicate)`);
      return;
    }
    const aggSnap = await tx.get(aggRef);
    const aggregate = normalizeCommunityAggregate(aggSnap.exists ? aggSnap.data() : null);
    const next = apply(tx, aggregate);
    tx.set(markerRef, {
      processedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    tx.set(
      aggRef,
      { ...next, updatedAt: admin.firestore.FieldValue.serverTimestamp() },
      { merge: true }
    );
  });
}

// Maps a consequence record's `method` field onto a redirectBreakdown key.
// Tolerant of both vocabularies in flight: the iOS TitheMethod rawValues
// ("Your Future" / "A Worthy Cause" / "Your Wellbeing") and the V2 canonical
// keys ("savings" / "charity" / "fitness"). Unknown values return null and
// simply don't bump a breakdown bucket.
const REDIRECT_METHOD_BY_ALIAS = {
  "savings": "savings", "future": "savings", "your future": "savings",
  "charity": "charity", "cause": "charity", "a worthy cause": "charity",
  "fitness": "fitness", "wellbeing": "fitness", "your wellbeing": "fitness",
};
function normalizeRedirectMethod(raw) {
  if (typeof raw !== "string") return null;
  return REDIRECT_METHOD_BY_ALIAS[raw.trim().toLowerCase()] || null;
}

// Charity records may carry the Every.org slug under a few field names
// (client models use everyOrgSlug / charitySlug / causeID). Sanitized to a
// safe Firestore map key — slugs are kebab-case, but never trust the payload.
function extractCauseSlug(data) {
  const raw =
    data.causeSlug || data.charitySlug || data.everyOrgSlug ||
    data.causeID || data.cause;
  if (typeof raw !== "string" || !raw.trim()) return null;
  const slug = raw.trim().toLowerCase().replace(/[^a-z0-9_-]/g, "-").slice(0, 100);
  return slug || null;
}

/**
 * onSessionEvent — Firestore trigger on users/{uid}/sessionEvents/{eventId}
 * Sets isInSession on the user doc via admin SDK (bypasses security rules).
 * Increments session/hours shards on start/end events.
 */
exports.onSessionEvent = onDocumentWritten(
  { document: "users/{uid}/sessionEvents/{eventId}", region: "us-central1" },
  async (event) => {
    const uid = event.params.uid;
    const data = event.data.after ? event.data.after.data() : null;
    if (!data) return; // deletion — ignore

    const type = data.type; // "start" or "end"
    const eventId = event.params.eventId;
    const userRef = db.collection("users").doc(uid);

    if (type === "start") {
      await userRef.update({ isInSession: true });

      // Increment sessionDelta on a random shard + activeUsersNow on the
      // community aggregate — both inside the dedupe-guarded transaction so
      // an at-least-once redelivery of this event counts exactly once.
      const shardIdx = Math.floor(Math.random() * 10);
      const shardRef = db.collection("stats").doc("shards").collection("shards").doc(`shard_${shardIdx}`);
      await applyCommunityAggregateOnce(`session_${uid}_${eventId}`, (tx, agg) => {
        tx.set(shardRef, { sessionDelta: admin.firestore.FieldValue.increment(1) }, { merge: true });
        return { ...agg, activeUsersNow: agg.activeUsersNow + 1 };
      });
    } else if (type === "end") {
      // lastSessionAt is the aggregate-presence signal (spec §2.1, Decision
      // #28): "practicing" means practiced — an "end" event fires for kept
      // AND broken sessions alike, and brand law §6.3 forbids outcome
      // distinctions in anything observable, so both count identically.
      // Written server-side (Admin SDK, server timestamp) because the
      // client-side users/{uid} rules blocklist over-blocks ALL client
      // writes once isInSession exists on the doc (hasAny sees the merged
      // future state) — and because no client-supplied time is trusted.
      await userRef.update({
        isInSession: false,
        lastSessionAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Compute duration in hours.
      // Preferred source: the payload's sessionStartTimestamp — clients from
      // the V2-foundation build onward include it on every "end" event.
      // FALLBACK (older clients omit it): look up the user's most recent
      // "start" event in this sessionEvents collection and use its timestamp.
      // The fallback query orders by timestamp only and filters type in
      // memory — a where(type)+orderBy(timestamp) pair would require a
      // composite index, and firestore.indexes.json is out of scope here.
      // A candidate start older than 24h (or after the end) is treated as
      // not-found and hours are skipped — the pre-existing behavior when no
      // start timestamp was available.
      const startTimestamp = data.sessionStartTimestamp;
      const endTimestamp = data.timestamp;
      const endMs = endTimestamp
        ? (endTimestamp.toMillis ? endTimestamp.toMillis() : endTimestamp)
        : null;
      let startMs = null;
      if (startTimestamp) {
        startMs = startTimestamp.toMillis ? startTimestamp.toMillis() : startTimestamp;
      } else if (endMs !== null) {
        try {
          const recentSnap = await db.collection("users").doc(uid)
            .collection("sessionEvents")
            .orderBy("timestamp", "desc")
            .limit(25)
            .get();
          const lastStart = recentSnap.docs.find((d) => d.get("type") === "start");
          const candidateMs = lastStart
            ? (lastStart.get("timestamp")?.toMillis?.() ?? null)
            : null;
          const MAX_FALLBACK_START_AGE_MS = 24 * 60 * 60 * 1000;
          if (
            candidateMs !== null &&
            candidateMs <= endMs &&
            endMs - candidateMs <= MAX_FALLBACK_START_AGE_MS
          ) {
            startMs = candidateMs;
          }
        } catch (fallbackErr) {
          // Skip hours on fallback failure — same contribution (none) as the
          // pre-fallback behavior for a missing sessionStartTimestamp.
          console.warn(`[Tithe] onSessionEvent start-timestamp fallback failed for ${uid} (skipping hours):`, fallbackErr.message);
        }
      }
      const durationHours = (startMs !== null && endMs !== null)
        ? Math.max(0, (endMs - startMs) / (1000 * 60 * 60))
        : null;

      // Shard hoursDelta + community aggregate (activeUsersNow clamped at 0,
      // totalSessionsCompleted) — one dedupe-guarded transaction, exactly once.
      const shardIdx = Math.floor(Math.random() * 10);
      const shardRef = db.collection("stats").doc("shards").collection("shards").doc(`shard_${shardIdx}`);
      await applyCommunityAggregateOnce(`session_${uid}_${eventId}`, (tx, agg) => {
        if (durationHours !== null) {
          tx.set(shardRef, { hoursDelta: admin.firestore.FieldValue.increment(durationHours) }, { merge: true });
        }
        return {
          ...agg,
          activeUsersNow: Math.max(0, agg.activeUsersNow - 1),
          totalSessionsCompleted: agg.totalSessionsCompleted + 1,
        };
      });

      // First-session replenishment: if this is the invitee's first session end,
      // replenish the inviter's invite count by 1 (capped at inviteLimit).
      // Uses sessionEvents (type==='end') because sessions are stored in local
      // UserDefaults, not Firestore.
      const endEventsSnap = await db.collection("users").doc(uid)
        .collection("sessionEvents")
        .where("type", "==", "end")
        .count()
        .get();

      const endEventCount = endEventsSnap.data().count;
      if (endEventCount === 1) {
        const myConnections = await db.collection("users").doc(uid)
          .collection("connections")
          .get();

        for (const connDoc of myConnections.docs) {
          const inviterUid = connDoc.id;
          const inviterConnRef = db.collection("users").doc(inviterUid)
            .collection("connections").doc(uid);
          const inviterConn = await inviterConnRef.get();

          if (!inviterConn.exists) continue;
          if (inviterConn.data().hasReplenished === true) continue;
          // Legacy connections without the flag are not eligible
          if (inviterConn.data().hasReplenished === undefined) continue;

          // Replenish capped at inviteLimit; transaction prevents double-count
          // if a duplicate trigger fires for the same first session
          await db.runTransaction(async (tx) => {
            const inviterRef = db.collection("users").doc(inviterUid);
            const inviterSnap = await tx.get(inviterRef);
            const currentCount = typeof inviterSnap.data()?.inviteCount === "number" ? inviterSnap.data().inviteCount : 3;
            const limit = typeof inviterSnap.data()?.inviteLimit === "number" ? inviterSnap.data().inviteLimit : 3;
            const newCount = Math.min(currentCount + 1, limit);
            tx.update(inviterRef, { inviteCount: newCount });
            tx.update(inviterConnRef, { hasReplenished: true });
          });
        }
      }
    }
  }
);

/**
 * onConsequenceRecord — Firestore trigger on users/{uid}/consequences/{consequenceId}
 * Increments redirectDelta on a random stats shard by the consequence amount,
 * plus the community aggregate (totalRedirectedAllTime, redirectBreakdown by
 * method, causeBreakdown by charity slug) — all exactly-once via the shared
 * dedupe-marker transaction (see applyCommunityAggregateOnce above).
 *
 * Amount-based increments still require a valid positive amount (unchanged
 * behavior); a record with a recognized method but no dollar amount (e.g. a
 * fitness/wellbeing consequence, which is goal-based) now still bumps its
 * redirectBreakdown bucket.
 *
 * FD-127(7), PROPOSED 2026-09-20 — NOT YET RULED BY THE FOUNDER.
 * `consequences` is client-writable (firestore.rules:99-101), and "a valid
 * positive amount" used to mean exactly that and nothing more — no upper
 * bound, so a client could write any positive number here and inflate
 * `totalRedirectedAllTime` for every member. `isValidConsequenceAmount`
 * bounds it to the app's own stake range ($10-$200,
 * consequenceAmountBounds.js). An amount outside that range is logged and
 * ignored, exactly like a missing amount always was — the method breakdown
 * bucket (unbounded, not a dollar figure) is untouched by this change.
 */
exports.onConsequenceRecord = onDocumentCreated(
  { document: "users/{uid}/consequences/{consequenceId}", region: "us-central1" },
  async (event) => {
    const data = event.data.data();
    if (!data) return;

    const uid = event.params.uid;
    const consequenceId = event.params.consequenceId;

    const rawAmount = Number(data.amount);
    const amount = isValidConsequenceAmount(rawAmount) ? rawAmount : null;
    if (data.amount !== undefined && data.amount !== null && amount === null) {
      console.warn(
        `[onConsequenceRecord] rejected out-of-bounds amount ${data.amount} for ` +
        `users/${uid}/consequences/${consequenceId} — app bounds are ` +
        `[${AMOUNT_FLOOR}, ${AMOUNT_CAP}] (TitheAmountPolicy, OnboardingStore.swift:26-27)`
      );
    }
    const method = normalizeRedirectMethod(data.method);
    const causeSlug = method === "charity" ? extractCauseSlug(data) : null;

    // Nothing countable on this record — preserve the old early-return.
    if (amount === null && method === null) return;

    const shardIdx = Math.floor(Math.random() * 10);
    const shardRef = db.collection("stats").doc("shards").collection("shards").doc(`shard_${shardIdx}`);

    await applyCommunityAggregateOnce(`consequence_${uid}_${consequenceId}`, (tx, agg) => {
      let next = { ...agg };
      if (amount !== null) {
        tx.set(shardRef, { redirectDelta: admin.firestore.FieldValue.increment(amount) }, { merge: true });
        next = { ...next, totalRedirectedAllTime: agg.totalRedirectedAllTime + amount };
      }
      if (method !== null) {
        next = {
          ...next,
          redirectBreakdown: {
            ...agg.redirectBreakdown,
            [method]: (agg.redirectBreakdown[method] || 0) + 1,
          },
        };
      }
      if (causeSlug !== null) {
        next = {
          ...next,
          causeBreakdown: {
            ...agg.causeBreakdown,
            [causeSlug]: (agg.causeBreakdown[causeSlug] || 0) + 1,
          },
        };
      }
      return next;
    });
  }
);

/**
 * rollupStats — Scheduled function every 5 minutes. Revived for launch
 * (Decision #28 pulls task #107's instrumentation into launch scope).
 *
 * Two jobs:
 *  1. Aggregates shard deltas into the stats/global totals and resets the
 *     shards — UNCHANGED. The exactly-once totals keep accruing for the
 *     deferred Collective module (Decision #19: deferred, not killed).
 *  2. Computes practicingThisWeek — the launch presence STATE (spec §2.1):
 *     distinct members whose lastSessionAt (written by onSessionEvent's
 *     "end" branch, server timestamp) falls inside the trailing 7 days,
 *     excluding demo/reviewer accounts by UID (PRESENCE_EXCLUDED_UIDS).
 *     ONE number. No trend, no history, no prior value is ever kept —
 *     presence is a state, never a metric (brand law §6.6).
 *
 * RETIRED FIELDS (2026-07-23): the previous rollup wrote
 *   - liveMemberCount  — users.where(isInSession == true) snapshot,
 *     permanently inflated by keepAliveReviewer (pins the reviewer
 *     in-session every 3 minutes, by design) and by stuck flags from
 *     clients killed mid-session. Nothing at launch displays it; no
 *     successor until the aggregate module returns post-launch.
 *   - activeMemberCount — the same 7-day lastSessionAt query, structurally
 *     ALWAYS 0 because lastSessionAt was never written anywhere until now.
 *     Superseded by practicingThisWeek under an honest name + exclusions.
 * Both fields are actively DELETED from stats/global on every run so the
 * April-era seeded residue can never be mistaken for live data.
 */
exports.rollupStats = onSchedule(
  { schedule: "every 5 minutes", region: "us-central1" },
  async (_event) => {
    const shardsSnap = await db.collection("stats").doc("shards").collection("shards").get();

    let totalHoursDelta = 0;
    let totalRedirectedDelta = 0;
    let totalSessionsDelta = 0;

    for (const doc of shardsSnap.docs) {
      const d = doc.data();
      totalHoursDelta += d.hoursDelta || 0;
      totalRedirectedDelta += d.redirectDelta || 0;
      totalSessionsDelta += d.sessionDelta || 0;
    }

    // practicingThisWeek: distinct members with the practice signal inside
    // the trailing 7 days. The users collection is keyed by uid, so the
    // snapshot is distinct by construction. Exclusion happens in memory on
    // the (small, window-bounded) result set — a query-side not-in cannot
    // combine with the range filter and would silently cap at 10 uids.
    const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
    const practicingSnap = await db.collection("users")
      .where("lastSessionAt", ">=", admin.firestore.Timestamp.fromDate(sevenDaysAgo))
      .get();
    const practicingThisWeek = practicingSnap.docs
      .filter((doc) => !PRESENCE_EXCLUDED_UIDS.has(doc.id))
      .length;

    // Atomic batch: increment global totals, publish the presence state,
    // delete the retired fields, reset shard deltas.
    const batch = db.batch();

    const globalRef = db.collection("stats").doc("global");
    batch.set(globalRef, {
      totalHoursFocused: admin.firestore.FieldValue.increment(totalHoursDelta),
      totalRedirected: admin.firestore.FieldValue.increment(totalRedirectedDelta),
      totalSessions: admin.firestore.FieldValue.increment(totalSessionsDelta),
      practicingThisWeek: practicingThisWeek,
      // Retired (see header). Deleted every run — idempotent, keeps residue out.
      liveMemberCount: admin.firestore.FieldValue.delete(),
      activeMemberCount: admin.firestore.FieldValue.delete(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });

    for (const doc of shardsSnap.docs) {
      batch.update(doc.ref, { hoursDelta: 0, redirectDelta: 0, sessionDelta: 0 });
    }

    await batch.commit();
  }
);

/**
 * generateInviteToken — HTTPS callable.
 * Generates a 12-char alphanumeric token, writes to inviteTokens/{token}.
 */
exports.generateInviteToken = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const userDoc = await db.collection("users").doc(uid).get();
    const userData = userDoc.exists ? userDoc.data() : {};
    const fromDisplayName = userData.displayName || "Tithe User";

    // Lazy-default: existing users without inviteCount get 3
    const inviteCount = typeof userData.inviteCount === "number" ? userData.inviteCount : 3;
    if (inviteCount <= 0) {
      throw new HttpsError("resource-exhausted", "invite-limit-reached");
    }

    // Generate 12-char alphanumeric token.
    // crypto.randomInt, not Math.random: Math.random is a non-cryptographic PRNG
    // whose internal state is recoverable from observed outputs, so tokens minted
    // in sequence were predictable from one another. `crypto` is already imported
    // above. (audit P1)
    const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    let token = "";
    for (let i = 0; i < 12; i++) {
      token += chars.charAt(crypto.randomInt(chars.length));
    }

    const now = Date.now();
    const expiresAt = new Date(now + 48 * 60 * 60 * 1000);

    await db.collection("inviteTokens").doc(token).set({
      fromUid: uid,
      fromDisplayName: fromDisplayName,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: admin.firestore.Timestamp.fromDate(expiresAt),
      status: "pending",
    });

    // Atomically decrement inviteCount; transaction prevents races on simultaneous calls
    await db.runTransaction(async (tx) => {
      const docRef = db.collection("users").doc(uid);
      const snap = await tx.get(docRef);
      const current = typeof snap.data()?.inviteCount === "number" ? snap.data().inviteCount : 3;
      if (current <= 0) {
        throw new HttpsError("resource-exhausted", "invite-limit-reached");
      }
      tx.update(docRef, {
        inviteCount: current - 1,
        inviteLimit: typeof snap.data()?.inviteLimit === "number" ? snap.data().inviteLimit : 3,
      });
    });

    return { token, url: `https://app.takeyourtithe.com/invite/${token}` };
  }
);

/**
 * resolveInviteToken — HTTPS callable.
 * Validates invite token and creates mutual connection docs.
 */
exports.resolveInviteToken = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const toUid = request.auth.uid;
    const { token } = request.data;
    if (!token) {
      throw new Error("token is required");
    }

    const tokenRef = db.collection("inviteTokens").doc(token);
    const tokenDoc = await tokenRef.get();

    if (!tokenDoc.exists) {
      throw new Error("invalid-token");
    }

    const tokenData = tokenDoc.data();
    if (tokenData.status !== "pending") {
      throw new Error("token-already-used");
    }

    const now = admin.firestore.Timestamp.now();
    if (tokenData.expiresAt.toMillis() < now.toMillis()) {
      throw new Error("token-expired");
    }

    const fromUid = tokenData.fromUid;
    if (fromUid === toUid) {
      throw new Error("cannot-connect-to-self");
    }

    // Fetch both user profiles for display names
    const [fromUserDoc, toUserDoc] = await Promise.all([
      db.collection("users").doc(fromUid).get(),
      db.collection("users").doc(toUid).get(),
    ]);

    const fromDisplayName = fromUserDoc.exists ? (fromUserDoc.data().displayName || "Tithe User") : "Tithe User";
    const toDisplayName = toUserDoc.exists ? (toUserDoc.data().displayName || "Tithe User") : "Tithe User";

    // Atomic batch: create mutual connections + mark token accepted
    const batch = db.batch();

    batch.set(
      db.collection("users").doc(fromUid).collection("connections").doc(toUid),
      { displayName: toDisplayName, connectedAt: admin.firestore.FieldValue.serverTimestamp(), uid: toUid, hasReplenished: false }
    );
    batch.set(
      db.collection("users").doc(toUid).collection("connections").doc(fromUid),
      { displayName: fromDisplayName, connectedAt: admin.firestore.FieldValue.serverTimestamp(), uid: fromUid }
    );
    batch.update(tokenRef, { status: "accepted" });

    await batch.commit();

    return { success: true, friendName: fromDisplayName };
  }
);

/**
 * keepAliveReviewer — Scheduled function every 3 minutes.
 * Keeps the App Store reviewer account perpetually in-session for demo purposes.
 */
exports.keepAliveReviewer = onSchedule(
  { schedule: "every 3 minutes", region: "us-central1" },
  async (_event) => {
    await db.collection("users").doc(REVIEWER_UID).set(
      { isInSession: true },
      { merge: true }
    );
  }
);

/**
 * deleteAccount — HTTPS callable.
 * Full account deletion: Plaid itemRemove, Firestore subcollections + user doc, Firebase Auth.
 * Required by Apple App Store Review Guidelines (5.1.1) and Plaid production requirements.
 */
/**
 * recordConsent — writes an auditable, server-authoritative consent record.
 *
 * Captures the request IP and a server timestamp so the record cannot be forged
 * or lost the way device-local UserDefaults can (the "auditable manner" the Dwolla
 * Platform Agreement / federal e-signature expectations call for). Written via the
 * Admin SDK, so it does not depend on client Firestore rules.
 *
 * Used for the member's COMMITMENT (Screen9B) — their own promise, in their own
 * words, which under Ruling H is what Screen9B captures now that Tithe never
 * moves money and there is no debit to authorize. The two legacy types are still
 * accepted for records already written by shipped clients.
 * Data: { type: "commitment" | "dwolla_tos" | "ach_authorization",
 *         version?: string, text?: string }
 */
exports.recordConsent = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const { type, version, text } = request.data || {};

    if (type !== "commitment" && type !== "dwolla_tos" && type !== "ach_authorization") {
      throw new HttpsError("invalid-argument", "Unknown consent type");
    }

    const ip =
      request.rawRequest?.ip ||
      request.rawRequest?.headers?.["x-forwarded-for"] ||
      null;

    await db.collection("users").doc(uid).collection("consents").add({
      type,
      version: version || null,
      text: text || null,
      ip,
      acceptedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { success: true };
  }
);

/**
 * revokeBankAuthorization — "Remove linked accounts" (SettingsView), server half.
 *
 * ENG-3 C-3 (register §T addendum 52): ends Tithe's Plaid access. Calls Plaid
 * itemRemove for every users/{uid}/plaidItems doc (best-effort, per Item),
 * deletes every Item doc, clears the plaidNeedsRelink* flags (they name an Item
 * that no longer exists) and the legacy Dwolla funding URLs, and keeps the
 * auditable `ach_revocation` record. Does NOT touch already-owed obligations.
 * The member can re-link at any time; that creates a fresh Item.
 *
 * Response: { success: true, removedItems: number } — the client reads
 * `success` only (BankConnectionService.revokeBankAuthorization).
 */
exports.revokeBankAuthorization = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const userRef = db.collection("users").doc(uid);

    // ENG-3 C-3: itemRemove per Item is BEST-EFFORT — one Plaid failure is
    // logged (doc id only, never the token) and blocks neither the other Items
    // nor the response; the doc is deleted regardless, because the member asked
    // for the link to be gone and the witness must stop reading it. Same
    // posture as deleteAccount's step 1. A Firestore failure still fails the
    // call: the client then keeps its local state and the member can retry (a
    // second itemRemove on an already-removed Item is caught here).
    const itemsSnap = await userRef.collection("plaidItems").get();
    let removedItems = 0;
    for (const doc of itemsSnap.docs) {
      const accessToken = doc.get("accessToken");
      if (accessToken) {
        try {
          await plaidClient.itemRemove({ access_token: accessToken });
        } catch (plaidErr) {
          console.warn(`[revokeBankAuthorization] itemRemove failed for ${doc.id}:`, plaidErr.message);
        }
      }
      await doc.ref.delete();
      removedItems += 1;
    }

    // The Dwolla remove-funding-source calls that lived here are gone with the
    // rest of the integration (founder ruling 2026-08-06). Clearing the legacy
    // funding URLs costs nothing and cleans any document that still carries
    // them. The relink flags go too: they name an Item that no longer exists.
    await userRef.set(
      {
        dwollaSourceFundingUrl: admin.firestore.FieldValue.delete(),
        dwollaDestFundingUrl: admin.firestore.FieldValue.delete(),
        plaidNeedsRelink: admin.firestore.FieldValue.delete(),
        plaidRelinkItemId: admin.firestore.FieldValue.delete(),
        plaidRelinkReason: admin.firestore.FieldValue.delete(),
        plaidRelinkAt: admin.firestore.FieldValue.delete(),
      },
      { merge: true }
    );

    // Auditable revocation record.
    const ip =
      request.rawRequest?.ip ||
      request.rawRequest?.headers?.["x-forwarded-for"] ||
      null;
    await userRef.collection("consents").add({
      type: "ach_revocation",
      ip,
      acceptedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { success: true, removedItems };
  }
);

exports.deleteAccount = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const userRef = db.collection("users").doc(uid);

    // 1. Revoke Plaid access tokens via itemRemove
    try {
      const plaidItemsSnap = await userRef.collection("plaidItems").get();
      for (const doc of plaidItemsSnap.docs) {
        const accessToken = doc.data().accessToken;
        if (accessToken) {
          try {
            await plaidClient.itemRemove({ access_token: accessToken });
          } catch (plaidErr) {
            // Log but continue — don't block deletion if Plaid call fails
            console.warn(`[deleteAccount] itemRemove failed for ${doc.id}:`, plaidErr.message);
          }
        }
      }
    } catch (err) {
      console.warn("[deleteAccount] Error reading plaidItems:", err.message);
    }

    // 2. (was: deactivate the Dwolla customer) — removed with the integration
    // on 2026-08-06. No Dwolla customer can be created any more, so there is no
    // upstream record to deactivate; the user document fields are dropped with
    // the rest of the account below.

    // 3. Delete all Firestore subcollections.
    // "integrations" included (counsel Q2, fixed 2026-07-06): it holds the Google
    // Calendar OAuth refresh token, which the drafted privacy policy promises is
    // deleted on account deletion — previously it survived the purge.
    // App Store Guideline 5.1.1(v) requires account deletion to remove the
    // member's data, not most of it. `presence` was defined in firestore.rules
    // under users/{uid} but never listed here, and deleting a parent document does
    // NOT delete its subcollections — so presence data outlived the account. (audit P1)
    // `witness` holds bank transaction ids (ENG-3 C-4, register §T addendum 52);
    // the enumeration test in deleteAccount.test.js fails if a new index.js
    // write site names a users/{uid} subcollection that is not listed here.
    const subcollections = [
      "plaidItems", "transfers", "sessionEvents", "connections",
      "consequences", "consents", "integrations", "counters",
      "presence", "witness",
    ];

    // ── ACH records retention hold (counsel Q2, Nacha half — eng-ready seam) ──
    // Current behavior (false): everything above is deleted immediately, matching
    // the shipped code counsel is reviewing. If counsel answers that ACH
    // authorization/transfer records must survive account deletion for the
    // drafted 2-year period, flip ACH_RETENTION_HOLD to true — no other change:
    // "transfers" and "consents" docs are then copied to achRetention/{uid}/<sub>
    // (plus a root marker with deletedAccountAt/retainUntil) before the originals
    // and the rest of the account are purged exactly as today. Expired-retention
    // cleanup is deliberately NOT built until counsel confirms the period.
    const ACH_RETENTION_HOLD = false;
    const ACH_RETENTION_YEARS = 2; // mirrors PRIVACY-POLICY-DRAFT Clause 3
    const ACH_RETAINED_SUBCOLLECTIONS = ["transfers", "consents"];

    if (ACH_RETENTION_HOLD) {
      try {
        const retainUntil = admin.firestore.Timestamp.fromMillis(
          Date.now() + ACH_RETENTION_YEARS * 365 * 24 * 60 * 60 * 1000
        );
        await db.collection("achRetention").doc(uid).set({
          deletedAccountAt: admin.firestore.FieldValue.serverTimestamp(),
          retainUntil,
          reason: "nacha-ach-records-hold",
        });
        for (const sub of ACH_RETAINED_SUBCOLLECTIONS) {
          const snap = await userRef.collection(sub).get();
          // set+delete per doc = 2 ops; batches cap at 500 ops. Expected volumes
          // are far below 250 docs per subcollection; chunk if that ever changes.
          const batch = db.batch();
          snap.docs.forEach((doc) => {
            batch.set(
              db.collection("achRetention").doc(uid).collection(sub).doc(doc.id),
              doc.data()
            );
          });
          if (!snap.empty) await batch.commit();
        }
      } catch (err) {
        // Retention copy is best-effort ahead of a compliance decision; deletion
        // itself must never be blocked by it (the member asked to leave).
        console.warn("[deleteAccount] ACH retention copy failed:", err.message);
      }
    }

    // Capture the connection list BEFORE the loop deletes it — the reciprocal
    // cleanup below needs to know who this member was connected to.
    let connectedUids = [];
    try {
      const connSnap = await userRef.collection("connections").get();
      connectedUids = connSnap.docs.map((d) => d.id);
    } catch (err) {
      console.warn("[deleteAccount] could not read connections for reciprocal cleanup:", err.message);
    }

    for (const sub of subcollections) {
      try {
        const snap = await userRef.collection(sub).get();
        const batch = db.batch();
        snap.docs.forEach((doc) => batch.delete(doc.ref));
        if (!snap.empty) await batch.commit();
      } catch (err) {
        console.warn(`[deleteAccount] Error deleting ${sub}:`, err.message);
      }
    }

    // 3b-i. Reciprocal connections. resolveInviteToken writes a MUTUAL pair
    // (users/A/connections/B and users/B/connections/A), but deletion only ever
    // cleared this member's own side — so the departed member's uid and
    // displayName lived on in every friend's connection list indefinitely. (audit P1)
    if (connectedUids.length > 0) {
      try {
        const batch = db.batch();
        connectedUids.forEach((otherUid) => {
          batch.delete(db.collection("users").doc(otherUid).collection("connections").doc(uid));
        });
        await batch.commit();
      } catch (err) {
        console.warn("[deleteAccount] reciprocal connection cleanup failed:", err.message);
      }
    }

    // 3b-ii. Invite tokens this member issued. They carry fromUid and
    // fromDisplayName and would otherwise persist after the account is gone.
    try {
      const tokenSnap = await db
        .collection("inviteTokens")
        .where("fromUid", "==", uid)
        .get();
      const batch = db.batch();
      tokenSnap.docs.forEach((doc) => batch.delete(doc.ref));
      if (!tokenSnap.empty) await batch.commit();
    } catch (err) {
      console.warn("[deleteAccount] inviteTokens cleanup failed:", err.message);
    }

    // 3c. Remove transferLookup orphans — top-level webhook-routing docs
    // keyed by transferId with a userId field; without this they map the
    // deleted uid forever (2026-07 payments R6).
    try {
      const lookupSnap = await db
        .collection("transferLookup")
        .where("userId", "==", uid)
        .get();
      const batch = db.batch();
      lookupSnap.docs.forEach((doc) => batch.delete(doc.ref));
      if (!lookupSnap.empty) await batch.commit();
    } catch (err) {
      console.warn("[deleteAccount] transferLookup cleanup failed:", err.message);
    }

    // 3d. Shared moments this member published (Community peer feed, J.2
    // override / spec §6 account-deletion cascade). Top-level collection,
    // keyed by document id with an authorUID field — same shape as
    // transferLookup above, so the same query-then-batch-delete pattern
    // applies. This is a HARD delete (not a flag), matching the spec's
    // "deleting the account deletes every shared moment" — a client-side
    // unshare only ever soft-scopes to one moment via firestore.rules'
    // author-only `allow delete`; this is the Admin-SDK path that removes
    // every moment an about-to-be-deleted author ever shared, in one pass,
    // BEFORE the user document itself is removed below, so no
    // sharedMoments document can ever outlive the account that authored it.
    try {
      const momentsSnap = await db
        .collection("sharedMoments")
        .where("authorUID", "==", uid)
        .get();
      const batch = db.batch();
      momentsSnap.docs.forEach((doc) => batch.delete(doc.ref));
      if (!momentsSnap.empty) await batch.commit();
    } catch (err) {
      console.warn("[deleteAccount] sharedMoments cleanup failed:", err.message);
    }

    // 4. Delete user document
    try {
      await userRef.delete();
    } catch (err) {
      console.warn("[deleteAccount] Error deleting user doc:", err.message);
    }

    // 5. Delete Firebase Auth account
    try {
      await admin.auth().deleteUser(uid);
    } catch (err) {
      console.warn("[deleteAccount] Error deleting auth user:", err.message);
    }

    return { success: true };
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// Google Calendar (Phase 1 — connect + tokens + dedicated "Tithe" calendar)
// Direct REST (no googleapis dependency). iOS public client + PKCE => no secret.
// ─────────────────────────────────────────────────────────────────────────────

/**
 * getGoogleAccessToken — mint a fresh access token from the user's stored refresh
 * token. Used by calendar operations (Phase 1 create; Phases 2-3 sync). Throws if
 * the user has no Google integration.
 *
 * SECURITY: `uid` MUST come from `request.auth.uid` — never from `request.data`.
 * This dereferences the caller's stored refresh token; a client-supplied uid
 * would expose another user's Google access.
 */
async function getGoogleAccessToken(uid) {
  const snap = await db.collection("users").doc(uid)
    .collection("integrations").doc("googleCalendar").get();
  const refreshToken = snap.exists ? snap.data().refreshToken : null;
  if (!refreshToken) throw new Error("no_google_integration");
  const resp = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      client_id: process.env.GOOGLE_OAUTH_IOS_CLIENT_ID,
      refresh_token: refreshToken,
      grant_type: "refresh_token",
    }),
  });
  const data = await resp.json();
  if (!resp.ok || !data.access_token) {
    // Log Google's error detail server-side only; throw an opaque message so a
    // future caller's catch cannot surface the raw OAuth error code to a client.
    console.error(`[getGoogleAccessToken] refresh failed for ${uid}: ${data.error || resp.status}`);
    throw new Error("google_token_refresh_failed");
  }
  return data.access_token;
}

/**
 * connectGoogleCalendar — exchange a PKCE auth code for tokens, store the refresh
 * token server-side (never on device), and create the user's dedicated "Tithe"
 * calendar. Callable. Data: { authCode, codeVerifier }.
 * Response: { success, calendarCreated?, error? }.
 */
exports.connectGoogleCalendar = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const uid = request.auth.uid;
    const { authCode, codeVerifier } = request.data || {};
    if (!authCode || !codeVerifier) {
      throw new HttpsError("invalid-argument", "Missing authorization code");
    }

    const clientId = process.env.GOOGLE_OAUTH_IOS_CLIENT_ID;
    const redirectUri = process.env.GOOGLE_OAUTH_REDIRECT_URI;
    if (!clientId || !redirectUri) {
      console.error("[connectGoogleCalendar] Missing GOOGLE_OAUTH_* env");
      return { success: false, error: "notConfigured" };
    }

    try {
      // 1. Exchange the auth code (PKCE — no client secret) for tokens.
      const tokenResp = await fetch("https://oauth2.googleapis.com/token", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams({
          client_id: clientId,
          code: authCode,
          code_verifier: codeVerifier,
          grant_type: "authorization_code",
          redirect_uri: redirectUri,
        }),
      });
      const tokens = await tokenResp.json();
      if (!tokenResp.ok) {
        console.error(`[connectGoogleCalendar] token exchange failed for ${uid}: ${tokens.error || tokenResp.status}`);
        return { success: false, error: "authFailed" };
      }
      const refreshToken = tokens.refresh_token;
      const accessToken = tokens.access_token;
      if (!refreshToken) {
        // No offline access granted (or a silent re-consent). The client must
        // re-run the grant with prompt=consent + access_type=offline.
        console.warn(`[connectGoogleCalendar] no refresh token for ${uid}`);
        return { success: false, error: "noRefreshToken" };
      }

      // 2. Reuse the existing Tithe calendar if this user already connected once.
      //    Idempotent: a reconnect (e.g. after app restart, where the client's
      //    in-memory connected state was lost) must NOT orphan a second "Tithe"
      //    calendar in the user's Google account.
      const integrationRef = db.collection("users").doc(uid)
        .collection("integrations").doc("googleCalendar");
      const existing = await integrationRef.get();
      let titheCalendarId = existing.exists ? existing.data().titheCalendarId : null;
      let calendarCreated = false;

      if (!titheCalendarId) {
        const calResp = await fetch("https://www.googleapis.com/calendar/v3/calendars", {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({ summary: "Tithe" }),
        });
        const cal = await calResp.json();
        if (!calResp.ok || !cal.id) {
          console.error(`[connectGoogleCalendar] calendar create failed for ${uid}: ${(cal.error && cal.error.message) || calResp.status}`);
          return { success: false, error: "calendarCreateFailed" };
        }
        titheCalendarId = cal.id;
        calendarCreated = true;
      }

      // 3. Store the integration server-side (refresh token never leaves the backend).
      await integrationRef.set({
        refreshToken,
        titheCalendarId,
        scope: tokens.scope || "",
        connectedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, { merge: true });

      console.log(`[connectGoogleCalendar] connected ${uid} (calendarCreated=${calendarCreated})`);
      return { success: true, calendarCreated };
    } catch (error) {
      console.error("[connectGoogleCalendar] error:", error.message);
      return { success: false, error: "requestFailed" };
    }
  }
);

/**
 * getGoogleCalendarStatus — lightweight check of whether the user has a live
 * Google Calendar integration, so the client can hydrate its connect state on
 * launch without exposing the token. Callable. Response: { connected: boolean }.
 */
exports.getGoogleCalendarStatus = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const snap = await db.collection("users").doc(request.auth.uid)
      .collection("integrations").doc("googleCalendar").get();
    return { connected: snap.exists && !!snap.data().titheCalendarId };
  }
);

/**
 * disconnectGoogleCalendar — the member-facing disconnect control (and the
 * data-deletion half of Google's Limited Use posture). Revokes the stored
 * refresh token at Google's revocation endpoint, then deletes Tithe's
 * server-side copy. Until 2026-07-09 the only path that removed the token
 * was full account deletion — counsel-flagged as a promised-but-unbuilt
 * control; this closes it.
 *
 * Semantics, deliberately:
 * - Revocation is BEST-EFFORT: Google returns 400 for already-invalid
 *   tokens; we delete our copy regardless. The invariant is "Tithe holds
 *   nothing," not "Google confirmed."
 * - The "Tithe" calendar created at connect time stays in the member's
 *   Google account (their data, their delete). We remove our access only.
 * - Idempotent: no integration doc means success, nothing to do.
 */
exports.disconnectGoogleCalendar = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }
    const uid = request.auth.uid;
    const integrationRef = db.collection("users").doc(uid)
      .collection("integrations").doc("googleCalendar");
    try {
      const snap = await integrationRef.get();
      if (!snap.exists) {
        return { success: true, revoked: false };
      }
      const refreshToken = snap.data().refreshToken;
      let revoked = false;
      if (refreshToken) {
        try {
          const resp = await fetch("https://oauth2.googleapis.com/revoke", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded" },
            body: new URLSearchParams({ token: refreshToken }),
          });
          revoked = resp.ok;
          if (!resp.ok) {
            console.warn(`[disconnectGoogleCalendar] revoke returned ${resp.status} for ${uid} — deleting stored copy anyway`);
          }
        } catch (revokeErr) {
          console.warn(`[disconnectGoogleCalendar] revoke call failed for ${uid}: ${revokeErr.message} — deleting stored copy anyway`);
        }
      }
      await integrationRef.delete();
      console.log(`[disconnectGoogleCalendar] disconnected ${uid} (revoked=${revoked})`);
      return { success: true, revoked };
    } catch (error) {
      console.error("[disconnectGoogleCalendar] error:", error.message);
      return { success: false, error: "requestFailed" };
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// Plaid Webhooks
// ─────────────────────────────────────────────────────────────────────────────

/**
 * plaidWebhook — HTTPS endpoint (NOT a callable) that receives webhook events from Plaid.
 *
 * Plaid sends POST requests with JSON bodies to this URL for item and auth events:
 *   - ITEM/ERROR: Item encountered an error (e.g. ITEM_LOGIN_REQUIRED)
 *   - ITEM/PENDING_DISCONNECT: Item will be disconnected in 7 days
 *   - ITEM/USER_PERMISSION_REVOKED: User revoked access via their bank
 *   - ITEM/LOGIN_REPAIRED: Item recovered without user action in Tithe
 *   - AUTH/DEFAULT_UPDATE: Account/routing numbers changed — Dwolla funding source may be stale
 *
 * When an item requires re-authentication, we set a flag on the user's Firestore
 * document so the iOS app can prompt the user to re-link via Plaid update mode.
 *
 * URL: https://us-central1-tithe-app-192e5.cloudfunctions.net/plaidWebhook
 */
// In-memory cache of Plaid webhook verification keys (JWKs) by key_id. Warm
// instances reuse keys; Plaid rotates them infrequently and rate-limits the
// lookup endpoint, so caching avoids a network call on every webhook.
const plaidWebhookKeyCache = new Map();

async function getPlaidVerificationKey(keyId) {
  if (plaidWebhookKeyCache.has(keyId)) return plaidWebhookKeyCache.get(keyId);
  const resp = await plaidClient.webhookVerificationKeyGet({ key_id: keyId });
  const key = resp.data.key;
  // Only cache active (non-expired) keys.
  if (key && !key.expired_at) plaidWebhookKeyCache.set(keyId, key);
  return key;
}

/**
 * verifyPlaidWebhook — confirm a webhook genuinely came from Plaid.
 *
 * Plaid signs every webhook (all environments) with an ES256 JWS in the
 * `Plaid-Verification` header. We verify the signature against Plaid's public
 * key, confirm the body hash matches the EXACT raw bytes received, and reject
 * stale tokens (replay guard). Uses Node's built-in crypto — no JWT dependency.
 * Returns true only when every check passes; fails closed on any error.
 */
async function verifyPlaidWebhook(req) {
  try {
    const token = req.headers["plaid-verification"];
    if (!token || typeof token !== "string") return false;

    const [headerB64, payloadB64, sigB64] = token.split(".");
    if (!headerB64 || !payloadB64 || !sigB64) return false;

    const header = JSON.parse(Buffer.from(headerB64, "base64url").toString("utf8"));
    // Reject anything that isn't ES256 (prevents alg-confusion attacks).
    if (header.alg !== "ES256" || !header.kid) return false;

    const jwk = await getPlaidVerificationKey(header.kid);
    if (!jwk) return false;

    const publicKey = crypto.createPublicKey({
      key: { kty: jwk.kty, crv: jwk.crv, x: jwk.x, y: jwk.y },
      format: "jwk",
    });

    // JWS signatures are IEEE P1363 (r||s); tell Node so verification matches.
    const signatureValid = crypto.verify(
      "sha256",
      Buffer.from(`${headerB64}.${payloadB64}`),
      { key: publicKey, dsaEncoding: "ieee-p1363" },
      Buffer.from(sigB64, "base64url")
    );
    if (!signatureValid) return false;

    const payload = JSON.parse(Buffer.from(payloadB64, "base64url").toString("utf8"));

    // Replay guard: token must have been issued within the last 5 minutes.
    const nowSec = Math.floor(Date.now() / 1000);
    if (typeof payload.iat !== "number" || nowSec - payload.iat > 5 * 60) return false;

    // Body integrity: SHA-256 of the EXACT raw bytes Plaid sent must match the
    // claim. Use req.rawBody (Firebase provides it) — never a re-stringified body.
    if (!req.rawBody) return false;
    const bodyHash = crypto.createHash("sha256").update(req.rawBody).digest("hex");
    if (bodyHash !== payload.request_body_sha256) return false;

    return true;
  } catch (e) {
    console.error("[plaidWebhook] verification error:", e.message);
    return false;
  }
}

exports.plaidWebhook = onRequest(
  { region: "us-central1" },
  async (req, res) => {
    // Plaid sends POST requests only
    if (req.method !== "POST") {
      res.status(405).send("Method not allowed");
      return;
    }

    // Authenticity gate — reject anything that fails Plaid signature verification
    // so a forged POST cannot flag users for re-link or disconnect (spoof/DoS).
    const verified = await verifyPlaidWebhook(req);
    if (!verified) {
      console.warn("[plaidWebhook] Rejected: invalid or missing Plaid-Verification signature");
      res.status(401).send("Invalid webhook signature");
      return;
    }

    const { webhook_type, webhook_code, item_id, error } = req.body;

    console.log(`[plaidWebhook] Received: ${webhook_type} / ${webhook_code} for item ${item_id}`);

    // Handle ITEM, AUTH and TRANSACTIONS webhooks — ignore others gracefully
    if (webhook_type !== "ITEM" && webhook_type !== "AUTH" && webhook_type !== "TRANSACTIONS") {
      console.log(`[plaidWebhook] Ignoring webhook_type: ${webhook_type}`);
      res.status(200).json({ received: true });
      return;
    }

    // TRANSACTIONS — the witness's push signal (Slice 3, Task 2).
    // SYNC_UPDATES_AVAILABLE marks the item as having fresh data; the next
    // witnessCheck drains it via the cursor. THE HANDLER READS NO
    // TRANSACTIONS — it flips one hint flag and leaves. Legacy-flow codes
    // (INITIAL_UPDATE etc.) are acknowledged and ignored: the pipe is
    // cursor-driven, so they carry no information it needs.
    if (webhook_type === "TRANSACTIONS") {
      try {
        if (webhook_code === "SYNC_UPDATES_AVAILABLE") {
          const itemQuery = await db.collectionGroup("plaidItems")
            .where("itemId", "==", item_id)
            .limit(1)
            .get();
          if (!itemQuery.empty) {
            await itemQuery.docs[0].ref.update({ syncReady: true });
            console.log(`[plaidWebhook] syncReady=true for item ${item_id}`);
          } else {
            console.warn(`[plaidWebhook] No user found for item_id: ${item_id}`);
          }
        } else {
          console.log(`[plaidWebhook] Ignoring TRANSACTIONS/${webhook_code}`);
        }
      } catch (err) {
        console.error(`[plaidWebhook] Error processing TRANSACTIONS/${webhook_code}:`, err.message);
        // Still return 200 — Plaid retries on non-2xx.
      }
      res.status(200).json({ received: true });
      return;
    }

    try {
      // Look up which user owns this item_id
      const itemQuery = await db.collectionGroup("plaidItems")
        .where("itemId", "==", item_id)
        .limit(1)
        .get();

      if (itemQuery.empty) {
        console.warn(`[plaidWebhook] No user found for item_id: ${item_id}`);
        res.status(200).json({ received: true });
        return;
      }

      const itemDoc = itemQuery.docs[0];
      // Path: users/{uid}/plaidItems/{itemId} — parent.parent gives us the user doc
      const userRef = itemDoc.ref.parent.parent;
      const uid = userRef.id;

      switch (webhook_code) {
        case "ERROR": {
          // Item encountered an error — check if it's ITEM_LOGIN_REQUIRED
          const errorCode = error?.error_code;
          console.log(`[plaidWebhook] ERROR for user ${uid}: ${errorCode} — ${error?.error_message}`);

          if (errorCode === "ITEM_LOGIN_REQUIRED") {
            // Flag the user's document so the iOS app can prompt re-authentication
            await userRef.update({
              plaidNeedsRelink: true,
              plaidRelinkItemId: item_id,
              plaidRelinkReason: "ITEM_LOGIN_REQUIRED",
              plaidRelinkAt: admin.firestore.FieldValue.serverTimestamp(),
            });
            console.log(`[plaidWebhook] Set plaidNeedsRelink=true for user ${uid}`);
          }
          break;
        }

        case "PENDING_DISCONNECT": {
          // Item will be disconnected in 7 days
          const reason = req.body.reason || "unknown";
          const disconnectTime = req.body.disconnect_time || null;
          console.log(`[plaidWebhook] PENDING_DISCONNECT for user ${uid}: reason=${reason}, disconnect=${disconnectTime}`);

          await userRef.update({
            plaidPendingDisconnect: true,
            plaidDisconnectReason: reason,
            plaidDisconnectTime: disconnectTime,
            plaidDisconnectItemId: item_id,
          });
          break;
        }

        case "USER_PERMISSION_REVOKED": {
          // User revoked access at their bank — mark item as revoked
          console.log(`[plaidWebhook] USER_PERMISSION_REVOKED for user ${uid}, item ${item_id}`);

          await userRef.update({
            plaidNeedsRelink: true,
            plaidRelinkItemId: item_id,
            plaidRelinkReason: "USER_PERMISSION_REVOKED",
            plaidRelinkAt: admin.firestore.FieldValue.serverTimestamp(),
          });
          break;
        }

        case "LOGIN_REPAIRED": {
          // Item recovered on its own — clear any re-link flags
          console.log(`[plaidWebhook] LOGIN_REPAIRED for user ${uid}, item ${item_id}`);

          await userRef.update({
            plaidNeedsRelink: false,
            plaidRelinkItemId: admin.firestore.FieldValue.delete(),
            plaidRelinkReason: admin.firestore.FieldValue.delete(),
            plaidRelinkAt: admin.firestore.FieldValue.delete(),
          });
          break;
        }

        default:
          console.log(`[plaidWebhook] Unhandled ITEM webhook_code: ${webhook_code}`);
      }
    } catch (err) {
      console.error(`[plaidWebhook] Error processing ${webhook_type}/${webhook_code}:`, err.message);
      // Still return 200 — Plaid retries on non-2xx and we don't want infinite retries
    }

    // ── AUTH webhooks ──────────────────────────────────────────────────────
    // DEFAULT_UPDATE fires when account/routing numbers change (rare).
    // Since Tithe uses processor tokens for Dwolla, this means the funding
    // source may be stale. Flag for re-link so a new processor token is created.
    if (webhook_type === "AUTH" && webhook_code === "DEFAULT_UPDATE") {
      try {
        const itemQuery = await db.collectionGroup("plaidItems")
          .where("itemId", "==", item_id)
          .limit(1)
          .get();

        if (!itemQuery.empty) {
          const itemDoc = itemQuery.docs[0];
          const userRef = itemDoc.ref.parent.parent;
          console.log(`[plaidWebhook] AUTH/DEFAULT_UPDATE for user ${userRef.id}, item ${item_id} — flagging for funding source refresh`);

          await userRef.update({
            plaidNeedsRelink: true,
            plaidRelinkItemId: item_id,
            plaidRelinkReason: "AUTH_DEFAULT_UPDATE",
            plaidRelinkAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      } catch (err) {
        console.error(`[plaidWebhook] Error processing AUTH/DEFAULT_UPDATE:`, err.message);
      }
    }

    res.status(200).json({ received: true });
  }
);

// seedReviewerData — REMOVED after one-time use (2026-04-13)
// Reviewer data seeded: reviewerAppStore001 + 3 friends + stats/global + 10 shards


