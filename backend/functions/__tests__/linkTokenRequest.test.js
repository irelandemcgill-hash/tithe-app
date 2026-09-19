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

const {
  buildLinkTokenRequest,
  buildRelinkTokenRequest,
  buildTransactionsConsentTokenRequest,
} = require("../linkTokenRequest.js");

const UID = "user-link-1";
const ACCESS = "access-item-1";

describe("buildLinkTokenRequest", () => {
  test("requests transactions as required-if-supported, never as required", () => {
    // Mutant that must die: move "transactions" into `products`.
    const req = buildLinkTokenRequest(UID, {});
    expect(req.required_if_supported_products).toContain("transactions");
    expect(req.products).not.toContain("transactions");
  });

  test("identity is not requested — Identity is not enabled on the Production dashboard", () => {
    // Founder ruling 2026-09-19 ("D-B2 yes, drop Identity", register §T addendum 4;
    // FD-122(b)). Sandbox offers every product, so an `identity` that Production
    // does not carry was never exercised: Plaid either rejects the token — which
    // would break ALL linking — or silently drops it. The ruling removes the
    // question by not asking. Mutant that must die: put "identity" back.
    const req = buildLinkTokenRequest(UID, {});
    expect(req.required_if_supported_products).toEqual(["transactions"]);
  });

  test("no builder names identity anywhere in its request shape", () => {
    // The invariant the ruling actually states: `identity` leaves EVERY link-token
    // request, not just the one that carried it. Pins the two update-mode builders
    // against a future re-introduction.
    const shapes = [
      buildLinkTokenRequest(UID, {}),
      buildRelinkTokenRequest(UID, ACCESS, {}),
      buildTransactionsConsentTokenRequest(UID, ACCESS, {}),
    ];
    for (const req of shapes) {
      expect(JSON.stringify(req)).not.toMatch(/identity/i);
    }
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

describe("buildRelinkTokenRequest — plain re-auth, unchanged from index.js:379-389", () => {
  test("carries the access token and the standard fields", () => {
    const req = buildRelinkTokenRequest(UID, ACCESS, {});
    expect(req.access_token).toBe(ACCESS);
    expect(req.user).toEqual({ client_user_id: UID });
    expect(req.client_name).toBe("Tithe");
    expect(req.country_codes).toEqual(["US"]);
    expect(req.language).toBe("en");
  });

  test("a routine re-auth carries NO consent request — consent-by-ambush would break D1", () => {
    // Mutant that must die: collapse the two variants into one builder that
    // always asks. A member re-authenticating after a password change must not
    // be asked to expand what Tithe can see.
    const req = buildRelinkTokenRequest(UID, ACCESS, {});
    expect(req).not.toHaveProperty("additional_consented_products");
    expect(req).not.toHaveProperty("transactions");
    expect(req).not.toHaveProperty("products");
  });

  test("includes redirect_uri only when configured — preserved behavior", () => {
    expect(buildRelinkTokenRequest(UID, ACCESS, {})).not.toHaveProperty("redirect_uri");
    expect(
      buildRelinkTokenRequest(UID, ACCESS, { PLAID_REDIRECT_URI: "https://takeyourtithe.com/plaid" })
        .redirect_uri
    ).toBe("https://takeyourtithe.com/plaid");
  });
});

describe("buildTransactionsConsentTokenRequest — the consent variant (Plaid docs verified 2026-08-16)", () => {
  test("asks for Transactions consent via additional_consented_products, never products", () => {
    // Plaid: "list of additional Plaid product(s) you wish to collect consent
    // for … these products will not be billed until you start using them."
    // Billing starts at Slice 3's first sync, not here.
    const req = buildTransactionsConsentTokenRequest(UID, ACCESS, {});
    expect(req.additional_consented_products).toEqual(["transactions"]);
    expect(req).not.toHaveProperty("products");
  });

  test("pins the 30-day floor at consent time — the only opportunity there is", () => {
    // Plaid: "Once Transactions has been added to an Item, this value cannot
    // be updated." Omit it here and the 90-day default attaches permanently.
    const req = buildTransactionsConsentTokenRequest(UID, ACCESS, {});
    expect(req.transactions).toEqual({ days_requested: 30 });
  });

  test("is update mode — the access token rides the request", () => {
    const req = buildTransactionsConsentTokenRequest(UID, ACCESS, {});
    expect(req.access_token).toBe(ACCESS);
    expect(req.user).toEqual({ client_user_id: UID });
  });
});

describe("createRelinkToken (callable, both variants)", () => {
  const admin = require("firebase-admin");
  const fns = require("../index.js");
  const plaidMocks = require("plaid").__plaidApiMocks;
  const db = admin.__fakeDb;

  const seedItem = () =>
    db
      .collection("users")
      .doc(UID)
      .collection("plaidItems")
      .doc("item-1")
      .set({ accessToken: ACCESS, createdAt: 1 });

  beforeEach(() => {
    db.__reset();
    plaidMocks.linkTokenCreate.mockClear();
  });

  test("without the flag, the request is today's re-auth shape — no consent fields", async () => {
    await seedItem();
    await fns.createRelinkToken.run({ data: {}, auth: { uid: UID }, rawRequest: {} });
    const sent = plaidMocks.linkTokenCreate.mock.calls[0][0];
    expect(sent.access_token).toBe(ACCESS);
    expect(sent).not.toHaveProperty("additional_consented_products");
    expect(sent).not.toHaveProperty("transactions");
  });

  test("with requestTransactionsConsent, the consent variant is sent", async () => {
    await seedItem();
    const res = await fns.createRelinkToken.run({
      data: { requestTransactionsConsent: true },
      auth: { uid: UID },
      rawRequest: {},
    });
    expect(res).toEqual({ linkToken: "mock-link-token" });
    const sent = plaidMocks.linkTokenCreate.mock.calls[0][0];
    expect(sent.access_token).toBe(ACCESS);
    expect(sent.additional_consented_products).toEqual(["transactions"]);
    expect(sent.transactions).toEqual({ days_requested: 30 });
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
    expect(sent.required_if_supported_products).toEqual(["transactions"]);
    expect(sent.transactions).toEqual({ days_requested: 30 });
    expect(sent.user).toEqual({ client_user_id: UID });
  });
});
