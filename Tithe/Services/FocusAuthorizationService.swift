import Foundation
import FamilyControls
import Combine
import os

// MARK: - FocusAuthorizationFailure

/// Why a Family Controls authorization request did not end in a grant, bucketed by
/// what the member can actually DO next.
///
/// `FamilyControlsError` carries eight cases (iOS 26.2 SDK). Seven of them are not
/// separately actionable by a member, and the deployment target is iOS 17.0, so
/// every case including `authenticationMethodUnavailable` (iOS 16+) is reachable
/// without an availability guard. What differs between these four buckets is the
/// NEXT STEP, which is the only distinction a surface has any use for:
///
/// - `.cancelled` — the member declined Apple's sheet. Not a fault condition.
/// - `.restricted` — a device restriction blocks it; the setting lives elsewhere.
/// - `.accountOrNetwork` — Screen Time could not complete against the Apple Account.
/// - `.generic` — everything else, including any case a future SDK adds.
///
/// Deliberately NOT a `String`: the surfaces choose their own words from `CopyBank`,
/// and raw error text is never shown to a member (`CopyBank.SignIn` precedent).
enum FocusAuthorizationFailure: Equatable {
    /// Member tapped "Don't Allow" or dismissed Apple's sheet.
    case cancelled
    /// A restriction on the device blocks Screen Time authorization.
    case restricted
    /// The request could not complete against the Apple Account or the network.
    case accountOrNetwork
    /// Any other failure, including non-`FamilyControlsError` values.
    case generic

    /// Maps a thrown error to its bucket. Pure — no state, no I/O.
    ///
    /// Anything that is not a `FamilyControlsError`, and any case a later SDK
    /// introduces, resolves to `.generic`: an unrecognized failure is never
    /// optimistically reported as something more specific than it is.
    static func bucket(for error: Error) -> FocusAuthorizationFailure {
        guard let familyControlsError = error as? FamilyControlsError else { return .generic }

        switch familyControlsError {
        case .authorizationCanceled:
            return .cancelled
        case .restricted:
            return .restricted
        case .networkError, .invalidAccountType, .authenticationMethodUnavailable:
            // All three resolve to the same member action: be signed into an
            // Apple Account and be reachable. A member cannot tell these apart
            // and neither can we usefully, so they share one honest sentence.
            return .accountOrNetwork
        case .unavailable, .invalidArgument, .authorizationConflict:
            return .generic
        @unknown default:
            return .generic
        }
    }

    /// The raw case name, for logging ONLY. Never rendered to a member.
    /// Non-`FamilyControlsError` values report their concrete type instead.
    static func diagnosticName(for error: Error) -> String {
        if let familyControlsError = error as? FamilyControlsError {
            return String(describing: familyControlsError)
        }
        return String(describing: type(of: error))
    }

    /// Stable identifier for log lines. Distinct from `diagnosticName`, which
    /// reports the SDK case; this reports the bucket the switch chose, so a
    /// Console line answers both "what fired" and "how did we classify it".
    var logName: String {
        switch self {
        case .cancelled: return "cancelled"
        case .restricted: return "restricted"
        case .accountOrNetwork: return "accountOrNetwork"
        case .generic: return "generic"
        }
    }
}

// MARK: - FocusAuthorizationPrompt

/// What the session-setup permission prompt should be saying right now.
///
/// This exists because the prompt has two states and used to be driven by one
/// `Bool`. Tapping the retry button dismisses the alert, and the old code re-set
/// that same `Bool` from the request's completion — a re-arm landing inside the
/// dismiss transition, which SwiftUI can drop. A failure that resolves in tens of
/// milliseconds without ever presenting Apple's sheet (`invalidAccountType` is the
/// plausible one) restored the original silent loop for exactly the member this
/// change exists to help.
///
/// Modelling the prompt as one optional value removes that class rather than
/// narrowing it: the view presents on identity, so explain → failed is a new
/// presentation instead of a second `true` written onto a dismissing `Bool`.
enum FocusAuthorizationPrompt: Equatable {
    /// No attempt has failed yet: state why the permission is needed.
    case explain
    /// The last attempt failed with this cause.
    case failed(FocusAuthorizationFailure)

