# Fork 1: Backend Cloud Functions (F1 + F2)

**Copy everything below into a fresh Claude Code session at the project root.**

---

You are picking up a piece of in-progress work on Tithe, a native SwiftUI iOS app at `/Users/irelandmcgill/Tithe/`. The main session is executing Phase A (consequence integrity + accessibility fixes) on the iOS side. Your job is the backend half of an unrelated feature so we can ship in parallel without merge conflicts.

## What you're shipping

**Limited Invite System** — the Community feature gates new connections via invite tokens. Today, an invite token can be generated unlimited times. We're moving to a scarcity model:

- Each user gets **3 invite tokens** at the time their account becomes invite-eligible
- Each `generateInviteToken` call decrements the inviter's `inviteCount` by 1
- When the count hits 0, the Cloud Function rejects further generation requests
- When an invitee completes their **first session** (proof of activation), the inviter's count is replenished by 1, capped at `inviteLimit`
- Both `inviteCount` and `inviteLimit` are stored on the user's Firestore document so the iOS client can display "N of 3 invites remaining"

The iOS-side integration will happen in the main session later. You are only doing the backend.

## File you're touching

`/Users/irelandmcgill/Tithe/backend/functions/index.js` — Firebase Cloud Functions (Node.js 22, v2 callable functions API). Three functions are relevant: `generateInviteToken`, `resolveInviteToken`, `onSessionEvent`. Read these end-to-end before changing anything to understand the existing connection-establishment flow, the `users/{uid}/connections/{toUid}` subcollection shape, and how `onSessionEvent` is currently invoked.

## Schema changes

**Firestore: `users/{uid}` document**
- `inviteCount: number` — invites remaining (default 3 on first read for legacy users without the field)
- `inviteLimit: number` — max (always 3; stored so we can change it later without redeploying clients)

**Firestore: `users/{fromUid}/connections/{toUid}` document**
- `hasReplenished: boolean` — false at connection time; flipped to true when the invitee's first session triggers replenishment. Prevents double-counting if the invitee logs multiple sessions before we've flagged the doc.

## Changes by function

### 1. `generateInviteToken`

After resolving `fromDisplayName`, before generating the token:

```js
const userSnap = await db.collection('users').doc(uid).get();
const userData = userSnap.data() || {};
const inviteCount = typeof userData.inviteCount === 'number' ? userData.inviteCount : 3;
const inviteLimit = typeof userData.inviteLimit === 'number' ? userData.inviteLimit : 3;

if (inviteCount <= 0) {
  throw new HttpsError('resource-exhausted', 'invite-limit-reached');
}
```

After the token is successfully written and before returning, decrement atomically. **Use a transaction** to prevent races on simultaneous calls from the same device:

```js
await db.runTransaction(async (tx) => {
  const docRef = db.collection('users').doc(uid);
  const snap = await tx.get(docRef);
  const current = typeof snap.data()?.inviteCount === 'number' ? snap.data().inviteCount : 3;
  if (current <= 0) {
    throw new HttpsError('resource-exhausted', 'invite-limit-reached');
  }
  tx.update(docRef, {
    inviteCount: current - 1,
    inviteLimit: typeof snap.data()?.inviteLimit === 'number' ? snap.data().inviteLimit : 3,
  });
});
```

Why the transaction: a `FieldValue.increment(-1)` is atomic but does not let you read-check before write. The cap must be enforced in a read-then-write.

### 2. `resolveInviteToken`

After the batch commit that creates the bidirectional connection docs, set `hasReplenished: false` on the inviter's connection doc to the invitee:

```js
await db.collection('users').doc(fromUid)
  .collection('connections').doc(toUid)
  .update({ hasReplenished: false });
```

This flags the connection as eligible for one-time replenishment when the invitee's first session lands.

### 3. `onSessionEvent` — add first-session replenishment

In the `type === 'end'` branch, after existing session-end logic:

