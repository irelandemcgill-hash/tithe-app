# Redesign Flag into Release Implementation Plan (register §T · B-reduced)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Every task is test-first (superpowers:test-driven-development).

**Founder ruling, 2026-09-18, verbatim:** "B-reduced, freeze new asks, pause token plan after A1"
(`.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T). Date set the same day, verbatim: "We must get
Tithe app store ready within the next 10 days." Target **2026-09-28**.

**Status: WRITTEN, NOT APPROVED.** §T is a ruling about *which fork*; it is not a grant to run this
plan. Nothing here is a money-path conversion, a deploy, or a copy change; the three things that
touch those are in **Decisions this plan needs from the founder** and one of them (**D-R1**) blocks
Task 2.

**Reconnaissance as of `fe3a3b5`** (`redesign-2026-09`), working tree carrying the token plan's
Task A1 edits (`Tithe/Design/TitheDesignSystem.swift`, `Tithe/Components/TitheSuedeBackground.swift`,
`TitheTests/RedesignTokenPinTests.swift`). No build, simulator run or test was executed while
writing this plan — other agents hold the lane hardware. Every citation below is a file read on
2026-09-19; labels: **V** verified-in-code · **D** asserted-by-document (named) · **N** not-checked.

---

# Gap Audit

**The flow audited:** *a member downloads the App Store build → opens it cold → onboards → chooses a
path → sets terms → subscribes → reaches Home → runs a session → meets a consequence → uses the tabs
→ opens Settings.* Today that member sees the **pre-redesign** UI, because `REDESIGN_ENABLED` is
defined in exactly one build configuration and it is not Release. This plan is the commit that
changes which app that member gets, so the flow audited is *the whole app, as compiled in Release*.

## 0 · Correction to the critical-path audit, recorded first

`.planning/audits/2026-09-18-launch-critical-path.md:11` states "**33 `#if` in 3 files** —
`HomeView.swift` 21, `TitheApp.swift` 9, `SessionSetupView.swift` 3". The 9 is a RAW token count
that includes one prose mention in a doc comment (`Tithe/TitheApp.swift:794`). Counted as `#if`
directives the number is **8**, and the total is **32**. (V — `grep -cE '^\s*#if REDESIGN_ENABLED'`
per file: 8 / 21 / 3.) `TitheTests/RedesignTabsFlowPinTests.swift:57-58` already pins 8 over
comment-stripped source, so the code and its own pin agree; only the audit's prose was off by one.
The audit is corrected visibly and dated in Task 4.

## 1 · Gap Audit Checklist

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| R1 | The App Store build compiles the redesign at all | `Tithe.xcodeproj/project.pbxproj:3206` sets `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG REDESIGN_ENABLED $(inherited)"` in project-level Debug (`GGG00004`). The Release block `GGG00005` (`:3211`) sets the key **not at all**. It is the file's ONLY occurrence of the setting, so every target inherits both. (V) | Release is the pre-redesign UI. §T says it must be the redesign | blocks launch | **Task 2** |
| R2 | The combination `REDESIGN_ENABLED && !DEBUG` | Has never been compiled: today the two conditions are exactly co-extensive. `scripts/ship-check.sh`'s third stage already runs `xcodebuild build -scheme Tithe -configuration Release -destination "$DEST"`, so the proof is free the moment the flag is in Release | An unproven compile combination is the single largest mechanical risk of the flip | blocks launch | **Task 2** (the existing gate is the proof) |
| R3 | A redesign screen reaching a DEBUG-only seed | `TitheTests/ReleaseFixtureBoundaryPinTests.swift:71-97` sweeps `ScreenFixtures.` and `OnboardingSeed.` under `Tithe/Screens/Redesign/` and `Tithe/Components/Redesign/` only, and only those two tokens. **The three files that carry all 32 flag sites are not swept at all**, and five more entirely-`#if DEBUG` seed types exist (`HomeSeed`, `SessionSeed`, `ObligationSeed`, `TabSeed`, `HabitsSeed` — each `#if DEBUG` from line 1 of its own file) | A seed reference added inside a flag arm but outside a DEBUG fence breaks Release and no pin sees it. Today clean by inspection, unguarded by construction | blocks launch (silently) | **Task 1** |
| R4 | The member links a bank account | `BankConnectionService.swift:85-94`: Debug `.mock`, Release `.live`. `createDwollaFundingSource` is a hard `return false` (`:412-415`). Both link surfaces gate advance on it: `Screen9B_LinkAccounts.swift:543,586`; `SettingsView.swift:897,927`. Only "I'll do this later" (`Screen9B_LinkAccounts.swift:492-495`) passes | The Future path cannot be completed in Release, on either fork. Money-path | blocks submission | **founder** (link bridge v3, `.planning/proposals/2026-09-19-link-accounts-live-bridge-v3.patch`) |
| R5 | The member is offered the Future path | Shipped chooser filters it: `Screen6_Redirect.swift:33-36` — `Self.allCards.filter { $0.method != .future \|\| launchConfig.savingsEnabled }`. **Redesign choosers do not:** `ForkScreen.swift:110-112` iterates `RedesignOnboardingPath.allCases` (`OnboardingContentBlocks.swift:25-28`), and the in-session chooser `RedesignSetupFlow.swift:44-53` hands `CommitPathsScreen` all three. In Release the flag fails CLOSED — `LaunchConfigService.swift:56-61` returns false with no cached value, `:39` seeds from it, `:71-73` skips the refresh only in Debug | **The flip offers a money path the kill switch exists to withdraw, and adds a second door to it (the in-session chooser, which the Release route draws as a static row today, `SessionSetupView.swift:406-418`)** | blocks launch | **D-R1, founder** |
| R6 | The member reaches the paywall | `Screen13_Paywall.swift:81-86`: in DEBUG the screen auto-advances past itself on forward arrival. In Release it requires StoreKit products; there is no skip control (`:37-38`, `:461`) | The paywall has never been walked in any build. In Release it is a hard gate on ASC state the repo cannot see | blocks the Release walk | **Task 3** (scheme + StoreKit config) and **founder** (ASC) |
| R7 | The member's Fitness obligation is verified | `HealthKitService.swift:335-336, 370-372, 414-415, 439-440, 514-515`: every read is a DEBUG stub (`return true`, `loadMockData()`, `4500`, `22`). Release does real HealthKit I/O | A Release simulator shows an empty Fitness path. Not a defect — a limit of the walk | degrades the walk | **Task 3** records it; hardware Leg B |
| R8 | Screen Time is granted during a Release walk | `FocusAuthorizationService.swift:195-199, 252-258` — the `simulatorGrantKey` honour is `#if targetEnvironment(simulator)`, **not** `#if DEBUG`, so it survives into a Release simulator build. The force-true session-phase bypass at `:200-221` does not | A Release sim walk can hold the grant; it cannot hold a *shield* (Family Controls does not enforce on a simulator) | accepted limit | **Task 3** records it |
| R9 | Settings / Profile | `TitheApp.swift:699-705`: the profile tab is `SettingsView()` with **no flag site** | The Profile tab is the pre-redesign screen inside a redesigned shell. §T names this as kept | known seam | documented, Task 4 |
| R10 | The session terms builder | `SessionSetupView.swift` shipped body, carrying 3 flag sites (`:81, :410, :507`) that add the path chooser and its hit-testing, nothing else | Kept by §T. The chooser is new in Release and is the second door in R5 | known seam + R5 | **D-R1** |
| R11 | The revoked-member gate | `TitheApp.swift:814-823`: the flagged arm explicitly keeps `ReAuthorizationModalView()` when `isMembershipRevoked` | Kept by §T. No redesign variant drawn | known seam | documented, Task 4 |
| R12 | The fitness-exit variants | `TitheApp.swift:884-897`: the redesign node renders for a first break; repeat/discharged/charity/earn-back fall to `FitnessExitDecisionView()` | Kept by §T (FD-36) | known seam | documented, Task 4 |
| R13 | Link and paywall inside the redesign container | `RedesignOnboardingContainerView.swift:144-146` and `:175-177`: the Release arms are bare `Screen9B_LinkAccounts()` / `Screen13_Paywall()`. The seeded bridges are `#if DEBUG` (`LinkAccountsBridge.swift:44-60`, `PaywallBridge.swift:58-73`) | A flagged Release build CAN link and buy — two pre-redesign screens inside a redesigned flow, not a dead end. **Confirms the critical-path audit's own correction** (`:12`) | known seam | documented, Task 4 |
| R14 | `schedUnread` — a fixture node that must not be reachable | `TitheApp.swift:573` returns `StoreUnavailableView()` when `storeOutcome == .ephemeral`, **before** the TabView; the tab root passes `isStoreUnreadable: storeOutcome == .ephemeral` (`:667`) which is therefore always false when evaluated. `ScheduleScreen.swift:44` says the same in its own comment | **Proven unreachable by a member in Release.** Not a defect | closed | — |
| R15 | The seven fixture-only habits nodes | `habViewBound`/`clarHabitsBound`/`homeActiveBound` ride `HabitsService.isBound()`, which is `guard isBindingSchemaLive else { return false }` over `private let isBindingSchemaLive = false` (`HabitsService.swift:125, 131-136`). `habHold`/`habHoldClear`/`habLifted` are `.hold`/`.lifted`, which `RedesignHabitsResolver.resolve` (`RedesignHabitsMapping.swift:169-174`) never returns — it returns only `.unreadable`, `.empty`, `.habits`. `habViewLight` is a paper-mode variant with no live caller. `HabitsSeed.swift:36-52` names the same eight as fixture-route only | **Proven unreachable by a member in Release.** Not a defect | closed | — |
| R16 | The redesign's photography | 35 `*-default.imageset` entries in `Tithe/Assets.xcassets`. `theDealGround-default.imageset/SOURCE.md`: "This is NOT the founder's final photography selection for this slot". Asset catalogs are not build-configuration conditional | Prototype stand-ins ship in the App Store build the moment the flag is on | blocks screenshots | **D-R3, founder** |
| R17 | The starting-schedule reveal's row label | `RedesignScheduleRowMapping.swift:28` uses one `CopyBank.StartingSchedule.timingLabel(answers.timing)` for every group; the labels are `"Mornings"`, `"During the workday"`, `"Evenings"`, `"Late at night"` (`CopyBank.swift:1057-1064`). An afternoon block in a "Mornings" answer is labelled "Mornings" (F-8) | A member-facing line that can be false. Reaches Release only under the flag | degrades | **D-R4, founder** (copy) |
| R18 | Rolling the flip back | Nothing today makes the flip one revertible unit — the pbxproj line and the pin that forbids it are in two files | A bad Release walk on 09-24 needs a one-command back-out | blocks launch | **Task 2** (one commit) |
| R19 | Release captures | `scripts/capture-sweep.sh:8` reads `Build/Products/**Debug**-iphonesimulator/Tithe.app` and drives `-titheScreen` through `DebugScreenRouter`, which does not exist outside DEBUG (`Tithe/Debug/DebugScreenRouter.swift:20` — `#if DEBUG` wrapping the whole type) | **The pixel gate cannot run against a Release build, at all.** Release evidence is a labelled real-route walk, not a diff | accepted limit, must be stated | **Task 3** |
| R20 | Launching Release on the simulator | `Tithe.xcodeproj/xcshareddata/xcschemes/Tithe.xcscheme:52-75`: the only LaunchAction is `buildConfiguration = "Debug"` and it carries `<StoreKitConfigurationFileReference identifier = "../../Tithe-SK.storekit">` (`:72-74`). `ProfileAction` is Release (`:76-92`) but carries no StoreKit reference. `xcrun simctl launch` cannot apply a StoreKit configuration at all | Without a Release LaunchAction + the StoreKit file, R6 stops the walk at the paywall and nothing past it is seen | blocks the walk | **Task 3** |
| R21 | Extensions and widgets | Source phases: `ShieldActionExtension` 2 files, `TitheWatch` 1, `TitheWidgets` 4 (incl. `TitheDesignSystem.swift`), `ShieldConfigExtension` 4, `DeviceActivityMonitorExtension` 3. **No `REDESIGN_ENABLED` appears in any of them** (the token occurs in exactly three app sources). All inherit the project setting via `$(inherited)` | Nothing to do. Adding the flag project-wide is inert for them | closed | — |

**Happy-path gaps:** R1, R2, R5, R6. **Error states:** R3 (a compile break with no tripwire), R4.
**Branch recovery:** R18 (rollback), R20 (how the walk is even run).

## 2 · Interaction model

Two things in this flow are multi-step and stateful enough to model: **which build a member gets**,
and **what the member's first Release-with-flag run does when it meets the Future path**.

**Design decision 1 — one line, one commit, one revert.** The flip is a single build setting plus
the pin that guards it, in one commit, touching two files. No `#else` arm is deleted (that is C7,
deferred). The 32 dead `#else` arms are not waste for the next nine days: they are the rollback
surface, and `git revert` of one SHA restores the shipped UI exactly.

**Design decision 2 — the gate proves the compile; the walk proves the app.**
`scripts/ship-check.sh` already builds Release for a simulator destination. The moment the flag is
in the Release configuration, that stage becomes the proof for R2 with no new tooling. What it
cannot prove is anything a member sees, because `capture-sweep.sh` is structurally Debug-only
(R19). So Task 3 is a *hand-walked, labelled* run, and the plan says so out loud rather than
implying a pixel gate it cannot deliver.

**Design decision 3 — the kill switch, not the screen, decides whether Future is offered.** R5 is
not a redesign bug; it is a shipped safety mechanism that the redesign's own chooser was written
before. The fix is either a backend value or a one-line filter — both money-path — so it is a
founder decision (D-R1), not a task.

```mermaid
sequenceDiagram
    participant Eng as Lane
    participant PBX as project.pbxproj
    participant Gate as ship-check.sh
    participant Sim as Release sim walk
    participant F as Founder
    Eng->>Eng: Task 1 — widen the Release-compile sweep (7 tokens, 3 flag-site files)
    Eng->>PBX: Task 2 — GGG00005 gains REDESIGN_ENABLED $(inherited)
    Eng->>Eng: Task 2 — RedesignFlagPinTests asserts the NEW invariant
    Eng->>Gate: full suite + Release build (the never-built combination)
    Gate-->>Eng: PASS or a compile error that IS the finding
    Eng->>Sim: Task 3 — xcodebuild Release → simctl install → walk, capture, label
    Sim-->>Eng: what a member sees; what a sim structurally cannot answer
    Eng->>F: Task 4 — runsheet Leg I, STATUS, register, gate history
    F->>F: App Store-signed archive; hardware Release walk (09-23/09-24)
    alt the walk is bad
        F->>Eng: back out
        Eng->>PBX: git revert <flip sha> — one commit, shipped UI restored
    end
```

```mermaid
stateDiagram-v2
    state "Build identity" as B {
        [*] --> DebugRedesign: today, Debug
        [*] --> ReleaseShipped: today, Release (what a member would get)
        ReleaseShipped --> ReleaseRedesign: Task 2 lands
        ReleaseRedesign --> ReleaseShipped: git revert (R18)
    }
    state "Member's Future path, Release" as F {
        [*] --> Offered: ForkScreen.allCases (no gate)
        Offered --> Linking: taps Future, reaches link
        Linking --> Refused: createDwollaFundingSource == false (R4)
        Refused --> Deferred: "I'll do this later" is the only pass
        [*] --> Withdrawn: if D-R1(b) — the chooser mirrors Screen6_Redirect
    }
    note right of Offered
      Today the SHIPPED chooser withdraws Future
      whenever savingsEnabled is false, and in
      Release it fails closed. The flag removes
      that withdrawal. D-R1.
    end note
```

## 3 · Component and state specification

**No new screen, no new member-facing string, no token change.** This plan draws nothing. The three
artefacts it creates are a test, a build setting, and a scheme.

| Artefact | State it changes | Tokens |
|---|---|---|
| `Tithe.xcodeproj/project.pbxproj` `GGG00005` | the app's compiled identity in Release | none |
| `TitheTests/RedesignFlagPinTests.swift` | the invariant the suite enforces: *the flag is defined in both project configurations*, replacing *Debug only* | none |
| `TitheTests/ReleaseFixtureBoundaryPinTests.swift` | the sweep's reach: 7 seed tokens × (redesign dirs + the 3 flag-site files) | none |
| `Tithe.xcodeproj/xcshareddata/xcschemes/Tithe (Release).xcscheme` | a Release LaunchAction carrying `Tithe-SK.storekit`, so the walk gets past R6 | none |

**Interaction rules:** none added. Nothing a member touches changes behaviour because of this plan;
what changes is *which* set of screens their build contains.

## Carried, not settled

- **R5 / D-R1** — the Future path's availability under the kill switch. Blocks Task 2.
- **R4** — the link rail. Money-path, founder converts (`2026-09-19-link-accounts-live-bridge-v3.patch`).
- **R16 / D-R3** — photography.
- **R17 / D-R4** — F-8's row label (member-facing copy).
- **FD-121(a)**, **FD-26**, **FD-27**, **D-B2**, **FD-103**, **FD-108**, **FD-29**, **FD-53**, **P-23** — every item already listed BLOCKS-SUBMISSION in `.planning/audits/2026-09-18-launch-critical-path.md:75-84`. **None of them blocks the flip**; they block the submission, and the flip should not wait behind them.
- **C7** — deleting the 32 `#else` arms and the flag itself. Deferred past submission; the arms are the rollback surface until then.

---

**Goal:** A Release build of Tithe **is** the redesign, it compiles, the suite proves the flag is
where §T says it must be, one `git revert` puts it back, and the founder has a labelled walk of what
a member would actually see plus an honest list of what only hardware can answer.

**Architecture:** One build setting in the project-level Release configuration; every target
inherits it through `$(inherited)` and the five non-app targets contain no flag site, so the change
is inert for them. The 32 `#if REDESIGN_ENABLED` sites and their bare `#else` arms are untouched:
the `#else` arms become dead code and stay, as the rollback surface, until C7 after submission. Two
test files change — one to assert the new invariant, one to widen a sweep that already guards the
right thing but not far enough. One shared scheme is added so a Release build can be launched with
the existing StoreKit configuration.

**Tech Stack:** Xcode project configuration, Swift 5.9, XCTest source-scanning pins,
`xcodebuild` + `xcrun simctl`. No new dependency, no new script.

**Spec:** `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T (and its 2026-09-18 addendum);
`.planning/audits/2026-09-18-launch-critical-path.md` §1, §5, §6; `CLAUDE.md` (Engineering Method,
Plan-first, Gap Audit preface, the hard gates).

## Global Constraints

- **Money-path is a HARD GATE.** Never edited by this plan: the ten digest-pinned files
  (`TitheTests/MoneyPathDigestPinTests.swift:21-34`), `Tithe/Services/SessionService.swift`,
  `Tithe/Models/SessionPhase.swift`, `Tithe/Services/ShieldEnforcementService.swift`,
  `Tithe/Services/LaunchConfigService.swift`, `Schema*.swift`, `TitheMigrationPlan.swift`. A finding
  that needs one of them is staged as a proposal or raised as a founder decision, never executed here.
- **Member-facing strings only through the copy register**
  (`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`). This plan mints none and
  changes none.
- **Freeze (§T):** no new design ask is planned. A new ask goes to `FOUNDER-OPEN-DECISIONS.md` under
  "post-launch".
- **No `#else` arm is deleted**, no flag site is added or removed. The count stays 32 (8 / 21 / 3).
- **The agent never deploys** and never executes or simulates money movement. No Plaid call, no
  StoreKit purchase, no transfer, in any task — including the Task 3 walk, which stops at every
  money terminal and records that it stopped.
- **Pins and mutants:** one named mutant per pin, killed by that pin's own assertion, zero build
  failures, one file per mutant, tree clean between, harness lines teed
  (`scratchpad/lane-tools/mutant-harness.sh`).
- **Lane:** `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`; simulator
  `21BBED78-8619-4DEC-863D-BC0822AC0764`; DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`; full suite once per task on an erased
  lane simulator; `scripts/ship-check.sh` floor currently **2506**. Commits end
  `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; **never push, reset, stash, clean or
  `checkout --`**.
- **Captures are labelled** (founder rule): every image states simulator or device, build
  configuration, text size, and real or seeded data.

## Preconditions, before Task 1

- [ ] **D-R1 is ruled.** Task 1 may run without it; **Task 2 may not.**
- [ ] The working tree is clean. Today it carries the token plan's Task A1
      (`Tithe/Design/TitheDesignSystem.swift`, `Tithe/Components/TitheSuedeBackground.swift`,
      `TitheTests/RedesignTokenPinTests.swift`). §T pauses that plan **after** A1, so A1 lands on its
      own commit first. Never stash.
- [ ] Baseline recorded: `scripts/ship-check.sh` PASS at the starting SHA, with the executed test
      count written into this plan's report. A flip that lands on an already-red gate proves nothing.

## File structure

| File | Task | Responsibility |
|---|---|---|
| `TitheTests/ReleaseFixtureBoundaryPinTests.swift` (modify) | 1 | sweep 7 DEBUG-only seed tokens across the redesign dirs **and** the three flag-site files |
| `Tithe.xcodeproj/project.pbxproj` (modify, 1 line) | 2 | `GGG00005` gains `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "REDESIGN_ENABLED $(inherited)";` |
| `TitheTests/RedesignFlagPinTests.swift` (modify) | 2 | assert the NEW invariant; delete no tripwire without a replacement |
| `Tithe.xcodeproj/xcshareddata/xcschemes/Tithe (Release).xcscheme` (create) | 3 | a Release LaunchAction with the existing StoreKit configuration |
| `.planning/redesign/release-flag-walk/` (create) | 3 | the labelled walk, its manifest, and what a simulator cannot answer |
| `.planning/QA-RUNSHEET-BUILD29.md` (modify) | 4 | **Leg I — the Release build is the redesign** |
| `.planning/STATUS.md`, `.planning/.continue-here.md`, `.planning/SPEC-DELTA-REGISTER-2026-08-11.md`, `.planning/audits/2026-09-18-launch-critical-path.md`, `.planning/redesign/must-fix-before-c7.md`, `scripts/ship-check.sh` + `scripts/ship-check-history.md` (modify) | 4 | gates, registers, the dated correction from §0 |

---

### Task 1: the Release-compile sweep reaches the files that carry the flag

**Why first, and why it is not ceremony.** `ReleaseFixtureBoundaryPinTests` exists because this exact
class of breach already happened for real — its own header records "~20 errors until the previews
were fenced" (`:48`). It guards `Tithe/Screens/Redesign/` and `Tithe/Components/Redesign/` for two
tokens. Every one of the 32 flag sites lives in three files it does not open, and five more
whole-file-`#if DEBUG` seed types exist that it does not know about. Before the flag is in Release,
that gap is theoretical. After, it is a broken App Store build with a green suite.

**Files:** Modify `TitheTests/ReleaseFixtureBoundaryPinTests.swift`.

**Interfaces — Produces:** `ReleaseFixtureBoundaryPinTests.debugOnlyTokens: [String]`,
`ReleaseFixtureBoundaryPinTests.flagSiteFiles: [String]`.

- [ ] **Step 1: failing tests.** Append to `TitheTests/ReleaseFixtureBoundaryPinTests.swift`:

```swift
    /// Every type that is `#if DEBUG` from the first line of its own file, so any reference to one
    /// outside a `#if DEBUG` fence or a comment cannot compile in Release. Verified 2026-09-19 by
    /// reading line 1 (or the first directive) of each file under `Tithe/Debug/`:
    /// `HabitsSeed.swift:1`, `HomeSeed.swift:1`, `ObligationSeed.swift:1`, `OnboardingSeed.swift:1`,
    /// `ScheduleSeed.swift:1`, `SessionSeed.swift:1`, `TabSeed.swift:1`,
    /// `ScreenFixtures.swift:17`, `DebugScreenRouter.swift:20`.
    static let debugOnlyTokens = [
        "ScreenFixtures.", "OnboardingSeed.", "HomeSeed.", "SessionSeed.",
        "ObligationSeed.", "TabSeed.", "HabitsSeed.", "ScheduleSeed.", "DebugScreenRouter",
    ]

    /// The three files that carry all 32 `#if REDESIGN_ENABLED` sites (8 / 21 / 3 as of 2026-09-19).
    /// They were outside this sweep while the flag was Debug-only, because a flag arm and a DEBUG
    /// arm were the same arm. Once the flag is in Release they are the likeliest breach site in the
    /// repo: a seed read placed inside a flag arm but outside a DEBUG fence compiles in Debug,
    /// passes every existing pin, and fails the Release build.
    static let flagSiteFiles = [
        "Tithe/TitheApp.swift",
        "Tithe/Screens/Home/HomeView.swift",
        "Tithe/Screens/SessionSetupView.swift",
    ]

    func test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches() throws {
        var files = try swiftFiles(under: "Tithe/Screens/Redesign") + swiftFiles(under: "Tithe/Components/Redesign")
        files += Self.flagSiteFiles.map { repoRoot.appendingPathComponent($0) }
        XCTAssertGreaterThan(files.count, 43, "sweep guard: the redesign dirs plus the three flag-site files")
        var report: [String] = []
        for f in files.sorted(by: { $0.path < $1.path }) {
            for token in Self.debugOnlyTokens {
                for line in try offendingLines(in: f, token: token) {
                    report.append("\(f.lastPathComponent):\(line) — \(token)")
                }
            }
        }
        XCTAssertEqual(report, [], "Release-compile boundary breached (\(report.count) site(s)):\n"
                       + report.joined(separator: "\n"))
    }

    /// The sweep is only a sweep if it opens the files it claims to. A path typo would leave this
    /// green forever.
    func test_everyFlagSiteFileExistsAndCarriesFlagSites() throws {
        var total = 0
        for path in Self.flagSiteFiles {
            let source = try String(contentsOf: repoRoot.appendingPathComponent(path), encoding: .utf8)
            let sites = source.components(separatedBy: "\n")
                .filter { $0.trimmingCharacters(in: .whitespaces).hasPrefix("#if REDESIGN_ENABLED") }.count
            XCTAssertGreaterThan(sites, 0, "\(path) should carry flag sites")
            total += sites
        }
        XCTAssertEqual(total, 32, "the three flag-site files carry 32 #if REDESIGN_ENABLED directives (8 + 21 + 3)")
    }

    /// The walker must find a seed named inside a flag arm that has no DEBUG fence around it — the
    /// precise shape that a Debug-only flag made impossible and a Release flag makes possible.
    func test_sweepDetectsASeedInsideAnUnfencedFlagArm() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("planted-flag-\(UUID()).swift")
        try """
        #if REDESIGN_ENABLED
        let a = HomeSeed.node(arguments: [])
        #else
        let a: String? = nil
        #endif
        // a comment naming SessionSeed.node is not an offender
        #if REDESIGN_ENABLED
        #if DEBUG
        let b = TabSeed.node(arguments: [])
        #endif
        #endif
        """.write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(try offendingLines(in: tmp, token: "HomeSeed."), [2])
        XCTAssertEqual(try offendingLines(in: tmp, token: "SessionSeed."), [])
        XCTAssertEqual(try offendingLines(in: tmp, token: "TabSeed."), [])
    }
