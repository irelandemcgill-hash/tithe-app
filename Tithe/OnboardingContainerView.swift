import SwiftUI

struct OnboardingContainerView: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .top) {
            // Screen content
            Group {
                switch state.currentScreen {
                case .thesis:
                    Screen1_Thesis()
                case .problem:
                    Screen2_Problem()
                case .tagline:
                    Screen4_Tagline()
                case .intent:
                    Screen5_Intent()
                case .howItWorks:
                    Screen5B_HowItWorks()
                case .redirect:
                    Screen6_Redirect()
                case .pathConcrete:
                    Screen6B_PathConcrete()
                case .theDeal:
                    Screen6C_TheDeal()
                case .algorithmAudit:
                    AuditFlowView(
                        onComplete: { state.advance() },
                        onSkip: { state.skipAlgorithmAudit() }
                    )
                case .familyControls:
                    // Flow board "Tithe Permissions" (2026-08-12): the three
                    // permission asks + connected checklist in ONE sequence at
                    // the old Screen7 slot. Screen7_FamilyControlsPriming,
                    // Screen12_NotificationsPriming and Screen10_HealthKitPriming
                    // are superseded surfaces (auth flows unchanged); the two
                    // standalone cases below are orphaned via routing.
                    PermissionsSequenceView()
                case .appSelection:
                    Screen8_AppSelection()
                case .signIn:
                    Screen3_SignIn()
                case .amount:
                    Screen9_Amount()
                case .kycCollection:
                    // Screen 9A (legal address / DOB / SSN last-4) was DELETED
                    // post-pivot. The self-transfer architecture never needs KYC —
                    // the member moves their own money and Tithe is not a money
                    // transmitter — and shipping an unused identity-collection
                    // surface undercuts the data-minimisation posture recorded in
                    // DECISIONS-2026-07-07.
                    //
                    // The ENUM CASE is deliberately retained: OnboardingScreen
                    // rawValues are frozen because forward/back navigation uses
                    // `rawValue ± 1` (OnboardingState:483, :526). The cut `.intent`
                    // case is kept for the same reason.
                    //
                    // Defensive only — nothing routes here anymore. If something
                    // ever does, move on rather than strand the member on a blank
                    // screen. `nextScreen(after: .kycCollection)` already returns
                    // `.linkAccounts`.
                    Color.clear.onAppear { state.advance() }
                case .linkAccounts:
                    Screen9B_LinkAccounts()
                case .healthKitPriming:
                    // ORPHANED via routing (2026-08-12, flow-permissions lane):
                    // the Health ask moved into PermissionsSequenceView at the
                    // .familyControls slot. Enum case retained (rawValues are
                    // frozen — forward/back navigation uses rawValue ± 1); the
                    // .kycCollection defensive pattern keeps a stray entry from
                    // stranding a member. Screen file removal deferred to
                    // ios-clean.
                    Color.clear.onAppear { state.advance() }
                case .fitnessConfig:
                    Screen11_FitnessConfig()
                case .notifications:
                    // ORPHANED via routing (2026-08-12, flow-permissions lane):
                    // the Notifications ask moved into PermissionsSequenceView
                    // at the .familyControls slot. Same retention rationale as
                    // .healthKitPriming above.
                    Color.clear.onAppear { state.advance() }
                case .paywall:
                    Screen13_Paywall()
                case .startingSchedule:
                    StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })
                case .celebration:
                    Screen14_Celebration()
                case .charityPicker:
                    // .cause flow: amount → charityPicker → notifications
                    // (build 23 — closes the nil-charity P0; see the screen's
                    // header comment in Screen6_Redirect.swift).
                    Screen9C_CharityPicker()
                case .manifesto:
                    // Five-beat manifesto (flow board 03). ORPHANED via
                    // routing — flow wiring is NEEDS_CONTEXT (see the enum
                    // case's note in OnboardingState.swift); reachable today
                    // only via the DEBUG start override. onFinish routes
                    // through advance(), whose .manifesto arm holds in place
                    // until the wiring ruling lands.
                    ManifestoView(onFinish: { state.advance() })
                }
            }
            .transition(.opacity)
            .id(state.currentScreen)

            // Top chrome. Screens migrated to the 2026-06 Dev-Handoff system
            // self-chrome via PageHeader (full-bleed cover) — the container draws
            // NO overlay for them. Suede screens use the inline header row (audit
            // D6); remaining dark screens keep the original two-overlay chrome.
            if state.currentScreen.usesAppChrome {
                EmptyView()
            } else if state.currentScreen.usesSuedeChrome {
                if state.currentScreen.showsBackButton || state.currentScreen.showsProgressBar {
                    HStack(spacing: 14) {
                        if state.currentScreen.showsBackButton {
                            Button {
                                state.goBack()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(TitheSuedeChrome.back)
                                    .frame(width: 44, height: 44)
                            }
                            .accessibilityLabel("Back")
                        }

                        if state.currentScreen.showsProgressBar {
                            OnboardingProgressBar(progress: state.configProgress, onSuede: true)
                                .transition(.opacity)
                        } else {
                            Spacer()
                        }
                    }
                    .padding(.top, 54)
                    .padding(.horizontal, 22)
                }
            } else {
                HStack(spacing: 0) {
                    // Back button
                    if state.currentScreen.showsBackButton {
                        Button {
                            state.goBack()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                                .frame(width: 44, height: 44)
                        }
                        .accessibilityLabel("Back")
                    } else {
                        Spacer().frame(width: 44)
                    }

                    Spacer()
                }
                .padding(.top, 56)
                .padding(.horizontal, 16)

                // Progress bar (config screens only)
                if state.currentScreen.showsProgressBar {
                    OnboardingProgressBar(progress: state.configProgress, onSuede: false)
                        .padding(.top, 52)
                        .padding(.horizontal, 60)
                        .transition(.opacity)
                }
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion), value: state.currentScreen)
        .statusBarHidden(true)
    }
}

// MARK: - Progress Bar

struct OnboardingProgressBar: View {
    let progress: Double
    var onSuede: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(onSuede ? TitheSuedeChrome.progressTrack : TitheColors.cream.opacity(TitheOpacity.light))
                    .frame(height: onSuede ? 5 : 3)

                RoundedRectangle(cornerRadius: 2)
                    .fill(onSuede ? TitheSuedeChrome.progressFill : TitheColors.interactive)
                    .frame(width: geometry.size.width * max(0.02, progress), height: onSuede ? 5 : 3)
                    .animation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion), value: progress)
            }
        }
        .frame(height: onSuede ? 5 : 3)
    }
}

#Preview {
    OnboardingContainerView()
        .environmentObject(OnboardingState())
}
