import SwiftUI

// MARK: - Dashboard View
// Main post-onboarding screen. Countdown ring, session stats, preset pills.
// Supports dark (deep olive) and light (cream) modes via system toggle.

struct DashboardView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @ObservedObject var healthKit: HealthKitService
    @Environment(\.colorScheme) var colorScheme

    @StateObject private var sessionStore = SessionStore()

    @State private var focusDurationMinutes: Int = 25
    @State private var elapsedSeconds: Double = 0
    @State private var isSessionActive: Bool = false
    @State private var timer: Timer?

    @State private var sessionStartedAt: Date?
    @State private var showSavePresetSheet: Bool = false
    @State private var presetNameInput: String = ""
    @State private var restoredAppNames: [String] = []
    @State private var savedPresets: [SessionPreset] = []

    // MARK: - Computed

    private var totalSeconds: Double {
        Double(focusDurationMinutes * 60)
    }

    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return min(elapsedSeconds / totalSeconds, 1.0)
    }

    private var remainingFormatted: String {
        let remaining = max(totalSeconds - elapsedSeconds, 0)
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Colors (Adaptive)

    private var backgroundColor: Color {
        colorScheme == .dark ? DashboardColors.deepOlive : DashboardColors.cream
    }

    private var surfaceColor: Color {
        colorScheme == .dark ? DashboardColors.oliveSurface : Color.white
    }

    private var primaryText: Color {
        colorScheme == .dark ? DashboardColors.warmWhite : DashboardColors.ink
    }

    private var secondaryText: Color {
        colorScheme == .dark ? DashboardColors.sage : DashboardColors.sage
    }

    private var accentColor: Color {
        DashboardColors.courtGreen
    }

    private var ringTrackColor: Color {
        colorScheme == .dark ? DashboardColors.oliveSurface : DashboardColors.cream
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                headerSection
                countdownRingSection
                PresetPillsRow(presets: savedPresets, onSelect: { preset in
                    focusDurationMinutes = preset.durationMinutes
                    var presets = PresetStore().load()
                    if let idx = presets.firstIndex(where: { $0.id == preset.id }) {
                        presets[idx].lastUsedAt = Date()
                        PresetStore().save(presets)
                        savedPresets = presets
                    }
                }, onCreate: {
                    presetNameInput = ""
                    showSavePresetSheet = true
                })
                statsRow
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
            .onAppear {
                if let savedDuration = SessionPreferencesStore().loadDuration() {
                    focusDurationMinutes = savedDuration
                }
                // Restore selected app names from preferences (Phase 3 adds app selection UI)
                if let savedApps = SessionPreferencesStore().loadSelectedApps() {
                    restoredAppNames = savedApps
                }
                savedPresets = PresetStore().load()
            }
            .onChange(of: focusDurationMinutes) { _, newValue in
                SessionPreferencesStore().saveDuration(newValue)
            }
        }
        .background(backgroundColor.ignoresSafeArea())
        .sheet(isPresented: $showSavePresetSheet) {
            savePresetSheet
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(spacing: 8) {
                Text(greetingLine)
                    .font(.custom("CormorantGaramond-SemiBold", size: 28))
                    .foregroundColor(primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(subtitleLine)
                    .font(.custom("Inter-Regular", size: 15))
                    .foregroundColor(secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            NavigationLink(destination: SettingsView().environmentObject(onboardingState)) {
                Image(systemName: "person.circle")
                    .font(.system(size: 22, weight: .light))
                    .foregroundColor(secondaryText)
            }
        }
    }

    private var greetingLine: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning." }
        if hour < 17 { return "Good afternoon." }
        return "Good evening."
    }

    private var subtitleLine: String {
        if isSessionActive { return "Your session is in progress." }
        if sessionStore.totalSessions == 0 { return "Start your first session." }
        return "Your attention is yours to direct."
    }

    // MARK: - Countdown Ring

    private var countdownRingSection: some View {
        VStack(spacing: 20) {
            ZStack {
                // Track
                Circle()
                    .stroke(ringTrackColor, lineWidth: 8)
                    .frame(width: 220, height: 220)

                // Progress arc
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        accentColor,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 220, height: 220)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: progress)

                // Time display
                VStack(spacing: 4) {
                    Text(remainingFormatted)
                        .font(.custom("CormorantGaramond-Medium", size: 48))
                        .foregroundColor(primaryText)
                        .monospacedDigit()

                    if !isSessionActive {
                        Stepper(value: $focusDurationMinutes, in: 5...120, step: 5) {
                            Text("\(focusDurationMinutes) min")
                                .font(.custom("Inter-Regular", size: 13))
                                .foregroundColor(secondaryText)
                        }
                        .frame(width: 140)
                        .tint(accentColor)
                    }
                }
            }

            // Start / Stop button
            Button(action: {
                isSessionActive ? stopSession() : startSession()
            }) {
                Text(isSessionActive ? "End Session" : "Begin")
                    .font(.custom("Inter-SemiBold", size: 16))
                    .foregroundColor(colorScheme == .dark ? DashboardColors.deepOlive : .white)
                    .frame(width: 160, height: 48)
                    .background(accentColor)
                    .cornerRadius(24)
            }
        }
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 16) {
            statCard(label: "Streak", value: "\(sessionStore.streak)", unit: "days")
            statCard(label: "Sessions", value: "\(sessionStore.totalSessions)", unit: "total")
            statCard(label: "Focus", value: sessionStore.focusHoursFormatted, unit: "")
        }
    }

    private func statCard(label: String, value: String, unit: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.custom("CormorantGaramond-SemiBold", size: 32))
                .foregroundColor(primaryText)

            Text(label)
                .font(.custom("Inter-Medium", size: 12))
                .foregroundColor(secondaryText)
                .textCase(.uppercase)
                .tracking(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(surfaceColor)
        .cornerRadius(12)
    }

    // MARK: - Save Preset Sheet

    private var savePresetSheet: some View {
        VStack(spacing: 24) {
            Text("Save as Preset")
                .font(.custom("CormorantGaramond-SemiBold", size: 24))
                .foregroundColor(primaryText)

            TextField("Preset name", text: $presetNameInput)
                .font(.custom("Inter-Regular", size: 16))
                .padding(12)
                .background(surfaceColor)
                .cornerRadius(8)

            HStack(spacing: 16) {
                Button("Skip") {
                    showSavePresetSheet = false
                }
                .font(.custom("Inter-Medium", size: 15))
                .foregroundColor(secondaryText)

                Button("Save") {
                    let preset = SessionPreset(
                        id: UUID(),
                        name: presetNameInput.trimmingCharacters(in: .whitespaces).isEmpty
                            ? "\(focusDurationMinutes) min session"
                            : presetNameInput.trimmingCharacters(in: .whitespaces),
                        durationMinutes: focusDurationMinutes,
                        selectedAppNames: restoredAppNames,
                        lastUsedAt: nil
                    )
                    var presets = PresetStore().load()
                    presets.append(preset)
                    PresetStore().save(presets)
                    savedPresets = presets
                    showSavePresetSheet = false
                }
                .font(.custom("Inter-SemiBold", size: 15))
                .foregroundColor(colorScheme == .dark ? DashboardColors.deepOlive : .white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(accentColor)
                .cornerRadius(24)
            }
        }
        .padding(32)
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.visible)
        .background(backgroundColor)
    }

    // MARK: - Timer Logic

    private func startSession() {
        sessionStartedAt = Date()
        elapsedSeconds = 0
        isSessionActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if elapsedSeconds < totalSeconds {
                elapsedSeconds += 1
            } else {
                stopSession(outcome: .completed)
                NotificationService.shared.fireSessionComplete()
            }
        }
    }

    private func stopSession(outcome: SessionOutcome = .earlyExit) {
        timer?.invalidate()
        timer = nil
        isSessionActive = false

        if let start = sessionStartedAt {
            let session = FocusSession(
                id: UUID(),
                startedAt: start,
                endedAt: Date(),
                durationSeconds: Int(elapsedSeconds),
                targetDurationSeconds: focusDurationMinutes * 60,
                selectedAppNames: restoredAppNames,
                outcome: outcome
            )
            sessionStore.record(session)
            sessionStartedAt = nil

            // Persist preferences for next launch
            SessionPreferencesStore().saveDuration(focusDurationMinutes)
            SessionPreferencesStore().saveSelectedApps(restoredAppNames)

            // Offer preset save on completion
            if outcome == .completed {
                presetNameInput = "\(focusDurationMinutes) min session"
                showSavePresetSheet = true
            }
        }
    }
}

// MARK: - Dashboard Colors

enum DashboardColors {
    static let deepOlive     = Color(red: 0.11, green: 0.15, blue: 0.10)  // #1C261A
    static let oliveSurface  = Color(red: 0.15, green: 0.19, blue: 0.13)  // #263121
    static let courtGreen    = Color(hex: "1B3A2D")
    static let cream         = Color(hex: "F5F0E8")
    static let warmWhite     = Color(hex: "FAF8F4")
    static let ink           = Color(hex: "0F0F0E")
    static let sage          = Color(hex: "7A8F7A")
    static let heritageGold  = Color(hex: "C5A55A")
}

// MARK: - Preview

#Preview {
    DashboardView(healthKit: HealthKitService())
        .preferredColorScheme(.dark)
}
