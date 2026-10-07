import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var bankService: BankConnectionService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @EnvironmentObject var scheduleService: ScheduleService
    @EnvironmentObject var calendarService: CalendarService
    @EnvironmentObject var auditService: AuditService
    @ObservedObject var notifications = NotificationService.shared
    @Environment(\.dismiss) var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var calendarSyncEnabled: Bool = AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled)
    @State private var showCalendarDeniedSheet = false
    @State private var showDeleteConfirmation = false
    /// FD-132, staged 2026-09-20. Shown when `deleteAccount()` throws — see
    /// `shouldShowDeletionFailedAlert(afterCatching:)`.
    @State private var showDeletionFailedAlert = false
    /// Plan 2026-09-30-apple-token-revocation. Shown when Apple could not confirm at
    /// deletion; offers deletion without revoking and names the manual path (P-167 to P-169).
    @State private var showAppleNotConfirmedAlert = false
    @State private var showSignOutConfirmation = false
    // Method switcher + charity picker (build 23) — see the structs' header
    // comments in Screen6_Redirect.swift. Both need DonationService, which is
    // in the environment (TitheApp injects it at the Gate-4 Group level).
    @State private var showMethodSwitcher = false
    @State private var showFitnessEditor = false
    /// Monthly standard editor (R7). No companion @State for the VALUE: the row
    /// reads `OnboardingStore` directly, and toggling this flag back to false on
    /// dismiss re-evaluates the body, so the row cannot show a stale figure.
    /// Same idiom as the workouts benchmark in `fitnessGoalRowValue`.
    @State private var showMonthlyStandardEditor = false
    @State private var showCharityPicker = false
    @State private var isDeletingAccount = false
    /// The shield's ground (spec §4.4, CL-8): espresso radial DEFAULT, or the
    /// `shieldPhotoGround` photograph behind this setting. Replaces the
    /// retired `tithe.session.timerStyle` TestFlight comparison toggle
    /// (CL-5: "the dial is the only style now" — there is no longer a
    /// second timer treatment to compare, only a ground to choose).
    @AppStorage(SessionGroundPreference.key) private var sessionGround = SessionGroundPreference.espresso
    @State private var showingPlaidLink = false
    @State private var showValuesQuiz = false
    @State private var showRetakeAudit = false
    @State private var showStartingSchedule = false
    @State private var showingRevokeConfirm = false
    @State private var isRevoking = false
    @State private var destinationRelinkError: String?
    @State private var isDestinationLinking = false
    @State private var sourceRelinkError: String?
    @State private var isSourceLinking = false

    @StateObject private var googleCalendar = GoogleCalendarService()
    @State private var showGoogleDisconnectConfirm = false

    /// Row label across the four Google Calendar states.
    private var googleCalendarRowLabel: String {
        if googleCalendar.isDisconnecting { return "Disconnecting" }
        if googleCalendar.isConnecting { return "Connecting" }
        return googleCalendar.isConnected ? "Google Calendar connected" : "Connect Google Calendar"
    }

    /// Sign-out threw (Firebase keychain error class) — surfaced instead of
    /// silently leaving the member signed in (2026-07 hardening).
    @State private var showSignOutError = false

    // MARK: - Notification Category Preferences
    @AppStorage("tithe.notif.remindersEnabled")    private var notifReminders: Bool    = true
    @AppStorage("tithe.notif.streaksEnabled")      private var notifStreaks: Bool      = true
    @AppStorage("tithe.notif.summariesEnabled")    private var notifSummaries: Bool    = true
    @AppStorage("tithe.notif.subscriptionEnabled") private var notifSubscription: Bool = true
    @AppStorage(AudioPreferenceKeys.enabled)       private var sessionSounds: Bool     = true

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                memberHeader
                schedulesSection
                calendarSection
                accountSection
                subscriptionSection
                titheSection
                habitsSection
                auditSection
                sessionSection
                shieldSection
                legalSection
                aboutSection
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // Hydrate Google Calendar connect state from the backend so the row
            // reflects reality after an app restart (the service is in-memory).
            // A seeded capture (`SettingsSeed`) skips it: Functions is not emulator-routed,
            // and the capture needs no network. Release compiles the call alone, as before.
            #if DEBUG
            if SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil { return }
            #endif
            await googleCalendar.refreshStatus()
        }
        // Apple token revocation fix round (2026-09-30): `-titheSeedSettingsDelete <node>` opens
        // the deletion dialog or P-167 for a capture. The directive wraps the MODIFIER, so
        // Release compiles nothing here. Never tap a button in either seeded state: with no
        // signed-in user, "Delete Account" or "Delete anyway" would still call the real callable.
        #if DEBUG
        .onAppear {
            switch SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) {
            case "deleteDialog"?: showDeleteConfirmation = true
            case "deleteAppleAlert"?: showAppleNotConfirmedAlert = true
            default: break
            }
        }
        #endif
    }

    /// Whether the deletion dialog carries P-170. Release reads the account; a DEBUG capture
    /// under `SettingsSeed` draws what an Apple member sees.
    private var showsAppleConfirmationLine: Bool {
        #if DEBUG
        if SettingsSeed.forcesAppleMember(arguments: ProcessInfo.processInfo.arguments) { return true }
        #endif
        return authService.signedInWithApple
    }

    // MARK: - Member Header (designer boards: Profile main)

    /// "Member since" from the auth account's creation date; falls back to
    /// nothing rather than a fabricated date.
    private var memberSinceText: String? {
        guard let created = authService.currentUser?.metadata.creationDate else { return nil }
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM yyyy"
        return "Member since \(fmt.string(from: created))"
    }

    private var memberInitials: String {
        let source = authService.currentUser?.displayName
            ?? authService.currentUser?.email
            ?? "T"
        let parts = source.split(separator: " ").prefix(2)
        if parts.count >= 2, let a = parts.first?.first, let b = parts.last?.first {
            return "\(a)\(b)".uppercased()
        }
        return String(source.prefix(1)).uppercased()
    }

    private var memberHeader: some View {
        VStack(spacing: TitheSpacing.sm) {
            ZStack {
                Circle()
                    .fill(TitheColors.surface)
                    .frame(width: 72, height: 72)
                Text(memberInitials)
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.primaryText)
            }
            if let name = authService.currentUser?.displayName, !name.isEmpty {
                Text(name)
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.primaryText)
            }
            if let since = memberSinceText {
                Text(since)
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, TitheSpacing.sm)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Schedules

    private var schedulesSection: some View {
        settingsGroup(title: "FOCUS SCHEDULES") {
            VStack(spacing: 0) {
                NavigationLink(destination: ScheduleListView().environmentObject(scheduleService)) {
                    settingsNavRow(label: "My Schedules")
                }

                sectionDivider

                Button {
                    showStartingSchedule = true
                } label: {
                    HStack {
                        Text(CopyBank.StartingSchedule.settingsEntry)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.interactive)
                        Spacer()
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
        }
        .fullScreenCover(isPresented: $showStartingSchedule) {
            StartingScheduleFlowView()
                .titheTypeCeiling()
        }
    }

    // MARK: - Calendar

    private var calendarSection: some View {
        settingsGroup(title: "CALENDAR") {
            VStack(spacing: 0) {
                HStack {
                    Text(CopyBank.CalendarSync.syncToggleLabel)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.primaryText)
                    Spacer()
                    Toggle("", isOn: $calendarSyncEnabled)
                        .tint(TitheColors.accent)
                        .labelsHidden()
                }
                // VoiceOver fix wave 2026-09-21 (G5): the switch is announced with the row's own label.
                .accessibilityElement(children: .combine)
                // Review 2026-09-21: a combined row's double tap lands on the row's centre, which
                // here is empty space, so the flip is made explicit (same pattern as LedgerView's row).
                .accessibilityAction { calendarSyncEnabled.toggle() }
                .padding(.horizontal, TitheSpacing.lg)
                .padding(.vertical, 14)
                .onChange(of: calendarSyncEnabled) { _, enabled in
                    if enabled {
                        // enableCalendarSync persists the flag only when access
                        // is actually granted — the toggle never stays ON
                        // without calendar access. On denial, revert the toggle
                        // and surface the path back (no silent failure).
                        Task {
                            if await calendarService.enableCalendarSync() == .denied {
                                calendarSyncEnabled = false
                                showCalendarDeniedSheet = true
                            }
                        }
                    } else {
                        // disableCalendarSync (not a bare flag write) so the
                        // pending session heads-up alerts go with the feature —
                        // a staged alert would otherwise fire within 10 minutes
                        // for a sync the member just turned off (review I2).
                        calendarService.disableCalendarSync()
                    }
                }

                if calendarSyncEnabled {
                    sectionDivider

                    NavigationLink(destination: CalendarChooserView()) {
                        settingsNavRow(label: CopyBank.CalendarSync.chooseCalendars)
                    }
                }

                sectionDivider

                Button {
                    if googleCalendar.isConnected {
                        showGoogleDisconnectConfirm = true
                    } else {
                        googleCalendar.connect()
                    }
                } label: {
                    HStack {
                        Text(googleCalendarRowLabel)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(googleCalendar.isConnected ? TitheColors.secondaryText : TitheColors.primaryText)
                        Spacer()
                        if googleCalendar.isConnected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(TitheTypography.iconInline)
                                .foregroundColor(TitheColors.interactive)
                        }
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .disabled(googleCalendar.isConnecting || googleCalendar.isDisconnecting)
                .accessibilityHint(googleCalendar.isConnected
                    ? "Disconnects Google Calendar from Tithe"
                    : "Connects your Google account so Tithe can create its calendar")
                .confirmationDialog(
                    "Disconnect Google Calendar?",
                    isPresented: $showGoogleDisconnectConfirm,
                    titleVisibility: .visible
                ) {
                    Button("Disconnect", role: .destructive) {
                        Task { await googleCalendar.disconnect() }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("Tithe removes its access and deletes its stored connection. The Tithe calendar stays in your Google account.")
                }

                if let googleErr = googleCalendar.connectError {
                    Text(googleErr)
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(TitheColors.destructive)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, TitheSpacing.lg)
                        .padding(.bottom, TitheSpacing.md)
                }

                // Build-14 QA finding #2: "connected" + a picker with no
                // Google section reads as broken. The write rail (server-side
                // connection) and read rail (the phone's calendar accounts)
                // are separate on purpose — name the path instead of leaving
                // the member to wonder. Informational, not an error.
                if calendarSyncEnabled,
                   googleCalendar.isConnected,
                   !calendarService.hasGoogleSource() {
                    Text(CopyBank.CalendarSync.googleSourceHint)
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, TitheSpacing.lg)
                        .padding(.bottom, TitheSpacing.md)
                }
            }
        }
        .sheet(isPresented: $showCalendarDeniedSheet) {
            calendarDeniedSheet
                .titheTypeCeiling()
        }
    }

    /// Recovery sheet shown when the member turns calendar sync on but OS-level
    /// calendar access is denied. Mirrors Screen7's denied-permission pattern:
    /// deep-link to Settings.app, quiet dismiss.
    private var calendarDeniedSheet: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(CopyBank.CalendarSync.deniedTitle)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            Text(CopyBank.CalendarSync.deniedBody)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            Button {
                showCalendarDeniedSheet = false
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text(CopyBank.CalendarSync.deniedPrimary)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.accentForeground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(TitheColors.accent)
                    .cornerRadius(TitheRadius.md)
            }
            .buttonStyle(.plain)

            Button {
                showCalendarDeniedSheet = false
            } label: {
                Text(CopyBank.CalendarSync.deniedDismiss)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(TitheSpacing.xxxl)
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.visible)
        .background(TitheColors.background)
    }

    // MARK: - Account

    private var accountSection: some View {
        settingsGroup(title: "ACCOUNT") {
            VStack(spacing: 0) {
                settingsRow(
                    label: "Account",
                    value: authService.currentUser?.displayName ?? authService.currentUser?.email ?? ""
                )

                sectionDivider

                Button(action: {
                    showSignOutConfirmation = true
                }) {
                    HStack {
                        Text("Sign Out")
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.destructive)
                        Spacer()
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                }
                .confirmationDialog(
                    "Sign out of Tithe?",
                    isPresented: $showSignOutConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Sign Out", role: .destructive) {
                        do {
                            try authService.signOut()
                            // Only after a REAL sign-out: a signed-out member
                            // should not keep receiving summaries, check-ins,
                            // or schedule reminders — and a failed sign-out
                            // should not strip a signed-in member's reminders.
                            NotificationService.shared.cancelAll()
                        } catch {
                            // Firebase can throw (keychain error class); the
                            // member must not believe they signed out when the
                            // auth listener never fired.
                            TitheLog.auth.error("Sign out failed: \(error.localizedDescription)")
                            showSignOutError = true
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                }
                .alert("Couldn't sign out", isPresented: $showSignOutError) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("Try again in a moment.")
                }

                sectionDivider

                Button(action: {
                    showDeleteConfirmation = true
                }) {
                    HStack {
                        if isDeletingAccount {
                            ProgressView()
                                .tint(TitheColors.destructive)
                            Text("Deleting...")
                                .font(TitheTypography.bodySmall)
                                .foregroundColor(TitheColors.destructive)
                                .padding(.leading, TitheSpacing.sm)
                        } else {
                            Text("Delete Account")
                                .font(TitheTypography.bodySmall)
                                .foregroundColor(TitheColors.destructive)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                }
                .disabled(isDeletingAccount)
                .confirmationDialog(
                    "Delete your account?",
                    isPresented: $showDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Delete Account", role: .destructive) {
                        performAccountDeletion()
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text(Self.deletionConfirmationMessage(signedInWithApple: showsAppleConfirmationLine))
                }
                // FD-132. A failed deletion used to only log — the sheet closed
                // and the member assumed the account was gone. P-57, FINAL
                // 2026-09-20, founder verbatim "P-57 yes" (register §T addendum
                // 14; copy register row P-57): "Your account was not deleted."
                .alert(
                    "Your account was not deleted.",
                    isPresented: $showDeletionFailedAlert
                ) {
                    Button("Try again") {
                        performAccountDeletion()
                    }
                    Button("Cancel", role: .cancel) {}
                }
                .alert(
                    CopyBank.AccountDeletion.appleNotConfirmedTitle,
                    isPresented: $showAppleNotConfirmedAlert
                ) {
                    Button(CopyBank.AccountDeletion.deleteWithoutApple, role: .destructive) {
                        performAccountDeletion(revokingApple: false)
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text(CopyBank.AccountDeletion.appleNotConfirmedMessage)
                }
            }
        }
    }

    /// FD-132. Extracted so the confirmation dialog's "Delete Account" and the
    /// failure alert's "Try again" run the identical Task, never two copies
    /// that could drift. Busy is set before the Task, behind a guard, so a second tap in the
    /// same frame is refused (security review LOW 7, fix round 2026-09-30).
    private func performAccountDeletion(revokingApple: Bool = true) {
        guard !isDeletingAccount else { return }
        isDeletingAccount = true
        Task {
            do {
                try await authService.deleteAccount(revokingApple: revokingApple)
                onboardingState.reset()
            } catch {
                TitheLog.auth.error("Account deletion failed: \(error.localizedDescription)")
                switch Self.alertAfterDeletionFailure(error) {
                case .notDeleted: showDeletionFailedAlert = true
                case .appleNotConfirmed: showAppleNotConfirmedAlert = true
                case nil: break
                }
            }
            isDeletingAccount = false
        }
    }

    /// The alert a failed deletion shows. Security review MEDIUM 3 (fix round 2026-09-30).
    enum DeletionAlert: Equatable {
        /// P-57 "Your account was not deleted." with Try again.
        case notDeleted
        /// P-167 "Apple did not confirm." with Delete anyway.
        case appleNotConfirmed
    }

    /// Which alert follows a failed deletion, or nil for none: a cancelled Apple sheet is
    /// silent (the member changed their mind), and so is a refused second request while the
    /// first is still running, which may yet succeed.
    static func alertAfterDeletionFailure(_ error: Error) -> DeletionAlert? {
        if error is AuthService.DeletionInFlight { return nil }
        let response = AppleRevocationRegister.response(to: error)
        if response == .notDeleted {
            return .notDeleted
        } else if response == .offerDeleteWithoutApple {
            return .appleNotConfirmed
        }
        return nil
    }

    /// FD-132, amended by plan 2026-09-30-apple-token-revocation. The not-deleted alert shows
    /// for every failure the member did not choose and that Apple did not refuse: the
    /// callable's failures and network failures, exactly as before. A cancelled Apple sheet
    /// is silent (the member changed their mind); an Apple refusal gets its own alert.
    static func shouldShowDeletionFailedAlert(afterCatching error: Error) -> Bool {
        alertAfterDeletionFailure(error) == .notDeleted
    }

    /// The confirmation's message; Apple members are told Apple will ask (P-170, FINAL by addendum 51).
    static func deletionConfirmationMessage(signedInWithApple: Bool) -> String {
        let base = "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone."
        return signedInWithApple ? base + " " + CopyBank.AccountDeletion.appleWillConfirm : base
    }

    // MARK: - Subscription

    private var subscriptionSection: some View {
        settingsGroup(title: "SUBSCRIPTION") {
            VStack(spacing: 0) {
                settingsRow(
                    label: "Status",
                    value: subscriptionStatusText
                )

                sectionDivider

                Button(action: manageSubscription) {
                    HStack {
                        Text("Manage Subscription")
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(TitheTypography.iconBadge)
                            .foregroundColor(TitheColors.secondaryText)
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var subscriptionStatusText: String {
        if subscriptionService.isSubscribed && subscriptionService.isInTrial {
            let days = subscriptionService.trialDaysRemaining
            return "Trial (\(days) day\(days == 1 ? "" : "s") left)"
        } else if subscriptionService.isSubscribed {
            return "Active"
        } else if subscriptionService.trialExpired {
            return "Expired"
        } else {
            return "Free trial available"
        }
    }

    private func manageSubscription() {
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            UIApplication.shared.open(url)
        }
    }

    private var fitnessGoalRowLabel: String {
        switch OnboardingStore().loadPrimaryGoalType() {
        case .steps: return "Daily steps"
        case .activeCalories: return "Daily calories"
        case .exerciseMinutes: return "Active minutes"
        case .specificWorkout: return "Daily workouts"
        }
    }

    private var fitnessGoalRowValue: String {
        let store = OnboardingStore()
        switch store.loadPrimaryGoalType() {
        case .steps: return onboardingState.stepsBenchmark.formatted()
        case .activeCalories: return "\(onboardingState.caloriesBenchmark) cal"
        case .exerciseMinutes: return "\(onboardingState.activeMinutesBenchmark) min"
        case .specificWorkout: return "\(store.loadWorkoutsBenchmark() ?? FitnessGoalPolicy.workoutsFloor)"
        }
    }

    /// The monthly standard row's value — the member's bar, or "Not set".
    ///
    /// Reads the store on every body evaluation rather than caching into
    /// @State. There is no fallback branch: an absent standard renders the
    /// unset words, never a zero and never a suggestion (§8.13 / §2.3).
    private var monthlyStandardRowValue: String {
        guard let hours = OnboardingStore().loadMonthlyStandardHours() else {
            return CopyBank.MonthlyStandard.rowValueUnset
        }
        let whole = Int(hours.rounded())
        return String(
            format: CopyBank.MonthlyStandard.rowValueFormat,
            "\(whole)",
            whole == 1
                ? LedgerNarrative.Copy.standardHourNoun
                : LedgerNarrative.Copy.standardHoursNoun
        )
    }

    // MARK: - Your Tithe

    private var titheSection: some View {
        settingsGroup(title: "YOUR TITHE") {
            VStack(spacing: 0) {
                // Method row — tappable (boards: Profile "Change ›"). The
                // confirmation sets expectations before the existing values
                // quiz reroutes the method; no new logic.
                // Method row → MethodSwitcherSheet (build 23, founder finding on the
                // build-21 walk). The previous flow was a dead end: a confirmation
                // dialog warning about "identity verification", then the WORTHY
                // HABITS quiz — which recommends habits and never touches
                // TitheMethod. No member-directed path could change the method.
                // The quiz remains reachable via "Retake values quiz" below, doing
                // the job it actually does.
                Button(action: { showMethodSwitcher = true }) {
                    HStack(spacing: TitheSpacing.xs) {
                        settingsRow(
                            label: "Method",
                            // Display label (Future/Philanthropy/Fitness), never
                            // rawValue — rawValues are frozen persistence keys
                            // (founder finding, build-23 walk).
                            value: onboardingState.selectedMethod.map {
                                CopyBank.Redesign.Onboarding.redirectLabel(for: $0)
                            } ?? "Not set"
                        )
                        Image(systemName: "chevron.right")
                            .font(TitheTypography.iconChevron)
                            .foregroundColor(TitheColors.secondaryText)
                            .padding(.trailing, TitheSpacing.lg)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Cause row (charity members only): change the chosen charity
                // without changing the method.
                if onboardingState.selectedMethod == .cause {
                    sectionDivider
                    Button(action: { showCharityPicker = true }) {
                        HStack(spacing: TitheSpacing.xs) {
                            settingsRow(
                                label: "Cause",
                                value: onboardingState.selectedCharity?.name ?? "Not chosen"
                            )
                            Image(systemName: "chevron.right")
                                .font(TitheTypography.iconChevron)
                                .foregroundColor(TitheColors.secondaryText)
                                .padding(.trailing, TitheSpacing.lg)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                sectionDivider

                if onboardingState.selectedMethod == .wellbeing {
                    // Build 24: tappable → FitnessGoalEditorSheet (was read-only,
                    // "locked at 8,000" — the build-23 walk's core fitness finding).
                    Button(action: { showFitnessEditor = true }) {
                        HStack(spacing: TitheSpacing.xs) {
                            settingsRow(
                                label: fitnessGoalRowLabel,
                                value: fitnessGoalRowValue
                            )
                            Image(systemName: "chevron.right")
                                .font(TitheTypography.iconChevron)
                                .foregroundColor(TitheColors.secondaryText)
                                .padding(.trailing, TitheSpacing.lg)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if onboardingState.activeMinutesEnabled {
                        sectionDivider
                        settingsRow(
                            label: "Active minutes",
                            value: "\(onboardingState.activeMinutesBenchmark) min"
                        )
                    }
                } else {
                    settingsRow(
                        label: "Tithe amount",
                        value: "$\(Int(onboardingState.titheAmount))"
                    )
                }

                // Monthly standard (founder ruling R7, 2026-08-12) — the
                // member's own monthly reclaimed-hours bar. Path-independent:
                // it measures time held, which every method produces, so it is
                // NOT inside the fitness/amount branch above.
                //
                // Unset is a first-class state and the common one. The row
                // reads "Not set" until the member sets a bar, and the Home
                // module renders nothing at all until then (§8.13).
                sectionDivider
                Button(action: { showMonthlyStandardEditor = true }) {
                    HStack(spacing: TitheSpacing.xs) {
                        settingsRow(
                            label: CopyBank.MonthlyStandard.rowLabel,
                            value: monthlyStandardRowValue
                        )
                        Image(systemName: "chevron.right")
                            .font(TitheTypography.iconChevron)
                            .foregroundColor(TitheColors.secondaryText)
                            .padding(.trailing, TitheSpacing.lg)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Checking account (source)
                sectionDivider
                if let account = onboardingState.linkedAccount {
                    accountRow(
                        label: "Checking account",
                        account: account,
                        purpose: .source
                    )
                } else if onboardingState.selectedMethod == .future {
                    linkAccountRow(label: "Link checking account", purpose: .source)
                }
                if let sourceRelinkError {
                    Text(sourceRelinkError)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.destructive)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, TitheSpacing.sm)
                }

                // Destination account (savings/investment) — only for .future method
                if onboardingState.selectedMethod == .future {
                    sectionDivider
                    if let destAccount = onboardingState.linkedDestinationAccount {
                        accountRow(
                            label: onboardingState.destinationType.accountLabel,
                            account: destAccount,
                            purpose: .destination
                        )
                    } else {
                        linkAccountRow(
                            label: "Link \(onboardingState.destinationType.label) account",
                            purpose: .destination
                        )
                    }
                    if let destinationRelinkError {
                        Text(destinationRelinkError)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.destructive)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, TitheSpacing.sm)
                    }
                }

                // Revoke ACH authorization + remove linked accounts (Nacha revocation).
                if onboardingState.linkedAccount != nil || onboardingState.linkedDestinationAccount != nil {
                    sectionDivider
                    Button(role: .destructive) {
                        showingRevokeConfirm = true
                    } label: {
                        HStack {
                            Text(isRevoking ? "Removing…" : "Remove linked accounts")
                                .font(TitheTypography.bodySmall)
                                .foregroundColor(TitheColors.destructive)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .disabled(isRevoking)
                    .accessibilityLabel("Remove linked accounts and revoke debit authorization")
                    .confirmationDialog(
                        "Remove your linked accounts?",
                        isPresented: $showingRevokeConfirm,
                        titleVisibility: .visible
                    ) {
                        Button("Remove", role: .destructive) { revokeBankAuthorization() }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("This revokes your authorization for Tithe to debit your account and removes both linked accounts. Any tithe you already owe still stands. You can re-link anytime.")
                    }
                }

                if false { // Removed 2026-08-03 (build 25, walk Leg A): this pre-picker
                    // "Charity" row rendered whenever a charity was persisted —
                    // including for FITNESS members. Superseded by the method-gated
                    // "Cause" row above.
                    EmptyView()
                }

                sectionDivider

                // Step 3, Task 16 (Q23): one ledger. Settings' row opens the same redesign B7 Home
                // opens (both build configurations define REDESIGN_ENABLED).
                NavigationLink(destination: RedesignLedgerFlow()) {
                    settingsNavRow(label: "Tithe History")
                }
            }
        }
        .onChange(of: bankService.linkState) { _, newState in
            if case .ready = newState {
                if bankService.mode == .mock {
                    settingsMockLinkSuccess()
                } else {
                    showingPlaidLink = true
                }
            }
        }
        .sheet(isPresented: $showingPlaidLink) {
            if let token = bankService.currentLinkToken {
                PlaidLinkView(
                    linkToken: token,
                    bankService: bankService,
                    onSuccess: { publicToken, institution, accountName, mask, type, accountId in
                        handleSettingsLinkSuccess(
                            publicToken: publicToken,
                            institutionName: institution,
                            accountName: accountName,
                            accountMask: mask,
                            accountType: type,
                            accountId: accountId
                        )
                        showingPlaidLink = false
                    },
                    onExit: {
                        bankService.handleExit()
                        showingPlaidLink = false
                    }
                )
                .titheTypeCeiling()
            }
        }
    }

    // MARK: - Revoke

    /// Full revoke: removes Dwolla funding sources server-side, then clears local
    /// linked-account + POA state. Already-owed obligations are left intact.
    private func revokeBankAuthorization() {
        guard !isRevoking else { return }
        isRevoking = true
        Task {
            let ok = await bankService.revokeBankAuthorization()
            await MainActor.run {
                isRevoking = false
                guard ok else { return }
                onboardingState.linkedAccount = nil
                onboardingState.linkedDestinationAccount = nil
                destinationRelinkError = nil
                UserDefaults.standard.removeObject(forKey: "tithe.commitment.text")
                UserDefaults.standard.removeObject(forKey: "tithe.commitment.acceptedAt")
                bankService.reset()
            }
        }
    }

    // MARK: - Account Rows

    /// True while a re-link's funding-source call is in flight for this purpose —
    /// disables the row so a second concurrent re-link can't race the first.
    private func isRelinking(_ purpose: BankConnectionService.LinkingPurpose) -> Bool {
        (purpose == .destination && isDestinationLinking) || (purpose == .source && isSourceLinking)
    }

    /// Displays a linked account with a "Change" action to re-link via Plaid.
    private func accountRow(label: String, account: LinkedAccount, purpose: BankConnectionService.LinkingPurpose) -> some View {
        Button {
            bankService.linkingPurpose = purpose
            Task { await bankService.fetchLinkToken() }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.primaryText)
                    Text(account.displayName)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                }

                Spacer()

                if (bankService.linkState == .loading && bankService.linkingPurpose == purpose)
                    || isRelinking(purpose) {
                    ProgressView()
                        .tint(TitheColors.secondaryText)
                } else {
                    Text("Change")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.accent)
                }
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .disabled(bankService.linkState == .loading || isRelinking(purpose))
    }

    /// Displays a "Link account" button for accounts not yet connected.
    private func linkAccountRow(label: String, purpose: BankConnectionService.LinkingPurpose) -> some View {
        Button {
            bankService.linkingPurpose = purpose
            Task { await bankService.fetchLinkToken() }
        } label: {
            HStack {
                Text(label)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.accent)

                Spacer()

                if case .loading = bankService.linkState, bankService.linkingPurpose == purpose {
                    ProgressView()
                        .tint(TitheColors.accent)
                } else {
                    Image(systemName: "link")
                        .font(TitheTypography.iconBadge)
                        .foregroundColor(TitheColors.accent)
                }
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .disabled(bankService.linkState == .loading)
    }

    // MARK: - Settings Link Handling

    private func handleSettingsLinkSuccess(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String, accountId: String = "") {
        let account = LinkedAccount(
            institutionName: institutionName,
            accountName: accountName,
            accountMask: accountMask,
            accountType: accountType
        )

        switch bankService.linkingPurpose {
        case .source:
            // Witness model (founder rulings 2026-09-11, converted for onboarding by the link
            // bridge): a re-link succeeds when Plaid returns the account and the public-token
            // exchange succeeds. No funding source, no ACH origination. The retired Dwolla
            // gate this arm used to await had been a hard `return false` since 2026-08-06, so
            // in a Release build every Settings re-link reverted and errored while the
            // onboarding screen on the same account succeeded — two shipped surfaces
            // disagreeing about one bank account.
            //
            // `LinkAccountsHandoff.linkSource` is THE SAME function `Screen9B_LinkAccounts`
            // awaits; the success rule is not restated here. Show the new account
            // optimistically and REVERT on `.failed`, exactly as before, so the displayed
            // account never claims a link the backend holds no token for.
            // isSourceLinking blocks a concurrent re-link race.
            let previousSource = onboardingState.linkedAccount
            onboardingState.linkedAccount = account
            sourceRelinkError = nil
            if bankService.mode == .live {
                // Live: `recordLinkedAccount` is the local bookkeeping half of
                // `handleSuccess` WITHOUT its detached exchange `Task` — `linkSource` below
                // awaits the ONE exchange itself, so `handleSuccess` here would exchange the
                // same public token twice. Mock mode keeps `handleSuccess`, unchanged.
                bankService.recordLinkedAccount(account)
                isSourceLinking = true
                Task {
                    let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
                    await MainActor.run {
                        isSourceLinking = false
                        switch outcome {
                        case .linked:
                            break
                        case .failed, .exited:
                            onboardingState.linkedAccount = previousSource
                            sourceRelinkError = linkFailureLine(purpose: .source)
                        }
                    }
                }
            } else {
                bankService.handleSuccess(
                    publicToken: publicToken,
                    institutionName: institutionName,
                    accountName: accountName,
                    accountMask: accountMask,
                    accountType: accountType,
                    accountId: accountId
                )
            }
        case .destination:
            if bankService.mode == .live {
                // Same witness sequence as the onboarding destination step
                // (`LinkAccountsHandoff.linkDestination`): the exchange is what links the
                // account, and it is awaited here rather than fired off. Show the new account
                // optimistically, REVERT to the prior one on `.failed` so the displayed
                // account always matches what the backend can actually honour.
                // isDestinationLinking disables the Change control for the duration so a
                // second concurrent re-link can't race this one.
                let previous = onboardingState.linkedDestinationAccount
                onboardingState.linkedDestinationAccount = account
                destinationRelinkError = nil
                isDestinationLinking = true
                Task {
                    let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
                    await MainActor.run {
                        isDestinationLinking = false
                        switch outcome {
                        case .linked:
                            break
                        case .failed, .exited:
                            onboardingState.linkedDestinationAccount = previous
                            destinationRelinkError = linkFailureLine(purpose: .destination)
                        }
                    }
                }
            } else {
                onboardingState.linkedDestinationAccount = account
            }
            bankService.activeHandler = nil
        }
        bankService.reset()
    }

    /// The member-facing line for a `.failed` outcome from `LinkAccountsHandoff.linkSource`/
    /// `linkDestination`. Byte-identical in behaviour to `Screen9B_LinkAccounts.linkFailureLine`
    /// — the same mapper, the same `PlaidLinkError` fallback, the same resulting strings
    /// (`CopyBank.LinkFailure`). Kept local rather than shared for the same reason Screen9B's is
    /// local: it is four lines of view-local glue over `BankConnectionService.memberLine`, which
    /// IS the shared copy. No new member-facing string is introduced by this arm; the two
    /// Dwolla-era literals it replaces named a transfer rail that no longer exists.
    private func linkFailureLine(purpose: BankConnectionService.LinkingPurpose) -> String {
        if case .error(let linkError) = bankService.linkState {
            return BankConnectionService.memberLine(for: linkError, purpose: purpose)
        }
        return BankConnectionService.memberLine(for: .linkError(""), purpose: purpose)
    }

    private func settingsMockLinkSuccess() {
        let mock = bankService.mockLinkedAccount
        handleSettingsLinkSuccess(
            publicToken: mock.publicToken,
            institutionName: mock.institutionName,
            accountName: mock.accountName,
            accountMask: mock.accountMask,
            accountType: mock.accountType
        )
    }

    // MARK: - Habits

    private var habitsSection: some View {
        settingsGroup(title: "WORTHY HABITS") {
            VStack(spacing: 0) {
                NavigationLink(destination: HabitsView()) {
                    settingsNavRow(label: "Manage habits")
                }

                sectionDivider

                Button {
                    showValuesQuiz = true
                } label: {
                    settingsNavRow(label: "Retake values quiz")
                }
            }
        }
        .fullScreenCover(isPresented: $showValuesQuiz) {
            ValuesQuizContainerView()
                .titheTypeCeiling()
        }
        .sheet(isPresented: $showMethodSwitcher) {
            MethodSwitcherSheet()
                .titheTypeCeiling()
        }
        #if DEBUG
        .onAppear {
            if TabSeed.opensMethodSwitcher(arguments: ProcessInfo.processInfo.arguments) { showMethodSwitcher = true }
        }
        #endif
        .sheet(isPresented: $showCharityPicker) {
            Screen9C_CharityPicker(settingsMode: true)
                .titheTypeCeiling()
        }
        .sheet(isPresented: $showFitnessEditor) {
            FitnessGoalEditorSheet()
                .titheTypeCeiling()
        }
        .sheet(isPresented: $showMonthlyStandardEditor) {
            MonthlyStandardEditorSheet()
                .titheTypeCeiling()
        }
    }

    // MARK: - Algorithm Audit

    private var auditSection: some View {
        settingsGroup(title: "ALGORITHM AUDIT") {
            VStack(spacing: 0) {
                NavigationLink {
                    AuditHistoryView(auditService: auditService)
                } label: {
                    HStack {
                        Text(CopyBank.AlgorithmAudit.sectionTitle)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)

                        Spacer()

                        if let lastDate = auditService.lastAuditDate() {
                            Text(lastDate, style: .relative)
                                .font(TitheTypography.captionLarge)
                                .foregroundColor(TitheColors.secondaryText)
                        }

                        Image(systemName: "chevron.right")
                            .font(TitheTypography.iconBadge)
                            .foregroundColor(TitheColors.secondaryText)
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                }

                sectionDivider

                Button {
                    showRetakeAudit = true
                } label: {
                    HStack {
                        Text(CopyBank.AlgorithmAudit.retakeAction)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.interactive)
                        Spacer()
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 14)
                }
                .accessibilityLabel("Take the algorithm audit again")
            }
        }
        .fullScreenCover(isPresented: $showRetakeAudit) {
            AuditRetakeView()
                .titheTypeCeiling()
        }
    }

    // MARK: - Session

    private var sessionSection: some View {
        settingsGroup(title: "SESSION") {
            VStack(spacing: 0) {

                // NOTIFICATIONS sub-header
                Text("NOTIFICATIONS")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .tracking(1.0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.top, 14)
                    .padding(.bottom, TitheSpacing.sm)

                // OS permission note shown when notifications are denied
                if !notifications.isAuthorized {
                    Text("Enable notifications in Settings to use these options.")
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, TitheSpacing.lg)
                        .padding(.bottom, TitheSpacing.sm)
                }

                notifToggleRow(label: "Reminders", isOn: $notifReminders)
                    .disabled(!notifications.isAuthorized)

                sectionDivider

                // Labeled "Absence Notifications" per CMO: the toggle gates a
                // re-engagement prompt that fires only after a multi-day gap,
                // not a per-session reminder. "Reminder" is a nudge, and Tithe
                // does not nudge — "absence" names the actual trigger condition
                // without implying frequency or coaching. The underlying
                // UserDefaults key is unchanged (notifStreaksEnabled) to
                // preserve existing users' opt-out state.
                notifToggleRow(label: "Absence Notifications", isOn: $notifStreaks)
                    .disabled(!notifications.isAuthorized)

                sectionDivider

                notifToggleRow(label: "Summaries", isOn: $notifSummaries)
                    .disabled(!notifications.isAuthorized)
                    .onChange(of: notifSummaries) { _, _ in
                        NotificationService.shared.refreshScheduledNotifications()
                    }

                sectionDivider

                notifToggleRow(label: "Subscription", isOn: $notifSubscription)
                    .disabled(!notifications.isAuthorized)

                sectionDivider

                // SOUND sub-header. Lives in the SESSION group because the
                // toggle gates session-lifecycle sounds (Begin, Complete,
                // consequence acknowledged) rather than notification sounds.
                // Honors hardware mute switch independently — this toggle
                // is for users who want the app silent regardless.
                Text("SOUND")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .tracking(1.0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.top, 14)
                    .padding(.bottom, TitheSpacing.sm)

                notifToggleRow(label: "Session Sounds", isOn: $sessionSounds)

                sectionDivider

                NavigationLink(destination: PresetsManagementView()) {
                    settingsNavRow(label: "Presets")
                }

                sectionDivider

                NavigationLink(destination: SessionHistoryView()) {
                    settingsNavRow(label: "Session History")
                }
            }
        }
    }

    private func notifToggleRow(label: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)
            Spacer()
            Toggle("", isOn: isOn)
                .tint(TitheColors.accent)
                .labelsHidden()
        }
        // VoiceOver fix wave 2026-09-21 (G5): the switch is announced with the row's own label.
        .accessibilityElement(children: .combine)
        // Review 2026-09-21: the flip is made explicit; see the calendar row above.
        .accessibilityAction { isOn.wrappedValue.toggle() }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, 10)
    }

    // MARK: - Shield ground (spec §4.4, CL-8)

    /// Espresso radial DEFAULT vs the `shieldPhotoGround` photograph behind
    /// the active-session dial. Replaces the retired TestFlight-only
    /// "Session Display" comparison toggle (CL-5) — this is a real,
    /// founder-facing ground choice, not an A/B, so it is not gated behind
    /// `BuildChannel.isTestFlight`.
    private var shieldSection: some View {
        settingsGroup(title: "SHIELD GROUND") {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    shieldGroundPill("Espresso", ground: .espresso)
                    shieldGroundPill("Photograph", ground: .photograph)
                }
                .padding(TitheSpacing.xs)
            }
            .background(TitheColors.surface)
            .cornerRadius(TitheRadius.md)
        }
    }

    private func shieldGroundPill(_ label: String, ground: SessionGroundPreference) -> some View {
        Button(action: {
            withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                sessionGround = ground
            }
        }) {
            Text(label)
                .font(TitheTypography.labelSmall)
                .foregroundColor(sessionGround == ground ? TitheColors.accentForeground : TitheColors.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(sessionGround == ground ? TitheColors.accent : Color.clear)
                .cornerRadius(TitheRadius.sm)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(sessionGround == ground ? .isSelected : [])
    }

    // MARK: - Legal

    private var legalSection: some View {
        settingsGroup(title: "LEGAL") {
            VStack(spacing: 0) {
                NavigationLink(destination: PrivacyPolicyView()) {
                    settingsNavRow(label: "Privacy Policy")
                }

                sectionDivider

                NavigationLink(destination: TermsOfServiceView()) {
                    settingsNavRow(label: "Terms of Service")
                }
            }
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        settingsGroup(title: "ABOUT") {
            settingsRow(
                label: "Version",
                value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
            )
        }
    }

    // MARK: - Reusable Components

    private func settingsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(title)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(1.0)

            content()
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)
        }
    }

    private func settingsRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Text(value)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, 14)
    }

    private func settingsNavRow(label: String) -> some View {
        HStack {
            Text(label)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(TitheTypography.iconBadge)
                .foregroundColor(TitheColors.secondaryText)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, 14)
    }

    private var sectionDivider: some View {
        Divider()
            .background(TitheColors.divider)
            .padding(.horizontal, TitheSpacing.lg)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(OnboardingState())
            .environmentObject(AuthService())
            .environmentObject(BankConnectionService())
            .environmentObject(SubscriptionService())
            .environmentObject(ScheduleService())
            .environmentObject(CalendarService())
            .environmentObject(AuditService())
            .preferredColorScheme(.dark)
    }
}
