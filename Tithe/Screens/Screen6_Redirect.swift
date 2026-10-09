import SwiftUI

// MARK: - Screen 6 — Choose Your Path ("What do you value?", Dev Handoff system)
//
// The method choice — sets selectedMethod and makes all later copy method-aware.
// A SilverCard feed (metallic gradient cards) on the mist canvas; selection
// marks the chosen card in oxblood (the one accent) and does NOT auto-advance.
// Order: Future → Fitness → Philanthropy — founder ruling R3 (2026-08-09), which
// governs EVERY surface and supersedes the "(locked)" Fitness-first annotation this
// comment used to carry. The card list derives its order from TitheMethod.allCases
// so it cannot drift from the ruling again. Copy: LOCKED v2 doc.
//
// Path labels are DISPLAY-ONLY — persisted TitheMethod rawValues are unchanged;
// stored data and money routing are safe.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var launchConfig = LaunchConfigService.shared

    /// Measured height of the pinned Continue block. The old hardcoded 116pt
    /// clearance didn't scale — at AX5 the grown pill occluded the first path
    /// card (2026-07-08 sweep, F7). Seeded with the shipped value so the first
    /// frame is identical; the measurement replaces it before interaction.
    @State private var pillClearance: CGFloat = 116

    struct PathCard {
        let method: TitheMethod
        let title: String
        let description: String
    }

    /// The savings path is offered only while the launch flag allows it —
    /// the kill-switch seam. Charity and fitness are never gated.
    private var cards: [PathCard] {
        Self.allCards.filter { $0.method != .future || launchConfig.savingsEnabled }
    }

    /// Founder ruling R3 (2026-08-09): Future → Fitness → Philanthropy. Static and
    /// non-private so the order is assertable — it was Fitness-first here, annotated
    /// "(locked)", while the Settings method switcher one file down already ran
    /// Future-first. Two hand-maintained lists is how they disagreed.
    static let allCards: [PathCard] = [
        PathCard(
            method: .future,
            title: "Future",
            description: "Your attention funds your financial future. Every distraction becomes a deposit."
        ),
        PathCard(
            method: .wellbeing,
            title: "Fitness",
            description: "Your attention protects your health goals. Every distraction becomes a reason to move."
        ),
        PathCard(
            method: .cause,
            title: "Philanthropy",
            description: "Your attention funds something beyond yourself. Every distraction becomes a contribution."
        ),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    AppText.displayTitle("What do you value?")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Everyone's answer is different. Choose the one that feels like yours.")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Space.lg)
                .frame(maxWidth: .infinity, alignment: .leading)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.lg) {
                        ForEach(cards, id: \.method) { card in
                            SilverCard(
                                name: card.title,
                                subtitle: card.description,
                                isSelected: state.selectedMethod == card.method
                            ) {
                                TitheHaptics.selection()
                                state.selectedMethod = card.method
                            }
                        }
                    }
                    .padding(.top, Space.md)
                    .padding(.bottom, pillClearance) // tracks the pinned pill's real height (F7)
                    .animation(AppMotion.dropdown, value: state.selectedMethod)
                }
            }
            .padding(.horizontal, Space.xl)

            // Pinned Continue over a mist fade for legibility.
            SolidPill(
                title: "Continue",
                isEnabled: state.selectedMethod != nil
            ) {
                state.advance()
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
            .padding(.top, Space.lg)
            .background(
                LinearGradient(colors: [AppColor.mist.opacity(0), AppColor.mist],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            )
            // Feed the block's real height (pill + its paddings) back to the
            // ScrollView clearance above, so growing type can never tuck the
            // last card under the pinned Continue (F7).
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                pillClearance = newHeight
            }
        }
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}

