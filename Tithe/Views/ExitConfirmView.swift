import SwiftUI

// MARK: - ExitConfirmView (UI 2.0 — "14 Exit confirm", cream ground)
//
// The financial gate of the two-gate early-exit flow. Shown for
// SessionService.phase == .earlyExitConfirm — AFTER the user slid to "Step away"
// on 13, BEFORE any money moves. The exact consequence is named in the lone
// oxblood numeral; "Confirm and step away" is the point of no return
// (confirmTitheAndExit), "Go back" resumes the session (reapplyShields).
// Nothing has been charged or recorded until "Confirm and step away".

struct ExitConfirmView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// The money numeral lands as a deliberate focal beat — scales in from 0.96
    /// and resolves out of a brief blur (never from nothing), drawing the eye to
    /// the consequence. Visual only; the settle logic is unchanged.
    @State private var amountShown = false

    /// "$5.00" — the precise amount, two decimals (this is the money moment).
    private var amountText: String {
        String(format: "$%.2f", onboardingState.titheAmount)
    }

    /// Trailing label beside the amount, method-aware.
    private var destinationTrailer: String {
        switch onboardingState.selectedMethod {
        case .future:
            // The member's own name for the destination, when she has named
            // it (founder-approved display wiring, 2026-07). Fallback is the
            // shipped line, verbatim — members who never name see no change.
            if let name = OnboardingStore().loadDestinationName() {
                return "to\n\(name)"
            }
            return "to your\nFuture"
        case .cause:  return "to\n\(onboardingState.selectedCharity?.name ?? "your cause")"
        default:      return ""
        }
    }

    /// Settlement copy, method-aware.
    ///
    /// Enumerated exhaustively rather than `default:`-ed so a fourth method has to
    /// be given a line here instead of silently inheriting someone else's.
    private var settleCopy: String {
        switch onboardingState.selectedMethod {
        case .future:
            // Left as-is deliberately (founder, 2026-07-31). Under self-transfer
            // Tithe initiates nothing, so "settles in 1 to 3 business days" is not
            // true either — but the honest sentence depends on the self-transfer
            // flow (open bank → move → attest → Plaid verifies), and that UI does
            // not exist yet. Savings is dark at launch. Write this line with the
            // screen, not before it.
            return "Settles to your linked account in 1 to 3 business days. You'll get a confirmation when it does."
        case .cause:
            // Was "Goes to your chosen cause in 1 to 3 business days." Nothing takes
            // days: Every.org resolves through the deep link during the session, and
            // ConsequenceService records `.owed` if the member has not finished
            // inside five minutes (donationTimeoutInterval = 300). The old line also
            // contradicted ConsequenceConfirmationView — "the donation is complete."
            // on the very next screen — leaving members waiting days for a
            // confirmation they had already been given.
            return "You'll finish this with Every.org in a moment. It's done as soon as you are."
        case .wellbeing, .none:
            // Unreachable. Wellbeing never reaches the money exit screen: it routes
            // through FitnessExitDecisionView, where breaking a session rolls the
            // fitness goal forward instead of moving money (founder-confirmed
            // 2026-07-31). This previously fell into `default:` and promised "Your
            // tithe is on its way… when it settles" — a settlement that would never
            // happen, on a path where no money exists. Empty rather than invented,
            // matching `destinationTrailer` above.
            return ""
        }
    }

    var body: some View {
        ZStack {
            AppGradient.creamWarm.ignoresSafeArea()

            // Scroll container (2026-07-06 QA finding 1): at AX5 the fixed
            // layout clipped BOTH actions off-screen — a member at the largest
            // type size could neither confirm nor decline on the money screen.
            // minHeight pins the content to the viewport at standard sizes so
            // the Spacers keep today's exact composition (basedOnSize = no
            // scroll, no bounce there); at accessibility sizes the content
            // grows past the viewport and simply scrolls.
            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    exitConfirmContent
                        .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .onAppear {
            guard !amountShown else { return }
            if reduceMotion { amountShown = true; return }
            // The number arrives a beat after the screen settles — deliberate,
            // matching the gravity of the money moment (drawer curve, slow).
            withAnimation(AppMotion.cover.delay(0.3)) { amountShown = true }
        }
    }

    private var exitConfirmContent: some View {
            VStack(alignment: .leading, spacing: 0) {
                AppText.displayTitle("Your tithe is due.")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.top)

                Spacer()

                // The amount — the lone oxblood accent. At accessibility text
                // sizes the baseline HStack would collide/clip (a fixed 56pt
                // numeral beside an unbounded destination), so the layout goes
                // vertical there (2026-07 hardening, founder-approved batch).
                let amountLayout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
                amountLayout {
                    Text(amountText)
                        .font(.custom(AppFont.blackFace, size: 56))
                        .tracking(-1.0)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundColor(AppColor.oxblood)
                    Text(destinationTrailer)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .scaleEffect(amountShown ? 1 : 0.96, anchor: .leading)
                .blur(radius: amountShown ? 0 : 5)
                .opacity(amountShown ? 1 : 0)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(amountText) \(destinationTrailer.replacingOccurrences(of: "\n", with: " "))")

                Text(settleCopy)
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 320, alignment: .leading)
                    .padding(.top, 18)

                Text("You set this price. We're just keeping your word.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 320, alignment: .leading)
                    .padding(.top, 18)

                Spacer()

                SolidPill(title: "Confirm and step away") {
                    sessionService.confirmTitheAndExit()
                }
                .accessibilityHint("Moves \(amountText) and ends your session")

                QuietAction(title: "Go back") {
                    sessionService.reapplyShields()
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Space.xs)
                .padding(.bottom, Space.xxl)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)
    }
}

#Preview {
    ExitConfirmView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
}
