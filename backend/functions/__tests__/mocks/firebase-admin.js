"use strict";

/**
 * firebase-admin mock.
 *
 * index.js uses `admin.firestore` BOTH as a function (`admin.firestore()` →
 * db) and as a namespace (`admin.firestore.Timestamp`, `admin.firestore
 * .FieldValue`), so the exported `firestore` is a function with those statics
 * attached.
 *
 * A single FakeFirestore instance is shared between index.js and the test
 * file (both resolve "firebase-admin" to this module inside one Jest module
 * registry), exposed as `__fakeDb` for seeding/asserting.
 */
const { FakeFirestore, FakeTimestamp, FieldValue } = require("../helpers/fakeFirestore");

const fakeDb = new FakeFirestore();

function firestore() {
  return fakeDb;
}
firestore.Timestamp = FakeTimestamp;
firestore.FieldValue = FieldValue;

module.exports = {
  initializeApp: () => ({ name: "[MOCK-APP]" }),
  app: () => ({ name: "[MOCK-APP]" }),
  firestore,
  // Loud stubs: the money-path tests must never reach Firebase Auth admin
  // APIs. If a future test does, fail with a clear message instead of
  // silently succeeding.
  auth: () => ({
    getUser: async () => {
      throw new Error("firebase-admin mock: auth().getUser is not stubbed in this harness");
    },
    deleteUser: async () => {
      throw new Error("firebase-admin mock: auth().deleteUser is not stubbed in this harness");
    },
  }),
  __fakeDb: fakeDb,
};
