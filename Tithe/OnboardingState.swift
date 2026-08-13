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
    case signIn            // deferred (UX best practice): just before the money/stake setup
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
                           // rawValue rule. ORPHANED VIA ROUTING (the .intent
                           // precedent): the board places it between sign-in and
                           // permissions, but the CURRENT flow has no such edge
                           // (permissions precede sign-in; sign-in branches into
                           // method setup), and creating one re-routes three
                           // transitions — a flow ruling this lane does not own
                           // (NEEDS_CONTEXT, options in the lane report). Reachable
                           // today only via the DEBUG start override
                           // (TITHE_START_SCREEN=22).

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

    @Published var currentScreen: OnboardingScreen = .thesis

    /// True when the most recent navigation was backward (goBack). Screens that
    /// auto-advance on appear (sign-in skips itself for authenticated users) must
    /// not fire when the user deliberately navigated back onto them — otherwise
    /// Back bounces forward and everything before that screen is unreachable.
    /// Not @Published: read imperatively in onAppear, never drives rendering.
    private(set) var lastNavigationWasBack = false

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

        #if DEBUG
        applyDebugStartOverridesIfNeeded()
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
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            currentScreen = next
        }
    }

    func goBack() {
        guard let prev = previousScreen(before: currentScreen) else { return }
        lastNavigationWasBack = true
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            currentScreen = prev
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

    /// Skips the algorithm audit and advances to the next step (Family Controls).
    func skipAlgorithmAudit() {
        lastNavigationWasBack = false
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: UIAccessibility.isReduceMotionEnabled)) {
            currentScreen = .familyControls
        }
    }

    /// Resets all onboarding state to defaults for account deletion.
    /// Each property's didSet persists the cleared value to App Group automatically.
    func reset() {
        currentScreen = .thesis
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

        // The monthly standard (R7) has no @Published mirror here — it is read
        // straight from OnboardingStore by Settings and by LedgerNarrative — so
        // it needs an explicit clear rather than a didSet write-back. Passing
        // nil removes the key, returning the member to unset.
        //
        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). This is the LIVE deletion path: SettingsView's Delete
        // Account calls `authService.deleteAccount()` then `reset()`.
        // Anything member-typed that is not listed here survives deletion.
        OnboardingStore().saveMonthlyStandardHours(nil)
    }

    // MARK: - Conditional Routing

    /// Determines the next screen, skipping conditional screens that don't apply.
    private func nextScreen(after screen: OnboardingScreen) -> OnboardingScreen? {
        switch screen {
        case .tagline:
            // "Reclaiming" (intent) is CUT from the flow (P7) — skip straight to
            // How it works. The .intent case stays in the enum (rawValues frozen);
            // it's orphaned via routing, physical removal deferred to ios-clean.
            return .howItWorks
        case .signIn:
            // Account created. Branch into the path-specific setup:
            // savings/charity → amount, fitness → fitness config.
            // (.healthKitPriming ORPHANED 2026-08-12, flow-permissions lane:
            // the Health ask lives in PermissionsSequenceView at the
            // .familyControls slot — MERGE ATTENTION: shared sequence table,
            // flow-manifesto edits this switch's neighborhood concurrently.)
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
        case .manifesto:
            // ORPHANED — nothing routes here in production (see the enum
            // case's note; wiring is NEEDS_CONTEXT — D14 re-sequencing
            // un-orphans it). Without this explicit case the default arm
            // would return rawValue+1 = nil, and advance() treats nil as
            // "flow finished" — a debug walk tapping "Set the terms" would
            // silently COMPLETE onboarding. Returning the screen itself makes
            // advance() hold in place, which is the honest orphan behavior;
            // the D14 lane replaces this line with the real successor.
            return .manifesto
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
            // Skip the cut "Reclaiming" (intent) screen on the way back.
            return .tagline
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
        case .familyControls:
            // Skip back over the algorithm audit (it manages its own internal
            // navigation and ends/skips forward) — mirroring skipAlgorithmAudit().
            // Without this, a user who skipped the audit gets dropped back into it.
            // NOTE (I3): DEFENSIVE-ONLY since the permissions sequence took
            // this slot — the sequence self-chromes and manages Back
            // internally (steps walk back to step 1, whose Back is hidden by
            // design), so nothing in its UI calls goBack() at .familyControls.
            // .theDeal is therefore backward-unreachable from any current UI;
            // the mapping stays so a stray caller lands somewhere sane.
            return .theDeal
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
            // Fitness path is appSelection → signIn → fitnessConfig
            // (.healthKitPriming orphaned); back goes to signIn.
            return .signIn
        case .healthKitPriming:
            // Dead branch — orphaned via routing (2026-08-12, flow-permissions
            // lane). Kept so a stray reference doesn't crash.
            return .signIn
        case .celebration:
            // Skip back over the starting-schedule beat so it can't be re-entered —
            // re-accepting would write duplicate schedules.
            return .paywall
        case .manifesto:
            // ORPHANED (see nextScreen) — the default arm would return
            // rawValue-1 = .charityPicker, a screen the manifesto has no flow
            // relationship with. The surface manages its own beat-level back
            // navigation; goBack() from it is a no-op until the wiring
            // ruling lands.
            return nil
        default:
            guard let prev = OnboardingScreen(rawValue: screen.rawValue - 1) else { return nil }
            return prev
        }
    }
}
