# The kill switch, on the redesign surfaces — STAGED PROPOSAL

**Status: NOT APPLIED.** Nothing in this proposal is on `redesign-2026-09`. It is a branch, a
patch and this document. Converting it is a founder act.

| | |
|---|---|
| Ruling | Founder, 2026-09-19 — register §T addendum 11 |
| Proposal branch | `proposal/kill-switch-redesign` @ `0251432` |
| Docs branch | `proposal/kill-switch-docs` (this file + the patch + the captures) |
| Base | `83c032b` (lane head at time of writing; the lane moved twice during this work) |
| Patch | `.planning/proposals/2026-09-19-kill-switch-redesign.patch` — `git apply --check` clean against `83c032b` |
| Files | 4 source, 1 test file, 1 project registration |
| Money path | Gating only. No transfer, settlement or consequence-execution logic is touched. Nothing was deployed, and no network service was called. |

## The ruling

> "kill-switch filter yes,  WitnessRule digest pin yes"
>
> — Founder, 2026-09-19, `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T addendum 11

Background: `.planning/FOUNDER-OPEN-DECISIONS.md` FD-123's kill-switch paragraph, and the
release-flag plan's D-R1. (The WitnessRule digest pin half of the ruling landed separately as
`4bf8949`; this proposal is the kill-switch filter half only.)

## What the switch is, and what was wrong

`config/launch.savingsEnabled` withdraws the Future (savings) path without an app update. The
AUTHORITATIVE gate is the backend — `createDwollaCustomer` and `initiateDwollaTransfer` refuse
while it is false, so money stops even on stale clients (`LaunchConfigService.swift:5-15`). The
client mirror exists so the UI stops OFFERING a path that is dark.

In Release the mirror fails closed: the seed is the cached value or `false`, there is one fetch
per launch, and only an explicit `true` enables (`LaunchConfigService.swift:36-39, 45-58, 65-85`).

Before this proposal the switch was honoured by **two** surfaces, both in
`Screen6_Redirect.swift`: the shipped onboarding chooser (`:35`) and the Settings method
switcher (`:279-281`). With `REDESIGN_ENABLED` now in the Release configuration (`e5e2b66`), the
onboarding chooser is no longer on the Release route at all — and every redesign surface that
replaced it iterated `RedesignOnboardingPath.allCases` with no filter.

## Surface table

Verified by reading each file at `83c032b`. Line numbers are as of that hash.

| # | Surface | Site | Honours the switch BEFORE | AFTER |
|---|---|---|---|---|
| 1 | Onboarding path screen | `Tithe/Screens/Redesign/ForkScreen.swift:124` (`pathCells`), mounted by `RedesignOnboardingContainerView.swift:70` | **No** — `ForEach(RedesignOnboardingPath.allCases)` | Yes — iterates `RedesignPathMapping.offeredPaths(savingsEnabled:)`, observed |
| 1b | Same screen's Continue CTA | `ForkScreen.swift:104` | **No** — `enabled: selection != nil` let a filtered-out seeded `.future` commit itself | Yes — `ForkScreen.canContinue(selection:savingsEnabled:)` |
| 2 | Setup flow `.paths` step | `RedesignSetupFlow.swift:43-53` → `CommitPathsScreen` | **No** | Yes, via the chooser's own filter |
| 3 | Terms screen path pill | `SessionSetupView.swift:425-456` (inside the `#if REDESIGN_ENABLED` arm) → the same `CommitPathsScreen` | **No** | Yes, via the chooser's own filter |
| 2+3 | The chooser both doors present | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:111` | **No** — `ForEach(RedesignOnboardingPath.allCases)` | Yes — filtered, observed |
| 4 | Suggested-redirect card | `RedirectRecommendationEngine.validated` (`Tithe/Services/RedirectRecommendationEngine.swift:174`); card at `SessionSetupPeripherals.swift:180-247`; CTA writes at `:244` | **No** — `RedirectRecommendationEngine.decide` could return `.future` through either the mapped dopamine/away rule or the fingerprint fallback | Yes — one guard in `validated`, which both doors pass through |
| 5 | Shipped onboarding chooser | `Screen6_Redirect.swift:35` | Yes | **Unchanged** — not touched; pinned by the new tests so the mirror cannot drift |
| 6 | Settings method switcher | `Screen6_Redirect.swift:279-281` | Yes | **Unchanged** |

### Other places a member can choose or change a path, enumerated

Every `selectedMethod` write site was enumerated (`grep -rn "selectedMethod = " Tithe`), then
each one traced for reachability in a flagged Release build.

| Site | Reachable under the flag in Release? | Verdict |
|---|---|---|
| `Screen6_Redirect.swift:88` (shipped fork) | No — onboarding routes to `RedesignOnboardingContainerView` | Already honours the switch anyway |
| `Screen6_Redirect.swift:368` (`MethodSwitcherSheet` save) | **Yes** — `SettingsView` is the Profile tab root under the flag too (`TitheApp.swift:699-705` (`SettingsView()` at `:704`), not inside any `#if`) | Already honours it (`:279-281`) |
| `CommitPathsView.swift:188` (pre-redesign chooser) | No — only `SetupFlowView`, which is the `#else` arm at `HomeView.swift:1751` | Out of scope; would need the same filter if the flag is ever reverted — **founder question below** |
| `RedesignOnboardingContainerView.swift:71` | Yes | Fixed (surface 1) |
| `RedesignSetupFlow.swift:49` | Yes | Fixed (surface 2) |
| `SessionSetupView.swift:450` | Yes | Fixed (surface 3) |
| `SessionSetupPeripherals.swift:244` | Yes | Fixed (surface 4) |
| `Debug/OnboardingSeed.swift:23`, `Debug/SessionSeed.swift:110` | `#if DEBUG` only | Not a member surface |

