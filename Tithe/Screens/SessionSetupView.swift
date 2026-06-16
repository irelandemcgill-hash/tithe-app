import SwiftUI
import FamilyControls

// MARK: - SessionSetupView
// Full-screen session configuration: duration pills, FamilyActivityPicker, tithe preview, Start button.
// Presented via fullScreenCover from DashboardView (Plan 03).

struct SessionSetupView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @Environment(\.dismiss) var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Local State

    @State private var durationMinutes: Int = 25
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showPicker: Bool = false
    @State private var showWheelPicker: Bool = false
    @State private var pickerHours: Int = 0
    @State private var pickerMinutes: Int = 25
    @State private var showAuthAlert: Bool = false

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                headerSection
                durationSection
                appSelectionSection
                tithePreviewSection
                Spacer(minLength: 20)
                startButton
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .familyActivityPicker(
            isPresented: $showPicker,
            selection: $activitySelection
        )
        .onChange(of: activitySelection) { _, newSelection in
            // Persist selection to App Group for extension access
            if let encoded = try? JSONEncoder().encode(newSelection) {
                AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
            }
        }
        .onAppear {
            durationMinutes = sessionService.durationMinutes

            // Load persisted FamilyActivitySelection from App Group if available
            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
               let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                activitySelection = saved
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .top) {
            Text("Set Your Focus")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .light))
                    .foregroundColor(TitheColors.secondaryText)
                    .padding(8)
            }
            .accessibilityLabel("Close")
        }
    }

    // MARK: - Duration

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Duration")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.secondaryText)

            HStack(spacing: 10) {
                ForEach([15, 25, 45, 60], id: \.self) { minutes in
                    durationPill(minutes: minutes)
                }
            }

            Button(action: {
                withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                    if !showWheelPicker {
                        pickerHours = durationMinutes / 60
                        pickerMinutes = durationMinutes % 60
                    }
                    showWheelPicker.toggle()
                }
            }) {
                Text(showWheelPicker ? "- Custom" : "+ Custom")
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(TitheColors.interactive)
            }

            if showWheelPicker {
                HStack(spacing: 0) {
                    Picker("Hours", selection: $pickerHours) {
                        ForEach(0...8, id: \.self) { h in
                            Text("\(h) hr").tag(h)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100, height: 140)
                    .clipped()

                    Picker("Minutes", selection: $pickerMinutes) {
                        ForEach(0..<60, id: \.self) { m in
                            Text("\(m) min").tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100, height: 140)
                    .clipped()
                }
                .onChange(of: pickerHours) { _, _ in
                    let total = pickerHours * 60 + pickerMinutes
                    if total > 0 { durationMinutes = min(total, 480) }
                }
                .onChange(of: pickerMinutes) { _, _ in
                    let total = pickerHours * 60 + pickerMinutes
                    if total > 0 { durationMinutes = min(total, 480) }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func durationPill(minutes: Int) -> some View {
        let isSelected = durationMinutes == minutes
        return Button(action: {
            durationMinutes = minutes
            showWheelPicker = false
        }) {
            Text("\(minutes)m")
                .font(TitheTypography.labelXSmall)
                .foregroundColor(isSelected ? TitheColors.accentForeground : TitheColors.secondaryText)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(isSelected ? TitheColors.accent : TitheColors.surface)
                .cornerRadius(TitheSpacing.radiusLg)
        }
        .accessibilityLabel("\(minutes) minutes")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - App Selection (FamilyActivityPicker)

    private var appSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Apps to Block")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.secondaryText)

            // Quiet helper line (CMO copy, UI-10) — states what selecting apps
            // does, without selling. Sits between the field label and picker.
            Text("these apps go quiet for the duration.")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)

            Button(action: {
                showPicker = true
            }) {
                HStack {
                    Image(systemName: "app.badge.checkmark")
                        .font(.system(size: 18, weight: .light))
                        .foregroundColor(TitheColors.accent)

                    if activitySelection.applicationTokens.isEmpty && activitySelection.categoryTokens.isEmpty {
                        Text("Select Apps to Block")
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.secondaryText)
                    } else {
                        Text(selectionSummary)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(TitheColors.secondaryText)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(TitheColors.surface)
                .cornerRadius(TitheSpacing.radiusSm)
            }
            .accessibilityLabel(activitySelection.applicationTokens.isEmpty && activitySelection.categoryTokens.isEmpty ? "Select apps to block" : selectionSummary)
            .accessibilityHint("Opens app picker")
        }
    }

    /// Human-readable summary of the current FamilyActivitySelection.
    private var selectionSummary: String {
        let appCount = activitySelection.applicationTokens.count
        let catCount = activitySelection.categoryTokens.count

        var parts: [String] = []
        if appCount > 0 {
            parts.append("\(appCount) app\(appCount == 1 ? "" : "s")")
        }
        if catCount > 0 {
            parts.append("\(catCount) categor\(catCount == 1 ? "y" : "ies")")
        }
        return parts.joined(separator: ", ") + " selected"
    }

    // MARK: - Tithe Preview

    private var tithePreviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Tithe")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.secondaryText)

            if let method = onboardingState.selectedMethod {
                tithePreviewContent(method: method)
            } else {
                Text("Set up your tithe in Settings to enable consequences.")
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.heavy))
            }
        }
    }

    private func tithePreviewContent(method: TitheMethod) -> some View {
        let consequenceText: String

        switch method {
        case .future:
            let amount = onboardingState.titheAmount
            let destLabel = onboardingState.destinationType.label
            let destination = amount > 0 ? String(format: "$%.0f to \(destLabel)", amount) : "to \(destLabel)"
            consequenceText = "If you leave early: \(destination)"
        case .cause:
            let charityName = onboardingState.selectedCharity?.name ?? "charity"
            consequenceText = "If you leave early: donate to \(charityName)"
        case .wellbeing:
            let steps = Int(onboardingState.stepsBenchmark)
            if steps > 0 {
                if onboardingState.activeMinutesEnabled {
                    consequenceText = "If you leave early: \(steps.formatted()) steps + \(onboardingState.activeMinutesBenchmark) active minutes"
                } else {
                    consequenceText = "If you leave early: walk \(steps.formatted()) steps"
                }
            } else {
                consequenceText = "If you leave early: complete a fitness goal"
            }
        }

        return Text(consequenceText)
            .font(TitheTypography.bodySmall)
            .foregroundColor(TitheColors.secondaryText)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TitheColors.surface)
            .cornerRadius(TitheSpacing.radiusSm)
    }

    // MARK: - Start Button

    private var startButton: some View {
        let canStart = durationMinutes > 0 && !activitySelection.applicationTokens.isEmpty

        return Button(action: {
            // Check authorization before starting
            guard focusAuthService.isAuthorized else {
                showAuthAlert = true
                return
            }
            TitheHaptics.commit()
            focusAuthService.resetStrikes()  // per-session strike reset policy
            sessionService.startSession(
                durationMinutes: durationMinutes,
                activitySelection: activitySelection
            )
            dismiss()
        }) {
            Text("Begin Focus")
                .font(TitheTypography.ctaLarge)
                .foregroundColor(canStart ? TitheColors.accentForeground : TitheColors.secondaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(canStart ? TitheColors.accent : TitheColors.surface)
                .cornerRadius(TitheSpacing.radiusMd)
        }
        .disabled(!canStart)
        .buttonStyle(TithePrimaryButtonStyle())
        .alert("Screen Time Access Required", isPresented: $showAuthAlert) {
            Button("Enable Access") {
                Task {
                    await focusAuthService.requestAuthorization()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Tithe needs Family Controls permission to block apps during your focus sessions.")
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
