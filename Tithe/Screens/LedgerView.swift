import SwiftUI

// MARK: - LedgerView

/// Displays the user's consequence history, grouped by calendar day.
/// Satisfies CONS-06: user can view consequence history.
///
/// Settlement (Layer 3): when any record is outstanding (`isOutstanding`),
/// an aggregate header shows the running unsettled total — locked CMO copy
/// `$30 unsettled`, sat at the top of the ledger like a balance in a physical
/// ledger book. Outstanding rows expose a `fulfill` action that opens the
/// FulfillSheet. Settled rows recede into a warm-neutral `settled` badge
/// (NOT green — green celebrates; this is a closed chapter, not a win).
struct LedgerView: View {

    // MARK: - Environment

    @EnvironmentObject var settlementService: SettlementService
    @EnvironmentObject var donationService: DonationService
    @EnvironmentObject var authService: AuthService
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - State

    @State private var records: [(String, [ConsequenceRecord])] = []
    @State private var outstandingTotal: Double = 0
    @State private var outstandingCount: Int = 0
    @State private var fulfillTarget: ConsequenceRecord?
    @State private var fulfilledToast: FulfilledToastModel?

    /// True when the persisted ledger exists but failed to decode. Distinct from
    /// "no tithes yet" — the difference between having none and not knowing.
    @State private var ledgerUnreadable = false

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.background
                .ignoresSafeArea()

            switch LedgerView.displayState(isUnreadable: ledgerUnreadable, recordCount: records.count) {
            case .unreadable: unreadableState
            case .empty:      emptyState
            case .records:    recordsList
            }

            // Settle success confirmation — sits over the list as a quiet
            // bottom toast. Locked CMO copy: `fulfilled.` + lighter detail.
            // Shorter / quieter than the fresh-consequence confirmation
            // because this is a debt put to rest, not an acute moment.
            if let toast = fulfilledToast {
                VStack {
                    Spacer()
                    FulfilledToastView(model: toast)
                        .padding(.horizontal, TitheSpacing.lg)
                        .padding(.bottom, TitheSpacing.xl)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("fulfilled. \(toast.detail)")
            }
        }
        .navigationTitle("Tithe History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: reload)
        .onChange(of: scenePhase) { _, newPhase in
            // Reload when returning from Safari (charity settle deep-link
            // round trip) or from a brief background. Cheap — single
            // UserDefaults read + a group-by.
            if newPhase == .active { reload() }
        }
        .sheet(item: $fulfillTarget) { record in
            FulfillSheet(
                record: record,
                charityName: donationService.selectedCharity?.name,
                performSettle: {
                    let userId = authService.currentUser?.uid ?? ""
                    return await settlementService.settle(record: record, userId: userId)
                },
                onSettled: { updated in
                    fulfillTarget = nil
                    showFulfilledToast(for: updated)
                    reload()
                },
                onAwaitingDonation: {
                    // User is now in Safari completing the donation. The deep
                    // link return triggers ConsequenceService.handleDonationComplete,
                    // which marks the record settled. scenePhase change to .active
                    // on return reloads the list.
                    fulfillTarget = nil
                }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .titheTypeCeiling()
        }
    }

    // MARK: - Display State (static for testability)

    /// Which of the three honest states this screen is in.
    ///
    /// A corrupt store makes `loadAll()` return `[]`, so a two-state screen
    /// renders "Your tithes will appear here." over a ledger full of real
    /// obligations — the member is told they have no history when the truth is
    /// that we could not read it. The dashboard's unsettled line already draws
    /// this distinction (`DashboardView.unsettledLineCopy`); the ledger, which is
    /// where a member goes to LOOK, must not disagree with it (spec §7).
    ///
    /// Static because "unreadable outranks empty" is a rule, not a rendering
    /// detail, and dropping the branch would otherwise fail nothing.
    enum DisplayState: Equatable {
        case unreadable
        case empty
        case records
    }

    static func displayState(isUnreadable: Bool, recordCount: Int) -> DisplayState {
        if isUnreadable { return .unreadable }
        return recordCount == 0 ? .empty : .records
    }

    // MARK: - Empty State

    private var emptyState: some View {
        centeredNotice(CopyBank.Ledger.empty)
    }

    /// Verbatim the sentence the dashboard's standing line uses for the same
    /// condition, from the same constant. Two surfaces, one answer.
    private var unreadableState: some View {
        centeredNotice(CopyBank.Ledger.unreadable)
    }

    private func centeredNotice(_ text: String) -> some View {
        VStack {
            Spacer()
            Text(text)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, TitheSpacing.xl)
            Spacer()
        }
    }

