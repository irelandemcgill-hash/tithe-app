"use strict";

/**
 * Jest harness for the Tithe Cloud Functions money rail.
 *
 * index.js is loaded UNMODIFIED. Every external boundary — firebase-admin
 * (Firestore), firebase-functions v2, Plaid, Dwolla, dotenv — is swapped for
 * an in-repo mock via moduleNameMapper, so the exported v2 callables run
 * in-process via `.run({ data, auth, rawRequest })` against an in-memory
 * Firestore. No emulator, no network, no real .env.
 */
module.exports = {
  testEnvironment: "node",
  testMatch: ["<rootDir>/__tests__/**/*.test.js"],
  setupFiles: ["<rootDir>/__tests__/helpers/setupEnv.js"],
  clearMocks: false, // mock lifecycles are managed explicitly in beforeEach
  moduleNameMapper: {
    "^dotenv$": "<rootDir>/__tests__/mocks/dotenv.js",
    "^firebase-admin$": "<rootDir>/__tests__/mocks/firebase-admin.js",
    "^firebase-functions/v2/https$": "<rootDir>/__tests__/mocks/firebase-functions-v2-https.js",
    "^firebase-functions/v2/firestore$": "<rootDir>/__tests__/mocks/firebase-functions-v2-firestore.js",
    "^firebase-functions/v2/scheduler$": "<rootDir>/__tests__/mocks/firebase-functions-v2-scheduler.js",
    "^plaid$": "<rootDir>/__tests__/mocks/plaid.js",
    "^dwolla-v2$": "<rootDir>/__tests__/mocks/dwolla-v2.js",
  },
};