- **Habits binding** — no path surface at all. `TitheMethod` does not appear anywhere in
  `Tithe/Screens/Habits/` or `RedesignHabitsFlow.swift`.
- **Home** — no chooser. The only `.future` reference is a display hardcode for the upcoming
  card's path name (`HomeView.swift:297`), which draws a name and writes nothing.
- **Schedule editor** — the brief flagged this and it was **already resolved by the lane**:
  `f93db7a` ("the editor asks for day, time and apps only — the per-block Method and amount go",
  D-B2) removed the picker. At my first base (`4bf8949`) it was still there; at `83c032b` it is
  gone. Recorded because the reading changed under me, not because the brief was wrong.

## Existing Future members when the switch is off

**Mirrored from the shipped behaviour, not decided here.**

The shipped Settings switcher is explicit about this case and is the precedent:

- All three methods stay **visible** — `MethodSwitcherSheet.methods = TitheMethod.allCases`
  (`Screen6_Redirect.swift:277`), under a comment that says so: "While dark it renders dimmed
  with an honest sublabel instead of vanishing."
- Only **selectability** moves — `isSelectable(_:)` is `m != .future || savingsEnabled`
  (`:279-281`).
- The sheet **preselects the member's stored method** on appear (`:391`), and `canSave` gates on
  an active session and a chosen method, **never on `isSelectable`** (`:285-288`). So a stored
  Future member can reopen the sheet and save Future again while the switch is off.

The payments trace's claim — "existing Future members are unaffected by the switch either way" —
is **verified** for the money path: nothing in the client or in this proposal reads, rewrites,
clears or migrates a stored `selectedMethod`. The only writer of `AppGroup.Keys.selectedMethod`
is `OnboardingStore.swift:197-199`, called from `OnboardingState`; no site added here calls it.

So: **their stored method stands; they simply cannot newly choose it on a redesign surface.**

One asymmetry the founder should see, because it is the one place the mirror is not exact. The
Settings sheet keeps Future *visible* while dark, so a preselected Future is something the member
can see. The redesign choosers *remove* it from the list, so a preselected Future would be
invisible. That asymmetry produced a real defect, caught by looking at the capture rather than by
reading the code:

> On `ForkScreen` with the switch off, a member whose stored method is `.future` saw **no cell
> marked and a live Continue** — which would have committed `.future` anyway. The list filter
> alone did not close the route.

Fixed by `ForkScreen.canContinue(selection:savingsEnabled:)`: the CTA is inert unless the current
selection is a path the list actually drew. `CommitPathsScreen` needs no equivalent — its panels
*are* the commit action, and a filtered-out panel is not drawn, so it cannot be tapped.

## The false → true update

In Release the seed is `false` until the once-per-launch fetch returns
(`LaunchConfigService.swift:36-39, 65-85`). A member standing on the path screen at cold start
must therefore see Future **appear** when `true` lands, not be stuck with two paths.

Both choosers carry `@ObservedObject private var launchConfig = LaunchConfigService.shared` —
the same property, the same wrapper, as the shipped chooser (`Screen6_Redirect.swift:18`) — and
read `launchConfig.savingsEnabled` in the body, so `@Published var savingsEnabled` republishes
them.

A plain `LaunchConfigService.shared.savingsEnabled` read in the body compiles and passes every
resolver test while leaving that member stuck at two paths. That is mutant **M5**, and
`testBothChoosersObserveTheConfigSoFutureAppearsWhenTheFetchReturns` kills it.

