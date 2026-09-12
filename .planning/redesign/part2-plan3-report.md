# Part 2 plan 3 report: the Convergence section (three nodes)

Plan: `.planning/plans/2026-09-12-redesign-convergence.md`. Branch `redesign-2026-09`, checkout
`/Users/irelandmcgill/Tithe` on the new machine (first session after the migration). Start HEAD
`613d2bd`. Task reports and the ledger: `.planning/redesign/part2-plan3-task-reports/`.

## 1. Outcome

All three Convergence nodes (`paywall`, `startingSchedule`, `celebration`) are wired behind
`REDESIGN_ENABLED` into the shipped onboarding state machine. `startingSchedule` and
`celebration` render live on every real launch: the starting schedule as OB-1's hybrid (the
shipped three-question intake handing its draft to the node-grammar reveal through one
additive hook, "Looks right" performing the shipped `acceptAll` writes and handing the draft's
earliest hour to `OnboardingState.startingScheduleEarliestHour`, "Start from nothing" writing
nothing), the celebration over that hour as the node's bare 12-hour number with "Enter Tithe"
calling `completeOnboarding()`. The paywall is wired as `RedesignPaywallFlow` over a
`PaywallBridge` protocol, but only the DEBUG seeded conformer ships on this lane: a real launch
still shows the shipped `Screen13_Paywall`, because the live conformer (StoreKit, a money-path
surface, ruling B2's reading) is staged as a proposal on the throwaway branch
`proposal/paywall-live-bridge` (`.planning/proposals/2026-09-12-paywall-live-bridge.{md,patch}`,
patch applies clean to the lane head, focused suite 71/0), ready for the founder to convert
(`must-fix-before-c7.md` item 9). It can travel with the link bridge (item 7).

**Suite and floor.** The full iOS suite at `b832e68` measured **2122 total, 2118 passed, 4
skipped, 0 failed** (`xcrun xcresulttool get test-results summary`, session scratch
`plan3/fullsuite-*.xcresult`). `MIN_IOS_TESTS` moved `2073 -> 2122` (`scripts/ship-check.sh:74`),
history line appended, commit `f12bc6f`. Arithmetic in the history line, matching the measured
total exactly. Ship check: see §6.

## 2. Three-node table

Every node's seeded-route capture (through the real container, driven by DEBUG launch
arguments) is byte-identical (`cmp`) to its fixture-route capture. compare.mjs values are
against the drop's 2x references; "recorded" is the registration-round value (G17).

| node | container case | seeded args (after `-titheSeedOnboarding <case> -titheSeedMethod future`) | cmp | sha256 (16) | compare.mjs | recorded | pass |
|---|---|---|---|---|---|---|---|
| paywall | `.paywall` (DEBUG seed route only) | `-titheSeedPaywall ready` | identical | `2cc984d72d99b2e9` | 2.38% | 2.38% | ✓ text gate |
| startingSchedule | `.startingSchedule` | `-titheSeedSchedule reveal -titheSeedScheduleRows spec` | identical | `e29b9629abf0fa2a` | 1.54% | 1.54% | ✓ text gate |
| celebration | `.celebration` | `-titheSeedCelebrationHour 7` | identical | `9b2b770de8b48877` | 1.33% | 1.33% | ✓ photo gate |

Band attribution (FD-11): every value equals its registration-round value to the hundredth;
wiring changed no pixel on any node (the `cmp`), so the residual bands are the ones already
attributed in `attribution-register.md` for these three nodes.

**Live-route and variant captures, beside their fixtures** (`$DROP/build/shots/`):

- `startingSchedule-live.png` (`e454482995299d48`), seeded answers `morning,coupleBlocks,weekdays`
  through the real `StartingScheduleBuilder.build`: two rows, both labelled "Mornings", `MON–FRI`,
  `8:00–8:45 AM` and `1:00–1:45 PM`. The difference from the fixture (three illustrative named
  rows) is the expected one ruling C3 describes; the duplicate label is FD-28's sub-item.
- `startingSchedule-intake.png` (`98d31189f411bab0`): the shipped intake in its shipped chrome,
  what a flagged build shows before the reveal. must-fix item 8, FD-28.