    // MARK: - Records List

    private var recordsList: some View {
        ScrollView {
            // Lazy: a long-tenured member's full history must not eager-build
            // on every foreground (2026-07 hardening).
            LazyVStack(spacing: TitheSpacing.lg) {
                // Aggregate header — appears only when there is outstanding
                // unsettled total. Locked CMO copy: `$30 unsettled`. Sits at
                // the top like a running balance in a physical ledger book.
                if outstandingTotal > 0 {
                    aggregateHeader
                        .padding(.horizontal, TitheSpacing.xs)
                }

                ForEach(records, id: \.0) { (dateHeader, group) in
                    dateSection(header: dateHeader, group: group)
                }
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.xl)
        }
    }

    // MARK: - Aggregate Header

    /// `$30 unsettled` — quiet, no headline, no "you have", no "balance".
    /// Per locked CMO Ruling A, sits as a quiet standing LINE.
    private var aggregateHeader: some View {
        Text(unsettledLabel)
            .font(TitheTypography.bodyMedium)
            .foregroundColor(TitheColors.primaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, TitheSpacing.xs)
            .accessibilityLabel("\(formattedTotal) unsettled across \(outstandingCount) \(outstandingCount == 1 ? "session" : "sessions")")
    }

    private var unsettledLabel: String {
        formattedTotal + " unsettled"
    }

    private var formattedTotal: String {
        let truncated = outstandingTotal.truncatingRemainder(dividingBy: 1) == 0
        return truncated
            ? String(format: "$%.0f", outstandingTotal)
            : String(format: "$%.2f", outstandingTotal)
    }

    // MARK: - Date Section

    private func dateSection(header: String, group: [ConsequenceRecord]) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            // textCase, not .uppercased(): VoiceOver reads the original string
            // instead of risking letter-by-letter spelling (a11y batch item 4).
            Text(header)
                .textCase(.uppercase)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .padding(.horizontal, TitheSpacing.xs)

