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

## 2026-08-23 — Witness Slices 2 + 3 + 4 backend, one stamp

**Run by:** Claude Code, founder-authorized ("merge and continue to deploy", 2026-08-23).
`firebase deploy --only functions,firestore:rules --project tithe-app-192e5` from
`ui-ux-audit-polish` at the merge `9d7aefa` + date bump (HEAD at stamp time).

- **`witnessCheck` (NEW callable)** — the pipe and the settlement signal. Drains the
  member's linked destination account via Transactions Sync (cursor-driven, `MAX_DRAIN_PAGES`),
  runs the Node port of `WitnessRule` under the two-language parity contract, keeps ONE match
  and discards the rest (§3.3, enforced by DB enumeration). Slice 4 additions: `refresh` flag
  (default true → `transactionsRefresh`, billed; `false` skips it for free foreground
  maintenance), `capability` on every response (`available | notConsented |
  refreshUnsupported | noDestination | itemDisconnected`), pending→posted reconcile
  (`updated` rewrites the stored match; `withdrawn` deletes it), witness-doc mutation
  BEFORE cursor persist.
- **`createLinkToken` / `createRelinkToken`** — Transactions consent at the 30-day floor
  (`days_requested: 30`, immutable once added); relink consent variant.
- **`exchangePublicToken`** — writes `witnessConsentGranted` only from Plaid's
  `consented_products` report (spec 3.2).
- **`plaidWebhook`** — now handles `SYNC_UPDATES_AVAILABLE` (sets the fresh-data signal)
  and ITEM error states (`plaidNeedsRelink` + `plaidRelinkItemId`, read by witnessCheck
  as `itemDisconnected`). URL unchanged.
- **`recordConsent`** — accepts `type: "commitment"` (Ruling S4-2; the member's first-person
  commitment replaces the ACH authorization). Legacy `dwolla_tos` / `ach_authorization`
  still accepted for already-written records; unknown types refused.
- **Firestore rules** — `imagery/{docId}` public read, no client write (founder ruling R9,
  2026-08-12; the only unauthenticated read in the file, scoped, not wildcard).
- Ruling H holds: no function in this deploy initiates, transmits, holds, or instructs
  money movement. `ObligationPolicy.witnessLaunchDate` in the app = 2026-08-23T10:46:40Z
  (this deploy); obligations incurred before it never gate.

Verified pre-deploy on the merge: ship-check PASS — iOS 1093/0 (4 skipped), backend 99/99,
Release build green. Post-deploy: `witnessCheck` present in `functions:list`.

**Founder follow-ups:** commitment wording ruling (+ counsel) — draft is live in the
app code, not yet in a shipped build; Slice 5 surfaces; first real-member witness
verification against Plaid production (sandbox only so far).

## 2026-09-20 — PENDING, NOT DEPLOYED: `users/{uid}` create branch (FD-127(5))

**Not a deploy stamp** — this section records a rules change in the repo that has not
gone live, so the drift check above (`git diff <stamped-commit>..HEAD -- backend/`)
correctly flags it until it is deployed and this note is replaced by a real stamp.

`backend/firestore.rules`'s `users/{uid}` match had one `allow write` whose condition
called `request.resource.data.diff(resource.data)`. On a CREATE, `resource` is null, so
the expression errors and the write is DENIED — the first-sign-in profile mirror
(`AuthService.swift:352-360`, a `setData` guarded on `doc.exists == false`, i.e. a
create) has been silently failing, and invites fall back to "Tithe User". Fixed by
splitting `allow write` into `allow create` / `allow update` / `allow delete: if false`,
blocklist unchanged and byte-identical between the two branches.

Ships with `backend/firestore-rules-tests/users.rules.test.js`, written but **NOT RUN**
(G28: no Java runtime, no `firebase` CLI on this machine). Before deploying:

- [ ] Run the rules suite per `.planning/PRE-SHIP-CHECKLIST.md`'s new "Firestore rules
      tests run before a rules deploy" item and confirm green.
- [ ] Then: `cd /Users/irelandmcgill/Tithe/backend && firebase deploy --only firestore:rules`
- [ ] Replace this section with a real stamp naming the commit, scope, and who ran it.

## 2026-09-22 10:22 UTC — functions, PRODUCTION Plaid, deployed by the FOUNDER from `~/Tithe-lane/backend`

