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
const Client = require("dwolla-v2").Client;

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

// Dwolla client configuration
const dwollaClient = new Client({
  key: process.env.DWOLLA_KEY,
  secret: process.env.DWOLLA_SECRET,
  environment: process.env.DWOLLA_ENV === "production" ? "production" : "sandbox",
});

/**
 * Create a Plaid Link token for the iOS app.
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
      const tokenRequest = {
        user: { client_user_id: userId },
        client_name: "Tithe",
        products: ["auth"],
        required_if_supported_products: ["identity"],
        country_codes: ["US"],
        language: "en",
      };

      // Only include redirect_uri if configured in Plaid Dashboard
      if (process.env.PLAID_REDIRECT_URI) {
        tokenRequest.redirect_uri = process.env.PLAID_REDIRECT_URI;
      }

      // Register webhook URL so Plaid sends item status events
      if (process.env.PLAID_WEBHOOK_URL) {
        tokenRequest.webhook = process.env.PLAID_WEBHOOK_URL;
      }

      const response = await plaidClient.linkTokenCreate(tokenRequest);

      return { linkToken: response.data.link_token };
    } catch (error) {
      console.error("Error creating link token:", error.message);
      throw new Error("Failed to create link token");
    }
  }
);

// NOTE: The legacy Plaid-based `initiateTransfer` export was removed (2026-05-31).
// The live money-movement path is Dwolla me-to-me (`initiateDwollaTransfer` below),
// which the iOS app calls. The old Plaid `transferCreate` function was never called
// by the client and is intentionally deleted to remove a dead, auth'd money-path
// endpoint. If a Plaid-direct transfer is ever needed again, restore from git history.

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
      // processorTokenCreate (Dwolla funding source) and identityMatch both target this
      // specific account. itemPublicTokenExchange does NOT return it, so the client must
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
 * verifyAccountOwnership — Verifies the authenticated user's identity against their
 * linked bank account using Plaid Identity Match.
 *
 * Compares the user's Firebase Auth profile (name, email) against the account
 * holder information on file at the bank. Returns match scores (0–100) for
 * each field. A score >= 70 is considered a match.
 *
 * Called after Plaid Link + token exchange during onboarding.
 * Non-blocking — low scores are logged and stored but don't prevent account usage.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { purpose?: "source" | "destination" } — defaults to "source"
 * Response: { success: boolean, scores?: object, isMatch?: boolean, error?: string }
 */
exports.verifyAccountOwnership = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const purpose = request.data?.purpose || "source";

    try {
      // 1. Get user profile from Firebase Auth
      const userRecord = await admin.auth().getUser(uid);
      const displayName = userRecord.displayName || "";
      const email = userRecord.email || "";

      if (!displayName && !email) {
        console.warn(`[Tithe] verifyAccountOwnership: no name or email for user ${uid}`);
        return { success: false, error: "noProfileData" };
      }

      // 2. Load Plaid access token for the specified purpose (newest item —
      //    re-links append, they don't replace; see newestPlaidItem)
      const itemsSnap = await db
        .collection("users")
        .doc(uid)
        .collection("plaidItems")
        .where("purpose", "==", purpose)
        .get();

      const plaidItem = newestPlaidItem(itemsSnap);
      if (!plaidItem) {
        return { success: false, error: "plaidItemNotFound" };
      }
      const accessToken = plaidItem.data().accessToken;
      const accountId = plaidItem.data().accountId;

      // 3. Parse display name into first/last
      const nameParts = displayName.trim().split(/\s+/);
      const firstName = nameParts[0] || "";
      const lastName = nameParts.length > 1 ? nameParts.slice(1).join(" ") : "";

      // 4. Call Plaid Identity Match
      const matchRequest = {
        access_token: accessToken,
        user: {
          legal_name: {
            value: displayName,
          },
          email_address: {
            value: email,
          },
        },
      };

      const matchResponse = await plaidClient.identityMatch(matchRequest);

      // 5. Extract scores from the response
      const accounts = matchResponse.data.accounts || [];
      const matchedAccount = accountId
        ? accounts.find((a) => a.account_id === accountId) || accounts[0]
        : accounts[0];

      if (!matchedAccount || !matchedAccount.legal_name) {
        console.warn(`[Tithe] verifyAccountOwnership: no match data returned for user ${uid}`);
        return { success: false, error: "noMatchData" };
      }

      const nameScore = matchedAccount.legal_name?.score ?? null;
      const emailScore = matchedAccount.email_address?.score ?? null;

      // A score >= 70 is a strong match per Plaid documentation
      const MATCH_THRESHOLD = 70;
      const nameMatch = nameScore !== null && nameScore >= MATCH_THRESHOLD;
      const emailMatch = emailScore !== null && emailScore >= MATCH_THRESHOLD;
      const isMatch = nameMatch || emailMatch; // At least one strong signal

      const scores = {
        legalName: nameScore,
        email: emailScore,
        isNameMatch: nameMatch,
        isEmailMatch: emailMatch,
      };

      // 6. Store match results on the plaidItem doc
      await plaidItem.ref.update({
        identityMatch: scores,
        identityMatchAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Also flag on user doc for quick access
      await db.collection("users").doc(uid).update({
        identityVerified: isMatch,
        identityMatchScores: scores,
      });

      console.log(
        `[Tithe] Identity match for user ${uid}: name=${nameScore}, email=${emailScore}, isMatch=${isMatch}`
      );

      return { success: true, scores, isMatch };
    } catch (error) {
      console.error(`[Tithe] verifyAccountOwnership error for user ${uid}:`, error.message);

      // In sandbox, identity/match may not be available — don't fail hard
      if (process.env.PLAID_ENV === "sandbox") {
        console.warn("[Tithe] Identity match unavailable in sandbox — skipping");
        return { success: true, scores: null, isMatch: null, sandbox: true };
      }

      return { success: false, error: "requestFailed" };
    }
  }
);