            LazyVStack(spacing: 0) {
                ForEach(Array(group.enumerated()), id: \.element.id) { index, record in
                    LedgerRowView(
                        record: record,
                        onFulfillTap: { fulfillTarget = record }
                    )

                    if index < group.count - 1 {
                        Divider()
                            .background(TitheColors.divider)
                            .padding(.horizontal, TitheSpacing.lg)
                    }
                }
            }
            .background(TitheColors.surface)
            .cornerRadius(TitheRadius.card)
        }
    }

    // MARK: - Reload

    private func reload() {
        // ONE decode, ONE guard (task #36a). The money aggregates go through
        // ConsequenceStore's shared static predicate, NOT a local reduce:
        // `.wellbeing` records store a STEP/MINUTE GOAL in `amountOrGoal`, so an
        // unguarded sum renders one owed fitness record as "$10,000 unsettled"
        // here while the dashboard says $0. Same question, two answers (spec §7).
        //
        // Sharing the predicate used to cost two extra decodes per reload,
        // because reaching it meant asking the store to load again. Exposing it
        // as a pure static over records the caller already holds restores the
        // single-decode reload from the 2026-07 hardening pass AND keeps the one
        // implementation.
        let (all, isUnreadable) = ConsequenceStore().loadAllWithStatus()
        ledgerUnreadable = isUnreadable
        records = LedgerView.groupByDate(all)
        outstandingTotal = ConsequenceStore.outstandingTotal(in: all)
        outstandingCount = ConsequenceStore.outstandingDollarCount(in: all)
    }

    // MARK: - Fulfill Confirmation

    private func showFulfilledToast(for record: ConsequenceRecord) {
        let detail: String = {
            switch record.method {
            case .future:
                return String(format: "$%.0f moved to savings.", record.amountOrGoal)
            case .cause:
                let charityName = donationService.selectedCharity?.name
                if let charityName {
                    return String(format: "$%.0f to %@.", record.amountOrGoal, charityName)
                }
                return String(format: "$%.0f to charity.", record.amountOrGoal)
            case .wellbeing:
                // Unreachable — fitness is not settleable. Defensive label.
                return ""
            }
        }()

        let model = FulfilledToastModel(detail: detail)
        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
            fulfilledToast = model
        }
        // The toast auto-dismisses without ever taking focus — VoiceOver
        // members never heard the settle confirmation. Announce the toast's
        // own label verbatim (a11y batch item 3).
        TitheAccessibility.announce("fulfilled. \(model.detail)")
        // Auto-dismiss after 3.5s — short by design, matches the muted
        // confirmation register (no celebration, no checkmark animation).
        Task {
            try? await Task.sleep(for: .seconds(3.5))
            await MainActor.run {
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                    if fulfilledToast?.id == model.id {
                        fulfilledToast = nil
                    }
                }
            }
        }
    }

    // MARK: - Grouping Logic (static for testability)

    /// Groups consequence records by calendar day, sorting groups newest-first
    /// and records within each group newest-first.
    ///
    /// - Parameter records: The flat array of consequence records to group.
    /// - Returns: An array of (formattedDateString, [ConsequenceRecord]) tuples,
    ///   sorted with the newest day first.
    static func groupByDate(_ records: [ConsequenceRecord]) -> [(String, [ConsequenceRecord])] {
        guard !records.isEmpty else { return [] }

        let calendar = Calendar.current

        // Group by start of day
        let grouped = Dictionary(grouping: records) { record in
            calendar.startOfDay(for: record.triggeredAt)
        }

        // Sort groups newest-first, sort records within group newest-first
        return grouped
            .sorted { $0.key > $1.key }
            .map { (dayDate, dayRecords) -> (String, [ConsequenceRecord]) in
                let sortedRecords = dayRecords.sorted { $0.triggeredAt > $1.triggeredAt }
                let label = dayDate.formatted(.dateTime.weekday(.wide).month(.wide).day())
                return (label, sortedRecords)
            }
    }

    // MARK: - Fitness Goal Formatting (static for testability)

    /// Row text for a `.wellbeing` record, whose `amountOrGoal` holds a fitness
    /// GOAL rather than dollars. Every branch groups its digits, so a four-figure
    /// goal never renders "1200 min" beside "1,200 steps".
    ///
    /// `nil` goal type means the record was written before a goal was configured;
    /// "goal" is the only noun that stays true when the unit is unknown.
    ///
    /// Delegates to `LedgerNarrative.movementPhrase` (2026-08-09): the dashboard's
    /// unified reclaimed line names the same units off the same goal types, and
    /// the unit switch has already shipped the same user-visible bug three times
    /// across its copies. One implementation, two call sites, no drift.
    static func goalDescription(for goalType: FitnessGoalType?, amount: Double) -> String {
        LedgerNarrative.movementPhrase(goalType: goalType, amount: amount)
    }

    // MARK: - Outcome Vocabulary (static for testability)

    /// The color ROLE an outcome chip resolves to, named rather than returned as a
    /// `Color`.
    ///
    /// `TitheColors.*` are computed vars that build a fresh `Color(UIColor{…})` on
    /// every access, so two reads of the same token are not `==`. A mapping that
    /// returned `Color` directly could therefore not be asserted — and R2's actual
    /// ruling is an identity claim ("a fitness row is never destructive"), which is
    /// exactly what a named role can carry into a test and a raw color cannot.
    ///
    /// Aug 30 audit lock: **status colors neutralized** — "Pending in baby blue,
    /// everything else cream (no green-success/amber)." `.pending` is the one role
    /// that keeps a color identity; every other role renders on the cream/ink-faint
    /// ladder (`.settled` / `.carried` / `.secondaryText`) — `.completed` no longer
    /// reads `.success` and `.owed` no longer reads `.destructive`.
    enum OutcomeTone: Equatable {
        /// Fulfilled through Settlement — receded.
        case settled
        /// A fitness gap inside its earn-back window — present, not alarming.
        case carried
        /// A consequence that resolved. Cream, not the success/green-role accent —
        /// neutralized per the Aug 30 audit.
        case completed
        /// Closed without money moving (e.g. an expired money-method window). Cream.
        case neutral
        /// In flight — a money row awaiting execution ("In progress"). The audit's
        /// "Pending in baby blue": the one role that keeps a distinct color.
        case pending
        /// Money owed and unsettled ("Outstanding"). Cream, not destructive red —
        /// neutralized per the Aug 30 audit; renders like every other outstanding row.
        case owed

        var color: Color {
            switch self {
            case .settled:   return TitheColors.settled
            case .carried:   return TitheColors.carried
            case .completed: return TitheColors.secondaryText
            case .neutral:   return TitheColors.secondaryText
            case .pending:   return TitheColors.skye
            case .owed:      return TitheColors.secondaryText
            }
        }
    }

    /// Founder ruling R2 (2026-08-09): **fitness rows are never "Owed" and never
    /// red.**
    ///
    /// A dollar obligation and a movement obligation are not the same kind of thing,
    /// and the ledger was rendering them with one vocabulary. "Owed" in destructive
    /// red says *overdue bill*; a carried gap is a live commitment inside a window
    /// that resolves it, and nothing about it is late. Every fitness state that has
    /// something outstanding collapses to one word — **Carried** — which is also the
    /// word the member already read as the hero of `SessionCompleteView` at the
    /// terminal that produced the row.
    ///
    /// The collapse is not a loss of information. All three of `.owed`, `.pending`
    /// and `.expired` mean the identical thing on a fitness row: a gap is carrying.
    /// `chooseFitnessDebt` writes `.pending` and mints a `FitnessDebt`;
    /// `FitnessConsequenceService.handleExpired` writes `.expired` and ALSO mints one
    /// (`persistCarryForwardDebt`) — so "Expired" named the window's end while the
    /// obligation it created was still live. `.owed` has no wellbeing writer today
    /// (see `ConsequenceStore.outstandingTotal`), so that arm is latent; it is mapped
    /// anyway, because the one thing this ruling forbids is a fitness row reaching
    /// the destructive branch, and leaving a hole for the only outcome that WOULD is
    /// how it comes back.
    ///
    /// `.completed` keeps "Completed" and the completed tone. R2 is about the
    /// outstanding case, and it deliberately adds **no discharge affordance** — the
    /// `fulfill` button stays money-only, as it already was.
    ///
    /// Settlement wins over everything, for both methods, unchanged.
    static func outcomeLabel(method: TitheMethod, outcome: ConsequenceOutcome, isSettled: Bool) -> String {
        if isSettled { return "settled" }
        guard method == .wellbeing else { return outcome.ledgerLabel }
        switch outcome {
        case .completed:              return "Completed"
        case .owed, .pending, .expired: return "Carried"
        }
    }

    /// The tone half of the same mapping. See `outcomeLabel`.
    ///
    /// Money-method `.pending` ("In progress") is a live, watching row — the Aug 30
    /// audit's "Pending in baby blue" — so it resolves to `.pending`, not `.neutral`.
    /// `.expired` is a closed window, not a watching state, and stays `.neutral`.
    /// The wellbeing (fitness) branch is untouched by this: R2 already collapses
    /// `.owed`/`.pending`/`.expired` to the single `.carried` reading, and nothing
    /// about that locked ruling changes here.
    static func outcomeTone(method: TitheMethod, outcome: ConsequenceOutcome, isSettled: Bool) -> OutcomeTone {
        if isSettled { return .settled }
        guard method == .wellbeing else {
            switch outcome {
            case .completed: return .completed
            case .owed:      return .owed
            case .pending:   return .pending
            case .expired:   return .neutral
            }
        }
        switch outcome {
        case .completed:                return .completed
        case .owed, .pending, .expired: return .carried
        }
    }
}

