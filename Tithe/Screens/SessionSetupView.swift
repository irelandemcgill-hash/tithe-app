import SwiftUI
import SwiftData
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
    @Environment(\.modelContext) private var modelContext

    // MARK: - Local State

    @State private var durationMinutes: Int = 25
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showPicker: Bool = false
    @State private var showWheelSheet: Bool = false
    @State private var pickerHours: Int = 0
    @State private var pickerMinutes: Int = 25
    /// The permission prompt currently on screen, or nil for none. Replaces a
    /// `Bool` so that explain → failed is a change of identity, not a re-arm.
    @State private var authPrompt: AuthPromptPresentation? = nil

    // Redirect recommendation card — computed once on appear, nil = no card.
    @State private var recommendation: RedirectRecommendation? = nil
    @State private var recommendationApplied: Bool = false

    private let presetDurations = [15, 25, 45, 60]

    private var hasApps: Bool {
        BlockedApps.hasSomethingToShield(activitySelection)
    }

    /// Begin is enabled once there is a duration AND something to shield.
    ///
    /// BUG FIX (2026-07-27): this previously required `applicationTokens`
    /// specifically, while `hasApps` above — which drives the summary line the
    /// member reads — also accepts `categoryTokens`. A member who shielded a
    /// whole CATEGORY ("Social") and no individual apps saw their selection
    /// acknowledged on screen and then found Begin still dead, with nothing
    /// explaining why. Both now agree on `hasApps`.
    ///
    /// SIMULATOR: Apple's Screen Time daemon never grants on a simulator, so
    /// `FamilyActivityPicker` always returns an empty selection and Begin
    /// could never unlock there. Duration alone is sufficient in that
    /// environment — same bypass `Screen8_AppSelection` already carries.
    /// Absent from device builds, where a real selection remains required.
    private var canStart: Bool {
        #if targetEnvironment(simulator)
        return durationMinutes > 0
        #else
        return durationMinutes > 0 && hasApps
        #endif
    }

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM"
        return formatter.string(from: Date()).uppercased()
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            AppGradient.pearl.ignoresSafeArea()

            // Scroll container (2026-07-08 AX5 sweep, F2): the fixed cover was
            // an inescapable trap at the largest type size — presented as a
            // fullScreenCover with no drag-dismiss, and BOTH Begin and Cancel
            // sat below the fold. House pattern (ExitConfirmView): minHeight
            // pins the content to the viewport at standard sizes so the Spacer
            // keeps the cover's fixed composition (basedOnSize = no scroll, no
            // bounce there); at accessibility sizes the content grows past the
            // viewport and simply scrolls.
            GeometryReader { geo in
                ScrollView(showsIndicators: false) {
                    setupContent
                        .frame(minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $activitySelection)
        .sheet(isPresented: $showWheelSheet) { durationWheelSheet }
        .onChange(of: activitySelection) { _, newSelection in
            if let encoded = try? JSONEncoder().encode(newSelection) {
                AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)
            }
        }
        .onAppear {
            // The member's saved preference, not the service's last-known
            // value — sessionService.durationMinutes still holds its default
            // (25) until a session actually starts, which is how the home
            // card's "45" opened setup reading "25" (founder, build-26 walk).
            // Setup is now the ONLY door into a session, so it owns both
            // reading and (on Begin) saving the preference.
            durationMinutes = SessionPreferencesStore().loadDuration()
                ?? sessionService.durationMinutes
            if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
               let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                activitySelection = saved
            }
            loadRecommendationIfNeeded()
        }
        // The alert used to fire and forget: tapping Enable Access dismissed it,
        // the request threw, and nothing observed the result — so a member whose
        // grant kept failing got this same alert on every Begin with no reason
        // and no other move. It now carries the reason and the next step that
        // matches the cause.
        //
        // Driven by one optional value rather than a Bool, on the house
        // item-presentation idiom (`LedgerView.fulfillTarget`, `id = UUID()` per
        // instance). Each presentation carries a fresh identity, so the
        // explain → failed transition is a NEW alert rather than a second `true`
        // written onto a Bool that is still animating its dismissal — the state
        // in which SwiftUI drops re-presentation.
        .alert(
            "Screen Time Access Required",
            isPresented: Binding(
                get: { authPrompt != nil },
                set: { isPresented in if !isPresented { authPrompt = nil } }
            ),
            presenting: authPrompt
        ) { presentation in
            Button(CopyBank.ScreenTimeGate.enableCTA) {
                Task {
                    await focusAuthService.requestAuthorization()
                    authPrompt = FocusAuthorizationPrompt.next(
                        isAuthorized: focusAuthService.isAuthorized,
                        lastFailure: focusAuthService.lastFailure
                    ).map(AuthPromptPresentation.init)
                }
            }
            if case .failed = presentation.prompt {
                // Lands on Tithe's own Settings page, not the pane the bucket's
                // hint names — iOS exposes no public deep link to Screen Time,
                // Content & Privacy Restrictions, or Apple Account. The hint text
                // is the remedy; this button only shortens the walk to Settings.
                Button(CopyBank.ScreenTimeGate.openSettingsCTA) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { presentation in
            Text(CopyBank.ScreenTimeFailure.alertMessage(for: presentation.prompt))
        }
    }

    private var setupContent: some View {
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

                // Redirect recommendation — one sentence, one CTA, quiet
                // dismiss. Inline and never blocking: sits below the config
                // controls, above the cover display.
                if let recommendation {
                    recommendationCard(recommendation)
                        .padding(.top, Space.lg)
                        .transition(.opacity)
                }

                Spacer(minLength: Space.lg)

                // Cover display (lower graphite area) — champagne hero.
                // Dynamic-Type management (AppDesignSystem Rule #10): uncapped,
                // the 46pt display face tripled at AX5 and broke mid-word
                // (MINU/TES). The cap alone still left ~89pt — "MINUTES" is a
                // single word that must fit the measure, and a bare scale
                // factor never engages while wrapping is legal. lineLimit(2)
                // makes the scale factor operative (ExitConfirmView's numeral
                // device); the 0.5 floor covers 3-digit custom durations. At
                // standard sizes all three are no-ops — the hero is two lines
                // at 46pt exactly as shipped.
                Text("\(durationMinutes) minutes\nfor focus.".uppercased())
                    .font(AppFont.displayHero)
                    .tracking(AppFont.Track.displayHero)
                    .foregroundColor(AppColor.ink)        // ink on baby-blue ground
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)

                consequenceRow
                    .padding(.top, Space.lg)

                // Primary — champagne CreamPill on the dark ground.
                CreamPill(title: "Begin", isEnabled: canStart) {
                    guard focusAuthService.isAuthorized else {
                        // A prior failure keeps its explanation; a first ask gets
                        // the reason the permission is needed.
                        authPrompt = AuthPromptPresentation(
                            FocusAuthorizationPrompt.next(
                                isAuthorized: false,
                                lastFailure: focusAuthService.lastFailure
                            ) ?? .explain
                        )
                        return
                    }
                    TitheHaptics.commit()
                    focusAuthService.resetStrikes()
                    // The chosen duration becomes the saved preference — the
                    // dashboard card's chips used to own this write.
                    SessionPreferencesStore().saveDuration(durationMinutes)
                    sessionService.startSession(durationMinutes: durationMinutes, activitySelection: activitySelection)
                    dismiss()
                }
                .padding(.top, Space.lg)

                QuietAction(title: "Cancel", surface: .light) {
                    // `.setup` had no exit path: dismissing left the phase parked
                    // there forever. Both the hard paywall (TitheApp) and the
                    // behaviour-audit prompt are keyed on `phase == .idle`, so an
                    // unentitled member could tap Begin → Cancel and never see the
                    // paywall again until a cold launch. reconcile() also no-ops in
                    // `.setup`, so nothing else recovered it. (audit P1)
                    sessionService.returnToIdle()
                    dismiss()
                }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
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

    // MARK: - Recommendation Card

    /// One sentence + one CTA + a quiet dismiss. Applying writes the
    /// recommended method through OnboardingState (the same App Group write
    /// Settings makes) and confirms in-card; dismissing snoozes the card for
    /// the rest of the day.
    private func recommendationCard(_ rec: RedirectRecommendation) -> some View {
        typealias Copy = RedirectRecommendationEngine.Copy
        return VStack(alignment: .leading, spacing: Space.xs) {
            HStack(alignment: .center) {
                AppText.eyebrow(Copy.cardKicker, color: AppColor.ink40)
                Spacer()
                Button(action: dismissRecommendation) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColor.ink40)
                        // 44pt target around the 11pt glyph; visual size unchanged.
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .accessibilityLabel("Dismiss suggestion")
                .accessibilityHint("Hides this suggestion for the rest of the day")
            }

            Text(recommendationApplied ? Copy.appliedConfirmation(for: rec.method) : rec.rationale)
                .font(AppFont.body)
                .foregroundColor(AppColor.ink)
                .fixedSize(horizontal: false, vertical: true)

            if !recommendationApplied {
                Button {
                    applyRecommendation(rec)
                } label: {
                    Text(Copy.ctaLabel(for: rec.method).uppercased())
                        .font(AppFont.ctaLabel)
                        .tracking(AppFont.Track.ctaLabel)
                        .foregroundColor(AppColor.ink)
                        .padding(.horizontal, Space.md)
                        .frame(minHeight: 36)
                        .overlay(Capsule().strokeBorder(AppColor.ink.opacity(0.30), lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .padding(.top, Space.xxs)
                .accessibilityLabel(Copy.ctaLabel(for: rec.method))
            }
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, Space.sm)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .strokeBorder(AppColor.hair, lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
    }

    /// Computed once per appearance. Nothing renders when the engine returns
    /// nil or the card was dismissed earlier today.
    private func loadRecommendationIfNeeded() {
        guard recommendation == nil,
              !recommendationApplied,
              !RedirectRecommendationEngine.CardDismissal.isDismissedToday() else { return }
        recommendation = RedirectRecommendationEngine(modelContext: modelContext).recommendation()
    }

    /// Deliberate, user-initiated method change — identical to the write
    /// Settings makes (OnboardingState persists to AppGroup.Keys.selectedMethod).
    private func applyRecommendation(_ rec: RedirectRecommendation) {
        TitheHaptics.selection()
        onboardingState.selectedMethod = rec.method
        withAnimation { recommendationApplied = true }
    }

    private func dismissRecommendation() {
        RedirectRecommendationEngine.CardDismissal.recordDismissal()
        withAnimation { recommendation = nil }
    }

    // MARK: - Consequence row (hairline-bracketed, cream on the dark cover)

    private var consequenceRow: some View {
        VStack(alignment: .leading, spacing: Space.xxs) {
            Rectangle().fill(AppColor.hair).frame(height: 1)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    AppText.eyebrow("If you step away", color: AppColor.ink40)
                    Text(coverConsequence)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }
            .padding(.vertical, 12)
            Rectangle().fill(AppColor.hair).frame(height: 1)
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
            // Build 25: reflect the member-chosen PRIMARY metric (was hardcoded
            // steps — a workouts member read "8,000 steps", build-24 walk Fail #2).
            guard let goal = CompoundFitnessGoal.fromOnboarding() else { return "Your fitness goal stands" }
            let unit: String
            switch goal.primary.type {
            case .steps: unit = "steps"
            case .activeCalories: unit = "calories"
            case .exerciseMinutes: unit = "active minutes"
            case .specificWorkout: unit = "workouts"
            }
            let base = "\(Int(goal.primary.target).formatted()) \(unit)"
            if let secondary = goal.secondary {
                return "\(base) + \(Int(secondary.target)) active minutes"
            }
            return base
        }
    }
}

// MARK: - AuthPromptPresentation

/// One presentation of the Screen Time permission alert.
///
/// Identity is per-instance (`UUID()`), matching `LedgerView.FulfilledToastModel`.
/// That is the whole point of the type: it makes the explain → failed transition a
/// distinct presentation, so it cannot be swallowed as a re-arm of a Bool that is
/// mid-dismiss. The prompt itself is a value; the identity is the presentation.
private struct AuthPromptPresentation: Identifiable {
    let id = UUID()
    let prompt: FocusAuthorizationPrompt

    init(_ prompt: FocusAuthorizationPrompt) {
        self.prompt = prompt
    }
}

// MARK: - Preview

#Preview {
    SessionSetupView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