// MARK: - Screen 9C — Charity Picker (build 23, 2026-08-03)
//
// Temporary file home (ClarityHomeView precedent): rides in Screen6_Redirect.swift
// pending the next file-organization pass so a build-night change adds no new
// project-file entries. Thematically adjacent — this is the method picker's
// charity sibling.
//
// THE CHARITY P0 THIS CLOSES: no charity-selection UI existed anywhere in the
// app. In Release, nothing ever set `selectedCharity`, so every .cause member
// reached the consequence moment with nil — and ConsequenceService fell through
// to the legacy closure path, recording a silent, invisible `.pending`. The
// DEBUG-only `Charity.curated.first` default masked this on every simulator
// walk. Two callers:
//   - Onboarding: .cause flow, between amount and notifications
//     (OnboardingState.nextScreen). Continue → state.advance().
//   - Settings ("Cause" row): presented as a sheet with `settingsMode: true`;
//     Continue → dismiss.
// Writes BOTH stores on continue: OnboardingState.selectedCharity (App Group
// persist via didSet; drives ExitConfirmView/ActiveSessionView trailers) AND
// DonationService.selectCharity (the instance ConsequenceService.triggerCharity
// actually reads at dispatch — writing only the state object would leave the
// money path staring at a stale nil).
struct Screen9C_CharityPicker: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var donationService: DonationService
    @Environment(\.dismiss) private var dismiss

    /// Settings presentation: back/continue dismiss the sheet instead of
    /// driving onboarding navigation.
    var settingsMode: Bool = false

    @State private var selection: Charity?
    @State private var pillClearance: CGFloat = 116

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: {
                    if settingsMode { dismiss() } else { state.goBack() }
                })
                .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    // Copy flagged for CMO pass (inline per dual-track policy).
                    AppText.displayTitle("Choose your cause.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("When focus breaks, this is who your tithe goes to. You can change it anytime in Settings.")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Space.lg)
                .frame(maxWidth: .infinity, alignment: .leading)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.lg) {
                        ForEach(Charity.curated) { charity in
                            SilverCard(
                                name: charity.name,
                                subtitle: charity.category,
                                isSelected: selection?.id == charity.id
                            ) {
                                TitheHaptics.selection()
                                selection = charity
                            }
                        }
                    }
                    .padding(.top, Space.md)
                    .padding(.bottom, pillClearance)
                    .animation(AppMotion.dropdown, value: selection?.id)
                }
            }
            .padding(.horizontal, Space.xl)

            SolidPill(
                title: "Continue",
                isEnabled: selection != nil
            ) {
                guard let charity = selection else { return }
                state.selectedCharity = charity
                donationService.selectCharity(charity)
                if settingsMode { dismiss() } else { state.advance() }
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
            .padding(.top, Space.lg)
            .background(
                LinearGradient(colors: [AppColor.mist.opacity(0), AppColor.mist],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            )
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                pillClearance = newHeight
            }
        }
        .onAppear { selection = state.selectedCharity }
    }
}

