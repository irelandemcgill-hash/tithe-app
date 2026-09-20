# FD-129(a) — the paywall states a price it does not have when the App Store returns one product

STAGED — not landed. Branch `staged/paywall-one-product`, its own worktree, cut from
`redesign-2026-09` at `83253956`. The founder has not ruled on this; this is the recommended
fix, built and drawn so a "yes" can land at once.

## The defect (verified in code)

Realistic while one subscription is still "Waiting for Review"/"Missing Metadata" in App Store
Connect: `SubscriptionService.products` comes back non-empty (one product), so the paywall is
NOT in its store-unreachable state.

- `Tithe/Screens/Redesign/PaywallScreen.swift:120-134` (pre-fix, HEAD `83253956`) drew
  `TithePlansBlock(plans: RedesignPlan.allCases, ...)` unconditionally whenever
  `productsAvailable` was `true` — both cards, regardless of which product actually loaded.
- `priceLabel(for:)` (`PaywallScreen.swift:162-165`, pre-fix) fell back to
  `plan.fallbackPrice` — `SubscriptionService.fallbackAnnualPrice`/`fallbackMonthlyPrice`, hard-
  coded constants (`SubscriptionService.swift:81-82`) — for the missing plan's card AND, if that
  plan was selected, for the compliance footnote too (`PaywallScreen.swift:172-177`, pre-fix:
  `guard productsAvailable else { return nil }` did not check which plan was selected).
- If the member tapped that card, `PaywallLiveBridge.purchase`
  (`Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift:44-53`) ran
  `guard let product = service.products.first(where: { $0.id == plan.productID }) else { return
  .cancelled }` — found nothing, and returned `.cancelled` silently. The primary button looked
  live and did nothing.
- Also true for the instant before the first fetch resolves on a fresh launch:
  `RedesignPaywallFlowModel.showsPlans` is `true` before `prepare()` returns (deliberately, to
  avoid flashing the unreachable notice — see its own doc comment), and pre-fix both cards drew
  with the fallback price during that window, however brief.

## The fix

`Tithe/Screens/Redesign/PaywallScreen.swift` now takes a `visiblePlans: [RedesignPlan]`
parameter (defaulted to `RedesignPlan.allCases`, so every existing call site is unaffected). A
card is drawn only for a plan in that list, and `selection` is resolved against it — both at
`init` and reactively via `.onChange(of: visiblePlans)` (products can finish loading after this
view has already appeared once; `@State`'s own `init` value is only honoured on a view's first
appearance, so a later change needs the explicit fix-up). The footnote's guard is now
`footnoteVisible(productsAvailable:selection:visiblePlans:)` — `productsAvailable` alone was not
enough, because it stays `true` in exactly the two cases above (pre-load, one-of-two) where the
SELECTED plan's own product may still be missing.

Two new pure statics carry the real logic, both pinned behaviourally (no rendered view, no
StoreKit):

- `RedesignPlan.visiblePlans(loadedProductIDs:)` — `Tithe/Components/Redesign/
  ConvergenceContentBlocks.swift` — `allCases` filtered to the plans a live product backs, in
  the pinned order.
- `RedesignPlan.resolvedSelection(current:visible:)` — same file — keeps `current` if still
  visible, otherwise moves to the first visible plan.
- `PaywallScreen.footnoteVisible(productsAvailable:selection:visiblePlans:)` — the guard the
  screen's own `footnote` property now calls, extracted so it is pinned directly rather than by
  proxy.

`RedesignPaywallFlow.swift` (the live-path integration file — not the money-path service) wires
`visiblePlans` from the published `subscriptionService.products`, the same read-only pattern
every other input on this screen already uses (`priceLabel`, `isEligibleForTrial`).
`PaywallLiveBridge.purchase`'s existing `guard let product = ... else { return .cancelled }` is
unchanged — with the card/selection gating in place it is no longer reachable for a card the
member could actually tap, but it stays as the function's own defensive floor.

`SubscriptionService.swift` was not touched (money-path, read-only). `PaywallLiveBridge.swift`
was not touched — its existing guard already does the right thing once the screen never offers
a card without a product.

## Files changed

- `Tithe/Screens/Redesign/PaywallScreen.swift` — `visiblePlans` parameter, `init` resolves
  initial selection, `.onChange(of: visiblePlans)` keeps it resolved, `TithePlansBlock` reads
  `visiblePlans` not `RedesignPlan.allCases`, `footnoteVisible` static + narrowed guard.
- `Tithe/Components/Redesign/ConvergenceContentBlocks.swift` — `RedesignPlan.visiblePlans(
  loadedProductIDs:)`, `RedesignPlan.resolvedSelection(current:visible:)`.
- `Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift` — wires `visiblePlans` from
  `subscriptionService.products`.
