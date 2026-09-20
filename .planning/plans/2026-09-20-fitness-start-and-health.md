# A Fitness session can be started, and it is never started blind (FD-103, FD-108)

> **CORRECTED 2026-09-20 (whole-plan review of the pre-release fixes, finding F5; re-measured by the
> controller the same day).** This plan says the `REDESIGN_ENABLED` flag-site count is **34
> (9/21/3/1)**. That is WRONG. The count is **32 — `TitheApp.swift` 8, `HomeView.swift` 21,
> `SessionSetupView.swift` 3, `CommitFlowSessionScreens.swift` 0**, measured with the pin's own
> rule, `^\s*#if REDESIGN_ENABLED`. A plain `grep -c "#if REDESIGN_ENABLED"` reads 34 because it
> also counts two comment mentions (`TitheApp.swift:794`, one in `CommitFlowSessionScreens.swift`).
> `ReleaseFixtureBoundaryPinTests.swift:255` asserts 32 and `RedesignFlagPinTests`' header was put
> back to 32 in `b0cfccd`. **Wherever this plan says 34, read 32; any step that "corrects" a
> document or a test comment to 34 is WITHDRAWN and must not be run.** The lines below are left as
> written so the error stays visible.


> **For agentic workers:** REQUIRED SUB-SKILL: `superpowers:subagent-driven-development`.
> Four tasks, in order. Tasks 2 and 3 change what a screen draws → worktree branch, before/after
> captures to the founder before landing. Task 4 is docs and gates only.

**Founder work order, 2026-09-19, verbatim:** "all, in that order" (§T addendum 13). This plan is
item **(2)**: FD-103 and FD-108.

**Founder, verbatim, FD-103** (`.planning/FOUNDER-OPEN-DECISIONS.md:120`): *"I cannot start a
Fitness session... the button is grayed out and does not trigger the health kit connect"*.
**Founder, verbatim, FD-108** (`:125`): *"i was never presented with the health kit connection
screen"*. Notes: `.planning/QA-FINDINGS-BUILD29.md` F-18 (`:161`) and F-23 (`:212`), with F-24's
same-day correction (`:224`) — 377 real calories proved Health WAS authorised on that device from
a July grant that survived the reinstall, so the causal half of F-23 is withdrawn and **the
structural defect stands**.

**Goal, in one sentence each.**
- FD-103: tapping "Start reclaiming" always does something, and what it does explains the thing
  that was missing.
- FD-108: a Fitness session is never started against a Health read the app has not verified.

**Freeze posture (§T, submission 2026-09-28).** Both are truth fixes to a shipped screen, both
founder-raised. **Zero new member-facing strings.** Both reuse surfaces, components and register
rows that already ship. No new reference PNG. No money-path or session-engine file is edited; the
one place a stricter fix would need `SessionService` is written up as a founder proposal and is
*not* built here (Decision 3).

---

## Gap Audit

Flow audited end to end per the standing rule: **Home "Start reclaiming" → terms screen → path
change → app selection → start → active → early exit → Fitness obligation → resolve.**

### 1. Gap Audit Checklist