// MARK: - LedgerRowView

private struct LedgerRowView: View {

    let record: ConsequenceRecord
    let onFulfillTap: () -> Void

    /// Slice 5: the row speaks the lifecycle. Derived per render — the same
    /// policy Home reads, never a stored state.
    private var witnessState: ObligationState {
        ObligationPolicy.state(of: record, now: Date())
    }

    var body: some View {
        HStack(alignment: .top, spacing: TitheSpacing.md) {
            // Method label (left)
            Text(record.method.ledgerLabel)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(displayPrimaryColor)

            Spacer()

            // Amount or goal (center/right)
            VStack(alignment: .trailing, spacing: 4) {
                Text(amountText)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(displayPrimaryColor)

                // Outcome badge + (for outstanding) fulfill affordance, + time
                HStack(spacing: TitheSpacing.sm) {
                    Text(outcomeLabel)
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(outcomeColor)

                    // ACH transfer status badge — only shown for savings
                    // consequences with status. Suppressed for settled rows
                    // (the record receded and the ACH status is no longer
                    // load-bearing to the user — it's behind them).
                    if record.method == .future, !record.isSettled, let transferStatus = record.transferStatus {
                        Text("ACH: \(transferStatus.capitalized)")
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(transferStatus.achStatusColor)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(transferStatus.achStatusColor.opacity(TitheOpacity.light))
                            .cornerRadius(TitheRadius.xxs)
                    }

                    Text(record.triggeredAt.formatted(date: .omitted, time: .shortened))
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                }

                // Slice 5 — the lifecycle's row captions: a closed window
                // states the fact plainly; a live claim shows the watching
                // line; an attested settlement carries "on your word".
                if record.method != .wellbeing {
                    switch witnessState {
                    case .lapsed:
                        Text(CopyBank.Obligation.lapsedLine)
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText)
                    case .pendingWitness:
                        Text(CopyBank.Obligation.watchingLine)
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText)
                    case .attested:
                        Text(CopyBank.Obligation.attestedCaption)
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText)
                    case .notAnObligation, .outstanding, .verified:
                        EmptyView()
                    }
                }

