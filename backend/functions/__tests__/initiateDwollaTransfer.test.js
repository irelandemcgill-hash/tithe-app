"use strict";

/**
 * initiateDwollaTransfer — money-rail guard tests.
 *
 * index.js is loaded UNMODIFIED against in-repo mocks (see jest.config.js
 * moduleNameMapper): firebase-admin → in-memory FakeFirestore, dwolla-v2 →
 * recording client, plaid → inert client, firebase-functions/v2 → factories
 * whose onCall exposes `.run({ data, auth, rawRequest })`.
 *
 * Guard order under test (as implemented):
 *   auth → kill-switch → amount → sessionId → authorizationText (R3)
 *   → duplicate-session short-circuit (consumes NO velocity slot)
 *   → rolling hourly count → transactional slot reservation
 *   → user/funding checks → Dwolla POST (Idempotency-Key, R2 salt)
 *   → audit record + transferLookup.
 */
const admin = require("firebase-admin"); // mapped → __tests__/mocks/firebase-admin.js
const dwolla = require("dwolla-v2"); // mapped → __tests__/mocks/dwolla-v2.js
const plaid = require("plaid"); // mapped → __tests__/mocks/plaid.js
const { HttpsError } = require("firebase-functions/v2/https"); // mapped → mock (same class index.js throws)
const { FakeTimestamp } = require("./helpers/fakeFirestore");

// Loads the REAL backend module against the mocks above.
const fns = require("../index.js");

const UID = "user-1";
const SESSION = "session-abc-123";

// Fixed "now", pinned via Date.now spy: 20.5 minutes into hour bucket 500000,
// so bucket arithmetic in the velocity reservation is deterministic.
const T0 = 1_800_001_230_000;
const HOUR_BUCKET = Math.floor(T0 / (60 * 60 * 1000));

const COUNTER_PATH = `users/${UID}/counters/transferVelocity`;
const TRANSFERS_PATH = `users/${UID}/transfers`;
const DEFAULT_TRANSFER_ID = "tr-fresh-1";
const DEFAULT_TRANSFER_URL = `https://api.dwolla.com/transfers/${DEFAULT_TRANSFER_ID}`;
const SOURCE_URL = "https://api.dwolla.com/funding-sources/src-1111";
const DEST_URL = "https://api.dwolla.com/funding-sources/dst-2222";
const UNSALTED_KEY = `tithe-transfer-${UID}-${SESSION}`;

const db = admin.__fakeDb;
const ts = (ms) => FakeTimestamp.fromMillis(ms);

let dateNowSpy;

beforeEach(() => {
  db.__reset();
  // The kill-switch fails CLOSED as of 2026-07-24, so every test that
  // exercises transfer behavior (rather than the switch itself) must state
  // the precondition explicitly. Kill-switch tests in section (e) override
  // or clear this deliberately.
  db.__setDoc("config/launch", { savingsEnabled: true });
  dateNowSpy = jest.spyOn(Date, "now").mockReturnValue(T0);
  dwolla.__postMock.mockReset();
  dwolla.__postMock.mockImplementation(async () => dwolla.makeDwollaResponse(DEFAULT_TRANSFER_URL));
  plaid.__plaidApiMocks.accountsBalanceGet.mockClear();
});

afterEach(() => {
  dateNowSpy.mockRestore();
});

function validData(overrides = {}) {
  return {
    amount: 25,
    sessionId: SESSION,
    authorizationText: "I authorize Tithe to debit $25.00 from my linked checking account.",
    ...overrides,
  };
}

function callTransfer(data, auth = { uid: UID }) {
  return fns.initiateDwollaTransfer.run({ data, auth, rawRequest: {} });
}

function seedLinkedUser() {
  db.__setDoc(`users/${UID}`, {
    displayName: "Test User",
    dwollaSourceFundingUrl: SOURCE_URL,
    dwollaDestFundingUrl: DEST_URL,
  });
}

async function expectHttpsError(promise, code, messageIncludes) {
  let thrown;
  try {
    await promise;
  } catch (error) {
    thrown = error;
  }
  expect(thrown).toBeDefined();
  expect(thrown).toBeInstanceOf(HttpsError);
  expect(thrown.code).toBe(code);
  if (messageIncludes) {
    expect(String(thrown.message)).toContain(messageIncludes);
  }
  return thrown;
}

