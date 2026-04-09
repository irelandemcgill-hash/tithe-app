---
phase: 13-community-tab
plan: 01
subsystem: infra
tags: [firebase, cloud-functions, firestore, firestore-rules, universal-links, aasa, plaid, community]

# Dependency graph
requires:
  - phase: 12-plaid-ach-settings-notifications-session-history
    provides: Cloud Functions infrastructure (index.js with admin SDK), Firestore users/{uid}/consequences subcollection written by ConsequenceService
provides:
  - onSessionEvent Cloud Function setting isInSession via admin SDK
  - onConsequenceRecord Cloud Function incrementing redirectDelta stats shard on consequence creation
  - rollupStats scheduled function aggregating shards into stats/global every 5 minutes
  - generateInviteToken HTTPS callable producing invite URLs for tithe.app/invite/{token}
  - resolveInviteToken HTTPS callable creating mutual connection docs in users/{uid}/connections
  - keepAliveReviewer scheduled function keeping App Store reviewer in-session
  - Field-level Firestore security rule denying client writes to isInSession (COMM-04)
  - AASA file at /.well-known/apple-app-site-association for Universal Links on /invite/* paths
  - Firebase Hosting config with appAssociation: NONE and firestore rules reference
affects:
  - 13-02-community-tab-ios (consumes all 6 functions; reads stats/global, connections; writes sessionEvents)

# Tech tracking
tech-stack:
  added:
    - firebase-functions v2 firestore triggers (onDocumentWritten, onDocumentCreated)
    - firebase-functions v2 scheduler (onSchedule)
    - firebase-functions v2 https callable (onCall)
  patterns:
    - Distributed counter shards (stats/shards/shard_N) for high-write aggregation
    - Admin SDK bypasses Firestore security rules for server-authoritative fields
    - Atomic batch commit resets shard deltas and increments global aggregate in one transaction

key-files:
  created:
    - backend/firestore.rules
    - backend/public/.well-known/apple-app-site-association
  modified:
    - backend/functions/index.js
    - backend/firebase.json

key-decisions:
  - "isInSession set exclusively via admin SDK in onSessionEvent — client writes denied by Firestore rules (COMM-04 anti-spoof enforcement)"
  - "Distributed counter pattern with 10 shards (shard_0..shard_9) for redirectDelta and hoursDelta — avoids write contention on single stats doc"
  - "rollupStats uses atomic batch: increment global + reset shard deltas in one commit — prevents double-counting across scheduler runs"
  - "AASA appID uses Team ID L3H8JK34PA sourced from Xcode project.pbxproj (DEVELOPMENT_TEAM field)"
  - "firebase.json appAssociation: NONE prevents Firebase from auto-generating empty AASA that would override the custom file"
  - "keepAliveReviewer uses set() with merge: true — safe if reviewer UID doc doesn't exist yet (creates it)"

patterns-established:
  - "Stats shard path: stats/shards/shards/shard_N — nested collection under stats/shards document"
  - "Invite token validation sequence: exists check → status == pending → expiry check → self-connection guard → batch mutual connect"

requirements-completed: [COMM-01, COMM-04]

# Metrics
duration: 14min
completed: 2026-04-09
---

# Phase 13 Plan 01: Community Tab Firebase Backend Summary

**6 Cloud Functions (session tracking, consequence stats, invite links, scheduled rollup) + field-level Firestore security denying isInSession client writes + AASA Universal Link hosting for /invite/* paths**

## Performance

- **Duration:** 14 min
- **Started:** 2026-04-09T18:32:41Z
- **Completed:** 2026-04-09T18:46:00Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments

- Added 6 Cloud Functions to the existing Plaid backend: session event handler (isInSession via admin SDK), consequence stats trigger (redirectDelta shard increment), 5-minute rollup scheduler, invite token generator/resolver callables, and App Store reviewer keep-alive
- Firestore security rules enforce COMM-04: `!request.resource.data.keys().hasAny(['isInSession'])` denies all client writes to the field; only admin SDK (Cloud Functions) can set it
- AASA file deployed at `backend/public/.well-known/` with Team ID `L3H8JK34PA.com.takeyourtithe.tithe` and `/invite/*` path pattern; `firebase.json` sets `appAssociation: NONE` to prevent auto-override

## Task Commits

1. **Task 1: Cloud Functions** - `fc55dba` (feat)
2. **Task 2: Firestore rules, AASA, hosting config** - `dfea350` (feat)

**Plan metadata:** (see final docs commit below)

## Files Created/Modified

- `backend/functions/index.js` - Added 6 Community tab Cloud Functions below existing Plaid functions; added v2 imports for firestore triggers, scheduler, onCall
- `backend/firestore.rules` - Field-level security denying isInSession client writes; consequences subcollection allows client writes to enable trigger; connections/inviteTokens/stats are server-write-only
- `backend/public/.well-known/apple-app-site-association` - AASA with Team ID L3H8JK34PA, /invite/* path
- `backend/firebase.json` - Hosting config with appAssociation: NONE, Content-Type header for AASA, firestore rules reference, emulator ports preserved

## Decisions Made

- **isInSession write path:** Admin SDK in Cloud Function only — field-level Firestore rule denies any client write containing the `isInSession` key regardless of value. This satisfies COMM-04 anti-spoof requirement.
- **Shard path structure:** `stats/shards/shards/shard_N` — a collection named `shards` nested under the `stats/shards` document. This keeps all shards under one parent for easy bulk-read in rollupStats.
- **AASA Team ID:** Sourced from `Tithe.xcodeproj/project.pbxproj` DEVELOPMENT_TEAM field (`L3H8JK34PA`) rather than leaving placeholder — avoids a mandatory follow-up task.
- **keepAliveReviewer uses `set({ merge: true })`:** Safe on non-existent docs; won't fail if reviewer account hasn't been seeded yet.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

- **REVIEWER_UID placeholder:** `keepAliveReviewer` in `backend/functions/index.js` uses constant `APP_STORE_REVIEWER_UID` — replace with the actual Firebase Auth UID of the seeded App Store reviewer account before deploying to production.
- **Deploy commands:** `firebase deploy --only functions` / `firebase deploy --only firestore:rules` / `firebase deploy --only hosting` from `backend/` directory.

## Next Phase Readiness

- All Cloud Functions ready to deploy — iOS Community tab (Phase 13-02) can now connect to `onSessionEvent` trigger by writing to `users/{uid}/sessionEvents/{eventId}`
- Stats shard schema ready for iOS to read `stats/global` document for community stat display
- Invite link flow complete — iOS generates token via `generateInviteToken` callable, shares `tithe.app/invite/{token}` URL, and resolves via `resolveInviteToken` callable
- Universal Links: AASA file in place; iOS app needs `com.apple.developer.associated-domains` entitlement with `applinks:tithe.app` (Phase 13-02 task)

---
*Phase: 13-community-tab*
*Completed: 2026-04-09*
