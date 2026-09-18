import ManagedSettings

extension ManagedSettingsStore.Name {
    /// Named store used to scope shield application/removal to Tithe focus sessions.
    /// Using a named store prevents interference with other ManagedSettings clients on the device.
    static let titheSession = Self("tithe.focus.session")
}

// MARK: - ShieldIntervalArbitration

/// The pure arbitration rules for who may take — and who may tear down — the
/// tithe session shield store when DeviceActivity intervals fire. This file is
/// compiled into BOTH the main app and DeviceActivityMonitorExtension, so the
/// extension executes exactly the predicates the app's test suite pins (the
/// extension target itself is unreachable from TitheTests).
enum ShieldIntervalArbitration {

    /// Mirror of ScheduleService's per-schedule activity prefix.
    static let schedulePrefix = "tithe.schedule."
    /// Mirror of CalendarService.startActivityPrefix (D19 registered starts).
    static let calendarPrefix = "tithe.calendar.session."

    /// Whether a CALENDAR interval's start must defer — apply no shields, take
    /// no ownership. It defers to a running session, and (review I1) to a
    /// shield already OWNED by a schedule window: `sessionIsActive` is false
    /// during a backgrounded schedule window, so testing it alone let a synced
    /// meeting inside a schedule's hours steal `ownerActivity` at the meeting's
    /// start — and the meeting interval's end then cleared the SCHEDULE's
    /// shields hours early, with no signal to the member to reopen the app.
    ///
    /// Deliberately NOT deferred to (each a recorded judgment, not an oversight):
    ///   - a stale `tithe.focus.session` owner with no active session — that
    ///     owner is debris the audit-P1 fix already sweeps on every app-driven
    ///     session end; deferring to it would silence real starts forever;
    ///   - another CALENDAR owner (overlapping meetings, app never opened):
    ///     taking over lets the longer window's own end govern; the in-app
    ///     chokepoint owns real session continuity either way. Residual: a
    ///     shorter second meeting nested inside a longer one can end the
    ///     shield early in the extension-only world — same class as the
    ///     schedule-arm symmetric case, both outside this lane's ruling.
    static func calendarStartDefers(sessionIsActive: Bool, ownerActivity: String?) -> Bool {
        if sessionIsActive { return true }
        if let owner = ownerActivity, owner.hasPrefix(schedulePrefix) { return true }
        return false
    }

    /// Whether an interval's END may clear the store: only the activity that
    /// applied the shields may. A missing owner preserves the legacy
    /// clear-unconditionally behavior — benign for the D19 padded calendar
    /// interval (I2), whose late end arrives only after the real session's own
    /// teardown already emptied the store and removed the owner key.
    static func intervalEndClears(ownerActivity: String?, endingActivity: String) -> Bool {
        guard let owner = ownerActivity else { return true }
        return owner == endingActivity
    }

    /// Deleting or disabling a schedule lifts the shield only when THAT schedule's interval raised it
    /// (F-26: `stopMonitoring` delivers no `intervalDidEnd`, so nothing else ever would).
    ///
    /// Stricter than `intervalEndClears` in exactly one place, deliberately: a MISSING owner does
    /// not clear here. An unregister is a member editing a schedule, not an interval ending, so
    /// "nobody owns the shield" is the launch sweep's case (`ShieldOrphanPolicy`), which can also
    /// see the session phase — this predicate cannot.
    static func unregisterClears(ownerActivity: String?, unregisteringActivity: String) -> Bool {
        ownerActivity == unregisteringActivity
    }
}
