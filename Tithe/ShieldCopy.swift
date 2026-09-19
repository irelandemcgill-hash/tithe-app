import Foundation

// MARK: - ShieldCopy
//
// Copy for the native OS shield overlay (`ShieldConfigExtension`, backed by
// `ManagedSettingsUI.ShieldConfiguration`) — the system-level block screen
// iOS renders when a member opens a shielded app or website OUTSIDE Tithe.
// Spec §4.9, Task 12 of the core-loop rebuild.
//
// This is a DIFFERENT surface from `CopyBank.Shield` (spec §4.4, Task 8),
// which is the in-app SwiftUI dial screen (`ActiveSessionView`) shown while
// Tithe itself is foregrounded during a session — that one has the comp's
// full fidelity (dial, path label, wordmark) because it's ordinary SwiftUI.
// This surface is constrained to whatever `ShieldConfiguration`'s fixed
// knobs expose (icon/title/subtitle/button labels/background) — see
// `ShieldConfigurationProvider`'s file-header APPROXIMATION note for the
// concrete deltas from the comp.
//
// Compiled into BOTH the Tithe app target AND the ShieldConfigExtension
// target (mirrors the 3-target shared-file pattern `AppGroup.swift` already
// establishes — see that file's own doc comment) because ManagedSettingsUI
// extensions cannot reasonably import `CopyBank.swift`: it's app-target-only
// today, 2200+ lines covering every surface in the app, and this extension
// carries a 5MB Jetsam-light budget (see `ShieldActionExtension`'s doc
// comment for that constraint on a sibling extension in the same family).
// TitheTests pins these strings via `@testable import Tithe` — the app
// target, where this file also compiles — so no extension-side test host is
// needed (`CoreLoopCopyTests`, spec §4.9 section).
enum ShieldCopy {

    // MARK: - Title (both variants)

    /// State label, not a command — "In session" mirrors
    /// `CopyBank.Shield.defaultSessionName`'s exact register so the two
    /// shield surfaces (native + in-app) read as one voice.
    static let title = "In session"

    /// P-44, FINAL 2026-09-18 (founder, verbatim: "strings approved as proposed"). The title when a
    /// shield is up that no live session owns — a scheduled block, or a calendar start the app has
    /// not adopted. Until this string existed the shield said "In session" over exactly that state
    /// (F-26: the founder's Messages app, shielded, with nothing to explain or end it).
    static let foreignTitle = "Reclaiming"

    // MARK: - Which copy a render gets (ruling R-SH12)

    /// The calendar owner prefix `DeviceActivityMonitorExtension` writes into
    /// `tithe.shield.ownerActivity` for a registered event start.
    ///
    /// A LITERAL here, unlike the schedule prefix, because this extension compiles only
    /// `AppGroup.swift`, `ShieldCopy.swift` and the provider: `CalendarService` is an app-target
    /// service (and this extension carries a 5MB Jetsam-light budget), and
    /// `ManagedSettingsStore+Tithe.swift` belongs to the monitor extension. Pinned equal to
    /// `CalendarService.startActivityPrefix` and `ShieldIntervalArbitration.calendarPrefix` in
    /// `ShieldCopyTests` — the same posture the arbitration's own mirrors already take.
    static let calendarOwnerPrefix = "tithe.calendar.session."

    /// Whether the owner of the shield being drawn is one this surface can speak for: a weekly
    /// block or a calendar start. Both are things the member can end from Tithe.
    ///
    /// An ABSENT owner is false, deliberately (ruling R-SH12). `ShieldEnforcementService.applyShields`
    /// never writes the owner key, so an app-applied shield — including the Fitness earn-back lock,
    /// which is a consequence in progress with `tithe.session.isActive` FALSE by design — has no
    /// owner at all. Telling that member to "open Tithe to end early" would describe a way out that
    /// does not exist.
    static func ownerIsForeign(_ owner: String?) -> Bool {
        guard let owner else { return false }
        return owner.hasPrefix(AppGroup.Keys.schedulePrefix) || owner.hasPrefix(calendarOwnerPrefix)
    }

    /// The one decision, so title and subtitle can never disagree about which state they are in.
    /// The live flag is read FIRST: a member can start a real session on top of a schedule's shield
    /// (the owner key is not rewritten when the app applies its own shields), and that session's
    /// clock and consequence are what the shield must describe.
    static func showsForeignCopy(isActive: Bool, ownerIsForeign: Bool) -> Bool {
        !isActive && ownerIsForeign
    }

    static func title(isActive: Bool, ownerIsForeign: Bool) -> String {
        showsForeignCopy(isActive: isActive, ownerIsForeign: ownerIsForeign) ? foreignTitle : title
    }

    /// P-48, FINAL 2026-09-19 (supersedes P-45's second sentence). When it lifts, and nothing else.
    ///
    /// P-45 ended "Open Tithe to end early." That stopped being true the day a scheduled block
    /// became a session (FD-119): opening Tithe adopts the block on the member's standing terms, so
    /// ending early costs their Tithe; with under fifteen minutes left it adopts nothing at all
    /// (`ScheduleAdoption.minimumAdoptableMinutes`). The one statement true in every case is the end.
    ///
    /// - Parameter endsAt: the owning block's end in the member's own clock, or nil when there is no
    ///   end to name (a calendar owner, or a schedule registered before the interval keys existed).
    /// - Returns: nil when there is nothing true to add; the shield then shows its title alone.
    static func foreignSubtitle(endsAt: String?) -> String? {
        endsAt.map { "Until \($0)." }
    }

