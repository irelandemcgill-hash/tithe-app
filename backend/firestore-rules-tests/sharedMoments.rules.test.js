"use strict";

// Firestore Security Rules emulator tests — the sharedMoments + momentReports
// collections added for the Community peer feed (J.2 override / spec §6,
// K.8/K.9). This is Task 2's ONLY real security-review surface: the rules
// file is the actual, deployed backend/firestore.rules, loaded verbatim
// (never a paraphrase) and exercised against a real (locally-run) Firestore
// emulator via @firebase/rules-unit-testing — no admin-SDK bypass anywhere
// in this suite, so a passing test means the rule as WRITTEN, not as
// intended, produces the right outcome.
//
// Run via `npm run test:rules` from backend/ (wraps this suite in
// `firebase emulators:exec --only firestore`), or directly with the
// Firestore emulator already running on the port firebase.json names.

const fs = require("fs");
const path = require("path");
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require("@firebase/rules-unit-testing");
const { doc, getDoc, setDoc, deleteDoc, serverTimestamp, collection, addDoc } = require("firebase/firestore");

const PROJECT_ID = "tithe-rules-test";
const RULES_PATH = path.join(__dirname, "..", "firestore.rules");

const AUTHOR_UID = "author-uid";
const OTHER_UID = "other-uid";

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

/** A valid, complete structured-share write — the exact enumeration from
 * SharedMoment.swift / the rules' `keys().hasOnly([...])`. Tests mutate a
 * copy of this rather than re-deriving the shape each time, so a shared
 * fixture drift shows up as one failing assertion, not eight. */
function validMomentData(overrides = {}) {
  return {
    authorUID: AUTHOR_UID,
    firstName: "Alex",
    durationMinutes: 25,
    pathLabel: "Future",
    sharedAt: serverTimestamp(),
    sourceSessionID: "session-123",
    reportCount: 0,
    isHidden: false,
    ...overrides,
  };
}

describe("sharedMoments — read", () => {
  test("any authenticated member can read the feed", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "sharedMoments/m1"), {
        authorUID: AUTHOR_UID, firstName: "Alex", durationMinutes: 25,
        pathLabel: "Future", sharedAt: new Date(), sourceSessionID: "s1",
        reportCount: 0, isHidden: false,
      });
    });
    const reader = testEnv.authenticatedContext(OTHER_UID);
    await assertSucceeds(getDoc(doc(reader.firestore(), "sharedMoments/m1")));
  });

  test("an unauthenticated caller cannot read the feed", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "sharedMoments/m1"), {
        authorUID: AUTHOR_UID, firstName: "Alex", durationMinutes: 25,
        pathLabel: "Future", sharedAt: new Date(), sourceSessionID: "s1",
        reportCount: 0, isHidden: false,
      });
    });
    const anon = testEnv.unauthenticatedContext();
    await assertFails(getDoc(doc(anon.firestore(), "sharedMoments/m1")));
  });
});

describe("sharedMoments — private records stay owner-only (unchanged by this addition)", () => {
  test("an authenticated member cannot read another member's private user record", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), `users/${AUTHOR_UID}`), {
        displayName: "Alex", email: "alex@example.com",
      });
    });
    const reader = testEnv.authenticatedContext(OTHER_UID);
    await assertFails(getDoc(doc(reader.firestore(), `users/${AUTHOR_UID}`)));
  });

  test("a member CAN read their own private user record", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), `users/${AUTHOR_UID}`), {
        displayName: "Alex", email: "alex@example.com",
      });
    });
    const owner = testEnv.authenticatedContext(AUTHOR_UID);
    await assertSucceeds(getDoc(doc(owner.firestore(), `users/${AUTHOR_UID}`)));
  });
});

describe("sharedMoments — create", () => {
  test("the author can create their own structured moment", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertSucceeds(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData())
    );
  });

  test("a member cannot write a moment authored as someone else", async () => {
    const impostor = testEnv.authenticatedContext(OTHER_UID);
    await assertFails(
      setDoc(doc(impostor.firestore(), "sharedMoments/m1"), validMomentData({ authorUID: AUTHOR_UID }))
    );
  });

  test("cannot write fields outside the four-field public enumeration — a fifth field is rejected", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    // Mutant that must die: widening keys().hasOnly to allow this write.
    await assertFails(
      setDoc(
        doc(author.firestore(), "sharedMoments/m1"),
        validMomentData({ amountText: "$25 to savings" })
      )
    );
  });

  test("cannot omit a required field from the enumeration", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    const data = validMomentData();
    delete data.pathLabel;
    await assertFails(setDoc(doc(author.firestore(), "sharedMoments/m1"), data));
  });

  test("pathLabel outside the allowlist is rejected — no cause/goal name leaks through", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData({ pathLabel: "Doctors Without Borders" }))
    );
  });

  test("an empty firstName is rejected", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData({ firstName: "" }))
    );
  });

  test("a non-zero reportCount at create time is rejected — a client can never seed its own report count", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData({ reportCount: 1 }))
    );
  });

  test("isHidden true at create time is rejected", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData({ isHidden: true }))
    );
  });

  test("an unauthenticated caller cannot create a moment", async () => {
    const anon = testEnv.unauthenticatedContext();
    await assertFails(setDoc(doc(anon.firestore(), "sharedMoments/m1"), validMomentData()));
  });

  test("durationMinutes above 1440 (24h) is rejected — a session cannot exceed one day", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData({ durationMinutes: 1441 }))
    );
  });

  test("durationMinutes at exactly 1440 (24h) is accepted — the boundary itself is valid", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertSucceeds(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), validMomentData({ durationMinutes: 1440 }))
    );
  });

  // sharedAt spoofing (Task 2 review finding #3): the rule requires
  // `sharedAt == request.time`, which only the `serverTimestamp()` sentinel
  // satisfies — a client-chosen literal Date, whether in the past or the
  // future, must be rejected. `validMomentData()` normally uses
  // `serverTimestamp()`; these two tests override it with a literal to
  // exercise the negative case the review brief named as untested.
  test("a client-supplied past timestamp for sharedAt is rejected (spoofing)", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(
        doc(author.firestore(), "sharedMoments/m1"),
        validMomentData({ sharedAt: new Date("2020-01-01T00:00:00Z") })
      )
    );
  });

  test("a client-supplied future timestamp for sharedAt is rejected (spoofing)", async () => {
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(
        doc(author.firestore(), "sharedMoments/m1"),
        validMomentData({ sharedAt: new Date("2099-01-01T00:00:00Z") })
      )
    );
  });
});

