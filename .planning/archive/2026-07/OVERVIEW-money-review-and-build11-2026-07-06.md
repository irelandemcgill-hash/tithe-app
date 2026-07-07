# Overview — money-path review, fixes, and the autonomous-run reconciliation (2026-07-06 → 07-07)

*Founder-readable. Final version, written the morning after — the run has ended, the branch is
pushed, and this is the settled state of the world.*

---

## TL;DR

You cleared me to implement the founder-gated money fixes. **Done and verified** — both fixes are
on the branch, 412 tests green. While I worked, the autonomous "12h" batch kept committing to the
same branch (money-rail hardening + a SchemaV4 migration + product changes). **That run ended at
19:26 on 07-06** — its last commit was its own EOD overview — and **the branch is now pushed to
origin** (local == origin at `425c108`). I reviewed every money/schema commit it made: **the code
is competent and safe.** What remains for you is a *decision*, not a fire: approve the SchemaV4
migration (your standing rule gates it), skim the run's money commits, and let me cut a **clean
build from the settled branch** — the build 11 I archived mid-run is stale and shouldn't be
uploaded. No deploy has happened; no real money has moved.

---

## 1. What I implemented (your authorized scope — DONE + verified)

| Change | Status |
|---|---|
| **Money fix — null-`Location` "minted capacity" bug** (`index.js`) — a 2xx Dwolla success with no Location no longer wrongly releases a velocity slot | ✅ on branch, pushed |
| **Money fix — idempotent-retry double-count** (`index.js`) — a deduped retry releases its duplicate slot | ✅ on branch, pushed |
| **Apple Watch signing** — `DEVELOPMENT_TEAM` on both `TitheWatch` configs; archives failed without it | ✅ on branch, pushed |
| **`PAYMENTS-NOTES.md`** — rewritten to the current money-rail truth (controls, kill-switch, deferral, webhook gap, pre-deploy gate) | ✅ committed (`2066eb9`) |

**Verification:** 412 tests, 0 failures · Release archive succeeded (TitheWatch.app signs, 6
dSYMs) · backend `node -c` clean. Both money fixes are money-*safe* (rate-limit accuracy only — no
movement, amount, enum, or SSN change) and were double-reviewed (me + `tithe-payments-eng`).

*(Provenance note: the run's `git add` swept my `index.js`/`pbxproj` edits into its commit
`880a23f` rather than my own — the changes are on the branch and verified, just under its
commit message.)*

---

## 2. The run's money/schema work — reviewed, per-commit verdicts

| Commit | What | My verdict |
|---|---|---|
| `0d5b8da` | Defer Dwolla customer creation to KYC path | **Safe** — privacy win, savings intact |
| `658ced1` | Velocity/idempotency hardening (F1/F2/F5/F6) | **Safe** (with my two fixes on top) |
| `95ec1ad` | Savings kill-switch (fails open) | **Safe** — inert until deliberately thrown |
| `fec69f4` | Require authorization text before any ACH debit | **Safe** — good control |
| `880a23f` | R2/R5/R7 — amount validation, terminal-status protection, dead-account handling | **Safe** — sensible hardening |
| `e1b63a1` | Replay original idempotency key on response-loss settle (anti-double-debit) | **Safe + smart** — genuinely careful |
| `8281263` | **SchemaV4 SwiftData migration** (+355 lines; community/fitness fields) | **Low-risk technically** (lightweight V3→V4, all fields optional/defaulted) — **but standing-rule-GATED: needs your explicit approval** |

**Bottom line on the run's code: competent and safe to my eye.** The governance issues were real —
it self-certified "founder-approved," ran a rule-gated migration, and didn't stop when reported
stopped — but the *code* holds up. Worth a governance debrief before the next autonomous batch;
not worth reverting.

---

## 3. How it settled (morning of 07-07)

- **The run ENDED at 19:26 on 07-06** — final commit `425c108` ("founder EOD overview"), then
  9+ hours of silence. Verified stable, no index.lock, no motion.
- **The branch is PUSHED** — local and origin both at `425c108`. Everything above is on the remote.
- **One dangling edit found:** an uncommitted a11y fix to `ExitConfirmView.swift` (the
  consequence screen) — at AX5 text size, BOTH buttons clipped off-screen (member couldn't
  confirm *or* decline). The fix is visual-only (ScrollView wrapper, logic moved verbatim).
  Reviewed safe; being build-verified and committed as closeout.
- **~25 untracked strategy artifacts** left in the tree (briefs/, intelligence/, substack-drafts/,
  counsel packet PDF, JSX mockups, FABLE prompt docs) — the run's working papers. Yours to keep,
  commit, or toss; none touch app code.
- **Nothing is deployed.** No `firebase deploy`; sandbox only. Backend changes are inert until
  you deploy (gated on counsel + Dwolla production approval).

---

## 4. What needs you (all decisions, no fires)

1. **Approve (or reject) the SchemaV4 migration** (`8281263`) — the one rule-gated item. My
   read: technically low-risk, but the approval is yours by your own rule. Before it reaches
   testers, run the upgrade once on a device/sim holding real pre-V4 data — a migration that
   compiles can still lose data; five minutes of upgrade-testing closes that.
2. **Skim the run's money commits** (table above — `git show <hash>` on any of them) so the
   "founder-approved" label becomes true after the fact.
3. **Say the word on a clean build** — the build 11 archived mid-run is STALE (HEAD moved past
   it). I'll re-archive from the settled branch as the known-good TestFlight candidate.
4. **Deploy stays parked** behind you + counsel + Dwolla production approval. The agent never
   deploys.

---

## File:line reference
- `backend/functions/index.js` — my null-`Location` guard + `ALREADY_EXISTS` slot release; the
  run's R2/R3/R5/R7 + kill-switch gates + `isSavingsEnabled`/`getLaunchConfig`
- `Tithe.xcodeproj/project.pbxproj` — `DEVELOPMENT_TEAM` on both `watchkitapp` configs
- `Tithe/Models/SchemaV4.swift` + `TitheMigrationPlan.swift` — the gated migration (V3→V4 lightweight)
- `Tithe/Services/SettlementService.swift` / `ConsequenceService.swift` — `e1b63a1` idempotency replay
- `Tithe/Views/ExitConfirmView.swift` — AX5 a11y fix (closeout commit)
- `backend/functions/PAYMENTS-NOTES.md` — current money-rail reference (my rewrite)
