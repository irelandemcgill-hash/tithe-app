---
name: launch-readiness-score-history
description: Per-dimension launch-readiness scores by run (nine-dimension frame from 2026-09-19), verdicts and top blockers, for trend on the next run
metadata:
  type: project
---

The 2026-09-19 run was the first numeric score. The launching agent replaced the charter's six dimensions with nine, against the founder's bar "#1 in its app store category"; keep the nine-dimension frame so the trend is comparable. Report: `.planning/audits/2026-09-20-launch-readiness-score.md`, as of `68caea2`. Gate result was borrowed (iOS 2597/0, backend 130/0), not measured.

| Run | Crash/trap | Money truth | App Review | A11y | Design+voice | Tests | Perf | Observability | Launch ops | Overall |
|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-19 | 72 | 60 | 45 | 58 | 95 | 84 | 78 | 55 | 40 | 65 |

Design+voice raw counts for trend (Screens/Views/Components): `Color(hex:` 9, `.custom(` 49, `.system(size:` 72, `.shadow(` 9, token refs 2362; 1723 strings, 1 em dash, 4 banned words.

**Verdicts 2026-09-19:** 09-24 hardware walk only if DNS (FD-126), the functions deploy and the HealthKit entitlement land first and the walk is a Release-config build; 09-28 submission NOT READY, reachable with zero slack; most likely rejection Guideline 2.1 (stale review notes steer Review to a Fitness path and sandbox credentials the binary cannot serve), then 3.1.2.

**Top blockers, re-verify each in code next run:** (1) no `com.apple.developer.healthkit` in `Tithe/Tithe.entitlements`, never in git history; (2) redesign paywall has no Terms/Privacy link and states a trial unconditionally though `isEligibleForTrial` exists; (3) review notes describe Dwolla, Plaid sandbox and pre-redesign controls, and `REVIEWER_UID` is an email account the Apple-only app cannot reach; (4) nothing deployed since 2026-08-23, DNS for `app.takeyourtithe.com` absent; (5) no App Store-signed archive ever built.

**Why:** the next run should report movement on these five and recompute the same nine numbers.
**How to apply:** see [[launch-deadline-2026-09-28]] for the poles and [[release-config-gaps-hidden-by-debug]] for the method that found (1).
