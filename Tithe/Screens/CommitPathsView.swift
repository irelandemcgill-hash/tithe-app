import SwiftUI

// MARK: - CommitPathsView ("Choose the path" — core-loop rebuild, Task 7)
//
// Spec §4.2 (`.planning/specs/2026-08-29-core-loop-rebuild-design.md`), CL-6's
// sanctioned exception to the swipe-deck rule: three full-bleed photo bands,
// one per redirection path, in FIXED order — Future → Fitness → Philanthropy
// (design law, comp: "Three peers in fixed order"). Step 2 of `SetupFlowView`'s
// three-step container.
//
// Tap-a-band both SELECTS the path (writes `onboardingState.selectedMethod`,
// the same property `Screen6_Redirect`/`SessionSetupPeripherals`'s recommendation
// card write through — never a parallel state store) and ADVANCES to
// commitReview — the built prototype's own `paths` node has no separate
// "Continue" control, and the design-tool demo's `pick` handler (which routes
// back to the terms screen) is that tool's OWN free-navigation scaffolding,
// not the product's linear flow; the product flow (spec §1) is
// sessionSetup → commitPaths → commitReview → shield, so a pick here can only
// mean "move forward."
//
// Live destination text (the band's second line) comes from the SAME sources
// `SessionSetupView.pathDestination` reads — never a mock string (spec §8's
// refusal, and Controller ruling "destination strings from live data").
//
// Ground `#100B0A` (spec §4.2) is screen-specific and NOT one of `TitheDark`'s
// tokens — a local constant, per the brief's explicit instruction not to add
// a shared token for a one-screen value.
struct CommitPathsView: View {

    @EnvironmentObject var onboardingState: OnboardingState

    /// Fires on the header's back chevron — `SetupFlowView` wires this to
    /// `SetupFlowModel.goBack()` (paths → setup).
    var onBack: () -> Void = {}
    /// Fires once a band is tapped (after the selection write) —
    /// `SetupFlowView` wires this to `SetupFlowModel.advance()` (paths → review).
    var onContinue: () -> Void = {}

    /// Screen-specific ground (spec §4.2) — deliberately local, not a
    /// `TitheDark` token (no other screen uses this exact espresso).
    private static let ground = Color(hex: "100B0A")