/**
 * Create a Plaid Link token in "update mode" for re-authenticating a stale bank connection.
 * Called when ITEM_LOGIN_REQUIRED error is received (bank revoked access, password changed, etc.).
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

      // Create link token in update mode — user re-authenticates with their bank
      const tokenRequest = {
        user: { client_user_id: userId },
        client_name: "Tithe",
        country_codes: ["US"],
        language: "en",
        access_token: accessToken,
      };

      if (process.env.PLAID_REDIRECT_URI) {
        tokenRequest.redirect_uri = process.env.PLAID_REDIRECT_URI;
      }

      const response = await plaidClient.linkTokenCreate(tokenRequest);
      return { linkToken: response.data.link_token };
    } catch (error) {
      console.error("[Tithe] createRelinkToken error:", error.message);
      throw new Error("Failed to create relink token");
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// Dwolla Me-to-Me Transfer Cloud Functions
// ─────────────────────────────────────────────────────────────────────────────

/**
 * createDwollaCustomer — Creates (or upgrades) the user's Dwolla Customer.
 *
 * SCOPED KYC: the customer TYPE depends on which consequence method the user
 * needs, signalled by whether KYC fields are supplied:
 *   - KYC present (address/DOB/SSN-last4) → VERIFIED personal customer. REQUIRED
 *     for me-to-me ACH (the savings/.future consequence). Unverified customers
 *     hit "Restricted: Account or customer restricted" on me-to-me transfers.
 *   - KYC absent → UNVERIFIED customer. Legacy fallback branch only — NOT a
 *     charity mechanism. Charity (.cause) rides Every.org exclusively and never
 *     touches Dwolla (see Tithe/Services/DonationService.swift); no non-savings
 *     path calls this function (OnboardingState routes .cause past KYC entirely,
 *     and AuthService no longer creates customers at sign-up, 2026-07-06).
 * Upgrade: a user who later chooses savings re-calls with KYC and the existing
 * unverified customer is upgraded in place to verified.
 *
 * Backward compatible: the current app sends only name/email → unverified, same
 * as before, until the iOS KYC screen ships.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { firstName, lastName, email, address1?, city?, state?, postalCode?, dateOfBirth?, ssn? }
 * Response: { success, customerUrl?, status?, verified?, error? }
 */
exports.createDwollaCustomer = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    if (!(await isSavingsEnabled())) {
      throw new HttpsError("failed-precondition", "The savings path is not currently available");
    }

    const uid = request.auth.uid;
    const {
      firstName, lastName,
      address1, city, state, postalCode, dateOfBirth, ssn,
    } = request.data;

    // Email comes from the VERIFIED auth token, never from the payload.
    //
    // It used to be destructured from request.data and passed straight into the
    // Dwolla customer lookup below. On a "Duplicate" error that lookup finds the
    // customer owning THAT email — so submitting a victim's address made the
    // function POST the caller's KYC body (name, address, DOB, SSN) onto the
    // victim's Dwolla Customer, then persist the victim's customer URL onto the
    // caller's own user doc. An authenticated identity-overwrite of a stranger's
    // verified banking identity (audit 2026-08-06, P0-6).
    const email = request.auth.token?.email;

    if (!firstName || !lastName) {
      throw new Error("firstName and lastName are required");
    }
    if (!email) {
      throw new HttpsError(
        "failed-precondition",
        "A verified email address is required. Sign in with an email-backed account.",
      );
    }

    const hasKyc = !!(address1 && city && state && postalCode && dateOfBirth && ssn);
    const ip = request.rawRequest?.ip || "127.0.0.1";
    const verifiedBody = {
      firstName, lastName, email, type: "personal",
      address1, city, state, postalCode, dateOfBirth, ssn, ipAddress: ip,
    };
    const unverifiedBody = { firstName, lastName, email, type: "unverified", ipAddress: ip };

    const readStatus = async (url) => {
      try { const c = await dwollaClient.get(url); return { status: c.body.status, type: c.body.type }; }
      catch { return { status: null, type: null }; }
    };
    const persist = (url, status, type) =>
      db.collection("users").doc(uid).set(
        { dwollaCustomerUrl: url, dwollaCustomerStatus: status || null, dwollaCustomerType: type || null },
        { merge: true }
      );

    try {
      // Existing customer?
      const userDoc = await db.collection("users").doc(uid).get();
      const existingUrl = userDoc.exists ? userDoc.data().dwollaCustomerUrl : null;
      if (existingUrl) {
        const cur = await readStatus(existingUrl);
        // Upgrade unverified → verified when KYC is now supplied.
        if (hasKyc && cur.type !== "personal") {
          await dwollaClient.post(existingUrl, verifiedBody);
          const after = await readStatus(existingUrl);
          await persist(existingUrl, after.status, after.type);
          console.log(`[Tithe] Dwolla customer upgraded to verified for ${uid} (status=${after.status})`);
          return { success: true, customerUrl: existingUrl, status: after.status, verified: after.status === "verified" };
        }
        await persist(existingUrl, cur.status, cur.type);
        return { success: true, customerUrl: existingUrl, status: cur.status, verified: cur.status === "verified" };
      }

      // Create new customer — verified if KYC supplied, else unverified.
      const resp = await dwollaClient.post("customers", hasKyc ? verifiedBody : unverifiedBody);
      const customerUrl = resp.headers.get("Location");
      const { status, type } = await readStatus(customerUrl);
      await persist(customerUrl, status, type);

      console.log(`[Tithe] Dwolla ${hasKyc ? "verified" : "unverified"} customer created for ${uid}: ${customerUrl} (status=${status})`);
      return { success: true, customerUrl, status, verified: status === "verified" };
    } catch (error) {
      console.error("[Tithe] createDwollaCustomer error:", error.message);

      // Handle duplicate customer (Dwolla returns 400 with existing email)
      if (error.body && error.body._embedded && error.body._embedded.errors) {
        const dupError = error.body._embedded.errors.find((e) => e.code === "Duplicate");
        if (dupError) {
          try {
            const searchResponse = await dwollaClient.get("customers", { email: email });
            const customers = searchResponse.body._embedded.customers;
            if (customers.length > 0) {
              const existing = customers[0];
              const existingUrl = existing._links.self.href;
              if (hasKyc && existing.type !== "personal") {
                try { await dwollaClient.post(existingUrl, verifiedBody); }
                catch (upErr) { console.error("[Tithe] upgrade-on-duplicate error:", upErr.message); }
              }
              const { status, type } = await readStatus(existingUrl);
              await persist(existingUrl, status, type);
              return { success: true, customerUrl: existingUrl, status, verified: status === "verified" };
            }
          } catch (searchErr) {
            console.error("[Tithe] Dwolla customer search error:", searchErr.message);
          }
        }
      }

      return { success: false, error: "requestFailed" };
    }
  }
);

