import SwiftUI
import FamilyControls

// MARK: - Dashboard View
// Launch pad for focus sessions. Luxury private-club aesthetic with layered depth.
// Stats are hidden until earned — appear after first completed session.
// All session state lives in SessionService (injected via @EnvironmentObject).

struct DashboardView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @ObservedObject var healthKit: HealthKitService

    @StateObject private var sessionStore = SessionStore()

    @State private var focusDurationMinutes: Int = 25
    @State private var showingSetup: Bool = false
    @State private var showSavePresetSheet: Bool = false
    @State private var presetNameInput: String = ""
    @State private var restoredAppNames: [String] = []
    @State private var savedPresets: [SessionPreset] = []
    @State private var showUpsellModal = false

    // Animation states
    @State private var greetingVisible = false
    @State private var cardVisible = false
    @State private var statsVisible = false
    @State private var quoteVisible = false

    @Environment(\.colorScheme) private var colorScheme

    // MARK: - Body

    var body: some View {
        ZStack {
            backgroundLayer

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 12)

                    // Top bar — logo + settings
                    topBar
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 44)

                    // Greeting — large, confident, staggered entry
                    greetingSection
                        .padding(.horizontal, 28)
                        .opacity(greetingVisible ? 1 : 0)
                        .offset(y: greetingVisible ? 0 : 12)

                    Spacer().frame(height: 40)

                    // Trial banner — shown on day 10 (trialDaysRemaining <= 4) while still in trial
                    if subscriptionService.isInTrial && subscriptionService.trialDaysRemaining <= 4 {
                        TrialBannerCardView()
                            .environmentObject(subscriptionService)
                            .padding(.horizontal, 28)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        Spacer().frame(height: 16)
                    }

                    // Primary CTA — Begin Focus card with depth
                    beginFocusCard
                        .padding(.horizontal, 28)
                        .opacity(cardVisible ? 1 : 0)
                        .offset(y: cardVisible ? 0 : 16)

                    Spacer().frame(height: 28)

                    // Active streak banner (when streak > 0)
                    if sessionStore.streak > 0 {
                        streakBanner
                            .padding(.horizontal, 28)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        Spacer().frame(height: 28)
                    }

                    // Presets — show always (empty state renders "New Preset" pill)
                    presetSection
                        .padding(.horizontal, 28)
                    Spacer().frame(height: 28)

                    // Stats — hidden until earned, reveal with animation
                    if sessionStore.totalSessions > 0 {
                        statsSection
                            .padding(.horizontal, 28)
                            .opacity(statsVisible ? 1 : 0)
                            .offset(y: statsVisible ? 0 : 12)
                        Spacer().frame(height: 28)
                    }

                    // Worthy Habits card — appears after quiz completion
                    DashboardHabitCard()
                        .padding(.horizontal, 28)
                    Spacer().frame(height: 28)

                    // Divider line — thin, premium
                    Rectangle()
                        .fill(TitheColors.divider)
                        .frame(height: 0.5)
                        .padding(.horizontal, 56)
                        .opacity(quoteVisible ? 1 : 0)

                    Spacer().frame(height: 28)

                    // Motivational quote card
                    quoteCard
                        .padding(.horizontal, 28)
                        .opacity(quoteVisible ? 1 : 0)

                    Spacer().frame(height: 60)
                }
                .onAppear {
                    loadData()
                    animateEntrance()
                }
                .onChange(of: focusDurationMinutes) { _, newValue in
                    SessionPreferencesStore().saveDuration(newValue)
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
        .task {
            if subscriptionService.isInTrial && subscriptionService.trialDaysRemaining <= 3 {
                showUpsellModal = true
            }
        }
        .onChange(of: subscriptionService.isInTrial) { _, inTrial in
            // Fallback: if .task fired before setup() completed, trigger upsell once isInTrial updates
            if inTrial && subscriptionService.trialDaysRemaining <= 3 && !showUpsellModal {
                showUpsellModal = true
            }
        }
        .fullScreenCover(isPresented: $showUpsellModal) {
            UpsellModalView(
                trialDaysRemaining: subscriptionService.trialDaysRemaining,
                trialStats: TrialStats(
                    trialDays: 14 - subscriptionService.trialDaysRemaining,
                    totalHours: Double(sessionStore.totalFocusMinutes) / 60.0,
                    totalSessions: sessionStore.totalSessions
                ),
                selectedMethod: onboardingState.selectedMethod?.rawValue ?? "",
                titheAmount: onboardingState.titheAmount
            )
            .environmentObject(subscriptionService)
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

    // MARK: - Data Loading

    private func loadData() {
        if let savedDuration = SessionPreferencesStore().loadDuration() {
            focusDurationMinutes = savedDuration
        }
        if let savedApps = SessionPreferencesStore().loadSelectedApps() {
            restoredAppNames = savedApps
        }
        savedPresets = PresetStore().load()
    }

    // MARK: - Staggered Entrance Animation

    private func animateEntrance() {
        withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
            greetingVisible = true
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
            cardVisible = true
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
            statsVisible = true
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.7)) {
            quoteVisible = true
        }
    }

    // MARK: - Background Layer

    private var backgroundLayer: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            // Soft chartreuse glow — top center, very subtle
            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.chartreuse.opacity(colorScheme == .dark ? 0.03 : 0.05),
                    Color.clear
                ]),
                center: .top,
                startRadius: 0,
                endRadius: 500
            )
            .ignoresSafeArea()

            // Court green glow — bottom right, creates asymmetric depth
            RadialGradient(
                gradient: Gradient(colors: [
                    TitheColors.courtGreen.opacity(colorScheme == .dark ? 0.06 : 0.03),
                    Color.clear
                ]),
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            // Noise texture overlay — adds materiality
            Rectangle()
                .fill(.ultraThinMaterial.opacity(colorScheme == .dark ? 0.02 : 0.01))
                .ignoresSafeArea()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            TitheLogo(size: 22, color: TitheColors.primaryText)

            Spacer()

            NavigationLink(destination: SettingsView()
                .environmentObject(onboardingState)
                .environmentObject(authService)
                .environmentObject(subscriptionService)
            ) {
                Image(systemName: "person.circle")
                    .font(.system(size: 20, weight: .ultraLight))
                    .foregroundColor(TitheColors.secondaryText)
            }
            .accessibilityLabel("Settings")
        }
        .padding(.vertical, 4)
    }

    // MARK: - Greeting Section

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greetingLine)
                .font(TitheTypography.displayMedium)
                .foregroundColor(TitheColors.primaryText)
                .lineSpacing(-2)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(subtitleLine)
                .font(TitheTypography.bodyLarge)
                .foregroundColor(TitheColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private var greetingLine: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good\nmorning." }
        if hour < 17 { return "Good\nafternoon." }
        return "Good\nevening."
    }

    private var subtitleLine: String {
        if sessionStore.totalSessions == 0 { return "Start your first session." }
        if sessionStore.streak > 2 {
            return "\(sessionStore.streak)-day streak. Keep it going."
        }
        return "Your attention is yours to direct."
    }

    // MARK: - Begin Focus Card

    private var beginFocusCard: some View {
        let durationOptions = stride(from: 5, through: 120, by: 5).map { Int($0) }
        let loadedAppNames = SessionPreferencesStore().loadSelectedApps() ?? []
        let methodLabel: String = {
            switch AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) {
            case "future":
                // Use the user's chosen destination type (savings vs investments)
                if let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.destinationType),
                   let dest = DestinationType(rawValue: raw) {
                    return dest.label
                }
                return "savings"
            case "cause":     return "charity"
            case "wellbeing": return "fitness"
            default:          return "savings"
            }
        }()
        let amount = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)

        return ZStack {
            // Layered card with frosted glass + depth shadow
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.forest.opacity(0.5)
                        : TitheColors.surface.opacity(0.75)
                )
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                )
                .shadow(
                    color: TitheColors.courtGreen.opacity(colorScheme == .dark ? 0.25 : 0.08),
                    radius: 24,
                    x: 0,
                    y: 12
                )

            VStack(spacing: 12) {
                // Chartreuse accent dot — minimal, premium
                Circle()
                    .fill(TitheColors.chartreuse.opacity(0.8))
                    .frame(width: 6, height: 6)

                Text("Quick Focus")
                    .font(TitheTypography.headlineLarge)
                    .foregroundColor(TitheColors.primaryText)
                    .tracking(0.5)

                // Scroll wheel duration picker — replaces Stepper
                Picker("Focus Duration", selection: $focusDurationMinutes) {
                    ForEach(durationOptions, id: \.self) { mins in
                        Text("\(mins) min").tag(mins)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 120)
                .background(Color.clear)
                .onChange(of: focusDurationMinutes) { _, _ in
                    UISelectionFeedbackGenerator().selectionChanged()
                }

                // Compact summary: "25 min · $10 to savings · 6 apps blocked"
                Text("\(focusDurationMinutes) min \u{00B7} $\(Int(amount)) to \(methodLabel) \u{00B7} \(loadedAppNames.count) apps blocked")
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText)
                    .padding(.bottom, 2)

                // "Change apps" link
                Button("Change apps") { showingSetup = true }
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.secondaryText.opacity(0.6))
                    .padding(.bottom, 4)

                // Start button — launches session directly when app selection exists
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
                       let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                        sessionService.startSession(durationMinutes: focusDurationMinutes, activitySelection: selection)
                    } else if !loadedAppNames.isEmpty {
                        sessionService.startSession(durationMinutes: focusDurationMinutes, selectedAppNames: loadedAppNames)
                    } else {
                        sessionService.beginSetup()
                        showingSetup = true
                    }
                } label: {
                    Text("Start Focus")
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(TitheColors.accentForeground)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(TitheColors.accent)
                        .cornerRadius(TitheSpacing.radiusPill)
                }

                // Accent dot
                Circle()
                    .fill(TitheColors.chartreuse.opacity(0.8))
                    .frame(width: 6, height: 6)
            }
            .padding(.vertical, 20)
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .accessibilityLabel("Quick focus session, \(focusDurationMinutes) minutes")
        .accessibilityHint("Scroll to set duration, then tap Start Focus")
    }

    // MARK: - Streak Banner

    private var streakBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.system(size: 14))
                .foregroundColor(TitheColors.chartreuse)

            Text("\(sessionStore.streak)-day streak")
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Text(streakMessage)
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.chartreuse.opacity(0.08)
                        : TitheColors.chartreuse.opacity(0.1)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(TitheColors.chartreuse.opacity(0.15), lineWidth: 0.5)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(sessionStore.streak) day streak, \(streakMessage)")
    }

    private var streakMessage: String {
        if sessionStore.streak >= 30 { return "Unstoppable." }
        if sessionStore.streak >= 14 { return "Building something real." }
        if sessionStore.streak >= 7 { return "One week strong." }
        if sessionStore.streak >= 3 { return "Momentum building." }
        return "Keep showing up."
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
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                // Fill scroll wheel with preset duration — no setup modal
                focusDurationMinutes = preset.durationMinutes
                // Persist preset's app names so compact summary reflects them
                SessionPreferencesStore().saveSelectedApps(preset.selectedAppNames)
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
        }
    }

    // MARK: - Stats Section (hidden until earned)

    private var statsSection: some View {
        HStack(spacing: 10) {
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
            statCard(
                value: tithesTriggered,
                label: "Tithes",
                icon: "arrow.up.right"
            )
        }
        .animation(.easeOut(duration: 0.4), value: sessionStore.totalSessions)
    }

    private var tithesTriggered: String {
        let store = ConsequenceStore()
        return "\(store.loadAll().count)"
    }

    private func statCard(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .light))
                .foregroundColor(TitheColors.chartreuse.opacity(0.6))

            Text(value)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)

            Text(label)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.forest.opacity(0.25)
                        : TitheColors.surface.opacity(0.5)
                )
                .shadow(
                    color: Color.black.opacity(colorScheme == .dark ? 0.15 : 0.03),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label)")
    }

    // MARK: - Quote Card

    private var quoteCard: some View {
        VStack(spacing: 0) {
            Text(currentQuote)
                .font(TitheTypography.scriptMedium)
                .foregroundColor(TitheColors.primaryText.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
        .accessibilityLabel("Daily quote: \(currentQuote)")
    }

    private var currentQuote: String {
        let quotes = CopyBank.dashboardGreetings.isEmpty
            ? ["The cost of a thing is the amount of life you exchange for it."]
            : CopyBank.dashboardGreetings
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
                .padding(14)
                .background(TitheColors.surface)
                .cornerRadius(12)

            HStack(spacing: 16) {
                Button("Skip") {
                    showSavePresetSheet = false
                }
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.secondaryText)

                Button("Save") {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(TitheColors.accent)
                .cornerRadius(TitheSpacing.radiusPill)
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
            .environmentObject(AuthService())
            .environmentObject(SessionService())
            .environmentObject(FocusAuthorizationService())
            .environmentObject(SubscriptionService())
    }
    .preferredColorScheme(.dark)
}
