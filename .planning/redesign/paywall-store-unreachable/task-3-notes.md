# Task 3 — paywall store-unreachable state (hunt #9), 2026-09-20

Worktree: `/Users/irelandmcgill/Tithe/.claude/worktrees/agent-ad41adefa6827d0b5`
Branch: `fix/paywall-store-unreachable`, from `redesign-2026-09` (HEAD contained `7cd5c26`, `6aa46b5`).
Brief: `/Users/irelandmcgill/Tithe/.superpowers/sdd/2026-09-20-pre-release-fixes/task-3-brief.md` (read-only).

## Defect

`PaywallScreen.swift` drew the plan cards and a dimmed "Start the trial" with no reason and no
retry when StoreKit products failed to load, and its footnote kept quoting
`plan.fallbackPrice` as if it were a live price. Both shipped paywalls already draw a notice
and a retry (`Screen13_Paywall.swift:223-240`, `PaywallView.swift:209-227`).

## Strings — all shipped, none new

- `"The App Store can't be reached, so the plans can't load."` — `Screen13_Paywall.swift:225`,
  `PaywallView.swift:212`.
- `"Try again"` — `Screen13_Paywall.swift:230`; already `final` on four other redesign surfaces
  (register rows 68, 250, 283, 585).
- `"Trying…"` — `Screen13_Paywall.swift:230`, same expression.

Register: three rows appended to
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`, each marked
`existing string, new surface — shipped at Screen13_Paywall.swift:225,230 and
PaywallView.swift:212,217; hunt #9, 2026-09-20`. `git diff --stat` on the CSV: `1 file changed,
3 insertions(+)`.

## TDD — red

Added first (compile-red, since the new API did not exist yet):
- `TitheTests/RedesignPaywallFlowModelTests.swift`: `test_theRetryRefreshesProductsAndNothingElse`
  (verbatim from the brief).
- `TitheTests/PaywallSeededBridgeTests.swift`: `test_thePaywallStatesNoPriceItDoesNotHave`,
  `test_theRetryAddsNoSymbolToTheSubscriptionService` (verbatim from the brief, `RedesignSourceScan`
  + `CryptoKit.SHA256`).

Red output (`-only-testing` the three classes):
```
Testing failed:
	Value of type 'RedesignPaywallFlowModel' has no member 'retryProducts'
	Value of type 'PaywallFlowState' has no member 'isRetrying'
	Testing cancelled because the build failed.