// MARK: - Method Switcher (Settings, build 23, 2026-08-03)
//
// Same temporary file home. Replaces the Settings method row's previous dead
// end: the row warned "may involve identity verification", then opened the
// WORTHY HABITS quiz (ValuesQuizContainerView), which recommends habits and
// never touches TitheMethod — the member's method was unchangeable by any
// member-directed path (founder finding, build-21 walk, 2026-08-03).
//
// Rules encoded here:
//   - Future is hidden while the savings rail is dark — the same
//     LaunchConfigService filter the onboarding picker uses.
//   - Switching to .cause requires a charity; the picker section appears
//     inline so the sheet can't save a cause member into the nil-charity P0.
//   - Disabled entirely while a session is active (App Group sessionIsActive)
//     — the consequence may not change mid-commitment.
//   - Switching to .wellbeing needs no gate: fitness benchmarks are
//     policy-clamped with floors, so a valid goal always exists.
struct MethodSwitcherSheet: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var donationService: DonationService
    @Environment(\.dismiss) private var dismiss

    @State private var method: TitheMethod?
    @State private var charity: Charity?
    @State private var pillClearance: CGFloat = 116

    private var sessionActive: Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive)
    }

    /// All three methods, always VISIBLE (founder ruling, build-23 walk,
    /// 2026-08-03: "all three redirect methods should be available") — in the
    /// onboarding card order. Future stays SELECTABLE only when the savings
    /// rail is live: it reads the same remote kill-switch as everything else,
    /// so activation day flips it selectable everywhere with no new build.
    /// While dark it renders dimmed with an honest sublabel instead of
    /// vanishing — the member sees the full product, not a two-path app.
    /// Order is a founder ruling (build-23 walk, 2026-08-03, restated and extended to
    /// every surface as R3 on 2026-08-09): Future first, then Fitness, then
    /// Philanthropy — always. Derived from `TitheMethod.allCases`, whose declaration
    /// order now IS the ruling, rather than repeated by hand.
    static let methods: [TitheMethod] = TitheMethod.allCases

    private func isSelectable(_ m: TitheMethod) -> Bool {
        // DATED 2026-10-01 (register section T addendum 55): Philanthropy is shown, dimmed, as
        // "Coming soon", and is not selectable. The savings rule is unchanged.
        (m != .future || LaunchConfigService.shared.savingsEnabled) && !LaunchAvailability.isComingSoon(m)
    }

    private var needsCharity: Bool { method == .cause && charity == nil }

    private var canSave: Bool {
        guard !sessionActive, let method else { return false }
        return method != .cause || charity != nil
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { dismiss() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    // Copy flagged for CMO pass (inline per dual-track policy).
                    AppText.displayTitle("Your method.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text(sessionActive
                         ? "Finish your session first. Your method can't change mid-commitment."
                         : "Where your tithe goes when focus breaks.")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Space.lg)
                .frame(maxWidth: .infinity, alignment: .leading)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.lg) {
                        // Display names come from the banked redesign labels
                        // (Future / Philanthropy / Fitness), NEVER rawValue —
                        // rawValues ("A Worthy Cause", "Your Wellbeing") are
                        // frozen persistence keys that leaked into the UI on
                        // the first cut of this sheet (founder finding,
                        // build-23 walk). Same for the sublabels.
                        ForEach(Self.methods) { m in
                            SilverCard(
                                name: CopyBank.Redesign.Onboarding.redirectLabel(for: m),
                                subtitle: LaunchAvailability.isComingSoon(m)
                                    ? CopyBank.Redesign.Onboarding.pathComingSoon   // P-183, FINAL by addendum 65
                                    : isSelectable(m)
                                        ? CopyBank.Redesign.Onboarding.redirectSublabel(for: m)
                                        // CMO-flagged inline copy (dual-track policy).
                                        : "Opens when savings activates.",
                                isSelected: method == m,
                                isAvailable: isSelectable(m)
                            ) {
                                guard !sessionActive, isSelectable(m) else { return }
                                TitheHaptics.selection()
                                method = m
                            }
                            // Controller ruling 2026-10-01: the dim is `TitheOpacity.heavy` (0.6), not
                            // the literal 0.45 (nothing below 55%); fix round 1 (I2) moved it inside
                            // `SilverCard` (fill and name only, so the subtitle keeps full ink).
                            // Fix round 1 (C1): an unavailable card is a disabled control (the trait
                            // carries the state, so no hint); the unregistered "Not yet available"
                            // hint is no longer used here.
                            .accessibilityHint("")
                        }

                        if method == .cause {
                            Text("Choose your cause.")
                                .font(AppFont.labelStrong)
                                .foregroundColor(AppColor.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, Space.md)

                            ForEach(Charity.curated) { c in
                                SilverCard(
                                    name: c.name,
                                    subtitle: c.category,
                                    isSelected: charity?.id == c.id
                                ) {
                                    guard !sessionActive else { return }
                                    TitheHaptics.selection()
                                    charity = c
                                }
                            }
                        }
                    }
                    .padding(.top, Space.md)
                    .padding(.bottom, pillClearance)
                    .animation(AppMotion.dropdown, value: method)
                    .animation(AppMotion.dropdown, value: charity?.id)
                }
            }
            .padding(.horizontal, Space.xl)
            .opacity(sessionActive ? 0.5 : 1)

            SolidPill(title: "Save", isEnabled: canSave) {
                guard let method else { return }
                state.selectedMethod = method
                if method == .cause, let charity {
                    state.selectedCharity = charity
                    donationService.selectCharity(charity)
                }
                dismiss()
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
            .padding(.top, Space.lg)
            .background(
                LinearGradient(colors: [AppColor.mist.opacity(0), AppColor.mist],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            )
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                pillClearance = newHeight
            }
        }
        .onAppear {
            // Register section T addendum 55: a stored `.cause` is not preselected, so Save waits
            // for a live pick and closing the sheet writes nothing.
            method = LaunchAvailability.preselection(state.selectedMethod)
            charity = state.selectedCharity
        }
    }
}