```

- [ ] **Step 2: run red.** `test_everyFlagSiteFileExistsAndCarriesFlagSites` and
      `test_sweepDetectsASeedInsideAnUnfencedFlagArm` fail to compile until `debugOnlyTokens` /
      `flagSiteFiles` exist; `test_noDebugOnlySeedIsNamed…` must then run **green on today's tree**.
      If it is red, that is the finding — report each site and stop; do not widen the exemptions.
      Note the existing `offendingLines(in:token:)` walker (`:53-69`) already treats a `#if DEBUG`
      region and a `//` comment as the only exemptions, and already handles nesting by depth; it is
      reused unchanged, which is the point.
- [ ] **Step 3: mutant.** Named mutant **M1**: in `Tithe/Screens/Home/HomeView.swift`, move the
      single line `if let node = HomeSeed.node(arguments: ProcessInfo.processInfo.arguments) {`
      (`:204`) one line ABOVE its `#if DEBUG` at `:203`. Forward anchor
      `#if DEBUG\n        if let node = HomeSeed.node(`, reverse anchor the swapped pair. Expected
      kill: `test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches`, by assertion,
      naming `HomeView.swift:203 — HomeSeed.`. Run through
      `scratchpad/lane-tools/mutant-harness.sh`; a BUILD FAILURE is a tooling result, not a kill.