                // Fulfill affordance — only on outstanding (owed + unsettled)
                // money-method records. Tap opens the FulfillSheet. Locked
                // CMO copy: `fulfill` lowercase.
                // Hidden while `.pendingWitness`: the claim is live and the
                // watching caption above owns the row — a second tap here
                // would only re-open the billed path (Slice 5).
                if record.isOutstanding && record.method != .wellbeing
                    && witnessState != .pendingWitness {
                    Button(action: onFulfillTap) {
                        Text("fulfill")
                            .font(TitheTypography.captionLarge)
                            .tracking(0.5)
                            .foregroundColor(TitheColors.interactive)
                            .padding(.horizontal, TitheSpacing.sm)
                            .padding(.vertical, 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: TitheRadius.xs)
                                    .stroke(TitheColors.interactive, lineWidth: 1)
                            )
                            // Visual pill stays compact; the hittable region
                            // extends to the HIG minimum — the money action on
                            // this row was only ~26pt tall (a11y batch item 1;
                            // same device as the Dashboard duration chips).
                            .frame(minHeight: TitheLayout.minTapTarget)
                            .contentShape(Rectangle())
                    }
                    .padding(.top, 2)
                    .accessibilityLabel("Fulfill \(amountText)")
                    .accessibilityHint("Records the transfer you made to settle this obligation")
                }
            }
        }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, TitheSpacing.md)
        // Settled rows recede — slight overall opacity reduction reinforces
        // the warm-neutral badge color. Don't go too low; the row must still
        // be readable so the user can see what was settled.
        .opacity(record.isSettled ? TitheOpacity.heavy : 1)
        // One coherent VoiceOver utterance instead of four disconnected
        // stops; the fulfill affordance survives as a named action
        // (2026-07 hardening, founder-approved money-surface batch).
        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowAccessibilityLabel)
        .accessibilityActions {
            if record.isOutstanding && record.method != .wellbeing {
                Button("fulfill", action: onFulfillTap)
            }
        }
    }

    /// Method, amount, outcome, ACH status when present, and time — joined
    /// so the row reads as one element.
    private var rowAccessibilityLabel: String {
        var parts = [record.method.ledgerLabel, amountText, outcomeLabel]
        if record.method == .future, !record.isSettled, let status = record.transferStatus {
            parts.append("ACH \(status)")
        }
        parts.append(record.triggeredAt.formatted(date: .omitted, time: .shortened))
        return parts.joined(separator: ", ")
    }

    // MARK: - Computed Display

    /// Outstanding rows use primary text. Settled rows use the warm-neutral
    /// settled token across the board so the row reads as receded.
    private var displayPrimaryColor: Color {
        record.isSettled ? TitheColors.settled : TitheColors.primaryText
    }

    /// Label shown in the outcome chip slot. Settled wins over completed, and a
    /// fitness row gets the fitness vocabulary (R2) — both decided in one place so
    /// the chip's word and its color can never disagree.
    private var outcomeLabel: String {
        LedgerView.outcomeLabel(method: record.method, outcome: record.outcome, isSettled: record.isSettled)
    }

    private var outcomeColor: Color {
        LedgerView.outcomeTone(method: record.method, outcome: record.outcome, isSettled: record.isSettled).color
    }

    private var amountText: String {
        switch record.method {
        case .future, .cause:
            return String(format: "$%.2f", record.amountOrGoal)
        case .wellbeing:
            return LedgerView.goalDescription(for: record.goalType, amount: record.amountOrGoal)
        }
    }
}