| # | Flow step | What exists (cited) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| A1 | Home → terms cover | `HomeView.swift:1734-1757` `setupCover`; redesign arm mounts `RedesignSetupFlow` (`:1760-1772`), shipped arm `SetupFlowView`. Four environment objects injected explicitly: `sessionService`, `onboardingState`, `focusAuthService`, `calendarService` | `healthKitService` is **not** among them. It exists at the root (`TitheApp.swift:597`) but only inside one branch of that `if`; `HomeView` holds its own (`HomeView.swift:114`, `TitheApp.swift:647`) | blocks Task 3 | Task 3 |
| A2 | Terms screen, CTA enabled state | `SessionSetupView.canStart` `:130-136` — `durationMinutes > 0 && hasApps` on device, `durationMinutes > 0` on the simulator | **A disabled control with no reason, on the highest-traffic screen after Home.** Do NOT #7 (as amended 2026-09-15): silence after an act is a defect. And the device-only arm means no simulator pass ever saw it | blocks launch | Task 2 |
| A3 | Terms screen, "Select apps" row | `SessionSetupPeripherals.swift:126-130` (`shieldedCountText`, literal `"Select apps"`), row `:132-157`, button body `:135` sets `showPicker = true` | The row is the ONLY thing that names the gap, it sits mid-scroll well above the pinned CTA (`SessionSetupView.swift:718-732`), and it reads `TitheDark.ink62` while empty (`:139`) — the "nearly grayed out and hard to read" the founder names in F-19 | blocks launch | Task 2 |
| A4 | Terms screen, app picker with Screen Time denied | `:135` presents `FamilyActivityPicker` (`SessionSetupView.swift:291`) with **no authorisation guard**. `FamilyActivityPicker` needs `AuthorizationCenter` individual authorisation; without it there is nothing to draw | A member who declined Screen Time taps "Select apps" and gets an empty picker with no explanation. Same root cause as A2, one file over | degrades | Task 2 (same gate) |
| A5 | Terms screen, Screen Time missing at start | `beginSession()` `:766-777` guards `focusAuthService.isAuthorized` and raises `authPrompt` → the alert at `:305-334` ("Screen Time Access Required", `CopyBank.ScreenTimeGate.enableCTA`, `…openSettingsCTA`, `CopyBank.ScreenTimeFailure.alertMessage`) with a live re-request and an Open Settings escape on `.failed` | **none — this is the shipped precedent** that an unmet precondition is answered by an act at the CTA, not by greying it. A2 and A6 are modelled on it | verified | — |
| A6 | Path change → Fitness, outside onboarding | Health is requested **only** from the onboarding permissions step: `RedesignOnboardingContainerView.swift:71-72` passes `includesHealth: state.selectedMethod == .wellbeing` into `RedesignPermissionsFlow` (`:17-25`), which builds `RedesignPermissionsBridge.live(…includesHealth:)` (`RedesignPermissionsBridge.swift:49-63`) — off the Fitness path `requestHealth` is literally `{ .granted }` (`:62`) | **Four member-reachable doors write `.wellbeing` outside onboarding and none of them asks for Health** (enumerated below, A7) | blocks launch | Task 3 |
| A7 | — the four doors | (2) setup flow `.paths` step `RedesignSetupFlow.swift:49`; (3) terms path pill `SessionSetupView.swift:450`; (4) suggested-redirect card `SessionSetupPeripherals.swift:244`; (6) Settings switcher `Screen6_Redirect.swift:368`. Table and reachability trace: `.planning/proposals/2026-09-19-kill-switch-redesign.md:50-75` (re-verified by `grep -rn "selectedMethod = " Tithe`, 2026-09-20 — 16 hits, unchanged) | Four sites → four fixes if the request is attached to the *chooser*. One site if it is attached to the *start* | blocks launch | Task 3 (choke point = start) |
| A8 | Start, manual | `SessionSetupView.beginSession()` `:766-796` — persists, then either `onContinue()` (both flow containers inject it: `SetupFlowView.swift:86`, `RedesignSetupFlow.swift:39`) or `sessionService.startSession` `:793` | **Every manual session passes through this one function**, on both flag arms, whichever path. It is the choke point | verified | Task 3 |
| A9 | Start, not manual | `startSession` is also called from `TitheApp.swift:256` (scheduled adoption, FD-119), `:316` (watch), `CalendarService.swift:481` (calendar auto-start), and `SetupFlowView.swift:134` (the review's commit, reached only *through* A8) | A **scheduled Fitness block** adopts a session with no UI, so no sheet can be presented. The trap survives there | degrades (blocks launch if the founder rules it so) | *Carried* + Decision 3 |
| A10 | Active session, Fitness progress | `SessionService.swift:1805` `healthKitService?.currentProgress(for: goal)`; the seed is `persistFitnessGoalForSessionStart()` `:1789+`; the decision-entry refresh guards `probed ?? health.hasVerifiedReadAccess` at `:1161` | With no verified read, every read resolves 0. The shield and the exit screen state a goal the app cannot see | blocks launch (closed by Task 3 at the door) | Task 3 |
| A11 | Early exit → earn-back lock | `SessionService.chooseFitnessEarnBack()` `:1309-1400`; the three-state read at `:1380-1381`: `probed ?? (healthKitService?.hasVerifiedReadAccess ?? true)`; refuses the lock on positive evidence and clears out as a plain early exit `:1386-1400` | **Bounded, as F-23's 2026-09-18 note says** (`QA-FINDINGS-BUILD29.md:149`): the member is not held behind an unmeetable goal. What is *not* bounded is the session itself | verified (no change) | — |
| A12 | Fitness obligation → resolve | FD-22 lifecycle 2 / 7 / 14 (`FOUNDER-OPEN-DECISIONS.md:179`). Settlement by delivery: `SessionService.settleDeliveredFitnessDebtIfNeeded()` `:1755-1779`, whose **second line is** `guard let health = healthKitService, health.hasVerifiedReadAccess else { return }` (`:1757`); the ceiling sweep `:1740-1749` closes as `.lapsed` at day 14 | **This is the tail of the trap, stated plainly: with no verified Health read a carried Fitness debt can never settle. It can only lapse.** `fetchTotal` is never called, `closeDebt(outcome: .settled)` is unreachable | blocks launch (closed at the door by Task 3) | Task 3 |
| A13 | Onboarding "Not now" on Health | `RedesignPermissionsFlowModel.skip()` (`RedesignPermissionsFlowModel.swift:82-88`) advances without calling the bridge — **no `requestAuthorization` runs**, so HealthKit stays `notDetermined` | Good news for the fix: a "Not now" member's system sheet **will** still appear later. A member who saw the sheet and denied will not get it again — that path needs an escape, not a re-prompt | — | Task 3 (denied branch) |
| A14 | Health denial, existing pattern | Plan 1b's inline denial with re-request: `PermissionsScreenState.deniedLine` (`PermissionsScreen.swift:32`), rendered by `deniedAlert(_:)` (`:710-711`, `:751-772`) in place of the footnote, with the primary CTA still live; the line comes from `PermissionsSequence.deniedLine(for: .health)` (`PermissionsSequenceView.swift:114-126`) → `CopyBank.Permissions.Health.denied` (`CopyBank.swift:968`) | **none — it exists, it is reachable today, and it can be reused verbatim.** This is why Task 3 mints nothing | verified | Task 3 |
| A15 | Health disclosure text | Corrected under D-5 / D8 on 2026-09-16 (`plans/2026-09-16-health-disclosure-correction.md`): `PermissionsScreen.Copy.step3Footnote` `:868` = "Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else." Register row 522, status `proposed (P-37)`. Held to the service by `OnboardingFinalScreensPinTests.testHealthFootnoteNamesEveryTypeTheServiceRequests` against `HealthKitService.readTypes` (`HealthKitService.swift:169-174`) | none — Task 3 reuses `PermissionsScreen` itself, so the corrected footnote comes along for free and the pin keeps guarding it | verified | Task 3 |
| A16 | Flag-site count | Measured 2026-09-20, `grep -rn '#if REDESIGN_ENABLED' Tithe --include='*.swift'`: **34** sites — `TitheApp.swift` 9, `HomeView.swift` 21, `SessionSetupView.swift` 3, `CommitFlowSessionScreens.swift` 1 | **The brief's figure "32 (8/21/3)" is stale by two.** `RedesignFlagPinTests.swift:160-183` counts and *prints* sites but asserts only the `#else` pairing, so nothing failed. Code is truth: this plan's budget is **34 (9/21/3/1)**, unchanged by any task | polish (bookkeeping) | Task 4 |

### 2. The two multi-step flows this plan changes

#### 2a. The Health request at the start gate — interaction sequence

The only async, system-sheet flow either fix introduces. The design decision it encodes:

> **Ask at the start, not at the chooser.** Four doors write `.wellbeing` (A7) and one function
> starts a manual session (A8). Attaching the request to the chooser means four call sites that
> can drift, and it *still* misses the member who was on Fitness from onboarding and tapped "Not
> now" (A13) — which is the exact member FD-103 and FD-108 are both about. Attaching it to
> `beginSession()` is one call site, catches every door including a future fifth, and asks at the
> moment the permission is actually about to be used, which is what the system sheet is for.
>
> **Declining does not start the session.** FD-108's own words: *"never start a Fitness session
> unverifiable, prompt or block with a reason."* The reason is `CopyBank.Permissions.Health.denied`
> — "Fitness stays unavailable as a redirect. Future and Philanthropy still work." — which is
> already the settled Health denial line and already says exactly the way out. The member is
> returned to the terms screen, where the path pill (`SessionSetupView.swift:410-461`) is one tap
> from Future or Philanthropy.

```mermaid
sequenceDiagram
    autonumber
    participant M as Member
    participant T as SessionSetupView (terms)
    participant G as startTapAction (pure)
    participant P as PermissionsScreen (.health)
    participant H as HealthKitService
    participant OS as HealthKit / system sheet
    participant AG as App Group (healthReadsVerified)
    participant S as SessionService (READ-ONLY)

    M->>T: tap "Start reclaiming"
    T->>AG: object(forKey: healthReadsVerified) as? Bool
    AG-->>T: true / false / nil
    T->>G: startTapAction(screenTime:, hasApps:, isFitness:, healthVerified:, isSimulator:)
    G-->>T: .connectHealth
    T->>P: present cover, state(step: .health, deniedLine: nil)
    M->>P: tap "Connect Apple Health"
    P->>T: primaryAction
    T->>T: state.isRequesting = true (CTA dims, taps refused)
    T->>H: await requestAuthorization()
    H->>OS: requestAuthorization(toShare: [], read: readTypes)
    OS-->>H: returns (silent on READ denial — Apple hides read status)
    H->>OS: probeReadAccess() — one real HKStatisticsQuery
    OS-->>H: error? 
    H->>H: healthReadsAreVerified(probeError:)
    H->>AG: applyReadVerification(verified) — isAuthorized + the key, one write point
    H-->>T: (returns)
    T->>T: RedesignPermissionsBridge.healthOutcome(isAuthorized: health.isAuthorized)
    alt granted
        T->>T: dismiss cover, call beginSession() again
        T->>G: startTapAction(... healthVerified: true)
        G-->>T: .begin
        T->>S: startSession(durationMinutes:activitySelection:)
    else denied / probe errored / store unavailable
        T->>P: state.deniedLine = PermissionsSequence.deniedLine(for: .health)
        Note over P,M: the shipped inline denial. CTA stays live (a re-tap is a no-op<br/>once iOS has a decision on file — same as the onboarding step today).<br/>"Not now" dismisses; nothing starts.
        M->>P: tap "Not now"
        P->>T: secondaryAction → dismiss, no session
    end
```

**The verdict read, and why it is strict here and permissive at the lock.** `chooseFitnessEarnBack`
(`SessionService.swift:1380-1381`) resolves an *absent* verdict optimistically, because refusing
there costs the member a lock they asked for. This gate resolves an absent verdict **pessimistically**
(`probed ?? healthKitService.hasVerifiedReadAccess`, and `isAuthorized` is `false` until something
probes — `HealthKitService.swift:157`), because the cost of being wrong here is one extra screen
and one tap, and the cost of being wrong the other way is A10 + A12: a session measured against
nothing and a debt that can only lapse. A member with a surviving older grant (the founder's own
device, F-24) hits the cover once, taps Connect, gets no sheet because iOS already has a decision,
the probe succeeds, and the session starts. Stated rather than implied: **that is one extra tap,
once, for that member.** It is the price of never starting blind.

#### 2b. The CTA's states — state machine

```mermaid
stateDiagram-v2
    direction LR
    state "UI: CTA" as UI {
        [*] --> Disabled
        Disabled --> Enabled: durationMinutes > 0
        Enabled --> Enabled: tap (the tap is always answered)
    }
    state "System: what the tap resolves to" as SYS {
        [*] --> Evaluate
        Evaluate --> ScreenTimeGate: !screenTimeAuthorized
        Evaluate --> ChooseApps: authorized && !hasApps && !isSimulator
        Evaluate --> ConnectHealth: hasApps && isFitness && !healthVerified
        Evaluate --> Begin: otherwise
        ScreenTimeGate --> Evaluate: alert resolved (grant / cancel)
        ChooseApps --> Evaluate: FamilyActivityPicker dismissed
        ConnectHealth --> Evaluate: grant
        ConnectHealth --> Denied: denial / probe error
        Denied --> ConnectHealth: re-tap Connect
        Denied --> [*]: "Not now" — no session starts
        Begin --> [*]: startSession / onContinue
    }
```

`Disabled` survives only for `durationMinutes <= 0`, which the duration editor cannot produce
(`SessionSetupPeripherals.swift:281-282`: `if total > 0 { durationMinutes = min(total, 480) }`,
seeded at 25 — `SessionSetupView.swift:68`). So in practice **the CTA is always live and every tap
is answered**, which is the whole of FD-103's fix. The `#if targetEnvironment(simulator)` arm at
`:131-135` is deleted: the simulator bypass moves into the pure decision as an `isSimulator:`
argument, so the branch stops being a device-only untested arm and becomes a tested input.

### 3. Component & state specification

**No new screen. No new component. No new string. No new reference PNG.** Both states already
ship; this plan reaches them from a second place.

**State matrix**

| Surface | Component | State | What changes | Tokens |
|---|---|---|---|---|
| Terms, CTA | `ctaButton` `SessionSetupView.swift:706-716` | idle-enabled | Fill `TitheDark.ink`, label `TitheDark.ground`, `TitheType.body17`, Capsule, minHeight 56. **This is already what the simulator draws**, so every existing fixture capture is byte-identical | `TitheDark.ink`, `TitheDark.ground`, `TitheType.body17` |
| Terms, CTA | same | idle-disabled | Reachable only at `durationMinutes <= 0` (unreachable through the editor). Unchanged: `TitheDark.ink.opacity(0.3)` / `TitheDark.ink70` | unchanged |
| Terms | `FamilyActivityPicker` | presented | Now reached from two triggers (the row at `SessionSetupPeripherals.swift:135` and the CTA), both through one guarded function | system |
| Terms | the Screen Time alert `:305-334` | presented | Now also reached when the apps row is tapped without authorisation (A4). Copy unchanged | system alert |
| Health gate | `PermissionsScreen` (`PermissionsScreen.swift:135`) | `step: .health`, `deniedLine: nil` | Headline `Copy.step3Headline` `:864`, sub `:865`, CTA `:866` (`flowCreamDark` fill / `espressoDeep` ink, `:798-802` — the `.health` inversion), secondary `:867`, footnote `:868` (the D8-corrected disclosure) | `TitheColors.flowCreamDark`, `.espressoDeep`, `.creamInk`, `TitheTypography.ctaLabel` / `.subtitleSmall` / `.bodySmall`, `TitheOpacity.faint` |
| Health gate | same | `isRequesting: true` | Primary disabled + `TitheOpacity.soft` (`:807-808`), secondary disabled (`:743`) — the shipped in-flight treatment | `TitheOpacity.soft` |
| Health gate | same | `deniedLine != nil` | `deniedAlert` replaces the footnote (`:710-711`), `TitheColors.rouge` glyph + tint, radius 14; the device mock shrinks to `Metrics.deniedDeviceMockHeight` (`:228-230`) exactly as the reference shows | `TitheColors.rouge`, `Metrics.alertInk`, `Metrics.alertBgAlpha` |

**Component hierarchy** — `SessionSetupView` gains one `fullScreenCover` sibling to the two it
already carries (`.familyActivityPicker` `:291`, `.sheet` `:292`) plus the alert `:305`. Nothing
nests, nothing moves, no layout value changes.

**Interaction rules.**
- Transition: `fullScreenCover` default presentation, as the path chooser already uses (`:425`).
  No bespoke animation; Reduce Motion is honoured by the system presentation.
- The cover is **not** dismissible by drag-down decision: `PermissionsScreen`'s own back chevron
  (`showsBack` is true on `.health`, `:168`) and its "Not now"/"Later" secondary both route to the
  same dismissal. Three ways out, all identical, none of them starts a session.
- Haptics: `TitheHaptics.commit()` stays where it is (`:778`), i.e. it fires when the session
  actually begins, not when a gate opens. A gate opening is a screen arriving, which is its own
  acknowledgement (Do NOT #7 as amended).
- Accessibility: `PermissionsScreen`'s own labels apply unchanged. The CTA's
  `.accessibilityLabel` is not touched; it already announces `CopyBank.SetTerms.ctaLabel`.

### Carried, not settled

| # | Finding | Why not here | Owner |
|---|---|---|---|
| C1 | **A scheduled Fitness block still adopts a session with no verified Health read** (A9). `TitheApp.swift:252-260` is deliberately one statement and adds no gate of its own | A gate there is a gate inside the engine's adoption path, not a UI choke point. Decision 3 | founder |
| C2 | Watch start (`TitheApp.swift:316`) and calendar auto-start (`CalendarService.swift:481`) have the same shape as C1 | same | founder |
| C3 | The `"Select apps"` literal (`SessionSetupPeripherals.swift:128`) is a member-facing string with **no copy-register row** | Pre-existing; the fix does not touch the string. Task 4 files the row as an existing-string audit entry, not a P-item | Task 4 |
| C4 | `CopyBank.Permissions.Health.footnote` (`CopyBank.swift:964`) still carries an em dash (`\u{2014}`) that `CLAUDE.md:104` bans, while its redesign twin `PermissionsScreen.Copy.step3Footnote:868` was corrected to full stops under P-37 | The shipped sequence is off the Release route with the flag on. Not a freeze-window ask | FD-104 / post-launch |
| C5 | FD-104's full rethink of the terms screen (a walked sequence, F-19) | This plan is the minimum that unblocks the founder's device pass before 2026-09-28. Every line it writes is in `beginSession` and dies with FD-104's redesign | founder |
| C6 | The four copies of the path→destination mapping (FD-104's own note) | untouched | FD-104 |

---

## Global Constraints

- **Branch** `redesign-2026-09`. Tasks 2 and 3 run on a **worktree branch** (`superpowers:using-git-worktrees`), before/after captures to the founder, then land.
- **READ-ONLY, no edit under any circumstance:** `Tithe/Services/SessionService.swift`,
  `Tithe/Models/SessionPhase.swift`, the eleven digest-pinned files
  (`TitheTests/MoneyPathDigestPinTests.swift:21-37`), `HabitRecommendationEngine.swift`,
  `QuizViewModel.swift`, `Schema*.swift`. Verified 2026-09-20: **`SessionSetupView.swift`,
  `SessionSetupPeripherals.swift`, `HomeView.swift`, `PermissionsScreen.swift` and
  `HealthKitService.swift` are none of them.**
- **Flag sites stay 34** (`TitheApp.swift` 9, `HomeView.swift` 21, `SessionSetupView.swift` 3,
  `CommitFlowSessionScreens.swift` 1 — measured, A16). **Every edit in this plan lands OUTSIDE
  every `#if REDESIGN_ENABLED` block**, i.e. in both arms, and adds and removes none. Any task
  that finds itself inside a flag block states the arm in its report and stops.
- **Rulings S-1..S-10 are not re-broken** (`.planning/redesign/part2-setup-flow-fixes-task-reports/progress.md`).
  Specifically: **S-3** no member-facing string is minted anywhere (a task that needs one omits and
  reports); **S-2** pins go in the existing session-loop class,
  `TitheTests/RedesignSessionLoopFlowPinTests.swift` — **no new test file, therefore no
  `project.pbxproj` edit**; **S-8** the pill's `pathPillHitGrowth` overlap and the hero's
  `.allowsHitTesting(false)` (`SessionSetupView.swift:498-510`) are load-bearing and untouched;
  **S-9** `shouldReSeedStake` (`:375-377`) is untouched; **S-6** the goal chain through
  `RedesignSetupFlow.chosenElseStoredGoal` is untouched.
- **No new member-facing string.** Every string used is already live. If a task believes it needs
  one, it stops and files a P-item proposal (Decision 2).
- **Text ceiling 100%.** Captures at the default size.
- Lane simulator `21BBED78-8619-4DEC-863D-BC0822AC0764`; DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`;
  `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.
- **Floor 2597**, measured with arithmetic (`scripts/ship-check.sh`,
  `scripts/ship-check-history.md`). New floor = 2597 + (tests added by Tasks 1-3), stated as a sum,
  in its own `chore(gate):` commit.
- After any `-only-testing` run, **confirm the class executed > 0 tests** — a class the project
  does not list "succeeds" having run nothing (`RedesignFlagPinTests.test_everyTestFileIsListedInTheProject`,
  the 2026-09-19 tripwire, `f157eef`). This plan adds no file, so that test must stay green with
  its existing two-name allow-list unchanged.
- **Tests first, one named mutant per pin.** `superpowers:test-driven-development`.
- Never push / reset / stash / clean / `checkout --`. Never drive Sign in with Apple. Every capture
  labelled. Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
- **HealthKit cannot be exercised on a simulator.** `HealthKitService.requestAuthorization()` and
  `probeReadAccess()` both return an unconditional verified-`true` under `#if DEBUG`
  (`HealthKitService.swift:224-235`, `:335-336`). Task 1 therefore tests the **decision**, never
  the I/O; Task 4 writes the hardware walk.

---

## Task 1 — the start gate becomes one pure function, with tests

**Owner:** implementer. **Files:** `Tithe/Screens/SessionSetupView.swift`,
`TitheTests/RedesignSessionLoopFlowPinTests.swift`. **No worktree needed** (draws nothing).

- [ ] **Step 1: red.** Append to `TitheTests/RedesignSessionLoopFlowPinTests.swift`:

```swift
    // MARK: - FD-103 / FD-108 — what a "Start reclaiming" tap resolves to
    //
    // The whole gate as one pure function, so the three preconditions are tested rather than
    // described. Before this, the apps precondition lived in `canStart` behind
    // `#if targetEnvironment(simulator)` — a device-only branch that no simulator pass could
    // reach, which is exactly why the founder was the first person to see it (F-18).

    func testAnUnauthorizedScreenTimeAlwaysWinsTheGate() {
        for hasApps in [true, false] {
            for isFitness in [true, false] {
                for verified in [true, false] {
                    XCTAssertEqual(
                        SessionSetupView.startTapAction(screenTimeAuthorized: false, hasApps: hasApps,
                                                        isFitness: isFitness, healthVerified: verified,
                                                        isSimulator: false),
                        .screenTimeGate,
                        "Screen Time is the one requirement and is asked first, always")
                }
            }
        }
    }

    /// *** NAMED MUTANT (fd103-apps-gate-drops) — delete the `!hasApps` clause: dies here. ***
    func testNoAppsSendsTheTapToThePickerRatherThanDisablingTheButton() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: false,
                                            isFitness: false, healthVerified: true, isSimulator: false),
            .chooseApps,
            "FD-103: the tap is answered by the act that supplies what is missing, not by silence")
    }

    /// *** NAMED MUTANT (fd103-simulator-arm-inverted) — swap the `isSimulator` sense: dies here. ***
    func testTheSimulatorSkipsTheAppsGateBecauseItsPickerCanNeverReturnASelection() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: false,
                                            isFitness: false, healthVerified: true, isSimulator: true),
            .begin)
    }

    /// *** NAMED MUTANT (fd108-health-gate-drops) — delete the `isFitness && !healthVerified`
    /// clause: dies here. ***
    func testAFitnessStartWithoutAVerifiedHealthReadAsksForHealth() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: true,
                                            isFitness: true, healthVerified: false, isSimulator: false),
            .connectHealth,
            "FD-108: never start a Fitness session the app cannot measure")
    }

    /// *** NAMED MUTANT (fd108-health-gate-widened) — drop the `isFitness` clause so money
    /// members are gated too: dies here. ***
    func testAMoneyStartIsNeverAskedForHealth() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: true,
                                            isFitness: false, healthVerified: false, isSimulator: false),
            .begin,
            "Health is asked only of the path that needs it — PermissionsSequence.steps(includesFitness:)")
    }

    /// *** NAMED MUTANT (fd108-health-gate-order) — put the health clause ahead of the apps
    /// clause: dies here. ***
    func testAppsAreAskedBeforeHealthSoTheMemberIsNeverHandedTwoSystemSheetsInARow() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: false,
                                            isFitness: true, healthVerified: false, isSimulator: false),
            .chooseApps)
    }

    func testEverythingSatisfiedBegins() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: true,
                                            isFitness: true, healthVerified: true, isSimulator: false),
            .begin)
    }

    /// The gate's inputs are facts, never a stored answer: a source read that drifts is the shape
    /// of every defect in this plan. Reads the view's source so a future edit that reintroduces a
    /// `#if targetEnvironment(simulator)` INSIDE `canStart` turns this red.
    /// *** NAMED MUTANT (fd103-canstart-regains-the-device-arm) — restore the old `canStart`
    /// body: dies here. ***
    func testCanStartNoLongerCarriesADeviceOnlyArm() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        let canStart = try XCTUnwrap(source.range(of: "private var canStart: Bool {"))
        let body = source[canStart.lowerBound...].prefix(200)
        XCTAssertFalse(body.contains("targetEnvironment(simulator)"),
                       "F-18: a device-only branch with no device pass is an untested branch")
    }