- [ ] **Gates:** whole scheme builds; full suite on an erased lane simulator; three tests added.
      `scripts/ship-check.sh` not yet re-floored (the floor moves once, in Task 4).
- [ ] **Commit:** `test(release): the compile-boundary sweep reaches the three flag-site files and all seven seeds`

---

### Task 2: the flip — one commit, one revert

**Blocked on D-R1.** Do not start this task until the founder has ruled on whether the Future path is
offered in Release.

**Files:** Modify `Tithe.xcodeproj/project.pbxproj` (one line), `TitheTests/RedesignFlagPinTests.swift`.

- [ ] **Step 1: rewrite the pin, red first.** `RedesignFlagPinTests.test_flagIsSetInDebugConfigurationsOnly`
      (`:14-29`) asserts `releaseWithFlag == 0` (`:28`). That assertion is the old invariant and it is
      the only thing in the suite that stops the flip. It is **replaced, not deleted** — the
      replacement guards the new invariant and fails just as loudly if the flag goes missing from
      Release. Replace the whole method with:

```swift
    /// CHANGED 2026-09-19 (register §T, founder verbatim: "B-reduced, freeze new asks, pause token
    /// plan after A1"). This method used to assert `releaseWithFlag == 0` — "REDESIGN_ENABLED must
    /// never appear in a Release block" — which was the correct invariant while Release shipped the
    /// pre-redesign UI. B-reduced ships the redesign, so the invariant INVERTS: the flag must be in
    /// the project's Release configuration too. The tripwire is not removed; it is re-pointed, and
    /// it now fails if the flag is dropped from EITHER configuration.
    ///
    /// Project-level, deliberately. `project.pbxproj` sets
    /// `SWIFT_ACTIVE_COMPILATION_CONDITIONS` in exactly two blocks — the project's own Debug
    /// (`GGG00004`) and Release (`GGG00005`) — and every target inherits through `$(inherited)`.
    /// The five non-app targets carry no flag site (verified 2026-09-19: the token appears in
    /// `Tithe/TitheApp.swift`, `Tithe/Screens/Home/HomeView.swift` and
    /// `Tithe/Screens/SessionSetupView.swift` and nowhere else in any source phase), so the reach
    /// is inert for them.
    ///
    /// *** NAMED MUTANT — deleting the Release line, or the Debug one, dies here. ***
    func test_theFlagIsDefinedInBothProjectConfigurations() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        var debugWithConditions = 0, debugWithFlag = 0
        var releaseWithConditions = 0, releaseWithFlag = 0
        for b in blocks {
            let isDebug = b.contains("name = Debug;"), isRelease = b.contains("name = Release;")
            let hasConditions = b.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS")
            let hasFlag = b.contains("REDESIGN_ENABLED")
            if isDebug && hasConditions { debugWithConditions += 1; if hasFlag { debugWithFlag += 1 } }
            if isRelease && hasConditions { releaseWithConditions += 1; if hasFlag { releaseWithFlag += 1 } }
        }
        XCTAssertGreaterThan(debugWithConditions, 0, "sweep guard: at least one Debug block sets compilation conditions")
        XCTAssertEqual(debugWithFlag, debugWithConditions, "every Debug block that sets conditions must carry REDESIGN_ENABLED")
        XCTAssertGreaterThan(releaseWithConditions, 0, "sweep guard: at least one Release block sets compilation conditions")
        XCTAssertEqual(releaseWithFlag, releaseWithConditions,
                       "B-reduced (register §T): every Release block that sets conditions must carry REDESIGN_ENABLED — the App Store build IS the redesign")
    }

    /// The Release configuration must NOT gain `DEBUG` along with the flag. Nothing in the diff
    /// suggests it would; this exists because the two tokens sit on the same line in the Debug
    /// block and a copy-paste of that line is the obvious way to make this change wrong. A Release
    /// build that defines DEBUG would ship the seeds, the mock money services, the paywall bypass
    /// and the fixture router — the failure this whole file exists to prevent, inverted.
    func test_theReleaseConfigurationNeverDefinesDEBUG() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        for b in blocks where b.contains("name = Release;") {
            guard let line = b.components(separatedBy: "\n").first(where: { $0.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS") }) else { continue }
            XCTAssertFalse(line.contains("DEBUG"), "a Release configuration must never define DEBUG:\n\(line)")
        }
    }
```