```

`SubscriptionService.swift` digest measured at red and pasted into the pin:
`6c73616fffe0705bde2d4b79d60e1d9a461fb8799bd90fa28c00fde36adff33f`.

## The seam and the model

- `PaywallBridge` protocol gains `func refreshProducts() async -> Bool` (products only, never
  `prepare(forwardArrival:)`).
- `SeededPaywallBridge.refreshProducts()`: `entry == .ready(productsAvailable: true)`.
- `PaywallLiveBridge.refreshProducts()`: `await service.setup(); return !service.productsUnavailable
  && !service.products.isEmpty` — the same two facts `Self.entry` already reads, and the same
  `service.setup()` both shipped paywalls' own retry buttons call
  (`Screen13_Paywall.swift:234`, `PaywallView.swift:229-232`). `SubscriptionService.swift` itself is
  untouched (digest pin above).
- `PaywallFlowState.isRetrying: Bool = false`; `RedesignPaywallFlowModel.retryProducts()` per the
  brief, verbatim; `isRestoreEnabled` additionally excludes `state.isRetrying`.

## The screen

- Three new defaulted `PaywallScreen` parameters — `productsAvailable: Bool = true`,
  `isRetrying: Bool = false`, `retryAction: () -> Void = {}` — added to both the property defaults
  and the explicit `init`, so the fixture route (`DebugScreenRouter`'s `.paywall` case) is
  byte-identical when no seed is present.
- `footnote` is now `String?`, `nil` unless `productsAvailable` (no live product, no price claim).
- Plans block: `.opacity(productsAvailable ? 1 : TitheOpacity.heavy).disabled(!productsAvailable)`
  — the shipped dim (`Screen13_Paywall.swift:216-217`).
- New `storeNotice` draws the shipped notice + retry only when `!productsAvailable`, using
  `TitheQuietTextButton` (an existing Redesign primitive) and `TitheAccessibility.announce`. No new
  token, no shadow, no failure colour — matches `CLAUDE.md`'s redesign rules.
- `RedesignPaywallFlow` wires `productsAvailable: !model.state.isPrepared ||
  model.state.productsAvailable` (not something the brief spelled out): before `prepare()`
  resolves, `state.productsAvailable` starts `false` (`PaywallFlowState.initial`), and without this
  guard the screen would flash the store-unreachable notice during ordinary loading. The shipped
  `productsUnavailable` this mirrors starts `false` too (`SubscriptionService.swift:176`) and only
  flips once a fetch has actually come back empty, so "not yet prepared" now draws as
  ready-but-disabled, never as unreachable — confirmed by reading the shipped precedent, not
  assumed.

## What each state draws

- **Ready** (`productsAvailable: true`): plan cards live, footnote states the live/fallback price,
  no notice, no retry, CTA enabled (via the flow's `isPrimaryEnabled`).
- **Unavailable** (`productsAvailable: false`, `isRetrying: false`): plan cards dimmed and
  disabled, footnote absent (no price stated, none), notice
  "The App Store can't be reached, so the plans can't load.", "Try again" control, restore control
  still enabled (a returning subscriber needs it most here — `isRestoreEnabled` does not depend on
  `productsAvailable`).
- **Retrying** (`isRetrying: true`): same as Unavailable but the control reads "Trying…" and is
  disabled; restore is also disabled while retrying (`isRestoreEnabled` now excludes
  `state.isRetrying`).

## Capture aid (DEBUG only, new)

The DEBUG paywall bridge (`SeededPaywallBridge`) resolves `refreshProducts()` with no suspension
point, so tapping "Try again" through the seeded container flow flips `isRetrying` true then false
inside one run-loop pass — there is no frame a screenshot can land on. Added
`ScreenFixtures.paywallStoreState(from:)` (`Tithe/Debug/ScreenFixtures.swift`, whole-file `#if
DEBUG`) reading a new `-titheSeedPaywallStore <ready|unavailable|retrying>` launch flag, consumed
only inside the existing `.paywall` case of `DebugScreenRouter` (`Tithe/Debug/DebugScreenRouter.swift`,
also whole-file `#if DEBUG`) to set `PaywallScreen`'s two new parameters directly — no bridge, no
flow, no production hook. Absent, `paywallStoreState` returns `(true, false)`, so the fixture route
is unchanged. No new `ScreenNode` case: `DebugScreenRouterPinTests` still measures
`ScreenNode.allCases.count == 104`. `ReleaseFixtureBoundaryPinTests` (11 tests) stays green — the
new call sites live entirely inside the two files' own whole-file `#if DEBUG` fences.

## Mutation testing (by hand, restored after each)

1. **`paywall-footnote-always`** — removed `guard productsAvailable else { return nil }` from
   `footnote`. `PaywallSeededBridgeTests.test_thePaywallStatesNoPriceItDoesNotHave` failed as
   expected. Reverted; confirmed clean (`diff` against the pre-mutant file).

2. **`paywall-retry-is-prepare`** — replaced `retryProducts()`'s body with `await prepare()`.
   **Verification finding:** the brief's own `test_theRetryRefreshesProductsAndNothingElse`
   (verbatim, unmodified) did **not** fail against this mutant. Root cause: `SeededPaywallBridge`'s
   `entry` is fixed per instance (`.ready(productsAvailable: false)` in that test), and
   `prepare()`'s own `guard !state.isPrepared` makes a second call to it a true no-op — `isPrepared`
   stays `true`, `hasAdvanced` stays `false`, `isRetrying` stays `false` either way, because the
   mutant path never sets it and the correct path clears it back to `false` before returning. None
   of the three assertions the pin actually checks can distinguish the two implementations under
   this bridge configuration. This is flagged per the Engineering Method ("code is truth; verify
   every note, including a brief's own claims, against the shipping code") rather than silently
   accepted. **Fix:** added
   `test_theRetryCallsRefreshProductsAndNeverCallsPrepareAgain` (a call-counting bridge) to
   `RedesignPaywallFlowModelTests.swift`, alongside the brief's own test (kept, still a valid
   regression guard, just not the one that kills this particular mutant). Re-applied the mutant:
   the new test failed on both `bridge.prepareCalls` and `bridge.refreshCalls`
   (`Executed 1 test, with 2 failures`). Reverted; confirmed clean via `diff`.

3. **`paywall-new-service-method`** — appended `extension SubscriptionService { func
   mutantMethod() {} }` to `SubscriptionService.swift`. `PaywallSeededBridgeTests.
   test_theRetryAddsNoSymbolToTheSubscriptionService` failed on the digest assertion as expected.
   Reverted; confirmed clean via `diff`.

## Green

`-only-testing` per class, all > 0 executed:
- `RedesignPaywallFlowModelTests`: 17 executed (16 from the brief + the added counting test), 0
  failures.
