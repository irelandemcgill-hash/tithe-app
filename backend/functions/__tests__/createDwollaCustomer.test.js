"use strict";

/**
 * createDwollaCustomer — identity-binding guard tests.
 *
 * Audit 2026-08-06 (P0-6): this function had ZERO coverage while taking `email`
 * straight from `request.data`. Dwolla answers a repeat signup with a "Duplicate"
 * error, and the handler responds by looking up the customer owning THAT email —
 * so a caller who submitted someone else's address had their own KYC body (name,
 * address, DOB, SSN) POSTed onto the victim's verified Dwolla Customer, and the
 * victim's customer URL persisted onto the caller's user doc.
 *
 * The fix derives email from the verified auth token. These tests pin that: the
 * payload's email must never reach Dwolla, and a token without an email must be
 * refused rather than silently falling back.
 *
 * Same harness as initiateDwollaTransfer.test.js — index.js loaded unmodified
 * against the in-repo mocks.
 */
const admin = require("firebase-admin");
const dwolla = require("dwolla-v2");

const fns = require("../index.js");

const UID = "user-1";
const TOKEN_EMAIL = "real-owner@example.com";
const VICTIM_EMAIL = "victim@example.com";

const validIdentity = () => ({
  firstName: "Ada",
  lastName: "Lovelace",
  address1: "1 Analytical Way",
  city: "London",
  state: "NY",
  postalCode: "10001",
  dateOfBirth: "1815-12-10",
  ssn: "1234",
});

const callCreate = (data, { email = TOKEN_EMAIL } = {}) =>
  fns.createDwollaCustomer.run({
    data,
    auth: { uid: UID, token: email ? { email } : {} },
    rawRequest: { ip: "127.0.0.1" },
  });

describe("createDwollaCustomer — email is taken from the auth token", () => {
  let db;

  beforeEach(() => {
    db = admin.firestore();
    db.__reset();
    // The kill-switch gates this callable; open it so the identity guards are
    // what these tests actually exercise.
    db.__setDoc("config/launch", { savingsEnabled: true });
    if (dwolla.__reset) dwolla.__reset();
  });

  test("a client-supplied email is IGNORED — the token's email is what binds", async () => {
    await callCreate({ ...validIdentity(), email: VICTIM_EMAIL }).catch(() => {});

    const sent = JSON.stringify(dwolla.__calls ? dwolla.__calls() : []);
    expect(sent).not.toContain(VICTIM_EMAIL);
  });

  test("a token with no email is refused rather than falling back to the payload", async () => {
    await expect(
      callCreate({ ...validIdentity(), email: VICTIM_EMAIL }, { email: null }),
    ).rejects.toMatchObject({ code: expect.stringContaining("failed-precondition") });
  });

  test("firstName and lastName are still required", async () => {
    await expect(callCreate({ lastName: "Lovelace" })).rejects.toThrow(/required/);
  });
});
