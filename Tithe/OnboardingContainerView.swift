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
                    Screen7_FamilyControlsPriming()
                case .appSelection:
                    Screen8_AppSelection()
                case .signIn:
                    Screen3_SignIn()
                case .amount:
                    Screen9_Amount()
                case .kycCollection:
                    Screen9A_KYCCollection()
                case .linkAccounts:
                    Screen9B_LinkAccounts()
                case .healthKitPriming:
                    Screen10_HealthKitPriming()
                case .fitnessConfig:
                    Screen11_FitnessConfig()
                case .notifications:
                    Screen12_NotificationsPriming()
                case .paywall:
                    Screen13_Paywall()
                case .startingSchedule:
                    StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })
                case .celebration:
                    Screen14_Celebration()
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
