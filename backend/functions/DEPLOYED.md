# DEPLOYED.md — production deploy ledger (tithe-app-192e5)

**Rule (ENGINEERING-METHOD §Multi-session governance):** every `firebase deploy` appends one
stamp line here, committed in the same sitting. Before touching `backend/`, read this file —
it is the only record of what production actually runs.

Format: `| UTC time | commit | scope | who | notes |`

| UTC time | commit | scope | deployed by | notes |
|---|---|---|---|---|
| 2026-07-06 ~23:37Z | ≈`95ec1ad` era | `--only functions` (rules NOT included) | founder-granted session | **ASSERTED-BY-REPORT, unverified** — reconstructed from the session report, not a stamp. Kill-switch went live here. |
| 2026-07-07 | `c1ddf00` | `--only functions,firestore:rules` (21 functions ✔ + rules released ✔, confirmed by output) | conductor session, founder-named grant | Closed the drift below: R3 authorizationText, R1+R2 idempotency salt/correlationId, 880a23f batch, deleteAccount purges, community aggregate, **owner-only users/{uid} rules (email exposure CLOSED)**. Verified live: `getLaunchConfig` → `{"savingsEnabled":true}` (fail-open). OFF state pinned by 4 jest + 9 unit tests; live OFF flip remains a deliberate founder console act. `dwollaWebhook` live at its run.app URL but inert-closed until `DWOLLA_WEBHOOK_SECRET` is set + the Dwolla subscription is registered (post-approval step). |
| 2026-07-09 | `c8af086` | `--only functions:disconnectGoogleCalendar` (single-function surgical deploy, ✔ create confirmed) | conductor session, founder-named grant | Member-facing Google Calendar disconnect live. Verified: unauthenticated POST returns UNAUTHENTICATED (callable exists + auth gate works). No other functions touched. |

## ✅ Drift CLOSED by the 2026-07-07 deploy (row above) — section kept for history

Production is **9 commits behind** the repo on `backend/`:
`fec69f4` (authorizationText gate) · `876810c` (correlationId + idempotency salt) ·
`880a23f` (R2/R3/R5/R7: newest-Plaid-item, transferLookup sessionId, poll terminal-guard,
NaN cap) · `66396bf` + `0487e9d` (deleteAccount purges) · `43e21a4` (community aggregate) —
plus `firestore.rules` (owner-only `users/{uid}` read; **the pre-fix rule exposing member
email + isInSession to any authenticated user is presumed still live**).

