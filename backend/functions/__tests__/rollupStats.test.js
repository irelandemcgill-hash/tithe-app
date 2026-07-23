// rollupStats + onSessionEvent presence instrumentation (Decision #28 /
// Community spec §2.1): lastSessionAt written server-side on session end,
// practicingThisWeek = distinct members with the signal inside the trailing
// 7 days, demo/reviewer accounts excluded by UID, retired fields deleted.
//
// Rides the same harness as disconnectGoogleCalendar.test.js: index.js loads
// unmodified with every external boundary swapped via moduleNameMapper; the
// scheduled function and the Firestore trigger run in-process via `.run()`.

const admin = require("firebase-admin"); // mapped → __tests__/mocks/firebase-admin.js
const fns = require("../index.js");

const db = admin.__fakeDb;
const Timestamp = admin.firestore.Timestamp;

// Frozen in index.js (REVIEWER_UID + the April-seeded placeholder doc id).
// Hardcoded here so a drive-by change to the exclusion set breaks a test.
const REVIEWER_UID = "2B6YWlf387Wxif7CaCBzKYTlsxq1";
const SEEDED_PLACEHOLDER_UID = "reviewerAppStore001";

const DAY_MS = 24 * 60 * 60 * 1000;
const GLOBAL = "stats/global";

/** A Timestamp `days` days before now, nudged by `skewMs` to keep boundary
 *  tests deterministic against the milliseconds that pass between seeding
 *  and the function's own Date.now(). */
function daysAgo(days, skewMs = 0) {
  return Timestamp.fromMillis(Date.now() - days * DAY_MS + skewMs);
}

function seedUser(uid, lastSessionAt) {
  const doc = { displayName: `Member ${uid}` };
  if (lastSessionAt !== undefined) doc.lastSessionAt = lastSessionAt;
  db.__setDoc(`users/${uid}`, doc);
}

function runRollup() {
  return fns.rollupStats.run({});
}

function sessionEndEvent(uid, eventId) {
  const nowMs = Date.now();
  return {
    params: { uid, eventId },
    data: {
      after: {
        data: () => ({
          type: "end",
          timestamp: Timestamp.fromMillis(nowMs),
          sessionStartTimestamp: Timestamp.fromMillis(nowMs - 25 * 60 * 1000),
        }),
      },
    },
  };
}

function sessionStartEvent(uid, eventId) {
  return {
    params: { uid, eventId },
    data: {
      after: {
        data: () => ({ type: "start", timestamp: Timestamp.fromMillis(Date.now()) }),
      },
    },
  };
}

beforeEach(() => {
  db.__reset();
});

describe("onSessionEvent — lastSessionAt instrumentation", () => {
  test("an end event stamps lastSessionAt (server timestamp) and clears isInSession", async () => {
    db.__setDoc("users/u1", { displayName: "Member u1", isInSession: true });

    await fns.onSessionEvent.run(sessionEndEvent("u1", "e1"));

    const user = db.__getDoc("users/u1");
    expect(user.isInSession).toBe(false);
    // serverTimestamp sentinel resolved by the write path — a real instant,
    // never a client-supplied value.
    expect(typeof user.lastSessionAt.toMillis).toBe("function");
    expect(Math.abs(user.lastSessionAt.toMillis() - Date.now())).toBeLessThan(10_000);
  });

  test("kept and broken sessions are indistinguishable — the same end event, the same stamp", async () => {
    // The client emits type:"end" from completeNaturally, confirmTitheAndExit,
    // and the wellbeing early exit alike. There is no outcome field for this
    // trigger to branch on (brand law §6.3) — one event shape covers all.
    db.__setDoc("users/u2", { displayName: "Member u2", isInSession: true });

    await fns.onSessionEvent.run(sessionEndEvent("u2", "e-broken"));

    expect(db.__getDoc("users/u2").lastSessionAt).toBeDefined();
  });

  test("a start event does NOT stamp lastSessionAt (practicing means practiced — end-only)", async () => {
    db.__setDoc("users/u3", { displayName: "Member u3" });

    await fns.onSessionEvent.run(sessionStartEvent("u3", "e2"));

    const user = db.__getDoc("users/u3");
    expect(user.isInSession).toBe(true);
    expect(user.lastSessionAt).toBeUndefined();
  });
});

