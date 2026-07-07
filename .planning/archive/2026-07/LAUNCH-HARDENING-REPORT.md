# Launch-Hardening Report — Track A
*2026-07-06 · 12-hour run · scan: full-codebase (excluding surfaces the June audit already fixed) · fixes in commits `4316004` (A-0) + `518be25` (A-1) · suite 383/383 green*

## Fixed this run

**A-0 — a real member-facing bug (commit `4316004`)**
The Dashboard consequence preview and the Live Activity stake line matched short strings (`"future"`/`"cause"`) against the store's frozen `TitheMethod` rawValues (`"Your Future"`/`"A Worthy Cause"`) — so **every member saw "to savings" regardless of method**: a charity member's commitment card promised the wrong destination. Both sites now parse `TitheMethod(rawValue:)` (as `ConsequenceConfirmationView` always did). Frozen rawValues untouched. A 5-test regression net now pins the per-method lines.

**A-0 — money-rail test coverage (same commit)**
`DonationService` had zero tests (audit gap): 9 added — the `donateURL` redirect contract (`success_url`/`exit_url`, amount truncation, iOS-17 lenient slug encoding documented), the mock flow, and the deep-link state machine. `SessionLiveActivityController.currentConsequenceLine` covered. Coverage only; zero logic changes.

**A-1 — launch-grade fixes on non-money surfaces (commit `518be25`)**
- Dynamic Type: `Begin` / `Sign in with Apple` / `Return` CTAs moved from hard `height: 54` to `minHeight` (AX sizes wrap, never clip — the design system's own pill convention); `minimumScaleFactor` on the dashboard duration numeral + habit category labels.
- Error-state residue: all 5 Habits write paths gated optimistic UI on a successful save, delete the failed insert from the shared context (the audit's lingering-graph lesson), and log; Sign Out no longer swallows the Firebase throw — alert surfaces, notifications cancel only after real sign-out.
- Widget accessibility: Ledger families combine into one coherent VoiceOver utterance.
- Performance: cached per-row `DateFormatter` in `AuditHistoryRow`; ledger-snapshot launch refresh gated by 6-hour staleness (the session-record path forces a write).
- Reduce Motion: the scan's exhaustive sweep (every `withAnimation`/`.animation` site) came back **clean** — positive confirmation, no fixes needed.

## Staged for founder approval — money-adjacent, ready to apply
Per this run's rule (visual/copy on money surfaces = stop-and-ask), these five scan findings are verified and sketched but NOT applied. Each is a small, logic-free change; approval = one short batch next session.

1. **ExitConfirmView (the fork) — AX-size layout collision.** The 56pt fixed-size amount and the variable-length destination sit in an HStack that can overlap/clip at accessibility sizes — on the money confirmation gate. Fix: switch to VStack at `dynamicTypeSize >= .accessibility1` + `minimumScaleFactor` on the numeral (pattern already in AuditHistoryView).
2. **LedgerRowView — no accessibility grouping.** VoiceOver reads "savings / $5.00 / owed / 3:42 PM" as disconnected stops on the money-history screen. Fix: `.accessibilityElement(children: .combine)` on the informational row; keep `fulfill` as an independent action.
3. **Screen9B (Plaid link) — decorative checkmark announced.** Fix: `.accessibilityHidden(true)` (matches its own sibling six lines below).
4. **LedgerView — non-lazy stacks.** Both `ForEach` containers eager-build the full history on every foreground. Fix: `LazyVStack` ×2.
5. **LedgerView.reload() — triple decode.** `loadAll()` runs three times per reload via the outstanding-total/owed helpers. Fix: load once, derive locally.

6. **StartingScheduleFlowView.blockRow — no accessibility grouping.** A schedule surface, but each row displays a dollar consequence, so it's held with this batch out of caution. Fix: one-line `.accessibilityElement(children: .combine)` per row.

## Documented, not actioned (with owners)
- **BankConnectionService test seams** — its live-network calls need injectable closures (the `SettlementServiceTests` pattern) before unit coverage is possible; that's a money-path initializer change → founder-gated. The mock-mode `linkState` machine and `shouldFailMock` hook are testable today if wanted.
- **`DwollaCustomerResult` mapping** — the KYC-adjudication branch table is the highest-value untested pure logic in the file; same closure-extraction gate.
- **SilverCard fixed 156pt height** — real AX risk, but both call-sites are screens Daniel is rebuilding; fixing now is churn.
- **Paywall failure alerts** ("Purchase Failed" + OK) — blunter than the newer onboarding paywall's register; copy consistency → tithe-cmo, StoreKit-adjacent.
- **deleteAccount purge-list conflicts** (found by the counsel pack, not this scan): omits `integrations` (OAuth token survives deletion) while also purging `consents`/`transfers` that Nacha may require kept — BOTH directions are counsel question #2; code deliberately untouched until counsel answers.

## Device-QA runbook
See `.planning/DEVICE-QA-RUNBOOK.md` — the founder's Phase 8/9 hardware pass, extended for the surfaces added since `DEVICE_TEST_CHECKLIST.md` was written (Live Activity, Dynamic Island, widgets, App Switcher privacy redaction, the restored charity Safari hand-off).

## Suite trajectory this run
345 (session start) → 357 (C-1) → 370 (C-2) → 383 (A-0/A-1). 0 failures at every gate. 38 tests added: 12 staging engines (naming + friction), 13 engines (annual + restitution), 14 money-rail/platform (log: one new test corrected mid-run to document iOS-17 URL lenient-encoding rather than assert a pre-iOS-16 behavior).
