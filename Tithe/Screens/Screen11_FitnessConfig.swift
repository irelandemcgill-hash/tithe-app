import SwiftUI

// MARK: - Screen 11 — Fitness Configuration (UI 2.0 "Paper" — single-unit, OB-2)
//
// Task 10 rebuild (controller rulings R-T10-1/R-T10-2 — see
// .superpowers/sdd/2026-08-31-onboarding-redesign-plan/task-10-recon.md and
// task-10-report.md): the shipped steps+active-minutes COMPOUND goal is
// retired for onboarding (spec §2, OB-2 — "supersedes the shipped compound
// steps+active-minutes model"). This screen is now a self-managed
// two-step sequence living entirely inside ONE `OnboardingScreen` case
// (`.fitnessConfig`) — R-T10-2 chose this over adding new
// `OnboardingScreen` cases specifically so `ResequenceRoutingTests`'
// literal spine arrays stay untouched (`OnboardingState.swift`'s
// frozen-rawValue convention, and the same self-managed-navigation
// precedent `.algorithmAudit` and `PermissionsSequenceView` already use):
//
//   fitGoal   — "How do you want it measured?" single-select of
//               steps / calories / minutes / workouts.
//   fitTarget — "How much?" one dial, ranged per `FitnessGoalPolicy`'s
//               founder-ruled band for the chosen unit.
//
// Writes ONLY through `OnboardingStore.saveSingleUnitFitnessGoal(type:
// target:)` — every write this screen makes is single-unit by
// construction (it always clears `activeMinutesEnabled`). The retired
// compound-secondary capability stays reachable from Settings
// (`SessionSetupView`/`Screen6_Redirect`'s fitness editor), which this
// task does not touch.
//
// The consequence/debt engine that CONSUMES this config
// (`FitnessConsequenceService`, `CompoundFitnessGoal.fromOnboarding`) is
// already wired end to end — confirmed live in the recon (§1/§5). The
// PRIOR version of this file's header claimed the engine was unwired
// follow-up work; that claim was false as of this worktree
// (`TitheApp.swift` wires `startGoalPolling` live) and has been removed
// rather than carried forward — code is truth.

struct Screen11_FitnessConfig: View {
    @EnvironmentObject var state: OnboardingState

    /// The screen's own two internally-managed steps. Neither is an
    /// `OnboardingScreen` case — see the file header (R-T10-2).
    enum Step: Equatable {
        case fitGoal
        case fitTarget
    }

    @State private var step: Step = .fitGoal
    @State private var selectedUnit: FitnessGoalType = .steps
    @State private var target: Double = FitnessGoalPolicy.defaultTarget(for: .steps)

    var body: some View {
        Group {
            switch step {
            case .fitGoal:
                fitGoalView
            case .fitTarget:
                fitTargetView
            }
        }
        // Dissolve only, per the house animation rule (no slide/push).
        .animation(.easeInOut(duration: 0.4), value: step)
        .onAppear(perform: hydrateFromStore)
    }

    // MARK: - Hydration

    /// Seeds the picker from `CompoundFitnessGoal.fromOnboarding()` — the
    /// SAME single factory every other fitness-config consumer reads
    /// (`SessionSetupView.loadStateOnAppear`,
    /// `SessionService.chooseFitnessEarnBack`). Calling it here also runs
    /// the legacy-compound migration (`FitnessGoalMigration`, invoked
    /// inside `fromOnboarding` itself), so a legacy member's picker opens
    /// on "Steps" — not a stale local default — the first time they reach
    /// this screen after the migration ships.
    ///
    /// Landing step: forward entry (from `.appSelection`) always starts at
    /// `.fitGoal`. A member navigating BACK into this screen (from the
    /// paywall) lands on `.fitTarget` instead — the review step, so Back
    /// does not force re-picking a unit they already chose this session.
    /// Same back-entry-detection idiom `PermissionsSequenceView` already
    /// uses for `.appSelection`'s own back landing.
    private func hydrateFromStore() {
        let goal = CompoundFitnessGoal.fromOnboarding()
        let unit = goal?.primary.type ?? .steps
        selectedUnit = unit
        target = goal?.primary.target ?? FitnessGoalPolicy.defaultTarget(for: unit)
        step = state.lastNavigationWasBack ? .fitTarget : .fitGoal
    }