function expectNoMoneyMovementSideEffects() {
  expect(dwolla.__postMock).not.toHaveBeenCalled();
  // No velocity slot consumed and no audit records written.
  expect(db.__getDoc(COUNTER_PATH)).toBeUndefined();
  expect(db.__listDocs(TRANSFERS_PATH)).toEqual([]);
}

// ─────────────────────────────────────────────────────────────────────────────
// a. Authentication gate
// ─────────────────────────────────────────────────────────────────────────────
describe("a. authentication gate", () => {
  test("rejects when request.auth is absent, before any side effect", async () => {
    seedLinkedUser();
    const promise = fns.initiateDwollaTransfer.run({ data: validData(), rawRequest: {} });
    await expectHttpsError(promise, "unauthenticated", "Sign-in required");
    expectNoMoneyMovementSideEffects();
  });

  test("rejects when request.auth is null", async () => {
    await expectHttpsError(callTransfer(validData(), null), "unauthenticated");
    expectNoMoneyMovementSideEffects();
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// b. authorizationText guard (fix R3)
// ─────────────────────────────────────────────────────────────────────────────
describe("b. authorizationText guard (R3)", () => {
  test.each([
    ["missing", undefined],
    ["null", null],
    ["empty string", ""],
    ["whitespace only", "   \n\t  "],
    ["non-string", 42],
  ])(
    "rejects %s authorizationText before any Dwolla call or velocity-slot consumption",
    async (_label, authorizationText) => {
      seedLinkedUser(); // if the guard were missing, the call could proceed all the way to Dwolla
      const promise = callTransfer(validData({ authorizationText }));
      await expectHttpsError(promise, "invalid-argument", "Debit authorization text is required");
      expectNoMoneyMovementSideEffects();
    }
  );
});

// ─────────────────────────────────────────────────────────────────────────────
// c. Amount guard (non-finite + server cap)
// ─────────────────────────────────────────────────────────────────────────────
describe("c. amount guard", () => {
  test.each([
    ["NaN", NaN],
    ["Infinity", Infinity],
    ["-Infinity", -Infinity],
    ["numeric string", "50"],
    ["null", null],
    ["missing", undefined],
    ["zero", 0],
    ["negative", -12],
  ])("rejects non-finite/non-positive amount (%s) with no Dwolla call", async (_label, amount) => {
    seedLinkedUser();
    const promise = callTransfer(validData({ amount }));
    await expectHttpsError(promise, "invalid-argument", "A positive amount is required");
    expectNoMoneyMovementSideEffects();
  });

  test.each([
    ["just over cap", 100.01],
    ["101", 101],
    ["absurdly large", 1_000_000],
  ])("rejects amount above the $100 server cap (%s) with no Dwolla call", async (_label, amount) => {
    seedLinkedUser();
    const promise = callTransfer(validData({ amount }));
    await expectHttpsError(promise, "invalid-argument", "Amount exceeds the maximum allowed");
    expectNoMoneyMovementSideEffects();
  });

  test("allows exactly $100 (cap is inclusive) and formats the Dwolla value", async () => {
    seedLinkedUser();
    const result = await callTransfer(validData({ amount: 100 }));
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });
    expect(dwolla.__postMock).toHaveBeenCalledTimes(1);
    const [, body] = dwolla.__postMock.mock.calls[0];
    expect(body.amount).toEqual({ currency: "USD", value: "100.00" });
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// d. sessionId guard (F5)
// ─────────────────────────────────────────────────────────────────────────────
describe("d. sessionId guard", () => {
  test.each([
    ["missing", undefined],
    ["empty string", ""],
    ["non-string", 1234],
    ['the "unknown" placeholder', "unknown"],
  ])("rejects %s sessionId with no Dwolla call", async (_label, sessionId) => {
    seedLinkedUser();
    const promise = callTransfer(validData({ sessionId }));
    await expectHttpsError(promise, "invalid-argument", "A session identifier is required");
    expectNoMoneyMovementSideEffects();
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// e. Kill-switch (config/launch.savingsEnabled)
// ─────────────────────────────────────────────────────────────────────────────
describe("e. kill-switch", () => {
  test("savingsEnabled === false → failed-precondition, no side effects", async () => {
    seedLinkedUser();
    db.__setDoc("config/launch", { savingsEnabled: false });
    const promise = callTransfer(validData());
    await expectHttpsError(promise, "failed-precondition", "not currently available");
    expectNoMoneyMovementSideEffects();
  });

  // Inverted 2026-07-24 (founder-authorized). This test previously asserted
  // fail-OPEN. The doc was never written in production, so the savings rail
  // — and Screen9A's SSN/DOB collection — was live while the published
  // Privacy Policy said it was off. A money path must require deliberate
  // enablement, never inherit it from an absent config.
  test("absent config/launch doc → fails CLOSED, no side effects", async () => {
    db.__reset(); // clear the beforeEach precondition entirely
    seedLinkedUser();
    expect(db.__hasDoc("config/launch")).toBe(false);
    const promise = callTransfer(validData());
    await expectHttpsError(promise, "failed-precondition", "not currently available");
    expectNoMoneyMovementSideEffects();
  });

  test("config/launch present but savingsEnabled field missing → fails CLOSED", async () => {
    seedLinkedUser();
    db.__setDoc("config/launch", { someOtherFlag: true });
    const promise = callTransfer(validData());
    await expectHttpsError(promise, "failed-precondition", "not currently available");
    expectNoMoneyMovementSideEffects();
  });

  test("non-boolean savingsEnabled → fails CLOSED", async () => {
    seedLinkedUser();
    db.__setDoc("config/launch", { savingsEnabled: "true" });
    const promise = callTransfer(validData());
    await expectHttpsError(promise, "failed-precondition", "not currently available");
    expectNoMoneyMovementSideEffects();
  });

  test("savingsEnabled === true → proceeds", async () => {
    seedLinkedUser();
    db.__setDoc("config/launch", { savingsEnabled: true });
    const result = await callTransfer(validData());
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });
  });

  // Also inverted 2026-07-24: a Firestore blip must never be the reason
  // money movement or identity collection becomes reachable. Revisit when
  // savings genuinely activates — at that point the doc exists with an
  // explicit value and an outage taking the rail down is the worse failure.
  test("config read failure → fails CLOSED, no side effects", async () => {
    seedLinkedUser();
    db.__failNextGet("config/launch", new Error("firestore unavailable"));
    const promise = callTransfer(validData());
    await expectHttpsError(promise, "failed-precondition", "not currently available");
    expectNoMoneyMovementSideEffects();
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// f. Duplicate-session short-circuit
// ─────────────────────────────────────────────────────────────────────────────
describe("f. duplicate-session short-circuit", () => {
  test.each([["pending"], ["processed"]])(
    "an existing %s transfer for the sessionId returns its id with NO second Dwolla POST",
    async (status) => {
      seedLinkedUser();
      db.__setDoc(`${TRANSFERS_PATH}/existing-${status}`, {
        sessionId: SESSION,
        status,
        amount: 25,
        createdAt: ts(T0 - 10 * 60 * 1000),
      });

      const result = await callTransfer(validData());

      expect(result).toEqual({ success: true, transferId: `existing-${status}` });
      expect(dwolla.__postMock).not.toHaveBeenCalled();
      // Short-circuit sits BEFORE the velocity checks: a replay consumes no slot.
      expect(db.__getDoc(COUNTER_PATH)).toBeUndefined();
      // And no new audit record appeared.
      expect(db.__listDocs(TRANSFERS_PATH)).toEqual([`${TRANSFERS_PATH}/existing-${status}`]);
    }
  );

  test("a terminally-failed transfer does NOT short-circuit — a genuine retry runs", async () => {
    seedLinkedUser();
    db.__setDoc(`${TRANSFERS_PATH}/dead-1`, {
      sessionId: SESSION,
      status: "failed",
      amount: 25,
      createdAt: ts(T0 - 2 * 60 * 60 * 1000),
    });

    const result = await callTransfer(validData());

    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });
    expect(dwolla.__postMock).toHaveBeenCalledTimes(1);
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// g. Velocity limits
// ─────────────────────────────────────────────────────────────────────────────
describe("g. velocity limits", () => {
  function seedRecentTransfers(count) {
    for (let i = 0; i < count; i += 1) {
      db.__setDoc(`${TRANSFERS_PATH}/recent-${i}`, {
        sessionId: `other-session-${i}`,
        status: "processed",
        amount: 5,
        createdAt: ts(T0 - 5 * 60 * 1000),
      });
    }
  }

  test("rolling 1-hour window at limit (10) → resource-exhausted, no Dwolla POST, no slot consumed", async () => {
    seedLinkedUser();
    seedRecentTransfers(10);

    const promise = callTransfer(validData());
    await expectHttpsError(promise, "resource-exhausted", "Too many transfers");

    expect(dwolla.__postMock).not.toHaveBeenCalled();
    // Rolling check precedes the transactional reservation — counter never created.
    expect(db.__getDoc(COUNTER_PATH)).toBeUndefined();
  });

  test("rolling window below limit (9 recent) → transfer proceeds", async () => {
    seedLinkedUser();
    seedRecentTransfers(9);

    const result = await callTransfer(validData());
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });
    expect(dwolla.__postMock).toHaveBeenCalledTimes(1);
  });

  test("transactional counter at limit for the current hour bucket → resource-exhausted, counter NOT incremented, no Dwolla POST", async () => {
    seedLinkedUser();
    db.__setDoc(COUNTER_PATH, { bucket: HOUR_BUCKET, count: 10 });

    const promise = callTransfer(validData());
    await expectHttpsError(promise, "resource-exhausted", "Too many transfers");

    expect(dwolla.__postMock).not.toHaveBeenCalled();
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 10 });
  });

  test("a stale hour bucket resets the counter — transfer proceeds and counter becomes {current bucket, 1}", async () => {
    seedLinkedUser();
    db.__setDoc(COUNTER_PATH, { bucket: HOUR_BUCKET - 1, count: 10 });

    const result = await callTransfer(validData());

    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 1 });
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// h. Idempotency-key construction (R2 salt)
// ─────────────────────────────────────────────────────────────────────────────
describe("h. idempotency key", () => {
  test("first attempt carries the unsalted session-scoped key and the correlationId", async () => {
    seedLinkedUser();

    const result = await callTransfer(validData());
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });

    expect(dwolla.__postMock).toHaveBeenCalledTimes(1);
    const [path, body, headers] = dwolla.__postMock.mock.calls[0];
    expect(path).toBe("transfers");
    expect(headers).toEqual({ "Idempotency-Key": UNSALTED_KEY });
    expect(body._links).toEqual({
      source: { href: SOURCE_URL },
      destination: { href: DEST_URL },
    });
    expect(body.amount).toEqual({ currency: "USD", value: "25.00" });
    expect(body.correlationId).toBe(SESSION);
  });

  test("retry after ONE terminal-failed transfer salts the key with -r1", async () => {
    seedLinkedUser();
    db.__setDoc(`${TRANSFERS_PATH}/dead-1`, {
      sessionId: SESSION,
      status: "failed",
      amount: 25,
      createdAt: ts(T0 - 2 * 60 * 60 * 1000),
    });

    const result = await callTransfer(validData());
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });

    const [, , headers] = dwolla.__postMock.mock.calls[0];
    expect(headers).toEqual({ "Idempotency-Key": `${UNSALTED_KEY}-r1` });
  });

  test("retry after TWO terminal transfers (failed + cancelled) salts the key with -r2", async () => {
    seedLinkedUser();
    db.__setDoc(`${TRANSFERS_PATH}/dead-1`, {
      sessionId: SESSION,
      status: "failed",
      amount: 25,
      createdAt: ts(T0 - 3 * 60 * 60 * 1000),
    });
    db.__setDoc(`${TRANSFERS_PATH}/dead-2`, {
      sessionId: SESSION,
      status: "cancelled",
      amount: 25,
      createdAt: ts(T0 - 2 * 60 * 60 * 1000),
    });

    const result = await callTransfer(validData());
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });

    const [, , headers] = dwolla.__postMock.mock.calls[0];
    expect(headers).toEqual({ "Idempotency-Key": `${UNSALTED_KEY}-r2` });
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// Happy path — full post-POST bookkeeping
// ─────────────────────────────────────────────────────────────────────────────
describe("happy path bookkeeping", () => {
  test("successful transfer writes the audit record, the transferLookup doc, and keeps the velocity slot", async () => {
    seedLinkedUser();

    const result = await callTransfer(validData());
    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });

    // Audit record (status pending, authorization evidence persisted).
    const audit = db.__getDoc(`${TRANSFERS_PATH}/${DEFAULT_TRANSFER_ID}`);
    expect(audit).toMatchObject({
      sessionId: SESSION,
      amount: 25,
      status: "pending",
      type: "dwolla_me_to_me",
      dwollaTransferUrl: DEFAULT_TRANSFER_URL,
      sourceUrl: SOURCE_URL,
      destUrl: DEST_URL,
      authorizationText: validData().authorizationText,
      userId: UID,
    });
    expect(audit.createdAt).toBeInstanceOf(FakeTimestamp);

    // Webhook reverse-lookup doc.
    expect(db.__getDoc(`transferLookup/${DEFAULT_TRANSFER_ID}`)).toMatchObject({
      userId: UID,
      sessionId: SESSION,
    });

    // Velocity slot consumed and NOT released (the transfer happened).
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 1 });

    // No plaidItems seeded → balance check skipped without calling Plaid.
    expect(plaid.__plaidApiMocks.accountsBalanceGet).not.toHaveBeenCalled();
    expect(dwolla.__postMock).toHaveBeenCalledTimes(1);
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// Velocity-slot release on exits where NO transfer happened (F1 accuracy)
// ─────────────────────────────────────────────────────────────────────────────
describe("velocity-slot release on non-transfer exits", () => {
  test("missing user doc → userNotFound, reserved slot handed back", async () => {
    // No user doc seeded.
    const result = await callTransfer(validData());
    expect(result).toEqual({ success: false, error: "userNotFound" });
    expect(dwolla.__postMock).not.toHaveBeenCalled();
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 0 });
  });

  test("missing funding-source URLs → fundingSourcesNotLinked, slot handed back", async () => {
    db.__setDoc(`users/${UID}`, { displayName: "No Rails Yet" });
    const result = await callTransfer(validData());
    expect(result).toEqual({ success: false, error: "fundingSourcesNotLinked" });
    expect(dwolla.__postMock).not.toHaveBeenCalled();
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 0 });
  });

  test("Dwolla POST failure (no transfer created) → requestFailed, slot handed back, no audit docs", async () => {
    seedLinkedUser();
    dwolla.__postMock.mockReset();
    dwolla.__postMock.mockRejectedValue(new Error("ValidationError: something upstream broke"));

    const result = await callTransfer(validData());

    expect(result).toEqual({ success: false, error: "requestFailed" });
    expect(dwolla.__postMock).toHaveBeenCalledTimes(1); // no correlationId retry for generic errors
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 0 });
    expect(db.__listDocs(TRANSFERS_PATH)).toEqual([]);
    expect(db.__hasDoc(`transferLookup/${DEFAULT_TRANSFER_ID}`)).toBe(false);
  });

  test("R1 fail-safe: correlationId rejection retries once WITHOUT it under the SAME idempotency key", async () => {
    seedLinkedUser();
    dwolla.__postMock.mockReset();
    dwolla.__postMock
      .mockRejectedValueOnce(new Error("correlationId not supported for this transfer type"))
      .mockResolvedValueOnce(dwolla.makeDwollaResponse(DEFAULT_TRANSFER_URL));

    const result = await callTransfer(validData());

    expect(result).toEqual({ success: true, transferId: DEFAULT_TRANSFER_ID });
    expect(dwolla.__postMock).toHaveBeenCalledTimes(2);

    const [, firstBody, firstHeaders] = dwolla.__postMock.mock.calls[0];
    const [, retryBody, retryHeaders] = dwolla.__postMock.mock.calls[1];
    expect(firstBody.correlationId).toBe(SESSION);
    expect(retryBody.correlationId).toBeUndefined();
    expect(firstHeaders).toEqual({ "Idempotency-Key": UNSALTED_KEY });
    expect(retryHeaders).toEqual({ "Idempotency-Key": UNSALTED_KEY });

    // The transfer happened — slot stays consumed.
    expect(db.__getDoc(COUNTER_PATH)).toMatchObject({ bucket: HOUR_BUCKET, count: 1 });
  });
});