    /// The band order — design law (spec §4.2): Future → Fitness →
    /// Philanthropy, "three peers in fixed order." Exposed so
    /// `CoreLoopCopyTests` can pin it directly as the order guard (brief's
    /// mutant: swapping this array must fail that test).
    static let bandOrder: [TitheMethod] = [.future, .wellbeing, .cause]

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 56)
            symbolRow
            headerRow
            bandsColumn
                // F2 fix (founder gate, 2026-08-30): the node's three bands
                // fill its ENTIRE 874pt reference frame below the header —
                // there is no bottom safe-area concept in a flat mockup.
                // Without this, SwiftUI reserves the home-indicator inset
                // under `bandsColumn`'s `GeometryReader`, so its "divide by
                // three" math ran on a shorter-than-full height and
                // PHILANTHROPY (the last band) fell short of the true
                // screen edge, showing as a dead gap of the outer `#100B0A`
                // ground below it. Only the BOTTOM edge ignores safe area —
                // the top still resolves through the normal safe area plus
                // the spec's own 56px spacer, unchanged.
                .ignoresSafeArea(edges: .bottom)
        }
        .background(Self.ground.ignoresSafeArea())
        .showThirds()
    }

    // MARK: - Symbol (top-center, spec §3 — added to commitPaths/commitReview)

    private var symbolRow: some View {
        Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 10)
            .accessibilityHidden(true)
    }

    // MARK: - Header (quiet back chevron + sole eyebrow, spec §4.2/§5)

    private var headerRow: some View {
        HStack(spacing: 8) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(TitheDark.ink80)
                    .frame(width: 34, height: 34)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .accessibilityLabel("Back")

            Text(CopyBank.CommitPaths.eyebrow.uppercased())
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink62)

            Spacer()
        }
        .padding(.leading, 15)
        .padding(.trailing, 24)
        .padding(.bottom, 18)
    }

    // MARK: - Bands (three equal full-bleed photo bands, spec §4.2)

    private var bandsColumn: some View {
        GeometryReader { geo in
            let bandHeight = geo.size.height / CGFloat(Self.bandOrder.count)
            VStack(spacing: 0) {
                ForEach(Self.bandOrder, id: \.self) { method in
                    band(for: method)
                        .frame(height: bandHeight)
                }
            }
        }
    }

    private func band(for method: TitheMethod) -> some View {
        Button {
            select(method)
        } label: {
            EditorialImageView(slot: slot(for: method)) {
                bandContent(for: method)
            }
            // Founder-gate-2 §5: the gate walker found FUTURE's tappable
            // region materially shorter than FITNESS/PHILANTHROPY's while
            // driving taps, even though `bandsColumn`'s `bandHeight = geo.
            // size.height / 3` math (and the RENDERED band heights) are
            // already equal. Root cause, confirmed on-simulator (fix-wave
            // micro-round, 2026-08-30): `.buttonStyle(.plain)` derives its
            // hit-test region from the label's own content shape, and
            // `EditorialImageView`'s label is a ZStack whose children
            // (`Color`, a `GeometryReader`-driven photograph, a
            // `LinearGradient` scrim) don't hand the button a shape that
            // fills the full `bandHeight` frame — a tap at the allocated
            // frame's TOP registered (inside whatever natural shape SwiftUI
            // derived) but taps in the rest of the band's real estate hit
            // nothing. Reproduced directly: pre-fix, a tap at y=300pt inside
            // FUTURE's frame (top edge ~144pt, bandHeight ~243pt) did not
            // advance past commitPaths, while y=200pt did.
            // `.contentShape(Rectangle())` makes the WHOLE laid-out frame
            // the hit-test region regardless of what's actually opaque
            // inside it — the standard SwiftUI remedy for a plain-style
            // button label built from `GeometryReader` children.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(bandLabel(for: method)), \(destinationText(for: method))")
        .accessibilityAddTraits(onboardingState.selectedMethod == method ? .isSelected : [])
    }

    private func bandContent(for method: TitheMethod) -> some View {
        HStack(alignment: .bottom, spacing: 16) {
            VStack(alignment: .leading, spacing: 7) {
                Text(bandLabel(for: method).uppercased())
                    .font(TitheType.title27)
                    .tracking(TitheType.Tracking.title27)
                    .foregroundColor(TitheDark.ink)
                Text(destinationText(for: method))
                    .font(TitheType.small16)
                    .foregroundColor(TitheDark.ink80)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            // The 9px selected dot (spec §4.2) — a graphic, not text, so it
            // may sit in the scrim's exempt (transparent) zone at the band's
            // right edge without a contrast guarantee.
            if onboardingState.selectedMethod == method {
                Circle()
                    .fill(TitheDark.blue)
                    .frame(width: 9, height: 9)
                    .padding(.bottom, 6)
                    .accessibilityHidden(true)
            }
        }
        .padding(.leading, 26)
        .padding(.trailing, 22)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }

    // MARK: - Selection (writes the SAME property the existing flow does)

    private func select(_ method: TitheMethod) {
        onboardingState.selectedMethod = method
        TitheHaptics.selection()
        onContinue()
    }

    private func slot(for method: TitheMethod) -> ImagerySlot {
        switch method {
        case .future: return .commitPathFuture
        case .wellbeing: return .commitPathFitness
        case .cause: return .commitPathPhilanthropy
        }
    }

    /// The band's 27px caps name — `CopyBank.Redesign.Onboarding.
    /// redirectLabel(for:)`, the SAME source `SessionSetupView.pathShortLabel`
    /// uses, so this title can never drift from that surface's naming.
    private func bandLabel(for method: TitheMethod) -> String {
        CopyBank.Redesign.Onboarding.redirectLabel(for: method)
    }

    /// The band's live destination second line — mirrors
    /// `SessionSetupView.pathDestination`'s switch exactly for the money and
    /// cause cases (same live sources: `linkedDestinationAccount`/
    /// `destinationType`, `selectedCharity`); the fitness case shows the
    /// live TARGET (spec §4.2: "member's linked account / fitness target /
    /// chosen charity") rather than `pathDestination`'s "Apple Health" —
    /// this screen is naming what moves, and for fitness that is the target,
    /// not the data source.
    private func destinationText(for method: TitheMethod) -> String {
        switch method {
        case .future:
            return onboardingState.linkedDestinationAccount?.displayName
                ?? onboardingState.destinationType.accountLabel
        case .cause:
            return onboardingState.selectedCharity?.name ?? "your chosen cause"
        case .wellbeing:
            return fitnessDestinationText()
        }
    }

    private func fitnessDestinationText() -> String {
        guard let goal = CompoundFitnessGoal.fromOnboarding() else { return "Apple Health" }
        return "\(Int(goal.primary.target).formatted()) \(fitnessNoun(goal.primary.type))"
    }

    private func fitnessNoun(_ type: FitnessGoalType) -> String {
        switch type {
        case .steps: return "steps"
        case .activeCalories: return "calories"
        case .exerciseMinutes: return "active minutes"
        case .specificWorkout: return "workouts"
        }
    }
}

// MARK: - Preview

#Preview {
    CommitPathsView()
        .environmentObject(OnboardingState())
}