- `celebration-nodraft.png` (`51f7b68cc6969205`): no hour, the line dropped.
- `paywall`: prices are the fallback pair on both routes (a `simctl` launch carries no StoreKit
  configuration), identical by construction.

## 3. Live walks and what stands in for them

**Not walked interactively.** The simulator integration on this machine is blocked until
`sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` is run (founder; the session
cannot). Labelled per the method:

- Starting schedule accept path: the container's `ScheduleWriter` body is the shipped `acceptAll`
  line for line (*verified-in-code*, `StartingScheduleFlowView.swift:207-226`); the model's
  write / hour-handoff / advance order, the empty exit, once-only completion and back are
  *verified by recorder tests*; the reveal over a real builder draft is *verified by capture*
  (`startingSchedule-live.png`). The SwiftData insert and `ScheduleService.register` through the
  container on a running app: *not-yet-checked*. The walk is the first item for the next session
  once the developer directory is switched.
- Paywall purchase: the live route is the Task 2 proposal; the seeded route's outcomes
  (`subscribed`, `pending`, `cancelled`, `failed`) are pinned by the model tests, not walked.
- Celebration: `completeOnboarding()` is the shipped exit, unchanged; the hour mapping is pinned.

## 4. Gap Audit disposition (G1 to G17)

| G# | disposition |
|---|---|
| G1 | Done (seeded), Task 1; live route staged as a proposal, Task 2, pending the founder's conversion. |
| G2 | Done, Task 1. Pill disabled in flight; pending and failed show the shipped alert strings; cancelled stays. |
| G3 | Done, Task 1 (`prepare()`; seeded returns the seeded entry) and Task 2 (live mirrors `:79-119`, bypass included). |
| G4 | Done in part, Task 1: the pill disables when no product is available on the live route (`.ready(productsAvailable: false)`). The message and retry are **FD-30** (Designer). |
| G5 | Carried, **FD-29** (Founder/Designer). The bridge's `restore()` and the model's handling exist; no control is drawn. |
| G6 | Done, Task 1. `back()` calls `state.goBack()`. |
| G7 | Carried (Designer): the post-onboarding hard paywall `PaywallView` has no node. |
| G8 | Done, Task 3, ruling C2 (OB-1 hybrid); **FD-28** registers the derivation alternative. |
| G9 | Done, Task 3, ruling C3 (`RedesignScheduleRowMapping`, pinned). "Sat–Sun" PROPOSED under FD-28. |
| G10 | Done, Task 3. Writes through the container's `ScheduleWriter`; the OB-1 hour handoff now has its writer. |
| G11 | Done, Task 3. Nothing written, hour nil, advance. |
| G12 | Done, Task 3. Reveal back returns to the mounted intake; the intake keeps the shipped no-back. |
| G13 | Done, Task 4, ruling C4 (`RedesignCelebrationMapping.displayHour`, pinned with a non-7 mutant). |
| G14 | Done, Task 4, ruling C5 (haptic once). |
| G15 | Nothing needed. |
| G16 | Done, Tasks 1, 3, 4 (five seed flags, all parse-pinned). |
| G17 | Recorded; every value unchanged. |

## 5. Rulings and session rulings