describe("rollupStats — practicingThisWeek windowing", () => {
  test("counts distinct members with lastSessionAt inside the trailing 7 days", async () => {
    seedUser("in-1", daysAgo(1));
    seedUser("in-2", daysAgo(6));
    seedUser("out-old", daysAgo(8));
    seedUser("never"); // no lastSessionAt at all

    await runRollup();

    expect(db.__getDoc(GLOBAL).practicingThisWeek).toBe(2);
  });

  test("the 7-day boundary is inclusive on the inside edge", async () => {
    seedUser("edge-in", daysAgo(7, +60_000)); // 7 days ago + 60s → inside
    seedUser("edge-out", daysAgo(7, -60_000)); // 7 days ago − 60s → outside

    await runRollup();

    expect(db.__getDoc(GLOBAL).practicingThisWeek).toBe(1);
  });

  test("writes a truthful zero when no member has practiced (the client hides zero)", async () => {
    seedUser("dormant", daysAgo(30));

    await runRollup();

    const global = db.__getDoc(GLOBAL);
    expect(global.practicingThisWeek).toBe(0);
    expect(global.updatedAt).toBeDefined();
  });
});

describe("rollupStats — demo/reviewer exclusion", () => {
  test("excludes the keepAliveReviewer account by UID even when in-window", async () => {
    seedUser(REVIEWER_UID, daysAgo(0, -1000));
    seedUser("real-member", daysAgo(2));

    await runRollup();

    expect(db.__getDoc(GLOBAL).practicingThisWeek).toBe(1);
  });

  test("excludes the April-seeded placeholder doc id", async () => {
    seedUser(SEEDED_PLACEHOLDER_UID, daysAgo(1));
    seedUser("real-member", daysAgo(1));

    await runRollup();

    expect(db.__getDoc(GLOBAL).practicingThisWeek).toBe(1);
  });

  test("exclusion is by UID, not display name — a member named like the reviewer still counts", async () => {
    db.__setDoc("users/member-named-app-review", {
      displayName: "App Review",
      lastSessionAt: daysAgo(1),
    });

    await runRollup();

    expect(db.__getDoc(GLOBAL).practicingThisWeek).toBe(1);
  });
});

describe("rollupStats — retired fields and retained totals", () => {
  test("deletes liveMemberCount and activeMemberCount residue from stats/global", async () => {
    db.__setDoc(GLOBAL, {
      totalHoursFocused: 999,
      totalRedirected: 3800,
      totalSessions: 120,
      liveMemberCount: 12, // dev-era residue (April seed / keepAlive inflation)
      activeMemberCount: 47, // dev-era residue (field never truthfully computed)
    });

    await runRollup();

    const global = db.__getDoc(GLOBAL);
    expect(global.liveMemberCount).toBeUndefined();
    expect(global.activeMemberCount).toBeUndefined();
    // Retained totals survive the retirement pass untouched.
    expect(global.totalHoursFocused).toBe(999);
    expect(global.totalRedirected).toBe(3800);
    expect(global.totalSessions).toBe(120);
    expect(global.practicingThisWeek).toBe(0);
  });

  test("still aggregates shard deltas into totals and resets the shards", async () => {
    db.__setDoc(GLOBAL, { totalHoursFocused: 10, totalRedirected: 100, totalSessions: 5 });
    db.__setDoc("stats/shards/shards/shard_0", { hoursDelta: 2, redirectDelta: 25, sessionDelta: 3 });
    db.__setDoc("stats/shards/shards/shard_1", { hoursDelta: 1, redirectDelta: 0, sessionDelta: 1 });

    await runRollup();

    const global = db.__getDoc(GLOBAL);
    expect(global.totalHoursFocused).toBe(13);
    expect(global.totalRedirected).toBe(125);
    expect(global.totalSessions).toBe(9);
    expect(db.__getDoc("stats/shards/shards/shard_0")).toEqual({
      hoursDelta: 0, redirectDelta: 0, sessionDelta: 0,
    });
    expect(db.__getDoc("stats/shards/shards/shard_1")).toEqual({
      hoursDelta: 0, redirectDelta: 0, sessionDelta: 0,
    });
  });

  test("end-to-end: a session end today is counted by the next rollup", async () => {
    db.__setDoc("users/member-e2e", { displayName: "Member", isInSession: true });

    await fns.onSessionEvent.run(sessionEndEvent("member-e2e", "e-e2e"));
    await runRollup();

    expect(db.__getDoc(GLOBAL).practicingThisWeek).toBe(1);
  });
});
