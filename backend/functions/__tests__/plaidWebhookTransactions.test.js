"use strict";

// plaidWebhook × TRANSACTIONS — Slice 3, Task 2.
//
// The webhook's ES256 signature layer is UNTOUCHABLE (plan, standing
// context); these tests prove the new TRANSACTIONS branch rides BEHIND it by
// driving the REAL verification code: a P-256 keypair is generated per run,
// the mocked webhookVerificationKeyGet serves its public JWK, and each
// request carries a genuine JWS over the exact raw body — no stubbed guard.

const crypto = require("crypto");
const admin = require("firebase-admin");
const fns = require("../index.js");
const plaidMocks = require("plaid").__plaidApiMocks;

const db = admin.__fakeDb;

// --- a real Plaid-style signature ---------------------------------------

const { privateKey, publicKey } = crypto.generateKeyPairSync("ec", {
  namedCurve: "P-256",
});
const publicJwk = publicKey.export({ format: "jwk" });

function sign(rawBody, { iatOffset = 0 } = {}) {
  const header = { alg: "ES256", kid: "test-key-1", typ: "JWT" };
  const payload = {
    iat: Math.floor(Date.now() / 1000) + iatOffset,
    request_body_sha256: crypto.createHash("sha256").update(rawBody).digest("hex"),
  };
  const h = Buffer.from(JSON.stringify(header)).toString("base64url");
  const p = Buffer.from(JSON.stringify(payload)).toString("base64url");
  const sig = crypto.sign("sha256", Buffer.from(`${h}.${p}`), {
    key: privateKey,
    dsaEncoding: "ieee-p1363",
  });
  return `${h}.${p}.${sig.toString("base64url")}`;
}

function makeReq(body, { signature } = {}) {
  const rawBody = Buffer.from(JSON.stringify(body));
  return {
    method: "POST",
    headers: { "plaid-verification": signature ?? sign(rawBody) },
    body,
    rawBody,
  };
}

function makeRes() {
  const res = { statusCode: null, body: null };
  res.status = (code) => { res.statusCode = code; return res; };
  res.json = (obj) => { res.body = obj; return res; };
  res.send = (txt) => { res.body = txt; return res; };
  return res;
}

const ITEM_PATH = "users/user-wh-1/plaidItems/item-1";
const OTHER_ITEM_PATH = "users/user-wh-2/plaidItems/item-2";

beforeEach(() => {
  db.__reset();
  plaidMocks.webhookVerificationKeyGet.mockClear();
  plaidMocks.webhookVerificationKeyGet.mockImplementation(async () => ({
    data: { key: { ...publicJwk, expired_at: null } },
  }));
  // The user docs must exist: the ITEM path uses update(), which 404s on a
  // missing doc (verified against the real handler — the fake mirrors it).
  db.doc("users/user-wh-1").set({ email: "wh1@test" });
  db.doc("users/user-wh-2").set({ email: "wh2@test" });
  db.doc(ITEM_PATH).set({ accessToken: "access-1", itemId: "item-1" });
  db.doc(OTHER_ITEM_PATH).set({ accessToken: "access-2", itemId: "item-2" });
});