// MARK: - Settled Helper

private extension ConsequenceRecord {
    /// True for records that have been fulfilled through the Settlement flow.
    /// Distinct from `outcome == .completed` for fresh consequences — both
    /// flip outcome to completed, but only settled records carry a non-nil
    /// `settledAt`. The ledger reads this to show the warm-neutral `settled`
    /// badge instead of the standard "Completed" label.
    var isSettled: Bool {
        outcome == .completed && settledAt != nil
    }
}

// MARK: - FulfillSheet

/// Single summary screen for the fulfill action. Honors locked CMO Ruling 1:
/// NO confirmation modal. There is no "are you sure" copy and no cancel CTA —
/// the user can swipe down to dismiss (standard iOS), or tap `fulfill` to
/// run the action as the final tap. The summary exists to give one beat of
/// consciousness about which obligation is being closed, not to ask permission.
///
/// The sheet owns the settle call and renders rail-failure outcomes inline
/// (`needsRelink` / `failed`) rather than dismissing
/// silently. Success (`settled`) and the charity hand-off (`awaitingDonation`)
/// report back to the parent via closures so it can toast + reload or dismiss.
private struct FulfillSheet: View {

    let record: ConsequenceRecord
    let charityName: String?
    let performSettle: () async -> SettlementService.SettleResult
    let onSettled: (ConsequenceRecord) -> Void
    let onAwaitingDonation: () -> Void

    @State private var isWorking = false
    @State private var failure: FulfillFailure?
    /// Ruling H (Slice 4): the member claimed and the witness has not confirmed
    /// yet. The window is open and the claim already spent the ONE billed
    /// check, so the CTA must not stay live — a second tap would run another
    /// `refresh: true` check on the same open window. Latched until the sheet
    /// is dismissed; the real pending surface is Slice 5.
    @State private var awaitingWitness = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Failure Surface

    /// Inline failure states the sheet renders without dismissing. Copy stays
    /// in the brand register: lowercase, non-alarming, and reinforcing the
    /// integrity stance — an unfulfilled obligation "stays in your ledger"
    /// rather than disappearing or being framed as the user's error. Echoes
    /// the locked Ruling B confirmation copy ("it's in your ledger").
    private enum FulfillFailure: Equatable {
        case needsRelink
        case generic

        var message: String {
            switch self {
            case .needsRelink:
                return "your bank connection needs renewing in settings before this can move. it stays in your ledger."
            case .generic:
                return "that didn't go through. it stays in your ledger."
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: TitheSpacing.xl)

            Text(amountText)
                .font(TitheTypography.displayMedium)
                .foregroundColor(TitheColors.primaryText)
                .monospacedDigit()

            Spacer().frame(height: TitheSpacing.sm)

            Text(destinationText)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, TitheSpacing.xl)

            Spacer()

