"use strict";

// FD-127(5), 2026-09-20. `firestore.rules` (pre-fix `:36-37`) had a single `allow write`
// whose condition called `request.resource.data.diff(resource.data)`. On a CREATE,
// `resource` is null, so the expression errors and the write is DENIED. The first
// sign-in mirror (AuthService.swift:352-360) is exactly that — a `setData` guarded on
// `doc.exists == false`, i.e. a create — so it failed silently and invites fell back to
// "Tithe User" (index.js's `fromDisplayName` fallback, ~:1015).
//
// The fix splits `allow write` into `allow create` (blocklist evaluated against
// `request.resource.data.keys()`, since on a create every key IS an affected key) and
// `allow update` (the pre-existing `diff(resource.data).affectedKeys()` expression,
// byte-identical to before). `allow delete: if false` makes explicit what the old
// expression already did by accident (it errored on delete too, since `request.resource`
// is also absent there).
//
// *** NAMED MUTANT (users-create-branch-gone) — delete the `allow create` rule: dies on
//     the first assertion below. ***
//
// Run via `npm run test:rules` from `backend/` (wraps this suite in
// `firebase emulators:exec --only firestore`), or directly with the Firestore emulator
// already running on the port firebase.json names. NOT RUN in this environment — no
// Java runtime, no `firebase` CLI, no node_modules in this folder (see task-8-report.md).

const fs = require("fs");
const path = require("path");
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require("@firebase/rules-unit-testing");
const { doc, getDoc, setDoc, updateDoc, deleteDoc, serverTimestamp } = require("firebase/firestore");

const PROJECT_ID = "tithe-rules-test";
const RULES_PATH = path.join(__dirname, "..", "firestore.rules");

let testEnv;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: fs.readFileSync(RULES_PATH, "utf8"),
      host: "127.0.0.1",
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

afterEach(async () => {
  await testEnv.clearFirestore();
});

// The full server-managed deny-list, copied verbatim from `firestore.rules` — kept as
// ONE array so this table and the rule can be compared by eye instead of retyped and
// drifting apart. Each entry gets its own create-time assertion below.
const SERVER_MANAGED_KEYS_WITH_SAMPLE_VALUES = [
  ["isInSession", true],
  ["plaidNeedsRelink", true],
  ["plaidRelinkItemId", "item-1"],
  ["plaidRelinkReason", "ITEM_LOGIN_REQUIRED"],
  ["plaidRelinkAt", serverTimestamp()],
  ["plaidPendingDisconnect", true],
  ["plaidDisconnectReason", "revoked"],
  ["plaidDisconnectTime", serverTimestamp()],
  ["plaidDisconnectItemId", "item-1"],
  ["dwollaCustomerUrl", "https://api.dwolla.com/customers/1"],
  ["dwollaCustomerStatus", "verified"],
  ["dwollaCustomerType", "personal"],
  ["dwollaSourceFundingUrl", "https://api.dwolla.com/funding-sources/1"],
  ["dwollaDestFundingUrl", "https://api.dwolla.com/funding-sources/2"],
  ["identityVerified", true],
  ["identityMatchScores", { name: 1 }],
  ["titheAmount", 1],
  ["titheMethod", "future"],
];

describe("users/{uid} — create (the first-sign-in mirror)", () => {
  test("a member can create their own profile on first sign-in", async () => {
    const db = testEnv.authenticatedContext("alice").firestore();
    await assertSucceeds(
      setDoc(doc(db, "users/alice"), {
        displayName: "Alice",
        email: "a@example.com",
        createdAt: serverTimestamp(),
      })
    );
  });

  test.each(SERVER_MANAGED_KEYS_WITH_SAMPLE_VALUES)(
    "still refuses a create that carries the server-managed field %s",
    async (key, value) => {
      const db = testEnv.authenticatedContext("bob").firestore();
      await assertFails(
        setDoc(doc(db, "users/bob"), { displayName: "Bob", [key]: value })
      );
    }
  );

  test("still refuses another member's document", async () => {
    const db = testEnv.authenticatedContext("bob").firestore();
    await assertFails(setDoc(doc(db, "users/alice"), { displayName: "Mallory" }));
  });

  test("still refuses an unauthenticated create", async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(setDoc(doc(db, "users/alice"), { displayName: "Alice" }));
  });
});

describe("users/{uid} — update (unchanged blocklist)", () => {
  test("leaves the update blocklist exactly as it was", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), "users/carol"), {
        displayName: "Carol",
        isInSession: false,
      })
    );
    const db = testEnv.authenticatedContext("carol").firestore();
    await assertSucceeds(updateDoc(doc(db, "users/carol"), { displayName: "Carol R" }));
    await assertFails(updateDoc(doc(db, "users/carol"), { isInSession: true }));
  });

  test("still refuses another member's update", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), "users/carol"), { displayName: "Carol" })
    );
    const db = testEnv.authenticatedContext("mallory").firestore();
    await assertFails(updateDoc(doc(db, "users/carol"), { displayName: "Mallory" }));
  });
});

describe("users/{uid} — invite limits are server-managed (FD-129(b))", () => {
  test("a member cannot raise their own invite limit or count", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), "users/carol"), {
        displayName: "Carol",
        inviteCount: 0,
        inviteLimit: 3,
      })
    );
    const db = testEnv.authenticatedContext("carol").firestore();
    await assertFails(updateDoc(doc(db, "users/carol"), { inviteLimit: 999 }));
    await assertFails(updateDoc(doc(db, "users/carol"), { inviteCount: 999 }));
    // An ordinary field beside them still writes.
    await assertSucceeds(updateDoc(doc(db, "users/carol"), { displayName: "Carol R" }));
  });

  test("a first-sign-in create cannot carry them either", async () => {
    const db = testEnv.authenticatedContext("dave").firestore();
    await assertFails(setDoc(doc(db, "users/dave"), { displayName: "Dave", inviteLimit: 999 }));
  });
});

describe("users/{uid} — read (unchanged, owner-only)", () => {
  test("a member can read their own document", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), "users/carol"), { displayName: "Carol" })
    );
    const db = testEnv.authenticatedContext("carol").firestore();
    await assertSucceeds(getDoc(doc(db, "users/carol")));
  });

  test("a member cannot read another member's document", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), "users/carol"), { displayName: "Carol" })
    );
    const db = testEnv.authenticatedContext("mallory").firestore();
    await assertFails(getDoc(doc(db, "users/carol")));
  });
});

describe("users/{uid} — delete (pinned as found: denied before and after)", () => {
  test("the owner cannot delete their own document", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), "users/carol"), { displayName: "Carol" })
    );
    const db = testEnv.authenticatedContext("carol").firestore();
    await assertFails(deleteDoc(doc(db, "users/carol")));
  });
});