**Next deploy (founder-run):** `firebase deploy --only functions,firestore:rules --project tithe-app-192e5`
per `PRODUCTION-CUTOVER.md`, then verify both kill-switch states and stamp a line above.
| 2026-07-16 | founder | `firebase deploy --only firestore:rules` | firestore.rules only — adds `communityPosts` (auth read / client-write deny; Decision #17). Functions untouched. Verified by founder in Terminal ("Deploy complete"). |
| 2026-07-16 | founder | `node ../scripts/seed-community.js` (Admin SDK) | Seeded `communityPosts` — 8 documents, verbatim from the locked CMO draft (Decision #17). Idempotent; re-running the script is the standing publish flow. Founder-verified: "Seeded 8 communityPosts." |
| 2026-07-16 | founder | `firebase deploy --only hosting` | Hosting only — ToS + marketing FAQ floor corrected "$1 to $100" → "$10 to $100" (Decision #16; build-16 sweep legal P0). Privacy policy deliberately untouched (counsel-gated, #103). Founder-verified "Deploy complete." |

## 2026-07-23 18:10 EDT — presence launch state (spec §2.1) — DEPLOYED BY CLAUDE ON FOUNDER WORD
- `firebase deploy --only functions` — all functions updated, exit 0, "Deploy complete".
- Env posture verified pre-deploy: PLAID_ENV=sandbox, DWOLLA_ENV=sandbox (both baked).
- New behavior live: onSessionEvent end-branch stamps lastSessionAt (server timestamp);
  rollupStats revived — computes practicingThisWeek (trailing 7d, reviewer UIDs excluded),
  actively deletes April-era liveMemberCount/activeMemberCount residue each run.
- Cloud Scheduler: API ensured enabled during deploy; rollupStats update successful.
- PENDING FIRST-TICK VERIFICATION: confirm stats/global gains practicingThisWeek after
  the first scheduled run (in-app presence line renders only once the field exists —
  hide-when-absent is the designed behavior, so a quiet tab before first tick is correct,
  not broken).

---

## 2026-08-06 — functions + rules, current HEAD (`5f9210e` + site fix)

**Run by:** Claude Code, founder-authorized ("proceed with all action items in priority order").
**Command:** `firebase deploy --only functions,firestore:rules` from `backend/`.

### What shipped
- **`isSavingsEnabled` fail-closed is now LIVE.** This closes audit P0-5. The inversion
  (`8a43120`, 2026-07-24) had never been deployed — the last functions stamp before this
  was **2026-07-07**, so production had been running the fail-OPEN version for six weeks.
  An absent/unreadable `config/launch` doc now means DISABLED, so no console write is
  needed and no config doc can be deleted to silently re-open the rail.
- **`createDwollaCustomer`'s client-email trust is moot** — the function is deleted (below).
- **Firestore rules released** from current HEAD.
- 18 functions deployed/updated.

### Deleted from production (audit P0-6 / Dwolla removal, founder ruling 2026-08-06)
`createDwollaCustomer` · `createDwollaFundingSource` · `initiateDwollaTransfer` ·
`getDwollaTransferStatus` · `dwollaWebhook`

The first deploy attempt **aborted**: these five existed in production but not in local
source, and Firebase refuses that deletion non-interactively. Deleted explicitly with
`functions:delete --force`, then redeployed. **Recovery path if ever needed:** the code is
in git history before commit `7c93a00`; `git revert` + redeploy restores them.

Blast radius at deletion time: nil. Savings was dark, `.env` was sandbox, no production
Plaid Items existed, and the iOS call sites had already been removed.

### Verified after deploy
- `firebase functions:list` → 18 functions, **zero** matching `dwolla`.

### Still NOT deployed
- **Hosting.** `backend/public/index.html` was corrected in this session (it still said
  "Dwolla handles transfers" and is served live at `tithe-app-192e5.web.app`), but hosting
  was deliberately excluded from this deploy — see the note in the session summary. The
  repo's `privacy/index.html` contains SSN/Dwolla references that the LIVE page does not,
  so a hosting deploy would regress a counsel-reviewed legal page. Founder decision needed.

## 2026-08-06 (second deploy) — P1 backend hardening + Apple deletion compliance

**Run by:** Claude Code, founder-authorized. `firebase deploy --only functions,firestore:rules`.

- **`users/{uid}` blocklist was over-blocking every client write.** The rule tested
  `request.resource.data.keys()` — the POST-MERGE document — so once `isInSession`
  existed on a doc (i.e. after a member's first session), *every* client write to
  users/{uid} was denied: displayName, communityOptIn, profileVisibility, onboarding
  mirrors. Visible live as "Missing or insufficient permissions" in the iOS test logs.
  Now uses `diff(resource.data).affectedKeys()`, which asks what the write CHANGES.
  Added `titheAmount`/`titheMethod` to the list (server-authoritative per plan D1).
- **`inviteTokens` was readable — and therefore LISTABLE — by any authenticated user.**
  A client could enumerate every pending token plus its issuer's uid and displayName,
  then redeem a stranger's invite. Now `allow read, write: if false`; redemption runs
  through the callable with Admin privileges.
- **Invite tokens were minted with `Math.random()`**, a non-cryptographic PRNG whose
  state is recoverable from observed outputs. Now `crypto.randomInt`.
- **`deleteAccount` left data behind** (App Store 5.1.1(v)): the `presence`
  subcollection was never purged (deleting a parent doc does not delete
  subcollections), reciprocal `connections` docs held by other members kept the
  departed member's uid and displayName, and `inviteTokens` they issued survived.
  All three now cleaned up.
- Removed the orphaned `verifyDwollaWebhook` / `dwollaStatusForTopic` helpers left
  behind when the Dwolla callables were deleted.

Verified: backend jest 18/18, iOS 577/577.
