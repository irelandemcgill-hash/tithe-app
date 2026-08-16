"use strict";

// linkTokenRequest — the pure builders behind createLinkToken (and, in Task 2,
// createRelinkToken). Extracted so every branch of the request shape is
// table-testable without Plaid, per the witness Slice 2 plan
// (.planning/plans/2026-08-16-witness-slice-2-consent-enablement.md, Task 1).
//
// Why these pins exist — each guards a position the spec takes:
//   · transactions rides required_if_supported_products, NEVER products: an
//     institution that cannot support Transactions must still be able to link
//     (auth), landing that member on the attestation path (Ruling C). Moving
//     it to `products` would lock those members out of linking entirely.
//   · days_requested is exactly 30 — the privacy floor. The consent copy says
//     "30 days" because this number says 30. Plaid's default is 90.

const { buildLinkTokenRequest } = require("../linkTokenRequest.js");

const UID = "user-link-1";

describe("buildLinkTokenRequest", () => {
  test("requests transactions as required-if-supported, never as required", () => {
    // Mutant that must die: move "transactions" into `products`.
    const req = buildLinkTokenRequest(UID, {});
    expect(req.required_if_supported_products).toContain("transactions");
    expect(req.products).not.toContain("transactions");
  });

  test("identity stays required-if-supported alongside transactions", () => {
    const req = buildLinkTokenRequest(UID, {});
    expect(req.required_if_supported_products).toContain("identity");
  });

  test("asks for exactly 30 days of history — the privacy floor, not Plaid's 90 default", () => {
    // Mutant that must die: days_requested 90 (or absent, which Plaid reads as 90).
    const req = buildLinkTokenRequest(UID, {});
    expect(req.transactions).toEqual({ days_requested: 30 });
  });

  test("auth remains a required product — Link must still return auth data", () => {
    // Mutant that must die: drop "auth" from `products`.
    const req = buildLinkTokenRequest(UID, {});
    expect(req.products).toContain("auth");
  });

  test("carries the member and the client name", () => {
    const req = buildLinkTokenRequest(UID, {});
    expect(req.user).toEqual({ client_user_id: UID });
    expect(req.client_name).toBe("Tithe");
    expect(req.country_codes).toEqual(["US"]);
    expect(req.language).toBe("en");
  });

  test("includes redirect_uri and webhook only when configured — preserved from index.js:137-146", () => {
    const bare = buildLinkTokenRequest(UID, {});
    expect(bare).not.toHaveProperty("redirect_uri");
    expect(bare).not.toHaveProperty("webhook");

    const configured = buildLinkTokenRequest(UID, {
      PLAID_REDIRECT_URI: "https://takeyourtithe.com/plaid",
      PLAID_WEBHOOK_URL: "https://example.com/hook",
    });
    expect(configured.redirect_uri).toBe("https://takeyourtithe.com/plaid");
    expect(configured.webhook).toBe("https://example.com/hook");
  });
});

describe("createLinkToken (callable, wired to the builder)", () => {
  const admin = require("firebase-admin"); // mapped → mocks/firebase-admin.js
  const fns = require("../index.js");
  const plaidMocks = require("plaid").__plaidApiMocks;
  const db = admin.__fakeDb;

  beforeEach(() => {
    db.__reset();
    plaidMocks.linkTokenCreate.mockClear();
  });

  test("rejects unauthenticated calls and never reaches Plaid", async () => {
    await expect(
      fns.createLinkToken.run({ data: {}, auth: null, rawRequest: {} })
    ).rejects.toMatchObject({ code: "unauthenticated" });
    expect(plaidMocks.linkTokenCreate).not.toHaveBeenCalled();
  });

  test("sends Plaid the builder's shape — transactions consent at the 30-day floor", async () => {
    const res = await fns.createLinkToken.run({
      data: {},
      auth: { uid: UID },
      rawRequest: {},
    });
    expect(res).toEqual({ linkToken: "mock-link-token" });

    expect(plaidMocks.linkTokenCreate).toHaveBeenCalledTimes(1);
    const sent = plaidMocks.linkTokenCreate.mock.calls[0][0];
    expect(sent.products).toContain("auth");
    expect(sent.products).not.toContain("transactions");
    expect(sent.required_if_supported_products).toEqual(
      expect.arrayContaining(["identity", "transactions"])
    );
    expect(sent.transactions).toEqual({ days_requested: 30 });
    expect(sent.user).toEqual({ client_user_id: UID });
  });
});
