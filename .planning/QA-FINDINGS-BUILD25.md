# Build-25 walk findings → BUILD-26 BRIEF (2026-08-03, founder-walked)
**Next session: start here.** Repo clean/pushed @ build 25; archive in Organizer; 559 tests green.

## Fix list, in order
1. **Timer/completion after "Keep going"** (CORE) — elapsed shows "0 minutes in" after
   reapplyShields, AND natural-completion "Complete." screen never presented. HYPOTHESIS:
   one bug — resume loses the time anchor (activeStartedAt?) so the completion timer never
   fires. FOUNDER PROBE PENDING: after Keep going, does REMAINING time count down?
   Counts down = display-only + separate presentation bug; frozen = one root cause.
   Investigate SessionService.reapplyShields (what it clears) + DashboardView terminal
   cover presentation (my build-24 sessionCoverHidden changes are suspects).
2. **Begin Focus card** still says "$X to fitness…" — the card builds its OWN line;
   point it at SessionLiveActivityController.currentConsequenceLine (fixed, goal-aware).
3. **Debt line "3 days left"** — daysLeft = ceil(endDate−now) rounds across tonight
   (window starts TOMORROW). Cap at FitnessDebt.carryForwardDays in
   DashboardView.carriedDebtLine. Also: founder saw "steps" unit — debt records the
   metric the SESSION ran under; verify ordering vs metric switch (may be correct).
   Spacing flagged → design item.
4. **"$0 given" after real $10 donation** — home totals are completed-only; trace the
   donation record's state (deep-link return may not have settled it). Money path:
   founder-gated if logic changes needed.
5. **Design items → Daniel:** "Carried." screen redesign (founder: "we need to change
   that screen"), session-freedom flow/layout ("needs serious design work"),
   debt-line spacing. NOT build-fix items.

## Unanswered from the walk (ask founder)
- Fix-4 charity-row checkboxes (fitness shows no Charity row / Cause row toggles) —
  founder skipped marking them.
- The Keep-going probe above.
- Charity money leg (23's Leg 4) still unwalked end-to-end on a fixed build.

## Standing founder-court items (unchanged)
Counsel escalation email UNSENT (.planning/COUNSEL-ESCALATION-2026-08-02.md) ·
backend deploy + DEPLOYED.md stamp · monthly product ASC status ·
charity list picks · DSA/US-only/subscription-availability confirmations.

## Session log (this window): builds 23/24/25 cut+walked; charity P0 closed (picker +
owed guard); method switcher (labels/order/all-three-visible); fitness editor (4 metrics,
adjustable, bands); surcharge removed; 2-option fitness exit; SlideToAct rebuilt;
dismissible session cover; carried-debt line; "Carried." variant fix; 4 build-25 fixes.
Errors made+fixed en route: invented .pinnedToBottom modifier; literal \n in tests;
broken modifier chain (Dashboard); unclosed brace (Settings); rawValue labels; wrong
method order; test asserting the old $-line. All caught by build/test before shipping.
