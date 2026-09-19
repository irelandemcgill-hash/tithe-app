"use strict";

// verifyAccountOwnership — after the founder's 2026-09-19 ruling ("D-B2 yes,
// drop Identity"; register §T addendum 4, FD-122(b)), this callable no longer
// performs an ownership check. Plaid Identity / Identity Match are not enabled
// for Tithe's Production account, so the check could never have run there.
//
// The callable stays exported and stays honest: an installed build calls it
// on every source link (LinkAccountsHandoff.swift:50), so removing the export
// would turn a harmless no-op into a client error. It reports that nothing was
// performed rather than reporting a pass.

const admin = require("firebase-admin");
const plaid = require("plaid");
const fns = require("../index.js");

const db = admin.__fakeDb;
const plaidMocks = plaid.__plaidApiMocks;
const UID = "user-identity-1";

function call(data = {}, auth = { uid: UID }) {
  return fns.verifyAccountOwnership.run({ data, auth, rawRequest: { ip: "203.0.113.4", headers: {} } });
}

beforeEach(() => {
  db.__reset();
  Object.values(plaidMocks).forEach((m) => m.mockClear());
});

describe("verifyAccountOwnership — Identity dropped", () => {
  test("Plaid is never called — no identityMatch, no call of any kind", async () => {
    await call();

    // The point of the whole change. Mutant that must die: restore the
    // plaidClient.identityMatch call.
    expect(plaidMocks.identityMatch).not.toHaveBeenCalled();
    for (const [name, mock] of Object.entries(plaidMocks)) {
      expect([name, mock.mock.calls.length]).toEqual([name, 0]);
    }
  });

  test("reports that no check was performed — never a pass", async () => {
    // Mutant that must die: isMatch: true, or any score. A dropped check must
    // not read as a cleared one, here or in the counsel pack.
    expect(await call()).toEqual({
      success: true,
      performed: false,
      isMatch: null,
      scores: null,
    });
  });

  test("success: true keeps the iOS caller quiet — it logs an error on success: false", async () => {
    // BankConnectionService.verifyAccountOwnership:352-355 treats a falsy
    // `success` as a failure and logs at .error level. Every source link would
    // emit one. The shape below takes the non-error branch and yields
    // IdentityMatchResult(isMatch: nil, ...), which the one call site discards.
    const res = await call();
    expect(res.success).toBe(true);
    expect(res.error).toBeUndefined();
    expect(res.sandbox).toBeUndefined(); // claiming sandbox in production would be a lie
  });

  test("writes nothing — no identityVerified, no scores, no timestamp", async () => {
    db.__setDoc(`users/${UID}`, { displayName: "Alex" });
    db.__setDoc(`users/${UID}/plaidItems/item-1`, {
      accessToken: "access-1",
      accountId: "acct-1",
      purpose: "source",
    });

    await call({ purpose: "source" });

    // Mutant that must die: write identityCheck/identityVerified markers.
    // Nothing in the backend, the app, or the tests reads these fields; the
    // only mention outside this function is firestore.rules' client-write
    // deny-list, which guards legacy documents and needs no new writer.
    expect(db.__getDoc(`users/${UID}`)).toEqual({ displayName: "Alex" });
    expect(db.__getDoc(`users/${UID}/plaidItems/item-1`)).toEqual({
      accessToken: "access-1",
      accountId: "acct-1",
      purpose: "source",
    });
  });

  test("a member with no linked item gets the same answer, not an error", async () => {
    // No Firestore read happens at all now, so the old `plaidItemNotFound`
    // branch is gone. The result must still be the quiet one.
    expect(await call()).toEqual({
      success: true,
      performed: false,
      isMatch: null,
      scores: null,
    });
  });

  test("sign-in is still required", async () => {
    await expect(call({}, null)).rejects.toMatchObject({ code: "unauthenticated" });
  });

  test("the callable is still exported — an installed build calls it", async () => {
    expect(fns.verifyAccountOwnership).toBeDefined();
  });
});