- **Commit deployed:** `0ae5263d` (`redesign-2026-09`; backend source unchanged since `0aa9ed0`, the last of the §T addendum 16 conversions).
- **Command:** `firebase deploy --only functions --project tithe-app-192e5`, run by the founder in her own terminal; the agent ran nothing and saw no secret.
- **Env:** `.env` loaded from `~/Tithe-lane/backend/functions/.env` ("Loaded environment variables from .env"). Checked by variable NAME before the deploy: all seven names set, no `DWOLLA_*`, `PLAID_ENV=production`, redirect `https://app.takeyourtithe.com/oauth`, webhook the `plaidWebhook` URL. **This is the first production-Plaid deploy** (FD-131(a), FD-141: closed by this stamp).
- **Result:** "Deploy complete!" — all 19 functions updated (`getLaunchConfig` … `plaidWebhook`), no deletions offered, no errors. The CLI warned that `firebase-functions` is outdated (upgrade has breaking changes; not for launch).
- **Carries to production for the first time:** the witness rule's same-day match (`b82c614`), one check resolving every outstanding obligation plus attest after the window (`ef24b7c`, `47f6f83`), Plaid Identity dropped (`8d864fc`), the 60-second refresh cooldown (`168a397`), the community totals cap (`1fb4670`).
- **Still owed:** `firebase deploy --only firestore:rules` (rules tests 54/54 on this Mac 2026-09-21); `config/launch.savingsEnabled = true`; the visible proof of production Plaid is Link showing real institutions on a device.

## 2026-09-22 10:32 UTC — Firestore rules, deployed by the FOUNDER from `~/Tithe-lane/backend`

- **Commit deployed:** `36b36642` (rules source unchanged since `0aa9ed0`, the invite-keys conversion of §T addendum 16).
- **Command:** `firebase deploy --only firestore:rules --project tithe-app-192e5`, run by the founder; "rules file firestore.rules compiled successfully", "released rules firestore.rules to cloud.firestore", "Deploy complete!".
- **Tests before deploy:** `npm run test:rules` 54/54 on this Mac, 2026-09-21 (local emulator).
- **Carries to production for the first time:** the `users/{uid}` create branch (FD-127(5): first-sign-in mirror of displayName/email no longer silently denied) and `inviteCount` / `inviteLimit` on both blocklists (FD-129(b)).
- **Still owed:** `config/launch.savingsEnabled = true` in the console (then Future shows on a fresh install).
- **This closes the 2026-09-20 "PENDING, NOT DEPLOYED" section above.**

## 2026-09-22 — `config/launch.savingsEnabled = true`, set by the FOUNDER in the Firestore console

- Founder, verbatim: "set flag for config". Set by hand in the console (Firestore → `config` → `launch`, boolean field `savingsEnabled`), not by any command. **Verified 2026-09-22 11:10 UTC by the controller:** the deployed public callable `getLaunchConfig` (unauthenticated by design, `index.js:87-92`) answered `{"savingsEnabled":true}`, which requires a boolean `true` (`index.js:56`). The flag is live and the new functions are serving.

## 2026-10-03 ~14:05 UTC — functions, ENG-3 C-1 to C-4, deployed by the FOUNDER from `~/Tithe-lane/backend`