C1 to C6 as written in the plan, none reversed. Session rulings S1 to S5 in
`part2-plan3-task-reports/sdd-ledger.md` (one commit for Tasks 3 and 4; narrowed mutant runs
for Task 1's b and c; the drop's `compare.mjs` shots path symlink; the deferred live walk; the
proposal's Step 0 merge and its three hand-resolved conflicts).

## 5b. Independent review and fix round

A general-purpose reviewer (read-only, dispatched from this session) read `613d2bd..f12bc6f`
against the plan, `CLAUDE.md`, and every shipped source the wiring cites. Findings and their
disposition (commit `1053055`):

| # | severity | finding | fix |
|---|---|---|---|
| I1 | Important | The comment on `StartingScheduleFlowView.onDraft` claimed the shipped call site was pinned; no such test existed. | `RedesignStartingScheduleFlowModelTests.test_shippedContainerNeverSetsOnDraft` (comment-stripped scan of `Tithe/OnboardingContainerView.swift`); the comment names it. Mutant f (set `onDraft: nil` at the shipped call site) killed. |
| I2 | Important | Intake-to-reveal and reveal-Back flipped `step` with no animation; the shipped reveal fades under `TitheAnimation.standard` with Reduce Motion honoured. | Both calls wrapped in `withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion:))`; `@Environment(\.accessibilityReduceMotion)` on the flow. |
| M3 | Minor | `isPrimaryEnabled` read a private, unpublished `hasAdvanced`; after an advance from `entitlementChanged` the outgoing pill could render enabled. | `hasAdvanced` moved into `PaywallFlowState` (published), mirroring the shipped `@State hasAdvanced`. |
| M4 | Minor | Accepting an empty draft (DEBUG-reachable only) wrote nothing and handed nil after `write([])`; the shipped reveal disables accept on an empty draft. | `accept()` routes an empty draft to `startFromNothing()`. Pinned by `test_acceptOnAnEmptyDraftIsTheEmptyExit`; mutant e (drop the guard) killed. |
| M5 | Minor | Seed parse and builder run in `init` outside the `StateObject` autoclosure, re-run on every container re-render. | Moved inside the autoclosure. |
| M6 | Minor | A doc comment named a test file that does not exist. | Corrected. |
| M7 | Minor | The intake's "Not now" advanced without handing nil to the hour handoff. | `onFinish: { setEarliestHour(nil); onComplete() }`. |

Verified clean by the reviewer: the paywall and schedule mirrors against their shipped sources
line by line, the money-path gate (no `purchase`/`restore`/`setup`/`Transaction.`/`AppStore.`
call outside the bridge seam; the seeded conformer under `#if DEBUG`), the Release-compile
boundary, the mounted-intake ZStack (hit testing and VoiceOver both blocked), the alert
binding and `@StateObject` inits, test hang risk (none), and brand voice (the only new
member-reachable string is "Sat–Sun").

Focused run after the fixes: 61 tests, 0 failures. The proposal patch was re-checked against
the post-fix head: applies clean (it touches no file the fixes touched).

## 6. Ship check

`bash scripts/ship-check.sh` at `0a6a331` (floor 2124), default device (`iPhone 17`) and default
DerivedData (`tithe-shipcheck`): **PASS**. iOS 2124 executed, 4 skipped, 0 failures; backend
104/104; Release build clean; amount-clamp guard clean. Log: session scratch
`plan3/ship-check-plan3d.log`.

Three earlier attempts with `TITHE_DD=tithe-redesign-p3` (the lane's own DerivedData, shared
with this session's direct test runs and mutant runs) died in the test runner ("hung before
establishing connection", zero tests, ~340 s) on both `tithe-p3-sim` and `iPhone 17`, while
direct `xcodebuild test` runs against that same DerivedData passed. The script's own comment
on `DERIVED_DATA` names this class (a build-service instance poisoned by a day of concurrent
builds and mid-build kills, isolated by giving the gate its own path); the gate is run with its
default from here on. Machine finding, ledger S7.

## 7. Commits on the lane

`f9e823f` (Task 1 + the plan), `b832e68` (Tasks 3 and 4), `f12bc6f` (floor), the Task 2 docs
commit, and this report's commit. Proposal branch: `049f71c` (v1 as cut), `27f9b87` (Step 0
merge), patch cut from there.

## 8. Carried items, with owners

- **Founder:** convert the paywall live bridge (item 9; can travel with the link bridge, item 7); FD-28 (intake under the flag, the derivation alternative, the duplicate row label, "Sat–Sun"); FD-29 (restore control); FD-30 (store-unreachable state, and whether the system alert stays); run the developer-directory switch so the next session can walk the hybrid on the simulator.
- **Designer:** an intake node in the section's grammar (or nothing, if FD-28 goes the other way); restore and store-unreachable states on `paywall`; the post-onboarding hard paywall (G7).
- **Eng, next:** the live walk of the hybrid (accept and start-from-nothing, App Group keys and `FocusSchedule` rows read back); then Home (11 nodes, founder hard stop).
