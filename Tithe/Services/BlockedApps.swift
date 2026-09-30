import FamilyControls
import Foundation

// MARK: - BlockedApps

/// The persisted-selection seam shared by `WatchSessionBridge.canStartRemotely`
/// and `TitheApp.onStartRequest` — the two places on the phone that decide
/// whether the WATCH may start a session.
///
/// Three consecutive audit findings at this seam were exactly this kind of
/// drift: saved app NAMES vs real tokens (P0-1), bytes PRESENT vs DECODES (the
/// fix that reopened it in miniature), and DECODES vs has-something-to-shield
/// (an empty selection decodes cleanly but blocks nothing). `hasSomethingToShield`
/// and `persistedSelection` below are the one place `canStartRemotely` and
/// `onStartRequest` both answer "is there something to shield?" from — closing
/// THAT specific disagreement.
///
/// This is not the whole seam, and does not make every disagreement here
/// impossible:
/// - `onStartRequest` also refuses when `loadOutcome == .ephemeral` (store
///   unavailable) — a launch-scoped local this accessor has no way to see.
///   Deliberate; see `WatchSessionBridge.canStartRemotely`'s doc comment.
/// - `CalendarService.triggerIfAllowed` still decodes `blockedAppsData`
///   independently for the calendar-trigger path (a different entry point,
///   not this seam) — out of scope here, not migrated.
/// - The watch never calls `canStartRemotely` directly. It renders a snapshot
///   `WatchSessionBridge.sync` pushes on session-phase transitions
///   (`SessionService.phase`'s `didSet`) — NOT on every `blockedAppsData`
///   write, so a selection change alone does not repush the context. The
///   watch's Begin button can be stale relative to what this accessor would
///   compute right now; `onStartRequest`'s own read, at the moment the tap
///   actually arrives, is the real gate, not the watch's cached display.
///
/// `@MainActor`: every current reader (WatchSessionBridge, SessionService,
/// TitheApp.onStartRequest) is already MainActor-isolated, and `requiresSomethingToShield`
/// below is mutable global state — isolating it to the actor its callers already
/// run on is how this codebase resolves that (mirrors `WatchSessionBridge` itself),
/// rather than reaching for `nonisolated(unsafe)` on state nothing needs off-actor.
@MainActor
enum BlockedApps {

    /// True when a selection has at least one application or category token —
    /// i.e., something `applyShields` can actually act on. The single
    /// definition of "is there something to shield?", used by
    /// `persistedSelection` below, `SessionService.startSession`'s
    /// empty-selection guard, and `SessionSetupView.hasApps`. Previously three
    /// independent copies of the same check.
    ///
    /// `Screen8_AppSelection.appCount` (onboarding) already diverges from all
    /// three by also counting `webDomainTokens` — a known, tracked
    /// inconsistency, deliberately not folded in here. The day `applyShields`
    /// starts shielding web domains, this definition and that one both have to
    /// move, and having only two copies left instead of four is the point.
    static func hasSomethingToShield(_ selection: FamilyActivitySelection) -> Bool {
        !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty
    }

    /// How many things a selection shields: its application and category tokens, the two sets
    /// `ShieldEnforcementService.applyShields` and the DeviceActivity extension hand to
    /// `ManagedSettingsStore` (web domains are not shielded, the tracked inconsistency above).
    /// Step 3, A2 fix round, item 7: the ONE count S1 ("N apps") and S3 ("Shielded") both state,
    /// so the same selection reads the same figure on both.
    static func shieldedCount(_ selection: FamilyActivitySelection) -> Int {
        selection.applicationTokens.count + selection.categoryTokens.count
    }

    /// Whether a decoded selection may be handed to a session start.
    ///
    /// Two terms. The second is the build-28 addition and belongs to the same
    /// invariant as `SessionService.reconcile()`'s pre-onboarding gate: a member
    /// who has not finished onboarding cannot legitimately start a session.
    /// `blockedAppsData` lives in the App Group, which outlives the paths a
    /// member reads as starting over. VERIFIED routes: `OnboardingState.reset()`
    /// (Delete Account) clears the onboarding flag and leaves this key, and the
    /// DEBUG `TITHE_START_SCREEN` override does the same
    /// (`OnboardingState.swift:302`). UNVERIFIED, and asserted by the original bug
    /// report rather than confirmed here: an App Group container outliving a
    /// delete/reinstall. The term below does not depend on which one ran.
    ///
    /// Without it, a selection from a previous life lights up the watch's Begin
    /// while the phone is still showing onboarding, and `TitheApp.onStartRequest`
    /// starts a fully-consequenced session behind the onboarding screens for
    /// someone who has not agreed to a stake.
    ///
    /// NOT the only gate on that harm, and not the outermost one: the calendar
    /// entry point never reads this accessor, so `SessionService.startSession`
    /// carries the same term at the chokepoint. This one keeps the WATCH's Begin
    /// button honest — a lit control that the handler then refuses is the exact
    /// disagreement this seam has produced three times.
    ///
    /// Pure, and separate from `persistedSelection`, for a reason this seam has
    /// paid for before: `FamilyActivitySelection`'s tokens are opaque Screen Time
    /// handles that cannot be synthesized in a test process (see
    /// `WatchStartSeamTests`' LIMITATION note), so the POSITIVE case —
    /// "something to shield, and therefore the onboarding term is what decides"
    /// — is reachable only through a function that takes the answer as a
    /// parameter. Gating inside `persistedSelection` alone would have been
    /// unfalsifiable in the suite.
    static func selectionIsUsable(hasSomethingToShield: Bool, onboardingComplete: Bool) -> Bool {
        onboardingComplete && hasSomethingToShield
    }

    /// The persisted selection, or nil when nothing usable is stored: no bytes,
    /// bytes that don't decode, a selection with nothing to shield, or a member
    /// who has not finished onboarding (see `selectionIsUsable`).
    ///
    /// One definition for both consumers: `WatchSessionBridge.canStartRemotely`
    /// and `TitheApp.onStartRequest`. Gating here rather than in the predicate
    /// keeps the pair from disagreeing a fourth time.
    static var persistedSelection: FamilyActivitySelection? {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else {
            return nil
        }
        guard selectionIsUsable(
            hasSomethingToShield: hasSomethingToShield(selection),
            onboardingComplete: OnboardingStore().loadIsOnboardingComplete()
        ) else {
            return nil
        }
        return selection
    }

    /// Whether starting a session requires a selection with something to shield.
    ///
    /// A runtime value, not a `#if`. The refusal it gates closes audit P0-1's third
    /// variant (consequenced session, zero apps blocked), and a compile-time branch
    /// would strip that refusal from every test binary — this suite only ever builds
    /// against the Simulator SDK, so the guard would ship unexercised. Defaults to
    /// false on simulator because FamilyActivityPicker yields no tokens there,
    /// matching SessionSetupView.canStart.
    ///
    /// TEST SEAM: the setter exists so tests can exercise the device behaviour.
    /// Never assign to this from production code.
    static var requiresSomethingToShield: Bool = defaultRequiresSomethingToShield

    static let defaultRequiresSomethingToShield: Bool = {
        #if targetEnvironment(simulator)
        return false
        #else
        return true
        #endif
    }()
}
