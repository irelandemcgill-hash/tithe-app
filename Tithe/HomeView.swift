import SwiftUI

struct HomeView: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                TitheLogo(size: 36, color: TitheColors.cream)

                Text("Onboarding complete.")
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.cream)

                if let method = state.selectedMethod {
                    Text("Your tithe: \(method.rawValue)")
                        .font(TitheTypography.subtitleMedium)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                }

                Spacer()

                Text("This is a placeholder for the main app experience.")
                    .font(TitheTypography.subtitleSmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 60)
            }
        }
    }
}

#Preview {
    let state = OnboardingState()
    state.selectedMethod = .future
    state.isOnboardingComplete = true
    return HomeView()
        .environmentObject(state)
}