```js
// Check if this is the user's first completed session
const sessionsSnap = await db.collection('users').doc(uid)
  .collection('sessions')
  .where('outcome', '==', 'completed')
  .count()
  .get();

const completedCount = sessionsSnap.data().count;
if (completedCount !== 1) return; // not first session

// Find any inviter connections eligible for replenishment
const myConnections = await db.collection('users').doc(uid)
  .collection('connections')
  .get();

for (const connDoc of myConnections.docs) {
  const inviterUid = connDoc.id;
  const inviterConnRef = db.collection('users').doc(inviterUid)
    .collection('connections').doc(uid);
  const inviterConn = await inviterConnRef.get();

  if (!inviterConn.exists) continue;
  if (inviterConn.data().hasReplenished === true) continue;
  if (inviterConn.data().hasReplenished === undefined) continue; // legacy connections without flag are not eligible

  // Replenish, capped at inviteLimit, in a transaction
  await db.runTransaction(async (tx) => {
    const inviterRef = db.collection('users').doc(inviterUid);
    const inviterSnap = await tx.get(inviterRef);
    const currentCount = typeof inviterSnap.data()?.inviteCount === 'number' ? inviterSnap.data().inviteCount : 3;
    const limit = typeof inviterSnap.data()?.inviteLimit === 'number' ? inviterSnap.data().inviteLimit : 3;
    const newCount = Math.min(currentCount + 1, limit);
    tx.update(inviterRef, { inviteCount: newCount });
    tx.update(inviterConnRef, { hasReplenished: true });
  });
}
```

The "first session" check must use the session subcollection count, not a derived flag, because `totalSessions` on the user's stats document can race with this trigger.

## Edge cases you must handle

1. **Existing users with no `inviteCount` field** — default to 3 in both functions. Do not run a backfill migration; lazy initialization on first generate is fine.
2. **Race on simultaneous generate** — transaction handles this. Verify with a brief comment in code.
3. **Replenishment cap** — must be `Math.min(current + 1, limit)`, not unconditional increment.
4. **Legacy connections without `hasReplenished` field** — skip them. Do not retroactively replenish for connections established before this feature shipped. The check `hasReplenished === undefined` handles this.
5. **Concurrent first-session detection** — if the same invitee somehow triggers `onSessionEvent` twice for the same first session (network retry, etc.), the transaction on `hasReplenished` makes the second call a no-op. Verify.
6. **User deletes account** — `deleteAccount` Cloud Function already wipes the `connections` subcollection. No orphan handling needed.

## Testing strategy

You can't actually deploy without my approval, but you can:

1. **Unit-ish tests** — if there's a `backend/functions/test/` directory, add tests that mock Firestore and verify the cap + transaction + replenishment logic.
2. **Local emulator** — if Firebase emulator is configured, run end-to-end:
   - User A generates 3 invites successfully
   - User A's 4th generate throws `resource-exhausted`
   - User B redeems one of A's tokens, completes a session
   - User A's `inviteCount` increments to 1 (not 4 — capped)
3. **Static review** — at minimum, walk through the code and verify each edge case above is handled.

## What you must NOT do

- Do not touch any Swift files. The iOS-side `CommunityService` and `InviteLinkView` changes belong to the main session.
- Do not deploy Cloud Functions. Commit only.
- Do not modify other Cloud Functions (`generateInviteToken`, `resolveInviteToken`, `onSessionEvent` are the only ones in scope; if you find dependencies that need touching, surface them in your final report rather than silently editing).
- Do not run a Firestore migration script for existing users. Lazy defaults are the design.

## Deliverables

1. Modified `backend/functions/index.js` with all three function changes
2. New tests if `backend/functions/test/` exists; skip otherwise
3. A short report at the end:
   - What you changed (function-level summary)
   - Edge cases verified
   - Any unresolved questions for the main session

## Commit cadence

Single commit at the end:
```
feat(backend): enforce invite cap and add first-session replenishment

- generateInviteToken: enforce 3-invite cap via transaction
- resolveInviteToken: flag connections for one-time replenishment
- onSessionEvent: replenish inviter count on invitee's first session

Server-side authoritative. Client display lives in the main session work.
```

Branch off `main` at the current HEAD (`c511502`). Do not push; the main session merges and pushes after Phase A completes.

## Reference context

- Tithe is "presence infrastructure" — not a focus app. The invite scarcity is part of an intentional friction strategy, not a growth lever.
- The brand framework: friction is the product. Limits create discernment. We are not trying to maximize invite throughput.
- 2026 luxury landscape research informs this — invite scarcity is a "proof of human" signal and aligns with experience density / earned-space positioning.

Begin by reading `backend/functions/index.js` end-to-end. Do not start coding until you've read the existing `generateInviteToken`, `resolveInviteToken`, and `onSessionEvent` implementations and understand the existing connection-establishment flow. Then proceed with the changes above.
