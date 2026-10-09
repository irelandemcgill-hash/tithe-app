import SwiftUI
import UIKit

// MARK: - Destination Type

/// Where the user's "Your Future" tithe redirects.
/// Purely cosmetic — drives UI copy (consequence confirmation, early exit preview, settings).
/// Does NOT change the transfer flow: Plaid Link + Dwolla me-to-me is identical regardless.
enum DestinationType: String, CaseIterable, Codable {
    case savings     // "Build your safety net."
    case investments // "Grow your future."

    var label: String {
        switch self {
        case .savings: return "savings"
        case .investments: return "investments"
        }
    }

    var subtitle: String {
        switch self {
        case .savings: return "Build your safety net."
        case .investments: return "Grow your future."
        }
    }

    /// Label for the linked destination account in Settings and confirmation views.
    var accountLabel: String {
        switch self {
        case .savings: return "Savings account"
        case .investments: return "Investment account"
        }
    }
}

// MARK: - Tithe Method

/// The three redirect paths.
///
/// CASE ORDER IS A FOUNDER RULING (R3, 2026-08-09): **Future → Fitness →
/// Philanthropy, on every surface.** The order is declared here so that `allCases`
/// inherits it and a future surface that iterates the enum gets the ruling for free
/// rather than re-deciding it. Every list of methods in the app is expected to agree
/// with `allCases`; `LedgerViewTests` asserts the order and the surfaces that carry
/// their own arrays assert they match it.
///
/// SAFE TO REORDER, checked rather than assumed: the raw values are explicit strings,
/// so `Codable` and every persisted `selectedMethod` / `redirectMethod` value are
/// unaffected by the declaration order. Nothing in the app or the tests read
/// `allCases` by index, and at the time of the reorder nothing read
/// `TitheMethod.allCases` at all.
enum TitheMethod: String, CaseIterable, Identifiable, Codable {
    case future = "Your Future"
    case wellbeing = "Your Wellbeing"
    case cause = "A Worthy Cause"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .future: return "A deposit into the life you're building."
        case .wellbeing: return "An investment in the body that carries you."
        case .cause: return "A contribution to something greater than this moment."
        }
    }

    var iconName: String {
        switch self {
        case .future: return "building.columns.fill"
        case .wellbeing: return "figure.run"
        case .cause: return "heart.fill"
        }
    }
}

// MARK: - Launch availability

/// What a member may CHOOSE at launch. Register section T addendum 55 (2026-10-01), her words:
/// "plan Philanthropy coming soon"; item 5, delegated: an in-app launch constant, not a server
/// switch (no edit to the gated `LaunchConfigService`, no network, no accidental flip, and turning
/// Philanthropy on warrants its own App Review look, Guideline 3.2.1(vi)).
///
/// THE ONE SOURCE OF TRUTH. Every chooser and every door into an hour reads `philanthropy` through
/// this enum; pure functions take it as a defaulted parameter (`= LaunchAvailability.philanthropy`,
/// never a literal) so tests can pass both values. Pinned by `KillSwitchPathFilterTests`.
///
/// Philanthropy stays DRAWN (shown as "Coming soon") and is not SELECTABLE. Nothing here writes
/// or clears a stored method: a device that already holds `.cause` keeps it, is never offered it,
/// and starts no hour on it until the member picks a live path.
enum LaunchAvailability {
    /// Philanthropy (`.cause`) at launch. Turning it on is this one line, plus re-baselining the
    /// launch-state pins that read the constant's default (measured by flipping it, 2026-10-02):
    ///   - `CalendarServiceTests`: `testACalendarTriggerOnAComingSoonPathStartsNothing`,
    ///     `testTheCommitBodyRefusesAStoredComingSoonPathAndStartsNothing`
    ///   - `KillSwitchPathFilterTests`: `testPhilanthropyIsComingSoonAtLaunch`,
    ///     `testPhilanthropyIsDrawnButNotSelectable`, `testTheOptionStateTable`,
    ///     `testTheForkCannotCommitPhilanthropy`, `testAStoredCauseIsNeitherPreselectedNorStartable`,
    ///     `testOneConstantAndTheWholeAppReadsIt`
    ///   - `SessionLoopPinTests`: `test_storedCauseRoutesThroughS2WhilePhilanthropyIsComingSoon`
    /// It also needs an app update, and its own App Review look (Guideline 3.2.1(vi)).
    static let philanthropy = false

    /// True for `.cause` while Philanthropy is off: drawn, dimmed, "Coming soon", not a button.
    static func isComingSoon(_ method: TitheMethod?,
                             philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        method == .cause && !philanthropyAvailable
    }

