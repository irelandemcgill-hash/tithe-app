// disconnectGoogleCalendar — the member-facing Google disconnect control.
// Rides the same harness as initiateDwollaTransfer.test.js: index.js loads
// unmodified with every external boundary swapped via moduleNameMapper.
// Google's revocation endpoint is reached via global fetch, stubbed here.

const admin = require("firebase-admin"); // mapped → __tests__/mocks/firebase-admin.js
const fns = require("../index.js");

const db = admin.__fakeDb;

const UID = "user-gcal-1";
const INTEGRATION_PATH = `users/${UID}/integrations/googleCalendar`;

beforeEach(() => {
  db.__reset();
  global.fetch = jest.fn().mockResolvedValue({ ok: true, status: 200 });
});

afterEach(() => {
  delete global.fetch;
});

function call(auth = { uid: UID }) {
  return fns.disconnectGoogleCalendar.run({ data: {}, auth, rawRequest: {} });
}

describe("disconnectGoogleCalendar", () => {
  test("rejects unauthenticated calls and touches nothing", async () => {
    await expect(call(null)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(global.fetch).not.toHaveBeenCalled();
  });

  test("idempotent no-op when no integration exists", async () => {
    const res = await call();
    expect(res).toEqual({ success: true, revoked: false });
    expect(global.fetch).not.toHaveBeenCalled();
  });

  test("revokes the stored token at Google and deletes the doc", async () => {
    db.__setDoc(INTEGRATION_PATH, {
      refreshToken: "rt-secret-123",
      titheCalendarId: "cal-1",
    });

    const res = await call();

    expect(res).toEqual({ success: true, revoked: true });
    expect(global.fetch).toHaveBeenCalledTimes(1);
    const [url, opts] = global.fetch.mock.calls[0];
    expect(url).toBe("https://oauth2.googleapis.com/revoke");
    expect(String(opts.body)).toContain("rt-secret-123");
    expect(db.__getDoc(INTEGRATION_PATH)).toBeUndefined();
  });

  test("still deletes the stored copy when Google returns non-OK (already-invalid token)", async () => {
    db.__setDoc(INTEGRATION_PATH, { refreshToken: "rt-dead", titheCalendarId: "cal-1" });
    global.fetch.mockResolvedValue({ ok: false, status: 400 });

    const res = await call();

    expect(res).toEqual({ success: true, revoked: false });
    expect(db.__getDoc(INTEGRATION_PATH)).toBeUndefined();
  });

  test("still deletes the stored copy when the revoke call throws (network)", async () => {
    db.__setDoc(INTEGRATION_PATH, { refreshToken: "rt-x", titheCalendarId: "cal-1" });
    global.fetch.mockRejectedValue(new Error("network down"));

    const res = await call();

    expect(res).toEqual({ success: true, revoked: false });
    expect(db.__getDoc(INTEGRATION_PATH)).toBeUndefined();
  });

  test("doc without a refreshToken deletes cleanly without calling Google", async () => {
    db.__setDoc(INTEGRATION_PATH, { titheCalendarId: "cal-1" });

    const res = await call();

    expect(res).toEqual({ success: true, revoked: false });
    expect(global.fetch).not.toHaveBeenCalled();
    expect(db.__getDoc(INTEGRATION_PATH)).toBeUndefined();
  });
});