- [ ] **Step 2: red.** `test_theFlagIsDefinedInBothProjectConfigurations` fails on today's tree
      (`releaseWithConditions == 0`, so the sweep guard trips). That red is the whole point: it is
      the pin refusing a Release configuration that does not carry the flag.
- [ ] **Step 3: the flip.** In `Tithe.xcodeproj/project.pbxproj`, inside `GGG00005 /* Release */`
      (`:3211`), add one line in the same alphabetical slot the Debug block uses — immediately after
      `STRING_CATALOG_GENERATE_SYMBOLS = YES;` and before `SWIFT_COMPILATION_MODE` /
      `SWIFT_OPTIMIZATION_LEVEL`:

```
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = "REDESIGN_ENABLED $(inherited)";
```

      Tabs, not spaces, matching the file. **`DEBUG` is not on this line.** No other block changes,
      no target-level override is added, no xcconfig is introduced.
- [ ] **Step 4: green, and the compile that has never happened.** Full suite on an erased lane
      simulator, then — the load-bearing step —
      `xcodebuild build -scheme Tithe -configuration Release -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 COMPILATION_CACHE_ENABLE_CACHING=NO`.
      This is the first compilation of `REDESIGN_ENABLED && !DEBUG` in the project's history (R2). A
      failure here is the plan's most valuable output: report every error verbatim with its
      file:line, fix only what is a genuine compile break (a seed or fixture reference that Task 1's
      sweep did not reach — widen the sweep in the same commit so it cannot recur), and change no
      behaviour to make it build.