## What this does NOT do

- It does **not** touch obligations already incurred. No consequence, settlement, ledger or
  carried-debt path is in the diff.
- It does **not** touch the witness check. `WitnessRule.swift` and `WitnessCheckService` are
  untouched; `MoneyPathDigestPinTests` (all eleven pinned files) is green.
- It does **not** touch linked accounts. `LinkedAccountStore`, `BankConnectionService` and the
  Plaid/Dwolla rails are untouched.
- It does **not** change the backend gate, which remains authoritative.
- It does **not** change, add or remove a member-facing string. With savings dark the list is
  simply shorter: Fitness → Philanthropy, equal peers, no placeholder, no explanation line.
- It does **not** clear or migrate any stored `selectedMethod`.
- It does **not** add or remove a `#if REDESIGN_ENABLED` site. Still **32 (8 / 21 / 3)** —
  `TitheApp.swift` 8, `HomeView.swift` 21, `SessionSetupView.swift` 3. The three lines touched in
  `SessionSetupView.swift` were read but **not edited**; that file is not in the diff at all.
- It does **not** edit `LaunchConfigService.swift`, `SessionService.swift`, `SessionPhase.swift`,
  any `Schema*.swift`, or any of the eleven files pinned by `MoneyPathDigestPinTests`. The fix did
  not need one.

## The change

Four source files, one new test file, four lines of project registration.

1. **`Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift`** — one pure static:

   ```swift
   static func offeredPaths(savingsEnabled: Bool) -> [RedesignOnboardingPath] {
       RedesignOnboardingPath.allCases.filter { $0 != .future || savingsEnabled }
   }
   ```

   This mirrors the shipped `Screen6_Redirect.swift:35` expression exactly, over
   `RedesignOnboardingPath` instead of over that screen's `[PathCard]`. **It is not a shared
   helper replacing the shipped line** — the two lists are different types, so the shipped line
   cannot compose through it, and per the brief's rule the shipped file is therefore left
   byte-untouched. It lives in `RedesignPathMapping` because that enum is already "the only
   bridge" between the two path vocabularies and both choosers need it; repeating the expression
   in two screens would have been the alternative, and this is the smaller diff of the two.

   The flag is a parameter, not a `LaunchConfigService.shared` read, so the resolver stays pure
   and callers are forced to observe.

2. **`ForkScreen.swift`** — observe the config; iterate `offeredPaths`; gate the CTA on
   `canContinue`.

3. **`CommitFlowSessionScreens.swift`** (`CommitPathsScreen`) — observe the config; iterate
   `offeredPaths`. One edit covers surfaces 2 and 3.

4. **`RedirectRecommendationEngine.swift`** — `Signals.savingsEnabled` (defaulted `true`, so
   every existing construction reads as today), one guard in `validated`, one line in
   `currentSignals()` feeding the live flag.

   Note for the founder: `validated` is shared, so this also gates the suggested-redirect card in
   the **non-redesign (`#else`) arm**. That is a behaviour change to a shipped surface, and it is
   the correct one — the card's CTA writes the money-routing key — but it is called out rather
   than buried.

## Tests, mutants, counts

`TitheTests/KillSwitchPathFilterTests.swift` — 16 tests, one file rather than four edits across
`RedesignPathMappingTests`, `SessionSetupPeripheralsTests` and `RedirectOrderTests`, because this
is one gate with one mutant map.

| Mutant | Change | Killed by | Result |
|---|---|---|---|
| M1 | Drop the `$0 != .future \|\|` filter in `offeredPaths` | `testSwitchOffWithdrawsFutureAndPreservesTheOrderOfWhatRemains`, `testTheFilterOnlyEverRemovesFuture` | **KILLED** (2 failures) |
| M2 | `ForkScreen` back to `ForEach(RedesignOnboardingPath.allCases)` | `testForkScreenIteratesTheFilteredList` | **KILLED** (2 failures) |
| M3 | `CommitPathsScreen` back to `ForEach(RedesignOnboardingPath.allCases)` | `testCommitPathsScreenIteratesTheFilteredList` | **KILLED** (2 failures) |
| M4 | Drop `candidate.method != .future \|\| signals.savingsEnabled` from `validated` | `testTheSuggestedRedirectCardCannotProposeFutureWhileSavingsIsDark`, `testTheMappedDopamineRuleIsGatedByTheSameGuard` | **KILLED** (2 failures) |
| M5 | Replace `@ObservedObject` with a computed `LaunchConfigService.shared` | `testBothChoosersObserveTheConfigSoFutureAppearsWhenTheFetchReturns` | **KILLED** (1 failure) |
| M6 | `ForkScreen` CTA back to `enabled: selection != nil` | `testTheCtaIsDeadWhenTheSeededSelectionIsNoLongerOffered` | **KILLED** (2 failures) — *see below* |

