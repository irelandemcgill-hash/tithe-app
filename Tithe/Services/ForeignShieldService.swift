import Foundation
import ManagedSettings

// MARK: - ShieldStore

/// The one seam between this lane's code and `ManagedSettingsStore`.
///
/// It exists because Family Controls does not ENFORCE on a simulator: nothing above this
/// protocol can be proven by running the real store, so everything above it is exercised
/// against a double and the implementation below is kept small enough to read.
protocol ShieldStore {
    /// Whether the tithe session store is currently shielding anything.
    var shieldsUp: Bool { get }
    /// Tears the store down completely — the same call `SessionService` makes when a session ends.
    func clearAll()
}

// MARK: - ManagedShieldStore

/// The real store. VERIFIED-IN-CODE ONLY: a simulator run exercises neither branch, because
/// `ManagedSettingsStore` accepts writes there and enforces nothing.
struct ManagedShieldStore: ShieldStore {
    private var store: ManagedSettingsStore { ManagedSettingsStore(named: .titheSession) }

    var shieldsUp: Bool {
        let shield = store.shield
        if let apps = shield.applications, !apps.isEmpty { return true }
        // `ShieldSettings.ActivityCategoryPolicy` is `.none` / `.specific(_, except:)` /
        // `.all(except:)`. `default:` covers BOTH its own `.none` and a nil policy — spelling
        // `case .none` here would collide with `Optional.none` and read as "no policy set".
        switch shield.applicationCategories {
        case .all:
            return true
        case .specific(let categories, _):
            return !categories.isEmpty
        default:
            return false
        }
    }

    func clearAll() { store.clearAllSettings() }
}

// MARK: - ForeignShieldService

/// A shield that is up which no live session owns: how to read it, how to end it, and the launch
/// sweep that ends a stranded one nobody will ever come back for.
///
/// F-26. On hardware the founder's Messages app was shielded with nothing in Tithe to explain or
/// end it, and the only remedy left was deleting the app.
///
/// `@MainActor` (ruling R-SH9). The three `SessionService` paths that re-raise shields before
/// assigning the phase are synchronous on the main actor, so a main-actor sweep cannot interleave
/// with one and read a half-written state.
///
/// EVERY UNCERTAIN INPUT KEEPS. Clearing a shield a live session holds — a member with money at
/// stake and nothing blocked — is the worst state this product can enter, and it is strictly worse
/// than leaving an orphan up: the member can still end an orphan from Home, or by disabling the
/// schedule, and the sweep runs again on the next launch.
@MainActor
final class ForeignShieldService {

    /// What Home shows, and what "End now" ends. `endsAt` is nil when there is no end to name —
    /// no owner, a calendar owner (whose end is not in the App Group), or a schedule registered
    /// by a build older than the interval keys. The line is shown without a time, never withheld.
    ///
    /// RULING R-SH13 (Task 5). `kind` is the OWNER, derived here from the owner key's prefix so
    /// the view layer decides nothing: Home draws its line only for a shield Tithe can name — a
    /// weekly block or a calendar start. `.unowned` covers both an absent owner and an owner the
    /// session engine wrote (`tithe.focus.session`), and draws NOTHING: "Your schedule is on."
    /// is a claim, and for a shield no schedule raised it would be false. That shape is also
    /// exactly what `sweep` clears at the same launch or foreground, so saying nothing does not
    /// leave the member without a way out.
    struct Standing: Equatable {
        enum Kind { case schedule, calendar, unowned }
        let endsAt: Date?
        let kind: Kind
    }

    private let store: ShieldStore
    private let defaults: UserDefaults
    private let calendar: Calendar

    /// `calendar` is `.autoupdatingCurrent`, not `.current` (ruling R-SH11 a, from the Task 3
    /// review). This service is built once and lives as long as the process, while
    /// `ScheduleService.register` reads a fresh `Calendar.current` every time it writes a block's
    /// interval keys. A frozen snapshot taken at launch would disagree with those keys about what
    /// wall-clock minute it is after a time-zone change or a DST transition, and the sweep's
    /// `contains(now)` would misjudge a block in progress. Pinned by source scan in
    /// `ShieldWayOutTests` — every test here injects its own calendar, so only the source can show
    /// which default ships.
    init(store: ShieldStore = ManagedShieldStore(),
         defaults: UserDefaults = AppGroup.defaults,
         calendar: Calendar = .autoupdatingCurrent) {
        self.store = store
        self.defaults = defaults
        self.calendar = calendar
    }

