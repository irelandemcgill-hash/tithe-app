import SwiftUI
import FamilyControls

// MARK: - Screen 8 — Select Apps (design 08, suede moment screen)
// Two states: the naming ask, then the terminal confirmation.
// Ground: suede wash. Copy: LOCKED v2 doc title/body; the post-picker beat
// ("Set." / "X apps will go quiet.") is app copy on a doc-silent surface
// (flagged for CMO). The picker itself is the iOS system FamilyActivityPicker —
// the design's custom sheet cannot replace it.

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
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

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

    // MARK: - State A: the naming ask

    private var prePickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text("Which apps take more than they give?")
                .font(TitheTypography.suedeMomentCompact)
                .tracking(-1.1)
                .foregroundColor(TitheColors.espressoDeep)
                .lineSpacing(2)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Text("These are the apps that go quiet when your commitment starts. Choose the ones that pull hardest. You can change this any time.")
                .font(Font.custom("Inter18pt-Regular", size: 16, relativeTo: .body))
                .foregroundColor(TitheColors.ink70)
                .lineSpacing(8)
                .padding(.top, 20)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            TitheSuedeCTA(title: "Choose apps", kind: .cream) {
                showPicker = true
            }
            .accessibilityHint("Opens the app picker to select which apps Tithe will block")
            .padding(.bottom, 38)
        }
        .padding(.horizontal, 22)
    }

    // MARK: - State B: terminal confirmation

    private var postPickerView: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Set.")
                .font(TitheTypography.suedeTerminal)
                .tracking(-1.4)
                .foregroundColor(TitheColors.espressoDeep)

            Text("\(appCount) \(appCount == 1 ? "app" : "apps") will go quiet.")
                .accessibilityLabel("\(appCount) app\(appCount == 1 ? "" : "s") will go quiet during your commitment")
                .font(Font.custom("Inter18pt-Regular", size: 16.5, relativeTo: .body))
                .foregroundColor(TitheColors.ink70)
                .padding(.top, 16)

            Spacer()

            VStack(spacing: 14) {
                TitheSuedeCTA(title: "Continue", kind: .cream) {
                    state.advance()
                }

                Button {
                    showPicker = true
                } label: {
                    // rougeDark, not rouge — 13.5pt text needs 4.5:1 (rouge gave 3.97).
                    Text("Edit selection")
                        .font(Font.custom("Inter18pt-Medium", size: 13.5, relativeTo: .footnote))
                        .foregroundColor(TitheColors.rougeDark)
                        .frame(minHeight: 44)
                }
            }
            .padding(.bottom, 38)
        }
        .padding(.horizontal, 22)
    }
}

#Preview {
    Screen8_AppSelection()
        .environmentObject(OnboardingState())
}