            // Inline failure message — appears above the CTA when a settle
            // attempt resolves to a rail failure. Non-destructive color
            // (secondaryText, not red) per the brand's anti-alarm stance;
            // the obligation persisting IS the consequence, not an error to
            // panic over.
            if let failure {
                Text(failure.message)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, TitheSpacing.xl)
                    .padding(.bottom, TitheSpacing.md)
                    .transition(.opacity)
                    .accessibilityLabel(failure.message)
            }

            // Single CTA — final action. No "confirm", no "are you sure",
            // no cancel button. The sheet's swipe-down gesture handles
            // dismissal universally; we don't reproduce it as a button.
            // After a failure the label becomes "try again" — same action,
            // honest about what a second tap does.
            Button {
                guard !isWorking, !awaitingWitness else { return }
                runSettle()
            } label: {
                ZStack {
                    Text(ctaLabel)
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.espressoDeep)
                        .opacity(isWorking ? 0 : 1)

                    if isWorking {
                        ProgressView()
                            .tint(TitheColors.espressoDeep)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(TitheColors.interactive)
                .cornerRadius(TitheRadius.none)
            }
            .disabled(isWorking || awaitingWitness)
            .opacity(awaitingWitness ? 0.5 : 1)
            .padding(.horizontal, TitheSpacing.xl)
            .padding(.bottom, TitheSpacing.xl)
            // While the check runs the visual label hides behind the spinner
            // but VoiceOver kept reading the stale CTA — say what is actually
            // happening on the money surface (a11y batch item 2).
            .accessibilityLabel(isWorking ? "Checking for your transfer" : ctaLabel)
            .accessibilityHint(awaitingWitness
                               ? "Nothing further to do here. Close this sheet."
                               : "Final action.")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TitheColors.background)
    }

    private var ctaLabel: String {
        if awaitingWitness { return "watching for your transfer" }
        return failure == nil ? "fulfill" : "try again"
    }

    // MARK: - Settle

    private func runSettle() {
        isWorking = true
        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) { failure = nil }
        Task { @MainActor in
            let result = await performSettle()
            isWorking = false
            switch result {
            case .settled(let updated):
                onSettled(updated)
            case .awaitingDonation:
                onAwaitingDonation()
            case .needsRelink:
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) { failure = .needsRelink }
            case .failed, .notEligible, .withdrawn:
                // `.withdrawn` is the integrity-bound revert: the witness saw a
                // pending row and its posted form contradicted it, so the
                // obligation is owed again and unclaimed. Deliberately NOT the
                // `awaitingWitness` latch — there is nothing to wait for, and a
                // genuine re-transfer needs a fresh billed check, so the CTA
                // stays live and reads "try again". The neutral line already in
                // the enum says the true thing: it didn't go through, and it
                // stays in the ledger.
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) { failure = .generic }
            case .attested(let updated):
                // Unreachable from this sheet (it calls settle, never attest),
                // but an attestation IS a settlement for the member.
                onSettled(updated)
            case .pendingWitness, .attestationRefused:
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                    awaitingWitness = true
                }
                // Ruling H (Slice 4, Task 8). A claim the witness has not yet
                // confirmed is neither a fulfillment nor a failure, and the
                // real surfaces for it — pending / verified / attested and the
                // refusal — are Slice 5 comps, founder-gated. Until they land
                // this sheet must not claim a settlement it does not have, and
                // must not offer "try again" on a live claim: that would
                // re-bill a Refresh. So it stops working and stays put.
                TitheLog.session.info("LedgerView settle: witness outcome with no Slice 4 surface — Slice 5 owns it")
            }
        }
    }

    private var amountText: String {
        let truncated = record.amountOrGoal.truncatingRemainder(dividingBy: 1) == 0
        return truncated
            ? String(format: "$%.0f", record.amountOrGoal)
            : String(format: "$%.2f", record.amountOrGoal)
    }

    /// Per-method destination subtitle. Charity surfaces the user's chosen
    /// charity name when available; defaults defensively if not. Savings
    /// is intentionally generic ("to your savings") — the user already
    /// knows which account they linked; surfacing the masked account
    /// number here would add noise without clarity.
    private var destinationText: String {
        switch record.method {
        case .future:
            // Member-named destination when set (founder-approved display
            // wiring); the fallback stays the compliance-reviewed line,
            // verbatim.
            if let name = OnboardingStore().loadDestinationName() {
                return "to \(name)"
            }
            return "to your savings"
        case .cause:
            if let charityName, !charityName.isEmpty {
                return "to \(charityName)"
            }
            return "to charity"
        case .wellbeing:
            return ""  // unreachable — fitness is not settleable
        }
    }
}

