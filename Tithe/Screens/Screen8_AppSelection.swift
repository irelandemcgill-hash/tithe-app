import SwiftUI
import FamilyControls

// MARK: - Screen 8 — App Selection
// Naming act. "Name what's been taking more than it gives."
// Single screen with two states (pre-picker and post-picker).
// Crossfade transition between states. Typographic app list, no icons.
// FamilyActivityPicker fires from CTA. Selections persisted to App Group.

struct Screen8_AppSelection: View {
    @EnvironmentObject var state: OnboardingState

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var activitySelection = FamilyActivitySelection()
    @State private var showPicker = false
    @State private var hasSelected = false

    private var appCount: Int {
        activitySelection.applicationTokens.count +
        activitySelection.categoryTokens.count +
        activitySelection.webDomainTokens.count
    }

    var body: some View {
        TitheOnboardingScreen {
            if hasSelected {
                postPickerView
                    .transition(.opacity)
            } else {
                prePickerView
                    .transition(.opacity)
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion), value: hasSelected)
        .familyActivityPicker(
            isPresented: $showPicker,
            selection: $activitySelection
        )
        .onChange(of: activitySelection) { _, newSelection in
            let count = newSelection.applicationTokens.count +
                        newSelection.categoryTokens.count +
                        newSelection.webDomainTokens.count
            if count > 0 {
                // Persist to App Group
                if let data = try? JSONEncoder().encode(newSelection) {
                    AppGroup.defaults.set(data, forKey: AppGroup.Keys.blockedAppsData)
                }
                withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion)) {
                    hasSelected = true
                }
            }
        }
        .onAppear {
            // Load existing selection if available
            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
               let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                activitySelection = saved
                let count = saved.applicationTokens.count +
                            saved.categoryTokens.count +
                            saved.webDomainTokens.count
                if count > 0 {
                    hasSelected = true
                }
            }
        }
    }

    // MARK: - State A: Pre-Picker

    private var prePickerView: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Which apps take more than they give?")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 20)

            Text("These are the apps that go quiet when your commitment starts. Choose the ones that pull hardest. You can change this any time.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)

            Spacer()

            TitheContinueButton(title: "Choose apps") {
                TitheHaptics.action()
                showPicker = true
            }
            .accessibilityHint("Opens the app picker to select which apps Tithe will block")
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }

    // MARK: - State B: Post-Picker Confirmation

    private var postPickerView: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 120)

            Text("Set.")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.cream)

            Spacer().frame(height: 32)

            // Count summary — echoes the v2 "goes quiet" framing
            Text("\(appCount) \(appCount == 1 ? "app" : "apps") will go quiet.")
                .accessibilityLabel("\(appCount) app\(appCount == 1 ? "" : "s") will go quiet during your commitment")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))

            Spacer()

            VStack(spacing: 16) {
                TitheContinueButton(title: "Continue") {
                    state.advance()
                }

                // Edit selection link
                Button {
                    showPicker = true
                } label: {
                    Text("Edit selection")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.interactive.opacity(TitheOpacity.intense))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }
}

#Preview {
    Screen8_AppSelection()
        .environmentObject(OnboardingState())
}
