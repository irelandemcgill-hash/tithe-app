import SwiftUI

// MARK: - Screen 09 — What's it worth? (Dev-Handoff system — the money moment)
//
// Mist ground, left-aligned. The stake is the hero: an oxblood $ amount (the one
// accent — this is the money moment), a slim ink dial that snaps to whole dollars
// with a haptic tick at each $5. Self-chromed. Copy: LOCKED v2 doc. Conditional:
// savings/charity only — fitness skips. Amount + dial logic preserved.

struct Screen9_Amount: View {
    @EnvironmentObject var state: OnboardingState

    @State private var amount: Double = TitheAmountPolicy.floor
    @State private var lastTickValue: Int = Int(TitheAmountPolicy.floor)

    var body: some View {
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

                // Founder ruling 2026-07-31: "Set your Tithe." → "What's it worth?"
                //
                // Was the only imperative in an onboarding sequence that otherwise
                // asks — screen 05 opens "What do you value?", and 05B closes on
                // "Now you decide what it's worth." This screen is where that
                // question gets a number, so it asks it rather than instructing.
                //
                // Placed here, not on Screen9B's destination picker (the line's
                // first candidate home): 9B is reached only when selectedMethod
                // == .future (OnboardingState.nextScreen(after: .amount)), and
                // savings is dark at launch — no member would have read it. This
                // screen is on both the savings and charity paths.
                //
                // ASCII apostrophe, matching every shipped display title in the app
                // (Screen3_SignIn "you've", Screen5B_HowItWorks "it's" — the latter
                // is the same component at the same size and already ships). There
                // are zero U+2019 characters in Screens/; the curly-quote fix from
                // this period was on the website, a different font stack. Do not
                // "smarten" this one in isolation — if the app moves to typographic
                // quotes it is a sweep, not a one-line edit.
                AppText.displayTitle("What's it worth?")
                    .padding(.top, Space.lg)

                // Opened "Your attention has always had a price." — verbatim the first
                // sentence of Screen5B_HowItWorks' headline, eight screens earlier.
                // Cut 2026-07-31 (founder). Once the headline above became a question,
                // the sentence was doing no work: it re-taught a premise the member had
                // already been given, and restating it at the money moment makes the
                // moment smaller. The setup lives on 05B; this screen collects.
                Text("This is the first time you're setting the value.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .frame(maxWidth: 300, alignment: .leading)

                Spacer(minLength: Space.lg)

                // The stake — oxblood, the one accent on this screen.
                AppText.eyebrow("Amount per session break")
                Text("$\(Int(amount))")
                    .font(.custom(AppFont.blackFace, size: 58))
                    .tracking(-0.58)
                    .monospacedDigit()
                    .foregroundColor(AppColor.oxblood)
                    .contentTransition(.numericText())
                    .animation(.easeOut(duration: 0.15), value: Int(amount))
                    .padding(.top, 4)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Tithe amount: \(Int(amount)) dollars")

                // Range is TitheAmountPolicy (floor $10 / cap $200 — Decision
                // #16 and founder ruling F2a). Both bounds are product rules;
                // no server ceiling mirrors the cap today (see
                // TitheAmountPolicy for why, and where it lands).
                StakeDial(value: $amount, range: TitheAmountPolicy.floor...TitheAmountPolicy.cap) { newValue in
                    if newValue % 5 == 0 && newValue != lastTickValue {
                        TitheHaptics.tap()
                        lastTickValue = newValue
                    }
                }
                // 44pt drag/tap target (the track + knob visual stays centered
                // at its former size; contentShape fills the frame). Top paddings
                // here and below shed 10pt each to keep the visual rhythm.
                .frame(height: 44)
                .padding(.top, 14)
                .accessibilityLabel("Tithe amount")
                .accessibilityValue("$\(Int(amount))")
                // Adjustable step is $5, matching the haptic tick: over the
                // $10-$200 range that is 38 swipes end to end for a VoiceOver
                // member, where a $1 step would be 190 (build-16 sweep,
                // design lens).
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: amount = min(TitheAmountPolicy.cap, amount + 5)
                    case .decrement: amount = max(TitheAmountPolicy.floor, amount - 5)
                    @unknown default: break
                    }
                }

                Text("Enough to sting. Not enough to break you.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .padding(.top, 8)
                Text("From $10 to $200.")
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.ink40)
                    .padding(.top, 5)

                Spacer()

                Text("This is your default. You can adjust it before any commitment.")
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.ink40)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)

                SolidPill(title: "Continue") {
                    state.titheAmount = amount
                    state.advance()
                }
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            amount = state.titheAmount
            lastTickValue = Int(state.titheAmount)
        }
    }
}

// MARK: - StakeDial (slim ink track + ink knob, whole-dollar snapping)

private struct StakeDial: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var onChange: (Int) -> Void = { _ in }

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
