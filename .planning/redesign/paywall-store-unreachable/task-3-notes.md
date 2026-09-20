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

## What each state draws (as of fix round 2 — supersedes the section as originally shipped)

- **Ready** (`showsPlans: true`, `isPrimaryEnabled: true`): plan cards live, footnote states the
  live/fallback price, no notice, no retry, CTA enabled.
- **Ordinary first load** (not yet `isPrepared`): `showsPlans` is `true` (cards + footnote drawn,
  today's appearance, unchanged), CTA already dimmed via `isPrimaryEnabled` alone (`isPrepared`
  false) — the notice never shows here.
- **Unavailable** (`showsPlans: false`, `isRetrying: false`): plan cards **not drawn at all**
  (ruling T3-1 — not merely dimmed), footnote absent (no price stated, none), notice "The App
  Store can't be reached, so the plans can't load.", "Try again" control, CTA disabled and dimmed
  (the pill's own existing disabled style), restore control still enabled (a returning subscriber
  needs it most here — see "Restore, offline" below).
- **Retrying** (`showsPlans: false`, `isRetrying: true`): same as Unavailable — cards still not
  drawn, CTA still disabled — but the control reads "Trying…" and is itself disabled; restore is
  also disabled while retrying (`isRestoreEnabled` excludes `state.isRetrying`).

## Capture aid (DEBUG only, new)

The DEBUG paywall bridge (`SeededPaywallBridge`) resolves `refreshProducts()` with no suspension
point, so tapping "Try again" through the seeded container flow flips `isRetrying` true then false
inside one run-loop pass — there is no frame a screenshot can land on. Added
`ScreenFixtures.paywallStoreState(from:)` (`Tithe/Debug/ScreenFixtures.swift`, whole-file `#if
DEBUG`) reading a new `-titheSeedPaywallStore <ready|unavailable|retrying>` launch flag, consumed
only inside the existing `.paywall` case of `DebugScreenRouter` (`Tithe/Debug/DebugScreenRouter.swift`,
also whole-file `#if DEBUG`) to set `PaywallScreen`'s parameters directly — no bridge, no flow, no
production hook. Absent, `paywallStoreState` returns `(true, false, true)`, so the fixture route is
unchanged. No new `ScreenNode` case: `DebugScreenRouterPinTests` still measures
`ScreenNode.allCases.count == 104`. `ReleaseFixtureBoundaryPinTests` (11 tests) stays green — the
new call sites live entirely inside the two files' own whole-file `#if DEBUG` fences.

**Fix round 1 correction:** the first round of this capture aid returned only `(productsAvailable,
isRetrying)` and the router call site never passed `isPrimaryEnabled` at all — `PaywallScreen`'s own
default (`true`) rendered "Start the trial" at full brightness in `paywall-unreachable.png`. See
"Fix round 1" below.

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
  (run at the pre-change baseline for the capture, after the original implementation, and again
  after fix rounds 1 and 2).
- Release: same destination/derivedDataPath, `-configuration Release` — **BUILD SUCCEEDED** (run
  after the original implementation and again after fix rounds 1 and 2).

## Full suite (once, at the end of each round)