// MARK: - Fitness Goal Editor (build 24, 2026-08-03 — same temporary file home)
//
// Closes the build-23 walk's core fitness finding: "Daily steps is currently
// the only option, and it's locked at 8,000." The primary metric is now
// member-chosen (steps / calories / workouts / minutes) and every target is
// adjustable within FitnessGoalPolicy bands. Presented from Profile → YOUR
// TITHE. Writes through OnboardingState's published benchmarks (which persist
// via didSet) and OnboardingStore for the two new keys (primary type,
// workouts target). CompoundFitnessGoal.fromOnboarding consumes the choice at
// every session start.
struct FitnessGoalEditorSheet: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.dismiss) private var dismiss

    @State private var primary: FitnessGoalType = .steps
    @State private var steps: Int = FitnessGoalPolicy.stepsFloor
    @State private var calories: Int = FitnessGoalPolicy.caloriesFloor
    @State private var minutes: Int = FitnessGoalPolicy.minutesFloor
    @State private var workouts: Int = FitnessGoalPolicy.workoutsFloor
    @State private var minutesSecondary = false

    private let store = OnboardingStore()

    private var sessionActive: Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.sessionIsActive)
    }

    // Copy flagged for CMO pass (inline, dual-track policy).
    private func label(_ t: FitnessGoalType) -> String {
        switch t {
        case .steps: return "Steps"
        case .activeCalories: return "Calories"
        case .exerciseMinutes: return "Active minutes"
        case .specificWorkout: return "Logged workouts"
        }
    }

    private var band: (floor: Int, cap: Int, step: Int) {
        switch primary {
        case .steps: return (FitnessGoalPolicy.stepsFloor, FitnessGoalPolicy.stepsCap, 500)
        case .activeCalories: return (FitnessGoalPolicy.caloriesFloor, FitnessGoalPolicy.caloriesCap, 50)
        case .exerciseMinutes: return (FitnessGoalPolicy.minutesFloor, FitnessGoalPolicy.minutesCap, 5)
        case .specificWorkout: return (FitnessGoalPolicy.workoutsFloor, FitnessGoalPolicy.workoutsCap, 1)
        }
    }

    private var target: Binding<Int> {
        switch primary {
        case .steps: return $steps
        case .activeCalories: return $calories
        case .exerciseMinutes: return $minutes
        case .specificWorkout: return $workouts
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { dismiss() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    AppText.displayTitle("Your fitness goal.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text(sessionActive
                         ? "Finish your session first. Goals can't change mid-commitment."
                         : "What unlocks your apps when a session breaks. Yours to set.")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Space.lg)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.md) {
                        ForEach([FitnessGoalType.steps, .activeCalories, .specificWorkout, .exerciseMinutes], id: \.rawValue) { t in
                            SilverCard(
                                name: label(t),
                                subtitle: t == primary ? "\(target.wrappedValue.formatted()) per day" : " ",
                                isSelected: primary == t
                            ) {
                                guard !sessionActive else { return }
                                TitheHaptics.selection()
                                primary = t
                            }
                        }

                        // Target adjuster for the chosen metric.
                        HStack(spacing: Space.lg) {
                            adjustButton("minus") {
                                target.wrappedValue = max(band.floor, target.wrappedValue - band.step)
                            }
                            VStack(spacing: 2) {
                                Text("\(target.wrappedValue.formatted())")
                                    .font(AppFont.numeralLedger)
                                    .foregroundColor(AppColor.ink)
                                    .monospacedDigit()
                                Text("\(label(primary).lowercased()) per day, \(band.floor.formatted())–\(band.cap.formatted())")
                                    .font(AppFont.bodySmall)
                                    .foregroundColor(AppColor.ink40)
                            }
                            .frame(maxWidth: .infinity)
                            adjustButton("plus") {
                                target.wrappedValue = min(band.cap, target.wrappedValue + band.step)
                            }
                        }
                        .padding(.vertical, Space.md)

                        if primary != .exerciseMinutes {
                            SilverCard(
                                name: "Add active minutes",
                                subtitle: minutesSecondary ? "\(minutes) minutes per day, alongside \(label(primary).lowercased())" : "Optional second goal",
                                isSelected: minutesSecondary
                            ) {
                                guard !sessionActive else { return }
                                TitheHaptics.selection()
                                minutesSecondary.toggle()
                            }
                        }
                    }
                    .padding(.top, Space.md)
                    .padding(.bottom, 132)
                }
            }
            .padding(.horizontal, Space.xl)
            .opacity(sessionActive ? 0.5 : 1)

            SolidPill(title: "Save", isEnabled: !sessionActive) {
                store.savePrimaryGoalType(primary)
                state.stepsBenchmark = steps
                state.caloriesBenchmark = calories
                state.activeMinutesBenchmark = minutes
                store.saveWorkoutsBenchmark(workouts)
                state.activeMinutesEnabled = primary != .exerciseMinutes && minutesSecondary
                dismiss()
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            primary = store.loadPrimaryGoalType()
            steps = state.stepsBenchmark
            calories = max(FitnessGoalPolicy.caloriesFloor, min(state.caloriesBenchmark, FitnessGoalPolicy.caloriesCap))
            minutes = state.activeMinutesBenchmark
            workouts = store.loadWorkoutsBenchmark() ?? FitnessGoalPolicy.workoutsFloor
            minutesSecondary = state.activeMinutesEnabled
        }
    }

    private func adjustButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: { guard !sessionActive else { return }; TitheHaptics.selection(); action() }) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppColor.ink)
                .frame(width: 52, height: 52)
                .background(Circle().strokeBorder(AppColor.ink.opacity(0.22), lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.55))
    }
}