- [ ] **Step 5: mutants.** **M2:** delete the line added in Step 3 → expected kill,
      `test_theFlagIsDefinedInBothProjectConfigurations`, by assertion. **M3:** change that line to
      `"DEBUG REDESIGN_ENABLED $(inherited)"` → expected kill,
      `test_theReleaseConfigurationNeverDefinesDEBUG`, by assertion. Both through the harness, tree
      clean between.
- [ ] **Step 6: prove the rollback before anyone needs it.** On a scratch ref, `git revert --no-edit`
      this commit, confirm `git diff` against the pre-flip SHA is empty for
      `Tithe.xcodeproj/project.pbxproj` and `TitheTests/RedesignFlagPinTests.swift`, then discard the
      scratch ref. Record the flip SHA in the task report and in `.planning/STATUS.md` (Task 4) as
      **THE REVERT SHA**.
- [ ] **Commit (one commit, both files):**
      `feat(release): REDESIGN_ENABLED is defined in the Release configuration — the App Store build is the redesign (register §T)`
      Body: the founder's §T ruling verbatim, the two files, the inverted pin, the revert instruction
      (`git revert <sha>` restores the pre-redesign Release UI; the 32 `#else` arms are intact and
      untouched, C7 is deferred).

---

### Task 3: walk the Release build, and say what a simulator cannot answer