Original round: `Executed 2605 tests, with 4 tests skipped and 0 failures` (lane base 2601 + this
task's first 4 tests).

Fix round 1, after the runner "hung before establishing connection" once (`xcrun simctl shutdown
E8ABAB3C-B453-4E75-99E2-B8084043B39E` then `boot`, retried clean):

```
Test Suite 'All tests' passed at 2026-09-19 23:51:14.668.
	 Executed 2610 tests, with 4 tests skipped and 0 failures (0 unexpected) in 40.293 (40.867) seconds
```

2605 + 5 fix-round-1 tests (`test_showsPlansAndCTAAreSeparateQuestionsOverTheSameState`,
`test_showsPlansAndCTAStayHiddenWhenARetryStillFindsNoProduct`,
`test_thePaywallDrawsNoPlanCardsWithoutAProduct`,
`test_paywallStoreStateKeepsTheCTAConsistentWithProducts`,
`test_theRouterWiresIsPrimaryEnabledFromTheFixture`) = **2610 measured — matches exactly.** 0
failures. Lane base 2601 + this task's 9 tests total = 2610.

Fix round 2:

```
Test Suite 'All tests' passed at 2026-09-20 00:20:12.732.
	 Executed 2613 tests, with 4 tests skipped and 0 failures (0 unexpected) in 40.797 (41.469) seconds
```

2610 + 3 fix-round-2 tests (`test_restoreDuringARetryIsANoOp`,
`test_paywallStoreStateKeepsRestoreDisabledOnlyWhileRetrying`,
`test_theRouterWiresIsRestoreEnabledFromTheFixture`) = **2613 measured — matches exactly.** 0
failures. Lane base 2601 + this task's 12 tests total = 2613.

## Restore, offline — decision (what the brief could not know)

**Decision: Restore purchases stays enabled in the Unavailable state (disabled only while
retrying).** `RedesignPaywallFlowModel.restore()` (unchanged by this task) calls `bridge.restore()`
regardless of `productsAvailable` — `isRestoreEnabled` was already deliberately NOT gated on
`productsAvailable` (a returning subscriber needs restore most exactly when the store could not
list products, matching `Screen13_Paywall.swift:225-240`'s own placement of the restore control
next to its unavailable notice — the shipped precedent this task follows, not a new call).
Offline, the live bridge's `restore()` calls `service.restore()` → `AppStore.sync()`, which will
itself fail with no network; that failure is not a silent hang — it surfaces through the existing
`PaywallRestoreOutcome.failed(message:)` path into the screen's one alert (`RedesignPaywallFlow`'s
`.alert`, unchanged by this task) with a concrete message. That is "useful" in the sense that
matters here: the member is told the attempt failed rather than being left with a dead control, and
a subscriber who already paid and reinstalled onto an unreachable network is exactly who needs the
control visible even if the immediate attempt won't succeed. The one behavioural change this task
makes to Restore: it is now also disabled **while a retry is in flight**
(`isRestoreEnabled` excludes `state.isRetrying`), so a member cannot start a restore that races a
product-list refresh.

## Fix round 1 (2026-09-20) — cards must not draw at all, and the CTA must actually dim

The controller looked at `paywall-unreachable.png` and found two defects against the task's own
rule and against the defect being closed:

1. The plan cards still drew "$79.99" / "$6.67 a month, billed yearly" / "$9.99" — merely dimmed.
   A dimmed price is still a stated price, and these were the fallback constants, not a loaded
   product. **Ruling T3-1 (supersedes the plan's own state matrix, which said "cards dimmed"):**
   with no product the plan cards are **not drawn at all** — house rule, empty modules disappear
   (`CLAUDE.md` Do-NOT 8). `PaywallScreen.swift`: the `TithePlansBlock(...)` call is now wrapped in
   `if productsAvailable { … }` instead of carrying `.opacity(...).disabled(...)` modifiers, which
   are removed. No layout invention beyond removing the cards — `storeNotice` already sat directly
   under the (now-absent) plans block in the same leading-aligned `VStack`, at the same horizontal
   inset the footnote always had, so nothing else moved.
2. "Start the trial" rendered at full brightness in the unreachable capture, as if enabled.
   **Root cause:** the DEBUG single-screen fixture route (`DebugScreenRouter`'s `.paywall` case)
   never passed `isPrimaryEnabled` at all, so `PaywallScreen`'s own default (`true`) rendered. The
   REAL flow (`RedesignPaywallFlow` → `RedesignPaywallFlowModel`) already computed
   `isPrimaryEnabled` correctly (`state.isPrepared && state.productsAvailable && …` — already
   false whenever there is no product, prepared or retrying); this was a capture-fixture-only bug,
   not a model bug. Separated the two meanings, per the controller's instruction, by giving each
   its own named question:
   - **"Show the unreachable notice / hide the cards"** → new `RedesignPaywallFlowModel.showsPlans:
     Bool { !state.isPrepared || state.productsAvailable }` — true through ordinary first load
     (today's appearance, unchanged, no flash) and once a product is confirmed; false only once
     `prepare()` has actually returned with none. Wired to `PaywallScreen`'s `productsAvailable`
     parameter (`RedesignPaywallFlow.swift`).
   - **"CTA enabled"** → the model's pre-existing `isPrimaryEnabled` (unchanged), and for the DEBUG
     fixture route, `ScreenFixtures.paywallStoreState(from:)` now ALSO returns `isPrimaryEnabled:
     productsAvailable && !isRetrying` (one rule, computed once, so the two can't drift again), and
     `DebugScreenRouter`'s `.paywall` case now passes it explicitly.
   - **Ordinary first load stays exactly as before this task:** `showsPlans` is `true` (cards
     drawn, footnote drawn from the fallback/live price, no notice) and `isPrimaryEnabled` is
     `false` (via `isPrepared` alone) — the notice never flashes during ordinary loading, and the
     normal before/after capture stays byte-identical (re-verified below).

**Tests added first (red, for the right reason — the assertions failed against the pre-fix-round-1
code before the fix landed):**
- `RedesignPaywallFlowModelTests.test_showsPlansAndCTAAreSeparateQuestionsOverTheSameState` —
  *** NAMED MUTANT (cards-drawn-without-products) — hardcode `showsPlans` to always `true`: dies on
  the third assertion. *** *** NAMED MUTANT (cta-enabled-without-products) — drop
  `state.productsAvailable` from `isPrimaryEnabled`: dies on the fourth assertion. ***
- `RedesignPaywallFlowModelTests.test_showsPlansAndCTAStayHiddenWhenARetryStillFindsNoProduct` —
  a retry that still finds nothing must not bring the cards or the CTA back.
- `PaywallSeededBridgeTests.test_thePaywallDrawsNoPlanCardsWithoutAProduct` — source-scan: the old
  `.opacity(productsAvailable ? 1 : TitheOpacity.heavy)` dimming is gone, and `TithePlansBlock(`
  sits after `if productsAvailable {` in the file.
- `PaywallSeededBridgeTests.test_paywallStoreStateKeepsTheCTAConsistentWithProducts` — the fixture's
  own `isPrimaryEnabled` is `false` for both `unavailable` and `retrying`, `true` for absent/`ready`.
- `PaywallSeededBridgeTests.test_theRouterWiresIsPrimaryEnabledFromTheFixture` — source-scan: the
  router call site actually passes `isPrimaryEnabled: store.isPrimaryEnabled`, not relying on the
  screen's own default.

Mutation-verified by hand the same way as the original round (mutant applied, target test observed
to fail, mutant reverted, `diff` confirmed clean):

4. **`cards-drawn-without-products`** — `RedesignPaywallFlowModel.showsPlans` hardcoded to `true`.
   `test_showsPlansAndCTAAreSeparateQuestionsOverTheSameState` failed (1 failure). Reverted;
   `diff` clean.
5. **`cta-enabled-without-products`** — dropped `state.productsAvailable` from
   `RedesignPaywallFlowModel.isPrimaryEnabled`. Same test failed (1 failure). Reverted; `diff`
   clean.
6. **`cards-drawn-without-products` (screen source)** — `PaywallScreen.swift`'s `if
   productsAvailable {` around the plans block changed to `if true {`.
   `PaywallSeededBridgeTests.test_thePaywallDrawsNoPlanCardsWithoutAProduct` failed. Reverted;
   `diff` clean.
7. **`cta-enabled-without-products` (fixture)** — `ScreenFixtures.paywallStoreState` changed to
   always return `isPrimaryEnabled: true`.
   `PaywallSeededBridgeTests.test_paywallStoreStateKeepsTheCTAConsistentWithProducts` failed (2
   failures). Reverted; `diff` clean.

## Fix round 2 (2026-09-20) — review: SAFE TO LAND, with follow-ups

Five items, addressed in this round; two more (findings 1 and 2) explicitly left alone per the
reviewer's instruction and raised below instead.

**(3) `restore()` could race a retry.** `RedesignPaywallFlowModel.restore()` guarded
`!state.isRequesting` but not `!state.isRetrying`, while `retryProducts()` guarded both —
`isRestoreEnabled` already read disabled during a retry (drawn correctly), but the INTENT itself
had no such guard, so a call that reached `restore()` some other way (a double-tap race, a future
second control) would have started a real `bridge.restore()` while a refresh was in flight. Added
`!state.isRetrying` to `restore()`'s guard (`RedesignPaywallFlowModel.swift`, next to the shipped
`:238-256` comment). Test first: `RedesignPaywallFlowModelTests.test_restoreDuringARetryIsANoOp`,
an `AsyncStream`-gated bridge that counts `restore()` calls, landing `model.restore()` reliably
while `state.isRetrying` is still `true` (RED confirmed: `restoreCalls` was `1`, expected `0`).
*** NAMED MUTANT (restore-races-retry) — drop `!state.isRetrying` from `restore()`'s guard: dies
on the restore-call-count assertion. *** Mutated, confirmed RED (2 failures), reverted, `diff`
clean.

**(4) The fixture never carried `isRestoreEnabled`.** Same shape as fix round 1's
`isPrimaryEnabled` gap: `paywall-retrying.png` showed "Restore purchases" bright because
`ScreenFixtures.paywallStoreState` didn't name it and `DebugScreenRouter`'s `.paywall` case fell
back to `PaywallScreen`'s own default (`true`). Added `isRestoreEnabled: !isRetrying` to
`paywallStoreState`'s return tuple (disabled only while retrying — NOT while merely unavailable,
matching `RedesignPaywallFlowModel.isRestoreEnabled`'s own rule) and wired it into the router call
site. Pinned: `PaywallSeededBridgeTests.test_paywallStoreStateKeepsRestoreDisabledOnlyWhileRetrying`,
`test_theRouterWiresIsRestoreEnabledFromTheFixture`. *** NAMED MUTANT
(restore-enabled-while-retrying) — return `true` regardless of `isRetrying`: dies on the third
assertion. *** Mutated, confirmed RED (1 failure), reverted, `diff` clean. Re-captured
`paywall-retrying.png` — see Captures below.

**(5) The notice and retry rendered centered, not leading-aligned.** The doc comment at
`PaywallScreen.swift` (near the old `:97-98`, the footnote's own position) said the notice sits
where the footnote sat — but the footnote was leading-aligned with the headline (a plain `Text` in
a `VStack(alignment: .leading)`, no extra frame), and `storeNotice`'s inner `VStack` used the
default `.center` alignment for its own two children, with `TitheQuietTextButton` additionally
carrying its OWN internal `.frame(maxWidth: .infinity)` (no alignment — defaults `.center`), the
shape it wants when centered under a full-width pill (`bottomCTA`'s own usage) but wrong here.
Fixed three things, in the shape `LinkCheckingScreen.noticeLine` already establishes for a single
leading-aligned line: `VStack(alignment: .leading, ...)` (was default `.center`),
`.multilineTextAlignment(.leading)` on the notice `Text`, and `.fixedSize(horizontal: true,
vertical: false)` on the `TitheQuietTextButton` call to un-stretch it back to its own content
width so the VStack's leading alignment actually has something narrower than full-width to place.
No copy change, no new layout — three modifiers. Re-captured `paywall-unreachable.png` and
`paywall-retrying.png` (both now show the notice and the control flush with the headline's left
edge) and re-ran `cmp` on the normal pair (still byte-identical — `storeNotice` never renders in
the Ready state, so this change cannot touch it).

**(7) Register line citations were stale.** Row citations for the three round-1 strings named
`PaywallScreen.swift:194/196/198`; by fix round 2 the file had grown (new doc comments, the
alignment fix) and the real lines are `:214/216/218`. Corrected via the same Python `csv`,
`lineterminator='\n'` approach as round 1 — `git diff --stat`: `1 file changed, 3 insertions(+), 3
deletions(-)`.

**(8) `test_thePaywallStatesNoPriceItDoesNotHave` read raw source.** A `.contains` scan over the
raw file is satisfiable by a comment naming the same tokens — this file's own header prose already
names `Copy.storeUnreachable` etc. to explain the guard, so a real reversion of the CODE could in
principle still pass if a comment kept the words nearby. Changed to read through
`RedesignSourceScan.codeOnly(...)` first, the same comment-stripping helper
`test_theRetryAddsNoSymbolToTheSubscriptionService` and the fix-round-1 pins already use.

## Raised, not fixed — for the founder as a proposal (review findings 1 and 2)

Per the reviewer's instruction, these are left alone this round (not money-path themselves, but
close enough to the paywall's price-truth guarantee that they deserve a founder look rather than a
same-session fix). The reviewer's message named them only as "finding 1 (partial product load)"
and "finding 2 (pre-prepare fallback price)" with no file:line of its own in what reached this
session — the citations below are this session's OWN verification of the code the finding
describes, labelled *verified-in-code*, not a reproduction of the reviewer's original line numbers
(which were not included in the summary handed to this session).

1. **Partial product load reads as fully available.** `PaywallLiveBridge.entry(...)`
   (`Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift:70-73`) and `refreshProducts()`
   (`:63-66`) both derive availability from `!service.productsUnavailable && !service.products.
   isEmpty` — true the moment ANY product has loaded, not once BOTH the annual and monthly SKUs
   have. If the App Store returns only one of the two (a real StoreKit failure mode, not
   hypothetical), the screen would show `showsPlans: true` and a live price for the loaded plan,
   while `PaywallScreen.priceLabel(for:)` (`Tithe/Screens/Redesign/PaywallScreen.swift:136-139`)
   silently falls back to `plan.fallbackPrice` for the OTHER plan — the same "a price the app does
   not have, stated as if live" defect this task closed, just narrower and still open for a
   partial catalog. Fixing it means deciding what "available" should mean (both SKUs vs. at least
   one, and what the screen draws for a plan that never loads) — a product decision, not a pure
   bug fix, hence a proposal.

2. **The pre-prepare window still shows a fallback price as if live.** `showsPlans`
   (`Tithe/Screens/Redesign/Integration/RedesignPaywallFlowModel.swift:80-82`) is deliberately
   `true` before `isPrepared` — necessary so ordinary first load draws exactly as it did before
   this task and the notice never flashes (fix round 1's own fix). But that same `true` also lets
   `footnote` (`PaywallScreen.swift:146-152`) compute and draw a price during that window, and
   `priceLabel(for:)`'s fallback means the number shown before `prepare()` resolves can be the
   FALLBACK constant, not a live one — for however long `PaywallLiveBridge.prepare`'s
   `service.setup()` actually takes on a real network. This is the same class of defect Task 3 was
   opened to close, surviving in the one window this task deliberately chose not to touch (fixing
   it would mean either hiding the footnote during ordinary loading too — which changes what
   "keep today's appearance" means — or finding another signal for "prepared enough to trust the
   price," both product calls for the founder, not something to decide unilaterally here).

## Fix round 3 (2026-09-20) — the retry label shares the notice's leading edge

The controller looked at `paywall-unreachable.png` and `paywall-retrying.png` again: the notice
now shares the headline's leading edge (fix round 2 fixed that), but the retry control's TEXT
("Try again" / "Trying…") still sat ~14pt right of it. Root cause, found by reading
`TitheQuietTextButton` (`Tithe/Components/Redesign/AuditContentBlocks.swift:42-58`): its label
carries `.padding(.horizontal, Metrics.horizontalPadding)` (`18`pt) BEFORE the outer
`.frame(maxWidth: .infinity)` — fix round 2's `.fixedSize(horizontal: true, vertical: false)`
correctly un-stretched the button's bounding box back to hug its own content, so the two views'
BOUNDING BOXES shared a leading edge, but the button's own internal 18pt inset still pushed the
LABEL 18pt right of that box's edge, and nothing had compensated for it.

**Fix:** one more modifier on the same call site, `.padding(.leading,
-TitheQuietTextButton.Metrics.horizontalPadding)` — named by the primitive's own constant, not a
magic number — shifting the whole (already-padded) control left by exactly its own inset, so the
label's leading edge, not the tap target's, lands on the notice's. The tap target itself is
unchanged in size (still the full padded width and 44pt height); it is only repositioned.
`TitheQuietTextButton` itself is untouched. Grepped every call site (`grep -rn
"TitheQuietTextButton(" Tithe`): seven total —
`Tithe/Screens/Redesign/PaywallScreen.swift:181` (retry, the one touched) and `:197` (restore, in
`bottomCTA`, untouched), plus `LinkChooseScreen.swift:102`, `LinkCheckingScreen.swift:78`,
`LinkConsentScreen.swift:313`, `SettingsScreens.swift:93,368`, `AuditIntroScreen.swift:57` — none
of the other six were touched, and "Restore purchases" still renders centered under the CTA as
before (unchanged code, confirmed in the re-capture below).

**Test:** one assertion added to the existing screen pin,
`PaywallSeededBridgeTests.test_thePaywallDrawsNoPlanCardsWithoutAProduct` (source-scan, consistent
with its sibling assertions in the same test): `code.contains(".padding(.leading,
-TitheQuietTextButton.Metrics.horizontalPadding)")`.

**Measured (Python/PIL, leftmost non-background pixel in each text's row band, both captures,
`threshold` 30–40 on max(R,G,B) against the near-black ground):**

| Image | Headline "F" | Notice "T" | Retry "T"/"T" |
|---|---|---|---|
| `paywall-unreachable.png` | x=77 | x=72–73 | x=73 |
| `paywall-retrying.png` | x=77 | x=72–73 | x=73 |

Notice and retry-label leading edges land within 1px of each other in both captures — well inside
anti-aliasing noise for two different glyphs ("T" of "The" vs "T" of "Try"/"Trying"), i.e.
effectively the same x. The headline's own glyph ("F") starts a few px further right, which is
expected: it's a different, bolder typeface/weight with its own left side-bearing, not a layout
offset — the notice and headline share the same VStack leading guide, confirmed already in fix
round 2's alignment fix.

`cmp` on the normal pair: still byte-identical (`storeNotice` never renders in the Ready state, so
this call-site-only change cannot touch it).

## Captures

`.planning/redesign/paywall-store-unreachable/`:
- `paywall-normal-before.png` — pre-change (`git show HEAD:<file>` swapped into the seven touched
  non-test files, HEAD build, `-titheScreen paywall`, no seed). Unchanged since the original round
  (still the true pre-Task-3 baseline).
- `paywall-normal-after.png` — re-captured after fix round 3, same launch args. **`cmp
  paywall-normal-before.png paywall-normal-after.png` — byte-identical, exit 0** (re-verified after
  every round; the Ready state never renders `storeNotice`, so none of rounds 1–3 can touch it).
- `paywall-unreachable.png` — re-captured after fix round 3, `-titheScreen paywall
  -titheSeedPaywallStore unavailable`. Plan cards absent, footnote absent, notice "The App Store
  can't be reached, so the plans can't load." and "Try again" **leading-aligned with the headline,
  label included** (fix round 3), CTA visibly dimmed and disabled, restore enabled.
- `paywall-retrying.png` — re-captured after fix round 3, `-titheScreen paywall
  -titheSeedPaywallStore retrying`. Same as unreachable (cards absent, CTA dimmed, leading-aligned
  notice/control label) but the control reads "Trying…" and restore reads disabled.

All four looked at directly at every round (not just diffed). Label for every capture: simulator
iPhone 17 Pro (E8ABAB3C-B453-4E75-99E2-B8084043B39E) · Debug · text size 100% · fixture route.

Never tapped purchase or restore in any capture or test.

## Simulator recovery log

The runner hung ("hung before establishing connection" / "Early unexpected exit... Test crashed
with signal kill before establishing connection") twice across this task's rounds — once during
fix round 1's focused run, once during fix round 2's. Both times: `xcrun simctl shutdown
E8ABAB3C-B453-4E75-99E2-B8084043B39E` then `xcrun simctl boot E8ABAB3C-B453-4E75-99E2-B8084043B39E`
(that device only), then the exact same `xcodebuild test` command retried clean. No other
simulator or DerivedData path was touched.