```

> If `Self.repoRoot` does not already exist on this class, take the accessor verbatim from
> `TitheTests/RedesignFlagPinTests.swift` rather than writing a second one.

- [ ] **Step 2: run it red.**

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 \
  -only-testing:TitheTests/RedesignSessionLoopFlowPinTests
```

  Expect compile failure (no `startTapAction`). Record it. **Confirm the class executed > 0 tests
  once it compiles.**

- [ ] **Step 3: add the decision.** In `Tithe/Screens/SessionSetupView.swift`, immediately after
  `canStart` (`:130-136`), replacing that property's body:

```swift
    /// Begin is enabled once there is a duration. It is never disabled for a missing
    /// PRECONDITION — `startTapAction(…)` answers those with the act that supplies them.
    ///
    /// F-18 / FD-103, 2026-09-17 (founder, on device): this used to require a non-empty app
    /// selection, and said nothing about it. The founder read a dead button. The old body also
    /// carried a `#if targetEnvironment(simulator)` arm, so the state he hit existed in no
    /// simulator pass — a device-only branch with no device pass is an untested branch. The
    /// simulator's real constraint (Apple's Screen Time daemon never grants there, so
    /// `FamilyActivityPicker` always returns empty) now enters `startTapAction` as an argument
    /// and is tested like any other input.
    private var canStart: Bool { durationMinutes > 0 }

    /// What a "Start reclaiming" tap resolves to. Pure, static and exhaustive so the three
    /// preconditions are TESTED rather than described — HealthKit and Family Controls can be
    /// exercised on neither a simulator nor a unit test, but this decision can.
    enum StartTapAction: Equatable {
        /// Screen Time is the one requirement (`PermissionsSequence.steps`): the shipped alert.
        case screenTimeGate
        /// FD-103: open the picker. The act explains itself; no string is minted for saying so.
        case chooseApps
        /// FD-108: a Fitness session the app cannot measure is never started.
        case connectHealth
        case begin
    }

    /// Order matters and is pinned: Screen Time, then apps, then Health. Apps before Health so a
    /// member is never handed two system sheets back to back, and because the app picker itself
    /// needs the Screen Time grant that comes first.
    static func startTapAction(screenTimeAuthorized: Bool,
                               hasApps: Bool,
                               isFitness: Bool,
                               healthVerified: Bool,
                               isSimulator: Bool) -> StartTapAction {
        if !screenTimeAuthorized { return .screenTimeGate }
        if !hasApps && !isSimulator { return .chooseApps }
        if isFitness && !healthVerified { return .connectHealth }
        return .begin
    }

    /// The verdict this gate acts on, read the way `SessionService.chooseFitnessEarnBack` reads
    /// it (`SessionService.swift:1380-1381`) but resolved in the OPPOSITE direction on an absent
    /// key, deliberately.
    ///
    /// There, an absent verdict resolves optimistically because refusing costs the member a lock
    /// they asked for. Here it resolves pessimistically, because being wrong the other way is the
    /// trap FD-108 names: the progress tick returns without reading
    /// (`SessionService.swift:1805`), and a carried debt can then never settle — only lapse
    /// (`:1757` guards delivery settlement on the same fact). One extra screen and one tap is the
    /// price; a session measured against nothing is not.
    ///
    /// `isAuthorized` is `false` until something probes (`HealthKitService.swift:157`), so a
    /// member whose grant survives from an older install (F-24, the founder's own device) sees
    /// this gate once, taps Connect, gets no system sheet because iOS already holds a decision,
    /// and the probe promotes them. That is intended, and it is the whole cost of the fix.
    private var healthReadsVerified: Bool {
        let probed = AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool
        return probed ?? healthKitService.hasVerifiedReadAccess
    }
