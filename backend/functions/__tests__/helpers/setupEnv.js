"use strict";

/**
 * Deterministic env for the harness (runs before any module loads).
 *
 * dotenv is mocked to a no-op, so nothing from the real .env leaks in; these
 * are the only values index.js sees.
 *
 * DWOLLA_ENV is deliberately neither "production" nor "sandbox":
 *  - not "production" → mocked Dwolla client config stays inert
 *  - not "sandbox"    → index.js's `isMock` short-circuits stay OFF, so tests
 *    exercise the REAL branches (balance-check entry, no mock-transfer-URL
 *    fallback on Dwolla errors).
 */
process.env.DWOLLA_ENV = "test-neither-sandbox-nor-production";
process.env.DWOLLA_KEY = "test-dwolla-key";
process.env.DWOLLA_SECRET = "test-dwolla-secret";
process.env.PLAID_ENV = "test-neither-sandbox-nor-production";
process.env.PLAID_CLIENT_ID = "test-plaid-client-id";
process.env.PLAID_SECRET = "test-plaid-secret";
delete process.env.PLAID_REDIRECT_URI;
delete process.env.PLAID_WEBHOOK_URL;