- `PaywallSeededBridgeTests`: 6 executed, 0 failures.
- `PaywallLiveBridgeTests`: 5 executed, 0 failures.
- `ConvergencePinTests` (the `#if`-ban / restore-control pins on `PaywallScreen.swift` and
  `RedesignPaywallFlow.swift`): 19 executed, 0 failures — confirmed still green after this change.
- `ReleaseFixtureBoundaryPinTests`: 11 executed, 0 failures — confirms the new DEBUG-only capture
  aid stays inside its file's whole-file `#if DEBUG` fence.
- `DebugScreenRouterPinTests`: included in the same run, confirms `ScreenNode.allCases.count == 104`
  unchanged.

Flag-site count: `grep -rc "#if REDESIGN_ENABLED" Tithe --include='*.swift'` totals **34**,
unchanged. `Tithe.xcodeproj/project.pbxproj` untouched (`git status` confirms no changes to it).

## Builds

- Debug: `xcodebuild build -scheme Tithe -destination "id=E8ABAB3C-B453-4E75-99E2-B8084043B39E"
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposals` — **BUILD SUCCEEDED**
  (run twice: once at the pre-change baseline for the capture, once after implementing).
- Release: same destination/derivedDataPath, `-configuration Release` — **BUILD SUCCEEDED**.

## Full suite (once, at the end)

`xcodebuild test -scheme Tithe -destination "id=E8ABAB3C-B453-4E75-99E2-B8084043B39E"
-derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposals -only-testing:TitheTests`:

```
Test Suite 'All tests' passed at 2026-09-19 23:29:38.231.
	 Executed 2605 tests, with 4 tests skipped and 0 failures (0 unexpected) in 40.588 (41.161) seconds
```

Lane base (per the plan's Global Constraints, measured floor before this plan): **2601**. This
task added exactly **4** tests (`test_theRetryRefreshesProductsAndNothingElse`,
`test_theRetryCallsRefreshProductsAndNeverCallsPrepareAgain`,
`test_thePaywallStatesNoPriceItDoesNotHave`, `test_theRetryAddsNoSymbolToTheSubscriptionService`).
2601 + 4 = **2605 measured — matches exactly.** 0 failures.

## Restore, offline (what the brief could not know)

`RedesignPaywallFlowModel.restore()` (unchanged by this task) calls `bridge.restore()` regardless
of `productsAvailable` — `isRestoreEnabled` was already deliberately NOT gated on
`productsAvailable` (a returning subscriber needs restore most exactly when the store could not
list products, matching `Screen13_Paywall.swift:225-240`'s own placement of the restore control
next to its unavailable notice). Offline, the live bridge's `restore()` calls
`service.restore()` → `AppStore.sync()`, which will itself fail with no network; that failure
surfaces through the existing `PaywallRestoreOutcome.failed(message:)` path into the screen's one
alert (`RedesignPaywallFlow`'s `.alert`), unchanged by this task. The one behavioural change this
task makes to Restore: it is now also disabled **while a retry is in flight**
(`isRestoreEnabled` excludes `state.isRetrying`), so a member cannot start a restore that races a
product-list refresh. Coherent with "disabled while retrying; otherwise as the brief says."

## Captures

`.planning/redesign/paywall-store-unreachable/`:
- `paywall-normal-before.png` — pre-change (`git show HEAD:<file>` swapped into the seven touched
  non-test files, HEAD build, `-titheScreen paywall`, no seed).
- `paywall-normal-after.png` — post-change, same launch args. **`cmp paywall-normal-before.png
  paywall-normal-after.png` — byte-identical, exit 0.** (The Ready state is drawn from
  `DebugScreenRouter`'s literal `PaywallScreen(initialSelection: ScreenFixtures.
  redesignPlanSelection)` call site with no seed, so all three new parameters take their defaults —
  `productsAvailable: true, isRetrying: false` — identical to before this task.)
- `paywall-unreachable.png` — `-titheScreen paywall -titheSeedPaywallStore unavailable`. Plan cards
  dimmed, footnote absent, "The App Store can't be reached, so the plans can't load." plus
  "Try again" drawn where the footnote sat.
- `paywall-retrying.png` — `-titheScreen paywall -titheSeedPaywallStore retrying`. Same as
  unreachable, control reads "Trying…".

All four looked at directly (not just diffed). Label for every capture: simulator iPhone 17 Pro
(E8ABAB3C-B453-4E75-99E2-B8084043B39E) · Debug · text size 100% · fixture route.

Never tapped purchase or restore in any capture or test.
