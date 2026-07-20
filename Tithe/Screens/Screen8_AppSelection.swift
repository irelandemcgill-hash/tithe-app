import SwiftUI
import FamilyControls

// MARK: - Screen 08 — Select Apps (Dev-Handoff system — mist setup screen)
//
// Two states on the mist instrument ground: the naming ask → the "Set." terminal
// confirmation. The picker is the iOS system FamilyActivityPicker (the real
// enforcement surface — a custom grid can't block). Self-chromed. Copy: LOCKED
// title/body; the post-picker "Set." beat is app copy (flagged for CMO).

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
            AuditMistGround()
            if hasSelected {
                postPickerView.transition(.opacity)
            } else {
                prePickerView.transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: hasSelected)
        .familyActivityPicker(isPresented: $showPicker, selection: $activitySelection)
#if targetEnvironment(simulator)
        // The picker is Apple's out-of-process Screen Time surface; the
        // simulator's daemon never grants, so taps inside it don't register
        // and the selection returns empty — Continue could never unlock here.
        // On a simulator, closing the picker advances to the confirmation
        // state regardless. Absent from device builds, where a real
        // selection remains required.
        .onChange(of: showPicker) { _, isShowing in
            if !isShowing && !hasSelected {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) { hasSelected = true }
            }
        }
#endif
        .onChange(of: activitySelection) { _, newSelection in
            let count = newSelection.applicationTokens.count +
                        newSelection.categoryTokens.count +
                        newSelection.webDomainTokens.count
            if count > 0 {
                if let data = try? JSONEncoder().encode(newSelection) {
                    AppGroup.defaults.set(data, forKey: AppGroup.Keys.blockedAppsData)
                }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) { hasSelected = true }
            }
        }
        .onAppear {
            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
               let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                activitySelection = saved
                let count = saved.applicationTokens.count +
                            saved.categoryTokens.count +
                            saved.webDomainTokens.count
                if count > 0 { hasSelected = true }
            }
        }
    }

    private var backChevron: some View {
        HStack {
            Button { state.goBack() } label: {
                Image(systemName: "chevron.left")
                    .imageScale(.large)
                    .foregroundColor(AppColor.ink62)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .accessibilityLabel("Back")
            Spacer()
        }
    }

    // MARK: - State A: the naming ask

    private var prePickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            backChevron

            AppText.displayTitle("Which apps take more than they give?")
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 330, alignment: .leading)
                .padding(.top, Space.lg)

            Text("These are the apps that go quiet when your commitment starts. Choose the ones that pull hardest. You can change this any time.")
                .font(AppFont.body)
                .foregroundColor(AppColor.ink62)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .frame(maxWidth: 330, alignment: .leading)

            Spacer()

            SolidPill(title: "Choose apps") { showPicker = true }
                .accessibilityHint("Opens the app picker to select which apps Tithe will block")
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.top)
        .padding(.bottom, Space.xxl)
    }

    // MARK: - State B: terminal confirmation

    private var postPickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            backChevron
            Spacer()

            Text("Set.")
                .font(.custom(AppFont.blackFace, size: 52))
                .tracking(-1.0)
                .foregroundColor(AppColor.ink)

            Text("\(appCount) \(appCount == 1 ? "app" : "apps") will go quiet.")
                .font(AppFont.bodyLarge)
                .foregroundColor(AppColor.ink62)
                .padding(.top, 16)
                .accessibilityLabel("\(appCount) app\(appCount == 1 ? "" : "s") will go quiet during your commitment")

            Spacer()

            SolidPill(title: "Continue") { state.advance() }
            QuietAction(title: "Edit selection") { showPicker = true }
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.top)
        .padding(.bottom, Space.xxl)
    }
}

#Preview {
    Screen8_AppSelection()
        .environmentObject(OnboardingState())
}
