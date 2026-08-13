import Foundation
import SwiftData

// MARK: - LedgerNarrative

/// The Attention Ledger's narrative layer (Task 05, V1.1): a value type
/// computed on demand from session history + consequence records. NEVER
/// stored — every render recomputes from the canonical stores, so the
/// narrative can never drift from the ledger it describes.
///
/// `compute(period:sessions:records:selectedCharity:now:)` is a pure
/// function — every input is injected, including `now` — so the entire
/// narrative surface is unit-testable with fixed dates and synthetic data
/// (see LedgerViewTests). The `fetch` convenience wires the live stores.
///
/// Outcome-counting rule ("redirected" money): only records with
/// `outcome == .completed` count toward `redirectCount` and
/// `totalAmountRedirected`. That covers both fresh executed consequences
/// and `.owed` records later fulfilled through Settlement (settling flips
/// outcome to `.completed`). `.owed`, `.pending`, and `.expired` are
/// excluded — the witness register reports money that actually moved,
/// never money that might. This matches DashboardAccumulationEngine's
/// `secondaryStatValue` precedent exactly.
struct LedgerNarrative: Equatable {

    // MARK: - Period

    /// The window the narrative describes. Windows are calendar-aligned
    /// (the week/month/quarter containing `now`), not rolling.
    enum Period {
        case week
        case month
        case quarter

        /// Display label — "This week" / "This month" / "This quarter".
        var label: String {
            switch self {
            case .week:    return "This week"
            case .month:   return "This month"
            case .quarter: return "This quarter"
            }
        }

        /// The lowercase in-sentence form ("this month") used inside
        /// narrative lines.
        var sentenceWord: String {
            switch self {
            case .week:    return "this week"
            case .month:   return "this month"
            case .quarter: return "this quarter"
            }
        }

        /// The previous-window comparison form ("last month"). Still the register
        /// for narrative prose; the delta chip names its comparison instead — see
        /// `comparisonName(for:calendar:)`.
        var previousSentenceWord: String {
            switch self {
            case .week:    return "last week"
            case .month:   return "last month"
            case .quarter: return "last quarter"
            }
        }

        /// What the delta chip calls the window it is comparing against.
        ///
        /// UI spec §8.11 gives the comparison a NAME rather than a relative word:
        /// "+8h 12m from July", not "…more than last month". A named month is a
        /// fact a member can place against their own memory of it; "last month" is
        /// only checkable against the app's arithmetic.
        ///
        /// The quarter case is the same idea in the only form a quarter has:
        /// "Q2" — the spec's examples are monthly, and a quarter has no month
        /// name, but it does have a name a member can place, which is what §8.11
        /// is actually asking for. Weeks have no name at all, here or in English,
        /// so `.week` keeps the relative word: "the week of July 28" is longer
        /// than the chip and less legible than what it replaced, and inventing a
        /// naming scheme for a period the product never names is not alignment.
        func comparisonName(for previousWindow: DateInterval, calendar: Calendar) -> String {
            let month = calendar.component(.month, from: previousWindow.start)
            switch self {
            case .week:
                return previousSentenceWord
            case .month:
                guard (1...12).contains(month) else { return previousSentenceWord }
                return Self.monthNames[month - 1]
            case .quarter:
                guard (1...12).contains(month) else { return previousSentenceWord }
                return "Q\((month - 1) / 3 + 1)"
            }
        }

        /// Month names as literals rather than through `calendar.monthSymbols`.
        /// Every user-facing string in this app is a hardcoded English literal;
        /// a locale-driven symbol here would be the one word in the chip that
        /// changes with the device, and it would make the copy pins below
        /// non-deterministic on any CI machine that is not en_US.
        private static let monthNames = [
            "January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December",
        ]
    }

    // MARK: - Reclaimed (lifetime, unified — spec §4.5)

    /// One accounting of reclaimed attention across every currency the member
    /// could have chosen, over their WHOLE history — not the displayed window.
    ///
    /// The three money/movement figures are kept apart on purpose. `.wellbeing`
    /// records store a fitness GOAL in `amountOrGoal` (8,000 steps, 30 minutes),
    /// so a single combined "total" would render step goals as dollars — the
    /// "$10,000 unsettled" defect, one layer up. Dollars stay dollars; movement
    /// stays in the goal's own units.
    struct Reclaimed: Equatable {

        /// One fitness metric's lifetime total, in that metric's own unit.
        ///
        /// Movement is a LIST rather than a single figure because steps,
        /// calories, minutes, and workouts have no common unit — 8,000 steps
        /// plus 30 minutes is 8,030 of nothing. A member who has only ever run
        /// one goal type (the common case) sees exactly one entry; a member who
        /// switched from steps to minutes sees both, each true.
        struct Movement: Equatable {
            let goalType: FitnessGoalType?
            let amount: Double
        }

        /// Lifetime dollars redirected to the member's own future — `.completed`
        /// `.future` records only. Money that moved, never money that might.
        let dollarsToFuture: Double
        /// Lifetime dollars redirected to causes — `.completed` `.cause` records.
        let dollarsToCauses: Double
        /// Lifetime movement delivered, one entry per fitness metric that has a
        /// nonzero total. Ordered by `movementOrder`, never by magnitude, so the
        /// line is stable between renders.
        let movement: [Movement]
        /// Lifetime seconds of focus held — every recorded session whose time was
        /// actually spent (`.completed` / `.earlyExit`), matching `focusHours`'
        /// rule so the monthly anchor and the lifetime line count the same way.
        let focusSeconds: Int

        /// Deterministic metric order: the declared `FitnessGoalType` case order,
        /// with unstamped records last.
        static let movementOrder: [FitnessGoalType?] =
            FitnessGoalType.allCases.map { Optional($0) } + [nil]

        /// The unified line's segments, in the founder-fixed three-peer order —
        /// Future, then Fitness, then Philanthropy (R3, 2026-08-09) — with the
        /// focus hours last, per §4.5's own enumeration.
        ///
        /// A zero segment is omitted rather than rendered as "$0". A member on
        /// the savings path has not given $0 to causes; they have not chosen
        /// causes, and stating a zero there invents a currency they never used.
        var segments: [String] {
            var out: [String] = []
            if dollarsToFuture > 0 {
                out.append(String(format: Copy.reclaimedFuture, formatDollars(dollarsToFuture)))
            }
            for entry in movement where entry.amount > 0 {
                out.append(movementPhrase(goalType: entry.goalType, amount: entry.amount))
            }
            if dollarsToCauses > 0 {
                out.append(String(format: Copy.reclaimedCause, formatDollars(dollarsToCauses)))
            }
            if focusSeconds > 0 {
                out.append(String(format: Copy.reclaimedFocus, formatDuration(seconds: focusSeconds)))
            }
            return out
        }