- **Commit deployed:** `ab7f4c7c` (`redesign-2026-09`). ENG-3 landed by merge `57cc2791` on her word "land ENG-3" (register §T addendum 59); `ab7f4c7c` adds only the read-only check script `eng3-precheck.js`, which is not an export and is never called.
- **Command:** `firebase deploy --only functions --project tithe-app-192e5`, run by the founder in her own terminal. The agent ran nothing against production and saw no secret. The time is the stamp's, written minutes after "Deploy complete!".
- **Env:** "Loaded environment variables from .env". Checked by variable NAME only before the deploy: the same seven names as `.env.example` (`GOOGLE_OAUTH_IOS_CLIENT_ID`, `GOOGLE_OAUTH_REDIRECT_URI`, `PLAID_CLIENT_ID`, `PLAID_ENV`, `PLAID_REDIRECT_URI`, `PLAID_SECRET`, `PLAID_WEBHOOK_URL`).
- **Result:** "Deploy complete!": all 19 functions "Successful update operation" (`getLaunchConfig` … `plaidWebhook`), none created, no deletions offered, no errors. The CLI repeated the outdated `firebase-functions` warning (not for launch).
- **Checks before the deploy (from `PENDING-DEPLOY-ENG3.md`):**
  - Step 0, the tree: `git diff 0ae5263d..HEAD -- backend/` showed only the ENG-3 commits, the two expected extras (`DEPLOYED.md` stamps, `7a6f2459`'s emulator line in `firebase.json`), the pending note and the check script. Lane status clean but for one untracked brand-voice file at the lane root, outside `backend/`.
  - Step 1, the census, run by the founder (`node eng3-precheck.js`, read only, with her own Google sign-in): 0 bank links read across 0 members; A1 members with links but no `destination` link: 0; A2 links with a missing or unknown purpose: 0.
  - Step 2, orphaned `witness` docs: 0 records across 0 members; 0 without a user document. Nothing to cross-check in Auth and nothing to decide about deleting.
  - A zero read was checked against an empty read: the same sign-in counted 11 `users` documents, so the reads reached the production database. Production has no bank links yet.
- **Carries to production for the first time:** C-1 the witness watches the newest `destination` Item, never the source, else `noDestination` (`5ef53f37`, pin `11ab63bc`); C-2 a pending match that Plaid removes before it posts is withdrawn, unless an unlinked posted row in the same drain settles it (`42751653`, `16a47cd5`, pin `e4eaca92`); C-3 "Remove linked accounts" calls `itemRemove` per Item, deletes the Items and clears the relink flags (`91a7e671`); C-4 `users/{uid}/witness` is deleted with the account (`2459a85f`). Jest 173/173.
- **Still owed:**
  - C-5: a removal drained by a check that leaves the verified-pending record out of its list is lost, so C-2 is complete only with it. C-5 needs the client to read `results` for every obligation it sent, not only the `others()` change. Money path; a proposal for her words.
  - The "Remove" dialog copy hold.
  - The hardware walk: after "Remove", the bank's connected-apps list no longer shows Tithe.
- **This closes `PENDING-DEPLOY-ENG3.md`, deleted in this commit.**

## 2026-10-06 ~18:50 UTC — functions, S-1, deployed by the FOUNDER from `~/Tithe-lane/backend`

- **Commit deployed:** `84fa89cd` (`redesign-2026-09`). S-1 landed by merge `fc7dc7ec` on her words "R1, land S-1" (register §T addendum 63); converted on "approve the S-1 plan" (addendum 62). The backend source since the 2026-10-03 stamp (`d0b7a141`) is only S-1: `index.js` (the guard), `witnessCheck.test.js`, and the pending note.
- **Command:** `firebase deploy --only functions --project tithe-app-192e5`, run by the founder in her own terminal. The agent ran nothing against production and saw no secret. The time is the stamp's, written minutes after "Deploy complete!".
- **Env:** "Loaded environment variables from .env". Checked by variable NAME only, after the deploy (on 2026-10-03 before the previous one): the same seven names as `.env.example`.
- **Result:** "Deploy complete!": all 19 functions "Successful update operation", none created, no deletions offered, no errors. The CLI repeated the outdated `firebase-functions` warning and offered firebase-tools 15.32.1 (not for launch).
- **Checks before the deploy:** the tree (above); her read-only `eng3-precheck.js`: 0 bank links, 0 match records, 0 orphaned (same credentials that counted 11 `users` documents on 2026-10-03). No member's witness doc was affected.
- **Lane ship check before the deploy:** PASS at `3ee65414`: iOS 3064 / 4 / 0; backend 178/178; Release build. The backend packages were reinstalled by her `npm ci` on 2026-10-06 after the agent's committed `node_modules` link deleted them (addendum 63).
- **Carries to production for the first time:** S-1, a witness match held on a still-pending transfer keeps that transfer until it posts or is removed, and never takes a newer obligation's same-amount credit (`5de71576`, review round `b28576f0`).
- **Known limit, accepted (R1):** if Plaid ever delivers an unlinked posted row and its pending removal in different updates, the paid obligation is withdrawn; pinned by `S-1 known limit (R1)` (`198b4a91`). R2 in the plan is the fix if it is seen.
- **Still owed:** C-5 P2-2 (serialize witness checks) and P2-3 (guard the app's primary witness path), proposals for her words; the `npm audit` triage (board).
- **This closes `PENDING-DEPLOY-S1.md`, deleted in this commit.**