/**
 * createDwollaFundingSource — Creates a Dwolla funding source from a linked Plaid account.
 *
 * Uses Plaid's processor token API to generate a Dwolla-specific token,
 * then creates a funding source on the user's Dwolla customer.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { purpose: "source" | "destination", accountName?: string }
 * Response: { success: boolean, fundingSourceUrl?: string }
 */
exports.createDwollaFundingSource = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const { purpose, accountName } = request.data;

    // Same kill-switch gate as createDwollaCustomer/initiateDwollaTransfer —
    // funding-source creation is savings-path-only and was the one Dwolla
    // callable left ungated (2026-07 payments R7).
    if (!(await isSavingsEnabled())) {
      throw new HttpsError("failed-precondition", "The savings path is not currently available");
    }

    if (!purpose || !["source", "destination"].includes(purpose)) {
      throw new Error("purpose must be 'source' or 'destination'");
    }

    try {
      // 1. Get Dwolla customer URL
      const userDoc = await db.collection("users").doc(uid).get();
      if (!userDoc.exists || !userDoc.data().dwollaCustomerUrl) {
        return { success: false, error: "dwollaCustomerNotFound" };
      }
      const customerUrl = userDoc.data().dwollaCustomerUrl;

      // 2. Find the Plaid item for this purpose (newest — see newestPlaidItem)
      const itemsSnap = await db
        .collection("users")
        .doc(uid)
        .collection("plaidItems")
        .where("purpose", "==", purpose)
        .get();

      const plaidItem = newestPlaidItem(itemsSnap);
      if (!plaidItem) {
        return { success: false, error: "plaidItemNotFound" };
      }
      const accessToken = plaidItem.data().accessToken;
      const accountId = plaidItem.data().accountId;

      // 3. Create Plaid processor token for Dwolla
      let processorToken;
      try {
        const processorResponse = await plaidClient.processorTokenCreate({
          access_token: accessToken,
          account_id: accountId,
          processor: "dwolla",
        });
        processorToken = processorResponse.data.processor_token;
      } catch (processorError) {
        console.error("[Tithe] Plaid processor token error:", processorError.message);

        // In sandbox, processorTokenCreate may not work — use a mock token
        if (process.env.PLAID_ENV === "sandbox") {
          console.warn("[Tithe] Using sandbox mock processor token");
          processorToken = `processor-sandbox-mock-${Date.now()}`;
        } else {
          return { success: false, error: "processorTokenFailed" };
        }
      }

      // 4. Create Dwolla funding source using processor token
      let fundingSourceUrl;
      try {
        const fundingSourceResponse = await dwollaClient.post(
          `${customerUrl}/funding-sources`,
          {
            plaidToken: processorToken,
            name: accountName || (purpose === "source" ? "Checking Account" : "Savings Account"),
          }
        );
        fundingSourceUrl = fundingSourceResponse.headers.get("Location");
      } catch (dwollaError) {
        console.error("[Tithe] Dwolla funding source error:", dwollaError.message);

        // In sandbox, use mock funding source URL
        if (process.env.DWOLLA_ENV === "sandbox" && processorToken.startsWith("processor-sandbox-mock")) {
          fundingSourceUrl = `https://api-sandbox.dwolla.com/funding-sources/mock-${purpose}-${Date.now()}`;
          console.warn("[Tithe] Using sandbox mock funding source URL");
        } else {
          return { success: false, error: "requestFailed" };
        }
      }

      // 5. Store funding source URL on the Plaid item doc
      await plaidItem.ref.update({
        dwollaFundingSourceUrl: fundingSourceUrl,
      });

      // Also store on user doc for quick lookup
      const fieldName = purpose === "source" ? "dwollaSourceFundingUrl" : "dwollaDestFundingUrl";
      await db.collection("users").doc(uid).update({
        [fieldName]: fundingSourceUrl,
      });

      console.log(`[Tithe] Dwolla ${purpose} funding source created: ${fundingSourceUrl}`);
      return { success: true, fundingSourceUrl: fundingSourceUrl };
    } catch (error) {
      console.error("[Tithe] createDwollaFundingSource error:", error.message);
      return { success: false, error: "requestFailed" };
    }
  }
);

/**
 * initiateDwollaTransfer — Initiates a me-to-me ACH transfer via Dwolla.
 *
 * Transfers from the user's source (checking) funding source to their
 * destination (savings) funding source. This is the consequence execution
 * when a user breaks focus early with the .future tithe method.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { amount: number, sessionId?: string, authorizationText?: string }
 * Response: { success: boolean, transferId?: string, error?: string }
 */
