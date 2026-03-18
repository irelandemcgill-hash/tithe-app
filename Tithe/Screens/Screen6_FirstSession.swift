import SwiftUI

struct Screen6_FirstSession: View {
    @EnvironmentObject var state: OnboardingState
    @State private var contentVisible = false
    @State private var selectedDuration: Int = 60
    @State private var selectedApps: Set<String> = ["Instagram", "TikTok", "X"]

    private let durations = [30, 60, 120]
    private let distractingApps = [
        ("Instagram", "camera.fill"),
        ("TikTok", "play.rectangle.fill"),
        ("X", "bubble.left.fill"),
        ("YouTube", "play.tv.fill"),
        ("Reddit", "text.bubble.fill"),
        ("Safari", "safari.fill"),
    ]

    var body: some View {
        ZStack {
            Color.titheGreen.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 80)

                    // Header
                    VStack(spacing: 12) {
                        Text("Protect your first session.")
                            .font(TitheFont.serif(28))
                            .foregroundColor(.titheCream)
                            .multilineTextAlignment(.center)

                        Text("Your tithe is in place.\nYour focus is protected.")
                            .font(TitheFont.light(16))
                            .foregroundColor(.titheCreamMuted)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                    }
                    .padding(.horizontal, 36)

                    Spacer()
                        .frame(height: 40)

                    // App selection
                    VStack(spacing: 16) {
                        Text("Apps to block")
                            .font(TitheFont.medium(13))
                            .tracking(1.2)
                            .textCase(.uppercase)
                            .foregroundColor(.titheCreamMuted)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3), spacing: 16) {
                            ForEach(distractingApps, id: \.0) { app in
                                AppToggle(
                                    name: app.0,
                                    iconName: app.1,
                                    isSelected: selectedApps.contains(app.0)
                                ) {
                                    if selectedApps.contains(app.0) {
                                        selectedApps.remove(app.0)
                                    } else {
                                        selectedApps.insert(app.0)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 32)

                    Spacer()
                        .frame(height: 36)

                    // Duration selector
                    VStack(spacing: 16) {
                        Text("Duration")
                            .font(TitheFont.medium(13))
                            .tracking(1.2)
                            .textCase(.uppercase)
                            .foregroundColor(.titheCreamMuted)

                        HStack(spacing: 12) {
                            ForEach(durations, id: \.self) { minutes in
                                DurationPill(
                                    minutes: minutes,
                                    isSelected: selectedDuration == minutes
                                ) {
                                    selectedDuration = minutes
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 32)

                    Spacer()
                        .frame(height: 48)

                    // CTAs
                    VStack(spacing: 16) {
                        TitheContinueButton(title: "Begin") {
                            state.advance()
                        }

                        TitheContinueButton(title: "Schedule for later", style: .secondary) {
                            state.advance()
                        }

                        Button(action: { state.skipToWelcome() }) {
                            Text("Set up later")
                                .font(TitheFont.light(14))
                                .foregroundColor(.titheCreamMuted)
                                .underline()
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 60)
                }
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                contentVisible = true
            }
        }
    }
}

struct AppToggle: View {
    let name: String
    let iconName: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .titheGreen : .titheCream.opacity(0.5))

                Text(name)
                    .font(TitheFont.light(12))
                    .foregroundColor(isSelected ? .titheGreen : .titheCream.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? Color.titheCream : Color.clear)
            .overlay(
                Rectangle()
                    .strokeBorder(
                        isSelected ? Color.clear : Color.titheCream.opacity(0.2),
                        lineWidth: 1
                    )
            )
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

struct DurationPill: View {
    let minutes: Int
    let isSelected: Bool
    let onTap: () -> Void

    private var label: String {
        if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hrs = minutes / 60
            return "\(hrs) hr"
        }
    }

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(TitheFont.medium(16))
                .foregroundColor(isSelected ? .titheGreen : .titheCream)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(isSelected ? Color.titheCream : Color.clear)
                .overlay(
                    Rectangle()
                        .strokeBorder(
                            isSelected ? Color.clear : Color.titheCream.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    Screen6_FirstSession()
        .environmentObject(OnboardingState())
}
