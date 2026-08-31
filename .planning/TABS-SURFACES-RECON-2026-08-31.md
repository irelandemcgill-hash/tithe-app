# Tabs & Surfaces Recon — 32 nodes (2026-08-31)

Condensed from the read-only recon (full detail in the session transcript; every claim
was file:line-verified there). Feeds the TABS-SURFACES spec. Sizes: S=6, M=13, L=13.

## Home (11 states — HomeStateResolver/HomeView/HomeComponents; engine wiring largely sound)
- S: homeIdle (copy parity; CTA "Take Your Tithe" is the R5 ruling over the comp's
  "Start reclaiming"), homeEmpty, homeReclaimed, obPending, obVerified, homeUnreadable.
- M: homeActive (chrome; habits-bound chip shell is Home's, contents HABITS-owned),
  obOutstanding (card composition), homeFailure (bucket-copy reuse unchecked vs comp's
  exact pair), homeSoon (nextName/soonTime live-data wiring not-yet-checked).
- L: **obDayTen — HomeStandingCard has NO .alert case**; the Day-10 escalation card and
  its route do not exist. WIRING-FLAG Critical.

## Session-loop subset
- fitnessExit (L): comp = 2-card swipe deck (Carry it forward / Keep reclaiming); shipped
  = 3-option list incl. charity. DIFFERENT DECISION MODELS — founder call (comp moves
  "Give instead" to obDebtSettle).
- conseqConfirm (L): comp = bedroom-tithe photo statement → routes to obPending; shipped
  = flat SF-symbol screen, auto-dismiss → returnToIdle(). WIRING-FLAG Moderate: verify
  resolver lands .transferPending post-dismiss (derived state should self-correct; add
  targeted test). New imagery mount needed.

## Obligation
- obLapsed (M): copy byte-identical in CopyBank; comp wants a full-screen escalation vs
  shipped's Home subline.
- **obDebtSettle (L/NOT-BUILT): zero code.** The Day-10 destination (Carry forward /
  Give instead deck). With obDayTen: the whole 10-day loop is unwired end-to-end —
  new engine + UI work.
- fulfill (M): FulfillSheet exists, wired, CTA verbs exact; sheet-vs-screen grammar gap.
- ledger (L): comp vocabulary Pending/Verified/Settled/On your word/Lapsed + "Opened N
  hours ago" freshness notes — NOT implemented (shipped: Completed/Outstanding/Carried +
  timestamps). Counsel-notice trigger: zero references anywhere — unwired. WIRING-FLAG
  Critical: achStatusColor (LedgerView:878-889) still green/red vs the Aug-30
  neutralization in the same file.

## Other tabs (live hosts: ScheduleMonthView / ClarityHomeView / CommunityFeedView —
CommunityView friends model is V2, never mounts)
- sched* (L): comp = WEEK calendar w/ hourly grid + Rules; shipped = MONTH view;
  schedPerm shipped as persistent banner per a documented reviewer ruling vs comp's
  full-takeover — founder to confirm ruling stands.
- clar* (L, effectively NOT-BUILT): ClarityHomeView is 54 lines, three static cards,
  ALWAYS renders "Patterns surface after a week…" regardless of data. None of comp's
  metrics/chart/splits/history wired. WIRING-FLAG Critical. Recommend matrix reclass.
- comm* (L or 0): comp = peer-shared-moments feed; shipped = curated CMO content feed
  (round-3 CMO decision cleared the tab). Founder call: comp may be stale here.

## Settings (HARD BORDER: only habitsSection's "Manage habits" row is HABITS-owned)
- profile (L): comp minimal card-canvas vs shipped 12-section grouped table — format
  ruling as much as build.
- setLinked (M): logic/rows exist inline; needs its own screen shell.
- setPresets (M): PresetsManagementView exists; comp's "New preset" entry point missing
  (creation only via session-complete sheet). WIRING-FLAG Minor.
- setHistory (M): shipped arguably richer than comp (own unreadable state); reconcile.
- **setData (L/NOT-BUILT): zero code, zero export mechanics anywhere.** Missing-screens
  protocol: derivative screen → in-house design default; export plumbing is data-layer
  engineering (assemble on-device + Firestore package).
- setDelete (M): logic wired (authService.deleteAccount); comp wants a dedicated
  statement screen vs shipped confirmation dialog.

## Imagery
One hard gap: bedroom-tithe mount on conseqConfirm. Home's per-state photo mechanic is
live; state→image mapping vs comp defaults needs a spot-check only.

## Founder judgment calls (blocking the spec)
1. fitnessExit decision model. 2. Community model (comp vs round-3 CMO ruling).
3. schedPerm banner ruling. 4. setData scope (screen + real export vs handoff).
(obDayTen→obDebtSettle loop: included per the embargo matrix; engine work flagged.)

## Founder rulings (2026-08-31, via multiple-choice — verbatim option labels)

1. fitnessExit → **"Comp's 2-card deck"**. Adopt Carry it forward / Keep reclaiming;
   "Give instead" (charity) relocates to obDebtSettle. Engine charity path re-routes to the
   debt-settle destination — money-path adjacent, so the spec stages it as a proposal task
   with the exact routing diff for founder eyes at spec review.
2. Community → **"Build the comp's peer feed"**. Founder OVERRIDES the round-3 CMO
   curated-model ruling. Peer-shared moments + presence come into v1 scope: sharing,
   privacy posture, and moderation minimums must be specced honestly (heaviest node in
   the slice). Record as a spec-delta-register entry superseding the CMO ruling.
3. schedPerm → **"Comp's full takeover"**. The persistent-banner ruling is retired; the
   week-view rebuild carries the full-screen permission takeover with it.
4. setData → **"Screen now, export deferred"**. Build the derivative screen in-house;
   "Export everything" routes to a support-mail request for v1, worded honestly (no
   soft promise). Real JSON export plumbing lands post-submission.