```

  `healthKitService` arrives in Task 3; until then `healthReadsVerified` does not compile —
  **so in this task add only `canStart`, `StartTapAction` and `startTapAction`**, and leave
  `healthReadsVerified` to Task 3. Nothing calls `startTapAction` yet; `beginSession` is
  untouched. This task changes no behaviour and draws nothing.

- [ ] **Step 4: green.** Re-run Step 2's command. All 8 pass, class executed 8.
- [ ] **Step 5: mutants.** Apply each of the six named mutants in turn, confirm the named test
  dies, revert. Record the six lines.
- [ ] **Commit** `test(setup): the start gate as one pure decision — Screen Time, apps, Health (FD-103, FD-108)`.

---

## Task 2 — FD-103: the tap is answered (the picker, not silence)

**Owner:** implementer. **Worktree branch.** **Files:** `Tithe/Screens/SessionSetupView.swift`,
`Tithe/Screens/SessionSetupPeripherals.swift`.

**The option taken, and why** (Decision 1 records the alternatives):

> **(a) The CTA stays enabled; tapping it with no apps opens the app picker.** No string at all.
> The shipped precedent is one function away: `beginSession` already answers a missing Screen Time
> grant with an act (`:766-777` → the alert `:305-334`), not by greying the button. Option (b)
> (draw an existing final string as a reason line) has no existing final string to draw — the only
> candidate, `"Select apps"`, is a bare literal at `SessionSetupPeripherals.swift:128` with **no
> copy-register row** (C3), so (b) collapses into (c). Option (c) mints a string inside a design
> freeze to explain a control that no longer needs explaining.

- [ ] **Step 1: red.** Add to the same class:

```swift
    /// FD-103, the wiring half: the CTA's action must consult the gate, not `canStart`.
    /// *** NAMED MUTANT (fd103-begin-ignores-the-gate) — restore a bare `beginSession` body
    /// that starts unconditionally: dies here. ***
    func testTheCTAsActionRoutesThroughTheGate() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("switch Self.startTapAction("),
                      "beginSession must dispatch on the pure decision, not re-derive it")
        XCTAssertTrue(source.contains("case .chooseApps: presentAppPicker()"))
    }

    /// A4: the picker needs the Screen Time grant, so both of its triggers go through one
    /// guarded function. Before this, the "Select apps" row presented an empty picker to a
    /// member who had declined.
    /// *** NAMED MUTANT (fd103-apps-row-bypasses-the-guard) — set `showPicker = true` directly
    /// in `shieldedSection`: dies here. ***
    func testBothAppPickerTriggersGoThroughTheSameAuthorizationGuard() throws {
        let view = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        let peripherals = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupPeripherals.swift"), encoding: .utf8)
        XCTAssertTrue(view.contains("func presentAppPicker()"))
        XCTAssertFalse(peripherals.contains("showPicker = true"),
                       "the row presents through presentAppPicker(), which guards authorization")
        XCTAssertTrue(peripherals.contains("presentAppPicker()"))
    }
