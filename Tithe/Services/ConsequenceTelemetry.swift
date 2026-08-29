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

/// Onboarding funnel telemetry — per-beat reach + dwell counters, and a
/// one-time completion counter (2026-08-29 failure-states-and-funnel plan,
/// Task 5). Extends `ConsequenceTelemetry`'s shipped pattern above rather
/// than inventing a new one: flat best-effort counter fields on the
/// member's own Firestore user doc, no PII beyond the screen name and the
/// tithe method the user doc already stores.
///
/// Design constraints, deliberately (same as `ConsequenceTelemetry`):
/// - The Firestore mirror is best-effort: a rejected write is logged and
///   dropped, never surfaced to the member, never blocks onboarding
///   navigation.
/// - Zero UI, zero behavior: purely observational. `TitheApp` is the only
///   call site, wired onto `OnboardingState.onScreenTransition` (Task 4)
///   and onto `OnboardingState.isOnboardingComplete` — both read-only from
///   this enum's point of view.
/// - Unlike `ConsequenceTelemetry`, beat reach/dwell keep no LOCAL
///   App-Group counter mirror: nothing here gates future behavior on the
///   local count the way `recordSessionStart` gates armed-vs-rearmed, so
///   there is nothing local worth duplicating. The one place a local
///   value IS authoritative — the completion dedup marker — uses the same
///   App-Group `UserDefaults` marker style as `lastFiredKey`.
enum OnboardingFunnelTelemetry {

    /// Coarse dwell cap, in seconds (30 minutes). A member who backgrounds
    /// the app mid-onboarding — or leaves it open overnight — must not
    /// poison the funnel with an outlier "dwell" that swamps every real
    /// value in a dashboard average.
    static let dwellCapSeconds = 1_800

    /// Marker consumed at most once per member — mirrors
    /// `ConsequenceTelemetry.lastFiredKey`'s marker style. Lives in the App
    /// Group, so `AppGroupPurge.everything()` (the account-deletion sweep
    /// in `OnboardingState.reset()`) clears it along with everything else:
    /// a genuinely new member after account deletion is correctly allowed
    /// to record completion again.
    static let completeRecordedKey = "telemetry.onboarding.completeRecorded"

    /// Shared field-name prefix for every beat's reach/dwell pair.
    private static let fieldPrefix = "telemetry_onboarding_"

    static let completeField = fieldPrefix + "complete"

    // MARK: - Pure seams (table-tested)

    /// Stable per-beat field-name fragment — lowercase, no spaces, derived
    /// directly from the enum case name (never from any UI copy, which can
    /// change on a whim and would silently rename a Firestore field out
    /// from under a dashboard). Canonical form: the case name exactly as
    /// Swift spells it, lowercased, with no separator inserted at
    /// camelCase boundaries — e.g. `howItWorks` -> "howitworks",
    /// `familyControls` -> "familycontrols". Every `OnboardingScreen` case
    /// name is unique by Swift's own rules, so this can never collide.
    static func beatKey(_ screen: OnboardingScreen) -> String {
        String(describing: screen).lowercased()
    }

    static func reachField(_ screen: OnboardingScreen) -> String {
        fieldPrefix + beatKey(screen)
    }

    static func dwellField(_ screen: OnboardingScreen) -> String {
        reachField(screen) + "_dwell_s"
    }

    /// Pure dwell computation: whole seconds between `previous` and `now`,
    /// capped at `dwellCapSeconds`. `nil` `previous` — the first beat this
    /// process has observed a transition for — yields `nil`: no dwell
    /// field is written for a beat with nothing to measure from. A
    /// non-positive gap (clock skew, or a caller passing timestamps out of
    /// order) yields `0` rather than a negative number, which would
    /// DECREMENT the Firestore counter via `FieldValue.increment`.
    static func dwellSeconds(now: Date, previous: Date?) -> Int? {
        guard let previous else { return nil }
        let elapsed = now.timeIntervalSince(previous)
        guard elapsed > 0 else { return 0 }
        return min(Int(elapsed), dwellCapSeconds)
    }

    /// Tiny in-memory cursor for `dwellSeconds` — the pure function above
    /// takes an explicit `previous` so it stays trivially testable; this
    /// wrapper is the one stateful call site, created once in
    /// `TitheApp.init()` and captured by the closure assigned to
    /// `OnboardingState.onScreenTransition`. A reference type (not a
    /// struct) so the SAME cursor survives every subsequent transition for
    /// the life of the closure — a struct copy would reset to "no previous
    /// transition" on every capture.
    final class Clock {
        private var lastTransitionAt: Date?

        /// Returns the dwell for THIS transition (nil for the very first
        /// one this clock has observed) and advances the cursor to `now`.
        func dwellSeconds(now: Date = Date()) -> Int? {
            let dwell = OnboardingFunnelTelemetry.dwellSeconds(now: now, previous: lastTransitionAt)
            lastTransitionAt = now
            return dwell
        }
    }

    // MARK: - Call-site API

    /// Screen-transition call site — `TitheApp` wires this directly into
    /// `OnboardingState.onScreenTransition`, passing the `to` screen and a
    /// dwell already computed by that call site's own `Clock`. Best-effort
    /// and silent when signed out (no `uid`): most beats before `.signIn`
    /// fire before the member has an account, and there is no user doc yet
    /// to mirror onto — expected, not an error.
    static func recordBeat(to screen: OnboardingScreen, dwell: Int?) {
        mirrorBeatToFirestore(screen, dwell: dwell)
    }

    /// Completion call site — `TitheApp` wires this to fire when
    /// `OnboardingState.isOnboardingComplete` flips to `true` (see that
    /// call site's comment for why THIS is the single reliable hook point
    /// rather than `onScreenTransition`). Dedup via `completeRecordedKey`:
    /// at most one Firestore increment per member, ever, in a single
    /// App-Group lifetime. Returns whether this call actually recorded —
    /// callers don't need it, but it makes the dedup behavior directly
    /// assertable in tests without needing to observe the Firestore write
    /// itself.
    @discardableResult
    static func recordCompleteIfNeeded(defaults: UserDefaults = AppGroup.defaults) -> Bool {
        guard !defaults.bool(forKey: completeRecordedKey) else { return false }
        defaults.set(true, forKey: completeRecordedKey)
        mirrorCompleteToFirestore()
        return true
    }

    // MARK: - Internals

    private static func mirrorBeatToFirestore(_ screen: OnboardingScreen, dwell: Int?) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        var fields: [String: Any] = [reachField(screen): FieldValue.increment(Int64(1))]
        if let dwell {
            fields[dwellField(screen)] = FieldValue.increment(Int64(dwell))
        }
        // Best-effort — a lost mirror is a dashboard gap, never a
        // correctness problem, and must never surface to the member or
        // block onboarding navigation.
        Firestore.firestore().collection("users").document(uid).setData(fields, merge: true) { error in
            if let error {
                TitheLog.general.error("Onboarding funnel telemetry beat mirror failed: \(error.localizedDescription)")
            }
        }
    }

    private static func mirrorCompleteToFirestore() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        Firestore.firestore().collection("users").document(uid).setData(
            [completeField: FieldValue.increment(Int64(1))],
            merge: true
        ) { error in
            if let error {
                TitheLog.general.error("Onboarding funnel telemetry complete mirror failed: \(error.localizedDescription)")
            }
        }
    }
}
