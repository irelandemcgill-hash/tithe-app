import SwiftUI

struct Screen7_Welcome: View {
    @EnvironmentObject var state: OnboardingState
    @State private var logoVisible = false
    @State private var textVisible = false
    @State private var buttonVisible = false

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 32) {
                    // Logo reveal — the first time Tithe's identity appears
                    VStack(spacing: 4) {
                        Image(systemName: "seal.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.titheChartreuse)

                        Text("TITHE")
                            .font(TitheFont.medium(14))
                            .tracking(6)
                            .foregroundColor(.titheCream)
                    }
                    .opacity(logoVisible ? 1 : 0)
                    .scaleEffect(logoVisible ? 1 : 0.9)

                    VStack(spacing: 16) {
                        Text("Welcome to Tithe.")
                            .font(TitheFont.serif(32))
                            .foregroundColor(.titheCream)
                            .multilineTextAlignment(.center)

                        Text("Your 7-day trial begins now.")
                            .font(TitheFont.medium(16))
                            .foregroundColor(.titheChartreuse)

                        Text("Every session you schedule, every moment\nyou protect — your attention goes\nwhere it belongs.")
                            .font(TitheFont.light(16))
                            .foregroundColor(.titheCream.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .opacity(textVisible ? 1 : 0)
                    .offset(y: textVisible ? 0 : 16)
                }
                .padding(.horizontal, 40)

                Spacer()

                TitheContinueButton(title: "Enter") {
                    state.completeOnboarding()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(buttonVisible ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).delay(0.3)) {
                logoVisible = true
            }
            withAnimation(.easeOut(duration: 0.9).delay(1.2)) {
                textVisible = true
            }
            withAnimation(.easeOut(duration: 0.6).delay(2.0)) {
                buttonVisible = true
            }
        }
    }
}

#Preview {
    Screen7_Welcome()
        .environmentObject(OnboardingState())
}