        /// True when there is nothing true to say yet. The view renders no line
        /// at all rather than a row of zeros.
        var isEmpty: Bool { segments.isEmpty }
    }

    // MARK: - Monthly Standard (UI spec §8.13, founder ruling R7)

    /// The member's own monthly bar, measured against the SAME monthly focus
    /// figure the reclaimed hero renders. Three renderables and nothing else:
    /// the figure line ("42 / 60 hours"), the progress fraction, and the
    /// remainder line ("18h remaining").
    ///
    /// This type exists at all only because a member set a standard. It is
    /// never constructed from a default, a suggestion, an average, or a
    /// placeholder — `LedgerNarrative.monthlyStandard` is nil unless a real
    /// stored member-defined value was injected, and the Home module renders
    /// nothing when it is nil. §8.13: *"Do not render a monthly standard
    /// unless the product actually stores a real member-defined standard."*
    /// The app previously shipped a 60-hour bar nobody chose; the nil case is
    /// the whole point of the rebuild, and `LedgerNarrativeTests` keeps a
    /// mutant that returns a value for a nil standard failing.
    ///
    /// Whole-hour arithmetic throughout, and deliberately so. UI spec §8.13's
    /// own worked example is 42, 60, and 18 — the remainder is the difference
    /// of the two rendered figures, so a member who subtracts them gets the
    /// number the app printed. Reclaimed seconds truncate to whole hours
    /// rather than rounding: 42h 55m reads as 42, because rounding it to 43
    /// would credit the member with time they have not yet held, which §2.3
    /// forbids in the direction that matters.
    struct MonthlyStandard: Equatable {

        /// The member's bar, whole hours, already clamped by
        /// `MonthlyStandardPolicy` on the way out of the store.
        let standardHours: Int

        /// Reclaimed hours in the same month, truncated (never rounded up).
        let reclaimedHours: Int

        /// The true fraction, computed from exact seconds and NOT capped.
        /// A member who held 78 hours against a 60-hour standard reads 1.3
        /// here. Uncapped because the over case is a fact about their month;
        /// clamping it at the source would delete the fact before any surface
        /// could decide how to say it.
        let progress: Double

        /// What a progress indicator should fill to — `progress` clamped to
        /// 0...1, because a bar cannot render past its end. The pair is
        /// deliberate: `progress` is the truth, `displayProgress` is the
        /// drawing.
        var displayProgress: Double { min(max(progress, 0), 1) }

        /// True once the member is at or past their own bar.
        var isMet: Bool { reclaimedHours >= standardHours }

        /// "42 / 60 hours" — §8.13's shape verbatim.
        let figureLine: String

        /// "18h remaining", or the met / over form. See `Copy.standardOver`
        /// for why the over case reads the way it does.
        let remainderLine: String

        /// Builds the three renderables, or nil when there is no standard.
        ///
        /// Nil in, nil out, at the ONLY entry point: there is no second
        /// initializer and no way to reach this type without passing an
        /// optional through this guard, so "the module appeared without a
        /// member-set standard" is not a state the code can express.
        static func make(standardHours: Double?, focusSeconds: Int) -> MonthlyStandard? {
            guard let standardHours else { return nil }

            // Guarded on the ROUNDED whole hours, not on the raw Double: 0.4
            // is greater than zero and rounds to a zero-hour standard, which
            // would divide by zero below and put every member permanently at
            // 100% of a bar nobody set. Zero and negative bars are REFUSED
            // (nil), never clamped up to the floor: a bar that rounds to
            // zero is no bar, and substituting the smallest legal one would
            // put a standard on Home that the member never set.
            let rounded = Int(standardHours.rounded())
            guard rounded > 0 else { return nil }

            // Clamped into `MonthlyStandardPolicy`'s band. The store already
            // clamps on save and on load; this is the belt that holds if a
            // future caller reaches `make` from somewhere else. Without it,
            // `make(standardHours: 10_000, ...)` renders "10 / 10000 hours"
            // and a remainder no member can move — the cap's own rationale,
            // recreated one layer up. The floor arm is arithmetic truth
            // (`rounded` is already >= 1 == floorHours) but stays written,
            // so the band holds as one expression if either bound moves.
            let standard = min(Int(MonthlyStandardPolicy.capHours),
                               max(Int(MonthlyStandardPolicy.floorHours), rounded))

            let reclaimed = max(0, focusSeconds) / 3_600
            let standardSeconds = Double(standard) * 3_600

            let remaining = standard - reclaimed
            let remainder: String
            if remaining > 0 {
                remainder = String(format: Copy.standardRemaining, "\(remaining)h")
            } else if remaining == 0 {
                remainder = Copy.standardMet
            } else {
                remainder = String(format: Copy.standardOver, "\(-remaining)h")
            }

            return MonthlyStandard(
                standardHours: standard,
                reclaimedHours: reclaimed,
                progress: Double(max(0, focusSeconds)) / standardSeconds,
                figureLine: String(
                    format: Copy.standardFigures,
                    "\(reclaimed)", "\(standard)",
                    standard == 1 ? Copy.standardHourNoun : Copy.standardHoursNoun
                ),
                remainderLine: remainder
            )
        }
    }

    // MARK: - Insight (UI spec §8.16, Slice B Task B4)

    /// The one Home insight — a fact about the member's pattern, computed
    /// from real session history or absent entirely. §8.16's closing rule is
    /// the type's whole design: *"If Tithe does not have enough data for a
    /// meaningful conclusion: Do not render the insight module. No
    /// placeholder is required."* A behavioral conclusion is on §2.3's
    /// never-fabricate list by name, so the bars below are inclusive floors
    /// under an honest claim, not tuning knobs: fewer than ten counted
    /// sessions is a handful, not a pattern, and a month that is not
    /// MOSTLY before noon does not have its "clearest" hours there.
    ///
    /// Only this one insight ships in Slice B; the comp's second example
    /// ("weekday sessions last 38 minutes longer") is a follow-on.
    struct Insight: Equatable {
        /// "Your attention is clearest before noon." — `CopyBank.Home`.
        let headline: String
        /// "18h 34m reclaimed before noon this month." — the computed
        /// figure inside the bank's template, never a constant.
        let detail: String

