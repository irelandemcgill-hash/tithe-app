"use strict";

// recordConsent — the auditable consent record.
//
// Slice 4 retired the ACH authorization: Tithe never moves money, so there is
// no debit to authorize. What Screen9B captures now is the COMMITMENT — the
// member's own promise, in their own words. The server is the audit of record
// (IP + server timestamp), so the accepted-type set is the thing worth pinning:
// "commitment" must be writable, and an unknown type must still be refused.
// The two legacy types stay accepted for records already in the wild.

const admin = require("firebase-admin");
const fns = require("../index.js");

const db = admin.__fakeDb;
const UID = "user-consent-1";

function call(data, auth = { uid: UID }) {
  return fns.recordConsent.run({ data, auth, rawRequest: { ip: "203.0.113.7", headers: {} } });
}

function consentDocs() {
  return [...db.docs.entries()]
    .filter(([path]) => path.startsWith(`users/${UID}/consents/`))
    .map(([, data]) => data);
}

beforeEach(() => {
  db.__reset();
});

describe("recordConsent — the accepted type set", () => {
  test("the commitment is recorded, with the server's own facts attached", async () => {
    const result = await call({ type: "commitment", version: "1", text: "i will move $25 to savings." });

    expect(result).toEqual({ success: true });
    const docs = consentDocs();
    expect(docs).toHaveLength(1);
    expect(docs[0].type).toBe("commitment");
    expect(docs[0].text).toBe("i will move $25 to savings.");
    expect(docs[0].version).toBe("1");
    // Server-authoritative, not client-supplied: the whole point of the record.
    expect(docs[0].ip).toBe("203.0.113.7");
    expect(typeof docs[0].acceptedAt.toMillis()).toBe("number");
  });

  test("an unknown type is still refused, and writes nothing", async () => {
    // Mutant that must die: widening the guard to "any truthy type".
    await expect(call({ type: "bogus" })).rejects.toMatchObject({ code: "invalid-argument" });
    expect(consentDocs()).toHaveLength(0);
  });

  test("the legacy types keep working for records already in the wild", async () => {
    await call({ type: "dwolla_tos" });
    await call({ type: "ach_authorization" });
    expect(consentDocs().map((d) => d.type).sort()).toEqual(["ach_authorization", "dwolla_tos"]);
  });

  test("sign-in is required", async () => {
    await expect(call({ type: "commitment" }, null)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(consentDocs()).toHaveLength(0);
  });
});
