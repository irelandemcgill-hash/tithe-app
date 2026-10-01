import SwiftUI
import SwiftData
import FamilyControls

// MARK: - SessionSetupView ("Set the terms" — core-loop rebuild, SetTermsADark)
//
// Task 6 of the core-loop rebuild (spec §4.1, `.planning/specs/2026-08-29-
// core-loop-rebuild-design.md`). The BODY is rebuilt pixel-faithful to the
// SetTermsADark prototype — flat dark ground, path pill header, a stake
// slider hero, a scrollable "terms" list, a pinned CTA over a bottom fade —
// but every service call, state binding, method-awareness branch, calendar
// integration, and app-selection wiring from the old pearl-cover layout is
// KEPT: `sessionService.startSession`, `FamilyActivityPicker`, the App Group
// blocked-apps round-trip, `SessionPreferencesStore`, the Screen Time
// authorization alert chain, and `RedirectRecommendationEngine`'s inline
// suggestion card all survive unchanged in substance, only restyled onto the
// new dark tokens (`TitheDark`/`TitheType`, CL-2).
//
// New this task: a draggable stake slider (`StakeSliderModel`, CL-9 — $10
// floor/$200 cap/exp 2.2) replaces onboarding's fixed per-session dollar
// amount with a per-session adjustable one (mirrors `Screen9_Amount`'s own
// read-on-appear/write-on-continue convention against
// `onboardingState.titheAmount`); the fitness path gets the equivalent
// per-unit slider behind a 4-up Steps/Calories/Minutes/Workouts row, writing
// through the same `OnboardingStore` benchmarks `CompoundFitnessGoal.
// fromOnboarding()` already reads. The calendar suggestion card reads the
// LIVE `AppGroup.Keys.calendarPendingEvent` value `CalendarService.ingest`
// already populates — never a mock event.
//
// CONTROLLER RULING A: `onContinue` is an injectable closure defaulting to
// the original start action (save duration, start the session, dismiss).
// HomeView keeps presenting this view directly via `fullScreenCover`; a
// future SetupFlowView (Task 7) injects step-advance instead of replacing
// this default.

