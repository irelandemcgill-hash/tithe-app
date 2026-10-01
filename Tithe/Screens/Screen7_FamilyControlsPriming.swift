import SwiftUI

// MARK: - Screen 07 — Permission Priming (Dev-Handoff system)
//
// SUPERSEDED 2026-08-12 (flow-permissions lane): the .familyControls slot now
// mounts PermissionsSequenceView (flow board "Tithe Permissions"), which
// carries this screen's ask as step 1 and its 07b denied surface as the
// step-1 alert (same FocusAuthorizationService flow, same
// CopyBank.ScreenTimeFailure copy source). Nothing mounts this view anymore;
// physical removal deferred to ios-clean. NOTE: 07b's "Continue without
// blocking" affordance is founder-open (B10) — the comp hides Later on step 1,
// so the sequence ships without it; this file remains the reference.
//
// Branded framing for the Family Controls system permission, on the mist
// instrument ground: display title, body, a NoteBlock (radical transparency:
// what it does / can't), ink Continue. Self-chromed. The iOS Screen Time consent
// sheet appears on Continue (system chrome, not restyled).
// KEPT (compliance-first): the "Why this matters" 3-strike disclosure sheet and
// the "Not now" escape. If denied, shows the recovery screen (07b) — never a dead
// end. Copy: LOCKED headline/body; NoteBlock transparency copy from the mockup
// (flagged for CMO). Auth logic unchanged.

struct Screen7_FamilyControlsPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showWhyModal = false
    @State private var showDeniedRecovery = false
    @State private var permissionRequested = false

    var body: some View {
        ZStack {
            AuditMistGround()

            if showDeniedRecovery {
                deniedRecoveryView.transition(.opacity)
            } else {
                primingView.transition(.opacity)
            }
        }
        .sheet(isPresented: $showWhyModal) {
            SuedeInfoSheet(
                title: "Why this matters",
                bullets: [
                    "Tithe uses Apple's Screen Time framework to block apps during your focus sessions.",
                    "Your blocked-app selections stay on your device. Tithe never sees them, and they are never shared with any third party.",
                    "Revoking this permission during an active session counts as a strike. After three strikes, your Tithe membership is revoked.",
                    "You can revoke it anytime in Settings."
                ]
            )
            .titheTypeCeiling()
        }
    }

    private var backChevron: some View {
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
    }

    // MARK: - Priming (07)

    private var primingView: some View {
        VStack(alignment: .leading, spacing: 0) {
            backChevron

            AppText.displayTitle("One quick step.")
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Space.lg)

            Text("Tithe needs access to Screen Time to keep your chosen apps quiet during your commitment. Tap Allow on the next screen.")
                .font(AppFont.body)
                .foregroundColor(AppColor.ink62)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .frame(maxWidth: 330, alignment: .leading)

            NoteBlock(items: [
                .init(key: "What it does", value: "Pauses the apps you pick, only while a session is running."),
                .init(key: "What it can't", value: "Read your messages, your content, or anything you do elsewhere."),
            ])
            .padding(.top, Space.lg)

            Spacer()

            SolidPill(title: "Continue") {
                permissionRequested = true
                Task {
                    await focusAuthService.requestAuthorization()
                    if focusAuthService.isAuthorized {
                        state.advance()
                    } else {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) {
                            showDeniedRecovery = true
                        }
                    }
                }
            }

            QuietAction(title: "Why this matters") { showWhyModal = true }
                .frame(maxWidth: .infinity)
            QuietAction(title: "Not now") { state.advance() }
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.top)
        .padding(.bottom, Space.xxl)
    }

    // MARK: - Denied Recovery (07b)

    /// The bucket 07b is dressing. Absent a published failure the screen keeps its
    /// shipped `.cancelled` face, which is what every failure used to show.
    private var failure: FocusAuthorizationFailure {
        focusAuthService.lastFailure ?? .cancelled
    }

    /// 07b's body. `.cancelled` keeps the shipped three-fragment composition with
    /// its single oxblood accent (per mockup 07b). The other buckets have no
    /// accent phrase and render as one run.
    private var recoveryBody: Text {
        guard failure == .cancelled else {
            return Text(CopyBank.ScreenTimeFailure.body(for: failure))
                .foregroundColor(AppColor.ink62)
        }
        return Text(CopyBank.ScreenTimeFailure.cancelledBodyLead)
            .foregroundColor(AppColor.ink62)
            + Text(CopyBank.ScreenTimeFailure.cancelledBodyAccent)
            .foregroundColor(AppColor.oxblood)
            + Text(CopyBank.ScreenTimeFailure.cancelledBodyTail)
            .foregroundColor(AppColor.ink62)
    }

    private var deniedRecoveryView: some View {
        VStack(alignment: .leading, spacing: 0) {
            backChevron

            AppText.displayTitle(CopyBank.ScreenTimeFailure.headline(for: failure))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 320, alignment: .leading)
                .padding(.top, Space.lg)

            recoveryBody
                .font(AppFont.body)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
                .frame(maxWidth: 330, alignment: .leading)

            Text(CopyBank.ScreenTimeFailure.settingsHint(for: failure))
                .font(AppFont.bodySmall)
                .foregroundColor(AppColor.ink40)
                .padding(.top, 20)

            Spacer()

            SolidPill(title: "Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }

            QuietAction(title: "Try again") {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) {
                    showDeniedRecovery = false
                }
            }
            .frame(maxWidth: .infinity)
            QuietAction(title: "Continue without blocking") { state.advance() }
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.top)
        .padding(.bottom, Space.xxl)
    }
}

#Preview {
    Screen7_FamilyControlsPriming()
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
