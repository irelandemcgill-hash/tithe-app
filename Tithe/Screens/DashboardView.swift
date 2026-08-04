import SwiftUI
import SwiftData
import FamilyControls

// MARK: - Dashboard View
// Launch pad for focus sessions. Research-informed redesign:
// • One Emotional Anchor (Oura) — duration number as hero element
// • Intentional Friction (Hinge) — anti-gamification, deliberate CTA
// • Content-First Canvas (Instagram) — flat background, semantic color only
// • Progressive Disclosure (HIG/Oura) — dashboard grows with user
// • Restraint = Confidence (Equinox) — generous spacing, earned elements
// All session state lives in SessionService (injected via @EnvironmentObject).

struct DashboardView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @EnvironmentObject var auditService: AuditService
    @ObservedObject var healthKit: HealthKitService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @StateObject private var sessionStore = SessionStore()

    @State private var focusDurationMinutes: Int = 25
    @State private var showingSetup: Bool = false
    @State private var showSavePresetSheet: Bool = false
    @State private var presetNameInput: String = ""
    @State private var restoredAppNames: [String] = []
    @State private var savedPresets: [SessionPreset] = []
    @State private var showUpsellModal = false
    @AppStorage("tithe.upsell.dismissed") private var hasSeenUpsell = false

    // Preset chip options
    private let presetDurations = [15, 25, 45, 60, 90]

    // Animation states
    @State private var greetingVisible = false
    @State private var cardVisible = false
    @State private var statsVisible = false
    /// Session cover suppressed by the member (cover dismiss). Reset when the
    /// phase leaves .active so the next session presents normally.
    @State private var sessionCoverHidden = false
    @State private var quoteVisible = false

    // Algorithm Audit card state (Phase D2). History is cached on appear to
    // avoid re-firing the SwiftData fetch on every render of the scroll body;
    // refreshed whenever the retake sheet dismisses.
    @State private var auditHistory: [SchemaV4.AlgorithmAudit] = []
    @State private var daysSinceLastAudit: Int? = nil
    @State private var showAuditRetake = false
    @State private var showAuditHistory = false
    @State private var showLedgerFromReceipt = false
    @State private var showLedgerFromLine = false

    /// Set by ReceiptView before returnToIdle; consumed in the phase
    /// onChange above so "Back to history" lands on Tithe History.
    static let pendingLedgerRouteKey = "dashboard.pendingLedgerRoute"

    // Settlement standing indicator — quiet line below the session card
    // when outstanding owed > 0. Per locked CMO Ruling A: NOT a badge,
    // NOT a banner, NOT a notification, NOT red. The standing visibility
    // IS the accountability.
    @State private var unsettledTotal: Double = 0
    @State private var unsettledCount: Int = 0

    // Attention Ledger narrative (Task 05, V1.1). Computed fresh on every
    // appear from SwiftData session history + ConsequenceStore — never
    // cached beyond the view's lifetime, mirroring the auditHistory pattern.
    // Default period is the current month; no period selector in V1.1.
    @State private var ledgerNarrative: LedgerNarrative?
    @State private var weeklyRecapText: String?

    /// Sunday-recap dismissal marker. Stores the dismissal Date; the card
    /// stays hidden while that date falls in the current calendar week, so
    /// it naturally returns the following Sunday. No notification is ever
    /// scheduled for this card.
    private static let weeklyRecapDismissedAtKey = "tithe.ledger.weeklyRecapDismissedAt"

    @Environment(\.modelContext) private var modelContext

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var dashboardScenePhase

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

                    Spacer().frame(height: 36)

                    // Greeting — large serif, staggered entry
                    greetingSection
                            .padding(.horizontal, 28)
                            .opacity(greetingVisible ? 1 : 0)
                            .offset(y: greetingVisible ? 0 : 12)

                        if sessionService.phase.isActive && sessionCoverHidden {
                            Button { sessionCoverHidden = false } label: {
                                HStack(spacing: 8) {
                                    Circle().fill(TitheColors.accent).frame(width: 8, height: 8)
                                    Text("In session · return")
                                        .font(TitheTypography.bodyMedium)
                                        .foregroundColor(TitheColors.primaryText)
                                }
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(
                                    RoundedRectangle(cornerRadius: TitheRadius.card)
                                        .fill(TitheColors.surface)
                                )
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, TitheSpacing.xl)
                            .padding(.top, TitheSpacing.sm)
                            .accessibilityLabel("Session in progress. Return to session.")
                        }

                        if let debt = pendingOrActiveDebt, Date() < debt.endDate {
                            // Carried-forward standing line (build 24, walk Leg 1.4:
                            // "nothing shows on the home screen"). Factual, no dollars.
                            Text(carriedDebtLine(debt))
                                .font(TitheTypography.captionLarge)
                                .foregroundColor(TitheColors.secondaryText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, TitheSpacing.xl)
                                .padding(.top, TitheSpacing.xs)
                        }

                    Spacer().frame(height: 32)

                    // Reclaimed-hours hero — the accumulation metric as the
                    // dashboard's anchor (designer boards: Dashboard/Empty +
                    // Idle). Display-only read of SessionStore; the idle
                    // deltas ride the Phase-2 sweep.
                    reclaimedHeroSection
                        .padding(.horizontal, TitheSpacing.xl)
                        .opacity(cardVisible ? 1 : 0)

                    // v4A modules — milestone rule, shield card, context card.
                    // Context-aware: the copy and the numbers follow whichever
                    // destination the member chose. Hidden entirely in Release
                    // until there is real data to speak to.
                    if let content = moduleContent {
                        Spacer().frame(height: 22)

                        milestoneRule(content.milestone)
                            .padding(.horizontal, TitheSpacing.xl)
                            .opacity(cardVisible ? 1 : 0)

                        Spacer().frame(height: 22)

                        shieldCard(content)
                            .padding(.horizontal, TitheSpacing.xl)
                            .opacity(cardVisible ? 1 : 0)

                        Spacer().frame(height: 12)

                        contextCard(content)
                            .padding(.horizontal, TitheSpacing.xl)
                            .opacity(cardVisible ? 1 : 0)
                    }

                    Spacer().frame(height: 28)

                    // Trial banner — shown on day 10 (trialDaysRemaining <= 4) while still in trial
                    if subscriptionService.isInTrial && subscriptionService.trialDaysRemaining <= 4 {
                        TrialBannerCardView()
                            .environmentObject(subscriptionService)
                            .padding(.horizontal, TitheSpacing.xl)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        Spacer().frame(height: 16)
                    }

                    // Primary CTA — Focus card with duration anchor + Begin
                    beginFocusCard
                        .padding(.horizontal, TitheSpacing.xl)
                        .opacity(cardVisible ? 1 : 0)
                        .offset(y: cardVisible ? 0 : 16)

                    Spacer().frame(height: 24)

                    // Settlement standing indicator — quiet ledger-tone line.
                    // Locked CMO copy: `$30 unsettled` / `$30 unsettled across
                    // 3 sessions`. Hidden when nothing is outstanding so the
                    // dashboard never carries phantom "you owe us" energy.
                    // Tap routes to the ledger (the place a user goes to look),
                    // matching the locked stance: "It does not come looking for
                    // you" — the indicator is informational, not action-pushing.
                    if unsettledTotal > 0 {
                        unsettledStandingLine
                            .padding(.horizontal, 28)
                            .padding(.bottom, TitheSpacing.xxl)
                    }

                    // Density row removed. Surfacing a count of consecutive
                    // presence — even quietly — is structurally the same
                    // mechanic the Algorithm Audit critiques on Snapchat
                    // and Instagram, regardless of chrome. A user on day 28
                    // who anticipates a day-30 acknowledgment is doing the
                    // exact protection behavior the audit names. The "30-day
                    // acknowledgment" proposed in 04_execution_doc.md was
                    // hedged with "perhaps" for this reason and does not
                    // survive close reading against the rest of the brand.
                    // sessionsLast30Days computed property remains on
                    // SessionStore because SessionHistoryView still uses it
                    // as an opt-in stat — that surface is data the user
                    // explicitly went looking for, not a passive dashboard
                    // signal.

                    // Worthy Habits card — inline rows, not progress ring
                    DashboardHabitCard()
                        .padding(.horizontal, TitheSpacing.xl)
                    Spacer().frame(height: 24)

                    // Algorithm Audit card — three states: no-audit prompt,
                    // due (≥30 days), or current with commitment ratio.
                    DashboardAuditCard(
                        auditHistory: auditHistory,
                        daysSinceLastAudit: daysSinceLastAudit,
                        onTapTakeAudit: { showAuditRetake = true },
                        onTapViewHistory: { showAuditHistory = true }
                    )
                    .padding(.horizontal, TitheSpacing.xl)
                    Spacer().frame(height: 24)

                    // Stats — hidden until earned, reveal with animation
                    if sessionStore.totalSessions > 0 {
                        statsSection
                            .padding(.horizontal, TitheSpacing.xl)
                            .opacity(statsVisible ? 1 : 0)
                            .offset(y: statsVisible ? 0 : 12)
                        Spacer().frame(height: 32)
                    }

                    // Attention Ledger — narrative layer, below the fold by
                    // design: the active-session hero stays primary and the
                    // practice metrics stay secondary. The ledger witnesses
                    // the period ("This is what happened"); it never scores.
                    attentionLedgerSection
                        .padding(.horizontal, TitheSpacing.xl)
                    Spacer().frame(height: 32)

                    // Quote — contextual, thin divider above
                    quoteCard
                        .padding(.horizontal, 28)
                        .opacity(quoteVisible ? 1 : 0)

                    Spacer().frame(height: 60)
                }
                .onAppear {
                    loadData()
                    animateEntrance()
                    refreshAuditState()
                    refreshLedgerState()
                    #if DEBUG
                    if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] == "setup" {
                        showingSetup = true
                    }
                    #endif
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
                        // A kept session is the one right moment to let the
                        // OS ask for a rating — hard-gated inside (3+ kept
                        // sessions, 72h clear of any consequence, once per
                        // version). Never fires near a money moment.
                        ReviewPromptGate.maybeRequest()
                    }
                    if case .idle = newPhase,
                       UserDefaults.standard.bool(forKey: Self.pendingLedgerRouteKey) {
                        // ReceiptView's "Back to history" honors its own label:
                        // the cover dismisses to idle, then we push the ledger.
                        UserDefaults.standard.removeObject(forKey: Self.pendingLedgerRouteKey)
                        showLedgerFromReceipt = true
                    }
                }
            }
        }
        .task {
            if subscriptionService.isInTrial && subscriptionService.trialDaysRemaining <= 3 && !hasSeenUpsell {
                showUpsellModal = true
                hasSeenUpsell = true
            }
        }
        .onChange(of: subscriptionService.isInTrial) { _, inTrial in
            // Fallback: if .task fired before setup() completed, trigger upsell once isInTrial updates
            if inTrial && subscriptionService.trialDaysRemaining <= 3 && !showUpsellModal && !hasSeenUpsell {
                showUpsellModal = true
                hasSeenUpsell = true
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
        // Algorithm Audit retake — fired from DashboardAuditCard's no-audit
        // or due states. AuditRetakeView reads auditService from the
        // environment chain (already injected at the TabView root).
        .fullScreenCover(isPresented: $showAuditRetake, onDismiss: refreshAuditState) {
            AuditRetakeView()
                .environmentObject(auditService)
        }
        // Algorithm Audit history — pushed via the NavigationStack the
        // TabView wraps the Dashboard in. AuditHistoryView takes the
        // service explicitly (not @EnvironmentObject), so we pass it in.
        .navigationDestination(isPresented: $showAuditHistory) {
            AuditHistoryView(auditService: auditService)
        }
        .navigationDestination(isPresented: $showLedgerFromReceipt) {
            LedgerView()
        }
        .navigationDestination(isPresented: $showLedgerFromLine) {
            LedgerView()
        }
        .fullScreenCover(
            isPresented: Binding(
                // Build 24 (founder ruling, build-23 walk Leg 2.4): the session
                // cover is DISMISSIBLE — a running session no longer locks the
                // member out of the app. Dismissing hides the cover only; the
                // session, shields, and timer continue. The "In session" pill
                // (greeting area) returns the member to the cover, and any
                // phase change out of .active resets the suppression.
                get: { sessionService.phase.isActive && !sessionCoverHidden },
                set: { shown in if !shown && sessionService.phase.isActive { sessionCoverHidden = true } }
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
            // The early-exit terminal is the money receipt (16); all other
            // terminals (natural completion, fitness cleared/carried) keep the
            // acknowledgment screen.
            //
            // The method guard is load-bearing (audit 2026-07-31, Area 2): three
            // FITNESS paths also land phase == .earlyExit — chooseFitnessDebt
            // (carry-forward), chooseFitnessCharity, and the earn-back guard-fail
            // (SessionService.swift:586/:641/:672). Without the guard, a fitness
            // member got the MONEY receipt: "$X Amount", "Pending · settles in
            // 1–3 days", a "Future to date" label, and a to-date total that sums
            // .wellbeing records' amountOrGoal — which stores STEP GOALS — as
            // dollars ("$13,000.00"). The comment above always described the
            // intended routing; the condition below now enforces it.
            if sessionService.phase == .earlyExit && onboardingState.selectedMethod != .wellbeing {
                ReceiptView()
                    .environmentObject(sessionService)
                    .environmentObject(onboardingState)
            } else {
                SessionCompleteView()
                    .environmentObject(sessionService)
                    .environmentObject(onboardingState)
            }
        }
        .onChange(of: sessionService.phase) { _, newPhase in
            if !newPhase.isActive { sessionCoverHidden = false }
        }
        .onChange(of: dashboardScenePhase) { _, newPhase in
            // Returning from Safari (charity settle deep-link) or any other
            // background → active cycle should refresh the unsettled standing
            // line so it reflects the just-completed fulfillment.
            if newPhase == .active { loadUnsettledState() }
        }
    }

    // MARK: - Reclaimed Hero (designer boards: Dashboard/Empty + Idle)

    private var reclaimedHours: Int { sessionStore.totalFocusMinutes / 60 }

    /// v4A espresso hero card — matches `tithe-dashboard-interactive.html`'s
    /// `hero` module structure exactly:
    ///   row 1  label (left)              +  delta chip (right)
    ///   row 2  numeral (72pt display)    +  unit "this month" (small, suffix)
    ///   row 3  progress bar (blue fill on white/16% track)
    ///   row 4  foot (left, direction)    +  target (right, countdown)
    ///   row 5  3-dot page indicator (hours → dollars → steps in the full spec)
    ///
    /// The v4A demo seed (42 hours, +4 vs October, 18 to go) is now OPT-IN behind
    /// `TITHE_DEMO_DATA`, matching `moduleContent`. It previously ran on every DEBUG
    /// build, which put a fabricated "42 hours reclaimed" directly above the real
    /// "0 hours back" milestone — the two contradicted each other on screen, and any
    /// demo build overstated the member's history.
    ///
    /// Release behaviour is unchanged. The pageable behavior (swipe through hours /
    /// dollars / steps) is deferred pending ledger / step data wiring; page 1 is
    /// shown with all three dot positions rendered.
    private var reclaimedHeroSection: some View {
        #if DEBUG
        let useDemo = ProcessInfo.processInfo.environment["TITHE_DEMO_DATA"] != nil
        #else
        let useDemo = false
        #endif
        let hours = reclaimedHours
        let value = useDemo ? "42" : (hours == 0 ? "00" : "\(hours)")
        let unit = "this month"
        let chip = useDemo ? "+4 vs October"
                           : (hours == 0 ? "Just started" : "+\(hours) vs last month")
        let foot = "Toward your 60-hour standard"
        let target = useDemo ? "18 to go"
                             : (hours >= 60 ? "Standard held" : "\(60 - hours) to go")
        let progress: Double = useDemo ? 0.70 : min(Double(hours) / 60.0, 1.0)

        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Text("Hours reclaimed")
                    .font(FocusHomeType.body(14))
                    .foregroundColor(FocusHomePalette.espresso300)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(chip)
                    .font(FocusHomeType.body(12.5))
                    .foregroundColor(FocusHomePalette.paper)
                    .lineLimit(1)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 11)
                    .background(Capsule().fill(Color.white.opacity(0.14)))
            }

            HStack(alignment: .lastTextBaseline, spacing: 7) {
                Text(value)
                    .font(FocusHomeType.display(72))
                    .tracking(FocusHomeMetrics.heroTracking)
                    .monospacedDigit()
                    .foregroundColor(FocusHomePalette.paper)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                Text(unit)
                    .font(FocusHomeType.body(15))
                    .foregroundColor(FocusHomePalette.espresso300)
                    .lineLimit(1)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 14)
            .padding(.bottom, -6)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.16))
                    Capsule()
                        .fill(AppColor.babyBlue)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 6)
            .padding(.top, 18)
            .accessibilityHidden(true)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    Text(foot)
                    Spacer(minLength: 0)
                    Text(target)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(foot)
                    Text(target)
                }
            }
            .font(FocusHomeType.body(13))
            .foregroundColor(FocusHomePalette.espresso300)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)

            // 3-dot page indicator (7pt). Page 1 filled (hours), 2 & 3 muted;
            // pageable swipe behavior deferred to the ledger / step wiring pass.
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(i == 0 ? FocusHomePalette.paper : Color.white.opacity(0.28))
                        .frame(width: 7, height: 7)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 18)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Page 1 of 3")
        }
        .padding(FocusHomeMetrics.heroPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: FocusHomeMetrics.heroRadius, style: .continuous)
                .fill(FocusHomePalette.espresso800)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Hours reclaimed \(value) \(unit). \(chip). \(foot). \(target).")
    }

    // MARK: - v4A Dashboard Modules (milestone · shield · context)
    //
    // Ported from `tithe-dashboard-interactive.html` (v4A) on 2026-07-27. The
    // mockup renders one destination's worth of content; these modules are
    // CONTEXT-AWARE per founder direction — the copy and the numbers follow
    // whichever destination the member actually chose, so a Future member sees
    // savings language and a Wellbeing member sees step language.
    //
    // DEBUG builds seed realistic demo values so the sim and the demo recording
    // show a populated dashboard. Release builds derive from real state and
    // return `nil` where there is nothing true to say yet — a module with no
    // data does not render rather than showing a zero.
    //
    // ⚠️ ONE DELIBERATE DEVIATION FROM THE MOCKUP: the design's `--text-muted`
    // resolves to `espresso-400 #9C8A8A`, which measures 3.00:1 on this ground
    // and fails WCAG 1.4.3 while carrying the shield subtitle and the week
    // caption. These use `FocusHomePalette.textMuted` (espresso-500 #756464,
    // 5.11:1) instead — the same substitution already documented for the hero.

    private struct DashboardModuleContent {
        let milestone: String
        let shieldTitle: String
        let shieldSubtitle: String
        let shieldCaption: String
        let contextValue: String
        let contextChip: String
        let contextBody: String
        let contextAction: String
    }

    /// The destination the member committed to. Drives every branch below.
    private var activeMethod: TitheMethod {
        onboardingState.selectedMethod
            ?? OnboardingStore().loadSelectedMethod()
            ?? .future
    }

    private var moduleContent: DashboardModuleContent? {
        // ── Demo data is OPT-IN, not the DEBUG default ─────────────────────────
        // This block used to run on every DEBUG build, so any build the founder
        // opened — including one shown to an investor — asserted sessions that
        // were never run, money that never moved, and a shield that was not
        // holding. Release was always correctly guarded; the harm was that a
        // demo build silently lied about the member's own history.
        //
        // Now it requires an explicit launch flag, so DEBUG shows REAL state by
        // default and matches what a member would actually see:
        //     SIMCTL_CHILD_TITHE_DEMO_DATA=1 xcrun simctl launch <udid> com.takeyourtithe.tithe
        // or add TITHE_DEMO_DATA=1 to the scheme's environment variables.
        // ───────────────────────────────────────────────────────────────────────
        #if DEBUG
        if ProcessInfo.processInfo.environment["TITHE_DEMO_DATA"] != nil {
            return demoModuleContent
        }
        #endif
        return liveModuleContent
    }

    #if DEBUG
    /// Fabricated showcase copy. Never reachable without `TITHE_DEMO_DATA`, and
    /// never compiled into Release. Numbers here are illustrative only.
    private var demoModuleContent: DashboardModuleContent? {
        switch activeMethod {
        case .future:
            return DashboardModuleContent(
                milestone: "Ten hours back. $225 moved toward you.",
                shieldTitle: "Shield holding — 14 apps locked",
                shieldSubtitle: "Deep Work Mornings · until 11:00 · $25.00/session",
                shieldCaption: "Five of seven windows held this week. One redirect on Thursday.",
                contextValue: "$225 redirected",
                contextChip: "to savings",
                contextBody: "Every redirect this month landed in your own account. October closed at $180, so you are $45 ahead of where you were.",
                contextAction: "See the ledger"
            )
        case .wellbeing:
            return DashboardModuleContent(
                milestone: "Ten hours back. Twelve days of movement.",
                shieldTitle: "Shield holding — 14 apps locked",
                shieldSubtitle: "Deep Work Mornings · until 11:00 · 2,000 steps/session",
                shieldCaption: "Five of seven windows held this week. One redirect on Thursday.",
                contextValue: "600 steps",
                contextChip: "carried forward",
                contextBody: "Yesterday's goal carried over. You didn't hit 2,000 before your shield broke, so today's goal is 2,600.",
                contextAction: "Lock in"
            )
        case .cause:
            return DashboardModuleContent(
                milestone: "Ten hours back. Nine gifts given.",
                shieldTitle: "Shield holding — 14 apps locked",
                shieldSubtitle: "Deep Work Mornings · until 11:00 · $25.00/session",
                shieldCaption: "Five of seven windows held this week. One redirect on Thursday.",
                contextValue: "$225 given",
                contextChip: "via Every.org",
                contextBody: "Nine redirects became nine donations this month. Every.org confirmed the last one Thursday.",
                contextAction: "See the ledger"
            )
        }
    }
    #endif

    /// Pluralise a count. The demo seed always said "Ten hours" / "Nine gifts", so
    /// the singular case never rendered and "1 sessions held" shipped unnoticed.
    private func pluralised(_ n: Int, _ singular: String, _ plural: String? = nil) -> String {
        "\(n) " + (n == 1 ? singular : (plural ?? singular + "s"))
    }

    /// The real module. Only speaks when there is something true to say.
    private var liveModuleContent: DashboardModuleContent? {
        guard sessionStore.totalSessions > 0 else { return nil }
        let hours = sessionStore.totalFocusMinutes / 60
        let sessions = sessionStore.totalSessions
        let amount = formattedUnsettledAmount
        switch activeMethod {
        case .future:
            return DashboardModuleContent(
                milestone: "\(pluralised(hours, "hour")) back. \(pluralised(sessions, "session")) held.",
                shieldTitle: "Shield ready — apps locked during sessions",
                shieldSubtitle: "Your chosen apps go quiet while a session runs",
                shieldCaption: "\(pluralised(sessions, "session")) logged so far.",
                contextValue: "\(amount) redirected",
                contextChip: "to savings",
                contextBody: "Every redirect lands in your own account.",
                contextAction: "See the ledger"
            )
        case .wellbeing:
            return DashboardModuleContent(
                milestone: "\(pluralised(hours, "hour")) back. \(pluralised(sessions, "session")) held.",
                shieldTitle: "Shield ready — apps locked during sessions",
                shieldSubtitle: "Your chosen apps go quiet while a session runs",
                shieldCaption: "\(pluralised(sessions, "session")) logged so far.",
                contextValue: "\(Int(healthKit.stepsToday)) steps",
                contextChip: "today",
                contextBody: "Movement unlocks your apps when a session breaks early.",
                contextAction: "Lock in"
            )
        case .cause:
            return DashboardModuleContent(
                milestone: "\(pluralised(hours, "hour")) back. \(pluralised(sessions, "session")) held.",
                shieldTitle: "Shield ready — apps locked during sessions",
                shieldSubtitle: "Your chosen apps go quiet while a session runs",
                shieldCaption: "\(pluralised(sessions, "session")) logged so far.",
                contextValue: "\(amount) given",
                contextChip: "via Every.org",
                contextBody: "Every redirect becomes a donation to the cause you chose.",
                contextAction: "See the ledger"
            )
        }
    }

    /// Editorial statement with the red left rule. v4A: display 18pt, -.015em,
    /// 14pt left inset, 2pt `tithe-red` border.
    @ViewBuilder
    private func milestoneRule(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 0) {
            Rectangle()
                .fill(AppColor.vibrantRed)
                .frame(width: 2)
            Text(text)
                .font(FocusHomeType.display(18))
                .tracking(FocusHomeMetrics.milestoneTracking)
                .lineSpacing(3)
                .foregroundColor(FocusHomePalette.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 14)
            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Glass card shared by the shield + context modules. The design references
    /// `--card-bg / --card-border / --card-blur / --card-shadow` but never
    /// defines them (flagged for the designer); this is the derivation.
    private var moduleCardBackground: some View {
        RoundedRectangle(cornerRadius: FocusHomeMetrics.cardRadius, style: .continuous)
            .fill(Color.white.opacity(0.55))
            .overlay(
                RoundedRectangle(cornerRadius: FocusHomeMetrics.cardRadius, style: .continuous)
                    .strokeBorder(FocusHomePalette.borderSubtle, lineWidth: 1)
            )
    }

    /// v4A shield card. Per founder direction the seven-window bar row is
    /// omitted — it needs real per-window outcome data we do not carry yet.
    @ViewBuilder
    private func shieldCard(_ content: DashboardModuleContent) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: "shield")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(FocusHomePalette.blue600)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(FocusHomePalette.blue100))

                VStack(alignment: .leading, spacing: 2) {
                    Text(content.shieldTitle)
                        .font(FocusHomeType.medium(16))
                        .foregroundColor(FocusHomePalette.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(content.shieldSubtitle)
                        .font(FocusHomeType.body(13))
                        .foregroundColor(FocusHomePalette.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            Text(content.shieldCaption)
                .font(FocusHomeType.body(13))
                .foregroundColor(FocusHomePalette.textMuted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(moduleCardBackground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(content.shieldTitle). \(content.shieldSubtitle). \(content.shieldCaption)")
    }

    /// v4A context card — the destination-specific number. Uppercase display
    /// numeral + bone pill on the same baseline, body copy, then the action.
    @ViewBuilder
    private func contextCard(_ content: DashboardModuleContent) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(content.contextValue.uppercased())
                    .font(FocusHomeType.display(20))
                    .tracking(FocusHomeMetrics.carriedTracking)
                    .foregroundColor(FocusHomePalette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(content.contextChip)
                    .font(FocusHomeType.body(12.5))
                    .foregroundColor(FocusHomePalette.espresso600)
                    .lineLimit(1)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 10)
                    .background(Capsule().fill(FocusHomePalette.bone100))
            }

            Text(content.contextBody)
                .font(FocusHomeType.body(14))
                .lineSpacing(4)
                .foregroundColor(FocusHomePalette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 9)

            Button {
                showLedgerFromLine = true
            } label: {
                HStack(spacing: 7) {
                    Text(content.contextAction)
                        .font(FocusHomeType.medium(15))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(AppColor.vibrantRed)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens Tithe History")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(moduleCardBackground)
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
        loadUnsettledState()
    }

    /// Reads outstanding owed total + count from `ConsequenceStore`. Cheap —
    /// single UserDefaults decode + filter. Called on `.onAppear` (which
    /// covers tab-switch reveals) and again on scenePhase `.active` (which
    /// covers returns from Safari after a charity settle deep-link round trip).
    private func loadUnsettledState() {
        let store = ConsequenceStore()
        unsettledTotal = store.outstandingTotal()
        unsettledCount = store.outstandingOwed().count
    }

    /// Re-reads audit history and elapsed-days from AuditService into the local
    /// @State. Called on `.onAppear` and on dismiss of the retake sheet — both
    /// moments where the underlying SwiftData store may have changed without
    /// the view body being able to observe it directly. Computed here rather
    /// than inline in the view to keep render passes cheap.
    private func refreshAuditState() {
        auditHistory = auditService.fetchAuditHistory()
        daysSinceLastAudit = auditService.daysSinceLastAudit()
    }

    /// Recomputes the Attention Ledger narrative from SwiftData session
    /// history + ConsequenceStore. Called on `.onAppear`, same cadence as
    /// `refreshAuditState`. The weekly recap only computes on Sundays
    /// (user's calendar) and only when not dismissed this week; nil hides
    /// the card entirely.
    private func refreshLedgerState() {
        ledgerNarrative = LedgerNarrative.fetch(period: .month, from: modelContext)

        let now = Date()
        let isSunday = Calendar.current.component(.weekday, from: now) == 1
        guard isSunday, !isRecapDismissedThisWeek(now: now) else {
            weeklyRecapText = nil
            return
        }
        weeklyRecapText = LedgerNarrative.fetchWeeklyRecap(from: modelContext, now: now)
    }

    /// True when the stored dismissal date falls inside the current
    /// calendar week — the card returns the following Sunday.
    private func isRecapDismissedThisWeek(now: Date) -> Bool {
        guard let dismissedAt = UserDefaults.standard.object(forKey: Self.weeklyRecapDismissedAtKey) as? Date
        else { return false }
        return Calendar.current.isDate(dismissedAt, equalTo: now, toGranularity: .weekOfYear)
    }

    private func dismissWeeklyRecap() {
        TitheHaptics.tap()
        UserDefaults.standard.set(Date(), forKey: Self.weeklyRecapDismissedAtKey)
        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
            weeklyRecapText = nil
        }
    }

    // MARK: - Staggered Entrance Animation

    private func animateEntrance() {
        withAnimation(TitheAnimation.motion(TitheAnimation.entrance.delay(0.1), reduceMotion: reduceMotion)) {
            greetingVisible = true
        }
        withAnimation(TitheAnimation.motion(TitheAnimation.entrance.delay(0.3), reduceMotion: reduceMotion)) {
            cardVisible = true
        }
        withAnimation(TitheAnimation.motion(.easeOut(duration: 0.5).delay(0.5), reduceMotion: reduceMotion)) {
            statsVisible = true
        }
        withAnimation(TitheAnimation.motion(.easeOut(duration: 0.5).delay(0.7), reduceMotion: reduceMotion)) {
            quoteVisible = true
        }
    }

    // MARK: - Background Layer
    // Content-first canvas (Instagram pattern): flat surface, no decorative gradients.
    // Color appears only where it carries semantic meaning.

    private var backgroundLayer: some View {
        TitheColors.background
            .ignoresSafeArea()
    }

    // MARK: - Unsettled Standing Line

    /// Locked CMO copy: `$30 unsettled` (single session) or `$30 unsettled
    /// across 3 sessions` (multiple). Per locked Ruling A: NOT red, NOT a
    /// badge, NOT a banner, NOT a notification. A quiet standing line.
    /// Color is `secondaryText` so the line sits one tier down from the
    /// session card above it — present without demanding attention.
    private var unsettledStandingLine: some View {
        // Tappable per the line's own decision record ("Tap routes to the
        // ledger") — the view had drifted to inert Text. Visuals unchanged:
        // still the quiet standing line, no chevron, no button chrome.
        Button {
            showLedgerFromLine = true
        } label: {
            Text(unsettledLineCopy)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(unsettledAccessibilityLabel)
        .accessibilityHint("Opens Tithe History")
    }

    /// Pluralization branch per CMO copy spec. `across N sessions` only
    /// appears for 2+ outstanding sessions (the single-session case reads
    /// as a flat amount fact, not a count).
    private var unsettledLineCopy: String {
        let amount = formattedUnsettledAmount
        if unsettledCount > 1 {
            return "\(amount) unsettled across \(unsettledCount) sessions"
        }
        return "\(amount) unsettled"
    }

    private var unsettledAccessibilityLabel: String {
        if unsettledCount > 1 {
            return "\(formattedUnsettledAmount) unsettled across \(unsettledCount) sessions"
        }
        return "\(formattedUnsettledAmount) unsettled"
    }

    private var formattedUnsettledAmount: String {
        let isWhole = unsettledTotal.truncatingRemainder(dividingBy: 1) == 0
        return isWhole
            ? String(format: "$%.0f", unsettledTotal)
            : String(format: "$%.2f", unsettledTotal)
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
                    // 44pt target around the 20pt glyph; visual size unchanged.
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Settings")
        }
        .padding(.vertical, TitheSpacing.xs)
    }

    // MARK: - Greeting Section

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            // Founder-set treatment (2026-07-27): greeting drops from the 48pt
            // displaySmall two-line "Good\nafternoon." to a single-line 30pt
            // "Good afternoon, Ireland," so the whole line clears at ~370pt of
            // usable width on the 402pt device. Weight held at Bold to keep
            // the display voice; sized as a custom relative-to-title font so
            // it still scales with Dynamic Type.
            Text(greetingLine)
                .font(Font.custom(AppFont.blackFace, size: 30, relativeTo: .title))
                .foregroundColor(TitheColors.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(subtitleLine)
                .font(TitheTypography.bodyLarge)
                .foregroundColor(TitheColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Presence line (UI-9, CMO-sanctioned austere form): lifetime hours
            // framed as identity, not a score. Quiet third line, never the
            // anchor. Gated to >= 5 sessions and >= 1 full hour, and suppressed
            // whenever an unsettled standing is showing so the greeting never
            // carries two history signals at once.
            if showPresenceLine {
                Text(presenceText)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, TitheSpacing.xs)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Lifetime focus hours, rounded down. Drives the presence line.
    private var presenceHours: Int { sessionStore.totalFocusMinutes / 60 }

    /// The presence line earns its place only once use is demonstrated
    /// (>= 5 sessions) and there is at least a full hour to name. It yields to
    /// the unsettled-standing line so the greeting never stacks two history
    /// signals.
    private var showPresenceLine: Bool {
        sessionStore.totalSessions >= 5 && presenceHours >= 1 && unsettledTotal <= 0
    }

    private var presenceText: String {
        "\(presenceHours) \(presenceHours == 1 ? "hour" : "hours") present."
    }

    /// The member's first name, from the Firebase profile (captured from Apple
    /// sign-in at first auth). Nil when no name exists — Apple only shares the
    /// name once, and members can withhold it — so the greeting must degrade
    /// gracefully rather than show someone else's name or a placeholder.
    private var memberFirstName: String? {
        guard let name = authService.currentUser?.displayName?
            .split(separator: " ").first.map(String.init),
            !name.trimmingCharacters(in: .whitespaces).isEmpty
        else { return nil }
        return name
    }

    /// The persisted carry-forward debt, whether its window has STARTED or not.
    /// sessionService.activeFitnessDebt uses loadActiveDebt(), which is nil until
    /// the start date (tomorrow) — so the line never showed on the day the member
    /// carried (build-24 walk, Fail #4). Decode the key directly instead.
    private var pendingOrActiveDebt: FitnessDebt? {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.activeFitnessDebt) else { return nil }
        return try? JSONDecoder().decode(FitnessDebt.self, from: data)
    }

    /// "8,000 steps per day · 2 days left." — the carried-debt standing line.
    private func carriedDebtLine(_ debt: FitnessDebt) -> String {
        let unit: String
        switch debt.goalType {
        case .steps: unit = "steps"
        case .activeCalories: unit = "calories"
        case .exerciseMinutes: unit = "minutes"
        case .specificWorkout: unit = "workouts"
        }
        let daysLeft = max(1, Int(ceil(debt.endDate.timeIntervalSince(Date()) / 86_400)))
        return "Carried forward: \(Int(debt.elevatedDailyGoal).formatted()) \(unit) per day · \(daysLeft) day\(daysLeft == 1 ? "" : "s") left."
    }

    private var greetingLine: String {
        let hour = Calendar.current.component(.hour, from: Date())
        // Founder-set copy (2026-07-27): single-line "Good X, <Name>," with a
        // trailing comma so the greeting reads into the subtitle rather than
        // full-stopping the display beat.
        //
        // Wired 2026-08-02 (audit, Area 5): the name token was hardcoded to
        // "Ireland" for the demo build — the founder's name shipping to every
        // member. Now the member's own first name from the auth profile, per
        // the original comment's instruction. Nameless fallback drops the name
        // but keeps the comma, preserving the read-into-subtitle beat
        // ("Good afternoon,"). Long names are handled by the existing
        // lineLimit(1) + minimumScaleFactor(0.7) on the Text. Fallback form
        // flagged for a CMO glance in AUDIT_REPORT.md Area 5.
        let timeOfDay: String
        if hour < 12 { timeOfDay = "morning" }
        else if hour < 17 { timeOfDay = "afternoon" }
        else { timeOfDay = "evening" }
        if let name = memberFirstName {
            return "Good \(timeOfDay), \(name),"
        }
        return "Good \(timeOfDay),"
    }

    private var subtitleLine: String {
        if sessionStore.totalSessions == 0 { return "Whenever you are ready." }
        // Both the consecutive-day streak and the 30-day density signal
        // were removed for the same reason: counting consecutive presence
        // and surfacing it back to the user is the engagement mechanic
        // the Algorithm Audit critiques on competing platforms. The
        // steady-state greeting is the brand position.
        //
        // "redirect" replaces "direct" (2026-07-27, founder) — matches the
        // pivot language ("attention redirects into something worthy") that
        // runs through the YC written application and video script.
        return "Your attention is yours to redirect."
    }

    // MARK: - Begin Focus Card
    // One Emotional Anchor (Oura): the duration number IS the hero.
    // Intentional Friction (Hinge): "Begin" is one word, deliberate, not eager.
    // Restraint (Equinox): no decorative dots, no frosted glass layers.

    private var beginFocusCard: some View {
        // Computed once per render: the engine filter is O(sessions) and the
        // line drives both its own row and the consequence line's spacing.
        let riskLine = PatternsEngine.preSessionLine(
            for: PatternsEngine(sessions: sessionStore.sessions).breakRisk(for: Date())
        )
        return VStack(alignment: .leading, spacing: 0) {
            focusCardHeader
            focusCardDuration
            focusCardChips
            focusCardConsequence(bottomPadding: riskLine == nil ? 22 : 8)
            if let riskLine {
                // Quieter than the consequence line by size, not by contrast
                // (captionLarge vs bodySmall; secondaryText stays AA). It
                // describes; it never advises, blocks, or touches the stake.
                Text(riskLine)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .padding(.bottom, 22)
            }
            focusCardBeginButton
        }
        .padding(TitheSpacing.xxl)
        .background(focusCardBackground)
        // Without an explicit element the label/hint below sat on a plain
        // VStack and never reached VoiceOver (a11y batch item 5). .contain
        // keeps the chips/Begin individually focusable inside the group.
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Focus session, \(focusDurationMinutes) minutes")
        .accessibilityHint("Select a duration chip, then tap Begin")
    }

    /// The "Quick Focus" caption was removed: the modifier "Quick" contradicted
    /// friction-as-product, and the label served only as orientation on a card
    /// whose purpose is obvious from its contents. The card now opens directly
    /// with the duration row. "Change apps" persists as a trailing-aligned
    /// utility action — no leading anchor needed.
    private var focusCardHeader: some View {
        // Label-closure form so the HIG tap minimum lives INSIDE the button's
        // hit region — the bare text was only ~20pt tall (a11y batch item 7).
        // Same visual text, same trailing anchor.
        Button { showingSetup = true } label: {
            Text("Change apps")
                .font(TitheTypography.bodySmall)
                .foregroundColor(
                    colorScheme == .dark
                        ? TitheColors.secondaryText
                        : TitheColors.rouge.opacity(TitheOpacity.strong)
                )
                .frame(minHeight: TitheLayout.minTapTarget)
                .contentShape(Rectangle())
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.bottom, TitheSpacing.xl)
    }

    private var focusCardDuration: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("\(focusDurationMinutes)")
                .font(TitheTypography.displayMedium)
                .foregroundColor(TitheColors.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())

            Text("min")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.bottom, 6)
        // One utterance — "25" and "min" were two disconnected VoiceOver
        // stops on the card's central number (a11y batch item 5).
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(focusDurationMinutes) minutes")
    }

    private var focusCardChips: some View {
        HStack(spacing: TitheSpacing.sm) {
            ForEach(presetDurations, id: \.self) { mins in
                durationChip(mins)
            }
        }
        .padding(.bottom, TitheSpacing.xl)
    }

    private func durationChip(_ mins: Int) -> some View {
        let isActive = focusDurationMinutes == mins
        let activeColor = colorScheme == .dark ? TitheColors.skye : TitheColors.rouge

        return Button {
            withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                focusDurationMinutes = mins
            }
            TitheHaptics.selection()
        } label: {
            Text("\(mins)")
                .font(TitheTypography.bodySmall)
                // One line always — at AX5 the unclamped digits wrapped
                // vertically ("15" rendered 1-over-5, 2026-07-08 sweep F6).
                // Scale floor matches the sibling duration display (0.7).
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundColor(isActive ? activeColor : TitheColors.secondaryText)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(isActive ? activeColor.opacity(TitheOpacity.light) : activeColor.opacity(TitheOpacity.subtle))
                )
                .overlay(
                    Capsule().strokeBorder(
                        isActive ? activeColor.opacity(TitheOpacity.faint) : activeColor.opacity(0.08),
                        lineWidth: 1
                    )
                )
                // Visual capsule stays compact (15pt text + 12pt vertical
                // padding ≈ 27pt). Tappable region extended to HIG 44pt
                // minimum via .contentShape so the chip is reliably
                // hittable without redesigning the visual rhythm.
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(mins) minutes")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private func focusCardConsequence(bottomPadding: CGFloat) -> some View {
        let methodLabel = consequenceMethodLabel
        // Same missing-key guard as SessionService's consequence triggers: a raw
        // double(forKey:) returns 0.0 for fitness-path users (who never visit
        // Screen9_Amount), rendering "$0 … if you break early" on the card that
        // frames the entire commitment. TitheAmountPolicy.floor default matches every other surface.
        let amount = Int(OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor)
        // Member-named destination (founder-approved display wiring): her own
        // words replace the generic label on the future path only; the exact
        // shipped wording otherwise (DestinationNaming falls back verbatim).
        let customName = OnboardingStore().loadSelectedMethod() == .future
            ? OnboardingStore().loadDestinationName()
            : nil
        // Consequence preview is decision-critical: the user is about to start
        // a session that will cost them money or fitness effort. Below-AA
        // contrast on this line is the wrong tradeoff. Base secondaryText on
        // surface is 5.4:1 dark / 4.9:1 light; both pass 4.5:1.
        return Text(DestinationNaming.consequenceLine(
            amount: amount,
            fallbackLabel: methodLabel,
            customName: customName
        ))
            .font(TitheTypography.bodySmall)
            .foregroundColor(TitheColors.secondaryText)
            .padding(.bottom, bottomPadding)
    }

    private var consequenceMethodLabel: String {
        // Parse through TitheMethod's frozen rawValues ("Your Future" /
        // "A Worthy Cause" / "Your Wellbeing") — OnboardingStore writes
        // rawValue, so the previous short-string cases ("future"/"cause")
        // never matched and EVERY method fell through to "savings",
        // mispromising the destination on the commitment card (2026-07 fix;
        // ConsequenceConfirmationView always parsed correctly).
        let method = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod)
            .flatMap(TitheMethod.init(rawValue:))
        switch method {
        case .future:
            if let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.destinationType),
               let dest = DestinationType(rawValue: raw) {
                return dest.label
            }
            return "savings"
        case .cause:     return "charity"
        case .wellbeing: return "fitness"
        case nil:        return "savings"
        }
    }

    private var focusCardBeginButton: some View {
        let loadedAppNames = SessionPreferencesStore().loadSelectedApps() ?? []
        return Button {
            TitheHaptics.action()
            AudioService.shared.playSessionStart()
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
            Text("Begin")
                .font(TitheTypography.ctaMedium)
                .foregroundColor(TitheColors.accentForeground)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 54)  // min, not fixed: AX text sizes wrap, never clip
                .background(TitheColors.accent)
                .cornerRadius(TitheRadius.card)
        }
        .buttonStyle(TithePrimaryButtonStyle())
    }

    private var focusCardBackground: some View {
        RoundedRectangle(cornerRadius: TitheRadius.lg)
            .fill(
                colorScheme == .dark
                    ? TitheColors.espressoMid
                    : Color.white.opacity(TitheOpacity.heavy)
            )
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.lg)
                    .strokeBorder(
                        colorScheme == .dark
                            ? TitheColors.skye.opacity(TitheOpacity.subtle)
                            : Color.black.opacity(TitheOpacity.subtle),
                        lineWidth: 1
                    )
            )
    }

    // MARK: - Stats Section (hidden until earned)
    // Restraint (Equinox): no icons, just serif numbers + caps labels.
    // Progressive Disclosure (Oura/HIG): section only appears after first session.

    private var statsSection: some View {
        HStack(spacing: 10) {
            statCard(value: "\(sessionStore.totalSessions)", label: "Sessions")
            statCard(value: sessionStore.focusHoursFormatted, label: "Hours")
            statCard(value: tithesTriggered, label: "Tithes")
        }
        .animation(TitheAnimation.slow, value: sessionStore.totalSessions)
    }

    private var tithesTriggered: String {
        let store = ConsequenceStore()
        return "\(store.loadAll().count)"
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: TitheSpacing.xs) {
            Text(value)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)

            Text(label)
                .font(TitheTypography.captionLarge)
                // Stat labels are small (12pt) — under WCAG normal-text rules.
                // The × 0.5 multiplier pushed this to 3.2:1 dark mode. Base
                // token alone passes 4.5:1 on the card surface.
                .foregroundColor(TitheColors.secondaryText)
                .textCase(.uppercase)
                .tracking(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.skye.opacity(0.04)
                        : Color.white.opacity(TitheOpacity.disabled)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(
                            colorScheme == .dark
                                ? Color.clear
                                : Color.black.opacity(0.04),
                            lineWidth: 1
                        )
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label)")
    }

    // MARK: - Attention Ledger Section
    // Narrative layer over the same stores the ledger reads (Task 05, V1.1).
    // Register is witness, not celebration: the numbers state what happened
    // this month, the impact lines say where redirected attention went.
    // Weekly recap card appears at the top of the section on Sundays only,
    // dismissible until the following Sunday.

    private var attentionLedgerSection: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            if let recap = weeklyRecapText {
                weeklyRecapCard(recap)
            }

            HStack(alignment: .firstTextBaseline) {
                Text("YOUR ATTENTION LEDGER")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .textCase(.uppercase)
                    .tracking(1.5)

                Spacer()

                Text(ledgerNarrative?.periodLabel ?? "This month")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            // The numbers are always visible — zeros are a true statement
            // about the period, not a state to hide. Same stat vocabulary
            // as the lifetime stats row above.
            HStack(spacing: 10) {
                statCard(value: ledgerHoursText, label: "Hours")
                statCard(value: "\(ledgerNarrative?.redirectCount ?? 0)", label: "Redirects")
                statCard(value: ledgerAmountText, label: "Redirected")
            }

            if !ledgerImpactLines.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(ledgerImpactLines, id: \.self) { line in
                        Text(line)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, TitheSpacing.xs)
                .padding(.horizontal, TitheSpacing.sm)
            }
        }
        // .combine, not .contain — the narrative label below must actually be
        // read as the section's utterance (a11y batch item 6). There are no
        // interactive children here to preserve.
        .accessibilityElement(children: .combine)
        .accessibilityLabel(ledgerSectionAccessibilityLabel)
    }

    /// Focus hours for the period in the app's duration idiom ("3h 20m").
    private var ledgerHoursText: String {
        let hours = ledgerNarrative?.focusHours ?? 0
        return LedgerNarrative.formatDuration(seconds: Int(hours * 3600))
    }

    private var ledgerAmountText: String {
        LedgerNarrative.formatDollars(ledgerNarrative?.totalAmountRedirected ?? 0)
    }

    /// The non-nil impact lines, in fixed order: charity, fitness, savings.
    private var ledgerImpactLines: [String] {
        guard let narrative = ledgerNarrative else { return [] }
        return [
            narrative.charityImpactLine,
            narrative.fitnessImpactLine,
            narrative.savingsProjectionLine,
        ].compactMap { $0 }
    }

    private var ledgerSectionAccessibilityLabel: String {
        let narrative = ledgerNarrative
        var parts = [
            "Your Attention Ledger, \(narrative?.periodLabel.lowercased() ?? "this month").",
            "\(ledgerHoursText) focused.",
            "\(narrative?.redirectCount ?? 0) redirects.",
            "\(ledgerAmountText) redirected.",
        ]
        parts.append(contentsOf: ledgerImpactLines)
        return parts.joined(separator: " ")
    }

    // MARK: - Weekly Recap Card
    // Sundays only. One paragraph, four sentences max, witness register.
    // Dismissal persists via UserDefaults date key until the following
    // Sunday. No notification is scheduled for this card, ever.

    private func weeklyRecapCard(_ recap: String) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            HStack {
                Text("THIS WEEK")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(
                        colorScheme == .dark
                            ? TitheColors.skye.opacity(TitheOpacity.strong)
                            : TitheColors.rouge
                    )
                    .textCase(.uppercase)
                    .tracking(1.5)

                Spacer()

                Button(action: dismissWeeklyRecap) {
                    Image(systemName: "xmark")
                        .font(TitheTypography.iconBadge)
                        .foregroundColor(TitheColors.secondaryText)
                        .frame(minWidth: 44, minHeight: 44, alignment: .topTrailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss weekly recap")
                .accessibilityHint("Hides this recap until next Sunday")
            }

            Text(recap)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TitheSpacing.xxl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(recapCardBackground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Weekly recap. \(recap)")
        .accessibilityActions {
            Button("Dismiss weekly recap", action: dismissWeeklyRecap)
        }
    }

    /// Same surface treatment as DashboardAuditCard's non-due state so the
    /// recap reads as a peer card, not an alert.
    private var recapCardBackground: some View {
        let shape = RoundedRectangle(cornerRadius: TitheRadius.lg)
        return Group {
            if colorScheme == .dark {
                shape
                    .fill(TitheColors.surface)
                    .overlay(shape.strokeBorder(TitheColors.skye.opacity(0.08), lineWidth: 1))
            } else {
                shape
                    .fill(Color.white.opacity(TitheOpacity.heavy))
                    .overlay(shape.strokeBorder(Color.black.opacity(0.04), lineWidth: 1))
            }
        }
    }

    // MARK: - Quote Card
    // Contextual quotes (Oura "One Big Thing"): the quote reads the room.

    private var quoteCard: some View {
        VStack(spacing: TitheSpacing.xl) {
            // Thin centered divider
            Rectangle()
                .fill(TitheColors.secondaryText.opacity(TitheOpacity.faint))
                .frame(width: 32, height: 1)

            Text(currentQuote)
                .font(TitheTypography.scriptMedium)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, TitheSpacing.xl)
        .padding(.horizontal, TitheSpacing.xxxl)
        .frame(maxWidth: .infinity)
        .accessibilityLabel("Daily quote: \(currentQuote)")
    }

    private var currentQuote: String {
        // Contextual: different quotes based on user state
        if sessionStore.totalSessions == 0 {
            return "What will you protect today?"
        }
        let quotes = CopyBank.dashboardGreetings.isEmpty
            ? ["Your attention is the most valuable thing you own."]
            : CopyBank.dashboardGreetings
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return quotes[dayOfYear % quotes.count]
    }

    // MARK: - Save Preset Sheet

    private var savePresetSheet: some View {
        VStack(spacing: TitheSpacing.xxl) {
            Text("Save as Preset")
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            TextField("Preset name", text: $presetNameInput)
                .font(TitheTypography.bodyMedium)
                .padding(14)
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)

            HStack(spacing: TitheSpacing.lg) {
                Button("Skip") {
                    showSavePresetSheet = false
                }
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.secondaryText)

                Button("Save") {
                    TitheHaptics.tap()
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
        .padding(TitheSpacing.xxxl)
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