    /// The method a chooser may preselect: the stored one, unless it is coming soon. A stored
    /// Future while savings is dark still stands (the shipped Settings switcher's precedent).
    static func preselection(_ stored: TitheMethod?,
                             philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> TitheMethod? {
        isComingSoon(stored, philanthropyAvailable: philanthropyAvailable) ? nil : stored
    }

    /// The doors into an hour that have no chooser (a scheduled block, the watch, a calendar
    /// event) ask this before `startSession`. False only when the STORED method is coming soon;
    /// every other refusal stays the engine's own (`SessionService.canStartSession`).
    static func storedMethodMayStartAnHour(defaults: UserDefaults = AppGroup.defaults,
                                           philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        let stored = defaults.string(forKey: AppGroup.Keys.selectedMethod).flatMap(TitheMethod.init(rawValue:))
        return !isComingSoon(stored, philanthropyAvailable: philanthropyAvailable)
    }
}

enum OnboardingScreen: Int, CaseIterable {
    case thesis = 0
    case problem
    case tagline
    case intent            // CUT from flow (P7) — "Reclaiming" multi-select. Orphaned
                           // via routing (tagline → howItWorks skips it); rawValue kept
                           // frozen; Screen5_Intent.swift removal deferred to ios-clean.
    case howItWorks        // v2 04 — primer before the fork (no choice yet)
    case redirect          // v2 05 — "Choose your path" (sets selectedMethod)
    case pathConcrete      // v2 05.5 — method-aware "your path, made concrete"
    case theDeal           // v2 06 — method-aware "Here's the deal."
    case algorithmAudit    // multi-step audit flow
    case familyControls
    case appSelection
    case signIn            // the Threshold (flow board 02) — D14 re-sequenced 2026-08-13:
                           // directly after the audit, BEFORE the manifesto and the
                           // permissions sequence (was: after appSelection, just before
                           // the money/stake setup)
    case amount            // conditional: savings/charity only
    case kycCollection     // conditional: savings (.future) only — KYC for a verified Dwolla customer
    case linkAccounts      // conditional: savings (.future) only
    case healthKitPriming  // conditional: fitness only
    case fitnessConfig     // conditional: fitness only
    case notifications
    case paywall
    case startingSchedule  // end-of-onboarding: hand the user a draft starting schedule
    case celebration
    case charityPicker     // conditional: charity (.cause) only — APPENDED 2026-08-03
                           // (build 23, charity P0). rawValues are FROZEN: new cases
                           // append at the tail only, never insert. Its FLOW position
                           // (between amount and notifications) is defined by
                           // nextScreen(after:)/previousScreen(before:), which is why
                           // rawValue order and flow order intentionally disagree here.
    case manifesto         // five-beat manifesto (flow board 03) — APPENDED
                           // 2026-08-12 (flow-manifesto lane), tail per the frozen-
                           // rawValue rule. WIRED 2026-08-13 (founder ruling D14,
                           // flow-resequence lane): un-orphaned onto the board's
                           // sign-in → permissions edge — signIn advances here,
                           // "Set the terms" advances to .familyControls. Its
                           // rawValue (22) stays frozen; the FLOW position lives
                           // entirely in nextScreen/previousScreen, exactly like
                           // .charityPicker. (The DEBUG start override
                           // TITHE_START_SCREEN=22 still works for direct capture.)

    /// Screens that show the progress bar (howItWorks through notifications),
    /// minus two exceptions: sign-in is a photo brand moment (the design gives
    /// photo screens no progress chrome), and the audit draws its own internal
    /// progress — two stacked bars read as a defect.
    var showsProgressBar: Bool {
        // .charityPicker sits mid-flow (amount → charityPicker → notifications)
        // but its rawValue (tail-appended, frozen-rawValue rule) falls outside
        // the howItWorks…notifications range — include it explicitly.
        self == .charityPicker ||
        (rawValue >= OnboardingScreen.howItWorks.rawValue &&
        rawValue <= OnboardingScreen.notifications.rawValue &&
        self != .signIn && self != .algorithmAudit)
    }

    /// Screens that allow back navigation.
    /// Algorithm audit manages its own internal back navigation.
    var showsBackButton: Bool {
        self != .thesis && self != .algorithmAudit && self != .startingSchedule
    }

    /// Screens on the light suede grounds (design reference 2026-06). The
    /// onboarding container renders ink chrome (back chevron + progress bar)
    /// on these; everything else keeps the original cream-on-dark chrome
    /// until its reskin lands.
    var usesSuedeChrome: Bool {
        switch self {
        // Only screens whose suede reskin has LANDED — listing a still-dark
        // screen here renders an invisible ink chevron on espresso.
        // (Screens migrated to the 2026-06 Dev-Handoff system move OUT of this
        // list and into usesAppChrome — they self-chrome via PageHeader.)
        default:
            // No screens remain on the legacy suede chrome — all migrated screens
            // self-chrome via usesAppChrome.
            return false
        }
    }

    /// Screens rebuilt in the 2026-06 "Dev Handoff Part 1" design system. Each
    /// draws its own inline chrome (PageHeader) and full-bleed field, so the
    /// container renders NO chrome overlay for them. Extend as screens migrate.
    var usesAppChrome: Bool {
        switch self {
        case .thesis, .problem, .tagline, .intent, .howItWorks, .redirect, .pathConcrete, .theDeal,
             .algorithmAudit, .familyControls, .appSelection, .signIn, .amount, .notifications,
             .healthKitPriming, .fitnessConfig, .kycCollection, .linkAccounts, .paywall,
             .startingSchedule, .celebration, .charityPicker, .manifesto:
            return true
        default:
            return false
        }
    }

}

class OnboardingState: ObservableObject {

    // MARK: - Published State

    @Published var currentScreen: OnboardingScreen = .manifesto   // D15: the cold open

    /// True when the most recent navigation was backward (goBack). Screens that
    /// auto-advance on appear (sign-in skips itself for authenticated users) must
    /// not fire when the user deliberately navigated back onto them — otherwise
    /// Back bounces forward and everything before that screen is unreachable.
    /// Not @Published: read imperatively in onAppear, never drives rendering.
    private(set) var lastNavigationWasBack = false