    /// The prompt that should follow an authorization attempt.
    ///
    /// `nil` means present nothing: the grant landed and there is nothing left to
    /// say. Pure — the view supplies the two readings and renders the answer.
    static func next(
        isAuthorized: Bool,
        lastFailure: FocusAuthorizationFailure?
    ) -> FocusAuthorizationPrompt? {
        if isAuthorized { return nil }
        guard let lastFailure else { return .explain }
        return .failed(lastFailure)
    }
}

// MARK: - ScreenTimeGate (step 2, D3)

/// When Screen Time being off takes the whole screen, and when it is a state of Home.
///
/// The founder's ruling D3 (step 2 rulings, 2026-09-29, "as recommended"): "after onboarding,
/// when Screen Time is off, H1 draws on Home with the tab bar. The full-screen gate shows only
/// when access was never granted, or when it was revoked while the app was in the background
/// during a shielded hour." Pure: `TitheApp`'s re-authorization cover reads the answer, and
/// every other off-state falls through to Home, whose resolver already ranks `.shieldFailure`
/// first (`HomeView.makeInputs`, `shieldFailure: !isShieldAuthorized`).
///
/// `isMembershipRevoked` (three permission strikes, `FocusAuthorizationService.incrementStrike`)
/// is a different fact from Screen Time being off: it is membership state, and its surface is
/// the shipped `ReAuthorizationModalView` with its revoked notice. D3 does not speak to it, so it
/// keeps today's behaviour exactly: a revoked membership shows the gate whatever else is true.
enum ScreenTimeGate {
    static func showsFullScreenGate(isAuthorized: Bool,
                                    hasEverBeenAuthorized: Bool,
                                    revokedDuringShieldedSession: Bool,
                                    isMembershipRevoked: Bool) -> Bool {
        if isMembershipRevoked { return true }
        if isAuthorized { return false }
        return !hasEverBeenAuthorized || revokedDuringShieldedSession
    }
}

// MARK: - FocusAuthorizationServiceProtocol

/// Contract for authorization status tracking and strike-based membership revocation.
@MainActor
protocol FocusAuthorizationServiceProtocol: AnyObject {
    /// Check current authorization status; increments strike if revoked during active session.
    func checkAuthorization(isApproved: Bool)

    /// Increment the permission revocation strike counter. Revokes membership at 3 strikes.
    func incrementStrike()

    /// Reset strike count to 0 (called at each session start — per-session reset policy).
    /// Does NOT clear membershipRevoked.
    func resetStrikes()

    /// Whether Family Controls authorization is currently approved.
    var isAuthorized: Bool { get }

    /// Current strike count (0-3).
    var strikeCount: Int { get }

    /// Whether membership has been revoked (persists independently of strike reset).
    var isMembershipRevoked: Bool { get }

    /// Why the last `requestAuthorization()` did not end in a grant, or `nil` if
    /// the most recent request succeeded or none has been made. Surfaces read this
    /// to choose which sentence and which next step to show.
    var lastFailure: FocusAuthorizationFailure? { get }
}

// MARK: - FocusAuthorizationService

/// Tracks Family Controls authorization status and implements a 3-strike permission revocation system.
///
/// Strike policy (per-session reset):
/// - `resetStrikes()` is called at each session start, clearing the counter to 0.
/// - Each detected permission revocation during an active session increments the strike count.
/// - After 3 cumulative strikes (across any sessions), `membershipRevoked` is set to `true`.
/// - `membershipRevoked` persists independently — `resetStrikes()` does NOT clear it.
/// - `requestAuthorization()` clears `membershipRevoked` on successful re-authorization.
///
/// All state is persisted to App Group UserDefaults for cross-process visibility.
@MainActor
final class FocusAuthorizationService: ObservableObject, FocusAuthorizationServiceProtocol {

    // MARK: - Published Properties

    @Published private(set) var isAuthorized: Bool = false {
        didSet { if isAuthorized { noteApproved() } }
    }
    @Published private(set) var strikeCount: Int = 0

    /// Step 2, D3. True once access has been observed as approved on this install; persisted
    /// (`AppGroup.Keys.screenTimeEverAuthorized`) and never cleared by a later revocation.
    @Published private(set) var hasEverBeenAuthorized: Bool = false

    /// Step 2, D3. True when a foreground found access off while a shielded session was running
    /// (`recordForeground(shieldedSessionRunning:)`). Latched and persisted until access is
    /// approved again, so a later foreground or relaunch cannot quietly lower the gate to H1.
    @Published private(set) var wasRevokedDuringShieldedSession: Bool = false

