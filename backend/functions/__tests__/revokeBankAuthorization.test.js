"use strict";

// revokeBankAuthorization — ENG-3 C-3 (register §T addendum 52). "Remove
// linked accounts" must end Tithe's Plaid access: itemRemove per Item
// (best-effort), every Item doc deleted, the relink flags cleared, and the
// ach_revocation audit record still written. The response keeps
// `success: true`, which BankConnectionService.revokeBankAuthorization reads.

const admin = require("firebase-admin");
const fns = require("../index.js");
const plaidMocks = require("plaid").__plaidApiMocks;

const db = admin.__fakeDb;
const UID = "user-revoke-1";

function call(auth = { uid: UID }) {
  return fns.revokeBankAuthorization.run({ data: {}, auth, rawRequest: { ip: "203.0.113.7", headers: {} } });
}
function consents() {
  return db.__listDocs(`users/${UID}/consents`).map((p) => db.__getDoc(p));
}

beforeEach(() => {
  db.__reset();
  plaidMocks.itemRemove.mockReset();
  plaidMocks.itemRemove.mockResolvedValue({ data: {} });
  db.__setDoc(`users/${UID}`, {
    email: "r@test", dwollaSourceFundingUrl: "legacy",
    plaidNeedsRelink: true, plaidRelinkItemId: "item-b",
    plaidRelinkReason: "ITEM_LOGIN_REQUIRED", plaidRelinkAt: "then",
  });
  db.__setDoc(`users/${UID}/plaidItems/item-a`, { accessToken: "tok-a", itemId: "item-a", purpose: "source" });
  db.__setDoc(`users/${UID}/plaidItems/item-b`, { accessToken: "tok-b", itemId: "item-b", purpose: "destination" });
});

describe("ENG-3 C-3 — Remove linked accounts ends Plaid access", () => {
  test("itemRemove per Item, every Item doc deleted, relink flags cleared, audit record kept", async () => {
    // *** NAMED MUTANTS M-C3b (doc delete dropped) and M-C3c (relink flags
    // kept) die here.
    const res = await call();
    expect(res).toEqual({ success: true, removedItems: 2 });
    expect(plaidMocks.itemRemove).toHaveBeenCalledTimes(2);
    expect(plaidMocks.itemRemove).toHaveBeenCalledWith({ access_token: "tok-a" });
    expect(plaidMocks.itemRemove).toHaveBeenCalledWith({ access_token: "tok-b" });
    expect(db.__listDocs(`users/${UID}/plaidItems`)).toEqual([]);
    const user = db.__getDoc(`users/${UID}`);
    for (const f of ["plaidNeedsRelink", "plaidRelinkItemId", "plaidRelinkReason", "plaidRelinkAt",
                     "dwollaSourceFundingUrl"]) {
      expect(user).not.toHaveProperty(f);
    }
    expect(user.email).toBe("r@test");
    expect(consents()).toEqual([expect.objectContaining({ type: "ach_revocation", ip: "203.0.113.7" })]);
  });

  test("one Item's itemRemove failing blocks neither the other Item nor the response", async () => {
    // *** NAMED MUTANT M-C3a — itemRemove not wrapped (one failure aborts). Dies here.
    plaidMocks.itemRemove.mockRejectedValueOnce(new Error("PLAID_ERROR"));
    const res = await call();
    expect(res).toEqual({ success: true, removedItems: 2 });
    expect(plaidMocks.itemRemove).toHaveBeenCalledTimes(2);
    expect(db.__listDocs(`users/${UID}/plaidItems`)).toEqual([]);
    expect(consents()).toHaveLength(1);
  });

  test("no Items: still succeeds, still writes the audit record", async () => {
    db.__reset();
    const res = await call();
    expect(res).toEqual({ success: true, removedItems: 0 });
    expect(plaidMocks.itemRemove).not.toHaveBeenCalled();
    expect(consents()).toHaveLength(1);
  });

  test("sign-in is required, and nothing at Plaid is touched without it", async () => {
    await expect(call(null)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(plaidMocks.itemRemove).not.toHaveBeenCalled();
  });
});
