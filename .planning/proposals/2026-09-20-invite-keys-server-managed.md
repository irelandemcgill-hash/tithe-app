# Proposal — the invite limits become server-managed (FD-129(b))

**Status: STAGED, not landed, not deployed. 2026-09-20.** Patch:
`2026-09-20-invite-keys-server-managed.patch` (`git apply --check` clean at `20e0c32`).

**Problem (verified-in-code).** The server refuses an invite with `invite-limit-reached` by reading
`inviteCount` / `inviteLimit` on `users/{uid}` (`backend/functions/index.js` ~:1018, :1049-1055,
:846-850). Neither key is in the `users/{uid}` blocklist (`backend/firestore.rules:50-84`), so a
member can set them with a direct API call and mint unlimited invites. The app itself only READS
them (`Tithe/Services/CommunityService.swift:137-138`); no client code writes either key, so
blocking them breaks nothing the app does.

**Size of the risk at launch: small.** Both tab roots mount `CommunityComingSoonView`; no invite
surface ships in V1. This closes the door before V2 opens it.

**Change.** Add `'inviteCount', 'inviteLimit'` to BOTH blocklists (the `create` branch and the
`update` branch). Two emulator tests added to `backend/firestore-rules-tests/users.rules.test.js`.

**NOT RUN.** The rules tests need Java and the Firebase emulator, which this machine's agent
environment does not have. The test file parses (`node --check`). You run, from `backend/`:
`npm run test:rules`. The same run covers the FD-127(5) create branch, which is also still unrun.

**What only a deploy proves:** that the deployed rules refuse the write. You deploy
(`firebase deploy --only firestore:rules`) and stamp `backend/functions/DEPLOYED.md`.

**Not in this patch, recorded only:** `lastSessionAt` and `profileVisibility` are client-writable
too; both are self-scoped and the app writes them, so they stay.

**The grant:** "convert invite keys".
