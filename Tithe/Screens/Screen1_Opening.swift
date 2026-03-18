import SwiftUI

struct Screen1_Opening: View {
    @EnvironmentObject var state: OnboardingState
    @State private var logoVisible = false
    @State private var line1Visible = false
    @State private var line2Visible = false

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            VStack(spacing: 0) {
                // Logo at top
                TitheLogo()
                    .padding(.top, 72)
                    .opacity(logoVisible ? 1 : 0)

                Spacer()

                VStack(spacing: 16) {
                    Text("Your attention is your\nmost valuable asset.")
                        .font(TitheFont.serif(32))
                        .foregroundColor(.titheCream)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .opacity(line1Visible ? 1 : 0)
                        .offset(y: line1Visible ? 0 : 20)

                    Text("Tithe makes sure it's never wasted.")
                        .font(TitheFont.light(17))
                        .foregroundColor(.titheCreamMuted)
                        .multilineTextAlignment(.center)
                        .opacity(line2Visible ? 1 : 0)
                        .offset(y: line2Visible ? 0 : 12)
                }
                .padding(.horizontal, 40)

                Spacer()

                TitheContinueButton(title: "Continue") {
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(line2Visible ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                logoVisible = true
            }
            withAnimation(.easeOut(duration: 1.0).delay(0.7)) {
                line1Visible = true
            }
            withAnimation(.easeOut(duration: 0.8).delay(1.7)) {
                line2Visible = true
            }
        }
    }
}

/// Displays the Tithe logo — uses the asset catalog image if available,
/// otherwise falls back to a styled text wordmark.
struct TitheLogo: View {
    var tint: Color = .titheCream

    var body: some View {
        if let _ = UIImage(named: "TitheLogo") {
            Image("TitheLogo")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundColor(tint)
                .frame(height: 32)
        } else {
            // Fallback text wordmark matching the serif logo style
            Text("TITHE")
                .font(.system(size: 28, weight: .light, design: .serif))
                .tracking(8)
                .foregroundColor(tint)
        }
    }
}

#Preview {
    Screen1_Opening()
        .environmentObject(OnboardingState())
}