```

- [ ] **Step 2: run red.** Same command as Task 1, Step 2. Record two failures.
- [ ] **Step 3: rewrite `beginSession` as a dispatch.** In `SessionSetupView.swift`, replacing
  `:766-777`'s guard preamble (everything below `TitheHaptics.commit()` is unchanged):

```swift
    /// The app picker, from both of its triggers (the "Shielded" row and — FD-103 — the CTA).
    ///
    /// `FamilyActivityPicker` has nothing to draw without the individual Screen Time
    /// authorization, so the guard belongs here rather than at either call site: the row used to
    /// present an empty picker to a member who had declined (Gap Audit A4). Same prompt, same
    /// strings, same recovery as the start gate — one explanation for one missing grant.
    func presentAppPicker() {
        guard focusAuthService.isAuthorized else { presentScreenTimePrompt(); return }
        showPicker = true
    }

    /// The shipped prompt, extracted so both gates raise the identical one. A prior failure keeps
    /// its explanation; a first ask gets the reason the permission is needed.
    private func presentScreenTimePrompt() {
        authPrompt = AuthPromptPresentation(
            FocusAuthorizationPrompt.next(
                isAuthorized: false,
                lastFailure: focusAuthService.lastFailure
            ) ?? .explain
        )
    }

    private func beginSession() {
        switch Self.startTapAction(screenTimeAuthorized: focusAuthService.isAuthorized,
                                   hasApps: hasApps,
                                   isFitness: isFitness,
                                   healthVerified: true,   // Task 3 supplies the real read
                                   isSimulator: Self.isSimulator) {
        case .screenTimeGate: presentScreenTimePrompt(); return
        case .chooseApps: presentAppPicker(); return
        case .connectHealth: return           // Task 3
        case .begin: break
        }

        TitheHaptics.commit()
        focusAuthService.resetStrikes()
        // … unchanged from `:779` down …
    }

    /// The one place the simulator's Screen Time constraint is named. Apple's daemon never grants
    /// on a simulator, so `FamilyActivityPicker` can only ever return an empty selection there and
    /// a gate on `hasApps` would be an infinite loop back into the picker.
    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
