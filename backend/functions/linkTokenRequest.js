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
 *
 *  · `identity` is NOT requested (founder ruling 2026-09-19, "D-B2 yes, drop
 *    Identity"; register §T addendum 4, FD-122(b)). Tithe's Plaid Production
 *    account carries Auth and Transactions as enabled products; Identity and
 *    Identity Match are not enabled. Sandbox offers every product, so an
 *    `identity` Production does not carry was never exercised there — Plaid
 *    would either reject the link token, breaking ALL linking, or silently
 *    drop the product. Not asking removes the question.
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
    required_if_supported_products: ["transactions"],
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

/**
 * Update-mode request for a routine re-authentication (ITEM_LOGIN_REQUIRED).
 *
 * Extracted unchanged from createRelinkToken (index.js:379-389). Deliberately
 * carries NO consent fields: a member re-authenticating after a password
 * change must never be asked, in the same breath, to expand what Tithe can
 * see. Consent has its own moment (ruling D1) and its own builder below.
 *
 * @param {string} userId       Firebase auth uid → Plaid client_user_id.
 * @param {string} accessToken  The existing Item's access token (update mode).
 * @param {object} env          Environment (process.env in production code).
 * @returns {object} The linkTokenCreate request body.
 */
function buildRelinkTokenRequest(userId, accessToken, env) {
  const request = {
    user: { client_user_id: userId },
    client_name: "Tithe",
    country_codes: ["US"],
    language: "en",
    access_token: accessToken,
  };

  if (env.PLAID_REDIRECT_URI) {
    request.redirect_uri = env.PLAID_REDIRECT_URI;
  }

  return request;
}

/**
 * Update-mode request asking an existing Item for the Transactions consent —
 * the witness's yes, for members who linked before Transactions was requested.
 *
 * Mechanics verified against Plaid's live docs 2026-08-16 (plan Task 2
 * correction):
 *
 *  · `additional_consented_products` gathers consent WITHOUT activating or
 *    billing the product — "these products will not be billed until you start
 *    using them." Billing therefore begins at Slice 3's first sync call,
 *    never at this consent moment.
 *
 *  · `days_requested` CANNOT be changed once Transactions is added to an
 *    Item, so the 30-day privacy floor is pinned here — the only opportunity.
 *    Omitting it would let the 90-day default attach permanently.
 *
 * @param {string} userId       Firebase auth uid → Plaid client_user_id.
 * @param {string} accessToken  The existing Item's access token (update mode).
 * @param {object} env          Environment (process.env in production code).
 * @returns {object} The linkTokenCreate request body.
 */
function buildTransactionsConsentTokenRequest(userId, accessToken, env) {
  const request = buildRelinkTokenRequest(userId, accessToken, env);
  request.additional_consented_products = ["transactions"];
  request.transactions = { days_requested: 30 };
  return request;
}

module.exports = {
  buildLinkTokenRequest,
  buildRelinkTokenRequest,
  buildTransactionsConsentTokenRequest,
};
