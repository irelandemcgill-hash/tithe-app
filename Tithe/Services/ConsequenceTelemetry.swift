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

    enum Event: String, CaseIterable {
        case armed
        case fired
        case rearmed
        /// The member completed the errand — the obligation actually resolved.
        case settled
        /// The obligation was recorded but never fulfilled.
        case owed
    }

    /// Marker set on fire and consumed by the next session start (which then
    /// records as `.rearmed` instead of `.armed`). `tithe.`-prefixed
    /// (2026-08-29, previously bare "telemetry.lastFiredAt") so
    /// `AppGroupPurge.everything()` — which sweeps by that exact prefix —
    /// actually removes it on account deletion; see the legacy-key
    /// migration below for how the July 2026 shape carries over.
    static let lastFiredKey = "tithe.telemetry.lastFiredAt"

    // MARK: - Legacy-key migration (2026-08-29)

    /// The shapes these keys shipped with in July 2026 — no `tithe.` prefix,
    /// so `AppGroupPurge.everything()`'s prefix sweep left them behind on
    /// account deletion, violating the founder ruling "nothing survives
    /// account deletion" (2026-08-13). Frozen literals, deliberately: the
    /// legacy set can never grow, so it is spelled out rather than derived
    /// from the live key builders it no longer matches.
    private static let legacyLastFiredKey = "telemetry.lastFiredAt"

    private static func legacyLocalKey(_ event: Event, _ method: TitheMethod?) -> String {
        "telemetry.\(event.rawValue).\(methodKey(method))"
    }

    /// The frozen July 2026 method buckets — every value `methodKey` could
    /// produce when the legacy keys were live.
    private static let legacyMethodBuckets: [TitheMethod?] = [.future, .cause, .wellbeing, nil]

    /// One-time read-old/write-new/delete-old rekey under the `tithe.`
    /// prefix. Idempotent with no done-marker: deleting the legacy keys IS
    /// the done-flag, so after the first pass every check below no-ops.
    /// Called from every entry point that reads or writes these keys, AND
    /// from `AppGroupPurge.everything()` — the caller that actually makes
    /// the account-deletion guarantee structural rather than best-effort,
    /// since the lazy call sites here may never have fired by the time a
    /// member deletes their account. Counters merge additively
    /// (a count already accumulated under the new key is never clobbered),
    /// and the fired marker copies over only when no new-shape marker
    /// exists, so the armed-vs-rearmed gate sees a July build's fire
    /// exactly as if it had been recorded under the new key.
    ///
    /// Not synchronized, deliberately: every caller today is confined to
    /// `@MainActor` services (ConsequenceService, SessionService) or the
    /// purge path. If a future call site runs off the main actor, the
    /// merge-then-delete sequence needs a fence before "legacy key gone"
    /// can be trusted as one.
    static func migrateLegacyKeysIfNeeded(defaults: UserDefaults = AppGroup.defaults) {
        if let legacyFiredAt = defaults.object(forKey: legacyLastFiredKey) {
            if defaults.object(forKey: lastFiredKey) == nil {
                defaults.set(legacyFiredAt, forKey: lastFiredKey)
            }
            defaults.removeObject(forKey: legacyLastFiredKey)
        }
        for event in Event.allCases {
            for method in legacyMethodBuckets {
                let legacyKey = legacyLocalKey(event, method)
                guard defaults.object(forKey: legacyKey) != nil else { continue }
                let newKey = localKey(event, method)
                defaults.set(
                    defaults.integer(forKey: newKey) + defaults.integer(forKey: legacyKey),
                    forKey: newKey
                )
                defaults.removeObject(forKey: legacyKey)
            }
        }
    }

    // MARK: - Call-site API

    /// Session-start call site (SessionService, immediately after the
    /// priority lock admits the session). Self-contained: decides armed vs
    /// rearmed from its own marker and reads the member's method from the
    /// same App-Group key the app persists it under.
    static func recordSessionStart(defaults: UserDefaults = AppGroup.defaults) {
        migrateLegacyKeysIfNeeded(defaults: defaults)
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
        migrateLegacyKeysIfNeeded(defaults: defaults)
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

    /// `tithe.`-prefixed (2026-08-29, previously bare "telemetry.…") for the
    /// same `AppGroupPurge` reason as `lastFiredKey` above.
    static func localKey(_ event: Event, _ method: TitheMethod?) -> String {
        "tithe.telemetry.\(event.rawValue).\(methodKey(method))"
    }

    /// Flat (underscore) field name — deliberately not a nested map and not
    /// dotted, so `setData(merge:)` semantics stay unambiguous.
    static func firestoreField(_ event: Event, _ method: TitheMethod?) -> String {
        "telemetry_\(event.rawValue)_\(methodKey(method))"
    }

    /// Not a pure read: also runs the one-time legacy-key migration above,
    /// so a count persisted by the July 2026 build is visible here without
    /// requiring a write to have migrated it first.
    static func localCount(_ event: Event, method: TitheMethod?, defaults: UserDefaults = AppGroup.defaults) -> Int {
        migrateLegacyKeysIfNeeded(defaults: defaults)
        return defaults.integer(forKey: localKey(event, method))
    }

    // MARK: - Internals

    static func record(_ event: Event, method: TitheMethod?, defaults: UserDefaults = AppGroup.defaults) {
        migrateLegacyKeysIfNeeded(defaults: defaults)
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
/// - The completion dedup marker is a local App-Group `UserDefaults`
///   marker, same style as `lastFiredKey`.
/// - UPDATED by Controller ruling 4 (2026-08-29): beat reach/dwell ALSO
///   keep a local App-Group buffer now, but only for the pre-auth window —
///   see `bufferPending`/`flushPendingIfNeeded` below. This is not the
///   same kind of local mirror `ConsequenceTelemetry` keeps (which is
///   permanently authoritative and gates armed-vs-rearmed); it exists
///   solely to survive the gap between "beat reached" and "member has a
///   uid," and is cleared the moment a flush succeeds.
enum OnboardingFunnelTelemetry {

    /// Coarse dwell cap, in seconds (30 minutes). A member who backgrounds
    /// the app mid-onboarding — or leaves it open overnight — must not
    /// poison the funnel with an outlier "dwell" that swamps every real
    /// value in a dashboard average.
    static let dwellCapSeconds = 1_800

    /// Marker consumed at most once per member — mirrors
    /// `ConsequenceTelemetry.lastFiredKey`'s marker style. `tithe.`-prefixed
    /// (as `lastFiredKey` also is since the 2026-08-29 legacy-key rekey
    /// above) so `AppGroupPurge.everything()` — which sweeps by that exact
    /// prefix, not a maintained key list, see its own doc comment —
    /// actually removes it. Verified, not assumed: an
    /// earlier draft of this key used the same unprefixed shape as
    /// `lastFiredKey` and `AppGroupPurgeTests`-style enumeration would have
    /// silently missed it, letting the completion marker outlive account
    /// deletion.
    static let completeRecordedKey = "tithe.telemetry.onboarding.completeRecorded"

    /// Shared prefix for the pre-auth buffer (Controller ruling 4,
    /// 2026-08-29 — see `bufferPending`). Also `tithe.`-prefixed for the
    /// same `AppGroupPurge` reason as `completeRecordedKey` above.
    private static let pendingKeyPrefix = "tithe.telemetry.onboarding.pending."

    /// Shared field-name prefix for every beat's reach/dwell pair.
    private static let fieldPrefix = "telemetry_onboarding_"

    static let completeField = fieldPrefix + "complete"

    // MARK: - Test seams (Controller ruling 4, 2026-08-29)
    //
    // `Auth.auth().currentUser?.uid` and the Firestore `setData(merge:)`
    // call are not seamable through dependency injection anywhere else in
    // this file (`ConsequenceTelemetry` above never tests the outcome of
    // its own Firestore call, only that it no-ops without a signed-in
    // user). Proving "a failed flush keeps the buffer" needs to observe
    // BOTH sides of that call — whether a uid was available, and whether
    // the write actually succeeded — so both are pulled out as mutable
    // static seams here, defaulting to the real implementation. Tests
    // substitute fakes and restore the originals in `tearDown`.

    /// The uid check every call site here guards on. Defaults to the real
    /// Firebase Auth lookup.
    static var currentUserIDProvider: () -> String? = { Auth.auth().currentUser?.uid }

    /// The actual Firestore mirror write: `uid`, the fields to increment,
    /// and a completion reporting whether the write succeeded. Defaults to
    /// the real `setData(merge:)` call, logging (never surfacing) any
    /// error — callers that don't care about the outcome pass `{ _ in }`.
    static var firestoreWriter: (String, [String: Any], @escaping (Bool) -> Void) -> Void = { uid, fields, completion in
        Firestore.firestore().collection("users").document(uid).setData(fields, merge: true) { error in
            if let error {
                TitheLog.general.error("Onboarding funnel telemetry mirror failed: \(error.localizedDescription)")
            }
            completion(error == nil)
        }
    }

    /// Guards `flushPendingIfNeeded` against overlapping flushes (task
    /// review finding, post-Controller-ruling-4). The buffer is read
    /// synchronously but cleared only inside `firestoreWriter`'s async
    /// completion — without this flag, a member advancing beats faster
    /// than one round trip (slow network, offline-persistence queuing)
    /// would have a second `recordBeat` re-read the still-uncleared
    /// buffer and issue a DUPLICATE flush write before the first one's
    /// completion ever fired, double-counting exactly the pre-auth
    /// segment this fix exists to protect.
    ///
    /// Chosen over a snapshot-and-restore-on-failure approach because it
    /// is simpler to reason about and to test: the buffer's own
    /// read/write code is untouched, and the only new state is "is a
    /// flush currently outstanding," cleared in the completion on BOTH
    /// the success and failure path (only the buffer's own clear stays
    /// gated on success). Not `private`: `OnboardingFunnelTelemetryTests`
    /// resets it directly in `setUp`/`tearDown`, the same posture as
    /// `currentUserIDProvider`/`firestoreWriter` above — it is
    /// test-observable state, not part of the public call-site API.
    static var isFlushInFlight = false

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
    /// dwell already computed by that call site's own `Clock`.
    ///
    /// Controller ruling 4 (2026-08-29): the pre-sign-in beats (`.manifesto`
    /// through `.algorithmAudit`) are the exact funnel segment the plan
    /// cares about most — the audit-step stall risk — so a missing `uid`
    /// no longer drops the beat. It BUFFERS locally instead
    /// (`bufferPending`) and flushes into the same Firestore fields the
    /// instant a `uid` exists, on this or a later beat.
    static func recordBeat(to screen: OnboardingScreen, dwell: Int?, defaults: UserDefaults = AppGroup.defaults) {
        guard let uid = currentUserIDProvider() else {
            bufferPending(to: screen, dwell: dwell, defaults: defaults)
            return
        }
        flushPendingIfNeeded(uid: uid, defaults: defaults)
        var fields: [String: Any] = [reachField(screen): FieldValue.increment(Int64(1))]
        if let dwell {
            fields[dwellField(screen)] = FieldValue.increment(Int64(dwell))
        }
        // Best-effort — a lost mirror is a dashboard gap, never a
        // correctness problem, and must never surface to the member or
        // block onboarding navigation. Unlike the pre-auth buffer, a
        // failed POST-auth write is not retried: this mirrors
        // `ConsequenceTelemetry`'s existing posture for every other event,
        // and the one case this task exists to fix (losing the pre-auth
        // segment entirely) is already covered by the buffer above.
        firestoreWriter(uid, fields) { _ in }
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
    ///
    /// Also attempts a pending-buffer flush when a `uid` is available —
    /// defense in depth for an exotic path that reaches completion without
    /// ever calling `recordBeat` post-auth (e.g. a DEBUG start-screen jump
    /// straight to `.celebration`); the normal flow already flushes on the
    /// first post-auth `recordBeat`, making this a no-op in practice.
    @discardableResult
    static func recordCompleteIfNeeded(defaults: UserDefaults = AppGroup.defaults) -> Bool {
        guard !defaults.bool(forKey: completeRecordedKey) else { return false }
        defaults.set(true, forKey: completeRecordedKey)
        if let uid = currentUserIDProvider() {
            flushPendingIfNeeded(uid: uid, defaults: defaults)
            firestoreWriter(uid, [completeField: FieldValue.increment(Int64(1))]) { _ in }
        }
        return true
    }

    // MARK: - Pre-auth buffer (Controller ruling 4, 2026-08-29)

    private static func pendingReachKey(_ screen: OnboardingScreen) -> String {
        pendingKeyPrefix + "reach." + beatKey(screen)
    }

    private static func pendingDwellKey(_ screen: OnboardingScreen) -> String {
        pendingKeyPrefix + "dwell." + beatKey(screen)
    }

    /// Test-visible readers, mirroring `ConsequenceTelemetry.localCount`'s
    /// role — the buffer's only externally observable state.
    static func pendingReachCount(for screen: OnboardingScreen, defaults: UserDefaults = AppGroup.defaults) -> Int {
        defaults.integer(forKey: pendingReachKey(screen))
    }

    static func pendingDwellSeconds(for screen: OnboardingScreen, defaults: UserDefaults = AppGroup.defaults) -> Int {
        defaults.integer(forKey: pendingDwellKey(screen))
    }

    /// Accumulates a beat reached before the member has an account. Reach
    /// always accumulates; dwell only accumulates when this transition had
    /// one (mirrors the Firestore-field rule: no dwell for the very first
    /// beat this launch has observed).
    private static func bufferPending(to screen: OnboardingScreen, dwell: Int?, defaults: UserDefaults) {
        let reachKey = pendingReachKey(screen)
        defaults.set(defaults.integer(forKey: reachKey) + 1, forKey: reachKey)
        if let dwell {
            let dwellKey = pendingDwellKey(screen)
            defaults.set(defaults.integer(forKey: dwellKey) + dwell, forKey: dwellKey)
        }
    }

    /// Every buffered beat, mapped back to its real Firestore field name
    /// and accumulated value. Iterates `OnboardingScreen.allCases` rather
    /// than scanning `UserDefaults` key-by-key (the `AppGroupPurge`
    /// approach) — the case count is small and fixed, so a direct sweep is
    /// simpler and needs no assumptions about `UserDefaults`'s key
    /// enumeration behavior.
    private static func pendingFields(defaults: UserDefaults) -> [String: Int] {
        var result: [String: Int] = [:]
        for screen in OnboardingScreen.allCases {
            let reach = pendingReachCount(for: screen, defaults: defaults)
            if reach > 0 { result[reachField(screen)] = reach }
            let dwell = pendingDwellSeconds(for: screen, defaults: defaults)
            if dwell > 0 { result[dwellField(screen)] = dwell }
        }
        return result
    }

    private static func clearPendingKeys(defaults: UserDefaults) {
        for screen in OnboardingScreen.allCases {
            defaults.removeObject(forKey: pendingReachKey(screen))
            defaults.removeObject(forKey: pendingDwellKey(screen))
        }
    }

    /// Flushes every buffered pre-auth beat into ONE Firestore write, then
    /// clears the buffer — but ONLY when that write succeeds. A failed
    /// flush leaves the buffer exactly as it was, so the next beat (or the
    /// next app launch, since the buffer lives in the App Group) retries
    /// it. No-ops instantly when nothing is buffered OR when a previous
    /// flush is still outstanding (`isFlushInFlight`) — see that
    /// property's doc comment for why the guard exists.
    private static func flushPendingIfNeeded(uid: String, defaults: UserDefaults) {
        guard !isFlushInFlight else { return }
        let pending = pendingFields(defaults: defaults)
        guard !pending.isEmpty else { return }
        isFlushInFlight = true
        let fields: [String: Any] = pending.mapValues { FieldValue.increment(Int64($0)) }
        firestoreWriter(uid, fields) { success in
            if success {
                clearPendingKeys(defaults: defaults)
            }
            // Failure: buffer stays. Best-effort, same as every other
            // write in this file — never surfaced to the member.
            isFlushInFlight = false
        }
    }
}
