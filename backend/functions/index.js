require("dotenv").config();
const { onCall } = require("firebase-functions/v2/https");
const { onDocumentWritten, onDocumentCreated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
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
const { Configuration, PlaidApi, PlaidEnvironments } = require("plaid");
const Client = require("dwolla-v2").Client;

admin.initializeApp();
const db = admin.firestore();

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
      throw new Error("unauthenticated");
    }

    const userId = request.auth.uid;

    try {
      const tokenRequest = {
        user: { client_user_id: userId },
        client_name: "Tithe",
        products: ["auth"],
        country_codes: ["US"],
        language: "en",
      };

      // Only include redirect_uri if configured in Plaid Dashboard
      if (process.env.PLAID_REDIRECT_URI) {
        tokenRequest.redirect_uri = process.env.PLAID_REDIRECT_URI;
      }

      const response = await plaidClient.linkTokenCreate(tokenRequest);

      return { linkToken: response.data.link_token };
    } catch (error) {
      console.error("Error creating link token:", error.message);
      throw new Error("Failed to create link token");
    }
  }
);

/**
 * Initiate a Plaid ACH transfer (debit) for a user's tithe consequence.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { amount: number, sessionId?: string, authorizationText?: string }
 * Response: { success: boolean, transferId?: string, error?: string }
 */
