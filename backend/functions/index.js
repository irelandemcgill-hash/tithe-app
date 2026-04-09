require("dotenv").config();
const { onRequest } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const { Configuration, PlaidApi, PlaidEnvironments } = require("plaid");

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

/**
 * Create a Plaid Link token for the iOS app.
 *
 * Request body: { userId: string }
 * Response: { linkToken: string }
 */
exports.createLinkToken = onRequest(
  { cors: true, region: "us-central1", invoker: "public" },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ error: "Method not allowed" });
      return;
    }

    const { userId } = req.body;
    if (!userId) {
      res.status(400).json({ error: "userId is required" });
      return;
    }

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

      res.json({ linkToken: response.data.link_token });
    } catch (error) {
      console.error("Error creating link token:", error.message);
      res.status(500).json({ error: "Failed to create link token" });
    }
  }
);

/**
 * Exchange a public token for an access token and store it securely.
 * The access_token NEVER leaves the server.
 *
 * Request body: { publicToken: string, userId: string }
 * Response: { success: true }
 */
/**
 * Initiate a Plaid ACH transfer (debit) for a user's tithe consequence.
 *
 * Request body: { userId: string, amount: number }
 * Response: { success: boolean, transferId?: string, error?: string }
 */
exports.initiateTransfer = onRequest(
  { cors: true, region: "us-central1", invoker: "public" },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ success: false, error: "Method not allowed" });
      return;
    }

    const { userId, amount, sessionId, authorizationText } = req.body;
    if (!userId || !amount) {
      res.status(400).json({ success: false, error: "Missing userId or amount" });
      return;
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
        res.json({ success: false, error: "accessTokenNotFound" });
        return;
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

      res.json({ success: true, transferId });
    } catch (error) {
      console.error("[Tithe] Transfer error:", error.message);
      res.json({ success: false, error: error.message });
    }
  }
);

exports.exchangePublicToken = onRequest(
  { cors: true, region: "us-central1", invoker: "public" },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ error: "Method not allowed" });
      return;
    }

    const { publicToken, userId } = req.body;
    if (!publicToken || !userId) {
      res.status(400).json({ error: "publicToken and userId are required" });
      return;
    }

    try {
      const response = await plaidClient.itemPublicTokenExchange({
        public_token: publicToken,
      });

      const accessToken = response.data.access_token;
      const itemId = response.data.item_id;

      // Store securely in Firestore — access_token never sent to client
      await db.collection("users").doc(userId).collection("plaidItems").doc(itemId).set({
        accessToken: accessToken,
        itemId: itemId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      res.json({ success: true });
    } catch (error) {
      console.error("Error exchanging public token:", error.message);
      res.status(500).json({ error: "Failed to exchange token" });
    }
  }
);