    /// SDK-free observer seam for funnel telemetry (a later task wires this up —
    /// no SDK, no import, and no behavior here without it). Nil by default and
    /// purely additive: it changes nothing about routing, and this file's
    /// ~1114-test suite must pass unmodified with it left unset.
    ///
    /// Fired by `advance()`, `goBack()`, and the defensive forward-skip hop
    /// `skipAlgorithmAudit()` — exactly once per call, and ONLY when that call
    /// actually moves `currentScreen` (the `.manifesto` goBack() no-op, the
    /// cold open's one-way gate, must never fire; neither must init/restore,
    /// `reset()`, or the DEBUG start-screen override, none of which are
    /// navigation). `method` is `selectedMethod` read live at fire time — nil
    /// before the `.redirect` fork sets it, non-nil from the beat that departs
    /// `.redirect` onward.
    var onScreenTransition: ((OnboardingScreen, OnboardingScreen, TitheMethod?) -> Void)?

    /// Fires `onScreenTransition` for a genuine transition. Callers pass the
    /// screen `currentScreen` held before the assignment and the screen it was
    /// just set to; a no-op call (from == to) never reaches here — each call
    /// site guards on that before calling in.
    private func fireScreenTransition(from: OnboardingScreen, to: OnboardingScreen) {
        onScreenTransition?(from, to, selectedMethod)
    }

    @Published var selectedMethod: TitheMethod? {
        didSet { OnboardingStore().saveSelectedMethod(selectedMethod) }
    }

    @Published var isOnboardingComplete: Bool {
        didSet { OnboardingStore().saveIsOnboardingComplete(isOnboardingComplete) }
    }

    @Published var titheAmount: Double {
        didSet { OnboardingStore().saveTitheAmount(titheAmount) }
    }

    @Published var stepsBenchmark: Int {
        didSet { OnboardingStore().saveStepsBenchmark(stepsBenchmark) }
    }

    @Published var caloriesBenchmark: Int {
        didSet { OnboardingStore().saveCaloriesBenchmark(caloriesBenchmark) }
    }

    /// Optional secondary fitness goal (active minutes), set alongside steps on
    /// Screen11. Persisted so the config is ready for the compound consequence
    /// engine; consumed for display today.
    @Published var activeMinutesBenchmark: Int {
        didSet { OnboardingStore().saveActiveMinutesBenchmark(activeMinutesBenchmark) }
    }

    @Published var activeMinutesEnabled: Bool {
        didSet { OnboardingStore().saveActiveMinutesEnabled(activeMinutesEnabled) }
    }

    @Published var destinationType: DestinationType {
        didSet { OnboardingStore().saveDestinationType(destinationType) }
    }

    @Published var linkedAccount: LinkedAccount? {
        didSet {
            let store = LinkedAccountStore()
            if let account = linkedAccount {
                store.save(account)
            } else {
                store.clear()
            }
        }
    }

    /// The user's savings or investment account (destination for tithe credits).
    /// Separate from linkedAccount (source/checking) — both are needed for the savings redirect flow.
    @Published var linkedDestinationAccount: LinkedAccount? {
        didSet {
            let store = LinkedAccountStore()
            if let account = linkedDestinationAccount {
                store.save(account, role: .destination)
            } else {
                store.clear(role: .destination)
            }
        }
    }

    /// The accepted starting-schedule draft's earliest block's 24-hour
    /// start hour (Onboarding Redesign Task 11, OB-1) — set by
    /// `StartingScheduleFlowView.acceptAll()` when the member taps "Looks
    /// right", read by `Screen14_Celebration` to build the dynamic "You
    /// start reclaiming tomorrow at {hour}." line via
    /// `CopyBank.Celebration.reclaimLine(startHour24:)`. Stays `nil` when
    /// the member chooses "Start from nothing" instead — no draft was
    /// accepted, so celebration's dynamic sub line is omitted rather than
    /// showing a fabricated time.
    ///
    /// Deliberately NOT persisted through `OnboardingStore` — this is a
    /// same-session handoff to the very next screen, not durable state; it
    /// has no reader after onboarding completes (celebration never shows
    /// again).
    @Published var startingScheduleEarliestHour: Int? = nil

    @Published var selectedCharity: Charity? {
        didSet {
            if let charity = selectedCharity {
                DonationStore().saveSelectedCharity(charity)
            } else {
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
            }
        }
    }

    // MARK: - Init

    init() {
        // Migrate legacy UserDefaults.standard data to App Group on first launch.
        // Must run BEFORE restoring properties.
        OnboardingState.migrateLegacyDataIfNeeded()

        let onboardingStore = OnboardingStore()
        let linkedAccountStore = LinkedAccountStore()

        // Restore from App Group
        self.isOnboardingComplete = onboardingStore.loadIsOnboardingComplete()
        self.selectedMethod = onboardingStore.loadSelectedMethod()
        self.titheAmount = onboardingStore.loadTitheAmount() ?? TitheAmountPolicy.floor
        self.stepsBenchmark = onboardingStore.loadStepsBenchmark() ?? FitnessGoalPolicy.stepsFloor
        self.caloriesBenchmark = onboardingStore.loadCaloriesBenchmark() ?? 200
        self.activeMinutesBenchmark = onboardingStore.loadActiveMinutesBenchmark() ?? FitnessGoalPolicy.minutesFloor
        self.activeMinutesEnabled = onboardingStore.loadActiveMinutesEnabled()
        self.destinationType = onboardingStore.loadDestinationType() ?? .savings

        // selectedCharity from App Group via DonationStore
        self.selectedCharity = DonationStore().loadSelectedCharity()

        // linkedAccount (source/checking) from Keychain via LinkedAccountStore
        self.linkedAccount = linkedAccountStore.load()

        // linkedDestinationAccount (savings/investment) from Keychain via LinkedAccountStore
        self.linkedDestinationAccount = linkedAccountStore.loadDestination()

        // declaredIntents from App Group
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.declaredIntents),
           let intents = try? JSONDecoder().decode([String].self, from: data) {
            self.declaredIntents = intents
        }

