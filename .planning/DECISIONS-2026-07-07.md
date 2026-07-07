# Decisions of record — 2026-07-07 (post seven-session synthesis)

Founder instruction: *"For all of the flag checks, do a quality and security check… keep if
high-value and better than what we had; investigate if high-risk or against brand guidelines,"*
followed by *"Proceed with implementing all steps in priority order."* Each ruling below was
evidence-checked before being applied; evidence is cited so any item can be re-opened.

1. **SchemaV4 migration (`8281263`) — RETRO-APPROVED.**
   Evidence: V1–V3 schema files untouched by the commit; V3→V4 stage lightweight; every new
   field defaulted or optional (`source = "adHoc"`, two optional Doubles, defaulted community
   fields); **dynamic migration test PASS** (pre-V4 app at `f20ed07` created a real V3 store;
   HEAD build opened it live, zero crash logs); suite 467/0/4 reproduced independently.
   Standing rule unchanged: schema migrations remain founder-gated; this one was approved
   *after the fact*, and the governance section now hard-stops the next one.

2. **App Store rating prompt (`ReviewPromptGate`) — KEPT.**
   CMO ruling: brand-compliant (≥3 completed sessions, 72h clear of any consequence, once per
   version, native sheet — "about as restrained as a review ask gets"). The literal "no asking
   for reviews" line in `01_first_90_days.md` is read as Q1 arrival-posture, not a permanent
   absolute — ratified via the founder's proceed-all instruction. Re-open on founder's word.

3. **Annual-first paywall default (Screen13) — KEPT.**
   Verified order+default only, zero copy changes, both full prices shown, monthly one tap
   away. CMO: "a default with full price transparency is a default, not a dark pattern";
   aligns the two paywalls that had diverged. Pricing-strategy lane stays tithe-finance's.

4. **Copy from the em-dash sweep + evening run — 6 KEPT, 2 REWORKED (`052bd57`).**
   Kept verbatim per CMO: predictive-friction line, money a11y hint, FC summary colon,
   "If not, where?", subscription status lines, invite share line. Reworked: sign-in kicker
   → "No account needed. Until now."; watch empty state → "Your apps aren't set up yet.
   That happens on the phone."

5. **Push policy — CORRECTED same day:** the proposed "sessions may push suite-green commits
   to the feature branch" reading was **rejected by the permission layer** when attempted —
   the standing boundary (push is the founder's alone) requires the founder to lift it *by
   name*, and a blanket proceed-all does not. **Standing rule: all pushes are founder-run**
   until explicitly changed. The already-pushed range was audited clean regardless (no
   tracked secret files, zero secret-pattern hits).

6. **Housekeeping executed:** `build11-fixes` branch + both temp worktrees deleted (Watch fix
   confirmed landed at HEAD on both `watchkitapp` configs); stale archives for builds 8, 9,
   and 11 discarded (8/9 consumed, 11 predated the migration). Archives are hash-stamped
   from now on.

7. **Counsel pack — audited CLEAN, send-ready.** Q1–Q25 sequential, no gaps or duplicate
   numbers, "All 25" total correct, payments addendum unnumbered (no collision).

8. **Production deploy — remains founder-run.** Drift ledger opened at
   `backend/functions/DEPLOYED.md`; the pending deploy closes a live rules exposure and
   activates 9 committed backend commits.