// MARK: - FulfilledToastModel

private struct FulfilledToastModel: Identifiable {
    let id = UUID()
    let detail: String
}

// MARK: - FulfilledToastView

/// Locked CMO copy: `fulfilled.` + lighter detail (`$10 moved to savings.`
/// / `$10 to [charity].`). One word + period. No celebration, no checkmark,
/// no "great work." Shorter / quieter than fresh-consequence confirmation.
private struct FulfilledToastView: View {
    let model: FulfilledToastModel

    var body: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.xs) {
            Text("fulfilled.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
            Text(model.detail)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
        }
        .padding(.horizontal, TitheSpacing.lg)
        .padding(.vertical, TitheSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.md)
        // Elevation = hairline + surface tone, never a drop shadow. The single
        // sanctioned shadow in the system is `Elevation.floatingControl`, and
        // its own doc scopes it to the circular control on the Exit Warning
        // nav-pill — "Nowhere else." A toast is not that control, so the shadow
        // is removed rather than migrated. The hairline also earns its keep in
        // dark mode, where a black shadow on a dark ground was doing nothing.
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.md)
                .strokeBorder(TitheColors.border, lineWidth: 1)
        )
    }
}

// MARK: - ACH Status Color Extension

private extension String {
    /// Returns the appropriate color for an ACH transfer status string.
    var achStatusColor: Color {
        switch self.lowercased() {
        // "processed" is what reconciliation actually writes (see
        // ConsequenceService.checkPendingTransfers); "completed" was the only value
        // mapped here, so a fully-settled transfer rendered in the same neutral grey
        // as "pending" — the one place a member can verify money landed read as
        // still-in-flight. Both spellings map to success. (audit P1)
        case "completed", "processed": return TitheColors.success
        case "failed", "cancelled":    return TitheColors.destructive
        default:                       return TitheColors.secondaryText  // "pending" and unknown
        }
    }
}

// MARK: - TitheMethod Extensions

extension TitheMethod {
    /// Human-readable label for display in the consequence ledger.
    var ledgerLabel: String {
        switch self {
        case .future:
            // Use the user's chosen destination type (Savings vs Investments)
            if let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.destinationType),
               let dest = DestinationType(rawValue: raw) {
                return dest.label.capitalized
            }
            return "Savings"
        case .cause:     return "Charity"
        case .wellbeing: return "Fitness"
        }
    }
}

// MARK: - ConsequenceOutcome Extensions

extension ConsequenceOutcome {
    /// Human-readable label for a MONEY row in the consequence ledger.
    ///
    /// Not the whole vocabulary any more. Since founder ruling R2 (2026-08-09) a
    /// `.wellbeing` row never reaches here — a movement obligation is not a dollar
    /// obligation and does not get "Owed" or "Expired". `LedgerView.outcomeLabel` is
    /// the method-aware entry point every row goes through; this stays as the money
    /// half it always was.
    var ledgerLabel: String {
        switch self {
        case .completed: return "Completed"
        case .owed:      return "Outstanding"   // design law 2026-08-28: "owed" banned member-facing
        case .pending:   return "In progress"
        case .expired:   return "Expired"
        }
    }

    // `ledgerColor` was here, and R2 left it with no callers while
    // `LedgerView.outcomeTone`'s money branch expressed the identical mapping. Two
    // definitions of one mapping — one of them dead, so nothing would have caught
    // them drifting — is precisely the shape this lane exists to remove, and the
    // color half of the vocabulary now lives in exactly one place: `OutcomeTone`.
    // `ledgerLabel` above stays because it is still the money branch's label source.
}

// MARK: - Preview

#Preview {
    NavigationStack {
        LedgerView()
            .preferredColorScheme(.dark)
    }
}
