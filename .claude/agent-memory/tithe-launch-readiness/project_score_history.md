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

Reports: `.planning/audits/2026-09-20-launch-readiness-score.md`, `.planning/audits/2026-09-21-launch-readiness-score.md`.

**Counting patterns (record these; the first run did not, and its "token refs 2362" cannot be reproduced).** Directories `Tithe/Screens Tithe/Views Tithe/Components`, fixed-string grep, comment-only lines excluded: `Color(hex:` 9, `.custom(` 49, `.system(size:` 72, `.shadow(` 9 on BOTH runs. Token denominator `Tithe(Colors|Typography)\.` = 2046 on 2026-09-20. The violation counts are the comparable series. Tests: 173 files / 2527 `func test`, then 183 / 2748. Note zsh does not word-split `$D`; spell the directories out.

**Verdict 2026-09-20:** overall crossed into WARN on source-only fixes; four dimensions still FAIL alone; submission 09-28 NOT READY, reachable, zero slack. Most likely rejection moved from stale notes / 3.1.2 to **Guideline 2.1 via the paywall**: if the subscriptions are not purchasable in App Store Connect, the honest store-unreachable state is a dead end for Review. Benchmark table: 2 yes, 7 partly, 3 no; almost no gap is engineering's. Fewer than ten no-founder-word engineering actions exist inside the freeze (three were listed); do not pad that list.

**State of the five original blockers, re-verify each next run:** (1) HealthKit entitlement CLOSED in source (`Tithe/Tithe.entitlements:15`, tripwire in `RedesignFlagPinTests`), App ID capability unverified; (2) paywall links and trial gating CLOSED in source; (3) review notes DRAFTED, not sent; (4) nothing deployed, `DEPLOYED.md` unstamped; `app.takeyourtithe.com` CNAME resolves to `tithe-app-192e5.web.app` but on 2026-09-20 the host served Firebase's default certificate (`CN=firebaseapp.com`, curl exit 60). A CNAME alone does not mint a Firebase certificate; whether the custom domain was added in the Hosting console was not checked; (5) no App Store-signed archive.

**Next-run blockers:** FD-140(a) (Fitness session can resume unshielded after a kill on settle), FD-137, FD-138 all staged and unlanded; ASC products; rules emulator tests unrun; deployed `PLAID_ENV` unknown (FD-131, it is server-side, `backend/functions/index.js:96-100`); photography; the Release hardware walk (Leg I S1 to S14).

**Why:** the next run reports movement on these and recomputes the same nine numbers.
**How to apply:** see [[launch-deadline-2026-09-28]] for the poles and [[release-config-gaps-hidden-by-debug]] for the method. Staged work earns nothing; landed but unproven on hardware earns partial credit and says so.