        // FD-124(e), 2026-09-20. A relaunch before sign-in used to return the member to the cold
        // open — twenty screens back — while their path pick survived. The resume point is DERIVED
        // from that stored pick, never from a stored screen index: flow order lives in
        // `nextScreen(after:)`, not in `rawValue` (see the note above `nextScreen`), so a persisted
        // position could dangle across any re-sequencing. `.redirect` is the first screen that is
        // about the member rather than about the premise, and it preselects the stored path itself
        // (`RedesignOnboardingContainerView.swift:70`). The audit's own answers re-hydrate
        // separately (`RedesignAuditFlowModel.swift:38-46`), so nothing is re-asked.
        if self.selectedMethod != nil {
            self.currentScreen = .redirect
        }

        #if DEBUG
        applyDebugStartOverridesIfNeeded()
        OnboardingSeed.apply(to: self, arguments: ProcessInfo.processInfo.arguments)
        SessionSeed.applyOnboarding(to: self, arguments: ProcessInfo.processInfo.arguments)   // plan 5, ruling L12
        #endif
    }

    #if DEBUG
    /// Verification-only: jump to a screen (and optionally preselect a path) via
    /// simctl launch env — e.g.
    /// `SIMCTL_CHILD_TITHE_START_SCREEN=6 SIMCTL_CHILD_TITHE_START_METHOD=future`.
    /// Enables focus-independent framebuffer capture of any screen during the UI 2.0
    /// rebuild without tapping through. Removed by the ios-clean pass before release.
    private func applyDebugStartOverridesIfNeeded() {
        let env = ProcessInfo.processInfo.environment
        switch env["TITHE_START_METHOD"] {
        case "future":    selectedMethod = .future
        case "cause":     selectedMethod = .cause
        case "wellbeing": selectedMethod = .wellbeing
        default: break
        }
        if let s = env["TITHE_START_SCREEN"], let raw = Int(s),
           let screen = OnboardingScreen(rawValue: raw) {
            // Force onboarding mode so the jump is actually shown even when this
            // sim has already completed onboarding (otherwise the app routes to
            // the Dashboard and ignores currentScreen). DEBUG-only.
            isOnboardingComplete = false
            currentScreen = screen
        }
        // Session-phase verification: jump straight to the Dashboard so the
        // core-loop cover (set by SessionService's matching override) can render.
        if env["TITHE_SESSION_PHASE"] != nil {
            isOnboardingComplete = true
        }
        // Obligation plan Task 2: `-titheSeedObligation <node>` seeds the real records (and, for
        // the linked fulfill node, the real linked accounts) one obligation-flow node needs. A
        // launch ARGUMENT, not an environment variable — `HomeSeed`'s own `-titheSeedHome`
        // convention, not `TITHE_OBLIGATION_STATE`'s.
        if let node = ObligationSeed.node(arguments: ProcessInfo.processInfo.arguments) {
            isOnboardingComplete = true
            ObligationSeed.apply(to: self, node: node)
        }
        // Apple token revocation fix round (2026-09-30): `-titheSeedSettingsDelete` opens on
        // Settings, which sits past the onboarding gate. It seeds nothing.
        if SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil {
            isOnboardingComplete = true
        }
        // Slice 5 verification: seed ONE obligation record in the named
        // lifecycle state so each Home card can be captured without walking
        // a real session. Same convention as TITHE_START_SCREEN; DEBUG-only.
        // States: outstanding | lapsed | pending | verified | attested |
        // charity | unlinked. Records seed through the SAME store the app
        // reads — real decode path, no display fakes.
        if let seed = env["TITHE_OBLIGATION_STATE"] {
            isOnboardingComplete = true
            let store = ConsequenceStore()
            let now = Date()
            let day: TimeInterval = 86_400
            func record(triggeredAt: Date, method: TitheMethod = .future,
                        settledAt: Date? = nil, claimedAt: Date? = nil,
                        witnessedTransactionID: String? = nil,
                        attestedAt: Date? = nil) -> ConsequenceRecord {
                ConsequenceRecord(id: UUID(), triggeredAt: triggeredAt, method: method,
                                  amountOrGoal: titheAmount, goalType: nil, outcome: .owed,
                                  settledAt: settledAt, claimedAt: claimedAt,
                                  witnessedTransactionID: witnessedTransactionID,
                                  attestedAt: attestedAt)
            }
            switch seed {
            case "outstanding":
                store.append(record(triggeredAt: now.addingTimeInterval(-3_600)))
            case "lapsed":
                store.append(record(triggeredAt: now.addingTimeInterval(-8 * day),
                                    claimedAt: now.addingTimeInterval(-8 * day + 3_600)))
            case "pending":
                // Hours, not days: a seed older than witnessLaunchDate is
                // grandfathered and correctly refuses to surface.
                store.append(record(triggeredAt: now.addingTimeInterval(-7_200),
                                    claimedAt: now.addingTimeInterval(-3_600)))
            case "verified":
                store.append(record(triggeredAt: now.addingTimeInterval(-10_800),
                                    settledAt: now.addingTimeInterval(-3_600),
                                    claimedAt: now.addingTimeInterval(-7_200),
                                    witnessedTransactionID: "seed-txn"))
            case "attested":
                store.append(record(triggeredAt: now.addingTimeInterval(-10_800),
                                    settledAt: now.addingTimeInterval(-3_600),
                                    attestedAt: now.addingTimeInterval(-3_600)))
            case "charity":
                store.append(record(triggeredAt: now.addingTimeInterval(-3_600), method: .cause))
            case "unlinked":
                store.append(record(triggeredAt: now.addingTimeInterval(-3_600)))
                LinkedAccountStore().clear()
                // M8 (2026-09-30): the linked check reads the DESTINATION role now, so "unlinked"
                // clears both roles, or a destination left by an earlier seed reads linked.
                LinkedAccountStore().clear(role: .source)
                LinkedAccountStore().clear(role: .destination)
            default:
                break
            }
            // Every seed except "unlinked" wants the linked-account fact in
            // place — a wiped sim otherwise renders the link-routing card for
            // all of them. Keychain seed mirrors Screen9B's mock link.
            if seed != "unlinked" {
                let seeded = LinkedAccount(
                    institutionName: "Ally Bank", accountName: "Ally Bank Savings",
                    accountMask: "7731", accountType: "savings",
                    witnessConsentGranted: true)
                LinkedAccountStore().save(seeded)
                // M8 (2026-09-30): `hasLinkedDestination` reads the destination role, so the seed
                // saves the account there too, or every linked seed would read "not linked".
                _ = LinkedAccountStore().save(seeded, role: .destination)
            }
        }
    }
    #endif