- `Tithe/Debug/ScreenFixtures.swift` — `paywallStoreState` gains a `visiblePlans` field and two
  new `-titheSeedPaywallStore` values, `annualOnly`/`monthlyOnly`, for this proposal's captures.
  Absent, unchanged (`RedesignPlan.allCases`).
- `Tithe/Debug/DebugScreenRouter.swift` — the `.paywall` fixture route passes
  `visiblePlans: store.visiblePlans`.
- `TitheTests/PaywallTermsLinksTests.swift` — 4 new tests (§3, below).
- `TitheTests/PaywallSeededBridgeTests.swift` — `test_thePaywallStatesNoPriceItDoesNotHave`
  updated: the guard text it pins changed from `guard productsAvailable else { return nil }` to
  `guard Self.footnoteVisible(...) else { return nil }` (dated correction in the test's own
  comment, not a silent edit).

## Tests (TDD, one named mutant each, run once against the fix, confirmed to kill for the stated reason)

All in `TitheTests/PaywallTermsLinksTests.swift` §3 unless noted.

1. `test_visiblePlansOnlyIncludesLoadedProducts` — **card-drawn-for-missing-product**: mutating
   `visiblePlans` to return `allCases` unconditionally fails 3 of its 4 assertions (confirmed).
2. `test_resolvedSelectionMovesOffAMissingPlan` — **selection-left-on-missing-plan**: mutating
   `resolvedSelection` to return `current` unconditionally fails 2 of its 4 assertions
   (confirmed).
3. `test_footnoteNeverDrawsWhenTheSelectedPlansProductHasNotLoaded` —
   **fallback-reaches-disclosure**: mutating `footnoteVisible` to drop the
   `visiblePlans.contains(selection)` half fails 2 of its 5 assertions (confirmed).