**M6 survived the first attempt and that is recorded, not tidied away.** The first draft of that
test asserted only the pure resolver. Reverting the CTA left `canContinue` defined, tested, and
called by nobody — a resolver nothing calls is not a gate. The test now pins the body's use of it
as well, and the mutant dies.

Counts, all measured on iPhone 17e `1DF38A08`, `-derivedDataPath ~/…/tithe-proposals-2`:

- Lane base `83c032b`: **2578** (declared floor in `scripts/ship-check.sh` is `MIN_IOS_TESTS=2565`).
- With this proposal: **2594**, 4 skipped, **0 failures**. Delta **+16**.
- Earlier measurement, for the record: at base `4bf8949` the suite was **2568** (exactly the floor
  the brief named). The lane moved twice during this work — `cca8775` (floor lowered to 2565, suite
  2565) and then `83c032b` (suite 2578) — and the proposal was rebased onto each.
- **No floor bump is proposed.** Adding tests never requires one (`ship-check.sh:50-52`).

Named gates, all green on the proposal branch:
`RedesignTabsFlowPinTests` (15) · `RedesignHomeFlowPinTests` (4) · `ReleaseFixtureBoundaryPinTests`
(11) · `MoneyPathDigestPinTests` · `RedirectOrderTests` (5) · `RedesignFlagPinTests` (3) ·
`KillSwitchPathFilterTests` (16).

Flag-site count: **32 (8/21/3)**, unchanged.

**Release-configuration build for the simulator: BUILD SUCCEEDED.**

## Captures

`.planning/redesign/kill-switch/` — all four labelled
**simulator iPhone 17e (1DF38A08) · Debug · text size 100% · fixture route**. All four were
looked at; the switch-off fork capture is what found defect 1b.