    private var owner: String? { defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity) }

    /// The owning schedule's weekly block, or nil when the owner is not a schedule OR the block is
    /// not KNOWN. The owner string IS the App Group key prefix `ScheduleService.register` writes
    /// its interval under (`tithe.schedule.{uuid}` + `.weekday`), so no lookup table is needed.
    private func ownerInterval() -> ScheduleInterval? {
        guard let owner, owner.hasPrefix(AppGroup.Keys.schedulePrefix),
              let weekday = defaults.object(forKey: "\(owner).weekday") as? Int,
              let start = defaults.object(forKey: "\(owner).startMinutes") as? Int,
              let end = defaults.object(forKey: "\(owner).endMinutes") as? Int else { return nil }
        return ScheduleInterval(weekday: weekday, startMinutes: start, endMinutes: end)
    }

    /// RULING R-SH4: for a schedule owner, a MISSING interval means UNKNOWN, and unknown reads as
    /// in-interval — never false. The three keys are first written by this lane; a schedule
    /// registered by an older build has none of them, and an upgrade that swept those members'
    /// live blocks would be this change causing the exact harm it exists to repair.
    ///
    /// Only a schedule whose interval is fully known AND does not contain this moment is an orphan.
    private func ownerScheduleInInterval(now: Date) -> Bool {
        guard let owner, owner.hasPrefix(AppGroup.Keys.schedulePrefix) else { return false }
        guard let interval = ownerInterval() else { return true }
        return interval.contains(now, calendar: calendar)
    }

    /// Which of the three owners raised the shield (ruling R-SH13). The prefixes are the two the
    /// monitor extension writes; `ShieldIntervalArbitration` already owns both spellings, so this
    /// mints neither. Anything else — absent, or `tithe.focus.session` left behind by a session
    /// whose teardown did not land — is `.unowned`.
    private func ownerKind() -> Standing.Kind {
        guard let owner else { return .unowned }
        if owner.hasPrefix(AppGroup.Keys.schedulePrefix) { return .schedule }
        if owner.hasPrefix(ShieldIntervalArbitration.calendarPrefix) { return .calendar }
        return .unowned
    }

    /// Non-nil when a shield is up that no live session accounts for — the state Home explains and
    /// offers a way out of. Nil is "not my business": no shields, or the session engine owns them.
    func standing(phase: SessionPhase, now: Date) -> Standing? {
        guard store.shieldsUp,
              ShieldOrphanPolicy.mayLift(
                sessionIsActiveFlag: defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                phaseHoldsShields: ShieldOrphanPolicy.phaseHoldsShields(phase)) else { return nil }
        return Standing(endsAt: ownerInterval()?.endDate(onOrAfter: now, calendar: calendar),
                        kind: ownerKind())
    }

    /// Tears the shield down and records that it did. UNCONDITIONAL — every caller decides first
    /// (`sweep` by the policy, Home by the member's own tap), so nothing here second-guesses them.
    ///
    /// The breadcrumb is the plan's Global Constraint: the act is otherwise invisible — the member
    /// sees their apps simply open again, and without it nothing on the device says why.
    func lift(reason: String) {
        store.clearAll()
        defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
        defaults.set(false, forKey: AppGroup.Keys.blockingConfirmed)
        defaults.set("\(ISO8601DateFormatter().string(from: Date())) \(reason)",
                     forKey: AppGroup.Keys.shieldLastForeignClear)
        TitheLog.session.notice("Foreign shield lifted: \(reason)")
    }

    /// The launch and foreground sweep. Runs AFTER `SessionService.reconcile()` at both call sites
    /// in `TitheApp`: before reconcile, a relaunch mid-session presents as phase `.idle` over a
    /// live session's shield, and sweeping there is the cardinal mistake.
    ///
    /// `calendarEventInProgress` is passed `true` by both app call sites today — `CalendarService`
    /// keeps no last-scanned event set that could be read without widening its API, so a
    /// calendar-owned shield is always KEPT by the sweep and ends at its own padded interval end.
    /// A bias to keep is this plan's rule; the limitation is recorded, not hidden.
    @discardableResult
    func sweep(phase: SessionPhase, calendarEventInProgress: Bool, now: Date) -> ShieldOrphanPolicy.Verdict {
        let verdict = ShieldOrphanPolicy.verdict(
            shieldsUp: store.shieldsUp,
            phaseHoldsShields: ShieldOrphanPolicy.phaseHoldsShields(phase),
            sessionIsActiveFlag: defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
            ownerActivity: owner,
            ownerScheduleInInterval: ownerScheduleInInterval(now: now),
            calendarEventInProgress: calendarEventInProgress)
        if case .clear(let reason) = verdict { lift(reason: "sweep: \(reason)") }
        return verdict
    }
}
