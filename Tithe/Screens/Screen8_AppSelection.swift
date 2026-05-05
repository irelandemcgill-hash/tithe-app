import SwiftUI
import FamilyControls

// MARK: - Screen 8 — App Selection
// Naming act. "Name what's been taking more than it gives."
// Single screen with two states (pre-picker and post-picker).
// Crossfade transition between states. Typographic app list, no icons.
// FamilyActivityPicker fires from CTA. Selections persisted to App Group.

struct Screen8_AppSelection: View {
    @EnvironmentObject var state: OnboardingState

    @State private var activitySelection = FamilyActivitySelection()
    @State private var showPicker = false
    @State private var hasSelected = false
    @State private var contentVisible = false

    private var appCount: Int {
        activitySelection.applicationTokens.count +
        activitySelection.categoryTokens.count +
        activitySelection.webDomainTokens.count
    }

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            if hasSelected {
                postPickerView
                    .transition(.opacity)
            } else {
                prePickerView
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: hasSelected)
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
                withAnimation(.easeInOut(duration: 0.4)) {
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
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
    }

    // MARK: - State A: Pre-Picker

    private var prePickerView: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Name what's been taking\nmore than it gives.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 20)

            Text("Whatever you name here, Tithe\nwill hold at the door.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer()

            TitheContinueButton(title: "Name them") {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showPicker = true
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .opacity(contentVisible ? 1 : 0)
    }

    // MARK: - State B: Post-Picker Confirmation

    private var postPickerView: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 120)

            Text("Named.")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.cream)

            Spacer().frame(height: 32)

            // Count summary
            Text("You named \(appCount).")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(0.6))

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
                        .foregroundColor(TitheColors.chartreuse.opacity(0.8))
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