    /// D3's answer for this service's state. `TitheApp`'s re-authorization cover presents on it.
    var showsFullScreenGate: Bool {
        ScreenTimeGate.showsFullScreenGate(isAuthorized: isAuthorized,
                                           hasEverBeenAuthorized: hasEverBeenAuthorized,
                                           revokedDuringShieldedSession: wasRevokedDuringShieldedSession,
                                           isMembershipRevoked: isMembershipRevoked)
    }
    @Published private(set) var isMembershipRevoked: Bool = false

    /// Why the last authorization request failed. Cleared on a successful grant.
    /// Not persisted: it describes one attempt, not a standing condition.
    @Published private(set) var lastFailure: FocusAuthorizationFailure?

    // MARK: - Private

    private let defaults: UserDefaults

    #if targetEnvironment(simulator)
    /// The simulator has no Screen Time infrastructure — `AuthorizationCenter`
    /// throws on every request, which would leave the re-authorization gate
    /// covering the app forever. Tapping a grant affordance on a simulator
    /// records a persisted grant so flows past the gate can be walked.
    /// `targetEnvironment(simulator)` code is absent from device builds.
    /// Internal (not private) so tests can seed the grant.
    static let simulatorGrantKey = "tithe.permission.simulatorGrant"
    #endif

    // MARK: - Init

