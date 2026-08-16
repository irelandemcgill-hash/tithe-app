import Foundation

// MARK: - Intention

/// What the member wants their attention to build. The `statement` is theirs:
/// primary wherever an intention appears, never paraphrased, never truncated in
/// a comparison. The structured fields below exist so a later Review stage has
/// something to measure against — they do not replace the sentence (founder
/// ruling 2026-08-13, option B: free text PLUS a structured commitment).
///
/// The boundary this type holds: an intention says WHAT I want and WHEN I will
/// protect it. It does NOT hold shielded apps or the stake — those belong to
/// Terms, and a member changing either has not changed their intention.
///
/// MEMBER DATA — deletion inventory, task #42. Purged on account deletion by
/// `OnboardingState.reset()` (the live path, called from `SettingsView` right
/// after `authService.deleteAccount()`); `OnboardingStore.clear()` carries the
/// same purge for its own test suite, though it has no production caller.
struct Intention: Codable, Equatable {

    /// Why an intention cannot be committed. `nil` means every guard is
    /// satisfied. Deliberately not named for failure (§3 avoid-list).
    enum Blocker: Equatable {
        case statementEmpty
        case windowInverted
        case noDays
        case dayOutOfBand
    }

    var statement: String
    var territory: Territory
    var windowStart: Date
    var windowEnd: Date
    /// Calendar/`DateComponents.weekday` convention, 1 = Sunday … 7 = Saturday,
    /// matching `DayCoverage`, `HomeScheduleSlot.dayOfWeek`,
    /// `ScheduleBoardCalendar.weekdayName`, `TermsDraft.repeatDays`, and
    /// `ScheduleEditorView`'s day picker (`ForEach(1...7)`,
    /// `weekdaySymbols[weekday - 1]`). `Calendar.component(.weekday:)` never
    /// returns 0, so a 0-based set produces a commitment no window can ever
    /// match.
    var days: Set<Int>
    var createdAt: Date
    /// Retired intentions are kept. Seeing what you wanted three months ago is
    /// part of the self-knowledge; deleting it would make the tab amnesiac.
    var retiredAt: Date?

    var isActive: Bool { retiredAt == nil }

    /// Order matters: the first guard an intention fails is the message a
    /// disabled control shows, so earlier checks outrank later ones. Pinned by
    /// `testTheStatementRefusalOutranksTheWindowRefusal` and
    /// `testTheWindowRefusalOutranksTheDayRefusals` — nothing else in this
    /// type enforces the order, so a reorder compiles clean and changes the
    /// message silently. (`noDays` and `dayOutOfBand` are mutually exclusive —
    /// an empty set contains nothing — so their relative order is
    /// unobservable and unpinned.)
    var blocker: Blocker? {
        if statement.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .statementEmpty }
        if windowEnd <= windowStart { return .windowInverted }
        if days.isEmpty { return .noDays }
        if days.contains(where: { $0 < 1 || $0 > 7 }) { return .dayOutOfBand }
        return nil
    }
}

// MARK: - Territory

/// The suggested territories a member picks from. Suggested, not imposed — the
/// member's own `statement` is what carries meaning.
///
/// Declaration order is the single source for display order, the same rule
/// `TitheMethod.allCases` follows after this repo shipped three different
/// method orders on three consecutive screens.
///
/// Raw values are PERSISTENCE KEYS inside a member's saved intention. Renaming
/// a case orphans it silently; `testTerritoryRawValuesAreFrozenPersistenceKeys`
/// fails on a rename — the compiler will not, since nothing else references
/// these cases by name.
enum Territory: String, Codable, CaseIterable {
    case presence
    case deepWork
    case fitness
    case relationships
    /// Act-level by ruling. An earlier draft called this "Discipline — become
    /// someone who does what they said they would do"; §2.2 judges acts, never
    /// the person, and §3 bans discipline scores. A member may describe
    /// themselves however they like in `statement`; the product describes acts.
    case followThrough
    case wealth
    case creativity
    case rest
}
