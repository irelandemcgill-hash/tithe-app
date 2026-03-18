import SwiftUI

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState
    @State private var line1Visible = false
    @State private var line2Visible = false
    @State private var line3Visible = false
    @State private var buttonVisible = false

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: 28) {
                    Text("The average person picks up their phone 96 times a day.")
                        .font(TitheFont.serif(24))
                        .foregroundColor(.titheCream)
                        .lineSpacing(4)
                        .opacity(line1Visible ? 1 : 0)
                        .offset(y: line1Visible ? 0 : 16)

                    Text("That's 96 moments your focus could have gone somewhere that matters.")
                        .font(TitheFont.serif(24))
                        .foregroundColor(.titheCream)
                        .lineSpacing(4)
                        .opacity(line2Visible ? 1 : 0)
                        .offset(y: line2Visible ? 0 : 16)

                    Text("What if every one of them did?")
                        .font(TitheFont.serif(28))
                        .foregroundColor(.titheChartreuse)
                        .lineSpacing(4)
                        .opacity(line3Visible ? 1 : 0)
                        .offset(y: line3Visible ? 0 : 16)
                }
                .padding(.horizontal, 36)

                Spacer()

                TitheContinueButton(title: "Continue") {
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(buttonVisible ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9).delay(0.4)) {
                line1Visible = true
            }
            withAnimation(.easeOut(duration: 0.9).delay(1.8)) {
                line2Visible = true
            }
            withAnimation(.easeOut(duration: 0.9).delay(3.2)) {
                line3Visible = true
            }
            withAnimation(.easeOut(duration: 0.6).delay(4.2)) {
                buttonVisible = true
            }
        }
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
