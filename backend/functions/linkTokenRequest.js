"use strict";

/**
 * linkTokenRequest — the pure builders behind Plaid Link token creation.
 *
 * Extracted from createLinkToken (witness Slice 2, Task 1) so the request
 * shape is table-testable without Plaid. Two positions of the Slice 2 spec
 * are encoded here and pinned by __tests__/linkTokenRequest.test.js:
 *
 *  · `transactions` rides required_if_supported_products, NEVER `products`.
 *    An institution that cannot support Transactions must still link (auth),
 *    landing that member on the attestation path (Ruling C). Putting it in
 *    `products` would lock those members out of linking entirely.
 *
 *  · days_requested is 30 — the privacy floor. Production elevates anything
 *    lower to 30, and the consent copy says "30 days" because this says 30.
 *    Plaid's default (90) would triple what the copy promises.
 */

/**
 * The standard Link token request for a new connection.
 *
 * @param {string} userId  Firebase auth uid → Plaid client_user_id.
 * @param {object} env     Environment (pass process.env in production code;
 *                         tests pass literals so both branches are pinnable).
 * @returns {object} The linkTokenCreate request body.
 */
function buildLinkTokenRequest(userId, env) {
  const request = {
    user: { client_user_id: userId },
    client_name: "Tithe",
    products: ["auth"],
    required_if_supported_products: ["identity", "transactions"],
    transactions: { days_requested: 30 },
    country_codes: ["US"],
    language: "en",
  };

  // Only include redirect_uri if configured in Plaid Dashboard
  if (env.PLAID_REDIRECT_URI) {
    request.redirect_uri = env.PLAID_REDIRECT_URI;
  }

  // Register webhook URL so Plaid sends item status events
  if (env.PLAID_WEBHOOK_URL) {
    request.webhook = env.PLAID_WEBHOOK_URL;
  }

  return request;
}

module.exports = { buildLinkTokenRequest };
