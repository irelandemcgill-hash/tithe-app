import SwiftUI

// MARK: - FitnessExitDecisionView

/// Presented when a fitness (wellbeing) user confirms early exit via Gate 2.
///
/// TWO STATES, chosen by whether anything is actually owed (founder ruling R1,
/// 2026-08-09):
///
///   • DISCHARGED — every configured goal is already met. One acknowledgment and
///     one continue action. No option cards: both of them resolve to the same
///     clear-out for this member, so offering a choice between them is theatre.
///   • DECISION — something is outstanding. The two paths forward (charity removed
///     by founder ruling, build-23 walk, 2026-08-03 — fitness exits stay fitness):
///       A. Move to unlock now — apps stay locked until the goal is met.
///       B. Carry the gap forward — the GAP between goal and progress, split evenly
///          across FitnessDebt.carryForwardDays (spec §4.1, 2026-08-07). No
///          surcharge, and not the whole original goal repeated either.
///
/// Both states lead with the member's real progress against their target (spec
/// §4.4's own worked example: *"You've hit 6,400 of 10,000 steps."*). This screen is
/// a DECISION surface, so §4.4 permits its unlock framing; the reflective surfaces
/// do not get it.
///
/// A repeat early exit this week is stated as a fact below the fold, not narrated
/// above the decision — see `breakLine`.