    // MARK: - fitGoal — "How do you want it measured?"

    private var fitGoalView: some View {
        ZStack {
            AuditMistGround()

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { state.goBack() } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(AppColor.ink62)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                    Spacer()
                }

                AppText.displayTitle(CopyBank.FitnessConfig.goalHeadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.lg)

                Text(CopyBank.FitnessConfig.goalSub)
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .frame(maxWidth: 330, alignment: .leading)

                Spacer().frame(height: Space.xl)

                VStack(spacing: 12) {
                    ForEach(FitnessGoalType.allCases, id: \.self) { unit in
                        goalOptionRow(unit)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    /// The single-select row for one unit. Selecting a NEW unit resets
    /// `target` to that unit's own range floor (`FitnessGoalPolicy
    /// .defaultTarget(for:)`) — a value carried over from a different
    /// unit's scale (say, 25,000 steps read as a calories target) would be
    /// clamped nonsensically by `MetricDial`'s range rather than showing
    /// the member a sane starting point.
    private func goalOptionRow(_ unit: FitnessGoalType) -> some View {
        let isSelected = selectedUnit == unit
        return Button {
            guard selectedUnit != unit else {
                step = .fitTarget
                return
            }
            selectedUnit = unit
            target = FitnessGoalPolicy.defaultTarget(for: unit)
            TitheHaptics.tap()
            step = .fitTarget
        } label: {
            HStack {
                Text(Self.goalOptionLabel(for: unit))
                    .font(AppFont.labelStrong)
                    .foregroundColor(isSelected ? AppColor.oxblood : AppColor.ink)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(AppColor.oxblood)
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, Space.md)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? AppColor.oxblood.opacity(0.08) : AppColor.mist)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(isSelected ? AppColor.oxblood : AppColor.hair, lineWidth: 1)
            )
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityLabel(Self.goalOptionLabel(for: unit))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Button-caption mapping — reuses the already-pinned
    /// `CopyBank.SetTerms.unitSteps`/`unitCalories`/`unitMinutes`/
    /// `unitWorkouts` constants (spec §4.1 order) rather than introducing a
    /// new copy source. Distinct from the numeral-adjacent NOUN mapping
    /// (`ShieldCopy.unitLabel(for:)`, reused as-is in `fitTargetView`
    /// below) — this one is the Title Case button label, that one is the
    /// lowercase noun next to a live number. Kept as a fileprivate switch
    /// local to this screen rather than a fifth canonical location; the
    /// pre-existing duplication across `ShieldCopy`/
    /// `FitnessExitDecisionView`/`SessionSetupView` is flagged as an
    /// out-of-scope DRY note in task-10-report.md, not fixed here.
    fileprivate static func goalOptionLabel(for unit: FitnessGoalType) -> String {
        switch unit {
        case .steps:           return CopyBank.SetTerms.unitSteps
        case .activeCalories:  return CopyBank.SetTerms.unitCalories
        case .exerciseMinutes: return CopyBank.SetTerms.unitMinutes
        case .specificWorkout: return CopyBank.SetTerms.unitWorkouts
        }
    }

    // MARK: - fitTarget — "How much?"

    private var fitTargetView: some View {
        ZStack {
            AuditMistGround()

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { step = .fitGoal } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(AppColor.ink62)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                    Spacer()
                }

                AppText.displayTitle(CopyBank.FitnessConfig.targetHeadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.lg)

                // Task 17 §L.1(b), 2026-09-01 — `node-fitTarget.html`'s sub
                // (`data-dc-tpl="81"`), rendered here (matching the node's
                // layout position, immediately under the headline, before
                // the big-figure dial) for the first time — an oversight
                // per the delta report, no prior dated ruling covered it.
                // Same style treatment as `fitGoalView`'s `goalSub` above,
                // this screen's other sub. ALONGSIDE `changeableNote`
                // below, not replacing it — the two state different facts
                // (see `CopyBank.FitnessConfig.targetSub`'s doc comment).
                Text(CopyBank.FitnessConfig.targetSub)
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .frame(maxWidth: 330, alignment: .leading)

                Spacer().frame(height: Space.xl)

                AppText.eyebrow(Self.goalOptionLabel(for: selectedUnit))
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(Int(target).formatted())
                        .font(.custom(AppFont.blackFace, size: 52))
                        .tracking(-0.5)
                        .monospacedDigit()
                        .foregroundColor(AppColor.oxblood)
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.15), value: Int(target))
                    Text(ShieldCopy.unitLabel(for: selectedUnit.rawValue))
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink40)
                }
                .padding(.top, 4)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Target: \(Int(target)) \(ShieldCopy.unitLabel(for: selectedUnit.rawValue))")

