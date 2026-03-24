import SwiftUI

// MARK: - Dashboard View
// Launch pad for focus sessions. Texture + depth aesthetic.
// Stats are hidden until earned — appear after first completed session.
// All session state lives in SessionService (injected via @EnvironmentObject).

struct DashboardView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @ObservedObject var healthKit: HealthKitService

    @StateObject private var sessionStore = SessionStore()

    @State private var focusDurationMinutes: Int = 25
    @State private var showingSetup: Bool = false
    @State private var showSavePresetSheet: Bool = false
    @State private var presetNameInput: String = ""
    @State private var restoredAppNames: [String] = []
    @State private var savedPresets: [SessionPreset] = []

    @Environment(\.colorScheme) private var colorScheme

    // MARK: - Body

    var body: some View {
        ZStack {
            // Layered background with subtle texture
            backgroundLayer

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Top breathing room
                    Spacer().frame(height: 20)

                    // Logo + Settings
                    topBar
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 40)

                    // Greeting — large, confident
                    greetingSection
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 48)

                    // Primary action — Begin Focus
                    beginFocusCard
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 32)

                    // Presets — only if they exist
                    if !savedPresets.isEmpty {
                        presetSection
                            .padding(.horizontal, 28)
                        Spacer().frame(height: 32)
                    }

                    // Stats — hidden until earned
                    if sessionStore.totalSessions > 0 {
                        statsSection
                            .padding(.horizontal, 28)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        Spacer().frame(height: 32)
                    }

                    // Motivational quote card
                    quoteCard
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 60)
                }
                .onAppear {
                    if let savedDuration = SessionPreferencesStore().loadDuration() {
                        focusDurationMinutes = savedDuration
                    }
                    if let savedApps = SessionPreferencesStore().loadSelectedApps() {
                        restoredAppNames = savedApps
                    }
                    savedPresets = PresetStore().load()
                }
                .onChange(of: sessionService.phase) { oldPhase, newPhase in
                    if case .completed = oldPhase, case .idle = newPhase {
                        presetNameInput = "\(sessionService.durationMinutes) min session"
                        focusDurationMinutes = sessionService.durationMinutes
                        restoredAppNames = sessionService.selectedAppNames
                        showSavePresetSheet = true
                    }
                }
            }
        }
        .sheet(isPresented: $showSavePresetSheet) {
            savePresetSheet
        }
        .fullScreenCover(isPresented: $showingSetup) {
            SessionSetupView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
                .environmentObject(focusAuthService)
        }
        .fullScreenCover(
            isPresented: Binding(
                get: { sessionService.phase.isActive },
                set: { _ in }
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
                set: { _ in }
            )
        ) {
            SessionCompleteView()
                .environmentObject(sessionService)
                .environmentObject(onboardingState)
        }
    }

    // MARK: - Background Layer

    private var backgroundLayer: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            // Subtle radial glow from top-center — adds depth
            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.chartreuse.opacity(colorScheme == .dark ? 0.04 : 0.06),
                    Color.clear
                ]),
                center: .top,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()

            // Second glow from bottom-right — asymmetric for visual interest
            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.courtGreen.opacity(colorScheme == .dark ? 0.08 : 0.03),
                    Color.clear
                ]),
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            TitheLogo(size: 24, color: TitheColors.primaryText)

            Spacer()

            NavigationLink(destination: SettingsView().environmentObject(onboardingState)) {
                Image(systemName: "person.circle")
                    .font(.system(size: 20, weight: .light))
                    .foregroundColor(TitheColors.secondaryText)
            }
        }
    }

    // MARK: - Greeting Section

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(greetingLine)
                .font(TitheTypography.displayMedium)
                .foregroundColor(TitheColors.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(subtitleLine)
                .font(TitheTypography.bodyLarge)
                .foregroundColor(TitheColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var greetingLine: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good\nmorning." }
        if hour < 17 { return "Good\nafternoon." }
        return "Good\nevening."
    }

    private var subtitleLine: String {
        if sessionStore.totalSessions == 0 { return "Start your first session." }
        return "Your attention is yours to direct."
    }

    // MARK: - Begin Focus Card

    private var beginFocusCard: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            sessionService.beginSetup()
            showingSetup = true
        }) {
            ZStack {
                // Frosted glass card
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        colorScheme == .dark
                            ? TitheColors.forest.opacity(0.6)
                            : Color.white.opacity(0.8)
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.ultraThinMaterial)
                    )
                    .shadow(
                        color: TitheColors.courtGreen.opacity(colorScheme == .dark ? 0.3 : 0.1),
                        radius: 20,
                        x: 0,
                        y: 10
                    )

                VStack(spacing: 16) {
                    // Chartreuse accent line at top
                    RoundedRectangle(cornerRadius: 1)
                        .fill(TitheColors.chartreuse.opacity(0.6))
                        .frame(width: 40, height: 2)

                    Text("Begin Focus")
                        .font(TitheTypography.headlineLarge)
                        .foregroundColor(TitheColors.primaryText)

                    Text("\(focusDurationMinutes) min")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)

                    // Chartreuse accent line at bottom
                    RoundedRectangle(cornerRadius: 1)
                        .fill(TitheColors.chartreuse.opacity(0.6))
                        .frame(width: 40, height: 2)
                }
                .padding(.vertical, 36)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 160)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(TithePrimaryButtonStyle())
    }

    // MARK: - Preset Section

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(1.2)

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
        }
    }

    // MARK: - Stats Section (hidden until earned)

    private var statsSection: some View {
        HStack(spacing: 12) {
            statCard(
                value: "\(sessionStore.streak)",
                label: "Day Streak",
                icon: "flame"
            )
            statCard(
                value: "\(sessionStore.totalSessions)",
                label: "Sessions",
                icon: "checkmark.circle"
            )
            statCard(
                value: sessionStore.focusHoursFormatted,
                label: "Focus",
                icon: "clock"
            )
        }
        .animation(.easeOut(duration: 0.4), value: sessionStore.totalSessions)
    }

    private func statCard(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .light))
                .foregroundColor(TitheColors.chartreuse.opacity(0.7))

            Text(value)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)

            Text(label)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(0.6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.forest.opacity(0.3)
                        : Color.white.opacity(0.6)
                )
                .shadow(
                    color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.04),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        )
    }

    // MARK: - Quote Card

    private var quoteCard: some View {
        VStack(spacing: 16) {
            Text(currentQuote)
                .font(TitheTypography.scriptMedium)
                .foregroundColor(TitheColors.primaryText.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Rectangle()
                .fill(TitheColors.chartreuse.opacity(0.3))
                .frame(width: 24, height: 1)
        }
        .padding(.vertical, 28)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.forest.opacity(0.15)
                        : Color.white.opacity(0.4)
                )
        )
    }

    private var currentQuote: String {
        let quotes = [
            "The cost of a thing is the amount of life you exchange for it.",
            "Attention is the rarest form of generosity.",
            "What you pay attention to grows.",
            "Discipline is choosing between what you want now and what you want most.",
            "The present moment is the only moment available to us."
        ]
        // Rotate daily
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return quotes[dayOfYear % quotes.count]
    }

    // MARK: - Save Preset Sheet

    private var savePresetSheet: some View {
        VStack(spacing: 24) {
            Text("Save as Preset")
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            TextField("Preset name", text: $presetNameInput)
                .font(TitheTypography.bodyMedium)
                .padding(12)
                .background(TitheColors.surface)
                .cornerRadius(8)

            HStack(spacing: 16) {
                Button("Skip") {
                    showSavePresetSheet = false
                }
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.secondaryText)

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
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.accentForeground)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(TitheColors.accent)
                .cornerRadius(24)
            }
        }
        .padding(32)
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.visible)
        .background(TitheColors.background)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        DashboardView(healthKit: HealthKitService())
            .environmentObject(OnboardingState())
            .environmentObject(SessionService())
            .environmentObject(FocusAuthorizationService())
    }
    .preferredColorScheme(.dark)
}