        /// The honesty bars (§8.16 "enough data for a meaningful
        /// conclusion", made concrete). Both inclusive: ten sessions and a
        /// 60% share are exactly enough, nine and 59% are exactly not.
        static let minimumSessions = 10
        static let minimumBeforeNoonShare = 0.6
    }

    // MARK: - Fields

    let periodLabel: String
    /// Hours actually spent focused in the period: `durationSeconds` summed
    /// over `.completed` and `.earlyExit` sessions (time spent is real either
    /// way; `.interrupted` is a system artifact, not attention directed).
    /// Sessions are windowed by `endedAt`.
    let focusHours: Double
    /// The SAME figure as `focusHours`, before the division — the exact integer
    /// `compute` summed.
    ///
    /// `focusHours` is lossy in both directions: `Double(seconds) / 3600` cannot
    /// represent most minute totals exactly, and any caller multiplying back
    /// then truncating to `Int` lands a second short. 3,900 seconds round-trips
    /// to 3,899, so a member who held exactly 65 minutes read "1h 4m" on the
    /// hero. Whole-minute totals are the common case, so this is not an edge.
    /// Callers that format a duration must use this; `focusHours` is for
    /// arithmetic and comparison where a fraction of a second cannot be seen.
    let focusSeconds: Int
    /// Count of consequence records in the period whose redirect actually
    /// executed (`outcome == .completed`), across all three methods.
    let redirectCount: Int
    /// Dollars that actually moved in the period — `.completed` records on
    /// the money methods (`.future` / `.cause`). Fitness records carry a
    /// goal value in `amountOrGoal`, not dollars, and are never summed here.
    let totalAmountRedirected: Double
    let charityImpactLine: String?
    let fitnessImpactLine: String?
    let savingsProjectionLine: String?

    /// The lifetime unified reclaimed figure (spec §4.5). Computed over ALL
    /// injected sessions and records — deliberately unwindowed, unlike every
    /// other field on this type.
    let reclaimed: Reclaimed

    /// Signed change in focused seconds between the displayed window and the
    /// equal-length window before it.
    ///
    /// `nil` unless BOTH windows contain at least one session that contributed
    /// focus time. A member's first month has no previous month to compare
    /// against, and a comparison against a window that holds nothing is not a
    /// delta — it is the current figure wearing a comparison's clothes, which
    /// is exactly the claim the old hero made ("+42 vs last month" off a
    /// lifetime total). No second window, no chip.
    let focusSecondsDelta: Int?

    /// The rendered delta sentence, or nil whenever `focusSecondsDelta` is nil.
    /// Sub-minute differences read as "Same as July" rather than "+0m from July".
    let focusDeltaLine: String?

    /// The member's monthly standard measured against `focusSeconds`, or nil.
    ///
    /// Nil in all three of these cases, which are one rule: the module only
    /// exists when there is a true monthly measurement to put it beside.
    ///   1. No standard was injected — the member never set one (§8.13).
    ///   2. The displayed period is not `.month` — a monthly bar held up
    ///      against a week's focus is a false comparison, and the "42 / 60"
    ///      line would be a monthly figure's shape wrapped around a weekly
    ///      one. That is the exact defect class the hero rebuild removed
    ///      (a lifetime total printed under a monthly label).
    ///   3. Both.
    let monthlyStandard: MonthlyStandard?

    /// The one Home insight (§8.16), or nil — which is the common case and
    /// the honest one. Nil whenever the month clears neither or only one of
    /// `Insight`'s two bars, whenever the period is not `.month` (the detail
    /// sentence says "this month", so any other window would be a period
    /// word that is not the period), and trivially for an empty history.
    /// The record-less page states (`.empty`/`.unreadable`) are the VIEW's
    /// gate — `HomeView.showsInsight(for:)` — because readability is a fact
    /// about the consequence store, which this pure layer never reads.
    let insight: Insight?

    // MARK: - Copy Templates
    //
    // Every user-facing string the narrative layer can produce, in one
    // place. CopyBank is owned by another workstream, so these live here
    // as documented constants. Brand rules (hard): second person, present
    // tense, declarative; no em dashes; no exclamation marks; no wellness
    // vocabulary; witness register, never celebration. Savings copy never
    // implies financial advice or investment returns (no "return",
    // "invest", "grow", "earn").

    enum Copy {

        /// Charity impact, known cause category. Placeholders:
        /// sessions phrase ("2 sessions"), cause name, period word
        /// ("this month"), dollar amount ("$10"), lowercased category
        /// ("healthcare").
        static let charityImpactKnownCategory =
            "You redirected %@ to %@ %@. That is %@ toward %@."

        /// Charity impact, unknown Every.org slug — the generic ending
        /// per the brief. Placeholders: sessions phrase, cause name,
        /// period word, dollar amount.
        static let charityImpactUnknownCategory =
            "You redirected %@ to %@ %@. That is %@ toward work that matters."

        /// Fitness impact base sentence. Placeholders: formatted delta
        /// ("750"), metric noun ("steps") or the unknown-unit fallback
        /// phrase, period word ("this month").
        static let fitnessImpact = "Your redirects added %@ %@ %@."

        /// Fitness comparison sentence, appended ONLY when the previous
        /// equal-length window has a nonzero delta baseline AND the current
        /// delta exceeds it ("more" must be literally true — the witness
        /// register never claims growth that did not happen). Placeholders:
        /// whole percent ("50"), previous-period word ("last month").
        static let fitnessComparison = " That is %@%% more than %@."

        /// Savings projection: current quarter's completed savings
        /// redirects, times four. Deliberately framed as a description of
        /// pace, not a promise — "redirects" is the verb, never "earns",
        /// "grows", or "returns". Placeholder: annual dollar estimate.
        static let savingsProjection =
            "At this pace, your attention redirects %@ to savings this year."

        /// Weekly recap sentence 1. Placeholders: duration ("3h 20m"),
        /// sessions phrase ("4 sessions").
        static let recapFocus = "You focused for %@ across %@ this week."

        /// Weekly recap sentence 2, redirects present. Placeholder:
        /// redirects phrase ("2 redirects").
        static let recapRedirects = "%@ happened."

        /// Weekly recap sentence 2, zero-redirect week.
        static let recapNoRedirects = "No redirects happened."

        /// Weekly recap sentence 3 (only when redirects happened).
        /// Placeholder: method words joined ("savings and charity").
        static let recapDestinations = "They went to %@."

        /// Weekly recap sentence 4 — the forward-facing close.
        static let recapForward = "Next week is unwritten."