```

  **This is not a `#if REDESIGN_ENABLED` site** — `targetEnvironment` is a different condition and
  `RedesignFlagPinTests`' sweep counts only flag sites (`:174`). Flag budget unchanged at 34.

- [ ] **Step 4: route the row.** In `SessionSetupPeripherals.swift:135`, `Button { showPicker = true }`
  becomes `Button { presentAppPicker() }`. Nothing else in that file changes.
- [ ] **Step 5: green.** Re-run. 10 tests, class executed 10.
- [ ] **Step 6: mutants.** The two named above.
- [ ] **Step 7: prove the drawing did not change.** The simulator already drew the enabled CTA
  (`canStart` was `durationMinutes > 0` there), so every existing fixture capture must be
  **byte-identical**. Capture `sessionSetup`, `commitPaths`, `commitReview` on the lane sim with
  the existing lane script (`scratchpad/lane-tools/capture-session.sh` pattern), `cmp` against the
  pre-task captures from the same worktree base, tee the `cmp` lines into the task log (ruling
  S-5). **Known exclusion, recorded by S-5 already:** `sessionSetup-seeded` differs from itself
  run to run because the "Ends <time>" row is live (rows 496–509pt); it is not a byte-identity
  gate and is compared by eye.
- [ ] **Step 8: founder before/after.** Two labelled captures of the terms screen with no apps
  selected — before (grey CTA) and after (live CTA) — plus a third showing the picker opening
  from the CTA. Labels: `fd103-before-grey-cta.png`, `fd103-after-live-cta.png`,
  `fd103-after-cta-opens-picker.png`. **Land only after the founder has seen them.**
- [ ] **Commit** `fix(setup): "Start reclaiming" answers every tap — no apps opens the picker (FD-103)`.

---

## Task 3 — FD-108: Health is asked at the one choke point, and a decline does not start a session

**Owner:** implementer. **Worktree branch.** **Files:** `Tithe/Screens/SessionSetupView.swift`,
`Tithe/Screens/Home/HomeView.swift`.

**The choke point:** `SessionSetupView.beginSession()`. Every manual session passes through it on
both flag arms and from every one of the four Fitness doors (A7, A8), *and* it catches the
onboarding "Not now" member that a chooser-side request would miss (A13). One site, not four.

**Strings: none minted.** Every string on the gate is `PermissionsScreen`'s own, already live in
onboarding and already in the copy register — rows **517** (`step3Headline`), **518** (`step3Sub`),
**519** (`step3CTA`), **522** (`step3Footnote`, `proposed (P-37)`, the D8/D-5 correction) of
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` — plus `step3Secondary`
("Not now", `PermissionsScreen.swift:867`) and the denial line
`PermissionsSequence.deniedLine(for: .health)` → `CopyBank.Permissions.Health.denied`
(`CopyBank.swift:968`), already reachable today through
`RedesignPermissionsBridge.healthOutcome` (`:41-43`) on the onboarding route. Task 4 files
register rows for the two that have none, as **existing-string, new surface** entries, not P-items.

- [ ] **Step 1: red.** Add to the same class:

```swift
    /// FD-108: the gate's Health arm is wired, and its refusal does not start a session.
    /// *** NAMED MUTANT (fd108-decline-starts-anyway) — make the `.connectHealth` case fall
    /// through to `startSession`: dies here. ***
    func testTheHealthArmPresentsTheShippedPermissionsStepAndStartsNothing() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("case .connectHealth: healthGateShown = true; return"),
                      "FD-108, founder verbatim: never start a Fitness session unverifiable")
        XCTAssertTrue(source.contains("PermissionsScreen(state: healthGateState"))
        XCTAssertTrue(source.contains("step: .health"))
    }

    /// No string is minted (ruling S-3). The gate's denial line is the settled one, reached
    /// through the same function the onboarding route uses.
    /// *** NAMED MUTANT (fd108-mints-a-denial-line) — replace the call with a literal: dies here. ***
    func testTheHealthGateMintsNoString() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("PermissionsSequence.deniedLine(for: .health)"))
        // The screen supplies every other word. Nothing on this gate is spelled out here.
        XCTAssertFalse(source.contains("\"Connect Apple Health\""))
        XCTAssertFalse(source.contains("\"Not now\""))
    }

    /// The outcome mapping is the shipped pure one, not a second opinion about what a silent
    /// `requestAuthorization` means (audit P0-4's exact shape).
    /// *** NAMED MUTANT (fd108-trusts-the-request) — treat the request's return as a grant:
    /// dies here. ***
    func testTheGateReadsTheServicesOwnFactThroughTheShippedMapping() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("RedesignPermissionsBridge.healthOutcome(isAuthorized:"))
    }

    /// The absent-verdict direction, stated as a test because it is the one judgement call in
    /// this plan and the obvious "fix" is to invert it.
    /// *** NAMED MUTANT (fd108-absent-verdict-optimistic) — `probed ?? true`: dies here. ***
    func testAnAbsentHealthVerdictGatesRatherThanStarts() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/SessionSetupView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("return probed ?? healthKitService.hasVerifiedReadAccess"),
                      "absent means unproven; SessionService.swift:1757 can never settle a debt without proof")
    }

    /// A1: the cover must actually receive the service, or `@EnvironmentObject` traps at runtime.
    /// *** NAMED MUTANT (fd108-env-not-injected) — drop either injection: dies here. ***
    func testTheSetupCoverInjectsTheHealthServiceOnBothArms() throws {
        let source = try String(contentsOf: Self.repoRoot
            .appendingPathComponent("Tithe/Screens/Home/HomeView.swift"), encoding: .utf8)
        let cover = try XCTUnwrap(source.range(of: "var setupCover: some View {"))
        let body = String(source[cover.lowerBound...].prefix(1400))
        XCTAssertEqual(body.components(separatedBy: ".environmentObject(healthKit)").count - 1, 2,
                       "both the redesign arm and the shipped arm mount SessionSetupView")
    }
```

- [ ] **Step 2: run red.** Record five failures.
- [ ] **Step 3: inject the service.** `HomeView.swift`, `setupCover` (`:1734-1757`): add
  `.environmentObject(healthKit)` to **both** arms, beside the four that are already there
  (`healthKit` is the view's own `@ObservedObject`, `:114`). **Inside the existing arms — no new
  flag site.** Do not rely on inheritance from `TitheApp.swift:597`: that injection sits inside one
  branch of a root `if`, and a missing `@EnvironmentObject` is a hard trap, not a fallback.
- [ ] **Step 4: declare it and add the gate.** `SessionSetupView.swift`:
  - beside the five existing `@EnvironmentObject`s (`:38-42`):
    `@EnvironmentObject var healthKitService: HealthKitService`
  - the two `@State`s, beside `showPicker` (`:70`):

```swift
    /// FD-108. The shipped Health permission step, reached from the start gate instead of from
    /// onboarding. `PermissionsScreenState` is not `Identifiable`, so presentation is a Bool and
    /// the state is its own value — the same shape `authPrompt`'s alert uses one level up.
    @State private var healthGateShown = false
    @State private var healthGateState = PermissionsScreenState(step: .health, includesHealth: true)