    /// Creates a new service.
    /// - Parameter defaults: The UserDefaults suite to use. Defaults to `AppGroup.defaults`.
    ///   Pass a test suite for unit testing.
    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
        // Read current authorization status eagerly to avoid false-negative flash on launch
        self.isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
        loadPersistedState()
        #if targetEnvironment(simulator)
        if defaults.bool(forKey: Self.simulatorGrantKey) {
            isAuthorized = true
        }
        #endif
        #if DEBUG
        // Part 2 plan 1 Task 5 (Ruling R16): the revoked-Screen-Time seed wins over the
        // force-true bypass below — it needs `isAuthorized` to stay false (cover 1 reads it)
        // even though `TITHE_SESSION_PHASE`/`TITHE_OBLIGATION_STATE` is set at the same launch
        // to walk the other boot gates. Force false defensively in case the simulator's own
        // `AuthorizationCenter` already reports `.approved` (the eager read above would have
        // left `isAuthorized` true before this block ever runs).
        if OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ProcessInfo.processInfo.arguments) {
            isAuthorized = false
        } else if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] != nil
            || ProcessInfo.processInfo.environment["TITHE_OBLIGATION_STATE"] != nil
            || ObligationSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil
            || SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil {
            // Session-screen verification: a fresh sim has no Family Controls grant,
            // which would present the unauthorized gate cover over the session covers.
            // Force-authorize when driving a debug session phase — or a seeded
            // obligation state (Slice 5), or (obligation plan Task 2) a seeded
            // `-titheSeedObligation` node: the shield gate is rank 1 and would cover every
            // obligation card being captured. Removed by ios-clean.
            isAuthorized = true
            isMembershipRevoked = false
        }
        #endif
        // Observers do not run for assignments made in the type's own init, so a grant read
        // above is recorded here (an existing member who already granted access is marked on
        // their first launch of this build).
        if isAuthorized { noteApproved() }
        // Fix round 1 (review item 3): a relaunch after the member left mid-session with access on
        // and came back with it off must not draw one frame of H1 before `recordForeground` runs
        // in `.onAppear`. The background notes alone already decide that case, so it is settled
        // here, before the first frame. The notes are not consumed: `recordForeground` does that.
        if Self.revocationLatches(isAuthorizedNow: isAuthorized,
                                  wasAuthorizedWhenBackgrounded: defaults.bool(forKey: AppGroup.Keys.screenTimeAuthorizedAtBackground),
                                  shieldedSessionRunningNow: false,
                                  shieldedSessionRunningWhenBackgrounded: defaults.bool(forKey: AppGroup.Keys.screenTimeBackgroundedMidSession)) {
            latchRevokedDuringShieldedSession()
        }
    }

    /// Step 2, D3. Called by `TitheApp` as the app goes to the background, with whether a
    /// shielded session is running (`SessionPhase.isRunningFocusSession`). Records that, and
    /// whether access is on right now, so the next foreground can tell a revocation made WHILE
    /// AWAY from one that was already in place when the member left. Persisted, because the
    /// process may be ended while away; read and consumed by the next `recordForeground`.
    func noteBackground(shieldedSessionRunning: Bool) {
        defaults.set(shieldedSessionRunning, forKey: AppGroup.Keys.screenTimeBackgroundedMidSession)
        defaults.set(isAuthorized, forKey: AppGroup.Keys.screenTimeAuthorizedAtBackground)
    }

    /// Step 2, D3. Called by `TitheApp` at every foreground and at cold launch, after
    /// `checkAuthorization()` and after schedule adoption, with whether a shielded session is
    /// running now. The gate latches only when access was ON when the member last left, is OFF
    /// now, and a shielded session was running then or is running now (`revocationLatches`).
    /// Access that was already off when the member left stays H1, even if a scheduled block was
    /// adopted on return. Latches only; clearing is `noteApproved()`'s, on the next grant. Both
    /// background notes are consumed here either way.
    ///
    /// KNOWN OVER-APPROXIMATION (fails toward the gate, review item 2): a member who left
    /// mid-session with access on, whose session then ended while away, and who turned access
    /// off only after the hour, is still latched on return. The notes record the state at leaving,
    /// not the moment of revocation, which the app cannot observe while away.
    func recordForeground(shieldedSessionRunning: Bool) {
        let wasRunningWhenBackgrounded = defaults.bool(forKey: AppGroup.Keys.screenTimeBackgroundedMidSession)
        let wasAuthorizedWhenBackgrounded = defaults.bool(forKey: AppGroup.Keys.screenTimeAuthorizedAtBackground)
        defaults.removeObject(forKey: AppGroup.Keys.screenTimeBackgroundedMidSession)
        defaults.removeObject(forKey: AppGroup.Keys.screenTimeAuthorizedAtBackground)
        if Self.revocationLatches(isAuthorizedNow: isAuthorized,
                                  wasAuthorizedWhenBackgrounded: wasAuthorizedWhenBackgrounded,
                                  shieldedSessionRunningNow: shieldedSessionRunning,
                                  shieldedSessionRunningWhenBackgrounded: wasRunningWhenBackgrounded) {
            latchRevokedDuringShieldedSession()
        }
    }

    /// D3's "revoked while the app was in the background during a shielded hour", as the notes
    /// can see it: on when the member left, off now, and a shielded session then or now. Pure.
    static func revocationLatches(isAuthorizedNow: Bool,
                                  wasAuthorizedWhenBackgrounded: Bool,
                                  shieldedSessionRunningNow: Bool,
                                  shieldedSessionRunningWhenBackgrounded: Bool) -> Bool {
        wasAuthorizedWhenBackgrounded && !isAuthorizedNow
            && (shieldedSessionRunningNow || shieldedSessionRunningWhenBackgrounded)
    }

    private func latchRevokedDuringShieldedSession() {
        if !wasRevokedDuringShieldedSession { wasRevokedDuringShieldedSession = true }
        defaults.set(true, forKey: AppGroup.Keys.screenTimeRevokedMidSession)
    }

    // MARK: - Public Methods

    /// Checks authorization status. If not approved and a session is active, increments strike count.
    /// - Parameter isApproved: Whether Family Controls authorization is currently approved.
    ///   In production, read from `AuthorizationCenter.shared.authorizationStatus == .approved`.
    func checkAuthorization(isApproved: Bool) {
        #if DEBUG
        // Part 2 plan 1 Task 5 (Ruling R16): checked first and returns early so the
        // session-phase/obligation branch below — which this method also runs on every
        // scenePhase == .active foreground, including the one moments after a seeded launch —
        // never re-forces `isAuthorized` true out from under the seed. Force false defensively
        // in case `isApproved` (read live from `AuthorizationCenter` by the caller) is true.
        if OnboardingSeed.isRevokedScreenTimeSeeded(arguments: ProcessInfo.processInfo.arguments) {
            isAuthorized = false
            return
        }
        // Keep the debug session-phase/obligation override from being reset
        // on scene-active.
        if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] != nil
            || ProcessInfo.processInfo.environment["TITHE_OBLIGATION_STATE"] != nil
            || ObligationSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil
            || SettingsSeed.node(arguments: ProcessInfo.processInfo.arguments) != nil {
            isAuthorized = true
            return
        }
        #endif
        #if targetEnvironment(simulator)
        // Honor the simulator grant so scene-active re-checks neither re-lock
        // the app nor fabricate strikes against a permission a simulator
        // cannot actually hold.
        if defaults.bool(forKey: Self.simulatorGrantKey) {
            isAuthorized = true
            return
        }
        #endif
        self.isAuthorized = isApproved

        guard !isApproved else { return }

        // Only increment strikes if a session is currently active
        let sessionIsActive = defaults.bool(forKey: AppGroup.Keys.sessionIsActive)
        guard sessionIsActive else { return }

        incrementStrike()
    }

    /// Increments the strike counter by 1. If the count reaches 3, sets membershipRevoked to true.
    func incrementStrike() {
        strikeCount += 1
        defaults.set(strikeCount, forKey: AppGroup.Keys.strikeCount)

        if strikeCount >= 3 {
            isMembershipRevoked = true
            defaults.set(true, forKey: AppGroup.Keys.membershipRevoked)
        }
    }

    /// Resets strike count to 0. Does NOT clear membershipRevoked.
    /// Called at each session start (per-session reset policy).
    func resetStrikes() {
        strikeCount = 0
        defaults.set(0, forKey: AppGroup.Keys.strikeCount)
    }

    /// Convenience method that reads authorization status from AuthorizationCenter and delegates
    /// to `checkAuthorization(isApproved:)`. Call from TitheApp's scenePhase handler.
    func checkAuthorization() {
        let isApproved = AuthorizationCenter.shared.authorizationStatus == .approved
        checkAuthorization(isApproved: isApproved)
    }

    /// Requests Family Controls authorization for individual (child) use.
    /// On success, sets `isAuthorized = true` and clears `membershipRevoked`.
    @MainActor
    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = true
            isMembershipRevoked = false
            lastFailure = nil
            defaults.set(false, forKey: AppGroup.Keys.membershipRevoked)
        } catch {
            #if targetEnvironment(simulator)
            // The request always throws here; treat the tap as a grant.
            defaults.set(true, forKey: Self.simulatorGrantKey)
            isAuthorized = true
            isMembershipRevoked = false
            defaults.set(false, forKey: AppGroup.Keys.membershipRevoked)
            #else
            // The error used to be discarded here, which is why a device-side
            // failure was invisible in-app AND undiagnosable afterwards: nothing
            // recorded WHICH case fired. Both go out now — the SDK case answers
            // "what happened", the bucket answers "how we classified it" — so a
            // Console capture from a device walk settles it without a repro.
            let bucket = FocusAuthorizationFailure.bucket(for: error)
            TitheLog.auth.error(
                "Family Controls authorization failed — case: \(FocusAuthorizationFailure.diagnosticName(for: error), privacy: .public), bucket: \(bucket.logName, privacy: .public)"
            )
            isAuthorized = false
            lastFailure = bucket
            #endif
        }
    }

    // MARK: - Private Methods

    /// Loads persisted strike count and membership revocation from App Group UserDefaults.
    private func loadPersistedState() {
        strikeCount = defaults.integer(forKey: AppGroup.Keys.strikeCount)
        isMembershipRevoked = defaults.bool(forKey: AppGroup.Keys.membershipRevoked)
        hasEverBeenAuthorized = defaults.bool(forKey: AppGroup.Keys.screenTimeEverAuthorized)
        wasRevokedDuringShieldedSession = defaults.bool(forKey: AppGroup.Keys.screenTimeRevokedMidSession)
    }

    /// Step 2, D3. Access is approved: record that it was granted once, and lower the
    /// mid-session latch. Each write compares against the DISK, not the in-memory value (review
    /// item 4): after `AppGroupPurge.everything()` and a re-grant in the same process, the
    /// published value is still true while the key is gone, and the grant must be written again.
    private func noteApproved() {
        if !hasEverBeenAuthorized { hasEverBeenAuthorized = true }
        if !defaults.bool(forKey: AppGroup.Keys.screenTimeEverAuthorized) {
            defaults.set(true, forKey: AppGroup.Keys.screenTimeEverAuthorized)
        }
        if wasRevokedDuringShieldedSession { wasRevokedDuringShieldedSession = false }
        if defaults.bool(forKey: AppGroup.Keys.screenTimeRevokedMidSession) {
            defaults.set(false, forKey: AppGroup.Keys.screenTimeRevokedMidSession)
        }
    }
}
