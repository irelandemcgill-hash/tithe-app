import SwiftUI
import FamilyControls

// MARK: - SessionSetupView (UI 2.0 — "01 Cover · set the session", pearl ground)
//
// Manual session configuration on the pearl cover: duration + apps are chosen on
// the light upper area (ink), and the lower graphite area carries the "X MINUTES
// FOR FOCUS." champagne display, the consequence row, and the champagne CreamPill
// "Begin". All configuration logic is unchanged — duration, FamilyActivityPicker,
// App Group persistence, auth gating, and startSession. The custom-duration wheel
// moved to a sheet so the cover stays a fixed single screen (the pearl gradient
// maps to fixed positions). Presented via fullScreenCover from DashboardView.

struct SessionSetupView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @Environment(\.dismiss) var dismiss

    // MARK: - Local State

    @State private var durationMinutes: Int = 25
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showPicker: Bool = false
    @State private var showWheelSheet: Bool = false
    @State private var pickerHours: Int = 0
    @State private var pickerMinutes: Int = 25
    @State private var showAuthAlert: Bool = false

    private let presetDurations = [15, 25, 45, 60]

    private var hasApps: Bool {
        !activitySelection.applicationTokens.isEmpty || !activitySelection.categoryTokens.isEmpty
    }
    private var canStart: Bool { durationMinutes > 0 && !activitySelection.applicationTokens.isEmpty }

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM"
        return formatter.string(from: Date()).uppercased()
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            AppGradient.pearl.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Top chrome — wordmark + date (ink on the light upper area).
                HStack {
                    // TitheLogo (tightly-cropped) renders at header size; the official
                    // Wordmark SVG collapses to nothing at 16pt (see PageHeader).
                    Image("TitheLogo")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 14)
                        .foregroundColor(AppColor.ink)
                        .accessibilityLabel("Tithe")
                    Spacer()
                    AppText.eyebrow(dateString, color: AppColor.ink40)
                }
                .padding(.top, Space.top)

                // Config (light area).
                durationSection
                    .padding(.top, Space.xl)
                appSelectionSection
                    .padding(.top, Space.lg)

                Spacer(minLength: Space.lg)

                // Cover display (lower graphite area) — champagne hero.
                Text("\(durationMinutes) minutes\nfor focus.".uppercased())
                    .font(AppFont.displayHero)
                    .tracking(AppFont.Track.displayHero)
                    .foregroundColor(AppColor.champagne)
                    .fixedSize(horizontal: false, vertical: true)

                consequenceRow
                    .padding(.top, Space.lg)

                // Primary — champagne CreamPill on the dark ground.
                CreamPill(title: "Begin", isEnabled: canStart) {
                    guard focusAuthService.isAuthorized else { showAuthAlert = true; return }
                    TitheHaptics.commit()
                    focusAuthService.resetStrikes()
                    sessionService.startSession(durationMinutes: durationMinutes, activitySelection: activitySelection)
                    dismiss()
                }
                .padding(.top, Space.lg)

                QuietAction(title: "Cancel", surface: .dark) { dismiss() }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $activitySelection)
        .sheet(isPresented: $showWheelSheet) { durationWheelSheet }
        .onChange(of: activitySelection) { _, newSelection in
            if let encoded = try? JSONEncoder().encode(newSelection) {
                AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
            }
        }
        .onAppear {
            durationMinutes = sessionService.durationMinutes
            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
               let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                activitySelection = saved
            }
        }
        .alert("Screen Time Access Required", isPresented: $showAuthAlert) {
            Button("Enable Access") { Task { await focusAuthService.requestAuthorization() } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Tithe needs Family Controls permission to block apps during your focus sessions.")
        }
    }

    // MARK: - Duration

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            AppText.eyebrow("Duration")
            HStack(spacing: Space.xs) {
                ForEach(presetDurations, id: \.self) { minutes in
                    durationPill(minutes)
                }
                customPill
            }
        }
    }

    private func durationPill(_ minutes: Int) -> some View {
        let on = durationMinutes == minutes
        return Button {
            durationMinutes = minutes
            TitheHaptics.selection()
        } label: {
            Text("\(minutes)m")
                .font(AppFont.ctaLabel)
                .tracking(AppFont.Track.ctaLabel)
                .foregroundColor(on ? AppColor.cream : AppColor.ink)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(on ? AppColor.ink : Color.clear, in: Capsule())
                .overlay(Capsule().strokeBorder(on ? Color.clear : AppColor.ink.opacity(0.30), lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
        .accessibilityLabel("\(minutes) minutes")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var customPill: some View {
        let isPreset = presetDurations.contains(durationMinutes)
        return Button {
            pickerHours = durationMinutes / 60
            pickerMinutes = durationMinutes % 60
            showWheelSheet = true
        } label: {
            Text(isPreset ? "Custom" : "\(durationMinutes)m")
                .font(AppFont.ctaLabel)
                .tracking(AppFont.Track.ctaLabel)
                .foregroundColor(isPreset ? AppColor.ink : AppColor.cream)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(isPreset ? Color.clear : AppColor.ink, in: Capsule())
                .overlay(Capsule().strokeBorder(isPreset ? AppColor.ink.opacity(0.30) : Color.clear, lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
        .accessibilityLabel("Custom duration")
    }

    private var durationWheelSheet: some View {
        VStack(spacing: Space.lg) {
            AppText.eyebrow("Custom duration").padding(.top, Space.xl)
            HStack(spacing: 0) {
                Picker("Hours", selection: $pickerHours) {
                    ForEach(0...8, id: \.self) { Text("\($0) hr").tag($0) }
                }
                .pickerStyle(.wheel).frame(width: 120, height: 150).clipped()
                Picker("Minutes", selection: $pickerMinutes) {
                    ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.wheel).frame(width: 120, height: 150).clipped()
            }
            .onChange(of: pickerHours) { _, _ in syncCustomDuration() }
            .onChange(of: pickerMinutes) { _, _ in syncCustomDuration() }

            SolidPill(title: "Set") { showWheelSheet = false }
                .padding(.horizontal, Space.xl)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(AppColor.mist.ignoresSafeArea())
        .presentationDetents([.height(320)])
    }

    private func syncCustomDuration() {
        let total = pickerHours * 60 + pickerMinutes
        if total > 0 { durationMinutes = min(total, 480) }
    }

    // MARK: - App Selection

    private var appSelectionSection: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            AppText.eyebrow("Apps to block")
            Button { showPicker = true } label: {
                HStack(spacing: Space.sm) {
                    Image(systemName: "app.badge.checkmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColor.ink62)
                    Text(hasApps ? selectionSummary : "Select apps to block")
                        .font(AppFont.body)
                        .foregroundColor(hasApps ? AppColor.ink : AppColor.ink62)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppColor.ink40)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 14)
                .frame(minHeight: 44)
                .overlay(alignment: .top) { Rectangle().fill(AppColor.ink.opacity(0.14)).frame(height: 1) }
                .overlay(alignment: .bottom) { Rectangle().fill(AppColor.ink.opacity(0.14)).frame(height: 1) }
                .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
            .accessibilityLabel(hasApps ? selectionSummary : "Select apps to block")
            .accessibilityHint("Opens app picker")
        }
    }

    private var selectionSummary: String {
        let appCount = activitySelection.applicationTokens.count
        let catCount = activitySelection.categoryTokens.count
        var parts: [String] = []
        if appCount > 0 { parts.append("\(appCount) app\(appCount == 1 ? "" : "s")") }
        if catCount > 0 { parts.append("\(catCount) categor\(catCount == 1 ? "y" : "ies")") }
        return parts.joined(separator: ", ") + " selected"
    }

    // MARK: - Consequence row (hairline-bracketed, cream on the dark cover)

    private var consequenceRow: some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Rectangle().fill(AppColor.cream.opacity(0.22)).frame(height: 1)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    AppText.eyebrow("If you step away", color: AppColor.cream40)
                    Text(coverConsequence)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }
            .padding(.vertical, 12)
            Rectangle().fill(AppColor.cream.opacity(0.22)).frame(height: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private var coverConsequence: String {
        guard let method = onboardingState.selectedMethod else {
            return "Set up your tithe in Settings."
        }
        let amount = Int(onboardingState.titheAmount)
        switch method {
        case .future: return "$\(amount) to your Future"
        case .cause:  return "$\(amount) to \(onboardingState.selectedCharity?.name ?? "your cause")"
        case .wellbeing:
            let steps = Int(onboardingState.stepsBenchmark)
            if onboardingState.activeMinutesEnabled {
                return "\(steps.formatted()) steps + \(onboardingState.activeMinutesBenchmark) active minutes"
            }
            return "\(steps.formatted()) steps"
        }
    }
}

// MARK: - Preview

#Preview {
    SessionSetupView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