        // MARK: Unified reclaimed block (spec §4.5)
        //
        // Segments joined by `reclaimedSeparator`. Each names the destination in
        // the member's own terms; none of them is a total of the others. Movement
        // segments carry their unit from `movementPhrase` and appear verbatim, so
        // the fitness unit is never guessed.

        /// Lifetime dollars to the member's own future. Placeholder: dollars.
        static let reclaimedFuture = "%@ to your future"

        /// Lifetime dollars to causes. Placeholder: dollars.
        static let reclaimedCause = "%@ to causes"

        /// Lifetime focus held. Placeholder: duration ("118h 20m").
        static let reclaimedFocus = "%@ held"

        /// Segment join. A newline, not an inline separator: UI spec §8.2 bans the
        /// middle-dot symbol outright and asks for visual structure — spacing, line
        /// breaks — instead of punctuation-compressed metadata. Stacking is the
        /// layout-true swap for the shipped " · " join: the hero renders the block
        /// in one `Text` with `lineSpacing`, so one segment per line arrives without
        /// touching the card's structure (the hero itself is slated for rebuild).
        static let reclaimedSeparator = "\n"

        // MARK: Focus delta (the chip)
        //
        // Declarative, both directions, never congratulatory and never a
        // reprimand (§4.6). A month with less focus in it is stated, not
        // softened and not scored — and it is only ever stated when there is a
        // real previous window to state it against.
        //
        // Form is UI spec §8.11's, which supersedes the shipped
        // "1h 30m more than last month": the upward case is SIGNED and reads
        // "from", the downward case spells "less than", and both name the period
        // instead of pointing at it. The asymmetry is the spec's and it is
        // deliberate — a signed "+" carries the direction on the upward case, and
        // a bare "-8h 12m" would read as a deficit rather than as information.
        // No red downward state anywhere: the comparison is information, not a
        // grade.

        /// Placeholders: duration magnitude ("8h 12m"), comparison period name
        /// ("July"). Renders "+8h 12m from July".
        static let focusDeltaMore = "+%@ from %@"

        /// Placeholders: duration magnitude, comparison period name. Renders
        /// "3h 8m less than July".
        ///
        /// The magnitude is deliberately NOT zero-padded, though §8.11 writes its
        /// downward example as "3h 08m": §20 fixes the duration format as "2h 30m"
        /// and `formatDuration` is the one function every surface renders through,
        /// so padding here would make the chip the only duration in the app that
        /// pads. Treated as a typo in the spec example pending founder confirmation
        /// — if the padding turns out to be intended it belongs in
        /// `formatDuration`, product-wide, not in this one template.
        static let focusDeltaLess = "%@ less than %@"

        /// Both windows within a minute of each other. Placeholder: comparison
        /// period name. Renders "Same as July".
        static let focusDeltaEven = "Same as %@"

        // MARK: Monthly standard (UI spec §8.13, founder ruling R7)
        //
        // A standard is the member's OWN bar, so the register is stricter than
        // usual: the app is reporting on a figure the member chose, and it has
        // no standing to have a view about it. §2.2 — acknowledge the act,
        // never judge the person; §3's avoid-list rules out failure, winning,
        // losing, streak preservation, discipline scores, and guilt outright,
        // which is most of the vocabulary a "goal progress" module normally
        // reaches for. No "on track", no "behind", no "you've only", no
        // "keep going", no percentage grade.
        //
        // The Settings chrome for this feature lives in `CopyBank.MonthlyStandard`;
        // the lines below are the ones COMPUTED from the member's figures, and
        // they live here beside the rest of the narrative layer — the same
        // split the R4 hero rebuild established.

        /// The figure line. Placeholders: reclaimed whole hours ("42"),
        /// standard whole hours ("60"), the hour noun. Renders "42 / 60 hours".
        ///
        /// The separator is a spaced solidus, not a middle dot: UI spec §8.2
        /// bans the middle dot product-wide and `MiddleDotBanTests` sweeps for
        /// both of its spellings.
        static let standardFigures = "%@ / %@ %@"

        /// Plural and singular hour nouns for `standardFigures`. The floor is
        /// one hour, so "0 / 1 hour" is a state a member can actually reach.
        static let standardHoursNoun = "hours"
        static let standardHourNoun = "hour"

        /// Under the standard. Placeholder: whole hours ("18h"). Renders
        /// "18h remaining" — §8.13's shape verbatim. A statement of what is
        /// left, carrying no instruction to go and do it.
        static let standardRemaining = "%@ remaining"

        /// Exactly at the standard. Stated, not celebrated: §2.2 is that the
        /// app notices and does not cheer, and the accumulating record is what
        /// carries the weight. "Standard met" is the same register as the
        /// terminal's "Complete." — the fact, and then silence.
        static let standardMet = "Standard met"

        /// Past the standard. Placeholder: whole hours over ("7h"). Renders
        /// "7h past your standard".
        ///
        /// The over case had three plausible shapes and this is the one that
        /// survives §2.2. "Standard met" alone would be honest but would DELETE
        /// the member's own excess — the module would go quiet exactly when the
        /// member's month was biggest, which is a kind of dishonesty by
        /// omission. Anything congratulatory ("beat it", "smashed it", a
        /// percentage over) is the cheering the voice law forbids, and every
        /// achievement-flavoured word for this is also on §3's avoid-list.
        /// What is left is the arithmetic, in the member's own frame: their
        /// standard, and how far past it they are. "Past" is a position, not a
        /// verdict.
        static let standardOver = "%@ past your standard"
    }

    // MARK: - Compute (pure)

