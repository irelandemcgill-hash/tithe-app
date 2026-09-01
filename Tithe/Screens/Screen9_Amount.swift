import SwiftUI

// MARK: - Screen 09 — Set your Tithe. (Onboarding Redesign Task 9 — suede
// token family, spec §3/§4)
//
// Suede wash ground, left-aligned. The stake is the hero: a rouge $ amount
// (the one accent — this is the money moment), a slim ink dial with a
// rouge knob that snaps to whole dollars with a haptic tick at each $5.
// Self-chromed. Amount + dial LOGIC preserved byte-for-byte (hard
// constraint: TitheAmountPolicy untouched) — this task restyled only the
// visual treatment, onto the `TitheColors`/`TitheTypography` suede ramp
// that Task 7 (audit restyle) already established as this app's light
// onboarding family, in place of the pre-redesign `AppColor`/`AppFont`.
//
// DATED CORRECTION, Task 17 §L.1(a), 2026-09-01: the headline/sub below
// now render `CopyBank.OnboardingRedesignAmount.headline`/`.sub` — the
// node's own copy — superseding the 2026-07-31 founder ruling recorded in
// the retained paragraphs immediately below (kept in place, not deleted,
// as the record of the ruling this correction supersedes). Register §L.1's
// 2026-09-01 corrections drop re-confirms `node-amountFuture.html`/
// `node-amountCause.html` with no carve-out for this screen, closing the
// "flagged for founder review, not silently decided" loop those paragraphs
// left open — see `CopyBank.swift`'s matching dated correction (above its
// `FutureRail` header comment) for the full ruling history. FOUNDER VETO
// WINDOW OPEN on this exact point: the regression pin that guarded the
// 2026-07-31 wording (`FuturePhilanthropyRailsCopyTests
// .testAmountScreenHeadlineIsUnchangedByTheRestyle`) is retargeted, not
// deleted, to guard the new pair instead — a veto reverts that pin and
// this screen's two `Text(...)` calls to the prior literals, a one-string
// swap, not an archaeology exercise.
//
// COPY, DELIBERATELY UNCHANGED (original Task 9 record, now superseded —
// see the dated correction above): the design spec's §3 names the node's
// own headline for the Future rail money moment as this screen's locked
// copy, and this task's own hard constraint scopes "Screen9_Amount gets
// that headline's visual treatment ONLY" — read here as scoping that
// instruction to the restyle below, not as authorization to overwrite the
// founder ruling immediately below this comment. That ruling is dated
// AFTER this screen shipped and reasoned specifically about why the
// node's headline does not belong on THIS screen; nothing in this task's
// brief or the design spec's rulings (§2) revisits or supersedes it by
// name. Flagged for founder review in task-9-report.md; not silently
// decided either way.
//
// Founder ruling 2026-07-31 (superseded 2026-09-01, see above): the
// node's locked headline for this beat was replaced with a question —
// what the value of this time was to the member, phrased in five words
// ending in a question mark.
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
// quotes it is a sweep, not a one-line edit. (No longer load-bearing
// for the current headline/sub, which carry no apostrophe — kept for
// the retained record above and in case the founder veto restores them.)

struct Screen9_Amount: View {
    @EnvironmentObject var state: OnboardingState

    @State private var amount: Double = TitheAmountPolicy.floor
    @State private var lastTickValue: Int = Int(TitheAmountPolicy.floor)

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { state.goBack() } label: {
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

                Text(CopyBank.OnboardingRedesignAmount.headline)
                    .font(TitheTypography.suedeTitleEmphatic)
                    .tracking(-0.3)
                    .foregroundColor(TitheColors.espressoDeep)
                    .padding(.top, Space.lg)

                // Opened "Your attention has always had a price." — verbatim the first
                // sentence of Screen5B_HowItWorks' headline, eight screens earlier.
                // Cut 2026-07-31 (founder). Once the headline above became a question,
                // the sentence was doing no work: it re-taught a premise the member had
                // already been given, and restating it at the money moment makes the
                // moment smaller. The setup lives on 05B; this screen collects.
                //
                // Task 17 §L.1(a), 2026-09-01: the headline is no longer a question
                // (see file header's dated correction), so the rationale above is
                // historical — retained rather than deleted, per house convention, as
                // the record of why the prior sub was cut. The sub now rendered is
                // the node's own, `CopyBank.OnboardingRedesignAmount.sub`.
                Text(CopyBank.OnboardingRedesignAmount.sub)
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .frame(maxWidth: 300, alignment: .leading)

                Spacer(minLength: Space.lg)

                // The stake — rouge, the one accent on this screen.
                Text("Amount per session break")
                    .font(TitheTypography.suedeKicker)
                    .tracking(3.2)
                    .textCase(.uppercase)
                    .foregroundColor(TitheColors.ink45)
                Text("$\(Int(amount))")
                    .font(TitheTypography.suedeStakeAmount)
                    .tracking(-0.9)
                    .monospacedDigit()
                    .foregroundColor(TitheColors.rouge)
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
                    case .increment: amount = TitheAmountPolicy.clamp(amount + 5)
                    case .decrement: amount = TitheAmountPolicy.clamp(amount - 5)
                    @unknown default: break
                    }
                }

                Text("Enough to sting. Not enough to break you.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .padding(.top, 8)
                Text("From $10 to $200.")
                    .font(TitheTypography.suedeMicro)
                    .foregroundColor(TitheColors.ink45)
                    .padding(.top, 5)

                Spacer()

                Text("This is your default. You can adjust it before any commitment.")
                    .font(TitheTypography.suedeMicro)
                    .foregroundColor(TitheColors.ink45)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)

                // .bone — "the stake screen" (TitheSuedeBackground.swift's own
                // doc comment on TitheSuedeCTA.Kind), purpose-built for this CTA.
                TitheSuedeCTA(title: "Continue", kind: .bone) {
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

// MARK: - StakeDial (slim ink track + rouge knob, whole-dollar snapping)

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
                    .fill(TitheColors.inkLine)
                    .frame(height: 3)
                RoundedRectangle(cornerRadius: 2)
                    .fill(TitheColors.inkControl)
                    .frame(width: x + knob / 2, height: 3)
                // Rouge knob with its own dark-red ring — TitheColors.stakeKnobBorder's
                // own doc comment, purpose-built for this exact control.
                Circle()
                    .fill(TitheColors.rouge)
                    .frame(width: knob, height: knob)
                    .overlay(Circle().strokeBorder(TitheColors.stakeKnobBorder.opacity(0.4), lineWidth: 3))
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