describe("plaidWebhook × TRANSACTIONS", () => {
  test("SYNC_UPDATES_AVAILABLE flips syncReady on the right item — and only that item", async () => {
    // Mutant that must die: flip syncReady on every item.
    const res = makeRes();
    await fns.plaidWebhook(makeReq({
      webhook_type: "TRANSACTIONS",
      webhook_code: "SYNC_UPDATES_AVAILABLE",
      item_id: "item-1",
    }), res);

    expect(res.statusCode).toBe(200);
    expect((await db.doc(ITEM_PATH).get()).data().syncReady).toBe(true);
    expect((await db.doc(OTHER_ITEM_PATH).get()).data().syncReady).toBeUndefined();
  });

  test("an unverified signature still rejects before anything happens", async () => {
    // The signature layer rides FIRST — a forged TRANSACTIONS webhook must
    // not flip anything. Mutant that must die: move the dispatch above the
    // verification gate.
    const res = makeRes();
    await fns.plaidWebhook(makeReq({
      webhook_type: "TRANSACTIONS",
      webhook_code: "SYNC_UPDATES_AVAILABLE",
      item_id: "item-1",
    }, { signature: "not.a.signature" }), res);

    expect(res.statusCode).toBe(401);
    expect((await db.doc(ITEM_PATH).get()).data().syncReady).toBeUndefined();
  });

  test("a stale token (replay) rejects", async () => {
    const body = {
      webhook_type: "TRANSACTIONS",
      webhook_code: "SYNC_UPDATES_AVAILABLE",
      item_id: "item-1",
    };
    const rawBody = Buffer.from(JSON.stringify(body));
    const res = makeRes();
    await fns.plaidWebhook({
      method: "POST",
      headers: { "plaid-verification": sign(rawBody, { iatOffset: -600 }) },
      body, rawBody,
    }, res);

    expect(res.statusCode).toBe(401);
  });

  test("other TRANSACTIONS codes are acknowledged and write nothing", async () => {
    // INITIAL_UPDATE / HISTORICAL_UPDATE / DEFAULT_UPDATE are legacy-flow
    // codes; the pipe drains via the cursor, so they are logged and ignored.
    for (const code of ["INITIAL_UPDATE", "HISTORICAL_UPDATE", "DEFAULT_UPDATE"]) {
      const res = makeRes();
      await fns.plaidWebhook(makeReq({
        webhook_type: "TRANSACTIONS", webhook_code: code, item_id: "item-1",
      }), res);
      expect(res.statusCode).toBe(200);
    }
    expect((await db.doc(ITEM_PATH).get()).data().syncReady).toBeUndefined();
  });

  test("an unknown item id is acknowledged without error", async () => {
    const res = makeRes();
    await fns.plaidWebhook(makeReq({
      webhook_type: "TRANSACTIONS",
      webhook_code: "SYNC_UPDATES_AVAILABLE",
      item_id: "item-nobody-has",
    }), res);
    expect(res.statusCode).toBe(200);
  });

  test("webhook types outside ITEM/AUTH/TRANSACTIONS are still ignored", async () => {
    const res = makeRes();
    await fns.plaidWebhook(makeReq({
      webhook_type: "LIABILITIES", webhook_code: "DEFAULT_UPDATE", item_id: "item-1",
    }), res);
    expect(res.statusCode).toBe(200);
    expect((await db.doc(ITEM_PATH).get()).data().syncReady).toBeUndefined();
  });

  test("a foreign type carrying ERROR codes cannot reach the ITEM handler", async () => {
    // THE pin that kills the collapse-the-dispatch mutant. The first probe
    // (LIABILITIES/DEFAULT_UPDATE) turned out to be behaviorally identical
    // with or without the guard — an inert mutant, caught and reported per
    // ENGINEERING-METHOD §6. The guard's real job is THIS: without it, a
    // foreign webhook_type carrying ERROR/ITEM_LOGIN_REQUIRED falls into the
    // ITEM switch and flags a re-link the member does not need.
    const res = makeRes();
    await fns.plaidWebhook(makeReq({
      webhook_type: "LIABILITIES",
      webhook_code: "ERROR",
      item_id: "item-1",
      error: { error_code: "ITEM_LOGIN_REQUIRED" },
    }), res);

    expect(res.statusCode).toBe(200);
    const user = (await db.doc("users/user-wh-1").get()).data();
    expect(user.plaidNeedsRelink).toBeUndefined();
    expect(user.plaidRelinkReason).toBeUndefined();
  });

  test("ITEM handling is byte-identical: an ERROR webhook still flags relink", async () => {
    // The pre-existing ITEM path, exercised through the same signed entry —
    // proof the new branch did not disturb it.
    const res = makeRes();
    await fns.plaidWebhook(makeReq({
      webhook_type: "ITEM",
      webhook_code: "ERROR",
      item_id: "item-1",
      error: { error_code: "ITEM_LOGIN_REQUIRED" },
    }), res);

    expect(res.statusCode).toBe(200);
    const user = (await db.doc("users/user-wh-1").get()).data();
    expect(user.plaidNeedsRelink).toBe(true);
    expect(user.plaidRelinkReason).toBe("ITEM_LOGIN_REQUIRED");
  });
});
