# Plan 3, Task 1 report: paywall over a bridge (seeded)

Lane `redesign-2026-09` at `613d2bd` before, commit `f9e823f` after. Simulator `tithe-p3-sim`
(iPhone 16 Pro, iOS 26.5), DerivedData `tithe-redesign-p3`. Machine: the new Mac, first session
after the migration (Xcode 26.6, both simulator runtimes installed this morning).

## What landed

- `Integration/PaywallBridge.swift`: `PaywallEntry`, `PaywallPurchaseOutcome`, `PaywallRestoreOutcome`, the `PaywallBridge` protocol, DEBUG `SeededPaywallBridge`.
- `Integration/RedesignPaywallFlowModel.swift`: entry (forward-only auto-advance on `.entitled`), `startTrial` (in-flight guard, once-only advance, alert on pending/failed, stay on cancelled), `restore`, `entitlementChanged` (forward-only), `back` (stale outcomes discarded afterwards).
- `Integration/RedesignPaywallFlow.swift`: renders `PaywallScreen` with `isPrimaryEnabled`, runs `prepare()` on appear, reads `subscriptionService.isSubscribed` for the shipped `onChange`, shows the one alert under the shipped title "something interrupted" / "OK".
- `PaywallScreen.swift`: additive `isPrimaryEnabled: Bool = true`; fixture route unchanged.
- Container `.paywall`: DEBUG `-titheSeedPaywall` branch renders the flow over the seeded bridge; `#else` and the no-seed path keep `Screen13_Paywall()` verbatim (fallback-parity pin reads the `#else` branch, as for `.linkAccounts`).
- `OnboardingSeed.paywall(arguments:)`; `ScreenFixtures.paywallPendingMessage` (the shipped approval string) and `paywallFailedMessage` (DEBUG stand-in for StoreKit's upstream text).

## Tests

Focused run (`t1-focused-*.xcresult`): 87 executed, 0 failures across `RedesignPaywallFlowModelTests` (15), `PaywallSeededBridgeTests` (4), `OnboardingSeedTests` (+6), `ConvergencePinTests`, `RedesignOnboardingContainerPinTests`, `ReleaseFixtureBoundaryPinTests`, `RedesignDesignLinterTests`.

Named mutants, each run against its pinned test, file restored `shasum`-verified (`6f918f3488bdb6bc…`):

| mutant | edit | killed by |
|---|---|---|
| a | delete the `hasAdvanced` guard in `advanceOnce()` | `test_subscribedAdvancesOnceEvenIfEntitlementChangeAlsoFires` (15 run, 1 failure) |
| b | delete the `isPrimaryEnabled` guard in `startTrial` | `test_prepareUnavailableKeepsThePillDisabledAndIgnoresTaps` ("1" is not equal to "0") |
| c | `.entitled` advances regardless of arrival | `test_prepareEntitledOnBackArrivalDoesNotAdvance` ("1" is not equal to "0") |

Mutants b and c were run with `-only-testing` narrowed to the one test: with b applied, the gated in-flight test would await a stream that never yields (the mutation removes the state the test polls for), so running the whole class would hang rather than fail. Recorded as a test-design note; the shipped code has no such hang.

## Visual gate

| node | fixture args | seeded args | cmp | sha256 (16) | compare.mjs | recorded (G17) |
|---|---|---|---|---|---|---|
| paywall | `-titheScreen paywall` | `-titheSeedOnboarding paywall -titheSeedMethod future -titheSeedPaywall ready` | byte-identical | `2cc984d72d99b2e9` (both) | 2.38% ✓ | 2.38% (registration round) |

Band attribution (FD-11): unchanged from the registration round; the residual is the screen-build attribution already on record for `paywall` (`attribution-register.md`, back-glyph F-2 and the plans block's `margin-top` H-5), untouched by wiring, which changes no pixel (proven by the `cmp`). Prices on both routes are the fallback pair (`$79.99`/`$9.99`): a `simctl` launch carries no StoreKit configuration, so `products` is empty on the fixture route and the seeded route alike.

`compare.mjs` note for this machine: the drop's tool resolves `build/shots` three levels above `_claude_code/tools`, one level above `design_handoff_tithe_app`; a symlink `design-drop-2026-09-02b/build -> design_handoff_tithe_app/build` (scratchpad, untracked) makes the plan's documented `$DROP/build/shots` path the one it reads. `tools/redesign-diff/verify-parity.sh`: OK on all three files.

## Not done here

Live walk of a real purchase: not possible on the lane (seeded bridge only) and not possible on a simulator without the scheme's StoreKit configuration; the live route is Task 2's proposal.
