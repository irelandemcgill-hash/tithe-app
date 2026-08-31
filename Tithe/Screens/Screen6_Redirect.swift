import SwiftUI

// MARK: - Screen 6 — The Fork ("What do you value?", Onboarding Redesign
// Task 6, spec §2 OB-3 / §3)
//
// The method choice — sets `selectedMethod` and makes all later copy
// method-aware. Rebuilt per OB-3 (founder ruling, spec-delta register
// 2026-08-31): three selection cells composited OVER the `forkBackdrop`
// photograph (woman-lamb-ledge), replacing the shipped SilverCard feed on
// the flat mist canvas. NOT the shared `StatementScreen` scaffold —
// `StatementScreen.swift`'s own file-header refusal names this exact
// screen as the one that "gets its own layout and mounts its OWN slot
// (`forkBackdrop`) directly" — but the headline/sub pair still renders
// through the same `StatementHeadline`/`StatementSub` every sibling
// statement screen uses, because the node's own `stmt` derivation
// (`dark && !hasBlock && !!d.headline`, and `pathCells` does not count
// toward `hasBlock`) puts this node in that same family for exactly those
// two lines.
//
// Cell copy: `CopyBank.Fork` — locked verbatim (spec §3): sub "This sets
// where your Tithe goes. You can change it later.", cells Future/Fitness/
// Philanthropy in that order, the fitness cell's locked "Your Tithe is
// repaid in movement." (the Aug 30 audit's own routed string, I.3).
//
// Selection semantics UNCHANGED from the shipped screen: tapping a cell
// writes `state.selectedMethod` and does NOT auto-advance (same posture
// `SilverCard` selection always held); Continue is a separate, disabled-
// until-chosen control. `TitheHaptics.selection()` fires on tap, same as
// before.
//
// Order: Future → Fitness → Philanthropy — founder ruling R3 (2026-08-09),
// which governs EVERY surface (`RedirectOrderTests`). `cells` below is
// hand-ordered (not merely derived from `TitheMethod.allCases`) so a
// reviewer swapping two entries is a real, catchable mutant — this task's
// named mutant — rather than one silently masked by re-deriving the same
// order back out of the enum.
//
// Path labels are DISPLAY-ONLY — persisted TitheMethod rawValues are
// unchanged; stored data and money routing are safe.
//
// The savings path is offered only while the launch flag allows it — the
// SAME kill-switch seam the shipped screen held (`launchConfig.
// savingsEnabled`), carried forward unchanged by this rebuild; charity and
// fitness are never gated.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ObservedObject private var launchConfig = LaunchConfigService.shared

    @State private var contentRevealed = false

    struct PathCell: Equatable {
        let method: TitheMethod
        let name: String
        let line: String
    }

    /// `Self.cells`, filtered by the savings kill-switch — the same
    /// filter the shipped screen's own `cards` computed property held.
    private var visibleCells: [PathCell] {
        Self.cells.filter { $0.method != .future || launchConfig.savingsEnabled }
    }

    /// Future → Fitness → Philanthropy — R3 (`RedirectOrderTests`). Cell
    /// NAMES reuse `CopyBank.Redesign.Onboarding.redirectLabel(for:)`, the
    /// same vocabulary `CommitPathsView`/`MethodSwitcherSheet` already use;
    /// cell LINES are `CopyBank.Fork`'s own locked copy.
    static let cells: [PathCell] = [
        PathCell(
            method: .future,
            name: CopyBank.Redesign.Onboarding.redirectLabel(for: .future),
            line: CopyBank.Fork.line(for: .future)
        ),
        PathCell(
            method: .wellbeing,
            name: CopyBank.Redesign.Onboarding.redirectLabel(for: .wellbeing),
            line: CopyBank.Fork.line(for: .wellbeing)
        ),
        PathCell(
            method: .cause,
            name: CopyBank.Redesign.Onboarding.redirectLabel(for: .cause),
            line: CopyBank.Fork.line(for: .cause)
        ),
    ]

    /// Safe-area fraction for the content column's top edge — the node's
    /// own `contentTop: '300px'` (NOT the shared statement family's
    /// `Thirds.lower`/583px: the fork carries a sub line plus three cells
    /// above the CTA, more content than any sibling statement screen, so
    /// its own node overrides the shared anchor). A FRACTION, never the
    /// raw pixel (spec §8's refusal) — the same discipline `Thirds` itself
    /// holds.
    private static let contentAnchorFraction: CGFloat = 300.0 / 874.0

    var body: some View {
        ZStack(alignment: .topLeading) {
            EditorialImageView(slot: .forkBackdrop)
                .ignoresSafeArea()

            ExitGateGrain()

            if dynamicTypeSize.isAccessibilitySize {
                accessibilityLayout
            } else {
                standardLayout
            }

            StatementBackButton(action: { state.goBack() })
        }
        .opacity(contentRevealed ? 1 : 0)
        .accessibilityHidden(!contentRevealed)
        .onAppear(perform: reveal)
        .showThirds()
    }

    private func reveal() {
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion)) {
            contentRevealed = true
        }
    }

    // MARK: - Content column (headline, sub, cells — shared by both layouts)

    @ViewBuilder
    private var contentColumn: some View {
        StatementHeadline(CopyBank.Fork.headline)

        StatementSub(CopyBank.Fork.sub)
            .padding(.top, 16)

        cellsColumn
            .padding(.top, 8)
    }

    private var continueCTA: some View {
        StatementContinueCTA(
            title: CopyBank.Fork.cta,
            isEnabled: state.selectedMethod != nil,
            action: { state.advance() }
        )
    }

    // MARK: - Standard layout (content's TOP edge at contentAnchorFraction)
    //
    // Same shape as `StatementScreen.standardLayout`: a `GeometryReader`
    // measures the screen's own height, a `Spacer` holds the content
    // column's top edge at `contentAnchorFraction`, and a second,
    // unconstrained `Spacer` (the spring) pushes the CTA to the bottom.

    private var standardLayout: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: geo.size.height * Self.contentAnchorFraction)

                contentColumn

                Spacer() // the spring — pushes the CTA to the bottom

                continueCTA
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 34)
    }

    // MARK: - Accessibility-size fallback (AX5 reachability)
    //
    // The fork does NOT go through `StatementScreen`, so it does not
    // inherit that scaffold's own AX5 `ScrollView` fallback for free — and
    // this screen carries MORE content above its CTA (a sub line plus
    // three cells) than any of the five StatementScreen consumers, making
    // it MORE exposed to the exact clipping the 2026-07-06 QA finding
    // named ("a fixed layout that neither scrolls nor shrinks silently
    // clips content at accessibility sizes"), not less. Same shape as
    // `StatementScreen.accessibilityLayout`: wraps the same content in a
    // `ScrollView`, `minHeight: geo.size.height` pinning it to the
    // viewport when it fits and letting it scroll past when it doesn't.

    private var accessibilityLayout: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    contentColumn

                    Spacer().frame(height: 32)

                    continueCTA
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: geo.size.height)
                .padding(.horizontal, 32)
                .padding(.vertical, 34)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    // MARK: - Cells (OB-3: selection cells composited over the photograph)
    //
    // Two states per cell, both transcribed verbatim from the node's own
    // `pathCells` markup (`Tithe Prototype.dc.html`) onto design tokens —
    // never raw hex (design-system rule):
    //   SELECTED   background `TitheColors.creamDark` (#F1F1EB verbatim),
    //              name `TitheColors.espressoDeep` (#1E1515 verbatim), line
    //              `TitheColors.ink70` — the node's own rgba(43,31,20,0.66)
    //              is the R8-recolored #2B1F14 family
    //              (`TitheTabsTheme.swift`'s own ruling: rgba(43,31,20,α) →
    //              rgba(30,21,21,α), alphas preserved), which IS
    //              `TitheColors.ink70`'s exact construction.
    //   UNSELECTED background `TitheDark.tile` (#241A18 verbatim) at 0.92,
    //              name `TitheDark.ink` (#F5F1EA verbatim), line
    //              `TitheDark.ink70` — the node's own rgba(245,241,234,0.72)
    //              rounds to the nearest of `TitheDark`'s four LOCKED ink
    //              rungs (1.0/0.80/0.70/0.62) rather than hand-rolling a
    //              fifth alpha, per that enum's own doc comment.

    private var cellsColumn: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(visibleCells, id: \.method) { cell in
                cellRow(cell)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: state.selectedMethod)
    }

    private func cellRow(_ cell: PathCell) -> some View {
        let isSelected = state.selectedMethod == cell.method
        return Button {
            TitheHaptics.selection()
            state.selectedMethod = cell.method
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(cell.name)
                    .font(TitheType.pathCellName22)
                    .tracking(TitheType.Tracking.pathCellName22)
                    .foregroundColor(isSelected ? TitheColors.espressoDeep : TitheDark.ink)

                Text(cell.line)
                    .font(isSelected ? TitheType.pathCellLineSelected14 : TitheType.small16)
                    .foregroundColor(isSelected ? TitheColors.ink70 : TitheDark.ink70)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(
                isSelected ? TitheColors.creamDark : TitheDark.tile.opacity(0.92),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityLabel("\(cell.name), \(cell.line)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}

// MARK: - Screen 9C — Charity Picker (build 23, 2026-08-03; restyled
// Onboarding Redesign Task 9 — spec §3 "Which cause?")
//
// Temporary file home (ClarityHomeView precedent): rides in Screen6_Redirect.swift
// pending the next file-organization pass so a build-night change adds no new
// project-file entries. Thematically adjacent — this is the method picker's
// charity sibling.
//
// Ground/chrome/headline/sub moved onto the `TitheColors`/`TitheTypography`
// suede ramp (Task 7's audit restyle precedent) — the same family Task 9
// gave Screen9_Amount/Screen9B_LinkAccounts, its two Future rail siblings.
// Headline adopts spec §3's locked copy (`CopyBank.Philanthropy`, replacing
// the shipped questionless-statement headline); sub keeps its shipped
// content with the capitalization-law fix. `SilverCard` (the charity list)
// stays untouched — a shared component used well outside this task's file
// list (Task 4's precedent).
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
    // The pill's own measured block height (button + its top/bottom
    // padding), read via `.onGeometryChange` below and used to inset the
    // ScrollView's FRAME (not just its content) so the viewport itself
    // never extends behind the fixed pill.
    //
    // Fix (Task 12 gate finding): a bottom padding on the scroll CONTENT
    // alone only helps once the member has actually scrolled — the last
    // card's on-screen position is a function of everything ABOVE it
    // (header + earlier cards), never of trailing padding after it. At
    // initial render (scroll offset zero) that trailing padding does
    // nothing, so unscrolled content already tall enough to reach the
    // pill's fixed screen position renders straight underneath it — which
    // is exactly what the gate walk caught on the third charity card's
    // subtitle. Insetting the ScrollView's own frame by the same amount
    // clips the viewport itself above the pill at every scroll offset,
    // including zero, which a content-only inset cannot do.
    //
    // The default below is a safe upper bound composed from the pill's own
    // known geometry (TitheSuedeCTA's `.pill` shape is `minH54` per
    // TitheSuedeBackground.swift, wrapped in this screen's own
    // `Space.lg`/`Space.xxl` top/bottom padding) plus a breathing-room
    // margin — safe-area-relative design tokens, not a bare magic pixel
    // count — and `.onGeometryChange` immediately supersedes it with the
    // real measured height once layout completes.
    private static let pillClearanceEstimate: CGFloat = 54 + Space.lg + Space.xxl + Space.md
    @State private var pillClearance: CGFloat = Screen9C_CharityPicker.pillClearanceEstimate

    var body: some View {
        ZStack(alignment: .bottom) {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(alignment: .leading, spacing: 0) {
                // Self-chrome: bare back chevron, matching the sibling
                // suede Future rail screens (Screen9_Amount/Screen9B).
                HStack {
                    Button {
                        if settingsMode { dismiss() } else { state.goBack() }
                    } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(TitheSuedeChrome.back)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                    Spacer()
                }
                .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(CopyBank.Philanthropy.headline)
                        .font(TitheTypography.suedeTitleEmphatic)
                        .tracking(-0.3)
                        .foregroundColor(TitheColors.espressoDeep)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(CopyBank.Philanthropy.sub)
                        .font(TitheTypography.suedeSub)
                        .foregroundColor(TitheColors.ink70)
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
                    .padding(.bottom, Space.lg)
                    .animation(AppMotion.dropdown, value: selection?.id)
                }
                .padding(.bottom, pillClearance)
            }
            .padding(.horizontal, Space.xl)

            TitheSuedeCTA(
                title: "Continue",
                kind: .denim,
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
                LinearGradient(colors: [TitheColors.suedeWash.opacity(0), TitheColors.suedeWash],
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
        m != .future || LaunchConfigService.shared.savingsEnabled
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
                                subtitle: isSelectable(m)
                                    ? CopyBank.Redesign.Onboarding.redirectSublabel(for: m)
                                    // CMO-flagged inline copy (dual-track policy).
                                    : "Opens when savings activates.",
                                isSelected: method == m
                            ) {
                                guard !sessionActive, isSelectable(m) else { return }
                                TitheHaptics.selection()
                                method = m
                            }
                            .opacity(isSelectable(m) ? 1 : 0.45)
                            .accessibilityHint(isSelectable(m) ? "" : "Not yet available")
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
            method = state.selectedMethod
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