    // MARK: - Migration

    /// Copies existing UserDefaults.standard values to App Group on first launch.
    /// A sentinel key in UserDefaults.standard prevents this from running more than once.
    static func migrateLegacyDataIfNeeded() {
        guard !UserDefaults.standard.bool(forKey: AppGroup.Keys.didMigrateToAppGroup) else { return }

        let onboardingStore = OnboardingStore()

        // Legacy bare key names used by the old OnboardingState.Keys enum
        let legacyIsOnboardingCompleteKey = "isOnboardingComplete"
        let legacySelectedMethodKey = "selectedMethod"
        let legacyTitheAmountKey = "titheAmount"
        let legacyStepsBenchmarkKey = "stepsBenchmark"
        let legacyCaloriesBenchmarkKey = "caloriesBenchmark"
        let legacySelectedCharityKey = "selectedCharity"

        // isOnboardingComplete — always has a value (defaults false); only migrate if it was explicitly set
        if UserDefaults.standard.object(forKey: legacyIsOnboardingCompleteKey) != nil {
            onboardingStore.saveIsOnboardingComplete(
                UserDefaults.standard.bool(forKey: legacyIsOnboardingCompleteKey)
            )
        }

        // selectedMethod
        if let rawMethod = UserDefaults.standard.string(forKey: legacySelectedMethodKey) {
            onboardingStore.saveSelectedMethod(TitheMethod(rawValue: rawMethod))
        }

        // titheAmount — use object() guard to avoid writing 0.0 when key is absent
        if UserDefaults.standard.object(forKey: legacyTitheAmountKey) != nil {
            onboardingStore.saveTitheAmount(UserDefaults.standard.double(forKey: legacyTitheAmountKey))
        }

        // stepsBenchmark
        if UserDefaults.standard.object(forKey: legacyStepsBenchmarkKey) != nil {
            onboardingStore.saveStepsBenchmark(UserDefaults.standard.integer(forKey: legacyStepsBenchmarkKey))
        }

        // caloriesBenchmark
        if UserDefaults.standard.object(forKey: legacyCaloriesBenchmarkKey) != nil {
            onboardingStore.saveCaloriesBenchmark(UserDefaults.standard.integer(forKey: legacyCaloriesBenchmarkKey))
        }

        // selectedCharity — stored as encoded JSON in UserDefaults.standard
        if let charityData = UserDefaults.standard.data(forKey: legacySelectedCharityKey),
           let charity = try? JSONDecoder().decode(Charity.self, from: charityData) {
            DonationStore().saveSelectedCharity(charity)
        }

        // Set sentinel to prevent re-running migration
        UserDefaults.standard.set(true, forKey: AppGroup.Keys.didMigrateToAppGroup)
    }

    // MARK: - Protected Data

