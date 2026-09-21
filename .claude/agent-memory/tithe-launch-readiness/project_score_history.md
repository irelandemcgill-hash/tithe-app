---
name: launch-readiness-score-history
description: Per-dimension launch-readiness scores by run (nine-dimension frame, unweighted mean), verdicts, the recorded counting patterns, and the blockers to re-verify next run
metadata:
  type: project
---

Nine dimensions, unweighted mean, set by the launching agent on 2026-09-19 against the founder's bar "#1 in its app store category". Keep the frame and the arithmetic so the trend stays comparable. Gate results have been **borrowed** on every run (never measured by this agent).

| Run (as of) | Crash/trap | Money truth | App Review | A11y | Design+voice | Tests | Perf | Observability | Launch ops | Overall |
|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-19 (`68caea2`) | 72 | 60 | 45 | 58 | 95 | 84 | 78 | 55 | 40 | 65 (587/9) |
| 2026-09-20 (`024bf62`, gate `fa6aa4a`) | 80 | 70 | 62 | 68 | 95 | 88 | 78 | 60 | 46 | 72 (647/9) |
| 2026-09-21 (`96c175c6`, original Mac, worktree `~/Tithe-lane`) | 80 | 70 | 66 | 68 | 95 | 89 | 78 | 63 | 55 | 74 (664/9) |

Reports: `.planning/audits/2026-09-20-launch-readiness-score.md` (the 65), `.planning/audits/2026-09-21-launch-readiness-score.md` (the 72), `.planning/audits/2026-09-21-launch-bar/launch-readiness-score.md` (the 74).

**Two-baseline trap:** file DATES run one day ahead of RUN dates, and FD-128 quotes "65/100". A brief may name the 65 as "the last score" when the 72 is later. Always read this table first and report the trend against both.

**Counting patterns (record these; the first run did not, and its "token refs 2362" cannot be reproduced).** Directories `Tithe/Screens Tithe/Views Tithe/Components`, fixed-string grep, comment-only lines excluded: `Color(hex:` 9, `.custom(` 49, `.system(size:` 72, `.shadow(` 9 on BOTH runs. Token denominator `Tithe(Colors|Typography)\.` = 2046 on 2026-09-20. The violation counts are the comparable series. Tests: 173 files / 2527 `func test`, then 183 / 2748. Note zsh does not word-split `$D`; spell the directories out.

**Verdict 2026-09-20:** overall crossed into WARN on source-only fixes; four dimensions still FAIL alone; submission 09-28 NOT READY, reachable, zero slack. Most likely rejection moved from stale notes / 3.1.2 to **Guideline 2.1 via the paywall**: if the subscriptions are not purchasable in App Store Connect, the honest store-unreachable state is a dead end for Review. Benchmark table: 2 yes, 7 partly, 3 no; almost no gap is engineering's. Fewer than ten no-founder-word engineering actions exist inside the freeze (three were listed); do not pad that list.

**State of the five original blockers, re-verify each next run:** (1) HealthKit entitlement CLOSED in source (`Tithe/Tithe.entitlements:15`, tripwire in `RedesignFlagPinTests`), App ID capability unverified; (2) paywall links and trial gating CLOSED in source; (3) review notes DRAFTED, not sent; (4) nothing deployed, `DEPLOYED.md` unstamped; `app.takeyourtithe.com` CNAME resolves to `tithe-app-192e5.web.app` but on 2026-09-20 the host served Firebase's default certificate (`CN=firebaseapp.com`, curl exit 60). A CNAME alone does not mint a Firebase certificate; whether the custom domain was added in the Hosting console was not checked; (5) no App Store-signed archive.

**Next-run blockers:** FD-140(a) (Fitness session can resume unshielded after a kill on settle), FD-137, FD-138 all staged and unlanded; ASC products; rules emulator tests unrun; deployed `PLAID_ENV` unknown (FD-131, it is server-side, `backend/functions/index.js:96-100`); photography; the Release hardware walk (Leg I S1 to S14).

**Why:** the next run reports movement on these and recomputes the same nine numbers.
**How to apply:** see [[launch-deadline-2026-09-28]] for the poles and [[release-config-gaps-hidden-by-debug]] for the method. Staged work earns nothing; landed but unproven on hardware earns partial credit and says so.

**Run 2026-09-21 (third run), what it learned:**
- First command every run: `git diff --name-status <last code hash>..HEAD -- Tithe backend TitheTests TitheUITests scripts Tithe.xcodeproj`. On this run it returned only a runbook and the floor constant: ZERO source moved since the 72, so every point was evidence or operations. Say that before scoring; a brief saying "much has landed" can be true against one baseline and false against the other.
- Token denominator 2046 is `grep -o` OCCURRENCES; counting lines gives 1986. Violation counts 9 / 49 / 72 / 9 identical on all three runs.
- Reading an `.xcarchive` is read-only and worth doing: `codesign -d --entitlements :- <archive>/Products/Applications/Tithe.app | plutil -p -`. The app INSIDE an archive is Development-signed with `get-task-allow = true` even when signing is healthy; Distribution appears only on the exported `.ipa`. Do not report an archive as "Distribution-signed" from the archive alone. dSYMs for all six targets were present.
- Staged/proposal branches live as `origin/...` refs after a machine move (30 on 09-21), only two local. Check `git cat-file -t <hash>` for the hashes FD rows name before saying staged work is lost.
- Deadline pulled in to **Friday 2026-09-25** (founder, `STATUS.md:3` stamp). Verdict NO-GO today; reachable only if `.env` production lines + both deploys land 09-22, the Release hardware walk moves to 09-23, photography decided by then. Estimated ceiling by Friday 84 to 86; no route to 90.
- Held Tests at 89: borrowed pass results never move a PASS boundary.

**Blockers to re-verify next run:** FD-141 (`.env` is a SANDBOX file and lives in `~/Tithe`, the lane has none; a deploy would succeed and ship sandbox Plaid); `DEPLOYED.md` unstamped; ASC products; FD-142(a) manifest says Crash Data unlinked while `AuthService.swift:62` sets the uid (staged `db11b7ff`); listing has no description (P-63 unruled) and NO Support URL; FD-140(a), FD-137, FD-138 still unlanded; `TITHE.md:97-100` Fitness carry-forward claim suspected stale vs `SessionService.swift:1265-1362` (untraced); `PRE-SHIP-CHECKLIST.md` 31 open / 0 ticked (not being kept); gate depends on simulator `content_size large` and `ENGINEERING-METHOD.md:63` says `medium`.
