import SwiftUI

struct Screen4_ChooseTithe: View {
    @EnvironmentObject var state: OnboardingState
    @State private var headerVisible = false
    @State private var cardsVisible = false

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 80)

                // Header
                VStack(spacing: 12) {
                    Text("Choose your tithe.")
                        .font(TitheFont.serif(32))
                        .foregroundColor(.titheCream)
                        .multilineTextAlignment(.center)

                    Text("Every moment of attention carries value.\nWhere will yours be placed?")
                        .font(TitheFont.light(16))
                        .foregroundColor(.titheCreamMuted)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                .padding(.horizontal, 36)
                .opacity(headerVisible ? 1 : 0)
                .offset(y: headerVisible ? 0 : 16)

                Spacer()
                    .frame(height: 48)

                // Cards
                VStack(spacing: 16) {
                    ForEach(TitheMethod.allCases) { method in
                        TitheMethodCard(
                            method: method,
                            isSelected: state.selectedMethod == method
                        ) {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                state.selectedMethod = method
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                state.advance()
                            }
                        }
                    }
                }
                .padding(.horizontal, 32)
                .opacity(cardsVisible ? 1 : 0)
                .offset(y: cardsVisible ? 0 : 24)

                Spacer()

                Text("The others will be here when you're ready.")
                    .font(TitheFont.light(14))
                    .foregroundColor(.titheCreamMuted)
                    .padding(.bottom, 60)
                    .opacity(cardsVisible ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                headerVisible = true
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.8)) {
                cardsVisible = true
            }
        }
    }
}

struct TitheMethodCard: View {
    let method: TitheMethod
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Image(systemName: method.iconName)
                    .font(.system(size: 22))
                    .foregroundColor(.titheCream)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 4) {
                    Text(method.rawValue)
                        .font(TitheFont.semibold(17))
                        .foregroundColor(.titheCream)

                    Text(method.subtitle)
                        .font(TitheFont.light(14))
                        .foregroundColor(.titheCream.opacity(0.7))
                        .lineSpacing(2)
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 22)
            .background(Color.titheBrown)
            .overlay(
                Rectangle()
                    .strokeBorder(
                        isSelected ? Color.titheChartreuse : Color.clear,
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    Screen4_ChooseTithe()
        .environmentObject(OnboardingState())
}
