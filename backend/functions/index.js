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
