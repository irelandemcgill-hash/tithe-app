import SwiftUI

struct OnboardingContainerView: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        ZStack(alignment: .top) {
            // Screen content
            Group {
                switch state.currentScreen {
                case .opening:
                    Screen1_Opening()
                case .problem:
                    Screen2_Problem()
                case .promise:
                    Screen3_Promise()
                case .chooseTithe:
                    Screen4_ChooseTithe()
                case .methodSetup:
                    Screen5_MethodSetup()
                case .firstSession:
                    Screen6_FirstSession()
                case .welcome:
                    Screen7_Welcome()
                }
            }
            .transition(.asymmetric(
                insertion: .opacity.combined(with: .offset(x: 30)),
                removal: .opacity.combined(with: .offset(x: -30))
            ))
            .id(state.currentScreen)

            // Progress dots — hidden on first and last screen
            if state.currentScreen != .opening && state.currentScreen != .welcome {
                ProgressDots(
                    total: OnboardingScreen.allCases.count,
                    current: state.currentScreen.rawValue
                )
                .padding(.top, 60)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: state.currentScreen)
        .statusBarHidden(true)
    }
}

#Preview {
    OnboardingContainerView()
        .environmentObject(OnboardingState())
}