exports.initiateDwollaTransfer = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    if (!(await isSavingsEnabled())) {
      throw new HttpsError("failed-precondition", "The savings path is not currently available");
    }

    const uid = request.auth.uid;
    const { amount, sessionId, authorizationText } = request.data;

    // Server-side amount bounds. The client slider caps at $100, but that limit
    // is client-only — without a server cap a forged callable request could
    // initiate an arbitrarily large ACH debit. Mirror the Screen9_Amount ceiling
    // here; raise MAX_TRANSFER_AMOUNT if the product max ever changes.
    const MAX_TRANSFER_AMOUNT = 100;
    // typeof + isFinite: NaN and non-number payloads previously slid past the
    // cap comparison (NaN > 100 is false) — Dwolla rejected them anyway, but
    // the gate belongs here (2026-07 payments R7).
    if (typeof amount !== "number" || !Number.isFinite(amount) || amount <= 0) {
      throw new HttpsError("invalid-argument", "A positive amount is required");
    }
    if (Number(amount) > MAX_TRANSFER_AMOUNT) {
      throw new HttpsError("invalid-argument", "Amount exceeds the maximum allowed");
    }

    // sessionId is REQUIRED (2026-07 payments review F5, founder-approved
    // 2026-07-06). Both real client paths always send it (fresh consequence =
    // session UUID; settlement = "settle-<recordId>"), so a missing or
    // placeholder value indicates a forged or buggy caller. Requiring it
    // guarantees the Dwolla Idempotency-Key below is always session-scoped —
    // the old fallback key (uid+amount, despite its comment claiming a time
    // bucket) could silently dedupe two DISTINCT same-amount transfers.
    if (!sessionId || typeof sessionId !== "string" || sessionId === "unknown") {
      throw new HttpsError("invalid-argument", "A session identifier is required");
    }

    // R3 (2026-07 adversarial review, founder-approved): never execute an ACH
    // debit without stored authorization evidence. Both real clients always
    // send the accepted POA text; an empty value indicates a forged caller.
    if (!authorizationText || typeof authorizationText !== "string" || !authorizationText.trim()) {
      throw new HttpsError("invalid-argument", "Debit authorization text is required");
    }

    // Duplicate-session short-circuit (2026-07 payments review, task #1;
    // founder-approved 2026-07-06). If a transfer record for this sessionId
    // already exists in a live state, a previous call already succeeded at
    // Dwolla and the client lost the response — return the existing transfer
    // instead of POSTing again. Belt-and-suspenders with the Dwolla
    // Idempotency-Key, which covers the same case only within Dwolla's
    // key-validity window; this check never expires. Placed BEFORE the
    // velocity checks so a replay consumes no slot.
    // Status guard: only "pending"/"processed" short-circuit. A terminally
    // failed/cancelled transfer must NOT be replayed — the client retries
    // with a fresh key ("settle-<recordId>") and a genuinely new transfer
    // runs. Fails OPEN on query error: the Idempotency-Key still backstops
    // within its window, and blocking a legitimate consequence on an infra
    // hiccup is the wrong trade (same posture as the checks below).
    let priorTerminalCount = 0;
    try {
      const existingSnap = await db
        .collection("users").doc(uid)
        .collection("transfers")
        .where("sessionId", "==", sessionId)
        .limit(10)
        .get();
      const live = existingSnap.docs.find((d) => {
        const st = d.data().status;
        return st === "pending" || st === "processed";
      });
      if (live) {
        console.log(`[Tithe] Duplicate sessionId ${sessionId} — returning existing transfer ${live.id} (${live.data().status}), no new POST`);
        return { success: true, transferId: live.id };
      }
      // R2 (2026-07 adversarial reviews — both independent passes converged
      // here; founder-approved): a retry after a TERMINAL rail failure must
      // not reuse the bare idempotency key. Within Dwolla's key-validity
      // window a bare key replays the DEAD transfer instead of creating a
      // new one — either flapping settled/owed, or worse, clearing an
      // obligation while no money moves. Count terminal attempts for this
      // session and salt the key below. Server-side, so old clients that
      // resend a stable settle key are covered too.
      priorTerminalCount = existingSnap.docs.filter((d) => {
        const st = d.data().status;
        return st === "failed" || st === "cancelled";
      }).length;
      if (priorTerminalCount > 0) {
        console.log(`[Tithe] sessionId ${sessionId} has ${priorTerminalCount} terminal transfer(s) — salting the idempotency key (R2)`);
      }
    } catch (dedupeError) {
      console.error("[Tithe] Duplicate-session check failed (failing open):", dedupeError.message);
    }

    // Per-user velocity limit (2026-07 audit, Decision #2). The per-call cap
    // and per-session idempotency key stop duplicates, but nothing stopped
    // many rapid transfers with distinct sessionIds. Me-to-me limits direct
    // fraud exposure, but a runaway or instrumented client could still hammer
    // the rail, drain checking faster than any product behavior intends, and
    // rack up NSF fees. Rolling 1-hour window over the audit-trail records.
    // Realistic ceiling: a few sessions + a few settles per hour; 10 is
    // generous for humans and hostile to scripts.
    const MAX_TRANSFERS_PER_HOUR = 10;
    try {
      const oneHourAgo = admin.firestore.Timestamp.fromMillis(Date.now() - 60 * 60 * 1000);
      const recentCount = await db
        .collection("users").doc(uid)
        .collection("transfers")
        .where("createdAt", ">", oneHourAgo)
        .count()
        .get();
      if (recentCount.data().count >= MAX_TRANSFERS_PER_HOUR) {
        console.warn(`[Tithe] Velocity limit: ${uid} attempted transfer #${recentCount.data().count + 1} within an hour`);
        throw new HttpsError("resource-exhausted", "Too many transfers in the last hour. Please try again later.");
      }
    } catch (velocityError) {
      // Re-throw the limit itself; anything else (a count-query hiccup) fails
      // OPEN — consistent with the balance check above: an infra failure must
      // not block a legitimate consequence, and the per-call amount cap still
      // bounds worst-case exposure.
      if (velocityError instanceof HttpsError) throw velocityError;
      console.error("[Tithe] Velocity check failed (failing open):", velocityError.message);
    }

    // Transactional slot reservation (2026-07 payments review F1, founder-
    // approved 2026-07-06). The rolling count above reads committed transfer
    // records, which are written only AFTER Dwolla succeeds — so N parallel
    // calls could all pass it before any record lands. This counter is
    // incremented inside a transaction BEFORE the Dwolla POST; concurrent
    // transactions on the same counter serialize, closing the parallel window.
    // Fixed clock-hour buckets (a boundary burst can span two buckets; the
    // rolling check above still bounds the serial case). Fails OPEN on infra
    // error, same rationale as above. The slot is released at every exit where
    // the transfer did NOT happen; release itself fails conservative — a
    // leaked slot only tightens the limit until the next hour bucket, and
    // capacity is never minted on error. Client access to the counter doc is
    // denied in firestore.rules (users/{uid}/counters).
    const velocityRef = db
      .collection("users").doc(uid)
      .collection("counters").doc("transferVelocity");
    const hourBucket = Math.floor(Date.now() / (60 * 60 * 1000));
    let slotReserved = false;
    try {
      await db.runTransaction(async (tx) => {
        const snap = await tx.get(velocityRef);
        const data = snap.exists ? snap.data() : {};
        const count = data.bucket === hourBucket ? (data.count || 0) : 0;
        if (count >= MAX_TRANSFERS_PER_HOUR) {
          throw new HttpsError("resource-exhausted", "Too many transfers in the last hour. Please try again later.");
        }
        tx.set(velocityRef, {
          bucket: hourBucket,
          count: count + 1,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      });
      slotReserved = true;
    } catch (reservationError) {
      if (reservationError instanceof HttpsError) throw reservationError;
      console.error("[Tithe] Velocity reservation failed (failing open):", reservationError.message);
    }

    // Releases the reserved slot when the transfer did NOT happen. No-op if
    // no slot was reserved or the hour bucket has already rolled over.
    const releaseVelocitySlot = async () => {
      if (!slotReserved) return;
      try {
        await db.runTransaction(async (tx) => {
          const snap = await tx.get(velocityRef);
          if (!snap.exists) return;
          const data = snap.data();
          if (data.bucket !== hourBucket) return;
          tx.set(velocityRef, {
            bucket: data.bucket,
            count: Math.max(0, (data.count || 0) - 1),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        });
      } catch (releaseError) {
        console.warn("[Tithe] Velocity slot release failed (leaking slot, conservative):", releaseError.message);
      }
    };

    try {
      // 1. Load funding source URLs from user doc
      const userDoc = await db.collection("users").doc(uid).get();
      if (!userDoc.exists) {
        await releaseVelocitySlot();
        return { success: false, error: "userNotFound" };
      }

      const userData = userDoc.data();
      const sourceUrl = userData.dwollaSourceFundingUrl;
      const destUrl = userData.dwollaDestFundingUrl;

      if (!sourceUrl || !destUrl) {
        await releaseVelocitySlot();
        return {
          success: false,
          error: "fundingSourcesNotLinked",
        };
      }

      // 2. Balance check — verify source account has sufficient funds
      //    Uses Plaid's /accounts/balance/get via the stored access token.
      //    Skipped in sandbox with mock funding sources.
      const isMock = process.env.DWOLLA_ENV === "sandbox" &&
        (sourceUrl.includes("mock-source") || destUrl.includes("mock-dest"));

      if (!isMock) {
        try {
          // Find the source Plaid item (newest — see newestPlaidItem)
          const sourceItemSnap = await db
            .collection("users").doc(uid)
            .collection("plaidItems")
            .where("purpose", "==", "source")
            .get();

          const sourceItem = newestPlaidItem(sourceItemSnap);
          if (sourceItem) {
            const sourceAccessToken = sourceItem.data().accessToken;
            const balanceResponse = await plaidClient.accountsBalanceGet({
              access_token: sourceAccessToken,
            });

            // Find the checking account and check available balance
            const accounts = balanceResponse.data.accounts || [];
            const checkingAccount = accounts.find(
              (a) => a.type === "depository" && a.subtype === "checking"
            ) || accounts[0];

            if (checkingAccount) {
              // Prefer available_balance (includes pending txns); fall back to current
              const available = checkingAccount.balances.available
                ?? checkingAccount.balances.current;

              if (available !== null && available < Number(amount)) {
                console.warn(
                  `[Tithe] Insufficient balance for user ${uid}: available=$${available}, requested=$${amount}`
                );
                await releaseVelocitySlot();
                return {
                  success: false,
                  error: "insufficientFunds",
                  available: available,
                };
              }
              console.log(`[Tithe] Balance check passed: available=$${available}, requested=$${amount}`);
            }
          }
        } catch (balanceError) {
          // Log but don't block — balance check failure shouldn't prevent a transfer.
          // The transfer may still succeed, or Dwolla/bank will catch it.
          console.warn(`[Tithe] Balance check failed (non-blocking): ${balanceError.message}`);
        }
      }

      // 3. Initiate Dwolla transfer.
      //    Idempotency-Key prevents a duplicate ACH transfer if this callable is
      //    retried (network blip, client retry, a double-tap that slips the
      //    client-side dedup guard). The key is stable per logical transfer:
      //    one session produces at most one transfer, and the client sends the
      //    same sessionId on every retry (fresh consequence = session UUID;
      //    settlement = "settle-<recordId>"). Dwolla treats a repeat POST with
      //    the same key as the same transfer instead of creating a new one.
      //    sessionId is validated as required above (F5) — the key is always
      //    session-scoped; the old uid+amount fallback (which could silently
      //    dedupe two distinct same-amount transfers) is gone.
      let transferUrl;
      // R2: salt with the count of prior terminal attempts so a genuine
      // retry creates a genuinely new transfer (see dedupe block above).
      const idempotencyKey = priorTerminalCount > 0
        ? `tithe-transfer-${uid}-${sessionId}-r${priorTerminalCount}`
        : `tithe-transfer-${uid}-${sessionId}`;
      const transferBody = {
        _links: {
          source: { href: sourceUrl },
          destination: { href: destUrl },
        },
        amount: {
          currency: "USD",
          value: Number(amount).toFixed(2),
        },
        // NOTE: no `metadata` — Dwolla rejects it for this transfer type
        // ("Metadata not supported for this type of transfer"). sessionId is
        // persisted on the Firestore transfer record below instead.
      };
      try {
        const transferResponse = await dwollaClient.post(
          "transfers",
          {
            ...transferBody,
            // R1 (2026-07 adversarial review, founder-approved; verified
            // against Dwolla docs 2026-07-06: documented optional top-level
            // param, UUID recommended, no PII, searchable via List and Search
            // Transfers, echoed into transfer webhooks). Lets a later
            // reconciliation query Dwolla by logical transfer identity when a
            // POST outcome was ambiguous and no Firestore record exists.
            // Deliberately stable across R2-salted retries. The metadata
            // precedent above is why the fail-safe below exists.
            correlationId: String(sessionId).slice(0, 255),
          },
          { "Idempotency-Key": idempotencyKey }
        );
        transferUrl = transferResponse.headers.get("Location");
      } catch (dwollaError) {
        console.error("[Tithe] Dwolla transfer error:", dwollaError.message);

        // R1 fail-safe: if THIS transfer type rejects correlationId the way
        // it rejects `metadata`, retry once WITHOUT it under the SAME
        // Idempotency-Key — a validation rejection creates no transfer, and
        // the key keeps the retry safe even if that assumption is ever wrong.
        if (String(dwollaError.message || "").toLowerCase().includes("correlationid")) {
          try {
            const plainResponse = await dwollaClient.post(
              "transfers", transferBody, { "Idempotency-Key": idempotencyKey }
            );
            transferUrl = plainResponse.headers.get("Location");
            console.warn("[Tithe] correlationId rejected for this transfer type — succeeded without it (R1 fail-safe); revisit R1 for this rail.");
          } catch (retryError) {
            console.error("[Tithe] Dwolla transfer retry (no correlationId) error:", retryError.message);
          }
        }

        // Only fall back / fail when NO transfer was created above — the
        // R1 retry may have set transferUrl, and releasing the slot or
        // returning failure past a created transfer is exactly the
        // capacity-minting / dropped-debit hole the 2026-07 reviews closed.
        if (!transferUrl) {
          // In sandbox with mock funding sources, generate a mock transfer
          if (
            process.env.DWOLLA_ENV === "sandbox" &&
            (sourceUrl.includes("mock-source") || destUrl.includes("mock-dest"))
          ) {
            transferUrl = `https://api-sandbox.dwolla.com/transfers/mock-${Date.now()}`;
            console.warn("[Tithe] Using sandbox mock transfer URL");
          } else {
            // Dwolla did NOT create a transfer — hand the velocity slot back.
            await releaseVelocitySlot();
            return { success: false, error: "requestFailed" };
          }
        }
      }

      // A 2xx Dwolla response with no Location header — or any path that leaves
      // transferUrl unset — must NOT fall through to the outer catch, where
      // releaseVelocitySlot() would hand capacity back for a transfer Dwolla
      // already created (the "capacity minted on error" hole, 2026-07 review).
      // Treat as success-with-unknown-id: the client's response-loss path
      // (.owed, reconciled by polling) already handles a null transferId, and
      // the velocity slot correctly stays consumed because the transfer happened.
      if (!transferUrl) {
        console.error("[Tithe] Dwolla POST returned no transfer Location — success with unknown id; slot NOT released, reconcile via polling.");
        return { success: true, transferId: null };
      }

      // Extract transfer ID from URL
      const transferId = transferUrl.split("/").pop();

      // 4. Write Firestore transfer record for audit trail.
      //    create(), not set() (2026-07 F6): an idempotent retry reaches here
      //    with the SAME transferId after Dwolla dedupes — a plain set() would
      //    regress a webhook-delivered terminal status back to "pending" and
      //    refresh createdAt. create() fails on the existing doc and we leave
      //    it exactly as the webhook/poll left it.
      //    Own try/catch (2026-07 F2): Dwolla has ALREADY succeeded — a
      //    Firestore write failure must not convert a real transfer into a
      //    reported failure. Log loudly and continue; the webhook (via
      //    transferLookup below) or client polling reconciles the record.
      try {
        await db
          .collection("users")
          .doc(uid)
          .collection("transfers")
          .doc(transferId)
          .create({
            sessionId: sessionId,
            amount: Number(amount),
            status: "pending",
            type: "dwolla_me_to_me",
            dwollaTransferUrl: transferUrl,
            sourceUrl: sourceUrl,
            destUrl: destUrl,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            authorizationText: authorizationText || "",
            userId: uid,
          });
      } catch (auditError) {
        if (auditError.code === 6 /* ALREADY_EXISTS */) {
          // Dwolla deduped this call onto an existing transfer (a retry that
          // raced ahead of the original's record write, before the dedup check
          // above could see it). No NEW money moved for this call, so hand its
          // reserved slot back — otherwise one logical transfer permanently
          // consumes two velocity slots (2026-07 review, F1 accuracy).
          console.log(`[Tithe] transfer record ${transferId} already exists (idempotent retry) — leaving it untouched, releasing this call's velocity slot`);
          await releaseVelocitySlot();
        } else {
          console.error(`[Tithe] transfer audit write FAILED for ${transferId} — the Dwolla transfer DID succeed; reconcile via webhook/polling:`, auditError.message);
        }
      }

      // 5. Top-level lookup so the Dwolla webhook (which only knows the
      //    transfer id) can find the owning user without a collection-group
      //    query. Own try/catch and fail-open: the Dwolla transfer has
      //    ALREADY succeeded by this point — a lookup-write hiccup must not
      //    convert a real transfer into a reported failure. Worst case the
      //    webhook logs "no lookup" and the existing client polling covers it.
      try {
        await db.collection("transferLookup").doc(transferId).set({
          userId: uid,
          // sessionId restores dedupability when the webhook has to heal a
          // ghost transfer record (2026-07 payments R3): without it, a healed
          // doc can't be found by the session-scoped duplicate check.
          sessionId: sessionId,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      } catch (lookupError) {
        console.error(`[Tithe] transferLookup write failed for ${transferId} (webhook will fall back to polling):`, lookupError.message);
      }

      console.log(`[Tithe] Dwolla transfer initiated: ${transferId} — $${Number(amount).toFixed(2)}`);
      return { success: true, transferId: transferId };
    } catch (error) {
      console.error("[Tithe] initiateDwollaTransfer error:", error.message);
      // Reaching here means the flow failed before or at the Dwolla POST
      // (post-POST failures are contained by F2/lookup try/catches above) —
      // hand the velocity slot back.
      await releaseVelocitySlot();
      return { success: false, error: "requestFailed" };
    }
  }
);

/**
 * getDwollaTransferStatus — Check the status of a Dwolla transfer.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { transferId: string }
 * Response: { success: boolean, status?: string, error?: string }
 *
 * Dwolla transfer statuses:
 *   pending → processed (success) or failed/cancelled
 */
exports.getDwollaTransferStatus = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const { transferId } = request.data;

    if (!transferId) {
      throw new Error("transferId is required");
    }

    try {
      // 1. Load transfer record from Firestore (verify ownership)
      const transferDoc = await db
        .collection("users")
        .doc(uid)
        .collection("transfers")
        .doc(transferId)
        .get();

      if (!transferDoc.exists) {
        return { success: false, error: "transferNotFound" };
      }

      const transferData = transferDoc.data();
      const transferUrl = transferData.dwollaTransferUrl;

      // If no Dwolla URL (legacy Plaid-only transfer), return stored status
      if (!transferUrl) {
        return { success: true, status: transferData.status || "unknown" };
      }

      // 2. Query Dwolla for current status
      let dwollaStatus;
      try {
        const statusResponse = await dwollaClient.get(transferUrl);
        dwollaStatus = statusResponse.body.status;
      } catch (dwollaError) {
        console.error("[Tithe] Dwolla status check error:", dwollaError.message);

        // In sandbox with mock transfers, return simulated status
        if (transferUrl.includes("mock-")) {
          dwollaStatus = "processed";
          console.warn("[Tithe] Using sandbox mock transfer status");
        } else {
          return { success: false, error: "requestFailed" };
        }
      }

      // 3. Update Firestore if status changed — but never let a slow poll
      // regress a webhook-delivered terminal status (2026-07 payments R5):
      // a poll that read "pending" before the webhook landed must not
      // overwrite "failed"/"processed" afterward.
      const TERMINAL_STATUSES = ["processed", "failed", "cancelled"];
      const storedIsTerminal = TERMINAL_STATUSES.includes(transferData.status);
      const incomingIsTerminal = TERMINAL_STATUSES.includes(dwollaStatus);
      if (storedIsTerminal && !incomingIsTerminal) {
        return { success: true, status: transferData.status };
      }
      if (dwollaStatus !== transferData.status) {
        await transferDoc.ref.update({
          status: dwollaStatus,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      return { success: true, status: dwollaStatus };
    } catch (error) {
      console.error("[Tithe] getDwollaTransferStatus error:", error.message);
      return { success: false, error: "requestFailed" };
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
 */
exports.onConsequenceRecord = onDocumentCreated(
  { document: "users/{uid}/consequences/{consequenceId}", region: "us-central1" },
  async (event) => {
    const data = event.data.data();
    if (!data) return;

    const uid = event.params.uid;
    const consequenceId = event.params.consequenceId;

    const rawAmount = Number(data.amount);
    const amount = (Number.isFinite(rawAmount) && rawAmount > 0) ? rawAmount : null;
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

    // Generate 12-char alphanumeric token
    const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    let token = "";
    for (let i = 0; i < 12; i++) {
      token += chars.charAt(Math.floor(Math.random() * chars.length));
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
 * Used for Dwolla ToS acceptance (Screen9A) and ACH debit authorization (Screen9B).
 * Data: { type: "dwolla_tos" | "ach_authorization", version?: string, text?: string }
 */
exports.recordConsent = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const { type, version, text } = request.data || {};

    if (type !== "dwolla_tos" && type !== "ach_authorization") {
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
 * revokeBankAuthorization — full ACH revocation (Nacha: the user can stop debits).
 *
 * Removes the user's Dwolla funding sources (POST removed:true) so no further debit
 * can resolve, clears the stored funding URLs, and writes an auditable revocation
 * record. The verified Customer is left intact so the user can re-link later. Does
 * NOT touch already-owed obligations — revocation stops FUTURE debits only.
 */
exports.revokeBankAuthorization = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign-in required");
    }

    const uid = request.auth.uid;
    const userRef = db.collection("users").doc(uid);
    const userDoc = await userRef.get();
    const data = userDoc.exists ? userDoc.data() : {};

    // Remove funding sources at Dwolla — best-effort per source.
    for (const field of ["dwollaSourceFundingUrl", "dwollaDestFundingUrl"]) {
      const url = data[field];
      if (url) {
        try {
          await dwollaClient.post(url, { removed: true });
        } catch (err) {
          console.warn(`[revokeBankAuthorization] remove ${field} failed:`, err.message);
        }
      }
    }

    // Clear the stored funding URLs so no transfer path can resolve them.
    await userRef.set(
      {
        dwollaSourceFundingUrl: admin.firestore.FieldValue.delete(),
        dwollaDestFundingUrl: admin.firestore.FieldValue.delete(),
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

    return { success: true };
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

    // 2. Deactivate Dwolla customer if exists
    try {
      const userDocForDwolla = await userRef.get();
      const dwollaCustomerUrl = userDocForDwolla.exists ? userDocForDwolla.data().dwollaCustomerUrl : null;
      if (dwollaCustomerUrl) {
        try {
          await dwollaClient.post(dwollaCustomerUrl, { status: "deactivated" });
          console.log(`[deleteAccount] Dwolla customer deactivated: ${dwollaCustomerUrl}`);
        } catch (dwollaErr) {
          console.warn(`[deleteAccount] Dwolla deactivation failed:`, dwollaErr.message);
        }
      }
    } catch (err) {
      console.warn("[deleteAccount] Error checking Dwolla customer:", err.message);
    }

    // 3. Delete all Firestore subcollections.
    // "integrations" included (counsel Q2, fixed 2026-07-06): it holds the Google
    // Calendar OAuth refresh token, which the drafted privacy policy promises is
    // deleted on account deletion — previously it survived the purge.
    const subcollections = [
      "plaidItems", "transfers", "sessionEvents", "connections",
      "consequences", "consents", "integrations", "counters",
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

    // Handle ITEM and AUTH webhooks — ignore others gracefully
    if (webhook_type !== "ITEM" && webhook_type !== "AUTH") {
      console.log(`[plaidWebhook] Ignoring webhook_type: ${webhook_type}`);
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

/**
 * dwollaWebhook — ACH transfer status push (2026-07 audit, Decision #1).
 *
 * Without this, transfer failures/returns/cancellations surface only when a
 * user foregrounds the app and the client polls getDwollaTransferStatus — a
 * failed ACH could sit "pending" in Firestore indefinitely. This makes the
 * server-side audit trail authoritative the moment Dwolla knows the outcome.
 *
 * Authenticity: Dwolla signs every webhook with HMAC-SHA256 over the raw
 * request body using the subscription's secret, sent hex-encoded in the
 * X-Request-Signature-SHA-256 header. Verification fails closed (401), and
 * an unset DWOLLA_WEBHOOK_SECRET rejects everything rather than accepting
 * anything.
 *
 * ONE-TIME SETUP (founder):
 *   1. Generate a secret:            openssl rand -hex 32
 *   2. Add to functions/.env:        DWOLLA_WEBHOOK_SECRET=<value>
 *   3. Deploy:                       cd backend && firebase deploy --only functions,firestore:rules
 *   4. Create the Dwolla webhook subscription pointing at the deployed URL
 *      (https://us-central1-{PROJECT}.cloudfunctions.net/dwollaWebhook) with
 *      the SAME secret — Dwolla dashboard → Webhooks, or:
 *        POST /webhook-subscriptions { "url": "<fn url>", "secret": "<value>" }
 *   Sandbox and production need separate subscriptions (separate dashboards).
 */
const DWOLLA_STATUS_BY_TOPIC_SUFFIX = [
  ["_completed", "processed"],   // matches the Dwolla API status vocabulary
  ["_failed", "failed"],         // the iOS reconciliation already handles
  ["_cancelled", "cancelled"],   // ("processed" / "failed" / "cancelled")
];

function dwollaStatusForTopic(topic) {
  if (typeof topic !== "string" || !topic.includes("transfer")) return null;
  const match = DWOLLA_STATUS_BY_TOPIC_SUFFIX.find(([suffix]) => topic.endsWith(suffix));
  return match ? match[1] : null;
}

function verifyDwollaWebhook(req) {
  const secret = process.env.DWOLLA_WEBHOOK_SECRET;
  if (!secret) {
    console.error("[dwollaWebhook] DWOLLA_WEBHOOK_SECRET not configured — rejecting all requests");
    return false;
  }
  const signature = req.headers["x-request-signature-sha-256"];
  if (!signature || !req.rawBody) return false;
  try {
    const computed = crypto
      .createHmac("sha256", secret)
      .update(req.rawBody)
      .digest("hex");
    return crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(computed));
  } catch (e) {
    // Length mismatch in timingSafeEqual, malformed header, etc. — fail closed.
    console.error("[dwollaWebhook] verification error:", e.message);
    return false;
  }
}

exports.dwollaWebhook = onRequest(
  { region: "us-central1" },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).send("Method not allowed");
      return;
    }

    if (!verifyDwollaWebhook(req)) {
      console.warn("[dwollaWebhook] Rejected: invalid or missing X-Request-Signature-SHA-256");
      res.status(401).send("Invalid webhook signature");
      return;
    }

    const { topic, resourceId } = req.body || {};
    if (!topic || !resourceId) {
      res.status(400).send("Bad request");
      return;
    }

    const status = dwollaStatusForTopic(topic);
    if (!status) {
      // Not a transfer-status topic (customer created, funding source added,
      // etc.) — acknowledge so Dwolla doesn't retry; nothing to update.
      console.log(`[dwollaWebhook] Ignoring topic: ${topic}`);
      res.status(200).json({ received: true });
      return;
    }

    try {
      const lookup = await db.collection("transferLookup").doc(resourceId).get();
      if (!lookup.exists) {
        // Transfer predates the lookup table, or the lookup write failed at
        // initiate time. Acknowledge (a retry cannot help) — the existing
        // client polling path still reconciles this transfer.
        console.warn(`[dwollaWebhook] No lookup for transfer ${resourceId} (topic ${topic}) — client polling will reconcile`);
        res.status(200).json({ received: true });
        return;
      }

      const { userId, sessionId } = lookup.data();
      await db
        .collection("users").doc(userId)
        .collection("transfers").doc(resourceId)
        .set(
          {
            status: status,
            statusTopic: topic,
            statusSource: "webhook",
            // Keeps webhook-healed records dedupable by the session-scoped
            // duplicate check (2026-07 payments R3).
            sessionId: sessionId || null,
            statusUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true }
        );

      console.log(`[dwollaWebhook] Transfer ${resourceId} → ${status} (${topic})`);
      res.status(200).json({ received: true });
    } catch (err) {
      console.error("[dwollaWebhook] Error:", err.message);
      // 5xx so Dwolla retries — the update is idempotent (merge of the same
      // terminal status), so retries are safe.
      res.status(500).send("Internal error");
    }
  }
);