| File | Route | Shows |
|---|---|---|
| `fork-switch-on.png` | `-titheScreen fork` | Three cells, Future → Fitness → Philanthropy, Future marked (the fixture's seed), Continue live |
| `fork-switch-off.png` | `-titheScreen fork -launchConfig.savingsEnabled 0` | Two cells, Fitness → Philanthropy, no placeholder and no explanation line, nothing marked (the seeded Future is not drawn), **Continue inert** |
| `commitPaths-switch-on.png` | `-titheScreen commitPaths` | Three panels, FUTURE / FITNESS / PHILANTHROPY, Future dotted as current |
| `commitPaths-switch-off.png` | `-titheScreen commitPaths -launchConfig.savingsEnabled 0` | Two panels sharing the full height, FITNESS / PHILANTHROPY, nothing dotted |

**How the switch was turned off in Debug, with no production hook and no new code.** In Debug
`LaunchConfigService` defaults to enabled unless a cached value is present, and `refresh()` is a
no-op (`LaunchConfigService.swift:27-39, 66-69`). Rather than add a DEBUG-only launch argument,
the capture uses Foundation's own `NSArgumentDomain`: `simctl launch … -launchConfig.savingsEnabled 0`
puts that key in the highest-precedence defaults domain, so the service's existing
`UserDefaults.standard.object(forKey: "launchConfig.savingsEnabled")` read finds it. **No file
under `Tithe/Debug/` was added or changed**, `ReleaseFixtureBoundaryPinTests` is untouched and
green, and there is no new `#if DEBUG` region anywhere in the diff.

Observation, offered as a fact rather than a recommendation: this is pre-existing Foundation
behaviour of the *shipped* code and it works in Release too, so a Release build launched with that
argument would read it. An App Store build cannot be launched with arguments by a member, so it is
not a member-reachable route; it is noted only so nobody discovers it later and thinks this
proposal introduced it.

## Converting this proposal

1. `git checkout redesign-2026-09` (confirm HEAD is `83c032b`, or re-run the gates after a rebase).
2. `git merge --ff-only proposal/kill-switch-redesign` — or
   `git apply .planning/proposals/2026-09-19-kill-switch-redesign.patch`.
3. **If you apply the patch rather than merging the branch, register the new test file.** The
   patch is scoped to `Tithe` and `TitheTests` and therefore does not carry the project change;
   without it the 16 tests compile nowhere and the suite silently stays at 2578. Four lines in
   `Tithe.xcodeproj/project.pbxproj`, each beside its `RedirectOrderTests.swift` neighbour:

   ```
   AAA50302 /* KillSwitchPathFilterTests.swift in Sources */ = {isa = PBXBuildFile; fileRef = BBB50302 /* KillSwitchPathFilterTests.swift */; };
   BBB50302 /* KillSwitchPathFilterTests.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = KillSwitchPathFilterTests.swift; sourceTree = "<group>"; };
   BBB50302 /* KillSwitchPathFilterTests.swift */,
   AAA50302 /* KillSwitchPathFilterTests.swift in Sources */,
   ```

   (This is how the branch already has it — merging the branch needs no manual step.)
4. Re-run the suite and confirm **2594**; re-run the Release build.
5. Record the conversion in `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T against the
   2026-09-19 ruling.
6. No floor bump. No deploy. The backend flag is not changed by any of this.

## What the hardware walk must show

The simulator captures prove the filter and the two states. They cannot prove the **fetch**,
because Debug skips it entirely. So on device:

1. Fresh **Release** install with `config/launch.savingsEnabled = false` in Firestore. Cold
   launch, walk onboarding to the path screen: **two paths**, Fitness → Philanthropy. Continue is
   inert until one is tapped.
2. Founder flips the flag to `true`. **Relaunch**, walk to the path screen: **three paths**,
   Future first.
3. Third, and the one only hardware shows: with the flag `true` and a **cold** launch, stand on
   the path screen from the first frame. The seed is `false`, so the screen should open with two
   paths and Future should **appear** when the fetch returns, without a navigation. If it does
   not, the `@ObservedObject` wiring is wrong, and no unit test in this proposal can tell you
   that.
4. The Settings method switcher, both ways, to confirm it is unchanged: three rows always, Future
   dimmed and unselectable while dark, a stored Future member still able to save Future.

## Open risks and founder questions

1. **A member mid-onboarding on Future when the switch flips off.** Traced. The redesign
   onboarding container writes `state.selectedMethod` at the fork
   (`RedesignOnboardingContainerView.swift:71`) and then advances. The next steps read that stored
   method and do **not** re-filter: `pathConcrete` (`:73`) and `theDeal` (`:76`) call
   `RedesignPathMapping.path(for: state.selectedMethod ?? .future)`, and the permissions step
   branches on `state.selectedMethod == .wellbeing` (`:88`). So a member who picked Future and
   then had the switch flip off **continues down the Future branch** and reaches the link-account
   steps. In practice the flip lands only at the next launch's fetch, which means this requires a
   relaunch mid-onboarding — but it is a real state and this proposal does not change it. Left
   alone deliberately: closing it means deciding what a member mid-commitment is moved to, which
   is a product decision and would need copy. **Founder question.**

2. **Nil-method display defaults.** `RedesignSetupFlow.swift:44` and `SessionSetupView.swift:427`
   resolve a nil method to `.future` for the chooser's highlight, and
   `SessionSetupView.swift:145-153` and `RedesignSessionLoopMapping.swift:102` label a nil-method
   member "Future". **Verified: none of these writes.** The only writers are the pick actions,
   which now only ever run on a path the filtered list drew, so a nil-method member cannot be
   silently put on Future — they simply see nothing highlighted and must choose. The brief's
   condition ("if a nil-method default would silently put a NEW member on Future") is therefore
   **not met**, and the defaults are left alone: changing the two label sites would relabel the
   non-redesign arm as well, and a nil method at the terms screen is not reachable for a member
   who completed onboarding. Recorded rather than changed. **Founder question if you want the
   labels moved too.**

3. **`CommitPathsView.swift` (the pre-redesign chooser) is not gated.** It is unreachable under
   the flag, so it is out of scope here. But the flag's whole justification is that
   `git revert e5e2b66` restores the pre-redesign Release UI in one commit — and that rollback
   would restore an ungated chooser. **Founder question: should the rollback path be gated too?**
   It is the same one-line filter over `CommitPathsView.bandOrder`.

4. **The suggested-redirect card is computed once per appearance**
   (`SessionSetupPeripherals.swift:233-238` (`loadRecommendationIfNeeded`)), so unlike the two choosers it does not re-evaluate
   if the flag arrives while the setup screen is already up. That is the card's existing
   documented behaviour and is unchanged here; it fails safe (no card) rather than open.

5. **The lane is live.** This proposal was rebased twice during the work as `redesign-2026-09`
   moved (`4bf8949` → `cca8775` → `83c032b`). If the lane has moved again by the time you convert,
   rebase and re-run the gates rather than trusting the numbers above.
