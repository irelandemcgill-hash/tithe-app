---
name: launch-deadline-2026-09-28
description: Founder deadline (App Store ready 2026-09-28), the first critical-path audit's verdict, longest poles and blockers, for trend comparison on the next run
metadata:
  type: project
---

Founder set on 2026-09-18: "We must get Tithe app store ready within the next 10 days" (target 2026-09-28). First run of this agent was a CRITICAL-PATH audit, not the six-dimension score, so there are no per-dimension percentages to trend yet. Report: `.planning/audits/2026-09-18-launch-critical-path.md`, as of commit `4e4c564`.

**Verdict 2026-09-18:** NOT READY. Fork A (ship the pre-redesign Release UI) can reach *submission* by 09-28 only if the founder lifts the 2026-08-31 TestFlight embargo. Fork B as the embargo defines it (every screen redesigned) cannot. A reduced B (flag on in Release, named shipped fallbacks, founder freeze on new design asks) has zero slack.

**Longest poles (owner):** (1) live account linking is dead on HEAD in both forks, fix is a staged money-path proposal needing eng rebase + founder conversion, then Plaid production access (founder/external); (2) hardware QA, Leg A2 plus a Release-config walk with live Plaid (founder); (3) App Store package: photography, subscriptions attached, privacy label, and an App Store-signed archive to prove Family Controls per bundle ID (founder/Apple).

**Why:** the next run should report movement against these three, not re-derive them.
**How to apply:** re-verify each pole in code first (see [[release-config-gaps-hidden-by-debug]]); if the founder has picked a fork, audit only that fork.
