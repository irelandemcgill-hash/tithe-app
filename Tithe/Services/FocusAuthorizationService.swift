import Foundation
import FamilyControls
import Combine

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

    @Published private(set) var isAuthorized: Bool = false
    @Published private(set) var strikeCount: Int = 0
    @Published private(set) var isMembershipRevoked: Bool = false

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
        // Session-screen verification: a fresh sim has no Family Controls grant,
        // which would present the unauthorized gate cover over the session covers.
        // Force-authorize when driving a debug session phase. Removed by ios-clean.
        if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] != nil {
            isAuthorized = true
            isMembershipRevoked = false
        }
        #endif
    }

    // MARK: - Public Methods

    /// Checks authorization status. If not approved and a session is active, increments strike count.
    /// - Parameter isApproved: Whether Family Controls authorization is currently approved.
    ///   In production, read from `AuthorizationCenter.shared.authorizationStatus == .approved`.
    func checkAuthorization(isApproved: Bool) {
        #if DEBUG
        // Keep the debug session-phase override from being reset on scene-active.
        if ProcessInfo.processInfo.environment["TITHE_SESSION_PHASE"] != nil {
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
            defaults.set(false, forKey: AppGroup.Keys.membershipRevoked)
        } catch {
            #if targetEnvironment(simulator)
            // The request always throws here; treat the tap as a grant.
            defaults.set(true, forKey: Self.simulatorGrantKey)
            isAuthorized = true
            isMembershipRevoked = false
            defaults.set(false, forKey: AppGroup.Keys.membershipRevoked)
            #else
            isAuthorized = false
            #endif
        }
    }

    // MARK: - Private Methods

    /// Loads persisted strike count and membership revocation from App Group UserDefaults.
    private func loadPersistedState() {
        strikeCount = defaults.integer(forKey: AppGroup.Keys.strikeCount)
        isMembershipRevoked = defaults.bool(forKey: AppGroup.Keys.membershipRevoked)
    }
}
