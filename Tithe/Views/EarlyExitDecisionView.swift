import SwiftUI

// MARK: - EarlyExitDecisionView (Gate 2 — UI 2.0 "13 Exit warning", sky ground)
//
// Shown when SessionService.phase == .earlyExitPending (the user tapped "Step away"
// in ActiveSessionView). The money-moment safety screen: the lone oxblood accent is
// the consequence phrase, and confirming requires a deliberate SlideToAct — tap
// "Keep going" to stay (reapplyShields) or slide to "Step away" (confirmEarlyExit).
// All exit logic is unchanged from the prior implementation.

struct EarlyExitDecisionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    /// Whole minutes still on the clock (ceil) — "X MINUTES LEFT."
    private var minutesLeft: Int { (max(0, sessionService.remainingSeconds) + 59) / 60 }

    var body: some View {
        ZStack {
            AppColor.sky.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    // TitheLogo (tightly-cropped) renders at header size; the official
                    // Wordmark SVG collapses to nothing at 16pt (see PageHeader).
                    Image("TitheLogo")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 14)
                        .foregroundColor(AppColor.ink)
                        .accessibilityLabel("Tithe")
                    Spacer()
                }
                .padding(.top, Space.top)

                Spacer()

                VStack(alignment: .leading, spacing: 0) {
                    AppText.eyebrow("You're about to step away", color: AppColor.ink40)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    AppText.displayHero("\(minutesLeft) minutes left.", color: AppColor.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, Space.sm)

                    warningBody
                        .padding(.top, 16)

                    if focusAuthService.strikeCount > 0 {
                        Text("Exit \(focusAuthService.strikeCount) of 3 this session.")
                            .font(AppFont.bodySmall)
                            .foregroundColor(AppColor.ink62)
                            .padding(.top, 12)
                    }

                    dashedTrack
                        .padding(.top, Space.lg)

                    SlideToAct(
                        onKeepGoing: { sessionService.reapplyShields() },
                        onStepAway: { sessionService.confirmEarlyExit() }
                    )
                    .padding(.top, Space.md)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
    }

    // MARK: - Warning body (the lone oxblood accent is the consequence)

    @ViewBuilder
    private var warningBody: some View {
        let amount = Int(onboardingState.titheAmount)
        let body: Text = {
            switch onboardingState.selectedMethod {
            case .future:
                return Text("Go now and ").foregroundColor(AppColor.ink62)
                    + Text("$\(amount) moves to your Future").foregroundColor(AppColor.oxblood)
                    + Text(". Stay with it, and nothing moves.").foregroundColor(AppColor.ink62)
            case .cause:
                let cause = onboardingState.selectedCharity?.name ?? "your cause"
                return Text("Go now and ").foregroundColor(AppColor.ink62)
                    + Text("$\(amount) moves to \(cause)").foregroundColor(AppColor.oxblood)
                    + Text(". Stay with it, and nothing moves.").foregroundColor(AppColor.ink62)
            case .wellbeing:
                return Text("Go now and you owe the work. Stay with it, and nothing's owed.")
                    .foregroundColor(AppColor.ink62)
            case .none:
                return Text("Go now and your tithe moves. Stay with it, and nothing moves.")
                    .foregroundColor(AppColor.ink62)
            }
        }()

        body
            .font(AppFont.body)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 320, alignment: .leading)
    }

    // MARK: - Dashed track (decorative — the slide runway)

    private var dashedTrack: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(height: 2)
            .overlay(
                GeometryReader { geo in
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 1))
                        path.addLine(to: CGPoint(x: geo.size.width, y: 1))
                    }
                    .stroke(
                        AppColor.ink.opacity(0.22),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [7, 9])
                    )
                }
            )
            .accessibilityHidden(true)
    }
}

// MARK: - Preview

#Preview {
    EarlyExitDecisionView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