    /// Builds the narrative from injected inputs. Pure — no store, no
    /// clock, no App Group. Only sessions/records inside the calendar
    /// window containing `now` count.
    ///
    /// `monthlyStandardHours` is the member's stored bar, injected like every
    /// other input. It DEFAULTS TO NIL on purpose: a caller that forgets to
    /// pass it gets the module's absence, never a stand-in figure. Absence is
    /// the safe failure here and a fabricated standard is the unsafe one, so
    /// the default is the one that cannot lie.
    static func compute(
        period: Period,
        sessions: [FocusSession],
        records: [ConsequenceRecord],
        selectedCharity: Charity?,
        monthlyStandardHours: Double? = nil,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> LedgerNarrative {
        let window = Self.window(for: period, containing: now, calendar: calendar)

        let sessionsInPeriod = sessions.filter { window.contains($0.endedAt) }
        let recordsInPeriod = records.filter { window.contains($0.triggeredAt) }

        let focusSeconds = sessionsInPeriod
            .filter { $0.outcome == .completed || $0.outcome == .earlyExit }
            .reduce(0) { $0 + $1.durationSeconds }
        let focusHours = Double(focusSeconds) / 3600.0

        // "Redirected" = executed. See the type doc for the counting rule.
        let executed = recordsInPeriod.filter { $0.outcome == .completed }
        let redirectCount = executed.count
        let totalAmountRedirected = executed
            .filter { $0.method != .wellbeing }
            .reduce(0) { $0 + $1.amountOrGoal }

        let previousWindow = Self.previousWindow(before: window, period: period, calendar: calendar)
        let secondsDelta = focusSecondsDelta(
            window: window, previousWindow: previousWindow, sessions: sessions
        )

        return LedgerNarrative(
            periodLabel: period.label,
            focusHours: focusHours,
            focusSeconds: focusSeconds,
            redirectCount: redirectCount,
            totalAmountRedirected: totalAmountRedirected,
            charityImpactLine: charityLine(
                period: period,
                executed: executed,
                selectedCharity: selectedCharity
            ),
            fitnessImpactLine: fitnessLine(
                period: period,
                window: window,
                sessions: sessions,
                recordsInPeriod: recordsInPeriod,
                calendar: calendar
            ),
            savingsProjectionLine: savingsLine(
                executed: executed,
                allRecords: records,
                now: now,
                calendar: calendar
            ),
            // Lifetime, deliberately unwindowed: `sessions` / `records` whole,
            // not `sessionsInPeriod` / `recordsInPeriod`. A window swap here is
            // the exact defect this surface shipped — a lifetime total printed
            // under a monthly label.
            reclaimed: reclaimedTotals(sessions: sessions, records: records),
            focusSecondsDelta: secondsDelta,
            focusDeltaLine: deltaLine(
                secondsDelta: secondsDelta,
                period: period,
                previousWindow: previousWindow,
                calendar: calendar
            ),
            // `.month` only, and against the window's own focus seconds — the
            // same figure the hero renders, so the module can never disagree
            // with the metric it sits under (§8.13: subordinate to reclaimed
            // time, and reading the same canonical monthly figure per R7).
            monthlyStandard: period == .month
                ? MonthlyStandard.make(standardHours: monthlyStandardHours, focusSeconds: focusSeconds)
                : nil,
            insight: beforeNoonInsight(
                sessions: sessions, period: period, now: now, calendar: calendar
            )
        )
    }

    // MARK: - Insight (pure — §8.16, Task B4)

    /// The before-noon insight, or nil. Counts the SAME sessions the monthly
    /// focus figure counts — the calendar month containing `now`, windowed by
    /// `endedAt`, outcomes `.completed`/`.earlyExit` only — so the insight
    /// can never describe a different month than the hero states.
    ///
    /// The share's denominator is the month's WHOLE counted focus time
    /// (`durationSeconds` summed — literally `focusSeconds`' arithmetic).
    /// share = beforeNoon ÷ (beforeNoon + afterNoon); computing it against
    /// anything narrower (the afternoon alone, the session count) inflates a
    /// middling month into a claim, which is the §2.3 fabrication class.
    ///
    /// Deliberately not `private`: `HomeInsightTests` exercises the bars,
    /// the denominator, and the noon split through `compute`, but the
    /// signature is the seam the plan names and the reviewer re-runs.
    static func beforeNoonInsight(
        sessions: [FocusSession],
        period: Period,
        now: Date,
        calendar: Calendar = .current
    ) -> Insight? {
        // The detail sentence says "this month" — under any other period the
        // sentence would be a period word that is not the period (§8.13's
        // own gate, same rationale).
        guard period == .month else { return nil }

        let window = Self.window(for: .month, containing: now, calendar: calendar)
        let counted = sessions.filter {
            window.contains($0.endedAt)
                && ($0.outcome == .completed || $0.outcome == .earlyExit)
        }
        guard counted.count >= Insight.minimumSessions else { return nil }

        let beforeNoon = counted.reduce(0.0) {
            $0 + beforeNoonSeconds(of: $1, calendar: calendar)
        }
        let total = Double(counted.reduce(0) { $0 + $1.durationSeconds })
        guard total > 0,
              beforeNoon / total >= Insight.minimumBeforeNoonShare
        else { return nil }

        // Truncated, never rounded up — crediting 18h 34m 59s as 18h 35m
        // would print time the member has not held (§2.3, the monthly
        // standard's own truncation rule).
        return Insight(
            headline: CopyBank.Home.insightBeforeNoonHeadline,
            detail: String(
                format: CopyBank.Home.insightBeforeNoonDetailFormat,
                formatDuration(seconds: Int(beforeNoon.rounded(.down)))
            )
        )
    }

    /// One session's seconds attributed to before-noon. Noon is a BOUNDARY,
    /// not a bucket: a 09:00–13:00 session contributes 3h before and 1h
    /// after, where any whole-session classifier would call it all one or
    /// all the other and be wrong by hours in a month of spanning sessions.
    ///
    /// The clock placement comes from `startedAt`/`endedAt`; the seconds
    /// credited are `durationSeconds` (the canonical focus figure) scaled by
    /// the interval's before-noon fraction, so this attribution sums exactly
    /// to the same total the hero renders. Multi-day intervals accumulate
    /// each touched day's [start-of-day, noon) overlap; noon is resolved per
    /// day through the calendar (never `dayStart + 12h`, which drifts an
    /// hour on DST transition days).
    private static func beforeNoonSeconds(
        of session: FocusSession, calendar: Calendar
    ) -> Double {
        let start = session.startedAt
        let end = session.endedAt
        let length = end.timeIntervalSince(start)
        guard length > 0 else {
            // Degenerate record (zero or inverted interval): place the whole
            // duration where the session ended — the one clock fact it has.
            let noon = calendar.date(
                bySettingHour: 12, minute: 0, second: 0, of: end
            ) ?? end
            return end < noon ? Double(session.durationSeconds) : 0
        }

        var overlap: TimeInterval = 0
        var dayStart = calendar.startOfDay(for: start)
        while dayStart < end {
            let noon = calendar.date(
                bySettingHour: 12, minute: 0, second: 0, of: dayStart
            ) ?? dayStart
            let overlapStart = max(start, dayStart)
            let overlapEnd = min(end, noon)
            if overlapEnd > overlapStart {
                overlap += overlapEnd.timeIntervalSince(overlapStart)
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: dayStart),
                  next > dayStart
            else { break }
            dayStart = next
        }
        return Double(session.durationSeconds) * (overlap / length)
    }

    // MARK: - Reclaimed (pure)

    /// Lifetime totals per currency. Same executed-only rule as the windowed
    /// money figure above: `.completed` covers both fresh consequences and
    /// `.owed` records later fulfilled through Settlement.
    private static func reclaimedTotals(
        sessions: [FocusSession],
        records: [ConsequenceRecord]
    ) -> Reclaimed {
        let executed = records.filter { $0.outcome == .completed }

        let dollarsToFuture = executed
            .filter { $0.method == .future }
            .reduce(0) { $0 + $1.amountOrGoal }
        let dollarsToCauses = executed
            .filter { $0.method == .cause }
            .reduce(0) { $0 + $1.amountOrGoal }

        // Grouped by goal type, summed only WITHIN a type. Steps sum with steps.
        let byMetric = Dictionary(
            grouping: executed.filter { $0.method == .wellbeing },
            by: \.goalType
        )
        let movement = Reclaimed.movementOrder.compactMap { goalType -> Reclaimed.Movement? in
            guard let group = byMetric[goalType], !group.isEmpty else { return nil }
            return Reclaimed.Movement(
                goalType: goalType,
                amount: group.reduce(0) { $0 + $1.amountOrGoal }
            )
        }

        let focusSeconds = sessions
            .filter { $0.outcome == .completed || $0.outcome == .earlyExit }
            .reduce(0) { $0 + $1.durationSeconds }

        return Reclaimed(
            dollarsToFuture: dollarsToFuture,
            dollarsToCauses: dollarsToCauses,
            movement: movement,
            focusSeconds: focusSeconds
        )
    }

    /// Focused-seconds difference between two equal-length windows, or nil when
    /// either window holds no session that contributed focus time.
    ///
    /// The load-bearing line is `counted`: it drops `.interrupted` sessions
    /// BEFORE the windows are cut, so a previous month holding nothing but
    /// interrupted sessions reads as empty and returns nil. Without that filter
    /// the guard would see a non-empty window summing to zero focus, and the
    /// current figure would be published as growth over a baseline of nothing —
    /// the shape of the retired "+N vs last month" chip. Testing emptiness on
    /// the summed seconds instead of on the session lists would give the same
    /// answer here; `counted` is what makes it right either way, so it is the
    /// line to keep.
    private static func focusSecondsDelta(
        window: DateInterval,
        previousWindow: DateInterval,
        sessions: [FocusSession]
    ) -> Int? {
        let counted = sessions.filter { $0.outcome == .completed || $0.outcome == .earlyExit }
        let current = counted.filter { window.contains($0.endedAt) }
        let previous = counted.filter { previousWindow.contains($0.endedAt) }
        guard !current.isEmpty, !previous.isEmpty else { return nil }

        let currentSeconds = current.reduce(0) { $0 + $1.durationSeconds }
        let previousSeconds = previous.reduce(0) { $0 + $1.durationSeconds }
        return currentSeconds - previousSeconds
    }

    /// Renders the delta. Nil in, nil out — the chip and the figure are the
    /// same decision, so they can never disagree about whether a comparison
    /// exists. Differences under a minute read as "Same as", because "+0m from
    /// July" is a comparison that says nothing.
    ///
    /// Takes the previous WINDOW, not just the period: §8.11's form names the
    /// month it is comparing against, and the only place that month is knowable
    /// is the interval the delta was actually computed over. Deriving it from
    /// `now` instead would be the same class of defect as the lifetime total once
    /// printed under a monthly label — a period word that is not the period.
    ///
    /// Deliberately not `private`: the copy pins call it directly, so the three
    /// forms can be asserted without staging two months of synthetic sessions
    /// for each.
    static func deltaLine(
        secondsDelta: Int?,
        period: Period,
        previousWindow: DateInterval,
        calendar: Calendar = .current
    ) -> String? {
        guard let secondsDelta else { return nil }
        let comparison = period.comparisonName(for: previousWindow, calendar: calendar)
        guard abs(secondsDelta) >= 60 else {
            return String(format: Copy.focusDeltaEven, comparison)
        }
        let magnitude = formatDuration(seconds: abs(secondsDelta))
        let template = secondsDelta > 0 ? Copy.focusDeltaMore : Copy.focusDeltaLess
        return String(format: template, magnitude, comparison)
    }

    // MARK: - Fetch (convenience)

    /// Thin live-store wrapper around `compute`. Fetches SwiftData session
    /// history, consequence records, and the selected charity from the App
    /// Group, then delegates. Never cached — callers recompute per load.
    @MainActor
    static func fetch(
        period: Period = .month,
        from context: ModelContext,
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        onboardingStore: OnboardingStore = OnboardingStore(),
        now: Date = Date()
    ) -> LedgerNarrative {
        compute(
            period: period,
            sessions: fetchSessions(from: context),
            records: consequenceStore.loadAll(),
            selectedCharity: DonationStore().loadSelectedCharity(),
            // nil for every member who has not set one. The store's own read
            // guards the absent key; nothing substitutes a figure here.
            monthlyStandardHours: onboardingStore.loadMonthlyStandardHours(),
            now: now
        )
    }

    /// Live-store wrapper for the Sunday recap card. Returns nil when the
    /// week has nothing to witness.
    @MainActor
    static func fetchWeeklyRecap(
        from context: ModelContext,
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        now: Date = Date()
    ) -> String? {
        weeklyRecap(
            sessions: fetchSessions(from: context),
            records: consequenceStore.loadAll(),
            now: now
        )
    }

    /// Fetches all SchemaV4 sessions and maps them to the value-type
    /// FocusSession the pure functions consume. A fetch failure degrades to
    /// an empty narrative rather than blocking the dashboard.
    @MainActor
    private static func fetchSessions(from context: ModelContext) -> [FocusSession] {
        let descriptor = FetchDescriptor<SchemaV4.FocusSession>(
            sortBy: [SortDescriptor(\.endedAt, order: .reverse)]
        )
        let models: [SchemaV4.FocusSession]
        do {
            models = try context.fetch(descriptor)
        } catch {
            TitheLog.session.error("LedgerNarrative: session fetch failed — narrative renders empty: \(error)")
            return []
        }
        return models.map { model in
            FocusSession(
                id: model.id,
                startedAt: model.startedAt,
                endedAt: model.endedAt,
                durationSeconds: model.durationSeconds,
                targetDurationSeconds: model.targetDurationSeconds,
                selectedAppNames: model.selectedAppNames,
                outcome: model.sessionOutcome,
                source: model.source,
                fitnessAtRedirectStart: model.fitnessAtRedirectStart,
                fitnessAtUnlock: model.fitnessAtUnlock
            )
        }
    }

    // MARK: - Weekly Recap (pure)

    /// One paragraph, four sentences max, witness register: what happened
    /// this week and where redirects went. Returns nil when the week holds
    /// no sessions and no redirects — there is nothing to witness, so no
    /// card. "Happened" counts every triggered record regardless of outcome
    /// (a redirect happened even if the transfer is still pending); the
    /// ledger numbers below the card keep the stricter executed-money rule.
    static func weeklyRecap(
        sessions: [FocusSession],
        records: [ConsequenceRecord],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> String? {
        let window = Self.window(for: .week, containing: now, calendar: calendar)

        let weekSessions = sessions.filter {
            window.contains($0.endedAt) && ($0.outcome == .completed || $0.outcome == .earlyExit)
        }
        let weekRecords = records.filter { window.contains($0.triggeredAt) }

        guard !weekSessions.isEmpty || !weekRecords.isEmpty else { return nil }

        let seconds = weekSessions.reduce(0) { $0 + $1.durationSeconds }
        let sessionsPhrase = "\(weekSessions.count) \(weekSessions.count == 1 ? "session" : "sessions")"

        var sentences: [String] = [
            String(format: Copy.recapFocus, formatDuration(seconds: seconds), sessionsPhrase)
        ]

        if weekRecords.isEmpty {
            sentences.append(Copy.recapNoRedirects)
        } else {
            let redirectsPhrase = "\(weekRecords.count) \(weekRecords.count == 1 ? "redirect" : "redirects")"
            sentences.append(String(format: Copy.recapRedirects, redirectsPhrase))
            sentences.append(String(format: Copy.recapDestinations, methodWords(for: weekRecords)))
        }

        sentences.append(Copy.recapForward)
        return sentences.joined(separator: " ")
    }

    /// Plain method words in the founder-fixed three-peer order — Future,
    /// then Fitness, then Philanthropy (build-23 walk, 2026-08-03; the ruling
    /// is documented at `Screen6_Redirect.methods`). Joined as English prose:
    /// "savings", "savings and fitness", "savings, fitness, and charity".
    private static func methodWords(for records: [ConsequenceRecord]) -> String {
        let present = Set(records.map(\.method))
        var words: [String] = []
        if present.contains(.future) { words.append("savings") }
        if present.contains(.wellbeing) { words.append("fitness") }
        if present.contains(.cause) { words.append("charity") }
        switch words.count {
        case 0:  return ""
        case 1:  return words[0]
        case 2:  return "\(words[0]) and \(words[1])"
        default: return "\(words.dropLast().joined(separator: ", ")), and \(words.last ?? "")"
        }
    }

    // MARK: - Impact Lines

    /// Charity impact — only when the period has executed charity redirects
    /// AND a charity is selected. Cause category resolves through
    /// `CuratedCause.category(forSlug:)`; unknown slugs get the generic
    /// "toward work that matters." ending per the brief. Category is
    /// lowercased into the sentence ("Healthcare" reads as "healthcare").
    private static func charityLine(
        period: Period,
        executed: [ConsequenceRecord],
        selectedCharity: Charity?
    ) -> String? {
        let charityRecords = executed.filter { $0.method == .cause }
        guard !charityRecords.isEmpty, let charity = selectedCharity else { return nil }

        let count = charityRecords.count
        let sessionsPhrase = "\(count) \(count == 1 ? "session" : "sessions")"
        let amount = charityRecords.reduce(0) { $0 + $1.amountOrGoal }

        if let category = CuratedCause.category(forSlug: charity.everyOrgSlug) {
            return String(
                format: Copy.charityImpactKnownCategory,
                sessionsPhrase, charity.name, period.sentenceWord,
                formatDollars(amount), category.lowercased()
            )
        }
        return String(
            format: Copy.charityImpactUnknownCategory,
            sessionsPhrase, charity.name, period.sentenceWord,
            formatDollars(amount)
        )
    }

    /// Fitness impact — sum of (fitnessAtUnlock − fitnessAtRedirectStart)
    /// over in-period sessions where both stamps exist and the delta is
    /// positive. The comparison sentence appends only when the previous
    /// equal-length window has a nonzero baseline AND the current delta
    /// exceeds it (division guarded; "more" stays literally true).
    /// Metric noun comes from the period's wellbeing consequence records
    /// (the primary goal type stamped at trigger time); see `metricPhrase`.
    private static func fitnessLine(
        period: Period,
        window: DateInterval,
        sessions: [FocusSession],
        recordsInPeriod: [ConsequenceRecord],
        calendar: Calendar
    ) -> String? {
        let currentDelta = fitnessDelta(in: window, sessions: sessions)
        guard currentDelta > 0 else { return nil }

        let phrase = metricPhrase(for: recordsInPeriod)
        var line = String(
            format: Copy.fitnessImpact,
            Int(currentDelta).formatted(), phrase, period.sentenceWord
        )

        let previousWindow = Self.previousWindow(before: window, period: period, calendar: calendar)
        let previousDelta = fitnessDelta(in: previousWindow, sessions: sessions)
        if previousDelta > 0, currentDelta > previousDelta {
            let percent = Int((((currentDelta - previousDelta) / previousDelta) * 100).rounded())
            line += String(format: Copy.fitnessComparison, "\(percent)", period.previousSentenceWord)
        }
        return line
    }

    /// Positive redirect-earned fitness deltas summed across a window.
    private static func fitnessDelta(in window: DateInterval, sessions: [FocusSession]) -> Double {
        sessions
            .filter { window.contains($0.endedAt) }
            .compactMap { session -> Double? in
                guard let start = session.fitnessAtRedirectStart,
                      let unlock = session.fitnessAtUnlock,
                      unlock > start else { return nil }
                return unlock - start
            }
            .reduce(0, +)
    }

    /// The unit phrase for the fitness delta, taken from the primary goal type
    /// stamped on the period's most recent wellbeing record. The nouns match
    /// every other surface that names a fitness metric (`SessionSetupView`,
    /// `SessionLiveActivityController`, `FitnessExitDecisionView`, the dashboard
    /// fitness module).
    ///
    /// Named `metricPhrase`, not `metricNoun` (task #36c): the `nil` branch
    /// returns "toward your fitness goal", which is a prepositional phrase, not
    /// a noun. The old name told a maintainer they could safely pluralise or
    /// prefix it.
    ///
    /// `nil` means the goal type is genuinely unknown — no wellbeing record in
    /// the period carried one — and the delta's unit is whatever goal was
    /// running, so naming any specific metric would be a guess printed as fact
    /// ("added 750 steps" when the member was counting calories). The neutral
    /// phrase keeps the sentence true for every unit: "Your redirects added 750
    /// toward your fitness goal this month."
    private static func metricPhrase(for records: [ConsequenceRecord]) -> String {
        let goalType = records
            .filter { $0.method == .wellbeing }
            .sorted { $0.triggeredAt > $1.triggeredAt }
            .first?.goalType
        switch goalType {
        case .steps:           return "steps"
        case .activeCalories:  return "calories"
        case .exerciseMinutes: return "active minutes"
        case .specificWorkout: return "workouts"
        case nil:              return "toward your fitness goal"
        }
    }

    /// Savings projection — only when the displayed period has executed
    /// savings redirects. The pace is always computed over the calendar
    /// quarter containing `now` (regardless of the displayed period), times
    /// four. Descriptive, never advisory: no rate, no account language.
    private static func savingsLine(
        executed: [ConsequenceRecord],
        allRecords: [ConsequenceRecord],
        now: Date,
        calendar: Calendar
    ) -> String? {
        guard executed.contains(where: { $0.method == .future }) else { return nil }

        let quarterWindow = Self.window(for: .quarter, containing: now, calendar: calendar)
        let quarterTotal = allRecords
            .filter { $0.method == .future && $0.outcome == .completed && quarterWindow.contains($0.triggeredAt) }
            .reduce(0) { $0 + $1.amountOrGoal }
        guard quarterTotal > 0 else { return nil }

        return String(format: Copy.savingsProjection, formatDollars(quarterTotal * 4))
    }

    // MARK: - Windows

    /// Calendar-aligned window containing `date`. Quarter is derived
    /// manually from the month (Calendar's `.quarter` interval support is
    /// unreliable across Foundation versions).
    static func window(for period: Period, containing date: Date, calendar: Calendar) -> DateInterval {
        switch period {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: date)
                ?? DateInterval(start: date, duration: 0)
        case .month:
            return calendar.dateInterval(of: .month, for: date)
                ?? DateInterval(start: date, duration: 0)
        case .quarter:
            let comps = calendar.dateComponents([.year, .month], from: date)
            let quarterStartMonth = (((comps.month ?? 1) - 1) / 3) * 3 + 1
            var startComps = DateComponents()
            startComps.year = comps.year
            startComps.month = quarterStartMonth
            startComps.day = 1
            guard let start = calendar.date(from: startComps),
                  let end = calendar.date(byAdding: .month, value: 3, to: start)
            else { return DateInterval(start: date, duration: 0) }
            return DateInterval(start: start, end: end)
        }
    }

    /// The equal-length calendar window immediately preceding `window`.
    private static func previousWindow(before window: DateInterval, period: Period, calendar: Calendar) -> DateInterval {
        let previousStart: Date?
        switch period {
        case .week:    previousStart = calendar.date(byAdding: .weekOfYear, value: -1, to: window.start)
        case .month:   previousStart = calendar.date(byAdding: .month, value: -1, to: window.start)
        case .quarter: previousStart = calendar.date(byAdding: .month, value: -3, to: window.start)
        }
        guard let start = previousStart else { return DateInterval(start: window.start, duration: 0) }
        return DateInterval(start: start, end: window.start)
    }

    // MARK: - Formatting

    /// Whole dollars render without cents, fractional amounts with two —
    /// the LedgerView / ReceiptView idiom, verbatim.
    static func formatDollars(_ amount: Double) -> String {
        amount.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "$%.0f", amount)
            : String(format: "$%.2f", amount)
    }

