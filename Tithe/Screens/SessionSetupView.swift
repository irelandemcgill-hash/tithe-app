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
    @State var showPicker: Bool = false
    @State var showWheelSheet: Bool = false
    @State var pickerHours: Int = 0
    @State var pickerMinutes: Int = 25
    /// The permission prompt currently on screen, or nil for none. Replaces a
    /// `Bool` so that explain → failed is a change of identity, not a re-arm.
    @State private var authPrompt: AuthPromptPresentation? = nil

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

    /// Begin is enabled once there is a duration AND something to shield.
    ///
    /// BUG FIX (2026-07-27): this previously required `applicationTokens`
    /// specifically, while `hasApps` above — which drives the summary line the
    /// member reads — also accepts `categoryTokens`. Both now agree on `hasApps`.
    ///
    /// SIMULATOR: Apple's Screen Time daemon never grants on a simulator, so
    /// `FamilyActivityPicker` always returns an empty selection and Begin
    /// could never unlock there. Duration alone is sufficient in that
    /// environment — same bypass `Screen8_AppSelection` already carries.
    /// Absent from device builds, where a real selection remains required.
    private var canStart: Bool {
        #if targetEnvironment(simulator)
        return durationMinutes > 0
        #else
        return durationMinutes > 0 && hasApps
        #endif
    }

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
        .showThirds()
        .familyActivityPicker(isPresented: $showPicker, selection: $activitySelection)
        .sheet(isPresented: $showWheelSheet) { durationWheelSheet }
        .onChange(of: activitySelection) { _, newSelection in
            if let encoded = try? JSONEncoder().encode(newSelection) {
                AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
            }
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

    private func loadStateOnAppear() {
        // The member's saved preference, not the service's last-known value —
        // sessionService.durationMinutes still holds its default (25) until a
        // session actually starts. Setup is the ONLY door into a session, so
        // it owns both reading and (on Begin) saving the preference.
        durationMinutes = SessionPreferencesStore().loadDuration() ?? sessionService.durationMinutes
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
           let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            activitySelection = saved
        }
        loadRecommendationIfNeeded()
        if let goal = CompoundFitnessGoal.fromOnboarding() {
            fitnessUnit = goal.primary.type
        }
        stakeFraction = initialStakeFraction()
        shieldDuringCalendarEvents = AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled)
        loadCalendarSuggestionIfNeeded()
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
            // one row over the header's hairline. The chevron is DECORATIVE
            // only this task: the node wires it to a path-switcher screen
            // (spec §4.2 commitPaths) that doesn't exist yet, so this stays
            // a static display per the original task-6 scope ruling, never
            // a dead tap target implying a switch that can't happen.
            HStack(alignment: .center) {
                HStack(spacing: 7) {
                    Text(pathShortLabel.uppercased())
                        .font(TitheType.eyebrow11)
                        .tracking(TitheType.Tracking.eyebrow11)
                        .foregroundColor(TitheDark.ink)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(TitheDark.ink)
                        .accessibilityHidden(true)
                }
                Spacer()
                Text(pathDestination)
                    .font(TitheType.fineprint14)
                    .foregroundColor(TitheDark.ink62)
                    .lineLimit(1)
            }

            heroSection.padding(.top, 14)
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

    private func beginSession() {
        guard focusAuthService.isAuthorized else {
            // A prior failure keeps its explanation; a first ask gets the
            // reason the permission is needed.
            authPrompt = AuthPromptPresentation(
                FocusAuthorizationPrompt.next(
                    isAuthorized: false,
                    lastFailure: focusAuthService.lastFailure
                ) ?? .explain
            )
            return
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
            onContinue()
        } else {
            sessionService.startSession(durationMinutes: durationMinutes, activitySelection: activitySelection)
            dismiss()
        }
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
}