    /// The member's own clock: their locale decides 12- or 24-hour, their zone decides the hour.
    /// P-45's "2:00 PM" is the template for the SENTENCE; the time inside it is whatever the
    /// formatter gives that member (a 24-hour member reads "Until 14:00.").
    static func endsAtText(_ date: Date, locale: Locale, timeZone: TimeZone) -> String {
        var style = Date.FormatStyle.dateTime.hour().minute()
        style.locale = locale
        style.timeZone = timeZone
        return date.formatted(style)
    }

    // MARK: - Subtitle — standard (non-fitness) variant

    static let standardSubtitle = "Shielded until it is back on."

    // MARK: - Subtitle — fitness variant (progress is live data, never a
    // fixed string; this pins the wording AROUND it, same pattern as
    // `CopyBank.SetTerms.fitnessConsequenceLine(unit:)`)

    /// - Parameters:
    ///   - primaryProgress: e.g. "120 / 200 calories".
    ///   - secondaryProgress: the optional compound-goal metric, e.g.
    ///     "15 / 30 minutes" — nil when the session has only one goal.
    static func fitnessSubtitle(primaryProgress: String, secondaryProgress: String?) -> String {
        if let secondaryProgress {
            return "\(primaryProgress) and \(secondaryProgress). \(standardSubtitle)"
        }
        return "\(primaryProgress). \(standardSubtitle)"
    }

    // MARK: - Subtitle — composition (fix plan A row A14, ruling A-7, 2026-09-15)

    /// The whole subtitle for one shield render, pure so its guards are testable without an
    /// extension test host (`ShieldConfigExtension` has none).
    ///
    /// The fitness variant is a claim about a session that is RUNNING, so it renders only when
    /// the session engine's own live flag says one is, the method is wellbeing, and both primary
    /// figures are actually present with a target above zero. Every other case returns
    /// `standardSubtitle`: a scheduled window with no session, a stale method key left behind by
    /// a finished wellbeing session (`SessionService` writes `tithe.session.titheMMethod` on
    /// start and never clears it on end), and absent or zeroed fitness keys — which used to
    /// compose "0 / 0 steps" for a member who had no goal at all.
    ///
    /// The title is unchanged by this: it stays `title` ("In session") because no string exists
    /// for the schedule-window case (P-25 is proposed, not final — ruling R-P).
    ///
    /// - Parameters:
    ///   - isActive: `AppGroup.Keys.sessionIsActive` as the extension read it.
    ///   - isFitness: whether the method key names the wellbeing method.
    ///   - progress: current primary figure; `nil` when the key is ABSENT — not zero. The
    ///     extension reads `object(forKey:) as? Double` precisely so the two stay apart.
    ///   - target: primary goal figure; `nil` when absent.
    ///   - unit: `unitLabel(for:)`'s display unit for the primary goal.
    ///   - secondary: the already-composed compound-goal line (`progressLine`), or `nil`.
    static func subtitle(
        isActive: Bool,
        isFitness: Bool,
        progress: Double?,
        target: Double?,
        unit: String,
        secondary: String?
    ) -> String {
        guard isActive else { return standardSubtitle }
        guard isFitness else { return standardSubtitle }
        guard let primary = progressLine(progress: progress, target: target, unit: unit) else {
            return standardSubtitle
        }
        return fitnessSubtitle(primaryProgress: primary, secondaryProgress: secondary)
    }

    /// The whole subtitle for one render, INCLUDING the choice of which state is being described
    /// (shield way out, Task 4). Added as an overload rather than folded into the composition above
    /// so the five guards that composition already carries stay exactly as they are and keep their
    /// own pins; this one answers a question that comes first.
    ///
    /// - Parameters:
    ///   - ownerIsForeign: `ownerIsForeign(_:)` over `tithe.shield.ownerActivity` as the extension
    ///     read it.
    ///   - endsAt: the owning block's end, already formatted; nil when none is known.
    static func subtitle(
        isActive: Bool,
        ownerIsForeign: Bool,
        endsAt: String?,
        isFitness: Bool,
        progress: Double?,
        target: Double?,
        unit: String,
        secondary: String?
    ) -> String? {
        if showsForeignCopy(isActive: isActive, ownerIsForeign: ownerIsForeign) {
            return foreignSubtitle(endsAt: endsAt)
        }
        return subtitle(isActive: isActive, isFitness: isFitness, progress: progress, target: target, unit: unit, secondary: secondary)
    }

    /// One "current / target unit" figure, or `nil` when the App Group cannot supply an honest
    /// one. Both keys must be present and the target above zero. Used for the primary goal and,
    /// by the provider, for the optional compound-goal metric on the same terms.
    static func progressLine(progress: Double?, target: Double?, unit: String) -> String? {
        guard let progress, let target, target > 0 else { return nil }
        return "\(Int(progress)) / \(Int(target)) \(unit)"
    }

    /// Goal-type key (as written by `SessionService` into the App Group) →
    /// display unit. Fallback "steps" covers the default/unset case.
    static func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        case "specificWorkout": return "workouts"
        default: return "steps"
        }
    }

    // MARK: - Buttons

    /// Primary button — dismisses the overlay, shields remain active
    /// (`ShieldActionExtension.handle(action:.primaryButtonPressed:)`,
    /// unchanged by this task). Matches `CopyBank.Shield.stayFocused`'s exact
    /// casing so the two shield surfaces share one button voice.
    static let primaryButtonLabel = "Stay focused"

    // No secondaryButtonLabel constant: this restyle keeps
    // `secondaryButtonLabel: nil` (see ShieldConfigurationProvider's
    // APPROXIMATION note for why).
}
