# Founder rulings — reflective-surface lane (2026-08-09)

Recorded the same session they were made. Each was presented with the design-audit
evidence and a recommendation; the founder accepted all four recommendations.
These govern the §4.2-surface / §4.4 / §4.5 work and supersede any conflicting
comment in code.

## R1 — Already-met exit screen: acknowledge + unlock

A member whose every configured goal is already met sees neither option card.
One state: acknowledgment that the goal is already met ("You've already hit
10,000 today — nothing owed." register), one continue action. The app notices
the act (§4.6) without offering choices that resolve to nothing. Supersedes the
two-card layout for the discharged case only; undischarged members keep the
two-card decision.

## R2 — Carried fitness gaps are not "Owed"

Fitness rows in the ledger get their own outcome vocabulary — "Carried" (or
equivalent chosen in the copy pass) — in a non-destructive color. A live
commitment inside its window is not an overdue bill; the earn-back window
resolves it, not the ledger. The destructive red + money vocabulary combination
on fitness rows is retired. No discharge affordance is added to the ledger in
this pass (deliberately deferred, may layer on later).

## R3 — Future → Fitness → Philanthropy governs EVERY surface

The order ruling applies to all surfaces: reflective, choice, onboarding,
prose, pickers. The "(locked)" annotations on Screen5B and the Screen6 card
list are stale and lose. Known violating sites at ruling time:
Screen6_Redirect.swift:35-49 (+ stale header comment :8),
Screen5B_HowItWorks.swift:19-23, Screen3_SignIn.swift:107,
Schedules/ScheduleEditorView.swift:131-134. Also align TitheMethod's declared
case order (OnboardingState.swift:38-41) so a future `allCases` inherits the
ruling.

## R4 — The hero card becomes the §4.5 unified reclaimed surface

Rebuilt on LedgerNarrative (pure, windowed, already refuses to overclaim):
honest monthly focus hours; a unified lifetime reclaimed line across all three
currencies + focus hours beneath; a delta chip only when two real windows both
exist; no standard/progress bar unless the member has explicitly set a
standard. The fabricated 60-hour standard is deleted. The lifetime-labeled-
monthly figure and the lifetime-as-delta chip are retired.