    /// Called when UIApplicationProtectedDataDidBecomeAvailable fires.
    /// Re-reads all App Group values and assigns them to @Published properties.
    /// Safe to call because protected data IS available when this fires — any
    /// didSet write-back is a no-op overwrite of the same value already in the store.
    func handleProtectedDataAvailable() {
        let store = OnboardingStore()
        let linkedAccountStore = LinkedAccountStore()
        self.isOnboardingComplete = store.loadIsOnboardingComplete()
        if let method = store.loadSelectedMethod() { self.selectedMethod = method }
        self.titheAmount = store.loadTitheAmount() ?? TitheAmountPolicy.floor
        self.stepsBenchmark = store.loadStepsBenchmark() ?? FitnessGoalPolicy.stepsFloor
        self.caloriesBenchmark = store.loadCaloriesBenchmark() ?? 200
        self.activeMinutesBenchmark = store.loadActiveMinutesBenchmark() ?? FitnessGoalPolicy.minutesFloor
        self.activeMinutesEnabled = store.loadActiveMinutesEnabled()
        self.destinationType = store.loadDestinationType() ?? .savings
        self.linkedAccount = linkedAccountStore.load()
        self.linkedDestinationAccount = linkedAccountStore.loadDestination()
        self.selectedCharity = DonationStore().loadSelectedCharity()
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.declaredIntents),
           let intents = try? JSONDecoder().decode([String].self, from: data) {
            self.declaredIntents = intents
        }
    }

    // MARK: - Intent Declarations (Screen 5)

    @Published var declaredIntents: [String] = [] {
        didSet {
            if let data = try? JSONEncoder().encode(declaredIntents) {
                AppGroup.defaults.set(data, forKey: AppGroup.Keys.declaredIntents)
            }
        }
    }

    // MARK: - Navigation

    /// Progress through setup screens (rawValue-based for smooth advancement).
    /// Covers howItWorks(4) through notifications(12). Conditional screens that are
    /// skipped simply cause a proportional jump — no jarring resets. ("Reclaiming"
    /// / intent is cut from the flow, so the bar now starts at How it works.)
    var configProgress: Double {
        let first = OnboardingScreen.howItWorks.rawValue
        let last = OnboardingScreen.notifications.rawValue
        let range = Double(last - first)
        guard range > 0 else { return 0 }
        return min(max(Double(currentScreen.rawValue - first) / range, 0), 1)
    }

    func advance() {
        lastNavigationWasBack = false
        guard let next = nextScreen(after: currentScreen) else {
            isOnboardingComplete = true
            return
        }
        let from = currentScreen
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            currentScreen = next
        }
        if next != from {
            fireScreenTransition(from: from, to: next)
        }
    }

    func goBack() {
        guard let prev = previousScreen(before: currentScreen) else { return }
        lastNavigationWasBack = true
        let from = currentScreen
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            currentScreen = prev
        }
        if prev != from {
            fireScreenTransition(from: from, to: prev)
        }
    }

    func completeOnboarding() {
        ActivationMilestones.record(.onboardingCompleted)
        // Clear any stale active-session state before the Dashboard appears.
        //
        // App Group data survives across launches and re-onboarding, so a
        // `sessionScheduledEnd` left behind by an earlier run sits in the past by
        // the time onboarding finishes. The Dashboard's first `reconcile()` then
        // treats it as a session that ran to completion: it records a FocusSession,
        // fires the completion notification (sound and all), and presents
        // "Complete." to a member who has never started a session. Nobody finishing
        // onboarding has a session in flight, so clearing here is unambiguously safe.
        //
        // BELT, not the fix. `reconcile()` fires from `TitheApp`'s `.onAppear` and
        // from every scenePhase `.active` regardless of onboarding state, so it has
        // already run — repeatedly — by the time this line is reached. The fix is
        // the pre-onboarding gate at the top of `reconcile()`; this stays because
        // clearing at the line-crossing costs nothing and keeps the invariant true
        // for any future caller that reaches the Dashboard without a reconcile.
        SessionService.purgeStaleSessionState(reason: "onboarding just completed")
        withAnimation(TitheAnimation.motion(.easeInOut(duration: 0.5), reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            isOnboardingComplete = true
        }
    }

    /// Skips the algorithm audit and advances to the next step — the
    /// Threshold (sign-in), per D14. Must stay in lockstep with
    /// `nextScreen(after: .algorithmAudit)`: the audit's Continue and its
    /// Skip land on the same screen.
    func skipAlgorithmAudit() {
        lastNavigationWasBack = false
        let from = currentScreen
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            currentScreen = .signIn
        }
        if from != .signIn {
            fireScreenTransition(from: from, to: .signIn)
        }
    }

    /// Resets all onboarding state to defaults for account deletion.
    /// Each property's didSet persists the cleared value to App Group automatically.
    func reset() {
        currentScreen = .manifesto   // D15: the cold open
        lastNavigationWasBack = false   // the opening re-enters at beat 1, not 5 (review row 6)
        selectedMethod = nil
        titheAmount = TitheAmountPolicy.floor
        stepsBenchmark = FitnessGoalPolicy.stepsFloor
        caloriesBenchmark = 200
        activeMinutesBenchmark = FitnessGoalPolicy.minutesFloor
        activeMinutesEnabled = false
        destinationType = .savings
        linkedAccount = nil               // didSet clears LinkedAccountStore (source)
        linkedDestinationAccount = nil    // didSet clears LinkedAccountStore (destination)
        selectedCharity = nil             // didSet clears DonationStore
        isOnboardingComplete = false

        // FOUNDER RULING (2026-08-13): nothing survives account deletion.
        //
        // MUST BE LAST. The assignments above have didSet observers that write
        // back to the store; sweeping before them would be partially undone,
        // and it would look correct in review.
        //
        // No list of keys, deliberately — a hand-maintained inventory drifted
        // and left session history standing while the deletion dialog named it
        // (task #42). This reads the live suite instead, so keys nobody
        // remembered and runtime-constructed schedule keys go too.
        AppGroupPurge.everything()
    }

    // MARK: - Conditional Routing
    //
    // THE SEQUENCE TABLE (founder ruling D14, 2026-08-13 — the flow board's
    // 01→05 order: Splash → Threshold → Manifesto → Permissions → setup).
    // This comment is the document of record for the whole flow; the two
    // functions below implement it. rawValues are FROZEN — order lives HERE,
    // never in renumbering.
    //
    // CORRECTED 2026-10-09 (register §T addenda 67, 69; the table below is the older record and is
    // kept for history, it was already stale before this date: it still places the manifesto after
    // sign-in). The flow today, forward:
    //
    //   manifesto (the opening, 01–05) → howItWorks → redirect → pathConcrete → theDeal
    //     → algorithmAudit → signIn → familyControls → appSelection → [method setup] → paywall
    //     → startingSchedule → celebration → complete
    //
    // thesis, problem and tagline are cut (addendum 67): their cases stay, orphaned via routing.
    // Back: howItWorks → manifesto (re-entered at beat 5); manifesto → nil (the entry).
    //
    // Forward, all three method paths (selectedMethod is set on .redirect,
    // which is why the permissions sequence — whose Health step gates on
    // .wellbeing — can run after it):
    //
    //   thesis → problem → tagline → howItWorks → redirect → pathConcrete
    //     → theDeal → algorithmAudit → signIn → manifesto → familyControls
    //     (permissions sequence) → appSelection → [method setup] → paywall
    //     → startingSchedule → celebration → complete
    //
    //   [method setup] by path:
    //     future    (Your Future):     amount → linkAccounts
    //     wellbeing (Your Wellbeing):  fitnessConfig
    //     cause     (A Worthy Cause):  amount → charityPicker
    //
    // Back, from each screen (nil = no back):
    //   thesis            → nil (entry; showsBackButton is false anyway)
    //   problem           → thesis            (default rawValue−1)
    //   tagline           → problem           (default)
    //   howItWorks        → tagline           (explicit — skips the cut .intent)
    //   redirect          → howItWorks        (default)
    //   pathConcrete      → redirect          (default)
    //   theDeal           → pathConcrete      (default)
    //   algorithmAudit    → (self-managed; showsBackButton false)
    //   signIn            → theDeal           (explicit — skips back over the
    //                                          audit, which manages its own
    //                                          internal navigation; the old
    //                                          .familyControls rationale)
    //   manifesto         → signIn            (explicit — D14 un-orphan;
    //                                          DEFENSIVE-ONLY: the surface
    //                                          is a one-way gate, no UI
    //                                          walks this edge)
    //   familyControls    → manifesto         (explicit — supersedes the
    //                                          pre-D14 .theDeal mapping)
    //   appSelection      → familyControls    (explicit — I3: opens the
    //                                          sequence's DONE checklist)
    //   amount            → appSelection      (explicit — default −1 would
    //                                          land on signIn, no longer its
    //                                          predecessor)
    //   fitnessConfig     → appSelection      (explicit — was signIn)
    //   linkAccounts      → amount            (explicit — skips dead KYC)
    //   charityPicker     → amount            (explicit)
    //   paywall           → linkAccounts | fitnessConfig | charityPicker
    //                                          (mirrors the forward branch)
    //   startingSchedule  → (showsBackButton false — no re-entry, duplicate
    //                                          schedules)
    //   celebration       → paywall           (explicit — skips the schedule)
    //
    // Dead branches (orphaned via routing, cases retained under the
    // frozen-rawValue rule; each maps a stray entry somewhere sane):
    //   intent → cut (P7); kycCollection → amount; healthKitPriming and
    //   notifications → superseded by the permissions sequence (2026-08-12).
    //
    // LATENT EDGE, for completeness: advance() from .celebration falls to
    // the default arm (rawValue+1 = 21, .charityPicker — a frozen-rawValue
    // accident of the tail append). Unreachable today: the celebration
    // surface exits via completeOnboarding(), never advance(). If a caller
    // ever advances from .celebration, this is where it would land.
    //
    // Judgment, documented per the D14 lane brief: every screen between
    // .thesis and the audit stays BEFORE sign-in. The board draws Splash →
    // Threshold directly, but its Splash is the BOOT overlay (not a flow
    // screen) and it does not enumerate the welcome chain at all; Screen1_
    // Thesis is the R9 welcome-slot surface and stays the entry. The one
    // hard constraint is that .redirect precede .familyControls (the Health
    // gate above); the welcome screens hold their existing relative order —
    // re-ordering only, deletions are founder calls. Sign-in therefore
    // slots into exactly the position permissions vacated: after the audit.
    //
    // currentScreen is IN-MEMORY ONLY (no OnboardingStore persistence, no
    // didSet write-back — re-verified for D14): no persisted SCREEN position
    // can dangle across this re-sequencing.
    //
    // CORRECTED 2026-09-20 (FD-124(e)): this used to read "a relaunch
    // mid-onboarding restarts at .thesis" — two things made that stale. D15
    // moved the cold open to .manifesto (`:178`), not .thesis. And a relaunch
    // before sign-in with a path already picked no longer restarts at the
    // cold open at all: `init()` derives `currentScreen = .redirect` from the
    // stored `selectedMethod` (see the comment there). A relaunch with NO
    // path picked, or a relaunch AFTER sign-in, still opens on `.manifesto` —
    // carried, not settled: a member past sign-in resumes at the path screen
    // rather than exactly where they left off.

    /// Determines the next screen, skipping conditional screens that don't apply.
    private func nextScreen(after screen: OnboardingScreen) -> OnboardingScreen? {
        switch screen {
        case .tagline:
            // "Reclaiming" (intent) is CUT from the flow (P7) — skip straight to
            // How it works. The .intent case stays in the enum (rawValues frozen);
            // it's orphaned via routing, physical removal deferred to ios-clean.
            return .howItWorks
        case .algorithmAudit:
            // D14: the audit's Continue lands on the Threshold — sign-in now
            // precedes the manifesto and the permissions sequence. (Explicit
            // because the rawValue+1 default is .familyControls, the pre-D14
            // successor; skipAlgorithmAudit() mirrors this.)
            return .signIn
        case .signIn:
            // Account created (or the already-signed-in forward skip fired).
            // D15 (founder ruling 2026-08-29): the manifesto moved to the
            // cold open, so the Threshold advances straight into the
            // permissions sequence (mounted at the .familyControls slot).
            return .familyControls
        case .manifesto:
            // Her ruling (register §T addendum 67): the opening (01–05) hands off to How it works.
            // Thesis, Problem and Tagline are cut from the flow; their cases stay (rawValues
            // frozen), orphaned via routing, as `.intent` is.
            return .howItWorks
        case .appSelection:
            // Apps chosen; the permissions sequence and manifesto are behind
            // us. Branch into the path-specific setup (selectedMethod was set
            // on .redirect): savings/charity → amount, fitness → fitness
            // config. (.healthKitPriming stays ORPHANED — 2026-08-12,
            // flow-permissions lane: the Health ask lives in
            // PermissionsSequenceView at the .familyControls slot.)
            if selectedMethod == .wellbeing {
                return .fitnessConfig
            } else {
                return .amount
            }
        case .amount:
            // After amount: savings (.future) → linkAccounts (KYC deleted post-pivot;
            // member moves own money via banking-app deep link, Tithe never touches
            // funds, no money-transmitter relationship required); charity (.cause) →
            // charityPicker (added 2026-08-03, build 23 — the charity P0: no picker
            // existed anywhere, so every Release .cause member reached the consequence
            // with selectedCharity == nil and the donation silently dead-ended).
            if selectedMethod == .future {
                return .linkAccounts
            }
            return .charityPicker
        case .charityPicker:
            // .notifications ORPHANED 2026-08-12 (flow-permissions lane): the
            // Notifications ask lives in PermissionsSequenceView at the
            // .familyControls slot, so every path-specific setup now lands on
            // the paywall directly.
            return .paywall
        case .kycCollection:
            // After KYC (savings only): link the bank accounts
            return .linkAccounts
        case .linkAccounts:
            // After account linking: skip healthKit + fitness → paywall
            // (.notifications orphaned, see .charityPicker above).
            return .paywall
        case .fitnessConfig:
            // After fitness config: skip to the paywall
            // (.notifications orphaned, see .charityPicker above).
            return .paywall
        default:
            // Linear advance
            guard let next = OnboardingScreen(rawValue: screen.rawValue + 1) else { return nil }
            return next
        }
    }

    /// Determines the previous screen, skipping conditional screens that don't apply.
    private func previousScreen(before screen: OnboardingScreen) -> OnboardingScreen? {
        switch screen {
        case .thesis:
            return nil
        case .howItWorks:
            // Back from How it works returns to the opening (addendum 67), at beat 5 (the
            // container reads `lastNavigationWasBack`). Thesis, Problem and Tagline are cut.
            return .manifesto
        case .linkAccounts:
            // Going back from account linking → amount (KYC deleted post-pivot;
            // Screen 9A is no longer in the forward flow, so back-nav skips it too).
            return .amount
        case .kycCollection:
            // Dead branch — no longer reachable in forward flow. Kept so a stray
            // reference doesn't crash; still routes to amount if ever entered.
            return .amount
        case .appSelection:
            // Explicit (2026-08-13 review, I3): Back from app selection lands
            // on the permissions sequence, which detects the back entry
            // (lastNavigationWasBack) and opens its DONE state — the
            // reviewable checklist — never step 1, so no permission is
            // re-prompted. The bare rawValue-1 fallthrough happened to reach
            // the same case; it is named here so the contract is deliberate
            // rather than arithmetic, and so a future case insertion cannot
            // silently change where Back goes.
            return .familyControls
        case .signIn:
            // D14: the Threshold's chevron skips back over the algorithm
            // audit (it manages its own internal navigation and ends/skips
            // forward) — the rationale that lived at .familyControls before
            // the re-sequencing, inherited by sign-in with the position.
            // Without this, a member who skipped the audit gets dropped back
            // into it.
            return .theDeal
        case .familyControls:
            // D15: Back from the permissions sequence returns to the
            // Threshold (the manifesto now sits at the cold open, far
            // upstream). DEFENSIVE-ONLY, as before: the sequence
            // self-chromes and nothing in its UI calls goBack() here.
            return .signIn
        case .amount:
            // D14: amount's predecessor is app selection (the method branch
            // now begins there). Explicit because the rawValue−1 default is
            // .signIn, no longer adjacent — Back must not re-cross the
            // threshold. (The permissions DONE checklist is one more Back
            // away, via .appSelection's own mapping.)
            return .appSelection
        case .charityPicker:
            return .amount
        case .paywall:
            // Going back from the paywall: future → linkAccounts, fitness →
            // fitnessConfig, cause → charityPicker. Mirrors the forward flow
            // after .notifications was orphaned (2026-08-12, flow-permissions
            // lane) — without this case the rawValue-1 default would land on
            // the orphaned .notifications, whose defensive advance bounces
            // the member forward again (the sign-in Back-bounce class).
            if selectedMethod == .future {
                return .linkAccounts
            } else if selectedMethod == .wellbeing {
                return .fitnessConfig
            } else {
                return .charityPicker
            }
        case .notifications:
            // Dead branch — orphaned via routing (2026-08-12, flow-permissions
            // lane); nothing routes here forward or back. Kept so a stray
            // reference doesn't crash; mirrors the old back-map.
            if selectedMethod == .future {
                return .linkAccounts
            } else if selectedMethod == .wellbeing {
                return .fitnessConfig
            } else {
                return .charityPicker
            }
        case .fitnessConfig:
            // D14: the fitness path is appSelection → fitnessConfig
            // (.healthKitPriming orphaned); Back mirrors it. Was .signIn
            // before the re-sequencing.
            return .appSelection
        case .healthKitPriming:
            // Dead branch — orphaned via routing (2026-08-12, flow-permissions
            // lane). Kept so a stray reference doesn't crash; maps to the
            // D14 neighborhood (mirrors .fitnessConfig, its old flow peer).
            return .appSelection
        case .celebration:
            // Skip back over the starting-schedule beat so it can't be re-entered —
            // re-accepting would write duplicate schedules.
            return .paywall
        case .manifesto:
            // D15: the manifesto is the cold open — nothing precedes it.
            // Explicit nil (never the rawValue−1 default, .charityPicker,
            // a frozen-rawValue accident of the tail append).
            return nil
        default:
            guard let prev = OnboardingScreen(rawValue: screen.rawValue - 1) else { return nil }
            return prev
        }
    }
}
