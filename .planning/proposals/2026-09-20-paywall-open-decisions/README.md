# Proposal: two open FD-130(c) paywall decisions, drawn

Branch `staged/paywall-open-decisions`, cut from HEAD (`20e0c321`), built in the session's own
worktree. Nothing here is landed — this is a drawing for the founder's pick, same shape as
`.planning/proposals/2026-09-20-paywall-terms-links/`, which it continues (see its README's
"truth problem" section and `.planning/FOUNDER-OPEN-DECISIONS.md`'s FD-130 row for the two open
items this branch answers).

Touched: `Tithe/Screens/Redesign/PaywallScreen.swift`, `Tithe/Debug/ScreenFixtures.swift`,
`Tithe/Debug/DebugScreenRouter.swift`, `TitheTests/PaywallTermsLinksTests.swift` (8 new tests
total appended to the existing file across both rounds — no project-file edit, no `xcodeproj`
gem use).

## Fix round 1 (review)

Three findings, addressed:

**1. (High, real defect) The store-unreachable state always drew the NO-TRIAL headline/CTA, even
for an eligible member.** `headlineText`/`ctaText` switched on `isEligibleForTrial` alone, but
`SubscriptionService.checkTrialEligibility()` (`SubscriptionService.swift:208-219`) can only ever
set it `true` by looping over loaded `products` — with the store unreachable that loop never
runs and `isEligibleForTrial` sits at its `false` default (`:127`). So unreachable always read as
`isEligibleForTrial == false`, which is UNKNOWN, not "no" — exactly the gap `footnote` above
already guards (`guard productsAvailable else { return nil }`). Fixed: both static funcs now take
`productsAvailable` too and only draw the proposed pair when `productsAvailable && !isEligibleForTrial`;
otherwise the two FINAL strings, unchanged. New test
`test_unreachableStoreKeepsTheFinalHeadlineAndCTAEvenWhenTheEligibilityFlagIsFalse`; named mutant
(drop the `productsAvailable` condition from `headlineText`) run by hand, confirmed to fail
(`"Choose your plan." is not equal to "Fourteen days, then you decide."` /
`"Tithe, by the month or the year." is not equal to "..."`), then reverted.
`unreachable-notice-first.png` was RECAPTURED through `-titheSeedPaywallStore unavailable
-titheSeedPaywallTrial ineligible` (forcing the live-truth `isEligibleForTrial == false`, not the
fixture's `true` default the first capture silently used) and confirmed by eye: still reads
"Fourteen days, then you decide." / "Start the trial". *Correction: the round-1 capture of that
file used the fixture's default `isEligibleForTrial == true`, so it never actually exercised the
bug — noted here so nobody reads it as having proven the fix.*

**2. (Weak pin) Nothing would have noticed `body`/`bottomCTA` reverting to the raw
`Copy.headline`/`Copy.cta`.** Added `test_bodyAndCTADrawTheResolvedHeadlineAndCTANotTheRawConstants`
(source-scan, asserts `Text(resolvedHeadline)` / `TithePillButton(resolvedCTA, ...)` are present
and the raw-constant forms are not). Named mutant (revert `Text(resolvedHeadline)` to
`Text(Copy.headline)`) run by hand, confirmed to fail on both assertions, then reverted.

**3. (Release surface — resolved differently than proposed, see below) `debugHeadlineCandidateB`
and `debugCandidateB(_:)` compile into Release.** The dispatch's suggested fix — `#if DEBUG var
... #else let ... #endif` around the property, `#if DEBUG` around the method — was tried and
**reverted**: it broke a pre-existing, unrelated pin,
`ConvergencePinTests.testThePaywallDrawsExactlyOneRestoreControlAndItIsInEveryBuild`
(`TitheTests/ConvergencePinTests.swift:120-129`), an App Review Guideline 3.1.1 test that asserts
`PaywallScreen.swift` contains **no `#if` anywhere in the whole file**, so the restore control can
never be hidden behind a build flag. Adding `#if DEBUG` anywhere in this file — even around
something with nothing to do with restore — fails that pin. Not mine to weaken (it is not on this
branch, guards real App Review risk, and the dispatch did not ask for it to change), so the
property and method stay a plain, always-present `var`/`func` — exactly as originally built —
which was never actually a Release *compilation* risk (nothing in either references a DEBUG-only
API; the risk the dispatch named — a DEBUG-fenced symbol read from unfenced code — only exists if
you fence the DECLARATION while something else calls it unfenced, which this code never did in
either round). Confirmed instead by an actual Release build: `xcodebuild build -configuration
Release` — **BUILD SUCCEEDED**.

## Decision 1 — order in the store-unreachable state

**Before** (landed `6be6125`): headline → legal links row → notice ("The App Store can't be
reached...") → "Try again". **This branch's change:** `storeNotice` now sits before
`legalLinksRow` in `PaywallScreen.body` (`PaywallScreen.swift`, inside the content `VStack`) — the
controller's recommended order: headline, then the notice a member actually needs to read, then
"Try again", then the legal links.

This is a pure reorder of two statements, nothing else. `storeNotice` is an `@ViewBuilder` that
draws nothing at all when `productsAvailable == true` (`if !productsAvailable { ... }`, no `else`
branch), so the swap is invisible whenever the store loads normally — proven, not argued:
`eligible-before.png` (captured from HEAD, before any edit) and `eligible-after.png` (captured
from this branch, same fixture, same launch args) are **byte-identical** (`cmp -s`, exit 0).

Test: `test_storeNoticeSitsBeforeLegalLinksRowInTheBody` (source-scan, finds both bare call sites
and asserts index order) + `test_storeNoticeDrawsNothingWhenProductsAreAvailable` (guards the
reason the reorder is invisible in the normal state). Named mutant — swap the two lines back —
run by hand, confirmed to fail `test_storeNoticeSitsBeforeLegalLinksRowInTheBody`
(`XCTAssertLessThan failed: ("175") is not less than ("174")`), then reverted.

**Grant the founder would say:** "unreachable notice-first."

## Decision 2 — the ineligible-member headline and CTA

**Before:** `Copy.headline` ("Fourteen days, then you decide.") and `Copy.cta` ("Start the
trial") render unconditionally — both FINAL strings in the copy register, both still promising a
trial to a member `isEligibleForTrial == false` says cannot get one.

**This branch:** two pure `static func`s on `PaywallScreen` (same shape as the existing
`footnoteText`, `PaywallScreen.swift`), `headlineText(isEligibleForTrial:debugCandidateB:)` and
`ctaText(isEligibleForTrial:debugCandidateB:)`. An **eligible** member reads `Copy.headline`/
`Copy.cta` exactly as before — untouched, still FINAL. An **ineligible** member reads a PROPOSED
candidate pair instead, marked `// PROPOSED` at every declaration, none of them added to the copy
register:

- **P-58a / P-59a — the branch's DEFAULT:** "Choose your plan." / "Subscribe"
  (`ineligible-P58a-P59a.png`)
- **P-58b / P-59b — reachable only through a DEBUG fixture:** "Tithe, by the month or the year."
  / "Continue" (`ineligible-P58b-P59b.png`)

Both candidates render cleanly at 100% text size — the headline uses the SAME
`TitheTypography.headlineBold` / tracking / `.titheLineBox(.headlineBold)` chain as the FINAL
string (no new styling written), and neither wraps badly at the two-line frame the FINAL headline
already uses. Nothing to report on layout.

**No production parameter names candidate (b).** `PaywallScreen.debugHeadlineCandidateB` is a
stored `var` with default `false`, never listed in `init(...)`; the only way to set it `true` is
`PaywallScreen`'s own `debugCandidateB(_:)` chained method (added only because a bare property
assignment does not type-check inside a `switch`-as-`View` expression — `DebugScreenRouter`'s
`.paywall` case is one), called from exactly one site: `DebugScreenRouter.swift`'s `.paywall`
case, itself entirely `#if DEBUG`-fenced, reading `-titheSeedPaywallHeadlineCandidate b`
(`ScreenFixtures.paywallHeadlineCandidateB(from:)`). Absent, `false` — every existing capture and
every production route is unaffected.

Tests: `test_eligibleMemberKeepsTheFinalHeadlineAndCTA`,
`test_ineligibleMemberDefaultsToTheProposedCandidateA`,
`test_ineligibleMemberReadsCandidateBOnlyWhenTheDebugFlagIsSet`,
`test_candidateBHasNoProductionParameter`. Two named mutants run by hand, confirmed to fail, then
reverted:

1. `ctaText` always returns `Copy.cta` (drops the ineligible branch) →
   `test_ineligibleMemberDefaultsToTheProposedCandidateA` and
   `test_ineligibleMemberReadsCandidateBOnlyWhenTheDebugFlagIsSet` both fail
   (`"Start the trial" is not equal to "Subscribe"` / `"...Continue"`) — 3 failures total that run
   (the third is the same assertion inside the eligible-keeps-final test's mirror check, which
   still passed since it asserts the eligible branch only).
2. Add `debugHeadlineCandidateB: Bool = false` to `PaywallScreen.init(...)`'s parameter list →
   `test_candidateBHasNoProductionParameter` fails on both its assertions.

**Grant the founder would say:** "P-58a, P-59a" (or name the (b) pair instead — both are drawn and
captured; nothing else needs to change to switch the default, since (a) is the only one wired as a
default and (b) exists purely as a DEBUG-reachable alternative for the picture).

## The reachability question (from code only)

1. **Verified-in-code — the route exists.** `PaywallScreen` (redesign) only ever renders from
   inside onboarding's Gate 1, before `onboardingState.isOnboardingComplete`
   (`RedesignOnboardingContainerView.swift:198-200,273-281`, itself only reached from
   `TitheApp.swift:595-613`, `gatedRootContent`'s `else if !onboardingState.isOnboardingComplete`
   branch). `isOnboardingComplete` is written to the App Group (`OnboardingState.swift:214-215`,
   `OnboardingStore().saveIsOnboardingComplete`), which is cleared by account deletion
   (`AppGroupPurge.swift`) and does not survive an app delete+reinstall (the App Group container is
   removed with the last app referencing it). Either path re-runs onboarding — and `PaywallScreen`
   — for the same Apple Account. A separate, always-on paywall exists for an already-onboarded
   lapsed member (`TitheApp.swift:618-638`, Gate 3), but that one is the pre-redesign `PaywallView`,
   not `PaywallScreen`, and is not `#if REDESIGN_ENABLED`-gated at all — it is out of this branch's
   scope, and its own headline/CTA (`Screen13_Paywall.swift`/`PaywallView.swift`) are untouched
   here.
2. **Not-yet-checked — whether that Apple Account is actually ineligible when it gets there.**
   `SubscriptionService.checkTrialEligibility()` (`SubscriptionService.swift:208-219`) relays
   `subscription.isEligibleForIntroOffer` verbatim, a StoreKit/App Store server determination
   (per Apple Account, per subscription group) this repo cannot evaluate — only a signed build
   against a real or StoreKit-sandbox product config can prove a returning/reinstalled member
   actually reads `false` here.
3. **Verified-in-code — a separate, opposite-direction risk from the one the dispatch named.**
   `isEligibleForTrial` defaults to `false`, not `true` (`SubscriptionService.swift:127`,
   `@Published private(set) var isEligibleForTrial: Bool = false`), and is only set by
   `checkTrialEligibility()`, the THIRD and last of `setup()`'s three sequential `await`s
   (`SubscriptionService.swift:162-166`: `fetchProducts()`, then `refreshSubscriptionStatus()`,
   then `checkTrialEligibility()`). `hasResolvedEntitlements` is set inside the SECOND call
   (`SubscriptionService.swift:396-399`), strictly before the third resolves. So a default of
   `true` flashing the trial wording to an ineligible member — the risk the dispatch asked about —
   is not what the code does; the code's own default risk runs the other way: a genuinely
   ELIGIBLE member could read the ineligible-candidate headline/CTA for the fraction of a launch
   before `checkTrialEligibility()` resolves, if `PaywallScreen` renders that early. Whether
   onboarding's own step timing ever actually exposes that window is *not-yet-checked* — flagged
   as a separate finding, not something this branch's own change causes or fixes (both
   `PaywallScreen`'s FINAL and PROPOSED strings read the exact same `isEligibleForTrial` input,
   supplied the exact same way `RedesignPaywallFlow.swift:60` already supplies it today).

## Captures

All in this folder, simulator (iPhone 17 Pro, `E8ABAB3C-B453-4E75-99E2-B8084043B39E`), Debug
configuration (`tithe-proposals` derived data), text size 100%, fixture data (`-titheScreen
paywall`, `ScreenFixtures`' fixed plan prices $79.99/$9.99 — never a real StoreKit product or App
Store sandbox session), status bar overridden to 9:41/full signal/charging.

| File | Shows | Launch args |
|---|---|---|
| `unreachable-current.png` | Decision 1, BEFORE — links row above the notice (built from HEAD `20e0c321`, before this branch's edit) | `-titheScreen paywall -titheSeedPaywallStore unavailable` |
| `unreachable-notice-first.png` | Decision 1+2, AFTER — notice, then "Try again", then the links row, with the live-truth `isEligibleForTrial == false` also proving fix round 1's headline/CTA guard (still "Fourteen days, then you decide." / "Start the trial") | `-titheScreen paywall -titheSeedPaywallStore unavailable -titheSeedPaywallTrial ineligible` |
| `eligible-before.png` | Normal state, BEFORE (HEAD `20e0c321`) | `-titheScreen paywall` |
| `eligible-after.png` | Normal state, AFTER (this branch) — **byte-identical to `eligible-before.png`** (`cmp -s`, exit 0) | `-titheScreen paywall` |
| `ineligible-current.png` | Decision 2, BEFORE — "Fourteen days, then you decide." / "Start the trial" still render for an ineligible member (the truth problem this branch answers) | `-titheScreen paywall -titheSeedPaywallTrial ineligible` |
| `ineligible-P58a-P59a.png` | Decision 2, AFTER — this branch's DEFAULT: "Choose your plan." / "Subscribe" | `-titheScreen paywall -titheSeedPaywallTrial ineligible` |
| `ineligible-P58b-P59b.png` | Decision 2, AFTER — candidate (b), DEBUG-fixture-only: "Tithe, by the month or the year." / "Continue" | `-titheScreen paywall -titheSeedPaywallTrial ineligible -titheSeedPaywallHeadlineCandidate b` |

## Suite

Full suite, this branch after fix round 1: **2713 executed, 4 skipped, 0 failures** (base before
this branch: 2705; round 1 added 6 tests, round 1 fix added 2 more). 8 new tests total in
`TitheTests/PaywallTermsLinksTests.swift`; five named mutants across both rounds each run by hand,
confirmed to fail their pin, then reverted before the final build/capture/commit. Also confirmed:
a Release build (`xcodebuild build -configuration Release`, this branch, same simulator
destination) — **BUILD SUCCEEDED** — and `^\s*#if REDESIGN_ENABLED` site count unchanged at 32.

One transient failure seen mid-round-1-fix on a fresh boot of the iPhone 17e simulator
(`RedesignFixPlanAPinTests.testNoIntegrationHapticReachesAPillWithoutOptingOut`, unrelated to
`PaywallScreen`) did not reproduce on a clean reboot-and-retry — not this branch's doing, noted for
the record per the engineering method's verification-status discipline, not treated as a finding.