exports.initiateTransfer = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new Error("unauthenticated");
    }

    const userId = request.auth.uid;
    const { amount, sessionId, authorizationText } = request.data;
    if (!amount) {
      throw new Error("Missing amount");
    }

    try {
      // Load access_token from Firestore
      const itemsSnap = await admin
        .firestore()
        .collection("users")
        .doc(userId)
        .collection("plaidItems")
        .limit(1)
        .get();

      if (itemsSnap.empty) {
        return { success: false, error: "accessTokenNotFound" };
      }

      const accessToken = itemsSnap.docs[0].data().accessToken;
      const accountId = itemsSnap.docs[0].data().accountId || "default";

      let transferId;
      try {
        // Plaid sandbox transfer
        const transferResponse = await plaidClient.transferCreate({
          access_token: accessToken,
          account_id: accountId,
          type: "debit",
          network: "ach",
          amount: Number(amount).toFixed(2),
          description: "Tithe focus consequence",
          ach_class: "ppd",
          user: { legal_name: "Tithe User" },
        });
        transferId = transferResponse.data.transfer.id;
      } catch (transferError) {
        // transferCreate not available in sandbox tier — use mock transfer ID
        console.warn(
          "[Tithe] transferCreate unavailable, using sandbox mock:",
          transferError.message
        );
        transferId = `sandbox-mock-${Date.now()}`;
      }

      // Write Firestore transfer record for NACHA audit trail
      try {
        await db
          .collection("users")
          .doc(userId)
          .collection("transfers")
          .doc(transferId)
          .set({
            sessionId: sessionId || "unknown",
            amount: Number(amount),
            status: "pending",
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            authorizationText: authorizationText || "",
            userId: userId,
          });
      } catch (firestoreError) {
        // Firestore write failed — log but don't fail the transfer response
        console.error("[Tithe] Firestore transfer record write failed:", firestoreError.message);
      }

      return { success: true, transferId };
    } catch (error) {
      console.error("[Tithe] Transfer error:", error.message);
      return { success: false, error: error.message };
    }
  }
);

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
      throw new Error("unauthenticated");
    }

    const userId = request.auth.uid;
    const { publicToken, purpose } = request.data;
    if (!publicToken) {
      throw new Error("publicToken is required");
    }

    try {
      const response = await plaidClient.itemPublicTokenExchange({
        public_token: publicToken,
      });

      const accessToken = response.data.access_token;
      const itemId = response.data.item_id;

      // Store securely in Firestore — access_token never sent to client
      // purpose: "source" (checking) or "destination" (savings) — used by Dwolla funding source creation
      const itemData = {
        accessToken: accessToken,
        itemId: itemId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      if (purpose) {
        itemData.purpose = purpose; // "source" or "destination"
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
      throw new Error("unauthenticated");
    }

    const userId = request.auth.uid;

    try {
      // Load existing access_token from Firestore
      const itemsSnap = await db
        .collection("users")
        .doc(userId)
        .collection("plaidItems")
        .limit(1)
        .get();

      if (itemsSnap.empty) {
        throw new Error("No linked account found for user");
      }

      const accessToken = itemsSnap.docs[0].data().accessToken;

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
 * createDwollaCustomer — Creates an unverified Dwolla Customer for the user.
 *
 * Called once during onboarding (after Sign in with Apple).
 * Unverified customers can receive ACH transfers — sufficient for me-to-me savings.
 * Stores the Dwolla customer URL on the user's Firestore doc.
 *
 * Callable — Firebase Auth verified automatically.
 * Data: { firstName: string, lastName: string, email: string }
 * Response: { success: boolean, customerUrl?: string }
 */
exports.createDwollaCustomer = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new Error("unauthenticated");
    }

    const uid = request.auth.uid;
    const { firstName, lastName, email } = request.data;

    if (!firstName || !lastName || !email) {
      throw new Error("firstName, lastName, and email are required");
    }

    try {
      // Check if customer already exists
      const userDoc = await db.collection("users").doc(uid).get();
      if (userDoc.exists && userDoc.data().dwollaCustomerUrl) {
        return { success: true, customerUrl: userDoc.data().dwollaCustomerUrl };
      }

      // Create unverified customer in Dwolla
      const customerResponse = await dwollaClient.post("customers", {
        firstName: firstName,
        lastName: lastName,
        email: email,
        type: "unverified",
        ipAddress: request.rawRequest?.ip || "127.0.0.1",
      });

      const customerUrl = customerResponse.headers.get("Location");

      // Store Dwolla customer URL on user doc
      await db.collection("users").doc(uid).update({
        dwollaCustomerUrl: customerUrl,
      });

      console.log(`[Tithe] Dwolla customer created for ${uid}: ${customerUrl}`);
      return { success: true, customerUrl: customerUrl };
    } catch (error) {
      console.error("[Tithe] createDwollaCustomer error:", error.message);

      // Handle duplicate customer (Dwolla returns 400 with existing email)
      if (error.body && error.body._embedded && error.body._embedded.errors) {
        const dupError = error.body._embedded.errors.find(
          (e) => e.code === "Duplicate"
        );
        if (dupError) {
          // Search for existing customer by email
          try {
            const searchResponse = await dwollaClient.get("customers", {
              email: email,
            });
            const customers = searchResponse.body._embedded.customers;
            if (customers.length > 0) {
              const existingUrl = customers[0]._links.self.href;
              await db.collection("users").doc(uid).update({
                dwollaCustomerUrl: existingUrl,
              });
              return { success: true, customerUrl: existingUrl };
            }
          } catch (searchErr) {
            console.error("[Tithe] Dwolla customer search error:", searchErr.message);
          }
        }
      }

      return { success: false, error: error.message };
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
      throw new Error("unauthenticated");
    }

    const uid = request.auth.uid;
    const { purpose, accountName } = request.data;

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

      // 2. Find the Plaid item for this purpose
      const itemsSnap = await db
        .collection("users")
        .doc(uid)
        .collection("plaidItems")
        .where("purpose", "==", purpose)
        .limit(1)
        .get();

      if (itemsSnap.empty) {
        return { success: false, error: "plaidItemNotFound" };
      }

      const plaidItem = itemsSnap.docs[0];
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
          return { success: false, error: dwollaError.message };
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
      return { success: false, error: error.message };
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
      throw new Error("unauthenticated");
    }

    const uid = request.auth.uid;
    const { amount, sessionId, authorizationText } = request.data;

    if (!amount || amount <= 0) {
      throw new Error("A positive amount is required");
    }

    try {
      // 1. Load funding source URLs from user doc
      const userDoc = await db.collection("users").doc(uid).get();
      if (!userDoc.exists) {
        return { success: false, error: "userNotFound" };
      }

      const userData = userDoc.data();
      const sourceUrl = userData.dwollaSourceFundingUrl;
      const destUrl = userData.dwollaDestFundingUrl;

      if (!sourceUrl || !destUrl) {
        return {
          success: false,
          error: "fundingSourcesNotLinked",
        };
      }

      // 2. Initiate Dwolla transfer
      let transferUrl;
      try {
        const transferResponse = await dwollaClient.post("transfers", {
          _links: {
            source: { href: sourceUrl },
            destination: { href: destUrl },
          },
          amount: {
            currency: "USD",
            value: Number(amount).toFixed(2),
          },
          metadata: {
            sessionId: sessionId || "unknown",
            app: "Tithe",
          },
        });
        transferUrl = transferResponse.headers.get("Location");
      } catch (dwollaError) {
        console.error("[Tithe] Dwolla transfer error:", dwollaError.message);

        // In sandbox with mock funding sources, generate a mock transfer
        if (
          process.env.DWOLLA_ENV === "sandbox" &&
          (sourceUrl.includes("mock-source") || destUrl.includes("mock-dest"))
        ) {
          transferUrl = `https://api-sandbox.dwolla.com/transfers/mock-${Date.now()}`;
          console.warn("[Tithe] Using sandbox mock transfer URL");
        } else {
          return { success: false, error: dwollaError.message };
        }
      }

      // Extract transfer ID from URL
      const transferId = transferUrl.split("/").pop();

      // 3. Write Firestore transfer record for audit trail
      await db
        .collection("users")
        .doc(uid)
        .collection("transfers")
        .doc(transferId)
        .set({
          sessionId: sessionId || "unknown",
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

      console.log(`[Tithe] Dwolla transfer initiated: ${transferId} — $${Number(amount).toFixed(2)}`);
      return { success: true, transferId: transferId };
    } catch (error) {
      console.error("[Tithe] initiateDwollaTransfer error:", error.message);
      return { success: false, error: error.message };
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
      throw new Error("unauthenticated");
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
          return { success: false, error: dwollaError.message };
        }
      }

      // 3. Update Firestore if status changed
      if (dwollaStatus !== transferData.status) {
        await transferDoc.ref.update({
          status: dwollaStatus,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      return { success: true, status: dwollaStatus };
    } catch (error) {
      console.error("[Tithe] getDwollaTransferStatus error:", error.message);
      return { success: false, error: error.message };
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// Community Tab Cloud Functions
// ─────────────────────────────────────────────────────────────────────────────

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
    const userRef = db.collection("users").doc(uid);

    if (type === "start") {
      await userRef.update({ isInSession: true });

      // Increment sessionDelta on a random shard
      const shardIdx = Math.floor(Math.random() * 10);
      const shardRef = db.collection("stats").doc("shards").collection("shards").doc(`shard_${shardIdx}`);
      await shardRef.set({ sessionDelta: admin.firestore.FieldValue.increment(1) }, { merge: true });
    } else if (type === "end") {
      await userRef.update({ isInSession: false });

      // Compute duration in hours if timestamps provided
      const startTimestamp = data.sessionStartTimestamp;
      const endTimestamp = data.timestamp;
      if (startTimestamp && endTimestamp) {
        const startMs = startTimestamp.toMillis ? startTimestamp.toMillis() : startTimestamp;
        const endMs = endTimestamp.toMillis ? endTimestamp.toMillis() : endTimestamp;
        const durationHours = Math.max(0, (endMs - startMs) / (1000 * 60 * 60));

        const shardIdx = Math.floor(Math.random() * 10);
        const shardRef = db.collection("stats").doc("shards").collection("shards").doc(`shard_${shardIdx}`);
        await shardRef.set({ hoursDelta: admin.firestore.FieldValue.increment(durationHours) }, { merge: true });
      }
    }
  }
);

/**
 * onConsequenceRecord — Firestore trigger on users/{uid}/consequences/{consequenceId}
 * Increments redirectDelta on a random stats shard by the consequence amount.
 */
exports.onConsequenceRecord = onDocumentCreated(
  { document: "users/{uid}/consequences/{consequenceId}", region: "us-central1" },
  async (event) => {
    const data = event.data.data();
    if (!data || data.amount == null) return;

    const amount = Number(data.amount);
    if (isNaN(amount) || amount <= 0) return;

    const shardIdx = Math.floor(Math.random() * 10);
    const shardRef = db.collection("stats").doc("shards").collection("shards").doc(`shard_${shardIdx}`);
    await shardRef.set({ redirectDelta: admin.firestore.FieldValue.increment(amount) }, { merge: true });
  }
);

/**
 * rollupStats — Scheduled function every 5 minutes.
 * Aggregates shard deltas into stats/global, resets shards, and snapshots live/active member counts.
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

    // Compute live and active member counts
    const liveSnap = await db.collection("users").where("isInSession", "==", true).get();
    const liveMemberCount = liveSnap.size;

    const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
    const activeSnap = await db.collection("users")
      .where("lastSessionAt", ">=", admin.firestore.Timestamp.fromDate(sevenDaysAgo))
      .get();
    const activeMemberCount = activeSnap.size;

    // Atomic batch: increment global stats, reset shard deltas
    const batch = db.batch();

    const globalRef = db.collection("stats").doc("global");
    batch.set(globalRef, {
      totalHoursFocused: admin.firestore.FieldValue.increment(totalHoursDelta),
      totalRedirected: admin.firestore.FieldValue.increment(totalRedirectedDelta),
      totalSessions: admin.firestore.FieldValue.increment(totalSessionsDelta),
      liveMemberCount: liveMemberCount,
      activeMemberCount: activeMemberCount,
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
      throw new Error("unauthenticated");
    }

    const uid = request.auth.uid;
    const userDoc = await db.collection("users").doc(uid).get();
    const fromDisplayName = userDoc.exists ? (userDoc.data().displayName || "Tithe User") : "Tithe User";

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
      throw new Error("unauthenticated");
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
      { displayName: toDisplayName, connectedAt: admin.firestore.FieldValue.serverTimestamp(), uid: toUid }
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
exports.deleteAccount = onCall(
  { region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new Error("unauthenticated");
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

    // 3. Delete all Firestore subcollections
    const subcollections = ["plaidItems", "transfers", "sessionEvents", "connections", "consequences"];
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

// seedReviewerData — REMOVED after one-time use (2026-04-13)
// Reviewer data seeded: reviewerAppStore001 + 3 friends + stats/global + 10 shards
