# Plan: land Terms/Privacy on the Release paywall + the P-55 ineligible disclosure

Scope note: this is the SHORT form the founder's plan-first rule allows for a single-screen fix
(`CLAUDE.md` "Plan-first" §Scope calibration) — one screen, no schema, no money-path logic change
(StoreKit read-only). Gap Audit is scaled to this flow, not the whole onboarding container.

## Gap Audit

### 1 · Checklist

| # | Flow step | What exists | Gap | Severity | Owner |
|---|---|---|---|---|---|
| 1 | Member reaches the Release paywall | `RedesignOnboardingContainerView.swift:198-200,273-281` renders `RedesignPaywallFlow` → `PaywallScreen` (`Tithe/Screens/Redesign/PaywallScreen.swift`) | No Terms or Privacy link anywhere on the screen | **Blocks launch** — App Review Guideline 3.1.2 requires both reachable from the purchase screen | this proposal |
| 2 | Member reads the compliance disclosure | `PaywallScreen.footnote` (`:187-192` pre-patch) unconditionally prepends "Fourteen days free." | `SubscriptionService.isEligibleForTrial` (`SubscriptionService.swift:127,204-219`) is never read here — an ineligible member (a returning subscriber, a reinstall past the intro window) is told they get a trial they cannot get | **Blocks launch** — a false statement on a purchase screen | this proposal |
| 3 | Member taps "Terms of Service" / "Privacy Policy" | `PaywallView.swift:93-101,308-323` (pre-redesign paywall) already does this correctly | N/A — recon only, confirms the two sheets (`TermsOfServiceView`, `PrivacyPolicyView`) are the right target, not new screens | — | — |
| 4 | Member taps "Restore purchases" | `RedesignPaywallFlowModel.restore()` (all three outcomes) wired since FD-29 | none | — | — |
| 5 | Member on the ineligible path still sees "Fourteen days, then you decide." (headline) and "Start the trial" (CTA) | `PaywallScreen.Copy.headline`/`Copy.cta` (`:299-300`), both `final` in the copy register (rows 500-501) | Both promise a trial in front of a member the screen's own disclosure just told is not getting one | **Flagged, not fixed** — `final` register strings are a founder decision, not an engineer's or agent's (`CLAUDE.md` Brand Voice Rules) | **founder** |
| 6 | Store unreachable / retrying states | `storeNotice`, `-titheSeedPaywallStore` | Links must still show (Guideline 3.1.2 does not exempt a load failure) | Addressed in this proposal — Option A's row is gated on `linksLayout` only, never on `productsAvailable` (pinned: `test_optionARowIsNotGatedOnProductsAvailableOrTheFootnote`) | — |

No async/multi-step gap here (a legal-doc sheet has no state machine beyond present/dismiss), so
Step 2 of the audit template (sequence diagram + state machine) does not apply — noted, not skipped.

### 2 · State matrix / hierarchy / interaction rules (the one new element: the legal links)

| State | Terms row/stack | Sheet |
|---|---|---|
| idle | `Copy.terms` / `Copy.privacy`, `TitheColors.creamInk.opacity(TitheOpacity.soft)` (via `TitheQuietTextButton`, unmodified) | dismissed |
| tapped | same (haptic `.tap`, the primitive's own default) | `NavigationStack { TermsOfServiceView() }` / `PrivacyPolicyView()` presented, `.sheet(isPresented:)` |
| dismissed | same | dismissed, no residual state (no `@State` on `PaywallScreen` — the flow layer owns it) |

Component hierarchy (Option A, the recommendation): `PaywallScreen.body` → `TitheGroundScreen`
content `VStack` → `Text(headline)` → `TithePlansBlock` → `Text(footnote)` → **`legalLinksRow`**
(`HStack` of two `TitheQuietTextButton`, `TitheColors`/`TitheTypography` only, no new tokens) →
`storeNotice`. Interaction rule: 44pt tap height per link (the primitive's own `Metrics.height`),
each independently tappable, no shared tap target — carried from `TitheQuietTextButton` unchanged.

## Tasks

1. **Land Option A, delete Option B and the enum.**
   - `Tithe/Screens/Redesign/PaywallScreen.swift`: remove `TermsLinksLayout`, the `linksLayout`
     property/init parameter, and the `if linksLayout == .footerBeneathCTA` branch in `bottomCTA`.
     `legalLinksRow` becomes unconditional, always drawn after `footnote`/before `storeNotice`.
   - `Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift`: drop the `linksLayout:`
     argument at the `PaywallScreen(...)` call site (no longer a parameter).
   - `Tithe/Debug/ScreenFixtures.swift` / `Tithe/Debug/DebugScreenRouter.swift`: remove
     `paywallLinksLayout(from:)` and its call site — `-titheSeedPaywallLinks` retires with it.
2. **Regenerate the paywall reference PNGs.** `_claude_code/reference/paywall.png` and every other
   `paywall*.png` reference predates the links row; landing this makes every one of them differ by
   more than the 1% gate (`CLAUDE.md` visual-verification hard gate). Regenerate from a build that
   has landed Task 1, per `_claude_code/tools/capture-references.mjs`, before the gate is reapplied
   to this screen. This is real follow-up work, not a footnote — flag it to whoever owns the next
   visual sweep.
3. **Founder ruling on the headline/CTA** (gap #5 above) — carried to `FOUNDER-OPEN-DECISIONS.md`
   if not resolved by the time this lands: does "Fourteen days, then you decide." / "Start the
   trial" get a second, ineligible-branch string (new `proposed` register rows), or does the
   member simply never reach an ineligible paywall in practice (worth checking: is `.annual`/
   `.monthly`'s `isEligibleForIntroOffer` ever actually false for a fresh member, or only for a
   returning one who has already had a trial)? Out of scope for this patch either way.
4. **Tests.** `TitheTests/PaywallTermsLinksTests.swift` already carries the TDD pins (this
   patch); landing Task 1 requires updating
   `test_bothLegalLinksExistVerbatimInBothLayouts`/`test_optionARowIsNotGatedOnProductsAvailableOrTheFootnote`
   to drop the "in both layouts" framing (one layout now), and deleting
   `test_theFlowOpensTheExistingTermsAndPrivacySheetsAndNothingElse`'s dependency on nothing
   layout-specific (it has none — no change needed there). Re-run
   `-only-testing:TitheTests/PaywallTermsLinksTests` plus the full suite once.

## Mutants (already run once against this patch, see README)

- Delete the `guard isEligibleForTrial else { return compliance }` branch → eligible-only text
  ships to an ineligible member. Killed by `test_ineligibleMemberNeverReadsFourteenDaysFree`.
- Drop either `Copy.terms`/`Copy.privacy` or a call site → a link goes missing from a layout.
  Killed by `test_bothLegalLinksExistVerbatimInBothLayouts`.
- Gate Option A's row on `productsAvailable` → links disappear when the store is unreachable.
  Killed by `test_optionARowIsNotGatedOnProductsAvailableOrTheFootnote`.