struct FitnessExitDecisionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var consequenceService: ConsequenceService
    @EnvironmentObject var onboardingState: OnboardingState

    // MARK: - Local State

    /// Which card the member has chosen in the `TitheSwipeDeck` — index 0 is
    /// "Carry the gap forward" (`.carryForward`), index 1 is "Keep
    /// reclaiming" (`.earnBack`). `nil` until an explicit choice is made:
    /// the deck component defaults to no selection rather than the comp's
    /// literal auto-selected-first-card, preserving this screen's existing
    /// safety invariant (confirm disabled, "Select an option") — see
    /// `TitheSwipeDeck`'s own doc comment for the full reasoning.
    @State private var selectedCardIndex: Int?

    /// Bridges the deck's index-based selection back to the decision-model
    /// vocabulary the rest of this screen (and `SessionService`) speaks.
    private var selectedOption: FitnessExitOption? {
        guard let selectedCardIndex else { return nil }
        return selectedCardIndex == 0 ? .carryForward : .earnBack
    }

    // MARK: - Computed

    private var isRepeatBreak: Bool {
        sessionService.activeFitnessDebt != nil || weeklyBreakCount > 0
    }

    private var weeklyBreakCount: Int {
        FitnessDebtManager.currentWeeklyBreakCount()
    }

    /// Ordinal word for the break count. Pure and static so the copy is testable
    /// without a view. Falls back to a numeric ordinal past "fifth" — a member with
    /// nine breaks in a week should read "9th", not a word that sounds like a
    /// milestone.
    static func breakOrdinal(_ n: Int) -> String {
        switch n {
        case ..<2: return "first"
        case 2:    return "second"
        case 3:    return "third"
        case 4:    return "fourth"
        case 5:    return "fifth"
        default:   return "\(n)th"
        }
    }

    /// The repeat-break sentence. Spec §4.6 — *"let an accumulating record carry the
    /// weight instead of words."*
    ///
    /// This used to read "This is the third break this week. The pattern is on the
    /// record.", set in `immersiveDestructive` (the only saturated color on the
    /// screen) and placed ABOVE the options. Three things were wrong with that and
    /// only one of them was the wording: the color made a fact look like an alarm,
    /// the position framed the decision underneath it as a reprimand, and the second
    /// sentence narrated the surveillance rather than stating the fact.
    ///
    /// The COUNT stays. It is the same category of statement as "You've hit 6,400 of
    /// 10,000 steps" — the record, said plainly — and §4.6's other half is that the
    /// app notices. What went is the verdict attached to it.
    ///
    /// `.capitalized` is deliberately not used: it would render the numeric fallback
    /// "9th" as "9Th".
    ///
    /// The NOUN changed with UI spec §11.1 (2026-08-11): "break" → "early exit",
    /// the name the spec gives this event everywhere it names it. The ordinal
    /// builder is untouched and needs no change — it produces the word, never the
    /// phrase — so "9th early exit this week." falls out of the same branch that
    /// produced "9th break this week."
    static func breakLine(count: Int) -> String {
        let ordinal = breakOrdinal(count)
        return "\(ordinal.prefix(1).uppercased())\(ordinal.dropFirst()) early exit this week."
    }

    /// Static so the copy builders below stay pure. Same mapping as before.
    static func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        case "specificWorkout": return "workouts"
        default: return "steps"
        }
    }

    private var goalTypeLabel: String {
        Self.unitLabel(for: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType))
    }

    /// Preview of what accepting the carry costs per day.
    ///
    /// This screen runs BEFORE a `FitnessDebt` exists, so it reads the member's
    /// target and progress from the App Group — but the rule itself comes from
    /// `FitnessDebt.carriedDailyGap`, the same function the persisted debt uses.
    /// This used to be a second implementation returning the whole target, marked
    /// only by a comment claiming it "mirrors" the model; it did not, and the
    /// preview promised a figure the dashboard would then contradict.
    ///
    /// Deliberately not `private`: `CarriedGapDefinitionSeamTests` reads it to prove
    /// the preview and the persisted debt still produce the same number. A seam that
    /// nothing can observe is how the first duplicate survived.
    var carriedDailyGap: Double {
        FitnessDebt.carriedDailyGap(
            target: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget),
            current: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
        )
    }

    // MARK: - Optional Secondary Metric

    /// The secondary goal's unit label, or nil when the session is single-goal.
    private var secondaryGoalTypeLabel: String? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType) else { return nil }
        return Self.unitLabel(for: raw)
    }

    /// Same rule, applied to the second metric. Also via `FitnessDebt`.
    /// Non-private for the same reason as the primary.
    var secondaryCarriedDailyGap: Double {
        FitnessDebt.carriedDailyGap(
            target: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget),
            current: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        )
    }

    // MARK: - R1 — which screen the member gets

    /// The two shapes this screen takes. Founder ruling R1 (2026-08-09).
    enum ExitState: Equatable {
        /// Something is outstanding — two option cards and a confirm.
        case decision
        /// Every configured goal is already met — acknowledgment and one action.
        case discharged
    }

    /// The state, decided by the SAME predicate the two branches behind the buttons
    /// use. Pure and static so the mapping is testable without hosting a view.
    ///
    /// It deliberately does not own a rule of its own. If `SessionService` decides a
    /// member has nothing to discharge, both `chooseFitnessDebt` and
    /// `chooseFitnessEarnBack` clear them out — so a screen that used its own
    /// arithmetic to decide what to render could offer two cards leading to one
    /// outcome, or hide a decision that was still real. That divergence is the exact
    /// shape the carried-gap duplicate took, one file over.
    static func exitState(
        target: Double,
        current: Double,
        secondaryTarget: Double?,
        secondaryCurrent: Double?
    ) -> ExitState {
        SessionService.fitnessObligationIsDischarged(
            target: target,
            current: current,
            secondaryTarget: secondaryTarget,
            secondaryCurrent: secondaryCurrent
        ) ? .discharged : .decision
    }

    /// The four App Group figures, read in the shape `SessionService` reads them.
    ///
    /// Re-read on every body evaluation on purpose. `refreshFitnessProgressForDecision`
    /// (spec §4.2) writes this pair while the screen is already up and bumps
    /// `fitnessProgressRevision`, which republishes `sessionService` and re-runs this.
    private var progress: (target: Double, current: Double, secondaryTarget: Double?, secondaryCurrent: Double?) {
        SessionService.fitnessProgressSnapshot(AppGroup.defaults)
    }

    /// Which screen to draw.
    ///
    /// THIS CAN FLIP WHILE THE MEMBER IS LOOKING AT IT, and that is correct rather
    /// than a defect: the §4.2 refresh is in flight when the screen appears, so a
    /// member who had already met their goal by the time they broke the session may
    /// be shown the decision for a beat before the true state lands. Two things
    /// follow, both deliberate:
    ///
    ///   • It is NOT suppressed or delayed. Holding the stale screen so the flip
    ///     cannot be seen would mean showing a member a carry figure they do not owe.
    ///   • It is NOT animated. The transition carries no `withAnimation`, so the swap
    ///     is instantaneous — a correction arriving, not a reward being revealed. A
    ///     spring or a fade here would read as the app congratulating them for having
    ///     already walked, which §4.6 forbids in the same breath as shaming.
    ///
    /// It cannot flip the other way inside one decision: day totals only climb, and
    /// the refresh writes only the two `current` keys.
    private var exitState: ExitState {
        let p = progress
        return Self.exitState(
            target: p.target,
            current: p.current,
            secondaryTarget: p.secondaryTarget,
            secondaryCurrent: p.secondaryCurrent
        )
    }

    // MARK: - Progress copy (pure)

    /// "6,400 of 10,000 steps", or "6,400 of 10,000 steps and 12 of 30 minutes" when
    /// the session is compound. Spec §4.4's worked example uses exactly this shape,
    /// and both states of this screen lead with it.
    ///
    /// The member's REAL current value is shown, including when it exceeds the
    /// target. "12,000 of 10,000" is odd-looking and true; clamping it to the target
    /// would be tidy-looking and invented, and this screen's whole job is being
    /// factual about the member's own figures.
    static func progressPhrase(
        current: Double,
        target: Double,
        unit: String,
        secondaryCurrent: Double?,
        secondaryTarget: Double?,
        secondaryUnit: String?
    ) -> String {
        let primary = "\(Int(current).formatted()) of \(Int(target).formatted()) \(unit)"
        guard let secondaryCurrent, let secondaryTarget, let secondaryUnit else { return primary }
        return "\(primary) and \(Int(secondaryCurrent).formatted()) of \(Int(secondaryTarget).formatted()) \(secondaryUnit)"
    }

    /// The discharged acknowledgment.
    ///
    /// Founder ruling R1 gives the register as *"You've already hit 10,000 of 10,000
    /// today — nothing owed."* This builder emits the same sentence with two
    /// departures, both deliberate: the unit is named ("10,000 of 10,000 steps",
    /// since the metric is configurable and a bare number is ambiguous), and the em
    /// dash becomes a full stop with a capital — "Nothing owed." stands on its own,
    /// the way "Carried." and "Cleared." do at the terminal. What this function
    /// actually produces is asserted verbatim in `FitnessExitDecisionCopyTests`; read
    /// that, not this paraphrase, for the shipped string.
    static func dischargedAcknowledgment(progressPhrase: String) -> String {
        "You've already hit \(progressPhrase) today. Nothing owed."
    }

    /// The decision screen's progress line.
    ///
    /// 2026-09-01 §L.1: no longer wired into `headerSection` — the
    /// All-Flows authority node drops the decision state's progress
    /// subhead entirely (see `headerSection`'s doc comment). Kept, not
    /// deleted: it is spec §4.4's own worked-example vocabulary, still
    /// pinned by `FitnessExitDecisionCopyTests
    /// .testDecisionProgressLineLeadsWithTheMembersProgress`, and a plain
    /// pure builder with no dependents to break by staying — a candidate
    /// for `refactor-cleaner` if a later audit confirms nothing will ever
    /// call it again, not a defect to fix in this pass.
    static func decisionProgressLine(progressPhrase: String) -> String {
        "You've hit \(progressPhrase)."
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)

                    headerSection

                    Spacer().frame(height: 40)

                    switch exitState {
                    case .discharged:
                        // R1: no option cards. Both of them discharge for this
                        // member, so a choice between them decides nothing.
                        continueButton
                    case .decision:
                        optionCards

                        Spacer().frame(height: 40)

                        confirmButton
                    }

                    Spacer().frame(height: 24)

                    goBackButton

                    // §4.6 — the count sits BELOW the way forward, in the same
                    // subdued color as everything else on the screen. Above the
                    // options and in the one saturated color, it framed the decision
                    // as a reprimand.
                    if isRepeatBreak {
                        Spacer().frame(height: 32)
                        breakRecordLine
                    }

                    Spacer().frame(height: 60)
                }
                .padding(.horizontal, TitheSpacing.xxxl)
            }
        }
    }

    // MARK: - Header

    /// 2026-09-01 §L.1 CORRECTION: split by `exitState`. The DECISION
    /// branch now matches the All-Flows authority node
    /// (`node-fitnessExit.html`) exactly — a single headline
    /// (`CopyBank.FitnessExit.decisionHeadline`), no separate progress
    /// subhead. The node's own DOM has exactly one header text element
    /// (dc-tpl 77) and nothing else between it and the deck; the prior
    /// build's progress line ("You've hit 6,400 of 10,000 steps.") is
    /// dropped for THIS state because the deck's own cards now carry that
    /// figure directly (`carryForwardValue`/`carryForwardCaption` below,
    /// and the earn-back card's reclaimable-time value) — restating it
    /// above the deck would be the same number twice, once as prose and
    /// once as the card's own big figure.
    ///
    /// The DISCHARGED branch (founder ruling R1 — every goal already met)
    /// is UNCHANGED: this node does not depict that screen at all (flagged
    /// "not-yet-checked" in the delta analysis), so its headline + the
    /// existing `dischargedAcknowledgment` subhead stay exactly as shipped.
    @ViewBuilder
    private var headerSection: some View {
        switch exitState {
        case .decision:
            Text(CopyBank.FitnessExit.decisionHeadline)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)
        case .discharged:
            VStack(spacing: 16) {
                Text("Your session ended early.")
                    .font(TitheTypography.headlineLarge)
                    .foregroundColor(TitheColors.immersiveText)
                    .multilineTextAlignment(.center)

                Text(dischargedSubheadText)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.immersiveSubtle)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }
        }
    }

    /// The DISCHARGED state's progress acknowledgment (spec §4.4). Renamed
    /// from `subheadText` — it no longer serves the decision state (see
    /// `headerSection`'s §L.1 comment above), so the old name's implicit
    /// "both states" claim was no longer true.
    private var dischargedSubheadText: String {
        let p = progress
        let phrase = Self.progressPhrase(
            current: p.current,
            target: p.target,
            unit: goalTypeLabel,
            secondaryCurrent: p.secondaryCurrent,
            secondaryTarget: p.secondaryTarget,
            secondaryUnit: secondaryGoalTypeLabel
        )
        return Self.dischargedAcknowledgment(progressPhrase: phrase)
    }

    // MARK: - Repeat-Break Record Line

    private var breakRecordLine: some View {
        Text(Self.breakLine(count: weeklyBreakCount + 1))
            .font(TitheTypography.bodySmall)
            .foregroundColor(TitheColors.immersiveSubtle)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 300)
    }

    // MARK: - Option Cards (Tabs & Surfaces Task 6: the comp's swipeable deck)

    /// Rebuilt from a static `VStack` of full-width cards into the comp's
    /// `hasSwipeCards` deck grammar — `TitheSwipeDeck`, shared with
    /// `obDebtSettle`'s Carry-it-forward / Give-instead deck.
    ///
    /// ORDER PINNED (mutation target): card 0 is `.carryForward`, card 1 is
    /// `.earnBack` — matching the comp's `fitnessExit` node's own
    /// `swipeCards` array (`Tithe Prototype.dc.html`, confirmed
    /// byte-identical against the All-Flows authority node
    /// `node-fitnessExit.html`) verbatim. This is a deliberate SWAP from
    /// the pre-deck screen, which listed `.earnBack` first.
    ///
    /// Card 1's title, "Keep reclaiming", claims the reservation
    /// `CopyBank.FitnessExit.keepReclaimingCardLabel` names — see that
    /// constant's doc comment. It replaces "Move to unlock now" as the
    /// CARD's title; the mechanic underneath is unchanged
    /// (`chooseFitnessEarnBack`, wired below in `confirmButton`).
    ///
    /// 2026-09-01 §L.1 CORRECTION: card 0's title corrected to
    /// `CopyBank.FitnessExit.carryItForwardCardLabel` ("Carry it forward" —
    /// see that constant's doc comment for what this replaces and why).
    /// Both cards' `value`/`subtitle` are rebuilt to the node's big-figure +
    /// caption composition (icon, one bold standalone figure, one short
    /// sentence) — see `carryForwardValue`/`carryForwardCaption` and
    /// `earnBackValue`/`earnBackCaption` below. `TitheSwipeDeck.cardView`
    /// no longer prints a card's `title` as a visible line inside the card
    /// box (only via the external selected-name caption beneath the deck)
    /// to match the node's own DOM, which has icon+value+line inside the
    /// card and the name ONLY below it — see that file's own dated comment.
    private var optionCards: some View {
        TitheSwipeDeck(cards: deckCards(earnBackValue: earnBackValueLive), selectedIndex: $selectedCardIndex)
    }

    /// The live "time still yours" figure for card 1 — the SAME source
    /// `EarlyExitDecisionView.heroBlock` reads (`sessionService
    /// .remainingSeconds` / `TitheType.fmtDur`). Kept OUT of `deckCards`
    /// itself and passed in as a parameter instead: `deckCards` is
    /// exercised by `FitnessExitDecisionViewTests` on a bare
    /// `FitnessExitDecisionView()` with no environment injected, and
    /// `@EnvironmentObject` traps on ANY access without one (there is no
    /// safe/optional read). `optionCards` is the only call site — it only
    /// ever runs inside `body`, always within a fully-injected environment,
    /// since this screen is never presented without a live `SessionService`.
    private var earnBackValueLive: String {
        TitheType.fmtDur(max(0, sessionService.remainingSeconds))
    }

    /// The deck's two cards, in render order. Non-private and a function of
    /// `earnBackValue` (same rationale `exitState(target:current:
    /// secondaryTarget:secondaryCurrent:)` uses for its own explicit reads)
    /// so the ORDER PIN
    /// (`FitnessExitDecisionViewTests.testDeckCardOrderMatchesTheComp`) can
    /// assert index 0 / index 1 directly, without hosting a view or an
    /// injected `SessionService` — a test that reaches through
    /// `optionCards` instead could not see a swapped order, since SwiftUI
    /// view bodies aren't inspectable without a third-party library this
    /// codebase does not carry.
    ///
    /// Icons transcribed from the node (`node-fitnessExit.html` dc-tpl 153
    /// and 160): card 0's clock (a circle + a short hand, SF Symbol
    /// `"clock"`) and card 1's play-triangle (SF Symbol `"play.fill"`) —
    /// replacing the pre-§L.1 build's `"arrow.forward.circle"` /
    /// `"figure.walk"`, neither of which the node draws. 2026-09-01 §L.1.
    func deckCards(earnBackValue: String) -> [TitheSwipeDeckCard] {
        [
            TitheSwipeDeckCard(
                id: 0,
                icon: "clock",
                title: CopyBank.FitnessExit.carryItForwardCardLabel,
                value: carryForwardValue,
                subtitle: carryForwardCaption
            ),
            TitheSwipeDeckCard(
                id: 1,
                icon: "play.fill",
                title: CopyBank.FitnessExit.keepReclaimingCardLabel,
                value: earnBackValue,
                subtitle: earnBackCaption
            )
        ]
    }

    // MARK: - Card 0 (Carry it forward): big-figure value + caption
    //
    // 2026-09-01 §L.1. The node's worked example (`node-fitnessExit.html`
    // dc-tpl 163/165) is value "1,500 steps", caption "Two days to deliver
    // the movement." — which is exactly `FitnessDebt`'s own worked example
    // ("10K step goal, member breaks at 7K -> gap 3,000 -> 1,500/day for 2
    // days", `FitnessDebt.swift:11-12`): the node's VALUE is the PER-DAY
    // carried figure (`carriedDailyGap`, computed above for the seam this
    // screen shares with `FitnessDebt`), and the CAPTION states the window
    // length, not a second copy of the figure. Reuses `carriedGapPhrase`
    // (the same zero-skipping/compound-joining rule
    // `SessionCompleteView.expiredDetail` shares) so a member whose primary
    // metric is already met but whose secondary metric still carries sees
    // only the metric that's real — same rule the pre-§L.1
    // `carryForwardSubtitle` this replaces already enforced.

    private var carryForwardValue: String? {
        Self.carriedGapPhrase(
            primaryGap: carriedDailyGap,
            primaryUnit: goalTypeLabel,
            secondaryGap: secondaryGoalTypeLabel == nil ? nil : secondaryCarriedDailyGap,
            secondaryUnit: secondaryGoalTypeLabel
        )
    }

    private var carryForwardCaption: String {
        guard carryForwardValue != nil else { return "Nothing carries forward." }
        return "\(Self.dayWindowPhrase(days: FitnessDebt.carryForwardDays)) to deliver the movement."
    }

    /// "One day" / "Two days" / "\(n) days" — spelled out for 1-2 to match
    /// the node's own "Two days" without hardcoding it as a literal:
    /// `carryForwardDays` is currently 2 but is a named, changeable
    /// constant (`FitnessDebt.swift:42`), and this screen previews the
    /// window before any `FitnessDebt` exists — hardcoding "Two days" here
    /// would silently drift the moment that constant changed. Pure and
    /// static for the same testability reason as `breakOrdinal`.
    static func dayWindowPhrase(days: Int) -> String {
        switch days {
        case 1:  return "One day"
        case 2:  return "Two days"
        default: return "\(days) days"
        }
    }

    // MARK: - Card 1 (Keep reclaiming): big-figure caption
    //
    // 2026-09-01 §L.1. The node's worked example (dc-tpl 163/165) is value
    // "3h", caption "Still to reclaim. Nothing is carried." — the SAME
    // "time still yours" figure `EarlyExitDecisionView.heroBlock` shows via
    // `sessionService.remainingSeconds` / `TitheType.fmtDur`, not a new
    // figure this screen has to invent: choosing "Keep reclaiming" means
    // finishing the goal now and getting exactly this remaining block of
    // time back, so the value IS the session's own remaining-time clock —
    // see `earnBackValueLive`, above `optionCards`, for why that read lives
    // there and not here. The caption is the node's exact static sentence —
    // it replaces the pre-§L.1 build's `earnBackSubtitle`, which stated the
    // ENFORCEMENT mechanic ("Apps stay blocked until you hit N steps.")
    // rather than the node's reclaimed-time framing; the mechanic itself
    // (`chooseFitnessEarnBack`, wired in `confirmAction(for:)`) is
    // unchanged, only what this card SAYS about it.

    private var earnBackCaption: String {
        "Still to reclaim. Nothing is carried."
    }

    /// What the carry costs per day, naming only the metrics that actually carry.
    ///
    /// A compound member who met their steps but not their minutes has a zero primary
    /// gap and a real secondary one, and this read "0 steps + 10 minutes per day" —
    /// a component that is not an obligation, stated as one, next to the one that is.
    /// Zero components are skipped.
    ///
    /// Both components zero is not the discharged case (that has its own screen and
    /// never reaches here): it is a member whose target key is absent, whom
    /// `chooseFitnessDebt` clears out through its own `target > 0` guard. The string
    /// below is what they see for the beat before they tap, and it is true.
    ///
    /// 2026-09-01 §L.1: no longer wired into `deckCards` (see
    /// `carryForwardCaption` above, which composes the window phrase
    /// directly). Kept for `FitnessExitDecisionCopyTests` — still a valid,
    /// separately pinned pure builder over the same zero-skipping rule.
    static func carriedGapSubtitle(
        primaryGap: Double,
        primaryUnit: String,
        secondaryGap: Double?,
        secondaryUnit: String?,
        days: Int
    ) -> String {
        guard let phrase = carriedGapPhrase(
            primaryGap: primaryGap, primaryUnit: primaryUnit,
            secondaryGap: secondaryGap, secondaryUnit: secondaryUnit
        ) else { return "Nothing carries forward." }
        return "\(phrase) per day for the next \(days) days."
    }

    /// Just the metrics that carry, named — "1,500 steps", "1,500 steps and 10
    /// minutes" — or nil when none of them do.
    ///
    /// Split out from the subtitle because `SessionCompleteView` states the same
    /// figures in a different sentence at the expiry terminal, and the zero-skipping
    /// rule must not exist twice. One rule, two sentences.
    static func carriedGapPhrase(
        primaryGap: Double,
        primaryUnit: String,
        secondaryGap: Double?,
        secondaryUnit: String?
    ) -> String? {
        var parts: [String] = []
        if primaryGap > 0 {
            parts.append("\(Int(primaryGap).formatted()) \(primaryUnit)")
        }
        if let secondaryGap, let secondaryUnit, secondaryGap > 0 {
            parts.append("\(Int(secondaryGap).formatted()) \(secondaryUnit)")
        }
        return parts.isEmpty ? nil : parts.joined(separator: " and ")
    }

    // MARK: - Discharged Continue Button (R1)

    /// The single action on the discharged screen.
    ///
    /// WHY `chooseFitnessDebt` AND NOT `chooseFitnessEarnBack`. Both discharge — they
    /// share one predicate and one clear-out (`clearShields` → `clearActiveSession` →
    /// `.earlyExit`), so either would leave the member in the right state. They differ
    /// in what they check FIRST. `chooseFitnessEarnBack` runs
    /// `CompoundFitnessGoal.fromOnboarding()` and the HealthKit read-verification
    /// guard ahead of the discharge check, and either of those can produce the same
    /// clear-out for a completely different reason — so a discharged member with an
    /// unverified Health permission would exit correctly while the log recorded
    /// "health reads unverified". `chooseFitnessDebt`'s only gate ahead of the
    /// discharge check is `target > 0`, which a discharged member necessarily passes
    /// (the predicate returns false for a zero target). It is the branch whose reason
    /// for clearing out is the reason the member is seeing this screen.
    ///
    /// The label uses unlock framing, which §4.4 permits here: this is a decision
    /// surface, and unlocking is what the tap does. (Alternative considered and not
    /// shipped: "Return to yourself", the existing earn-back CTA — rejected because
    /// it is bound to the other branch's label and reads as "resume the session".)
    private var continueButton: some View {
        Button {
            TitheHaptics.action()
            sessionService.chooseFitnessDebt()
        } label: {
            Text("Unlock my apps")
                .font(TitheTypography.ctaMedium)
                .foregroundColor(TitheColors.espressoDeep)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                        .fill(TitheColors.cream)
                )
        }
        .accessibilityHint("Ends the session. Nothing is owed — your apps unlock now.")
    }

    // MARK: - Confirm Button

    private var confirmButton: some View {
        Button {
            guard let option = selectedOption else { return }
            TitheHaptics.action()
            Self.confirmAction(for: option)(sessionService)
        } label: {
            Text(confirmButtonLabel)
                .font(TitheTypography.ctaMedium)
                .foregroundColor(selectedOption != nil ? TitheColors.espressoDeep : TitheColors.immersiveSubtle)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                        .fill(selectedOption != nil ? TitheColors.cream : TitheColors.immersiveSurface)
                )
        }
        .disabled(selectedOption == nil)
    }

    /// 2026-09-01 §L.1 CORRECTION: static, matching the node's own single
    /// button text (`node-fitnessExit.html` dc-tpl 261, "Continue" —
    /// unconditional, no per-selection variant anywhere in the DOM).
    /// Replaces the pre-§L.1 dynamic label ("Select an option" / "Carry it
    /// forward" / "Return to yourself"). The DISABLED-until-selected
    /// styling above (`selectedOption != nil ? ... : ...`) and
    /// `.disabled(selectedOption == nil)` are untouched — this correction
    /// is scoped to the button's TEXT, not the existing safety invariant
    /// around whether it can be tapped (a separate, already-flagged
    /// judgment call — see `TitheSwipeDeck`'s doc comment).
    ///
    /// Non-private — same rationale as `deckCards`: lets
    /// `FitnessExitDecisionViewTests.testConfirmButtonLabelIsStaticContinue`
    /// assert it directly, without hosting a view.
    var confirmButtonLabel: String {
        CopyBank.FitnessExit.continueCTA
    }

    /// The SessionService action a given option performs — the ROUTING
    /// decision `confirmButton` fires, hoisted to a single source of truth
    /// (same rationale as `deckCards`) so it is directly testable.
    ///
    /// This is the exact seat the plan's named mutant targets: card 1
    /// ("Keep reclaiming", `.earnBack`) must route to
    /// `chooseFitnessEarnBack()` — which starts
    /// `FitnessConsequenceService`'s goal polling — and NOT to
    /// `reapplyShields()`, the escape hatch's own route
    /// (`goBackButton`, below). `confirmButton` calls this function rather
    /// than switching independently, so a test exercising this mapping
    /// through a real `SessionService` (`FitnessExitDecisionViewTests
    /// .testSelectingKeepReclaimingCard_startsRealFitnessConsequenceTracking`)
    /// is exercising the SAME code the button fires — not a parallel
    /// assertion that could drift from what `confirmButton` actually does.
    static func confirmAction(for option: FitnessExitOption) -> (SessionService) -> Void {
        switch option {
        case .earnBack: return { $0.chooseFitnessEarnBack() }
        case .carryForward: return { $0.chooseFitnessDebt() }
        }
    }

    // MARK: - Go Back

    /// 2026-09-01 §L.1 — FOUNDER-PENDING, KEPT AS-IS. The All-Flows
    /// authority node for this screen (`node-fitnessExit.html`) does not
    /// draw this control at all: its DOM has exactly one filled CTA
    /// ("Continue") below the deck and nothing else. Whether that means the
    /// escape hatch should be REMOVED from this exit gate, or the node
    /// simply doesn't depict it (a static snapshot can omit a control
    /// without meaning "delete it"), is a behavior/safety question, not a
    /// visual-fidelity one — removing the one non-selection way off a
    /// consequence-bearing decision screen is not this fix round's call to
    /// make unilaterally. Sitting in the founder's decision queue alongside
    /// the two other §L.1 judgment calls already flagged on this screen
    /// (the card-mapping ruling and `TitheSwipeDeck`'s default-unselected
    /// start state). Until resolved: this button, its route
    /// (`reapplyShields()`), and its label (`CopyBank.FitnessExit
    /// .goBackLabel`, "Continue session") stay exactly as shipped, and the
    /// deck above it is verified (build + full suite, this fix round) to
    /// render correctly with it still present below.
    private var goBackButton: some View {
        Button {
            sessionService.reapplyShields()
        } label: {
            Text(CopyBank.FitnessExit.goBackLabel)
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                // Safety escape from the fitness consequence flow — same
                // 44×44pt minimum target requirement as the standard
                // EarlyExitDecisionView counterpart.
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(CopyBank.FitnessExit.goBackLabel)
        .accessibilityHint("Returns to your focus session without starting the fitness earn-back")
    }
}

