import SwiftUI

// MARK: - Screen 9 — Your Tithe (design 09, suede moment screen)
// The stake. Centered composition — a deliberate break from the left-aligned
// moment screens: the number is the point. Custom dial per design §B 09
// (ink track, rouge knob, whole-dollar snapping, haptic tick at $5).
// Ground: suede wash. Copy: LOCKED v2 doc ("Set your tithe." + body + helper
// + default note). Conditional: savings/charity only — fitness skips.

struct Screen9_Amount: View {
    @EnvironmentObject var state: OnboardingState

    @State private var amount: Double = 10
    @State private var lastTickValue: Int = 10

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(spacing: 0) {
                Spacer().frame(height: 110)

                Text("Set your tithe.")
                    .font(TitheTypography.suedeMomentLarge)
                    .tracking(-1.3)
                    .foregroundColor(TitheColors.espressoDeep)

                // The stake — $ rides high beside the numeral.
                HStack(alignment: .top, spacing: 2) {
                    Text("$")
                        .font(Font.custom("Figtree-Bold", size: 38, relativeTo: .largeTitle))
                        .foregroundColor(TitheColors.espressoDeep)
                        .padding(.top, 12)
                    Text("\(Int(amount))")
                        .font(TitheTypography.suedeStakeAmount)
                        .tracking(-3.7)
                        .monospacedDigit()
                        .foregroundColor(TitheColors.espressoDeep)
                        .contentTransition(.numericText())
                        .animation(TitheAnimation.quick, value: Int(amount))
                }
                .padding(.top, 30)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Tithe amount: \(Int(amount)) dollars")

                Text("Your attention has always had a price. This is the first time you're setting the value.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .multilineTextAlignment(.center)
                    .lineSpacing(7)
                    .padding(.top, 12)
                    .frame(maxWidth: 300)
                    .fixedSize(horizontal: false, vertical: true)

                // Dial
                VStack(spacing: 13) {
                    StakeDial(value: $amount, range: 1...100) { newValue in
                        if newValue % 5 == 0 && newValue != lastTickValue {
                            TitheHaptics.tap()
                            lastTickValue = newValue
                        }
                    }
                    .frame(height: 30)
                    .accessibilityLabel("Tithe amount")
                    .accessibilityValue("$\(Int(amount))")
                    .accessibilityAdjustableAction { direction in
                        switch direction {
                        case .increment: amount = min(100, amount + 1)
                        case .decrement: amount = max(1, amount - 1)
                        @unknown default: break
                        }
                    }

                    HStack {
                        Text("$1")
                        Spacer()
                        Text("$100")
                    }
                    .font(Font.custom("Inter18pt-Medium", size: 16, relativeTo: .callout))
                    .foregroundColor(TitheColors.espressoDeep.opacity(TitheOpacity.half))
                    .accessibilityHidden(true)
                }
                .frame(maxWidth: 300)
                .padding(.top, 34)

                // Helper — understated (designer: small, grey, italic).
                Text("Enough to sting. Not enough to break you.")
                    .font(Font.custom("Inter18pt-Italic", size: 12.5, relativeTo: .caption))
                    .foregroundColor(TitheColors.ink45)
                    .padding(.top, 22)

                Spacer()

                // Default note — locked micro.
                Text("This is your default. You can adjust it before any commitment.")
                    .font(Font.custom("Inter18pt-Regular", size: 13, relativeTo: .footnote))
                    .foregroundColor(TitheColors.ink45)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 16)
                    .padding(.horizontal, 22)

                TitheSuedeCTA(title: "Continue", kind: .bone) {
                    state.titheAmount = amount
                    state.advance()
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            amount = state.titheAmount
            lastTickValue = Int(state.titheAmount)
        }
    }
}

// MARK: - StakeDial
//
// The design's custom slider: slim ink track (h5 r3), ink fill, rouge knob
// (30pt, dark-red hairline, lifted). Snaps to whole dollars.
private struct StakeDial: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var onChange: (Int) -> Void = { _ in }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let knob: CGFloat = 30
            let usable = width - knob
            let fraction = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
            let x = usable * CGFloat(fraction)

            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: 3)
                    .fill(TitheColors.espressoDeep.opacity(0.16))
                    .frame(height: 5)

                // Fill
                RoundedRectangle(cornerRadius: 3)
                    .fill(TitheColors.espressoDeep)
                    .frame(width: x + knob / 2, height: 5)

                // Knob
                Circle()
                    .fill(TitheColors.rouge)
                    .frame(width: knob, height: knob)
                    .overlay(
                        Circle().strokeBorder(TitheColors.stakeKnobBorder.opacity(0.4), lineWidth: 1)
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.32), lineWidth: 1)
                            .padding(1)
                            .mask(
                                LinearGradient(
                                    colors: [.white, .clear],
                                    startPoint: .top, endPoint: .center
                                )
                            )
                    )
                    .shadow(color: TitheColors.espressoDeep.opacity(0.3), radius: 3, x: 0, y: 2)
                    .offset(x: x)
            }
            .frame(maxHeight: .infinity, alignment: .center)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let clamped = min(max(gesture.location.x - knob / 2, 0), usable)
                        let raw = range.lowerBound + Double(clamped / usable) * (range.upperBound - range.lowerBound)
                        let snapped = raw.rounded()
                        if snapped != value {
                            value = snapped
                            onChange(Int(snapped))
                        }
                    }
            )
        }
    }
}

#Preview {
    Screen9_Amount()
        .environmentObject(OnboardingState())
}
