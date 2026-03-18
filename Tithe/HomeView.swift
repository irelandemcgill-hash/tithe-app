import SwiftUI

struct HomeView: View {
    @EnvironmentObject var state: OnboardingState

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "seal.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.titheChartreuse)

                Text("TITHE")
                    .font(TitheFont.medium(14))
                    .tracking(6)
                    .foregroundColor(.titheCream)

                Text("Onboarding complete.")
                    .font(TitheFont.serif(24))
                    .foregroundColor(.titheCream)

                if let method = state.selectedMethod {
                    Text("Your tithe: \(method.rawValue)")
                        .font(TitheFont.light(16))
                        .foregroundColor(.titheCreamMuted)
                }

                Spacer()

                Text("This is a placeholder for the main app experience.")
                    .font(TitheFont.light(14))
                    .foregroundColor(.titheCreamMuted)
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