**Files:** Create `Tithe.xcodeproj/xcshareddata/xcschemes/Tithe (Release).xcscheme`,
`.planning/redesign/release-flag-walk/` (captures + `MANIFEST.md`).

**Why a scheme.** `xcrun simctl launch` cannot apply a StoreKit configuration, and
`Screen13_Paywall` has no skip control in Release (R6, R20). Without products the walk stops in
onboarding and nothing past the paywall is ever seen. The existing `Tithe.xcscheme` LaunchAction is
Debug and is shared with every other lane, so it is not retargeted; a second shared scheme is
additive, changes no build setting, and is also what the founder will want for a Release run on
device.

- [ ] **Step 1: the scheme.** Copy `Tithe.xcscheme` to `Tithe (Release).xcscheme` and change exactly
      three things: `<LaunchAction buildConfiguration = "Release"`, `<TestAction buildConfiguration =
      "Release"` is **not** changed (leave TestAction as-is; tests stay Debug), and the scheme's
      `BuildAction` entries are unchanged. Keep the existing
      `<StoreKitConfigurationFileReference identifier = "../../Tithe-SK.storekit">`
      (`Tithe.xcscheme:72-74`). Verify by diffing the two files: the diff is the LaunchAction's
      `buildConfiguration` attribute and nothing else.
- [ ] **Step 2: build and install.**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
DD=~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3
UDID=21BBED78-8619-4DEC-863D-BC0822AC0764
xcodebuild build -scheme Tithe -configuration Release \
  -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath "$DD" COMPILATION_CACHE_ENABLE_CACHING=NO
