import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Consequence-engagement telemetry — armed / fired / re-armed counters by
/// consequence method (2026-07-07 proposal, founder-approved; see
/// .planning/PROPOSAL-consequence-telemetry.md).
///
/// The research seam behind the consequence engine: which stake types members
/// choose (armed), which actually execute (fired), and whether a fired
/// consequence ends engagement or deepens it (rearmed = the first session
/// started after a fire; each fire yields at most one rearmed).
///
/// Design constraints, deliberately (mirrors ActivationMilestones):
/// - Counters, not events: App-Group defaults hold the authoritative local
///   counts; the Firestore mirror is best-effort, as flat
///   `telemetry_<event>_<method>` fields on the member's own user doc —
///   covered by the existing owner-only rules, no rules change.
/// - No PII beyond the method choice the user doc already stores.
/// - Zero UI, zero behavior: purely observational. The fired call site sits
///   after ConsequenceService's dedup guard and before any rail dispatch,
///   so it can never alter money behavior.
enum ConsequenceTelemetry {

    enum Event: String {
        case armed
        case fired
        case rearmed
        /// The member completed the errand — the obligation actually resolved.
        case settled
        /// The obligation was recorded but never fulfilled.
        case owed
    }

    /// Marker set on fire and consumed by the next session start (which then
    /// records as `.rearmed` instead of `.armed`).
    static let lastFiredKey = "telemetry.lastFiredAt"

    // MARK: - Call-site API

    /// Session-start call site (SessionService, immediately after the
    /// priority lock admits the session). Self-contained: decides armed vs
    /// rearmed from its own marker and reads the member's method from the
    /// same App-Group key the app persists it under.
    static func recordSessionStart(defaults: UserDefaults = AppGroup.defaults) {
        let method = storedMethod(defaults: defaults)
        if defaults.object(forKey: lastFiredKey) != nil {
            defaults.removeObject(forKey: lastFiredKey)
            record(.rearmed, method: method, defaults: defaults)
        } else {
            record(.armed, method: method, defaults: defaults)
        }
    }

    /// Fire call site (ConsequenceService.trigger, post-dedup-guard).
    static func recordFired(method: TitheMethod?, defaults: UserDefaults = AppGroup.defaults) {
        defaults.set(Date(), forKey: lastFiredKey)
        record(.fired, method: method, defaults: defaults)
    }

    /// Terminal-outcome call site. `fired` counts obligations CREATED; this counts
    /// obligations RESOLVED, and the ratio between them is the only empirical read
    /// on the question the whole Future-path decision rests on: will a member leave
    /// the app, move real money, and come back?
    ///
    /// The charity path already runs that experiment under easier conditions than
    /// self-transfer will (card checkout in a browser, no bank auth, no account
    /// navigation), so its settled/owed ratio is a live upper bound on self-transfer
    /// completion — available at launch, for free, months before any verification
    /// engine exists. Added 2026-08-06 on that reasoning; before this, telemetry
    /// recorded only that consequences fired, never whether any were fulfilled.
    ///
    /// Observational only: no UI, no behavior, no money path reads this.
    static func recordOutcome(
        settled: Bool,
        method: TitheMethod?,
        defaults: UserDefaults = AppGroup.defaults
    ) {
        record(settled ? .settled : .owed, method: method, defaults: defaults)
    }

    // MARK: - Pure seams (table-tested)

    /// Stable analytics key per method — case-derived, never the frozen
    /// persistence rawValues ("Your Future" etc.), so rawValue formatting
    /// can never leak into counter keys or Firestore field names.
    static func methodKey(_ method: TitheMethod?) -> String {
        switch method {
        case .future?: return "future"
        case .cause?: return "cause"
        case .wellbeing?: return "wellbeing"
        case nil: return "none"
        }
    }

    static func localKey(_ event: Event, _ method: TitheMethod?) -> String {
        "telemetry.\(event.rawValue).\(methodKey(method))"
    }

    /// Flat (underscore) field name — deliberately not a nested map and not
    /// dotted, so `setData(merge:)` semantics stay unambiguous.
    static func firestoreField(_ event: Event, _ method: TitheMethod?) -> String {
        "telemetry_\(event.rawValue)_\(methodKey(method))"
    }

    static func localCount(_ event: Event, method: TitheMethod?, defaults: UserDefaults = AppGroup.defaults) -> Int {
        defaults.integer(forKey: localKey(event, method))
    }

    // MARK: - Internals

    static func record(_ event: Event, method: TitheMethod?, defaults: UserDefaults = AppGroup.defaults) {
        let key = localKey(event, method)
        defaults.set(defaults.integer(forKey: key) + 1, forKey: key)
        mirrorToFirestore(event, method: method)
    }

    private static func storedMethod(defaults: UserDefaults) -> TitheMethod? {
        defaults.string(forKey: AppGroup.Keys.selectedMethod).flatMap(TitheMethod.init(rawValue:))
    }

    private static func mirrorToFirestore(_ event: Event, method: TitheMethod?) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        // Best-effort — local counters are authoritative; a lost mirror is a
        // dashboard gap, never a correctness problem.
        Firestore.firestore().collection("users").document(uid).setData(
            [firestoreField(event, method): FieldValue.increment(Int64(1))],
            merge: true
        ) { error in
            if let error {
                TitheLog.general.error("Consequence telemetry mirror failed: \(error.localizedDescription)")
            }
        }
    }
}