```

  - the verdict read, `healthReadsVerified`, exactly as written in Task 1 Step 3 (it compiles now);
  - the `healthVerified:` argument in `beginSession`'s dispatch becomes `healthReadsVerified`, and
    the `.connectHealth` case becomes `case .connectHealth: healthGateShown = true; return`;
  - one cover, beside `.familyActivityPicker` (`:291`):

```swift
        // FD-108, the whole of the fix's surface. NOT a new screen: this is the shipped
        // onboarding Health step (`PermissionsScreen`, `step: .health`), reached from the one
        // place every manual session passes through. Four doors write `.wellbeing` outside
        // onboarding (kill-switch proposal `:50-75`) and none of them asked; asking here catches
        // all four, plus the member who tapped "Not now" in onboarding and was never asked again.
        // Every string is that screen's own, including the D8-corrected disclosure.
        .fullScreenCover(isPresented: $healthGateShown) {
            PermissionsScreen(
                state: healthGateState,
                primaryAction: { Task { await requestHealthThenStart() } },
                // "Not now" / "Later" / Back all mean the same thing here and none of them
                // starts a session: the member returns to the terms screen, where the path pill
                // is one tap from Future or Philanthropy — which is what the denial line says.
                secondaryAction: { healthGateShown = false },
                backAction: { healthGateShown = false }
            )
        }
```

  - and the one async action:

```swift
    /// One request, then the SERVICE'S OWN FACT — never the request's return value.
    /// `HKHealthStore.requestAuthorization` does not throw on a READ denial (Apple hides read
    /// status), which is audit P0-4; `HealthKitService.requestAuthorization()` probes with a real
    /// query and writes the verdict through its single write point
    /// (`HealthKitService.swift:214-221, 244-258`), and
    /// `RedesignPermissionsBridge.healthOutcome(isAuthorized:)` is the shipped pure mapping from
    /// that fact to an outcome. No second opinion is formed here.
    ///
    /// On a grant this re-enters `beginSession()` rather than duplicating its body: the gate
    /// re-evaluates and returns `.begin`. One start path, not two.
    @MainActor
    private func requestHealthThenStart() async {
        guard !healthGateState.isRequesting else { return }
        healthGateState.isRequesting = true
        await healthKitService.requestAuthorization()
        healthGateState.isRequesting = false
        switch RedesignPermissionsBridge.healthOutcome(isAuthorized: healthKitService.isAuthorized) {
        case .granted:
            healthGateState.deniedLine = nil
            healthGateShown = false
            beginSession()
        case .denied(let line):
            // The shipped inline denial (plan 1b): the line replaces the footnote, the CTA stays
            // live for a re-request, and "Not now" is the way out. A re-tap is a no-op once iOS
            // holds a decision — the same true-on-device behaviour the onboarding step has, not
            // a new one introduced here.
            healthGateState.deniedLine = line
        }
    }
```

- [ ] **Step 5: green.** Re-run. 15 tests, class executed 15.
- [ ] **Step 6: mutants.** The five named above, each reverted.
- [ ] **Step 7: capture the two states.** The gate is unreachable on a simulator through the live
  route (`#if DEBUG` verifies Health unconditionally, `HealthKitService.swift:224-235`), so capture
  the two states through the **existing** DEBUG permissions seed instead —
  `-titheSeedPermissions health` and `-titheSeedPermissions health -titheSeedPermissionsDenied`
  (`RedesignPermissionsFlow.swift:36-41`) — and `cmp` against the recorded `permissionsHealth` /
  `permissionsDenied` baselines. **This proves the two frames the founder will see are the
  reference frames, without a new reference PNG.** Record the residuals against their recorded
  values (`permissionsHealth` 2.98%, parked under ruling Q7; `permissionsDenied` 2.18%).
- [ ] **Step 8: founder before/after.** Labelled: `fd108-before-fitness-start-no-ask.png` (the
  terms screen going straight to an active session on Fitness), `fd108-after-health-gate.png`,
  `fd108-after-health-denied.png`. **Land only after the founder has seen them.**
- [ ] **Commit** `fix(setup): a Fitness session asks for Health before it starts, and a decline starts nothing (FD-108)`.

---

## Task 4 — gates, registers, and the hardware walk (no Swift source)

**Owner:** implementer. No worktree. **No `Tithe/` file is edited in this task.**

- [ ] **Full suite, erased lane sim.**

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcrun simctl erase 21BBED78-8619-4DEC-863D-BC0822AC0764
xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 2>&1 | tail -40
```

  Expected **2597 + 8 (Task 1) + 2 (Task 2) + 5 (Task 3) = 2612 executed**, 4 skipped, 0 failed.
  **State the arithmetic in the commit.** Raise the floor in its own
  `chore(gate): iOS floor 2597 → 2612 (start gate, Health gate; measured)` commit
  (`scripts/ship-check.sh`, appended to `scripts/ship-check-history.md`).
- [ ] **Ship check** on an erased default `iPhone 17`, script defaults. PASS or stop.
- [ ] **Flag-site count, corrected in the open.** Record in the report and in `STATUS.md`: the
  measured count is **34 (TitheApp 9 / HomeView 21 / SessionSetupView 3 /
  CommitFlowSessionScreens 1)**, unchanged by this plan; the "32 (8/21/3)" carried in recent
  briefs and in `RedesignFlagPinTests.swift:8`'s doc comment is **stale by two** and is corrected
  there as a dated comment edit (no assertion changes — the pin never asserted a count).
- [ ] **Copy register.** Add three rows to
  `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`, all **existing strings at a
  new surface**, none a P-item:
  1. `Fitness stays unavailable as a redirect. Future and Philanthropy still work.` —
     `Tithe/Utilities/CopyBank.swift:968`, constant `CopyBank.Permissions.Health.denied`,
     shipped counterpart `Tithe/Screens/PermissionsSequenceView.swift:114-126`, status `final`,
     note: reached from the start gate as of this plan; already live on the onboarding route via
     `RedesignPermissionsBridge.healthOutcome`.
  2. `Not now` — `Tithe/Screens/Redesign/PermissionsScreen.swift:867`, `Copy.step3Secondary`,
     status `final`.
  3. `Select apps` — `Tithe/Screens/SessionSetupPeripherals.swift:128`, no constant, status
     `audit` with the note *"bare literal, no register row; found 2026-09-20 (Gap Audit C3), not
     changed by this plan"*. **Do not rewrite it.**
- [ ] **`QA-RUNSHEET-BUILD29.md`, Leg I** (`:242`) — append, at the end of the leg's Steps:

  > **NN. Fitness, from a cold path change (FD-103 + FD-108) — the only walk that can answer this.**
  > HealthKit cannot be exercised on a simulator: `requestAuthorization()` and `probeReadAccess()`
  > both return verified-`true` under `#if DEBUG` (`HealthKitService.swift:224-235`, `:335-336`).
  > These steps run on the phone or they are not run.
  > 1. Settings → Health → Data Access & Devices → Tithe → turn **all four** types **off**
  >    (steps, active energy, exercise minutes, workouts). *This is also the confirmation F-24
  >    asked you for: whether the July grant is still on file.*
  > 2. Home → "Start reclaiming". Terms screen, **no apps selected**. Tap **"Start reclaiming"**.
  >    **Success: the app picker opens.** (Before this plan: nothing happened and the button was
  >    grey — FD-103.) Pick one harmless app — never Messages or Phone.
  > 3. Tap the path pill → choose **Fitness** → confirm. Back on the terms screen, tap
  >    **"Start reclaiming"**. **Success: the Health step appears** — "Earn the unlock through
  >    movement." / "Connect Apple Health" — and **no session has started**. (Before this plan:
  >    the session started and measured nothing — FD-108.)
  > 4. Tap **"Not now"**. **Success: you are back on the terms screen and no session is running.**
  > 5. Tap "Start reclaiming" again, then **"Connect Apple Health"**, and **deny** at the system
  >    sheet (or, if iOS does not re-present it, expect the denial directly). **Success: the red
  >    inline notice reads "Fitness stays unavailable as a redirect. Future and Philanthropy still
  >    work."** and no session starts.
  > 6. Grant the four types in iOS Settings, return, "Start reclaiming" → "Connect Apple Health".
  >    **Success: the cover closes and the session starts.** Let it run two minutes, walk, then end
  >    early and check the exit screen states a **real, non-zero** figure. A zero here means the
  >    read is still not landing — write down the exact figure.
  > 7. **Not covered by this walk, and say so if you hit it:** a *scheduled* Fitness block still
  >    adopts a session with no Health ask (Gap Audit C1). See Decision 3.