    /// A fitness figure rendered with the unit its goal type names, digits
    /// grouped in every branch so a four-figure total never reads "24000 steps".
    ///
    /// `nil` goal type means the record was written before a goal was
    /// configured; "goal" is the only noun that stays true when the unit is
    /// unknown. `LedgerView.goalDescription` delegates here so a ledger row and
    /// the reclaimed line can never name the same record's unit differently.
    static func movementPhrase(goalType: FitnessGoalType?, amount: Double) -> String {
        "\(Int(amount).formatted()) \(movementUnit(goalType: goalType))"
    }

    /// The unit noun `movementPhrase` prints, alone — for surfaces that place
    /// figure and unit on separate LINES rather than in one string (the Home
    /// destination card, UI spec §8.15's component hierarchy). Extracted from
    /// `movementPhrase` (Task B3, 2026-08-12) so there is still exactly ONE
    /// metric→noun mapping; the phrase above now composes through this.
    static func movementUnit(goalType: FitnessGoalType?) -> String {
        switch goalType {
        case .steps:           return "steps"
        case .activeCalories:  return "cal"
        case .exerciseMinutes: return "min"
        case .specificWorkout: return "workouts"
        case nil:              return "goal"
        }
    }

    /// The non-nil impact lines in the founder-fixed three-peer order — Future,
    /// then Fitness, then Philanthropy (build-23 walk, 2026-08-03; ruling R3,
    /// 2026-08-09; documented at `Screen6_Redirect.methods`). The paths are
    /// peers, so the one order is the same everywhere a member meets all three.
    ///
    /// MOVED from `DashboardView.ledgerImpactLines` at the dashboard's
    /// retirement (Task B3, 2026-08-12). The new Home renders destinations
    /// (§8.14) instead of these sentences, so the seam's only consumers today
    /// are its pins in `LedgerViewTests` — kept, not deleted, because the R3
    /// ordering ruling it encodes is not dashboard-specific and the Clarity
    /// lane (Slice D) is the natural next consumer. Static and pure so the
    /// ORDER stays assertable without a view host (task #36b's rationale).
    static func impactLines(from narrative: LedgerNarrative?) -> [String] {
        guard let narrative else { return [] }
        return [
            narrative.savingsProjectionLine,
            narrative.fitnessImpactLine,
            narrative.charityImpactLine,
        ].compactMap { $0 }
    }

    /// "3h 20m" / "45m" / "0m" — SessionStore.focusHoursFormatted's idiom.
    static func formatDuration(seconds: Int) -> String {
        let totalMinutes = seconds / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 && minutes == 0 { return "0m" }
        if hours == 0 { return "\(minutes)m" }
        if minutes == 0 { return "\(hours)h" }
        return "\(hours)h \(minutes)m"
    }
}
