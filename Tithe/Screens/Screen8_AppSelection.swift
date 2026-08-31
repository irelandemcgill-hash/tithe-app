import SwiftUI
import FamilyControls

// MARK: - Screen 8 — Select Apps (Onboarding Redesign Task 8 — cold start +
// app selection to node, spec §2 "(carried)" / §3)
//
// Two states: the naming ask -> the "Set." terminal confirmation. The
// picker is the iOS system FamilyActivityPicker (the real enforcement
// surface — a custom grid can't block). Self-chromed (`OnboardingScreen.
// usesAppChrome` includes `.appSelection` — the container draws no
// overlay). Restyled onto TitheDark/TitheType (migrating off AppColor/
// AppFont/AppText — Task 4's migration precedent) and the node's copy
// (`Tithe Prototype.dc.html`, case 'appSelection': `{ gutter: '24px',
// gap: '20px', headline: 'What gets shielded.', sub: 'These apps close
// while you reclaim.', choices: ..., footnote: N + ' selected', cta:
// 'Continue' }`).
//
// The node's own `choices`/`footnote` grammar — a curated in-app checklist
// of named apps (its own APPS constant: Instagram/TikTok/X/YouTube/Reddit/
// News/Safari/Mail) — is NOT adopted. The real system `FamilyActivityPicker`
// stands as the enforcement surface (a prior ruling, restated in this
// task's brief: "the FamilyActivityPicker interaction stands... do not
// replace or wrap the picker differently"; spec §2 "(carried)": "appSelection
// keeps the real FamilyActivityPicker (platform-correct divergence)").
// `CopyBank.AppSelection` carries the two locked strings that ARE adopted
// (the headline/sub); see its own doc comment for the full divergence note.
//
// GROUND: the prototype's own `dark = true` — "dark-first policy (Aug 27):
// the former light list is retired" — means appSelection's default ground
// (no `ground:` key on its own case) resolves to the same flat espresso
// `#1E1515` every other rebuilt onboarding screen in this slice uses:
// `TitheDark.gateGround`, the same token `AuditFlowView`'s dark checklist
// steps already carry. This REPLACES the light `AuditMistGround` this
// screen used to mount — that struct is PRESERVED, unchanged, for the
// other setup screens still on it (its own header note in
// `AuditFlowView.swift`).
//
// The post-picker "Set." confirmation beat is NOT a node state at all (the
// prototype's own 'appSelection' case has no second screen) — it is
// existing app copy, flagged for CMO, restyled onto the same dark tokens
// but left verbatim.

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
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()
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
        .showThirds()
    }

    private var backChevron: some View {
        HStack {
            StatementBackButton(action: { state.goBack() })
            Spacer()
        }
    }

    // MARK: - State A: the naming ask

    private var prePickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            backChevron

            StatementHeadline(CopyBank.AppSelection.askHeadline)
                .padding(.top, Space.lg)

            StatementSub(CopyBank.AppSelection.askSub)
                .padding(.top, 14)

            Spacer()

            StatementContinueCTA(title: "Choose apps") { showPicker = true }
                .accessibilityHint("Opens the app picker to select which apps Tithe will block")
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.top)
        .padding(.bottom, Space.xxl)
    }

    // MARK: - State B: terminal confirmation (app copy, flagged for CMO —
    // not the node's own grammar; see file header)

    private var postPickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            backChevron
            Spacer()

            Text("Set.")
                .font(TitheType.terminalWord52)
                .tracking(-1.0)
                .foregroundColor(TitheDark.ink)

            Text("\(appCount) \(appCount == 1 ? "app" : "apps") will go quiet.")
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink70)
                .padding(.top, 16)
                .accessibilityLabel("\(appCount) app\(appCount == 1 ? "" : "s") will go quiet during your commitment")

            Spacer()

            StatementContinueCTA(title: "Continue") { state.advance() }

            editSelectionLink
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.top)
        .padding(.bottom, Space.xxl)
    }

    private var editSelectionLink: some View {
        Button(action: { showPicker = true }) {
            Text("Edit selection")
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink62)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
    }
}

#Preview {
    Screen8_AppSelection()
        .environmentObject(OnboardingState())
}