- [ ] **`FOUNDER-OPEN-DECISIONS.md`** — FD-103 and FD-108 gain a dated closing sentence naming the
  commits and the option taken; neither row is deleted. **FD-104 gains one sentence**: the terms
  screen it will redesign now has a live CTA and a Health gate at `beginSession`, both of which the
  redesign inherits or replaces deliberately.
- [ ] **`QA-FINDINGS-BUILD29.md`** — F-18 and F-23 marked *fixed-on-simulator, not yet walked on
  hardware*, pointing at the new Leg I steps. F-18's "Workaround on the device now" paragraph
  (`:177`) is struck with a dated line, because it no longer describes the app.
- [ ] **`STATUS.md`** — edited in place, never a new doc.
- [ ] **`.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T** — one addendum line recording that item
  (2) of the 2026-09-19 work order is done and what it cost in strings (none).
- [ ] **Commit** `docs: FD-103 and FD-108 closed — registers, Leg I hardware walk, STATUS`.

---

## What is unit-testable, and what is hardware-only

| Testable in the suite, on the lane simulator | Hardware only (founder's phone, Leg I) |
|---|---|
| `startTapAction(…)` over all 16 input combinations, plus the ordering rule (Task 1, 8 tests) | Whether the system Health sheet actually appears for a `notDetermined` member |
| That `beginSession` dispatches on it and does not re-derive it (Task 2) | Whether a *denied* member sees the inline notice rather than a second sheet |
| That both app-picker triggers share one authorization guard (Task 2) | Whether `probeReadAccess()`'s real `HKStatisticsQuery` returns clean after a grant |
| That the Health arm presents `PermissionsScreen` and starts nothing (Task 3) | Whether the exit screen then states a real non-zero figure (F-24's evidence standard) |
| That no string is minted and the denial line is the shipped one (Task 3) | Whether `FamilyActivityPicker` returns a real selection (never on a simulator) |
| That the absent verdict gates rather than starts (Task 3) | Whether a surviving older grant promotes silently on one tap |
| That the setup cover injects the service on both arms (Task 3) | — |
| Byte-identity of every existing fixture capture (Tasks 2, 3) | — |

**Why the split is where it is:** `HealthKitService.requestAuthorization()` and `probeReadAccess()`
are `#if DEBUG`-stubbed to an unconditional verified-`true` (`HealthKitService.swift:224-235`,
`:335-336`), and the test target builds DEBUG. So the I/O is unreachable from a test **by
construction**, and every pin in this plan is placed on the *decision* or on the *call site* —
which is exactly the seam `HealthKitService.healthReadsAreVerified(probeError:)` was hoisted out of
`#if DEBUG` to create (`:196-198`, its own doc comment says so).

---

## Decisions this plan needs from the founder

**Decision 1 — FD-103: which option.**
**Recommendation: (a)** — the CTA stays enabled and a tap with no apps opens the app picker. **No
string.** Evidence: the same function already answers a missing Screen Time grant with an act
rather than a grey button (`SessionSetupView.swift:766-777` → the alert `:305-334`), so (a) is the
screen's own precedent, not a new pattern; option (b) has no existing `final` string to draw
(`"Select apps"` is a bare literal with no register row, C3), so (b) collapses into (c); (c) mints
a member-facing string inside a design freeze to explain a control that, under (a), no longer needs
explaining. **Blocks:** Task 2, therefore Tasks 3 and 4.

**Decision 2 — a P-item string, only if (c).** Held in reserve; **not recommended**. If the founder
wants a reason line rather than an act, two wordings, house voice, three-question test applied
(each answers *"does this tell me what my current state is"*):
- **P-51a:** `Choose what to shield first.`
- **P-51b:** `Nothing is shielded yet.`
Both are sentence case, no em dash, no exclamation, no banned vocabulary; both would be drawn as a
`TitheType.fineprint14` / `TitheDark.ink62` line directly above the pinned CTA. **Neither is
written into any task.** **Blocks:** nothing, unless Decision 1 chooses (c).

**Decision 3 — a scheduled Fitness block still starts unverifiable (Gap Audit A9, C1). Founder
proposal against a read-only file.**
The UI choke point cannot reach it: `ScheduleService.ingest` adopts a block by calling
`sessionService.startSession(…, source: .scheduled)` with no UI (`TitheApp.swift:252-260`), and
that closure is deliberately one statement — *"TitheApp adds no gate of its own; a second gate here
would be a copy of that judgement that could drift from it"* (`:243-245`). Closing it properly
means the refusal lives in `SessionService.canStartSession` / `startSession` — **a READ-ONLY
money/engine file, so it is not built here.**

> **Proposal, staged not built** (`.planning/proposals/`, to be written on the founder's word):
> `startSession` refuses when the member's standing method is `.wellbeing` and
> `AppGroup.Keys.healthReadsVerified` is not `true`, returning `false` the same way its existing
> refusals do, and Home's already-shipped refused-start notice (fix plan A, row A-refusal) carries
> the reason. Nothing new is drawn and no string is minted; the notice and its renderer exist.
> **Cost if not done:** a member on Fitness with a scheduled block keeps the FD-108 trap on that
> one route — the session runs, the tick reads nothing (`SessionService.swift:1805`), and any debt
> it produces can only lapse, never settle (`:1757`).

**Recommendation: convert it after submission**, not before — the manual route is where the founder
hit this and is the overwhelming majority of starts, and a money/engine change inside a nine-day
freeze window is the wrong trade. **Blocks:** nothing in this plan. **Leaves open:** the scheduled
route, which Leg I step NN.7 tells the founder to report if hit.

**Decision 4 — the flag-site count of record.** The measured number is **34 (9/21/3/1)**, not the
32 carried in the briefs. Task 4 corrects the doc comment and `STATUS.md`. **Recommendation:**
accept 34 as the number of record. **Blocks:** nothing; recorded so a future "the count changed"
is a real signal.