                MetricDial(value: $target, range: targetRange, step: targetStep) {
                    TitheHaptics.tap()
                }
                .frame(height: 24)
                .padding(.top, 20)
                .accessibilityLabel("Target")
                .accessibilityValue("\(Int(target)) \(ShieldCopy.unitLabel(for: selectedUnit.rawValue))")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: target = min(targetRange.upperBound, target + targetStep)
                    case .decrement: target = max(targetRange.lowerBound, target - targetStep)
                    @unknown default: break
                    }
                }

                Text(CopyBank.FitnessConfig.changeableNote)
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.ink40)
                    .padding(.top, Space.lg)

                Spacer(minLength: Space.md)

                SolidPill(title: "Continue") {
                    OnboardingStore().saveSingleUnitFitnessGoal(type: selectedUnit, target: Int(target))
                    state.advance()
                }
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    /// This unit's range/step — `FitnessGoalPolicy.range(for:)`/`.step(for:)`
    /// (Task 10 additions), the named-mutant target: a wrong per-unit floor
    /// here is exactly what `FitnessGoalPolicyRangeTests` exists to kill.
    private var targetRange: ClosedRange<Double> { FitnessGoalPolicy.range(for: selectedUnit) }
    private var targetStep: Double { FitnessGoalPolicy.step(for: selectedUnit) }
}

// MARK: - MetricDial (slim ink track + ink knob, snapping to a step)

/// A horizontal value dial that snaps to whole `step` increments — shared by
/// every fitTarget unit. Mirrors the Screen 09 stake dial idiom on the
/// Paper ground; the caller fires a haptic tick via `onChange`.
private struct MetricDial: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double = 1
    var onChange: () -> Void = {}

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let knob: CGFloat = 20
            let usable = width - knob
            let fraction = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
            let x = usable * CGFloat(fraction)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppColor.hair)
                    .frame(height: 3)
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppColor.ink)
                    .frame(width: x + knob / 2, height: 3)
                Circle()
                    .fill(AppColor.ink)
                    .frame(width: knob, height: knob)
                    .overlay(Circle().strokeBorder(AppColor.mist, lineWidth: 3))
                    .offset(x: x)
            }
            .frame(maxHeight: .infinity, alignment: .center)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let clamped = min(max(gesture.location.x - knob / 2, 0), usable)
                        let raw = range.lowerBound + Double(clamped / usable) * (range.upperBound - range.lowerBound)
                        let snapped = (raw / step).rounded() * step
                        let bounded = min(max(snapped, range.lowerBound), range.upperBound)
                        if bounded != value {
                            value = bounded
                            onChange()
                        }
                    }
            )
        }
    }
}

#Preview {
    Screen11_FitnessConfig()
        .environmentObject(OnboardingState())
}
