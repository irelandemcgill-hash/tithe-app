import SwiftUI

// MARK: - Dashboard View
// Launch pad for focus sessions. Shows stats, preset pills, and Begin Focus button.
// All session state lives in SessionService (injected via @EnvironmentObject).

struct DashboardView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var sessionService: SessionService
    @ObservedObject var healthKit: HealthKitService
    @Environment(\.colorScheme) var colorScheme

    @StateObject private var sessionStore = SessionStore()

    // Kept for save-preset sheet — reads from SessionPreferencesStore on appear
    @State private var focusDurationMinutes: Int = 25

    @State private var showingSetup: Bool = false
    @State private var showSavePresetSheet: Bool = false
    @State private var presetNameInput: String = ""
    @State private var restoredAppNames: [String] = []
    @State private var savedPresets: [SessionPreset] = []

    // Track the previous phase to detect completed -> idle transition for preset save sheet
    @State private var previousPhase: SessionPhase = .idle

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

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                headerSection
                beginFocusSection
                PresetPillsRow(presets: savedPresets, onSelect: { preset in
                    sessionService.beginSetupWithPreset(preset)
                    var presets = PresetStore().load()
                    if let idx = presets.firstIndex(where: { $0.id == preset.id }) {
                        presets[idx].lastUsedAt = Date()
                        PresetStore().save(presets)
                        savedPresets = presets
                    }
                    showingSetup = true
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
                // Restore selected app names from preferences
                if let savedApps = SessionPreferencesStore().loadSelectedApps() {
                    restoredAppNames = savedApps
                }
                savedPresets = PresetStore().load()
            }
            .onChange(of: sessionService.phase) { oldPhase, newPhase in
                // When a completed session transitions back to idle, offer preset save
                if case .completed = oldPhase, case .idle = newPhase {
                    presetNameInput = "\(sessionService.durationMinutes) min session"
                    focusDurationMinutes = sessionService.durationMinutes
                    restoredAppNames = sessionService.selectedAppNames
                    showSavePresetSheet = true
                }
            }
        }
        .background(backgroundColor.ignoresSafeArea())
        .sheet(isPresented: $showSavePresetSheet) {
            savePresetSheet
        }
        .fullScreenCover(isPresented: $showingSetup) {
            SessionSetupView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        }
        .fullScreenCover(
            isPresented: Binding(
                get: { sessionService.phase.isActive },
                set: { _ in }  // read-only — only SessionService controls dismissal
            )
        ) {
            ActiveSessionView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
                .interactiveDismissDisabled(true)
        }
        .fullScreenCover(
            isPresented: Binding(
                get: { sessionService.phase.isTerminal },
                set: { _ in }  // dismissed by returnToIdle()
            )
        ) {
            SessionCompleteView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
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
        if sessionStore.totalSessions == 0 { return "Start your first session." }
        return "Your attention is yours to direct."
    }

    // MARK: - Begin Focus Section

    private var beginFocusSection: some View {
        Button(action: {
            sessionService.beginSetup()
            showingSetup = true
        }) {
            Text("Begin Focus")
                .font(.custom("CormorantGaramond-SemiBold", size: 20))
                .foregroundColor(DashboardColors.warmWhite)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(accentColor)
                .cornerRadius(12)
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
        .environmentObject(OnboardingState())
        .environmentObject(SessionService())
        .preferredColorScheme(.dark)
}
