import SwiftUI

struct Screen3_Promise: View {
    @EnvironmentObject var state: OnboardingState
    @State private var contentVisible = false

    var body: some View {
        ZStack {
            Color.titheWarmCream.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 32) {
                    Text("Tithe guarantees your attention always goes somewhere worthy.")
                        .font(TitheFont.serif(28))
                        .foregroundColor(.titheGreen)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)

                    VStack(alignment: .leading, spacing: 20) {
                        PromiseRow(
                            boldText: "Stay focused",
                            bodyText: "your attention powers your work."
                        )
                        PromiseRow(
                            boldText: "Break early",
                            bodyText: "your attention funds your future, a cause, or your health."
                        )
                    }

                    Text("No punishment. No losing. Just purpose.")
                        .font(TitheFont.light(16))
                        .italic()
                        .foregroundColor(.titheGreen.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 36)
                .opacity(contentVisible ? 1 : 0)
                .offset(y: contentVisible ? 0 : 24)

                Spacer()

                Button(action: { state.advance() }) {
                    Text("How it works")
                        .font(TitheFont.medium(17))
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(.titheCream)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.titheGreen)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(contentVisible ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                contentVisible = true
            }
        }
    }
}

struct PromiseRow: View {
    let boldText: String
    let bodyText: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color.titheChartreuse)
                .frame(width: 6, height: 6)
                .padding(.top, 8)

            Group {
                Text(boldText)
                    .font(TitheFont.semibold(17))
                +
                Text(" — \(bodyText)")
                    .font(TitheFont.body(17))
            }
            .foregroundColor(.titheGreen)
            .lineSpacing(3)
        }
    }
}

#Preview {
    Screen3_Promise()
        .environmentObject(OnboardingState())
}