// MARK: - FitnessExitOption

/// Cleanup, not a behavior change (Tabs & Surfaces Task 6): `.charity` is
/// removed. It was never reachable — `optionCards` (now `TitheSwipeDeck`'s
/// two cards) never offered it, so `selectedOption` could never equal
/// `.charity`, and its two switch arms (`confirmButton`,
/// `confirmButtonLabel`) were exhaustive-but-dead code the compiler could
/// never actually route into. Removed by founder ruling at build-23
/// (2026-08-03, this file's own header comment, line 13-14) — this task
/// finishes what that ruling started by deleting the case itself rather
/// than leaving it as an enum member nothing can produce.
enum FitnessExitOption: Equatable {
    /// Re-block the apps and earn the unlock now by meeting the goal(s).
    case earnBack
    case carryForward
}

// MARK: - FitnessDebtManager

/// Manages weekly break count tracking for fitness debt repeat-break detection.
enum FitnessDebtManager {

    /// Returns the current week's break count, resetting if the week has rolled over.
    static func currentWeeklyBreakCount() -> Int {
        let defaults = AppGroup.defaults
        let calendar = Calendar.current

        // Check if we need to reset (new week)
        let resetInterval = defaults.double(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        if resetInterval > 0 {
            let resetDate = Date(timeIntervalSince1970: resetInterval)
            let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            let resetWeekStart = calendar.dateInterval(of: .weekOfYear, for: resetDate)?.start ?? Date()
            if currentWeekStart > resetWeekStart {
                // New week — reset
                defaults.set(0, forKey: AppGroup.Keys.weeklyFitnessBreakCount)
                defaults.set(currentWeekStart.timeIntervalSince1970, forKey: AppGroup.Keys.weeklyBreakCountResetDate)
                return 0
            }
        } else {
            // First time — set the sentinel
            let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            defaults.set(currentWeekStart.timeIntervalSince1970, forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        return defaults.integer(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
    }

    /// Increments the weekly break count by 1.
    static func incrementBreakCount() {
        let defaults = AppGroup.defaults
        let current = currentWeeklyBreakCount()
        defaults.set(current + 1, forKey: AppGroup.Keys.weeklyFitnessBreakCount)
    }

    /// Loads the active FitnessDebt from App Group, if one exists and is still active.
    static func loadActiveDebt() -> FitnessDebt? {
        guard let debt = loadStoredDebt() else { return nil }
        return debt.isActive ? debt : nil
    }

    /// The persisted debt WITHOUT the `isActive` filter.
    ///
    /// Expiry needs this: `loadActiveDebt` returns nil once a debt's window closes,
    /// so any caller trying to detect an expired debt through it sees nothing to
    /// expire. That made `expireStaleFitnessDebtIfNeeded` unsatisfiable — a non-nil
    /// debt always had `now < endDate` — and stale debts were never removed. They
    /// then survived method switches, sitting in the App Group indefinitely. (audit P1)
    static func loadStoredDebt(defaults: UserDefaults = AppGroup.defaults) -> FitnessDebt? {
        guard let data = defaults.data(forKey: AppGroup.Keys.activeFitnessDebt),
              let debt = try? JSONDecoder().decode(FitnessDebt.self, from: data) else {
            return nil
        }
        return debt
    }

    /// Saves a FitnessDebt to App Group, never silently destroying an open one.
    ///
    /// There is one storage slot and neither writer read it first, so a second break
    /// while a debt was still open ERASED the first — its window reset to two fresh
    /// days and its outstanding deficit vanished — while `SessionCompleteView` told
    /// the member "the window closed. the debt extends." The app was forgiving debts
    /// it had promised to carry.
    ///
    /// This keeps whichever obligation is larger and whichever window ends later. It
    /// deliberately does NOT sum the two deficits: what "extends" should mean
    /// arithmetically is a founder ruling on consequence severity, not an
    /// engineering default, and summing would silently make the product harsher.
    /// Non-destructive now; the real rule is flagged for a ruling. (audit P1)
    ///
    /// WHAT "LARGER" MEANS CHANGED, without this line being edited. The comparison
    /// below reads `carriedDailyGap`, which until the §4.1 correction returned
    /// `originalGoal` — so it compared the two debts' ORIGINAL TARGETS, and a member
    /// who broke a 10,000-step session at 9,500 (gap 500) outranked one who broke a
    /// 4,000-step session at 0 (gap 4,000). It now compares outstanding gaps, which
    /// is what the paragraph above always claimed it did. Believed to be a
    /// correction rather than a policy change, but it is a real behavior change on
    /// the consequence path and is flagged for the same ruling.
    ///
    /// Still unresolved and NOT decided here: the comparison looks only at the
    /// primary metric, so a compound debt can lose to a larger single-metric one and
    /// take its secondary gap with it.
    static func saveDebt(_ debt: FitnessDebt, defaults: UserDefaults = AppGroup.defaults) {
        if let existing = loadStoredDebt(defaults: defaults), Date() < existing.endDate {
            let keepsLargerGoal = existing.carriedDailyGap > debt.carriedDailyGap
            let merged = keepsLargerGoal ? existing : debt
            TitheLog.session.info("carry-forward debt already open — keeping the larger obligation rather than overwriting")
            // Preserve the later end date regardless of which shape won.
            if existing.endDate > debt.endDate, !keepsLargerGoal {
                // The new debt is larger but the old window runs longer: store the
                // new debt, then let the old window stand by keeping the earlier
                // startDate, which is what produces the longer window.
                let extended = FitnessDebt(
                    goalType: debt.goalType,
                    originalGoal: debt.originalGoal,
                    completedProgress: debt.completedProgress,
                    secondaryGoalType: debt.secondaryGoalType,
                    secondaryOriginalGoal: debt.secondaryOriginalGoal,
                    secondaryCompletedProgress: debt.secondaryCompletedProgress,
                    startDate: existing.startDate,
                    weeklyBreakCount: debt.weeklyBreakCount
                )
                persist(extended, defaults: defaults)
                return
            }
            persist(merged, defaults: defaults)
            return
        }
        persist(debt, defaults: defaults)
    }

    private static func persist(_ debt: FitnessDebt, defaults: UserDefaults) {
        if let data = try? JSONEncoder().encode(debt) {
            defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
        }
    }

    /// The ONE way a carried fitness debt is ever removed once
    /// `expireStaleFitnessDebtIfNeeded` no longer deletes on window close
    /// (Tabs & Surfaces, Task 1) — explicit-settlement callers only.
    ///
    /// 2026-09-01 CORRECTION (Task 4 shipped): this comment previously
    /// named the Debt Settle deck's "Give instead" as a caller. It is NOT —
    /// Task 4's own plan text is explicit that "Give instead" is
    /// FOUNDER-APPROVAL-GATED (Task 5, the J.1 charity re-route diff) and
    /// routes to an honest interim notice only, no mutation. `clearDebt`
    /// stays genuinely UNCALLED anywhere in the shipped app after Task 4 —
    /// verified by grep, not assumed. Task 5, once approved, is this
    /// function's first sanctioned caller. "Carry it forward" is
    /// deliberately NOT a caller either — it does nothing but dismiss, per
    /// the comp, and the debt stays open with no deadline change.
    static func clearDebt(defaults: UserDefaults = AppGroup.defaults) {
        defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
    }

}

// MARK: - Preview

#Preview {
    FitnessExitDecisionView()
        .environmentObject(SessionService())
        .environmentObject(ConsequenceService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