4. `test_thePlansBlockDrawsOnlyVisiblePlans` — source-scan tripwire that the screen's own call
   site actually reads `visiblePlans`, not `RedesignPlan.allCases`, through
   `RedesignSourceScan.codeOnly` (never a raw scan — this project's own established discipline).

Each mutant was hand-applied (a one-line change, comment-marked `// MUTANT: <name>`), run with
`-only-testing` against exactly that test, confirmed to fail for the stated reason, then
reverted and confirmed to pass again before moving on. No mutant was left in the tree.

## fallbackPrice / fallbackAnnualPrice / fallbackMonthlyPrice — every reader, grepped

```
Tithe/Screens/Screen13_Paywall.swift:195,205,323   — pre-redesign paywall. OUT OF SCOPE per
                                                      dispatch: listed, not touched.
Tithe/Screens/Paywall/PaywallView.swift:188,203    — pre-redesign paywall. OUT OF SCOPE per
                                                      dispatch: listed, not touched.
Tithe/Screens/Redesign/PaywallScreen.swift:183     — priceLabel(for:)'s own `?? plan.
                                                      fallbackPrice`. Left in place (the
                                                      function's defensive default, unchanged
                                                      shape from before this fix) but NO LONGER
                                                      REACHABLE for a plan a member can see or
                                                      tap: priceLabel is only ever called for a
                                                      plan in `visiblePlans` now (the card
                                                      ForEach, and the footnote behind
                                                      `footnoteVisible`'s guard).
Tithe/Components/Redesign/ConvergenceContentBlocks.swift:226
                                                    — `#Preview("plans")`, a SwiftUI Xcode
                                                      canvas preview. DEBUG tooling, never a
                                                      member-facing build.
```

No member-facing surface quotes a fallback constant after this fix. The two pre-redesign
screens are the only readers still doing so, and they are explicitly out of scope for this
proposal.

## Captures — `captures/`

Simulator iPhone 17 Pro (`E8ABAB3C-B453-4E75-99E2-B8084043B39E`), Debug configuration, **text
size 100%** (`xcrun simctl ui <sim> content_size` reports `large` — iOS's own name for the
default, unscaled category — confirmed before capturing, not changed), fixture data
(`-titheScreen paywall`, `ScreenFixtures`' own fixed prices $79.99/$9.99 — `RedesignPlan.
fallbackPrice` — never a real StoreKit product; the DEBUG fixture route has no live
`SubscriptionService.products` to read, so even the two visible-card captures below show the
fixture price, same as every existing paywall capture in this repo). Status bar overridden to
9:41 / full signal / charging (house convention).

| File | State | Launch args | Proves |
|---|---|---|---|
| `two-products-before.png` | both products loaded | `-titheScreen paywall` | The DEFAULT fixture route, built from `83253956` (this proposal's base commit, unmodified) in a throwaway worktree. |
| `two-products-after.png` | both products loaded | `-titheScreen paywall` | The SAME launch, built from this branch's fix. **`cmp -s` confirms byte-identical to `two-products-before.png`** — the fix changes nothing about the two-product/default path. |
| `annual-only.png` | only Annual's product loaded | `-titheScreen paywall -titheSeedPaywallStore annualOnly` | One card (Annual), selected, its own fixture price, live CTA, footnote quoting that one price, Terms/Privacy row intact, no card-shaped gap or layout jump beyond the missing card simply not being there. |
| `monthly-only.png` | only Monthly's product loaded | `-titheScreen paywall -titheSeedPaywallStore monthlyOnly` | Selection moved OFF the (default-preselected) Annual plan onto Monthly automatically — the actual behaviour `resolvedSelection` exists for — one card, live CTA, correct footnote. |

All four looked at directly (not inferred from a passing build or a passing test) before this
report was written.

## What only a sandbox/device can prove (not provable in this simulator fixture route)

The DEBUG fixture route (`DebugScreenRouter`'s `.paywall` case) drives `PaywallScreen` directly
with hand-set parameters — it never touches `SubscriptionService`, so it cannot demonstrate the
REAL one-of-two-products condition (StoreKit actually returning one `Product` and not the
other) or that a live `RedesignPaywallFlow` correctly derives `visiblePlans` from
`subscriptionService.products` and reacts when the second product's fetch resolves late. That
require either a StoreKit Testing configuration with one product's `<ReviewInformation>` marked
unavailable, or an actual App Store Connect "Waiting for Review" state on a device/TestFlight
build. This proposal's behavioural pins (`visiblePlans`, `resolvedSelection`, `footnoteVisible`)
and the `RedesignPaywallFlow` wiring cover the logic that condition exercises; only a sandbox or
device run proves StoreKit itself hands this app exactly one `Product`.

## Review fix round 1 (2026-09-20) — the pill enforced, not timing-dependent

Review verdict: **APPROVED**, with one should-fix and one weak pin.

**Should-fix — the primary button must be enforced, not timing-dependent.** `isPrimaryEnabled`
(the caller's own "a product loaded, nothing in flight" flag) said nothing about whether the
SELECTED plan was one of the loaded ones; correctness relied on `.onChange(of: visiblePlans)`
having already run and moved `selection` off a plan that just stopped being visible before the
member could tap. Fixed: `bottomCTA`'s pill now reads `Self.primaryEnabled(isPrimaryEnabled:
selection:visiblePlans:)` — a third pure static, `isPrimaryEnabled && visiblePlans.contains
(selection)` — so the pill is disabled the instant `selection` points at a plan with no product,
regardless of whether the fix-up has caught up.

**Weak pin — the `.onChange` wiring itself.** Added a source-scan pin
(`test_theOnChangeModifierKeepsSelectionResolvedAgainstTheLatestVisiblePlans`) confirming the
modifier exists and calls `resolvedSelection(current: selection, visible: newVisible)`, plus a
behavioural pin (`test_resolvedSelectionNeverMovesAChoiceThatIsStillVisible`) confirming a
current selection that IS visible is never moved — a late-arriving second product cannot yank a
member's own choice.

New tests, all in `TitheTests/PaywallTermsLinksTests.swift` §4:

- `test_primaryEnabledRequiresTheSelectedPlanToBeVisible` — **NAMED MUTANT
  (pill-enabled-for-missing-plan)**: dropping the `visiblePlans.contains` term (returning
  `isPrimaryEnabled` unconditionally) fails 2 of its 4 assertions. Hand-applied, confirmed to
  fail for the stated reason, reverted.
- `test_thePillCallsPrimaryEnabled` — source-scan tripwire that `bottomCTA` actually calls the
  static, not the bare flag.
- `test_theOnChangeModifierKeepsSelectionResolvedAgainstTheLatestVisiblePlans` — **NAMED MUTANT
  (onchange-deleted)**: deleting the `.onChange(of: visiblePlans)` modifier fails. Hand-applied,
  confirmed, reverted.
- `test_resolvedSelectionNeverMovesAChoiceThatIsStillVisible` — behavioural companion to
  `test_resolvedSelectionMovesOffAMissingPlan`'s own "present: selection is untouched" case,
  made explicit per the review.

`priceLabel(for:)`'s fallback branch left as is per the review's third point (confirmed
reachable from the default parameter, the DEBUG fixtures, and the `#Preview` — not dead code).

Full suite re-run: **2713 tests, 4 skipped, 0 failures** (2709 + these 4 new). `cmp -s` reconfirms
`two-products-after.png` is still byte-identical to `two-products-before.png` after this round.

One retry note for the record: the first `xcodebuild test` attempt this round hung ("The test
runner hung before establishing connection") — plausibly simulator contention with another
agent's concurrent build on iPhone 17e per the coordinator's own heads-up. Recovered per the
house drill (`CLAUDE.md`/this file's own method note): killed the hung runner, `simctl shutdown`
+ `boot` on iPhone 17 Pro, waited 20s, retried — green on the retry.

## The one-line grant

**"convert one-product paywall"**
