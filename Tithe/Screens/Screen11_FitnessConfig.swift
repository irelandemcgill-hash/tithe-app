import SwiftUI

// MARK: - Screen 11 — Fitness Configuration (UI 2.0 "Paper" — compound goal)
//
// Conditional: shown if fitness selected. Steps is the PRIMARY daily goal
// (oxblood numeral + dial); "active minutes" is an OPTIONAL secondary the user
// can add. Persists steps + the optional active-minutes config (stepsBenchmark /
// activeMinutesEnabled / activeMinutesBenchmark) so the compound model is ready.
//
// Scope note: the consequence/debt engine that *consumes* a compound goal is
// tracked follow-up work — the single-goal engine itself is not yet wired
// (ConsequenceService.trigger passes fitnessGoal: nil; startGoalPolling is never
// invoked). This screen + its config storage are the shippable UI 2.0 piece.
//
// Design: UI 2.0 mist setup template — self-chromed, AppColor/AppFont/Space tokens.
// Copy: headline retained from prior screen; sub + secondary labels are
// PLACEHOLDERS pending CMO (the steps+active-minutes model is new).

struct Screen11_FitnessConfig: View {
    @EnvironmentObject var state: OnboardingState

    @State private var steps: Double = 5000
    @State private var activeMinutes: Double = 30
    @State private var addActiveMinutes = false

    private let stepsRange: ClosedRange<Double> =
        Double(FitnessGoalPolicy.stepsFloor)...Double(FitnessGoalPolicy.stepsCap)
    private let minutesRange: ClosedRange<Double> =
        Double(FitnessGoalPolicy.minutesFloor)...Double(FitnessGoalPolicy.minutesCap)
    private let stepIncrement: Double = 500
    private let minuteIncrement: Double = 5

    var body: some View {
        ZStack {
            AuditMistGround()

            VStack(alignment: .leading, spacing: 0) {
                // Self-chrome back chevron (matches sibling Paper setup screens).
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

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        AppText.displayTitle("Let your body unlock\nwhat your mind wants.")
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, Space.lg)

                        Text("Set your daily step goal. Add active minutes if you want a second mark to hit.")
                            .font(AppFont.body)
                            .foregroundColor(AppColor.ink62)
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 12)
                            .frame(maxWidth: 330, alignment: .leading)

                        // ── Primary: steps (the one oxblood accent) ──
                        Spacer().frame(height: Space.xl)

                        AppText.eyebrow("Daily step goal")
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(Int(steps).formatted())
                                .font(.custom(AppFont.blackFace, size: 52))
                                .tracking(-0.5)
                                .monospacedDigit()
                                .foregroundColor(AppColor.oxblood)
                                .contentTransition(.numericText())
                                .animation(.easeOut(duration: 0.15), value: Int(steps))
                            Text("steps")
                                .font(AppFont.body)
                                .foregroundColor(AppColor.ink40)
                        }
                        .padding(.top, 4)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Daily step goal: \(Int(steps)) steps")

                        MetricDial(value: $steps, range: stepsRange, step: stepIncrement) {
                            TitheHaptics.tap()
                        }
                        .frame(height: 24)
                        .padding(.top, 20)
                        .accessibilityLabel("Daily step goal")
                        .accessibilityValue("\(Int(steps)) steps")
                        .accessibilityAdjustableAction { direction in
                            switch direction {
                            case .increment: steps = min(stepsRange.upperBound, steps + stepIncrement)
                            case .decrement: steps = max(stepsRange.lowerBound, steps - stepIncrement)
                            @unknown default: break
                            }
                        }

                        // ── Secondary: optional active minutes ──
                        Spacer().frame(height: Space.xl)
                        Rectangle().fill(AppColor.hair).frame(height: 1)

                        Toggle(isOn: $addActiveMinutes.animation(.easeOut(duration: 0.2))) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Add active minutes")
                                    .font(AppFont.labelStrong)
                                    .foregroundColor(AppColor.ink)
                                Text("A second goal to clear, alongside steps.")
                                    .font(AppFont.bodySmall)
                                    .foregroundColor(AppColor.ink40)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .tint(AppColor.ink)
                        .padding(.vertical, 14)

                        if addActiveMinutes {
                            VStack(alignment: .leading, spacing: 0) {
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Text("\(Int(activeMinutes))")
                                        .font(.custom(AppFont.blackFace, size: 34))
                                        .monospacedDigit()
                                        .foregroundColor(AppColor.ink)
                                        .contentTransition(.numericText())
                                        .animation(.easeOut(duration: 0.15), value: Int(activeMinutes))
                                    Text("active minutes")
                                        .font(AppFont.body)
                                        .foregroundColor(AppColor.ink40)
                                }
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("Active minutes goal: \(Int(activeMinutes)) minutes")

                                MetricDial(value: $activeMinutes, range: minutesRange, step: minuteIncrement) {
                                    TitheHaptics.tap()
                                }
                                .frame(height: 24)
                                .padding(.top, 16)
                                .accessibilityLabel("Active minutes goal")
                                .accessibilityValue("\(Int(activeMinutes)) minutes")
                                .accessibilityAdjustableAction { direction in
                                    switch direction {
                                    case .increment: activeMinutes = min(minutesRange.upperBound, activeMinutes + minuteIncrement)
                                    case .decrement: activeMinutes = max(minutesRange.lowerBound, activeMinutes - minuteIncrement)
                                    @unknown default: break
                                    }
                                }
                            }
                            .transition(.opacity)
                        }

                        Text("Changeable in Settings.")
                            .font(AppFont.bodySmall)
                            .foregroundColor(AppColor.ink40)
                            .padding(.top, Space.lg)
                    }
                    .padding(.bottom, Space.lg)
                }

                Spacer(minLength: Space.md)

                SolidPill(title: "Continue") {
                    state.stepsBenchmark = Int(steps)
                    state.activeMinutesEnabled = addActiveMinutes
                    if addActiveMinutes {
                        state.activeMinutesBenchmark = Int(activeMinutes)
                    }
                    state.advance()
                }
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            steps = Double(state.stepsBenchmark)
            addActiveMinutes = state.activeMinutesEnabled
            activeMinutes = Double(state.activeMinutesBenchmark)
        }
    }
}

// MARK: - MetricDial (slim ink track + ink knob, snapping to a step)

/// A horizontal value dial that snaps to whole `step` increments — the steps and
/// active-minutes goals share it. Mirrors the Screen 09 stake dial idiom on the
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