xcrun simctl boot $UDID 2>/dev/null
xcrun simctl status_bar $UDID override --time 9:41 --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl uninstall $UDID com.takeyourtithe.tithe 2>/dev/null
xcrun simctl install $UDID "$DD/Build/Products/Release-iphonesimulator/Tithe.app"
```

      Then launch from Xcode with the **Tithe (Release)** scheme (for StoreKit), and capture with
      `xcrun simctl io $UDID screenshot --type=png <out>/<step>.png` against the same booted device.
- [ ] **Step 3: the walk.** Cold start → manifesto/thesis/problem/tagline/intent/howItWorks →
      fork (**record which paths are offered — this is D-R1's evidence**) → pathConcrete → theDeal →
      algorithmAudit → familyControls/permissions → appSelection → signIn → amount → linkAccounts →
      fitnessConfig (Fitness path) / charityPicker (Philanthropy path) → paywall → startingSchedule →
      celebration → Home → setup flow (terms, the new path chooser, review) → active session → exit
      chain → obligation → Schedule / Clarity / Community tabs → Worthy Habits → Profile.
      **Stop at every money terminal.** Do not tap a purchase, do not open Plaid Link, do not
      initiate a transfer. Record the screen and that the walk stopped there.
      For each step record: **REDESIGN / SHIPPED FALLBACK / BLOCKED**, the file:line that decides it,
      and one capture labelled
      `simulator iPhone 17 (21BBED78) · Release · REDESIGN_ENABLED on · text size 100% · real data (no seeds compiled)`.
      Repeat Home, the terms screen and the habits column at **135%** text size (the cap from the
      founder's draw-before-build rule).
- [ ] **Step 4: what a Release simulator structurally cannot answer.** Write these into
      `MANIFEST.md` rather than leaving them implied, each with its citation:
      - Family Controls does not enforce on a simulator; `FocusAuthorizationService.swift:195-199`'s
        `simulatorGrantKey` honour is `#if targetEnvironment(simulator)` and survives into Release,
        so the grant can be held but no shield can be proven.
      - HealthKit returns nothing usable; Release does real I/O (`HealthKitService.swift:335-336,
        370-372, 414-415, 439-440`), so the Fitness path reads empty. Hardware, Leg B.
      - `BankConnectionService` is `.live` (`:85-94`) and `createDwollaFundingSource` returns false
        (`:412-415`): the link step ends in its error line. **Expected**, not a walk failure.
      - `PlaidConfiguration.isSandbox` is false in Release (`:11-17`) — a Release build points at
        Plaid production. Do not drive it.
      - `LaunchConfigService` calls the real `getLaunchConfig` (`:71-84`) and fails closed
        (`:56-61`): whatever the backend says is what the shipped chooser shows, and what the
        redesign chooser ignores (R5).
      - No pixel gate. `scripts/capture-sweep.sh:8` builds its node list from `DebugScreenRouter`
        and installs `Debug-iphonesimulator/Tithe.app`; neither exists here (R19). These captures are
        **evidence, not a diff**. The reference-PNG gate continues to run on Debug, unchanged.
- [ ] **Gates:** the walk completes or names the exact step it could not pass and why. No test
      changes in this task.
- [ ] **Commit:** `docs(release): the flagged Release build walked on the lane simulator, labelled, with what a simulator cannot answer`

---

### Task 4: gates, registers, the runsheet leg, and the dated corrections

**Files:** Modify `scripts/ship-check.sh`, `scripts/ship-check-history.md`,
`.planning/QA-RUNSHEET-BUILD29.md`, `.planning/STATUS.md`, `.planning/.continue-here.md`,
`.planning/SPEC-DELTA-REGISTER-2026-08-11.md`,
`.planning/audits/2026-09-18-launch-critical-path.md`, `.planning/redesign/must-fix-before-c7.md`.

- [ ] **Step 1: the floor.** Measure with
      `xcrun xcresulttool get test-results summary` after the Task 1 + Task 2 suites, raise
      `MIN_IOS_TESTS` from **2506** to the measured total in `scripts/ship-check.sh`, and append the
      entry to `scripts/ship-check-history.md` **in the same commit** (the file's own standing rule,
      `ship-check.sh:76-90`). Never estimate the number.
- [ ] **Step 2: the runsheet's new leg.** Append to `.planning/QA-RUNSHEET-BUILD29.md`, after Leg H:

```markdown
## Leg I — the Release build is the redesign (15 min) · added 2026-09-19, the flag flip

**What the simulator cannot answer:** whether an App Store-signed, Release-configuration build
carries the redesign at all. Every walk of the redesign to date — including Legs A to H — has been a
**Debug** build. Debug means mock money services, mock Health, a paywall that advances past itself,
a Screen Time bypass and a fixture router. None of that exists in the build a member downloads.

1. Install the **App Store-signed archive** (not a Debug install, not Xcode Run).
2. Cold start, fresh install, and walk onboarding to Home.
   - ✅ Every screen is the redesign, not the pre-redesign UI. If Home is the old dashboard, the flag
     did not reach the archive — stop and say so.
   - ✅ Named exceptions, expected and not bugs: Profile/Settings, the link screens, the paywall, the
     session terms builder's shipped body, the revoked-member gate, the repeat/discharged/charity/
     earn-back fitness exits.
3. The fork screen: **which paths are offered?**
   - ⚠️ This is the D-R1 evidence. If Future appears while the launch config has savings dark, that
     is the divergence, not a display bug.
4. The paywall: real products appear and the screen does not strand you.
   - ⚠️ First time this screen has ever been seen in any build. Do not purchase unless you intend to.
5. The terms screen's path pill: tapping it opens the chooser (Release used to draw a static row).
6. Health, shields and Plaid behave as the LIVE services, not the mocks — spot-check one of each.
7. Photography: these are still the prototype's stand-ins on every ground screen (35 imagesets).

**If any of this is wrong:** `git revert <flip sha>` restores the pre-redesign Release UI in one
commit. The sha is recorded in `.planning/STATUS.md`.
```

- [ ] **Step 3: the dated corrections** (visible, never silent — Engineering Method):
      - `.planning/audits/2026-09-18-launch-critical-path.md`, the flag-sites row (`:11`): append
        *"CORRECTED 2026-09-19: 32 `#if` directives, not 33 — `TitheApp.swift` carries 8, not 9; the
        ninth was a prose mention at `TitheApp.swift:794`. `RedesignTabsFlowPinTests:57-58` already
        pinned 8 over comment-stripped source."*
      - The same audit's §1 correction row (`:12`) is **confirmed by reading**
        (`RedesignOnboardingContainerView.swift:144-146, 175-177`) — record that it was re-verified,
        not just quoted.
      - `.planning/redesign/must-fix-before-c7.md`: add a dated note that **C7 (flag removal) is
        deferred past submission by §T** — B-reduced ships the flag ON, and the 32 `#else` arms stay
        as the rollback surface. The list's other 12 open items are unchanged by this plan.
- [ ] **Step 4: registers and state.**
      - `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T: append a dated addendum recording that the
        flip landed, its SHA, and the four decisions this plan raised (D-R1 to D-R4) with their
        status.
      - `.planning/STATUS.md`: **edit in place** (never a new status doc). The Build row states that
        Release is now the redesign, names the revert SHA, and names the five kept shipped surfaces.
        Correct the "74 of 100 nodes" line's reachability claims with what §1 R14/R15 proved: eight
        nodes are unreachable by a member **in any build** (`schedUnread` by the `.ephemeral` gate at
        `TitheApp.swift:573`; the four bound nodes by `HabitsService.swift:125`'s
        `isBindingSchemaLive = false`; the three hold/lifted nodes because
        `RedesignHabitsMapping.swift:169-174` never returns those cases).
      - `.planning/.continue-here.md`: lane, task N of M, pause point, `as_of` the new SHA.
- [ ] **Gates:** `scripts/ship-check.sh` PASS at the new floor. Record the executed count and the
      Release-build result in the task report.
- [ ] **Commits:** `chore(gate): floor raised for the Release-flag plan's pins` (with its history
      entry), then
      `docs(launch): the flag flip recorded — runsheet Leg I, STATUS, §T addendum, two dated corrections`

