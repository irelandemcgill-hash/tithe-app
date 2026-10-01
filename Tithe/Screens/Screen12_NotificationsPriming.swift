import SwiftUI

// MARK: - Screen +1 — Notifications Priming (Dev-Handoff system)
//
// SUPERSEDED 2026-08-12 (flow-permissions lane): the Notifications ask now
// lives in PermissionsSequenceView (step 2), in the D6-ruled reminders
// register — this screen's anti-gamify register ("A note when a session
// starts…") is the one D6 retired for that surface. .notifications is
// orphaned via routing with a defensive advance in the container. Physical
// removal deferred to ios-clean.
//
// Branded priming for push (anti-gamify register). Mist ground, display title,
// body, ink Allow. Self-chromed. Denial advances without retry. Copy: LOCKED.
// NotificationService auth + the "What Tithe sends" sheet preserved.

struct Screen12_NotificationsPriming: View {
    @EnvironmentObject var state: OnboardingState

    @State private var showWhatModal = false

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

                AppText.displayTitle("Tithe speaks quietly, and only when it matters.")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.lg)

                Text("A note when a session starts. A note when it ends. A line when your attention redirects somewhere worthy. Nothing more.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .frame(maxWidth: 330, alignment: .leading)

                Spacer()

                SolidPill(title: "Allow notifications") {
                    Task {
                        await NotificationService.shared.requestAuthorization()
                        state.advance()
                    }
                }
                .accessibilityHint("Requests permission to send session and redirect notifications")

                QuietAction(title: "What Tithe sends") { showWhatModal = true }
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
        .sheet(isPresented: $showWhatModal) {
            SuedeInfoSheet(
                title: "What Tithe sends",
                bullets: [
                    "Session start and end confirmations.",
                    "Redirect confirmations when your attention goes somewhere worthy.",
                    "A note when a pattern holds.",
                    "One trial reminder before your trial ends. That is all."
                ]
            )
            .titheTypeCeiling()
        }
    }
}

#Preview {
    Screen12_NotificationsPriming()
        .environmentObject(OnboardingState())
}