struct SessionSetupView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var calendarService: CalendarService
    @EnvironmentObject var healthKitService: HealthKitService
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext

    /// CONTROLLER RULING A — defaults to nil, which means "run the original
    /// start action" (see `beginSession()`). Task 7's SetupFlowView injects a
    /// step-advance closure here instead of changing this view's default.
    var onContinue: (() -> Void)?

    /// F-20 / FD-107 — the Fitness goal the member just set on this screen, handed
    /// to whoever presents the next step. Defaults to nil, which means "nobody is
    /// listening": the shipped route starts the session from `beginSession` itself
    /// and never draws a review, so its behaviour is unchanged.
    var onGoalChosen: ((FitnessGoalType, Double) -> Void)?

    /// Step 3, Task 7: draw the board's S1 (`SetupTermsScreen`) over this screen's own state and
    /// actions. Only the redesign setup flow passes true (`RedesignSetupFlow`), so the shipped
    /// route draws exactly what it drew. The board layout also keeps the member's last app
    /// selection between hours (Q2, `AppGroup.Keys.setupLastAppSelection`).
    var boardLayout: Bool = false
    /// Home's cached destination names, for the board's "To %@" line and P-118, through
    /// `DestinationNaming.destination` (the same names S3 and S5 state).
    var linkedAccountName: String? = nil
    var memberDestinationName: String? = nil
    /// DEBUG capture seed: the picker's tokens cannot be seeded, so the count is.
    var shieldedCountOverride: Int? = nil

    // MARK: - Local State

    // NOTE on access: several properties below that would otherwise be
    // `private` are left at the default `internal` level instead — this
    // screen's peripheral sections (calendar suggestion, redirect
    // recommendation card, duration wheel sheet, etc.) live in
    // `SessionSetupPeripherals.swift` as an `extension SessionSetupView`
    // (file-size discipline, coding-style "<800 lines"), and Swift's
    // `private`/`fileprivate` both stop at the file boundary even for
    // extensions of the same type. `internal` is still app-module-only, not
    // a public API — this is a file-split concession, not a widened surface.

    @State var durationMinutes: Int = 25
    @State var activitySelection = FamilyActivitySelection()
    /// A2 fix round, item 1: the selection `loadStateOnAppear` restored. Its echo through
    /// `onChange(of: activitySelection)` is not a choice, so it writes nothing; opening S1 and
    /// closing it with the X leaves `blockedAppsData` (read by calendar auto-starts, the watch,
    /// schedules and the DeviceActivity extension) exactly as it was.
    @State private var restoredSelection: FamilyActivitySelection?
    @State var showPicker: Bool = false
    /// FD-108. The shipped Health permission step, reached from the start gate instead of from
    /// onboarding. `PermissionsScreenState` is not `Identifiable`, so presentation is a Bool and
    /// the state is its own value — the same shape `authPrompt`'s alert uses one level up.
    @State private var healthGateShown = false
    @State private var healthGateState = PermissionsScreenState(step: .health, includesHealth: true)
    /// G1/G2 (fix round 3). `dismissHealthGate()` increments this on every dismiss; the request
    /// function captures it at entry and checks it again after the `await` — a request that is
    /// no longer current (the member backed out, possibly followed by a second request) touches
    /// no state at all. Replaces the Bool `shouldProceedAfterGrant` took (fix round 2), which
    /// only guarded `.granted` (G1: an orphaned `.denied` still wrote a line the member never
    /// saw) and could not tell "dismissed" apart from "dismissed, then re-opened and re-tapped"
    /// (G2: a reset `isRequesting` let a second request start while the first was still in
    /// flight; the first's late `.granted` then committed from under the member once
    /// `healthGateShown` was `true` again for the second attempt).
    @State private var healthGateEpoch = 0
    @State var showWheelSheet: Bool = false
    @State var pickerHours: Int = 0
    @State var pickerMinutes: Int = 25
    /// The permission prompt currently on screen, or nil for none. Replaces a
    /// `Bool` so that explain → failed is a change of identity, not a re-arm.
    @State private var authPrompt: AuthPromptPresentation? = nil

    // F-16 (build-29 device pass): whether the path chooser the header pill opens is on
    // screen. Behind the flag with the pill itself, so Release compiles neither the state
    // nor the cover and its header is byte-for-byte the one it shipped with.
    #if REDESIGN_ENABLED
    @State private var showPathChooser: Bool = false
    #else
    #endif
    /// The board layout's door onto S2 (Q4): its destination line. Unconditional because the board
    /// layout compiles on both routes (only the redesign flow draws it).
    @State private var boardPathChooserShown: Bool = false

    // Redirect recommendation card — computed once on appear, nil = no card.
    @State var recommendation: RedirectRecommendation? = nil
    @State var recommendationApplied: Bool = false

    /// The stake slider's drag position, 0...1 — shared by the money case and
    /// whichever fitness unit is currently selected (`StakeSliderModel`,
    /// spec §2 CL-9). Seeded on appear from the member's stored amount /
    /// fitness benchmark; written back on "Start reclaiming" (`beginSession`)
    /// the same read-on-appear/write-on-continue shape `Screen9_Amount` uses
    /// against `onboardingState.titheAmount`.
    @State private var stakeFraction: Double = 0

    /// Which fitness metric the 4-up row currently has selected — spec §4.1's
    /// unit row. Seeded from `CompoundFitnessGoal.fromOnboarding()`.
    @State private var fitnessUnit: FitnessGoalType = .steps

    /// The live calendar suggestion, read from `AppGroup.Keys.
    /// calendarPendingEvent` (the same value `CalendarService.ingest`
    /// populates for its own event-time-start machinery) — never the
    /// prototype's mock event.
    @State var calendarSuggestion: CalendarEventProxy? = nil
    @State var usedCalendarSuggestion: Bool = false

    /// Mirrors `AppGroup.Keys.calendarSyncEnabled` — the toggle writes
    /// through `CalendarService.enableCalendarSync()`/`disableCalendarSync()`,
    /// never the flag directly (same discipline `CalendarService`'s own doc
    /// comment requires of every call site).
    @State var shieldDuringCalendarEvents: Bool = false

    var hasApps: Bool {
        BlockedApps.hasSomethingToShield(activitySelection)
    }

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
    private var healthReadsVerified: Bool { Self.healthReadsVerified(healthKitService: healthKitService) }

    /// The static form of the property above — fix round 1, C1. The two commit sites
    /// (`RedesignSetupFlow`, `SetupFlowView`) are not `SessionSetupView` itself, so they hold no
    /// `healthKitService`-bearing instance of this type; both read the identical verdict through
    /// this function instead of a second definition.
    static func healthReadsVerified(healthKitService: HealthKitService, defaults: UserDefaults = AppGroup.defaults) -> Bool {
        let probed = defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool
        return probed ?? healthKitService.hasVerifiedReadAccess
    }

    /// FD-108, C1 fix. The same `hasApps` computation, off the durable App Group value directly
    /// — the commit sites hold no live `activitySelection` (that state belongs to THIS view,
    /// already dismissed by the time Review is reached); they read the same value
    /// `loadStateOnAppear()` decodes and `.onChange(of: activitySelection)` persists.
    static func hasPersistedApps(defaults: UserDefaults = AppGroup.defaults) -> Bool {
        guard let data = defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return false }
        return BlockedApps.hasSomethingToShield(saved)
    }

    /// C1 (controller ruling, fix round 1): the whole gate, re-evaluated from durable state
    /// rather than a value captured at the terms-screen tap. `beginSession()`'s own dispatch
    /// reads `isFitness` and `hasApps` from THIS view's live state at the one moment it can — the
    /// terms screen — but the method is chosen on the NEXT screen (`CommitPathsScreen` /
    /// `CommitPathsView`), so a Future member who passes the terms gate as Future and then picks
    /// Fitness reaches Review with a Health precondition nobody has asked. Screen Time and apps
    /// cannot regress between the terms gate and Review (neither screen offers a way to revoke or
    /// clear either), so re-reading them here is for correctness of definition, not because
    /// either is expected to differ; the method is the one input this gate must re-read live.
    static func startTapActionFromPersistedState(focusAuthService: FocusAuthorizationService,
                                                  onboardingState: OnboardingState,
                                                  healthKitService: HealthKitService,
                                                  defaults: UserDefaults = AppGroup.defaults) -> StartTapAction {
        startTapAction(
            screenTimeAuthorized: focusAuthService.isAuthorized,
            hasApps: hasPersistedApps(defaults: defaults),
            isFitness: onboardingState.selectedMethod == .wellbeing,
            healthVerified: healthReadsVerified(healthKitService: healthKitService, defaults: defaults),
            isSimulator: isSimulator
        )
    }

    /// F2 (fix round 2) / G1, G2 (fix round 3, Critical). `PermissionsScreen`'s back glyph and
    /// chrome "Later" are not `.disabled(state.isRequesting)` (`PermissionsScreen.swift:353,375`)
    /// — only the primary and bottom secondary controls are — so a member can tap Connect, then
    /// back out mid-request. The unstructured `Task` driving `requestAuthorization()` keeps
    /// running after the member backs out; without this check, the three call sites below would
    /// otherwise act on a request the member already walked away from — in EITHER outcome
    /// (G1: an orphaned `.denied` wrote a line the member never saw; G2: resetting
    /// `isRequesting` on dismiss let a second request start while the first was still in flight,
    /// and the first's late `.granted` then committed once the cover was showing again for the
    /// second attempt). Pure and static so the decision is testable without standing up a view:
    /// `captured` is the epoch read when the request started, `current` is the epoch read again
    /// after the `await` — equal means nothing dismissed this gate in between.
    static func requestIsCurrent(captured: Int, current: Int) -> Bool { captured == current }

    // MARK: - Method-awareness (kept from the old cover; restyled below)

    private var isFitness: Bool { onboardingState.selectedMethod == .wellbeing }

    /// The short redirect label ("Future" / "Fitness" / "Philanthropy") —
    /// the same source `HomeDestinationsSection` uses, so this pill can never
    /// drift from that surface's naming.
    private var pathShortLabel: String {
        CopyBank.Redesign.Onboarding.redirectLabel(for: onboardingState.selectedMethod ?? .future)
    }

    /// The path pill's second line — the member's ACTUAL linked account /
    /// chosen charity / fitness target, never the prototype's mock strings
    /// ("Chase savings 4021", "Red Cross") per spec §8.
    private var pathDestination: String {
        switch onboardingState.selectedMethod ?? .future {
        case .future:
            return onboardingState.linkedDestinationAccount?.displayName
                ?? onboardingState.destinationType.accountLabel
        case .cause:
            return onboardingState.selectedCharity?.name ?? "your chosen cause"
        case .wellbeing:
            return "Apple Health"
        }
    }

    /// The pill's own group: the path name and the node's quiet chevron (gap 7px, 13x13).
    /// Static, and taking its label, so the tap-target pin can measure the real row without
    /// standing the whole screen up.
    static func pathPillRow(label: String) -> some View {
        HStack(spacing: 7) {
            Text(label.uppercased())
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink)
            Image(systemName: "chevron.down")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(TitheDark.ink)
                .accessibilityHidden(true)
        }
    }

    /// F-16, the second half of what the founder hit on hardware: the drawn pill row measures
    /// 13.33pt (`RedesignSessionLoopFlowPinTests` prints the measurement), and the exit
    /// control's 44pt frame sits DIRECTLY above it — the header `VStack` has `spacing: 0` — so
    /// the tap target cannot be grown upward without taking points away from Close. It grows
    /// downward by this much instead: 13.33 + 32 = 45.33pt. 32 rather than the exact 30.67
    /// floor so that a nudge in the glyph metrics cannot put the target back under 44.
    ///
    /// The growth is REAL padding, not a `contentShape` drawn outside the frame: SwiftUI clips
    /// hit testing to the layout frame, so `padding(g) -> contentShape -> padding(-g)` — the
    /// usual trick — gives back the hit area along with the layout (measured on the simulator,
    /// 2026-09-18: a tap 34pt below the pill did nothing). The row therefore genuinely grows,
    /// and nothing moves because the SAME padding is added to the destination line beside it
    /// (equal padding on both preserves the row's centring exactly) and taken straight back
    /// off the hero's top inset below it.
    static let pathPillHitGrowth: CGFloat = 32

    /// The member's live destination, the right half of the pill row.
    private var pathDestinationLine: some View {
        Text(pathDestination)
            .font(TitheType.fineprint14)
            .foregroundColor(TitheDark.ink62)
            .lineLimit(1)
    }

    // MARK: - Stake slider (CL-9)

    private func sliderModel(for unit: FitnessGoalType) -> StakeSliderModel {
        switch unit {
        case .steps:
            return StakeSliderModel(min: Double(FitnessGoalPolicy.stepsFloor), max: Double(FitnessGoalPolicy.stepsCap), exponent: 2.2)
        case .activeCalories:
            return StakeSliderModel(min: Double(FitnessGoalPolicy.caloriesFloor), max: Double(FitnessGoalPolicy.caloriesCap), exponent: 2.2)
        case .exerciseMinutes:
            return StakeSliderModel(min: Double(FitnessGoalPolicy.minutesFloor), max: Double(FitnessGoalPolicy.minutesCap), exponent: 2.2)
        case .specificWorkout:
            return StakeSliderModel(min: Double(FitnessGoalPolicy.workoutsFloor), max: Double(FitnessGoalPolicy.workoutsCap), exponent: 2.2)
        }
    }

    private var activeSliderModel: StakeSliderModel {
        isFitness ? sliderModel(for: fitnessUnit) : StakeSliderModel()
    }

    private var activeValue: Double {
        activeSliderModel.value(forFraction: stakeFraction)
    }

    private func fitnessUnitNoun(_ unit: FitnessGoalType) -> String {
        switch unit {
        case .steps: return "steps"
        case .activeCalories: return "calories"
        case .exerciseMinutes: return "active minutes"
        case .specificWorkout: return "workouts"
        }
    }

    private func currentFitnessTarget(for unit: FitnessGoalType) -> Double {
        let store = OnboardingStore()
        switch unit {
        case .steps: return Double(store.loadStepsBenchmark() ?? FitnessGoalPolicy.stepsFloor)
        case .activeCalories: return Double(store.loadCaloriesBenchmark() ?? FitnessGoalPolicy.caloriesFloor)
        case .exerciseMinutes: return Double(store.loadActiveMinutesBenchmark() ?? FitnessGoalPolicy.minutesFloor)
        case .specificWorkout: return Double(store.loadWorkoutsBenchmark() ?? FitnessGoalPolicy.workoutsFloor)
        }
    }

    private func initialStakeFraction() -> Double {
        if isFitness {
            return sliderModel(for: fitnessUnit).fraction(forValue: currentFitnessTarget(for: fitnessUnit))
        }
        return StakeSliderModel().fraction(forValue: onboardingState.titheAmount)
    }

    // MARK: - Body

    var body: some View {
        termsLayout
        .showThirds()
        .fullScreenCover(isPresented: $boardPathChooserShown) {
            CommitPathsScreen(
                selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future),
                destinations: RedesignSetupFlow.pathDestinations(
                    onboardingState: onboardingState,
                    chosenGoal: isFitness ? (type: fitnessUnit, target: activeValue) : nil,
                    linkedAccountName: linkedAccountName,
                    memberName: memberDestinationName
                ),
                backAction: { boardPathChooserShown = false },
                pickAction: { path in
                    applyPathPick(path)
                    boardPathChooserShown = false
                }
            )
            .titheTypeCeiling()
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $activitySelection)
        // FD-108, the whole of the fix's surface. NOT a new screen: this is the shipped
        // onboarding Health step (`PermissionsScreen`, `step: .health`), reached from the one
        // place every manual session passes through. Four doors write `.wellbeing` outside
        // onboarding (kill-switch proposal `:50-75`) and none of them asked; asking here catches
        // all four, plus the member who declined this same step in onboarding and was never
        // asked again. Every string is that screen's own, including the D8-corrected disclosure.
        .fullScreenCover(isPresented: $healthGateShown) {
            PermissionsScreen(state: healthGateState,
                primaryAction: { Task { await requestHealthThenStart() } },
                // The secondary control and the back action mean the same thing here and none of
                // them starts a session: the member returns to the terms screen. I4 correction
                // (fix round 1): under REDESIGN_ENABLED the path pill there is one tap from
                // Future or Philanthropy, which is what the denial line says — but on the
                // shipped (#else) arm that pill is not interactive from this screen (`:472-476`
                // vs `:526-529`), so a Fitness member who declines here cannot switch path
                // without leaving this modal. They can still change duration and re-request
                // Health, or close the screen (the header X, `closeSetup()`) back to Home. No UI
                // is added for this; it is stated in the fix-round report.
                secondaryAction: { dismissHealthGate() },
                backAction: { dismissHealthGate() },
                // Step 3, Task 8: the board layout's gate draws S1h; the shipped route is unchanged.
                sessionVariant: boardLayout
            )
            .titheTypeCeiling()
        }
        .sheet(isPresented: $showWheelSheet) { durationWheelSheet.titheTypeCeiling() }
        .onChange(of: activitySelection) { _, newSelection in
            // A2 fix round, item 1: the restore's own echo persists nothing.
            if Self.isRestoreEcho(newSelection, restored: restoredSelection) {
                restoredSelection = nil
                return
            }
            restoredSelection = nil
            persistSelection(newSelection)
        }
        .onAppear(perform: loadStateOnAppear)
        // The alert used to fire and forget: tapping Enable Access dismissed it,
        // the request threw, and nothing observed the result. It now carries
        // the reason and the next step that matches the cause. Driven by one
        // optional value rather than a Bool (`LedgerView.fulfillTarget` idiom)
        // so the explain → failed transition is a NEW alert rather than a
        // second `true` written onto a Bool that is still animating dismissal.
        .alert(
            "Screen Time Access Required",
            isPresented: Binding(
                get: { authPrompt != nil },
                set: { isPresented in if !isPresented { authPrompt = nil } }
            ),
            presenting: authPrompt
        ) { presentation in
            Button(CopyBank.ScreenTimeGate.enableCTA) {
                Task {
                    await focusAuthService.requestAuthorization()
                    authPrompt = FocusAuthorizationPrompt.next(
                        isAuthorized: focusAuthService.isAuthorized,
                        lastFailure: focusAuthService.lastFailure
                    ).map(AuthPromptPresentation.init)
                }
            }
            if case .failed = presentation.prompt {
                // Lands on Tithe's own Settings page — iOS exposes no public
                // deep link to Screen Time / Content & Privacy Restrictions.
                Button(CopyBank.ScreenTimeGate.openSettingsCTA) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { presentation in
            Text(CopyBank.ScreenTimeFailure.alertMessage(for: presentation.prompt))
        }
    }

    /// Step 3, Task 7: the board's S1 when `boardLayout`, else the shipped layout, unchanged. Both
    /// sit under the same modifiers (the picker, the Health gate, the length sheet, the alert).
    @ViewBuilder
    private var termsLayout: some View {
        if boardLayout {
            SetupTermsScreen(
                content: boardContent,
                stakeFraction: $stakeFraction,
                appTokens: Array(activitySelection.applicationTokens),
                closeAction: { closeSetup() },
                destinationAction: { boardPathChooserShown = true },
                endsAction: { openLengthEditor() },
                appsAction: { presentAppPicker() },
                startAction: { beginSession() }
            )
        } else {
            shippedLayout
        }
    }

    private var shippedLayout: some View {
        ZStack(alignment: .bottom) {
            TitheDark.ground.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBlock
                // Section order (spec §4.1 / SetTermsADark node, fix wave
                // 2026-08-30): hero -> "Time to reclaim" -> calendar
                // suggestion -> "Shielded" (apps row + the calendar-shield
                // toggle INSIDE it) -> "Recurring" -> consequence line -> CTA.
                // The previous build sandwiched the consequence line and the
                // toggle BETWEEN "Time to reclaim" and "Shielded", which is
                // what the founder-gate screenshots flagged (F2c).
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        timeToReclaimSection
                        if let recommendation {
                            recommendationCard(recommendation)
                                .padding(.top, 18)
                                .transition(.opacity)
                        }
                        calendarSuggestionBlock
                        shieldedSection
                        recurringSection
                        consequenceLine
                        // Clearance so the last row isn't hidden under the
                        // pinned CTA + its fade.
                        Color.clear.frame(height: 116)
                    }
                    .padding(.horizontal, 24)
                }
            }

            bottomCTAOverlay
        }
    }

    /// The selection this screen opens on: the live one (`blockedAppsData`), else, on the board
    /// layout, the member's last choice (Q2, `setupLastAppSelection`), which the end of an hour does
    /// not clear. Restoring it only fills `activitySelection`; `blockedAppsData` is written when the
    /// member starts (`beginSession`) or picks apps, never by opening S1 (A2 fix round, item 1).
    /// `SessionService.clearActiveSession` is not touched.
    /// A change that only repeats what `loadStateOnAppear` restored (A2 fix round, item 1).
    static func isRestoreEcho(_ selection: FamilyActivitySelection, restored: FamilyActivitySelection?) -> Bool {
        restored == selection
    }

    /// Writes the member's choice where the start reads it (`blockedAppsData`) and, on the board
    /// layout, under Q2's last-choice key. Called for a real picker change and at `beginSession`,
    /// never for a restore (A2 fix round, item 1).
    private func persistSelection(_ selection: FamilyActivitySelection) {
        Self.persist(selection, keepsLastSelection: boardLayout)
    }

    /// The ONE writer of the setup's selection (step 3 final fix wave): `blockedAppsData`, and, on
    /// the board layout, the member's last choice under its own key, which the end of an hour does
    /// not clear (Q2, Task 7). `selectionData(keepsLastSelection:)` below is its reader; S1 here and
    /// the review's picker (`RedesignSetupFlow`) both write through it.
    static func persist(_ selection: FamilyActivitySelection, keepsLastSelection: Bool,
                        defaults: UserDefaults = AppGroup.defaults) {
        guard let encoded = try? JSONEncoder().encode(selection) else { return }
        defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
        if keepsLastSelection { defaults.set(encoded, forKey: AppGroup.Keys.setupLastAppSelection) }
    }

    static func selectionData(keepsLastSelection: Bool, defaults: UserDefaults = AppGroup.defaults) -> Data? {
        if let live = defaults.data(forKey: AppGroup.Keys.blockedAppsData) { return live }
        return keepsLastSelection ? defaults.data(forKey: AppGroup.Keys.setupLastAppSelection) : nil
    }

    // MARK: - The board layout's content (step 3, Task 7)

    /// Every string `SetupTermsScreen` draws, from this screen's own state.
    private var boardContent: SetupTermsScreen.Content {
        let method = onboardingState.selectedMethod
        let destination = isFitness
            ? RedesignSessionLoopMapping.Copy.fitnessDestinationFallback
            : DestinationNaming.destination(method: method, causeName: onboardingState.selectedCharity?.name,
                                            linkedAccountName: linkedAccountName, memberName: memberDestinationName)
        return SetupTermsScreen.Content(
            destinationLine: RedesignSessionLoopMapping.setupDestinationLine(destination),
            heroValue: heroBigValueText,
            heroUnit: isFitness ? fitnessUnitNoun(fitnessUnit) : nil,
            heroCaption: CopyBank.SetTerms.heroBodyLine,
            showsSlider: !isFitness,
            rangeLow: CopyBank.SetTerms.rangeLowMoney,
            rangeHigh: CopyBank.SetTerms.rangeHighMoney,
            timeEyebrow: CopyBank.SetTerms.timeToReclaimEyebrow,
            startsLabel: CopyBank.SetTerms.startsRowLabel,
            startsValue: RedesignSessionLoopMapping.Copy.setupStartsNow,
            endsLabel: CopyBank.SetTerms.endsRowLabel,
            endsValue: endsTimeText,
            lengthLabel: CopyBank.SetTerms.lengthRowLabel,
            lengthValue: TitheType.fmtDur(durationMinutes * 60),
            shieldedEyebrow: CopyBank.SetTerms.shieldedEyebrow,
            appsLabel: shieldedCountOverride.map(RedesignSessionLoopMapping.shieldedLabel(count:)) ?? shieldedCountText,
            consequence: isFitness
                ? RedesignSessionLoopMapping.setupFitnessConsequence(goalType: fitnessUnit, target: activeValue)
                : RedesignSessionLoopMapping.setupMoneyConsequence(amount: heroBigValueText, destination: destination),
            ctaLabel: CopyBank.SetTerms.ctaLabel
        )
    }

    private func loadStateOnAppear() {
        // The member's saved preference, not the service's last-known value —
        // sessionService.durationMinutes still holds its default (25) until a
        // session actually starts. Setup is the ONLY door into a session, so
        // it owns both reading and (on Begin) saving the preference.
        durationMinutes = SessionPreferencesStore().loadDuration() ?? sessionService.durationMinutes
        if let data = Self.selectionData(keepsLastSelection: boardLayout),
           let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            // Restored, not chosen: marked so the `onChange` echo writes nothing (item 1).
            restoredSelection = saved
            activitySelection = saved
        }
        loadRecommendationIfNeeded()
        seedStakeForCurrentPath()
        shieldDuringCalendarEvents = AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled)
        loadCalendarSuggestionIfNeeded()
        // I3 (fix round 1) / F1 (fix round 2, Critical): a member who granted Health once and
        // revoked it in Settings since carries a stored `true` that `healthReadsVerified` would
        // otherwise ride forever — nothing before this re-probed on anything but the §4.2
        // decision-entry refresh (`SessionService.swift:1142-1144`), which this screen is not.
        // `reverifyReadAccess()` always re-probes when called (it does not itself skip on a
        // stored `true` — only that OTHER call site's caller gates its own call on
        // `probed != true`; reading this one unconditionally is deliberate, since a stale `true`
        // is exactly the case a gate on `probed != true` would miss) and applies whatever it
        // finds through the service's one write point (`HealthKitService.swift:215-221`).
        //
        // F1 CORRECTION: this originally ran only `if isFitness`, keyed to the method AT THIS
        // APPEAR — but C1's whole scenario is a member who is NOT Fitness when the terms screen
        // appears and picks Fitness one screen later, at `.paths`, with no re-appear (the F-16
        // pill changes the method the same way, `:569` above). Gated re-probing therefore missed
        // exactly the route C1 exists to fix: Health granted once, revoked in Settings, terms
        // screen appears as Future (skipped, wrapped in `if isFitness`), member picks Fitness at
        // commit, the gate reads the stale stored `true`. Unconditional now — the probe is
        // harmless off the Fitness path (nothing downstream reads it there) and cheap (one
        // HealthKit query). Best-effort either way: the screen does not block on this, so a
        // member who taps Start before it completes still reads the prior verdict — the same
        // window that existed before this fix, just no longer permanent.
        Task { _ = await healthKitService.reverifyReadAccess() }
    }

    /// Seeds the stake slider onto the CURRENT path's curve — the member's stored unit, and that
    /// unit's benchmark as a fraction of its own floor and cap (money: `StakeSliderModel()`'s
    /// $10-$200). Extracted from `loadStateOnAppear`, which is still its first caller, because
    /// F-16's chooser makes the path changeable WITHOUT a re-appear: dismissing a
    /// `fullScreenCover` does not re-run `onAppear`, and a fraction left over from the other
    /// path's curve reads out as a figure the member never chose.
    private func seedStakeForCurrentPath() {
        if let goal = CompoundFitnessGoal.fromOnboarding() {
            fitnessUnit = goal.primary.type
        }
        stakeFraction = initialStakeFraction()
    }

    /// Ruling S-9's rule, as a function: the stake is re-seeded when the member changed the
    /// curve they are on, and never otherwise — a member who dragged a stake, opened the pill to
    /// look, and picked the path they were already shown as current keeps the figure they chose.
    ///
    /// `displayed` is what the CHOOSER drew as current, not the raw stored method: it opens on
    /// `selectedMethod ?? .future`, so a member who has not chosen yet is shown Future and
    /// picking Future is not a change (fix wave, item 1). Pure and static so the pin can state
    /// the rule over every ordered pair rather than quote the line that implements it; it has no
    /// caller on the shipped route, where the pill is still static.
    static func shouldReSeedStake(from displayed: TitheMethod, to picked: TitheMethod) -> Bool {
        displayed != picked
    }

    /// A pick on the paths chooser, from either of this screen's doors onto it (the redesign path
    /// pill, and since step 3 Task 7 the board layout's destination line, Q4). Extracted so the
    /// two cannot drift.
    ///
    /// Ruling S-9: the re-seed answers a CHANGE of curve, so it runs only on one. Re-picking the
    /// path the member is already on would otherwise throw away a stake they had dragged and not
    /// yet committed — they opened the chooser to look, not to reset.
    ///
    /// `displayed` is the path the chooser DREW as current, which is the only thing the member can
    /// have been answering: `selected:` defaults a nil method to `.future`, so comparing against
    /// the raw optional counted "no method yet, picked Future" as a change and re-seeded over their
    /// drag (fix wave, item 1).
    private func applyPathPick(_ path: RedesignOnboardingPath) {
        let displayed = onboardingState.selectedMethod ?? .future
        let picked = RedesignPathMapping.method(for: path)
        onboardingState.selectedMethod = picked
        TitheHaptics.selection()
        if Self.shouldReSeedStake(from: displayed, to: picked) { seedStakeForCurrentPath() }
    }

    // MARK: - Header (close + path pill + hero, spec §4.1)

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button(action: closeSetup) {
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(TitheDark.ink62)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Close")
                Spacer()
            }
            .padding(.leading, 12)

            // Path pill (spec §4.1 / SetTermsADark node): path name + a
            // quiet chevron grouped tightly on the left (node: gap 7px,
            // 13x13 chevron), the member's live destination on the right —
            // one row over the header's hairline.
            //
            // F-16, build-29 device pass: the chevron used to be DECORATIVE,
            // because the path-switcher screen it points at (spec §4.2
            // commitPaths) did not exist when this was built. It exists, and
            // the `.paths` step of the setup flow already presents it, so
            // under the flag the pill now opens it — the screen no longer
            // draws a dropdown that cannot drop. The Release branch keeps
            // today's static row exactly, until plan 9 retires the Settings
            // path switcher and gives that route somewhere to go.
            #if REDESIGN_ENABLED
            HStack(alignment: .center) {
                Button(action: { showPathChooser = true }) {
                    Self.pathPillRow(label: pathShortLabel)
                        .padding(.bottom, Self.pathPillHitGrowth)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                // Ruling S-3: no string is minted. This is the label the node version of this
                // same screen already ships for this same control
                // (`SessionSetupScreen.swift:129`), so the two copies of the terms screen
                // announce the pill identically. NOTE for the founder: FD-115 (b) is open on
                // member-facing "path", and counts that node as the one real site — this makes
                // two, and both move together if the word is retired.
                .accessibilityLabel("\(pathShortLabel), change path")
                .fullScreenCover(isPresented: $showPathChooser) {
                    CommitPathsScreen(
                        selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future),
                        destinations: RedesignSetupFlow.pathDestinations(
                            onboardingState: onboardingState,
                            // The goal the member has on screen RIGHT NOW wins over their stored
                            // one, so the Fitness panel and the hero above it can never state
                            // different figures. Off the Fitness path there is no goal to hand
                            // over and the chain falls back to their own store (ruling S-6).
                            chosenGoal: isFitness ? (type: fitnessUnit, target: activeValue) : nil,
                            linkedAccountName: linkedAccountName,
                            memberName: memberDestinationName
                        ),
                        backAction: { showPathChooser = false },
                        pickAction: { path in
                            applyPathPick(path)
                            showPathChooser = false
                        }
                    )
                    .titheTypeCeiling()
                }
                Spacer()
                pathDestinationLine
                    .padding(.bottom, Self.pathPillHitGrowth)
            }

            heroSection.padding(.top, 14 - Self.pathPillHitGrowth)
            #else
            HStack(alignment: .center) {
                Self.pathPillRow(label: pathShortLabel)
                Spacer()
                pathDestinationLine
            }

            heroSection.padding(.top, 14)
            #endif
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 22)
        .overlay(alignment: .bottom) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
    }

    private var heroBigValueText: String {
        isFitness ? Int(activeValue).formatted() : "$\(Int(activeValue))"
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .lastTextBaseline, spacing: 9) {
                Text(heroBigValueText)
                    .font(TitheType.stakeFigure62)
                    .tracking(TitheType.Tracking.stakeFigure62)
                    .monospacedDigit()
                    .foregroundColor(TitheDark.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if isFitness {
                    Text(fitnessUnitNoun(fitnessUnit))
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink62)
                }
            }
            // F-16 (ruling S-8): DO NOT REMOVE — this is what keeps the header path pill's
            // 45.33pt tap target whole. The pill's row is `pathPillHitGrowth` (32pt) taller and
            // this section takes the same 32pt off its own top inset, so nothing moves and the
            // two frames overlap by a CONSTANT 32 - 14 = 18pt at every Dynamic Type size (both
            // numbers are fixed point values, neither scales). The figure is drawn on top of
            // that 18pt and states a value; it never takes a tap, so it declines them and the
            // pill keeps them. Measured: without this, a tap at y=150pt opened nothing while one
            // at y=135pt opened the chooser. Flag-gated because Release does not grow the pill
            // and so has no overlap to protect.
            #if REDESIGN_ENABLED
            .allowsHitTesting(false)
            #else
            #endif

            Text(CopyBank.SetTerms.heroBodyLine)
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink70)

            stakeSliderTrack.padding(.top, 10)

            HStack {
                Text(rangeLowText)
                    .font(TitheType.eyebrow11)
                    .tracking(TitheType.Tracking.eyebrow11)
                    .foregroundColor(TitheDark.ink62)
                Spacer()
                Text(rangeHighText)
                    .font(TitheType.eyebrow11)
                    .tracking(TitheType.Tracking.eyebrow11)
                    .foregroundColor(TitheDark.ink62)
            }

            if isFitness {
                fitnessUnitRow.padding(.top, 10)
            }
        }
    }

    private var rangeLowText: String {
        isFitness ? Int(activeSliderModel.min).formatted() : CopyBank.SetTerms.rangeLowMoney
    }
    private var rangeHighText: String {
        isFitness ? Int(activeSliderModel.max).formatted() : CopyBank.SetTerms.rangeHighMoney
    }

    /// A minimal drag track — no dependency on `StakeDial` (Screen9_Amount's
    /// private helper): this one drives `stakeFraction` (0...1) rather than a
    /// bound dollar value, so `StakeSliderModel`'s curve — not a linear
    /// range — determines the amount.
    private var stakeSliderTrack: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, 1)
            let knobCenter = min(width, max(0, width * stakeFraction))
            ZStack(alignment: .leading) {
                Capsule().fill(TitheDark.hairline).frame(height: 3)
                Capsule().fill(TitheDark.ink).frame(width: knobCenter, height: 3)
                // Node's knob carries `box-shadow:0 2px 8px rgba(ink,0.22)`
                // — the app's one sanctioned shadow (`Elevation.
                // floatingControl`, AppControls.swift's SlideToCommit knob
                // is the other TitheDark call site), not a hand-rolled
                // value.
                Elevation.floatingControl(
                    Circle()
                        .fill(TitheDark.ink)
                        .frame(width: 22, height: 22)
                )
                .offset(x: knobCenter - 11)
            }
            .frame(maxHeight: .infinity, alignment: .center)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        stakeFraction = min(1, max(0, value.location.x / width))
                    }
            )
        }
        .frame(height: 34)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stake amount")
        .accessibilityValue(heroBigValueText)
        .accessibilityAdjustableAction { direction in
            let step = 0.02
            switch direction {
            case .increment: stakeFraction = min(1, stakeFraction + step)
            case .decrement: stakeFraction = max(0, stakeFraction - step)
            @unknown default: break
            }
        }
    }

    private var fitnessUnitRow: some View {
        HStack(spacing: 7) {
            unitButton(.steps, label: CopyBank.SetTerms.unitSteps)
            unitButton(.activeCalories, label: CopyBank.SetTerms.unitCalories)
            unitButton(.exerciseMinutes, label: CopyBank.SetTerms.unitMinutes)
            unitButton(.specificWorkout, label: CopyBank.SetTerms.unitWorkouts)
        }
    }

    private func unitButton(_ unit: FitnessGoalType, label: String) -> some View {
        let on = fitnessUnit == unit
        return Button {
            fitnessUnit = unit
            stakeFraction = sliderModel(for: unit).fraction(forValue: currentFitnessTarget(for: unit))
            TitheHaptics.selection()
        } label: {
            Text(label.uppercased())
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(on ? TitheDark.inkOnBlue : TitheDark.ink62)
                .frame(maxWidth: .infinity, minHeight: 32)
                .background(on ? TitheDark.blue : Color.clear, in: Capsule())
                .overlay(Capsule().strokeBorder(on ? Color.clear : TitheDark.hairline, lineWidth: 1))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
        .accessibilityLabel(label)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    // MARK: - Time to reclaim (spec §4.1)

    func sectionEyebrow(_ text: String) -> some View {
        Text(text.uppercased())
            .font(TitheType.eyebrow11)
            .tracking(TitheType.Tracking.eyebrow11)
            .foregroundColor(TitheDark.ink62)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 24)
            .padding(.bottom, 4)
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label).font(TitheType.body17).foregroundColor(TitheDark.ink)
            Spacer()
            Text(value).font(TitheType.body17).monospacedDigit().foregroundColor(TitheDark.ink)
        }
        .padding(.vertical, 17)
        .overlay(alignment: .bottom) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
    }

    private var endsTimeText: String {
        let end = Date().addingTimeInterval(TimeInterval(durationMinutes * 60))
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: end)
    }

    private var lengthText: String {
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        if hours > 0 && minutes > 0 { return "\(hours)h \(minutes)m" }
        if hours > 0 { return "\(hours)h" }
        return "\(minutes)m"
    }

    private var timeToReclaimSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionEyebrow(CopyBank.SetTerms.timeToReclaimEyebrow)
            infoRow(label: CopyBank.SetTerms.dateRowLabel, value: "Today")
            infoRow(label: CopyBank.SetTerms.startsRowLabel, value: "Now")
            infoRow(label: CopyBank.SetTerms.endsRowLabel, value: endsTimeText)
            Button(action: openLengthEditor) {
                HStack {
                    Text(CopyBank.SetTerms.lengthRowLabel).font(TitheType.body17).foregroundColor(TitheDark.ink62)
                    Spacer()
                    Text(lengthText).font(TitheType.body17).monospacedDigit().foregroundColor(TitheDark.ink)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(TitheDark.ink62)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 17)
                .overlay(alignment: .bottom) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
                .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
            .accessibilityLabel("\(CopyBank.SetTerms.lengthRowLabel), \(lengthText)")
            .accessibilityHint("Opens duration picker")
        }
    }

    private func openLengthEditor() {
        pickerHours = durationMinutes / 60
        pickerMinutes = durationMinutes % 60
        showWheelSheet = true
    }

    // MARK: - Consequence line (spec §4.1)

    private var consequenceText: String {
        if isFitness {
            return CopyBank.SetTerms.fitnessConsequenceLine(unit: fitnessUnitNoun(fitnessUnit))
        }
        return CopyBank.SetTerms.moneyConsequenceLine(amount: Int(activeValue), path: pathShortLabel)
    }

    private var consequenceLine: some View {
        Text(consequenceText)
            .font(TitheType.body17)
            .foregroundColor(TitheDark.ink62)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 16)
    }

    // MARK: - CTA (pinned over a bottom fade, spec §4.1)

    private var ctaButton: some View {
        Button(action: beginSession) {
            Text(CopyBank.SetTerms.ctaLabel)
                .font(TitheType.body17)
                .foregroundColor(canStart ? TitheDark.ground : TitheDark.ink70)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(canStart ? TitheDark.ink : TitheDark.ink.opacity(0.3), in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .disabled(!canStart)
    }

    private var bottomCTAOverlay: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [TitheDark.ground.opacity(0), TitheDark.ground],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 40)
            .allowsHitTesting(false)

            ctaButton
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
                .background(TitheDark.ground)
        }
    }

    // MARK: - Actions

    private func closeSetup() {
        // `.setup` had no exit path: dismissing left the phase parked there
        // forever (audit P1). Both the hard paywall and the behaviour-audit
        // prompt key on `phase == .idle`, so an unentitled member could tap
        // Begin → close and never see the paywall again until a cold launch.
        sessionService.returnToIdle()
        dismiss()
    }

    /// Persists the member's dragged stake choice — mirrors `Screen9_Amount`'s
    /// own write-on-continue (`state.titheAmount = amount`) for the money
    /// case; the fitness case writes through the same `OnboardingStore`
    /// benchmarks `CompoundFitnessGoal.fromOnboarding()` reads, plus the
    /// selected primary unit.
    private func persistStakeSelection() {
        if isFitness {
            let target = Int(activeValue)
            let store = OnboardingStore()
            switch fitnessUnit {
            case .steps: store.saveStepsBenchmark(target)
            case .activeCalories: store.saveCaloriesBenchmark(target)
            case .exerciseMinutes: store.saveActiveMinutesBenchmark(target)
            case .specificWorkout: store.saveWorkoutsBenchmark(target)
            }
            store.savePrimaryGoalType(fitnessUnit)
        } else {
            onboardingState.titheAmount = activeValue
        }
    }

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

    /// F5 (fix round 2): resets the request-scoped fields when the member backs out of the
    /// Health cover, so the next attempt opens clean. Before this, nothing cleared
    /// `deniedLine` on dismiss — a member who saw a denial, backed out, and tapped Commit again
    /// would see the cover reopen already showing the OLD denial before they had done anything
    /// new — and nothing cleared `isRequesting` either, so a request that never resolves (hung,
    /// or superseded by this same dismiss) would leave Connect `.disabled` forever, since only
    /// that request's own return (`requestHealthThenStart`, below) ever flipped it back.
    private func dismissHealthGate() {
        healthGateShown = false
        healthGateEpoch += 1
        healthGateState.isRequesting = false
        healthGateState.deniedLine = nil
    }

    /// One request, then the SERVICE'S OWN FACT — never the request's return value.
    /// `HKHealthStore.requestAuthorization` does not throw on a READ denial (Apple hides read
    /// status), which is audit P0-4; `HealthKitService.requestAuthorization()` probes with a real
    /// query and writes the verdict through its single write point
    /// (`HealthKitService.swift:214-221, 244-258`), and
    /// `RedesignPermissionsBridge.healthOutcome(isAuthorized:)` is the shipped pure mapping from
    /// that fact to an outcome. No second opinion is formed here. No string is minted on this
    /// gate (ruling S-3): a denial's line is `PermissionsSequence.deniedLine(for: .health)`,
    /// reached through that same mapping — never spelled out in this file.
    ///
    /// On a grant this re-enters `beginSession()` rather than duplicating its body: the gate
    /// re-evaluates and returns `.begin`. One start path, not two.
    @MainActor
    private func requestHealthThenStart() async {
        guard !healthGateState.isRequesting else { return }
        healthGateState.isRequesting = true
        let epoch = healthGateEpoch
        await healthKitService.requestAuthorization()
        // G1/G2 (fix round 3, Critical): above BOTH `isRequesting = false` and the switch, on
        // purpose — a superseded request (the member backed out, bumping the epoch, maybe
        // followed by a second Connect tap that captured a NEW epoch) touches NOTHING below,
        // in either outcome branch.
        guard Self.requestIsCurrent(captured: epoch, current: healthGateEpoch) else { return }
        healthGateState.isRequesting = false
        switch RedesignPermissionsBridge.healthOutcome(isAuthorized: healthKitService.isAuthorized) {
        case .granted:
            healthGateState.deniedLine = nil
            healthGateShown = false
            // I5 (fix round 1): one turn between dismissing this cover and presenting/starting
            // the next thing `beginSession()` might do — without it, `healthGateShown = false`
            // and whatever `beginSession()` does next (dismissing the PARENT cover via its own
            // `dismiss()`) land in the same SwiftUI transaction, dismissing a cover while this
            // one is still mid-dismissal. No repo idiom for this existed to reuse (checked).
            await Task.yield()
            beginSession()
        case .denied(let line):
            // The shipped inline denial (plan 1b): the line replaces the footnote, the CTA stays
            // live for a re-request, and the secondary control is the way out. A re-tap is a
            // no-op once iOS holds a decision — the same true-on-device behaviour the onboarding
            // step has, not a new one introduced here.
            healthGateState.deniedLine = line
        }
    }

    private func beginSession() {
        switch Self.startTapAction(screenTimeAuthorized: focusAuthService.isAuthorized,
                                   hasApps: hasApps,
                                   isFitness: isFitness,
                                   healthVerified: healthReadsVerified,
                                   isSimulator: Self.isSimulator) {
        case .screenTimeGate: presentScreenTimePrompt(); return
        case .chooseApps: presentAppPicker(); return
        case .connectHealth: healthGateShown = true; return
        case .begin: break
        }

        TitheHaptics.commit()
        focusAuthService.resetStrikes()
        // The chosen duration becomes the saved preference — the dashboard
        // card's chips used to own this write.
        SessionPreferencesStore().saveDuration(durationMinutes)
        persistStakeSelection()
        // AFTER the persist, so the target read back is the one just saved — and on the
        // Fitness path only, because a money member has no goal to state (Gap Audit 5).
        if isFitness {
            onGoalChosen?(fitnessUnit, currentFitnessTarget(for: fitnessUnit))
        }

        if let onContinue {
            if boardLayout { persistSelection(activitySelection) }
            onContinue()
        } else {
            sessionService.startSession(durationMinutes: durationMinutes, activitySelection: activitySelection)
            dismiss()
        }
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
}

// MARK: - AuthPromptPresentation

/// One presentation of the Screen Time permission alert.
///
/// Identity is per-instance (`UUID()`), matching `LedgerView.FulfilledToastModel`.
/// That is the whole point of the type: it makes the explain → failed transition a
/// distinct presentation, so it cannot be swallowed as a re-arm of a Bool that is
/// mid-dismiss. The prompt itself is a value; the identity is the presentation.
private struct AuthPromptPresentation: Identifiable {
    let id = UUID()
    let prompt: FocusAuthorizationPrompt

    init(_ prompt: FocusAuthorizationPrompt) {
        self.prompt = prompt
    }
}

// MARK: - Preview

#Preview {
    SessionSetupView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
        .environmentObject(CalendarService())
        .environmentObject(HealthKitService())
}