---

## Decisions this plan needs from the founder

| # | Decision | Blocks the flip? | Recommendation |
|---|---|---|---|
| **D-R1** | **The Future path under the kill switch.** `Screen6_Redirect.swift:33-36` withdraws Future whenever `launchConfig.savingsEnabled` is false, and in Release that flag fails closed (`LaunchConfigService.swift:56-61`). `ForkScreen.swift:110-112` and the in-session chooser (`RedesignSetupFlow.swift:44-53`) do not. Flipping the flag therefore offers a money path the switch exists to withdraw — and adds a second door to it, since Release draws a static path row today (`SessionSetupView.swift:406-418`). | **YES** | **(a)** If Future ships: the founder sets `config/launch.savingsEnabled = true` **and** converts the link bridge v3, and no code changes — the two choosers become correct by the value they were always meant to read. **(b)** If savings stays dark at launch: mirror `Screen6_Redirect`'s one-line filter into both redesign choosers. That is a money-path gating change, so it is a **staged proposal**, not a task in this plan. **(a) is the recommendation**, because §T's B-reduced ships the redesign and the link conversion is already first in the conversion order. |
| **D-R2** | **Order: the three money-path conversions vs the flip.** The audit's day map puts conversions on 09-21 and the flip on 09-22 (`launch-critical-path.md:94-95`). | No — verified no mechanical conflict | **Convert first, flip second.** Mechanically the order is free: the link v3 patch's `project.pbxproj` hunks sit at lines ≤2100 (file references and source phases) and the flip's line is at `:3206`, well outside three lines of context — verified by reading the patch. The reason to convert first is the **walk**: a Release walk on 09-24 should walk the converted link, not the `return false`. |
| **D-R3** | **Photography.** 35 `*-default.imageset` grounds are prototype stand-ins (`theDealGround-default.imageset/SOURCE.md`: "This is NOT the founder's final photography selection"). The flip puts them in the App Store build. | No | Ship the stand-ins if final art will not land by 09-23; they are licensed prototype assets and the swap is file-content only, no Swift change (the SOURCE.md files say so). **But the App Store screenshots are a separate gate** — do not shoot them on stand-ins. |
| **D-R4** | **F-8, the starting-schedule row label.** `RedesignScheduleRowMapping.swift:28` labels every group with the member's declared timing, so an afternoon block reads "Mornings" (`CopyBank.swift:1057-1064`). B-only today; the flip puts it in Release. | No | Deriving a per-group label needs strings the register does not carry ("Afternoons"), and a P-number under the freeze. Recommend: **drop the label on any group whose start hour disagrees with the declared timing** — the time range beside it (`:33`) already says everything true. That is a layout decision on a `final` register string, so it is yours, not an engineer's. |
| **D-R5** | **Everything else already open.** FD-121(a), FD-26, FD-27, D-B2, FD-103, FD-108, FD-29, FD-53, P-23 (`launch-critical-path.md:75-84`). | **No** | They block the **submission**, not the flip. Recommend explicitly de-coupling them: the flip is the mechanical core and should land on 09-22 whatever their state, because every later fix wants to be verified against the build that actually ships. |
| **D-R6** | **The 32 `#else` arms.** C7 would delete them and the flag with them. | No | **Keep them until after submission.** They are the entire rollback mechanism (R18). Deleting them turns a one-commit revert into a rewrite, ten days before a date. |

> **CORRECTED 2026-09-19, Task 4 close-out.** D-R1(a)'s recommendation text above reads: "the
> founder sets `config/launch.savingsEnabled = true` **and** converts the link bridge v3, and no
> code changes — the two choosers become correct by the value they were always meant to read."
> **The last clause is false in code.** `savingsEnabled` is read in exactly one place in the whole
> app: `Screen6_Redirect.swift:35` (the shipped path-card filter) and `:280` (the shipped method
> switcher's `isSelectable`) — both confirmed again by `grep -rn "savingsEnabled" Tithe/` at this
> close-out, which returns only `LaunchConfigService.swift` (the flag's own storage) and those two
> lines. `ForkScreen.swift`'s `pathCells` (`:109-121`) iterates `RedesignOnboardingPath.allCases`
> unconditionally and `RedesignSetupFlow.swift`'s in-session chooser hands `CommitPathsScreen` all
> three paths, exactly as this table's own D-R1 evidence column already said — the two redesign
> choosers were never wired to read `savingsEnabled` at all, so there is no "value they were always
> meant to read" for them to become correct by. Setting the flag true makes the *shipped* chooser's
> filter pass (correct, per D-R1(a) as ruled), but it has zero effect on the redesign choosers,
> which already offered Future unconditionally before this plan and still do after it. This was
> relayed to the founder with the plan's own wording (i.e., with this error) when D-R1 was put to
> them for a ruling — the ruling itself ("D-R1 a") stands (Future ships), but the reasoning given
> for why no code change was needed was wrong. The kill-switch's filter reaching the redesign
> choosers remains open, carried in `FOUNDER-OPEN-DECISIONS.md`'s new "Carried from the Release-flag
> plan" row.

## Deferred — not planned, by §T

Plan 9 (`SettingsView`, 6 nodes) · the FD-104 / FD-110 / FD-111 redesigns · FD-89 to FD-99 · the
seven fixture-only habits nodes (proven unreachable, §1 R15) · the FD-36 fitness-exit draws · the
revoked-member gate variant · C7 flag and `#else` removal · a Release capture sweep or Release
reference PNGs (structurally impossible, §1 R19) · the token-migration plan from Task A2 onward and
every Phase C picture gate.

## Rollback

The flip is **one commit** touching `Tithe.xcodeproj/project.pbxproj` (one line) and
`TitheTests/RedesignFlagPinTests.swift` (one method replaced, one added).

```
git revert --no-edit <flip sha>
```

restores the pre-redesign Release UI exactly, because no `#if REDESIGN_ENABLED` site, no `#else`
arm, and no screen file is touched by the flip. Task 1's widened sweep and Task 4's documents are
independent commits and are **not** reverted — the sweep is correct either way, and the documents
record what happened. Task 3's scheme is additive and harmless in either state. Verified as part of
Task 2 Step 6, before anyone needs it.