describe("sharedMoments — update (none allowed, ever, from a client)", () => {
  test("the author cannot update their own posted moment", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "sharedMoments/m1"), {
        authorUID: AUTHOR_UID, firstName: "Alex", durationMinutes: 25,
        pathLabel: "Future", sharedAt: new Date(), sourceSessionID: "s1",
        reportCount: 0, isHidden: false,
      });
    });
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), { durationMinutes: 999 }, { merge: true })
    );
  });

  test("a client can never soften its own report count via update", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "sharedMoments/m1"), {
        authorUID: AUTHOR_UID, firstName: "Alex", durationMinutes: 25,
        pathLabel: "Future", sharedAt: new Date(), sourceSessionID: "s1",
        reportCount: 3, isHidden: true,
      });
    });
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertFails(
      setDoc(doc(author.firestore(), "sharedMoments/m1"), { reportCount: 0, isHidden: false }, { merge: true })
    );
  });
});

describe("sharedMoments — delete (unshare)", () => {
  test("the author can delete their own moment at any time", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "sharedMoments/m1"), {
        authorUID: AUTHOR_UID, firstName: "Alex", durationMinutes: 25,
        pathLabel: "Future", sharedAt: new Date(), sourceSessionID: "s1",
        reportCount: 0, isHidden: false,
      });
    });
    const author = testEnv.authenticatedContext(AUTHOR_UID);
    await assertSucceeds(deleteDoc(doc(author.firestore(), "sharedMoments/m1")));
  });

  test("a member cannot delete someone else's moment", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "sharedMoments/m1"), {
        authorUID: AUTHOR_UID, firstName: "Alex", durationMinutes: 25,
        pathLabel: "Future", sharedAt: new Date(), sourceSessionID: "s1",
        reportCount: 0, isHidden: false,
      });
    });
    const impostor = testEnv.authenticatedContext(OTHER_UID);
    await assertFails(deleteDoc(doc(impostor.firestore(), "sharedMoments/m1")));
  });
});

describe("momentReports — write-only for the reporter, no client read", () => {
  test("an authenticated member can file a report naming themself as reporter", async () => {
    const reporter = testEnv.authenticatedContext(OTHER_UID);
    await assertSucceeds(
      addDoc(collection(reporter.firestore(), "momentReports"), {
        reporterUID: OTHER_UID,
        momentId: "m1",
        reportedAt: serverTimestamp(),
      })
    );
  });

  test("a member cannot file a report claiming to be someone else", async () => {
    const impostor = testEnv.authenticatedContext(OTHER_UID);
    await assertFails(
      addDoc(collection(impostor.firestore(), "momentReports"), {
        reporterUID: AUTHOR_UID,
        momentId: "m1",
        reportedAt: serverTimestamp(),
      })
    );
  });

  test("no client — not even the reporter — can read momentReports", async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "momentReports/r1"), {
        reporterUID: OTHER_UID, momentId: "m1", reportedAt: new Date(),
      });
    });
    const reporter = testEnv.authenticatedContext(OTHER_UID);
    await assertFails(getDoc(doc(reporter.firestore(), "momentReports/r1")));
  });

  // momentId size cap (Task 2 review finding #1): bounded to the Firestore
  // auto-ID length (20 chars) — the only shape `report(momentId:)` ever
  // passes, since `sharedMoments` documents are always created via
  // `.collection("sharedMoments").document()` with no explicit path.
  test("a momentId at the 20-char auto-ID length is accepted", async () => {
    const reporter = testEnv.authenticatedContext(OTHER_UID);
    await assertSucceeds(
      addDoc(collection(reporter.firestore(), "momentReports"), {
        reporterUID: OTHER_UID,
        momentId: "a".repeat(20),
        reportedAt: serverTimestamp(),
      })
    );
  });

  test("an oversized momentId (21 chars) is rejected", async () => {
    const reporter = testEnv.authenticatedContext(OTHER_UID);
    await assertFails(
      addDoc(collection(reporter.firestore(), "momentReports"), {
        reporterUID: OTHER_UID,
        momentId: "a".repeat(21),
        reportedAt: serverTimestamp(),
      })
    );
  });
});