// MARK: - Monthly Standard Editor (founder ruling R7, 2026-08-12 — same
// temporary file home as the fitness editor above)
//
// The member's own monthly reclaimed-hours bar, set from Profile → YOUR TITHE.
// Presents the UI spec §8.13 module's INPUT; the module itself renders on Home
// in a later slice, and renders nothing at all until this sheet has been used.
//
// Three states, and the first one matters most:
//   UNSET   — the dial reads "Not set", Save is disabled, and nothing is
//             written. A member who opens this sheet and backs out has not
//             acquired a standard. This is the state the app is in for every
//             member who has never set one, which after R7 is all of them.
//   SET     — the dial carries the member's own figure.
//   REMOVED — "Remove standard" clears the key and returns the member to
//             UNSET, with the Home module returning to absence.
//
// No recommended value is offered anywhere on this screen. `editorStartHours`
// is where the dial ENTERS the range on the first tap; it is never persisted
// without a deliberate Save, never read outside this sheet, and never
// displayed as a suggestion.
struct MonthlyStandardEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    /// nil means the member has neither a stored standard nor a touched dial.
    /// The optional is the whole honesty mechanism of this screen: there is no
    /// value to save until the member puts one there.
    @State private var hours: Int?
    /// Captured on appear so the Remove affordance does not blink out from
    /// under a finger the moment the key is cleared.
    @State private var hadStoredStandard = false
    @State private var showRemoveConfirm = false

    private let store = OnboardingStore()

    private var floorHours: Int { Int(MonthlyStandardPolicy.floorHours) }
    private var capHours: Int { Int(MonthlyStandardPolicy.capHours) }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { dismiss() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    AppText.displayTitle(CopyBank.MonthlyStandard.editorTitle)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(CopyBank.MonthlyStandard.editorBody)
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Space.lg)

                dial
                    .padding(.top, Space.xxl)

                if hadStoredStandard {
                    removeButton
                        .padding(.top, Space.xl)
                }

                Spacer()
            }
            .padding(.horizontal, Space.xl)

            SolidPill(title: CopyBank.MonthlyStandard.editorSave, isEnabled: hours != nil) {
                // `hours` is nil only while untouched-and-unset, and the pill is
                // disabled in exactly that case, so Save can never write a
                // figure the member did not choose.
                guard let hours else { return }
                store.saveMonthlyStandardHours(Double(hours))
                dismiss()
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            let stored = store.loadMonthlyStandardHours()
            hadStoredStandard = stored != nil
            hours = stored.map { Int($0.rounded()) }
        }
        .confirmationDialog(
            CopyBank.MonthlyStandard.removeConfirmTitle,
            isPresented: $showRemoveConfirm,
            titleVisibility: .visible
        ) {
            Button(CopyBank.MonthlyStandard.removeConfirmAction, role: .destructive) {
                store.saveMonthlyStandardHours(nil)
                dismiss()
            }
            Button(CopyBank.MonthlyStandard.removeConfirmCancel, role: .cancel) {}
        } message: {
            Text(CopyBank.MonthlyStandard.removeConfirmBody)
        }
    }

    // MARK: - Dial

    private var dial: some View {
        HStack(spacing: Space.lg) {
            adjustButton("minus") {
                hours = hours.map(MonthlyStandardPolicy.decrement) ?? MonthlyStandardPolicy.editorStartHours
            }
            VStack(spacing: 2) {
                Text(hours.map { "\($0)" } ?? CopyBank.MonthlyStandard.editorUnsetValue)
                    .font(AppFont.numeralLedger)
                    .foregroundColor(hours == nil ? AppColor.ink40 : AppColor.ink)
                    .monospacedDigit()
                Text(String(
                    format: CopyBank.MonthlyStandard.editorRangeFormat,
                    LedgerNarrative.Copy.standardHoursNoun,
                    "\(floorHours)", "\(capHours)"
                ))
                .font(AppFont.bodySmall)
                .foregroundColor(AppColor.ink40)
            }
            .frame(maxWidth: .infinity)
            adjustButton("plus") {
                hours = hours.map(MonthlyStandardPolicy.increment) ?? MonthlyStandardPolicy.editorStartHours
            }
        }
    }

    private var removeButton: some View {
        Button(action: { showRemoveConfirm = true }) {
            Text(CopyBank.MonthlyStandard.editorRemove)
                .font(AppFont.bodySmall)
                .foregroundColor(AppColor.oxblood)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.55))
    }

    private func adjustButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: { TitheHaptics.selection(); action() }) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppColor.ink)
                .frame(width: 52, height: 52)
                .background(Circle().strokeBorder(AppColor.ink.opacity(0.22), lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.55))
    }
}
