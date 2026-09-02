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
        // fullScreenCover, not .sheet — Task 9 (register §L delta): the
        // All-Flows authority `node-fulfill.html` draws this surface with the
        // SAME chrome every other node in this flow family uses (status bar
        // + centered wordmark + back chevron + bottom home-indicator pill,
        // `pt-in` full-frame animation) and NOT the bottom-sheet rise class
        // (`th-sheet`/`tithe-sheet` in styles.css) any actual sheet node in
        // this comp set carries — see FulfillSheet's own doc comment for the
        // full evidence trail. `.presentationDetents`/`.presentationDragIndicator`
        // are dropped with the `.sheet`; the node's own back button
        // (dc-tpl 56) is FulfillSheet's new dismiss affordance.
        .fullScreenCover(item: $fulfillTarget) { record in
            // Ruling H boundary: this bool is read-only presentation state
            // (whether a savings destination is on file), NOT a money-path
            // decision — the exact same `hasLinkedDestination` fact
            // HomeView's own unlinked branches already read.
            let isLinked = record.method != .future || settlementService.hasLinkedDestination
            FulfillSheet(
                record: record,
                charityName: donationService.selectedCharity?.name,
                isLinked: isLinked,
                performSettle: {
                    let userId = authService.currentUser?.uid ?? ""
                    return await settlementService.settle(record: record, userId: userId)
                },
                // NEW seam (Task 9): the node draws a second CTA, "Confirm on
                // my word". This reaches the ALREADY-SHIPPED, already-tested
                // attestation path (`SettlementService.attestWithLiveCapability`
                // -> `ObligationPolicy.attest`, Ruling C) that HomeView's
                // `.pending` card has called since Slice 5 — no new business
                // logic, a second surface reaching an existing door.
                performAttest: {
                    let userId = authService.currentUser?.uid ?? ""
                    return await settlementService.attestWithLiveCapability(record: record, userId: userId)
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
                },
                onDismiss: { fulfillTarget = nil }
            )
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

// MARK: - Fulfill Screen Copy (static for testability, Task 9)

extension LedgerView {

    /// Formats a stake/goal amount as a whole or cents-precise dollar
    /// string — the same arithmetic the pre-Task-9 sheet used, now shared
    /// by both the big figure and the "Amount" detail row instead of
    /// duplicated at two call sites.
    static func fulfillAmountText(_ amountOrGoal: Double) -> String {
        let truncated = amountOrGoal.truncatingRemainder(dividingBy: 1) == 0
        return truncated
            ? String(format: "$%.0f", amountOrGoal)
            : String(format: "$%.2f", amountOrGoal)
    }

    /// The "Into" detail row's value (`node-fulfill.html` dc-tpl 74/215).
    /// `.future` unlinked reads the node's own literal "Not linked"; every
    /// other reachable state reuses the SAME per-method destination fact
    /// the pre-Task-9 sheet's `destinationText` already computed (member-
    /// named destination, charity name, or their defensive fallbacks) — as
    /// a row value instead of a full sentence, so the "to " preposition is
    /// dropped.
    static func fulfillIntoValue(method: TitheMethod, isLinked: Bool, destinationName: String?, charityName: String?) -> String {
        switch method {
        case .future:
            guard isLinked else { return CopyBank.Obligation.fulfillNotLinkedValue }
            return destinationName ?? "Your savings"
        case .cause:
            if let charityName, !charityName.isEmpty { return charityName }
            return "Charity"
        case .wellbeing:
            return ""  // unreachable — fitness is not settleable, same guard destinationText used
        }
    }

    /// The screen's headline + optional sub (`node-fulfill.html` dc-tpl
    /// 79/81). The node depicts exactly ONE state — `.future`, unlinked —
    /// and those two lines are reproduced byte-verbatim for it. No node
    /// evidence exists for the linked-savings or charity states, so rather
    /// than invent new copy this falls back to the SAME already-shipped,
    /// already-tested instruction lines `HomeView`'s inline obligation card
    /// already speaks for those exact states (`CopyBank.Obligation
    /// .putInstruction`/`.giveInstruction`); sub is omitted (nil) since
    /// neither instruction line has a node-authored second line to pair
    /// with.
    static func fulfillHeadlineSub(
        method: TitheMethod, isLinked: Bool, amountOrGoal: Double,
        destinationName: String?, charityName: String?
    ) -> (headline: String, sub: String?) {
        switch method {
        case .future:
            guard isLinked else {
                return (CopyBank.Obligation.fulfillUnlinkedHeadline, CopyBank.Obligation.fulfillUnlinkedSub)
            }
            let destination = destinationName ?? "your savings"
            return (CopyBank.Obligation.putInstruction(amount: Int(amountOrGoal), destination: destination), nil)
        case .cause:
            let cause = (charityName?.isEmpty == false) ? charityName! : "your cause"
            return (CopyBank.Obligation.giveInstruction(amount: Int(amountOrGoal), cause: cause), nil)
        case .wellbeing:
            return ("", nil)  // unreachable — fitness is not settleable
        }
    }

    /// The primary CTA's label (`node-fulfill.html` dc-tpl 261, "I've made
    /// the transfer" — adopted here as `CopyBank.Obligation.claimCTA`
    /// rather than a byte-divergent new constant for the node's straight
    /// apostrophe vs. `claimCTA`'s curly one; every other screen in this
    /// obligation family already speaks this exact phrase with the curly
    /// quote, and the export tool is the more likely source of that single
    /// glyph difference). `failed`/`awaitingWitness` labels are NOT
    /// depicted by the node (a static mock cannot show them) and are
    /// carried over unchanged from the pre-Task-9 sheet.
    ///
    /// DISCLOSED JUDGMENT CALL: the node's one depicted example pairs this
    /// label with an UNLINKED "Into" row ("Not linked") — the mock shows
    /// "I've made the transfer" even where there is nothing yet to check.
    /// Every OTHER obligation surface in this codebase
    /// (`HomeView.obligationCTATitle`, reused by `LapsedObligationView`)
    /// instead swaps to `CopyBank.Obligation.linkCTA` ("Link account") when
    /// unlinked. This task follows the node's literal byte over that
    /// sibling precedent — the task's own instruction is "CTA verbs
    /// preserved... unless the node contradicts, byte-check," and the
    /// shipped default before this task carried NO unlinked branch to
    /// preserve, so adding one now would be new logic, not preservation.
    /// A tap while unlinked still resolves safely either way:
    /// `SettlementService.settle` guards on `hasLinkedAccount()` first and
    /// returns `.needsRelink`, which this screen already renders inline
    /// (unchanged behavior). Flagged for the controller to weigh against
    /// the sibling screens' branch, not silently resolved.
    static func fulfillPrimaryCTALabel(failed: Bool, awaitingWitness: Bool) -> String {
        if awaitingWitness { return "watching for your transfer" }
        return failed ? "try again" : CopyBank.Obligation.claimCTA
    }
}

// MARK: - FulfillSheet

/// Full-screen fulfill surface (Tabs & Surfaces Task 9, All-Flows authority
/// `node-fulfill.html`).
///
/// SHEET-VS-SCREEN EVIDENCE (independently re-verified against the
/// corrected node, per this task's own instruction not to just inherit the
/// plan's pre-correction conclusion): `node-fulfill.html`'s outer wrapper
/// (`data-dc-tpl="34" data-node="fulfill"`) is structurally byte-identical
/// to `node-obLapsed.html`'s (Task 8, shipped as `LapsedObligationView`,
/// a `fullScreenCover`) — same `animation: ... pt-in` full-frame entrance
/// (never the bottom-sheet rise classes `th-sheet`/`tithe-sheet` that
/// `styles.css` defines but NO node in the `all-flows-unpacked` export
/// uses), same iOS status bar row (9:41 + signal/wifi/battery glyphs) at
/// the very top of the frame, same centered Tithe wordmark, same
/// `aria-label="Back"` chevron button, and the same bottom home-indicator
/// pill (`left: 131px; bottom: 9px`) — the device-chrome signature of a
/// surface drawn edge-to-edge over the FULL screen, not a partial-height
/// card sitting below the status bar with a drag grabber (what an actual
/// `.sheet(.medium)` node in this export would show instead). A
/// `grep -c "aria-label=\"Back\""`/`grep -c "9:41"` sweep of every
/// `node-*.html` in the export (41 files) found every one of them —
/// `fulfill` included — carries this same status-bar-top / home-indicator-
/// bottom pairing; this is the flow's uniform full-screen grammar, not an
/// artifact of this one node. Honors the plan's original Step 1 conclusion
/// (drawn full screen) and the correction's instruction to re-resolve
/// against the NEW node rather than inherit that conclusion unchecked —
/// both readings agree.
///
/// Reuses the SAME dark full-bleed composition `ConsequenceStandingView`/
/// `LapsedObligationView` already establish: flat `TitheDark.gateGround`
/// ground + `ExitGateGrain`, back-chevron-over-centered-monogram top bar.
/// Two divergences the node itself draws relative to those two siblings:
/// a centered eyebrow+68pt-figure block ABOVE the headline (dc-tpl 68-70,
/// `ConsequenceStandingView.standingBody`'s own shape, not
/// `LapsedObligationView`'s eyebrow-less one), and an itemized Amount/Into
/// detail-row list (dc-tpl 211-216) neither sibling screen has — built
/// from the ALREADY-SHIPPED `FactCell` (`CoreLoopControls.swift`,
/// commitReview's label/value row) plus the same bottom-hairline idiom
/// `SessionSetupView`/`SessionSetupPeripherals` already use for row
/// dividers, rather than a new row primitive.
///
/// WITNESS BOUNDARY: this screen still owns only PRESENTATION. The two
/// closures it calls — `performSettle` (`SettlementService.settle`) and
/// `performAttest` (`SettlementService.attestWithLiveCapability` ->
/// `ObligationPolicy.attest`, Ruling C) — are the SAME already-shipped,
/// already-tested seams `HomeView`'s inline obligation card already calls;
/// nothing about how a claim or an attestation is recorded changes here.
/// Honors locked CMO Ruling 1: no confirmation modal, no "are you sure"
/// copy. The dismiss affordance changes from `.sheet`'s swipe-down to the
/// node's own back button (`fullScreenCover` has no built-in interactive
/// dismiss) — same intent (leave with no confirmation), new mechanism.
private struct FulfillSheet: View {

    let record: ConsequenceRecord
    let charityName: String?
    /// Whether a savings destination is linked — read-only presentation
    /// fact the caller (`LedgerView`) computes from
    /// `settlementService.hasLinkedDestination`; this screen does no
    /// service reads of its own.
    let isLinked: Bool
    let performSettle: () async -> SettlementService.SettleResult
    let performAttest: () async -> SettlementService.SettleResult
    let onSettled: (ConsequenceRecord) -> Void
    let onAwaitingDonation: () -> Void
    let onDismiss: () -> Void

    @State private var isWorking = false
    @State private var failure: FulfillFailure?
    /// Ruling H (Slice 4): the member claimed (or attested, and the witness
    /// answered "keep watching") and nothing has confirmed yet. The window
    /// is open and a claim already spent the ONE billed check, so the CTA
    /// must not stay live — a second tap would run another `refresh: true`
    /// check on the same open window. Latched until the screen is
    /// dismissed; the real pending surface is `HomeView`'s `.pending` card.
    @State private var awaitingWitness = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Failure Surface

    /// Inline failure states the screen renders without dismissing. Copy
    /// stays in the brand register: lowercase, non-alarming, and
    /// reinforcing the integrity stance — an unfulfilled obligation "stays
    /// in your ledger" rather than disappearing or being framed as the
    /// user's error. Echoes the locked Ruling B confirmation copy ("it's in
    /// your ledger"). Unchanged from the pre-Task-9 sheet — the node has no
    /// evidence for this runtime-only state, so its copy is not touched.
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
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            VStack(spacing: 0) {
                topBar
                if dynamicTypeSize.isAccessibilitySize {
                    accessibilityBody
                } else {
                    standardBody
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
        }
        .showThirds()
    }

    // MARK: - Top bar (back chevron + centered wordmark — same posture
    // `ConsequenceStandingView.topBar`/`LapsedObligationView.topBar` already
    // give every dark full-bleed screen in this family; the node draws this
    // control at dc-tpl 56-58)

    private var topBar: some View {
        ZStack {
            Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
                .accessibilityHidden(true)
            HStack {
                Button(action: onDismiss) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(TitheDark.ink80)
                        .frame(width: 42, height: 42)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.leading, -6)
        }
        .frame(height: 42)
        .padding(.top, 24)
    }

    // MARK: - Standard layout (node dc-tpl 66: top-anchored content column,
    // gap 30, footnote + CTA group pinned toward the bottom)

    private var standardBody: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 24)
            VStack(spacing: 30) {
                eyebrowAmountBlock
                headlineSubBlock
                detailRows
            }
            if let failure {
                Spacer().frame(height: 20)
                failureText(failure)
            }
            Spacer()
            footnote
            Spacer().frame(height: 20)
            footer
        }
    }

    // MARK: - Accessibility-size fallback (AX5 reachability — the same
    // ScrollView-with-minHeight idiom `LapsedObligationView
    // .accessibilityBody`/`SessionCompleteBody.accessibilityLayout`
    // establish for this exact failure mode: a fixed layout that neither
    // scrolls nor shrinks silently clips content once Dynamic Type grows
    // past the standard range)

    private var accessibilityBody: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    VStack(spacing: 30) {
                        eyebrowAmountBlock
                        headlineSubBlock
                        detailRows
                    }
                    if let failure {
                        Spacer().frame(height: 20)
                        failureText(failure)
                    }
                    Spacer().frame(height: 30)
                    footnote
                    Spacer().frame(height: 20)
                    footer
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: geo.size.height)
                .padding(.vertical, 4)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    // MARK: - Eyebrow + figure (node dc-tpl 68-70 — `ConsequenceStandingView
    // .standingBody`'s own shape: centered eyebrow over a big tabular
    // figure). Eyebrow text reuses `ConsequenceOutcome.owed.ledgerLabel`
    // ("Outstanding") — this screen is reachable only for
    // `record.isOutstanding` (`outcome == .owed`), so the label is always
    // that word; not re-authored as a new literal, and not Task 10's
    // vocabulary territory (that task's own scope note excludes
    // `.outstanding` — no comp evidence changes that word).

    private var eyebrowAmountBlock: some View {
        VStack(spacing: 10) {
            Text(LedgerView.fulfillAmountText(record.amountOrGoal))
                .font(TitheType.display68)
                .tracking(TitheType.Tracking.display68)
                .monospacedDigit()
                .foregroundColor(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(record.outcome.ledgerLabel)
                .textCase(.uppercase)
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink62)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Headline + sub (node dc-tpl 71/79/81)

    private var headlineSubBlock: some View {
        let copy = LedgerView.fulfillHeadlineSub(
            method: record.method, isLinked: isLinked, amountOrGoal: record.amountOrGoal,
            destinationName: OnboardingStore().loadDestinationName(), charityName: charityName
        )
        return VStack(spacing: 11) {
            Text(copy.headline)
                .font(TitheType.title34Bold)
                .tracking(TitheType.Tracking.title34Bold)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            // FD-7 (.planning/FOUNDER-OPEN-DECISIONS.md): the node's own
            // sub-line style string here (dc-tpl 81: font-size:19px;
            // letter-spacing:-0.015em) is the SAME 19px-vs-body17 tension
            // FD-7 already tracks for sessionComplete / conseqConfirm /
            // conseqCompleted / obLapsed's sub-lines — this screen follows
            // the same shipped precedent (`body17`) those four already use,
            // for consistency across the family, rather than adding a
            // fifth, slightly-different rendering of what the raw CSS says
            // is one shared role. Unresolved pending founder word; not
            // fixed here (see FD-7 for the full list this ships alongside).
            if let sub = copy.sub {
                Text(sub)
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink80)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: Self.subMeasure, alignment: .center)
            }
        }
    }

    /// ≈28ch measure at 17pt (node dc-tpl 81: `max-width: 28ch`).
    private static let subMeasure: CGFloat = 260

    // MARK: - Amount / Into detail rows (node dc-tpl 211-216: two label/
    // value rows, each with a top hairline, plus a closing hairline).
    // `FactCell` (CoreLoopControls.swift, commitReview's own label/value
    // row) is the exact label-left/value-right/baseline shape the node
    // draws here; the top-hairline-per-row idiom is the same
    // `.overlay(alignment: .top) { Rectangle().fill(TitheDark.hairline)
    // .frame(height: 1) }` `SessionSetupView`/`SessionSetupPeripherals`
    // already use for row dividers.

    private var detailRows: some View {
        let intoValue = LedgerView.fulfillIntoValue(
            method: record.method, isLinked: isLinked,
            destinationName: OnboardingStore().loadDestinationName(), charityName: charityName
        )
        return VStack(spacing: 0) {
            detailRow(label: CopyBank.Obligation.fulfillAmountRowLabel, value: LedgerView.fulfillAmountText(record.amountOrGoal))
            detailRow(label: CopyBank.Obligation.fulfillIntoRowLabel, value: intoValue)
            Rectangle().fill(TitheDark.hairline).frame(height: 1)
        }
        .frame(maxWidth: .infinity)
    }

    private func detailRow(label: String, value: String) -> some View {
        FactCell(eyebrow: label, value: value)
            .padding(.vertical, 15)
            .overlay(alignment: .top) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
    }

    // MARK: - Footnote (node dc-tpl 258, verbatim — same `fineprint14`/
    // `ink62` pairing `ConsequenceStandingView`'s own footnote at this
    // exact node role already uses)

    private var footnote: some View {
        Text(CopyBank.Obligation.fulfillFootnote)
            .font(TitheType.fineprint14)
            .foregroundColor(TitheDark.ink62)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Inline failure message (runtime-only state; no node evidence,
    // copy unchanged from the pre-Task-9 sheet)

    private func failureText(_ failure: FulfillFailure) -> some View {
        Text(failure.message)
            .font(TitheType.fineprint14)
            .foregroundColor(TitheDark.ink70)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .center)
            .transition(.opacity)
            .accessibilityLabel(failure.message)
    }

    // MARK: - Footer (node dc-tpl 260: filled primary pill + quiet text
    // button, gap 8, centered — same two-control shape
    // `LapsedObligationView.footer` already builds)

    private var footer: some View {
        VStack(spacing: 8) {
            Button {
                guard !isWorking, !awaitingWitness else { return }
                run(performSettle)
            } label: {
                ZStack {
                    Text(primaryLabel)
                        .font(TitheType.ctaLabel17)
                        .tracking(TitheType.Tracking.ctaLabel17)
                        .foregroundColor(TitheDark.inkOnBlue)
                        .opacity(isWorking ? 0 : 1)
                    if isWorking {
                        ProgressView().tint(TitheDark.inkOnBlue)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
            .disabled(isWorking || awaitingWitness)
            .opacity(awaitingWitness ? 0.5 : 1)
            // While the check runs the visual label hides behind the
            // spinner but VoiceOver kept reading the stale CTA — say what
            // is actually happening on the money surface (a11y batch item 2).
            .accessibilityLabel(isWorking ? "Checking for your transfer" : primaryLabel)
            .accessibilityHint(awaitingWitness
                               ? "Nothing further to do here. Close this screen."
                               : "Final action.")

            // Secondary CTA (node dc-tpl 263, "Confirm on my word") — NEW in
            // Task 9. Reaches `performAttest` (`SettlementService
            // .attestWithLiveCapability`) unconditionally, matching the
            // node's own always-shown depiction; the underlying service
            // already degrades gracefully when the witness CAN operate
            // (`.attestationRefused`), which this screen folds into the
            // SAME `awaitingWitness` latch a `.pendingWitness` result gets
            // (see `run(_:)`) rather than surfacing it as an error — the
            // honest answer to "the witness can check, so it will" is
            // "Tithe is watching", not a failure state.
            Button {
                guard !isWorking, !awaitingWitness else { return }
                run(performAttest)
            } label: {
                Text(CopyBank.Obligation.attestCTA)
                    .font(TitheType.small16)
                    .foregroundColor(TitheDark.ink.opacity(0.66))
                    .frame(minHeight: 44)
                    .padding(.horizontal, 18)
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .disabled(isWorking || awaitingWitness)
            .opacity(awaitingWitness ? 0.5 : 1)
            .accessibilityLabel(CopyBank.Obligation.attestCTA)
            .accessibilityHint("Records your word instead of a bank check.")
        }
        .frame(maxWidth: .infinity)
    }

    private var primaryLabel: String {
        LedgerView.fulfillPrimaryCTALabel(failed: failure != nil, awaitingWitness: awaitingWitness)
    }

    // MARK: - Action (shared by both CTAs — same `SettleResult` switch the
    // pre-Task-9 sheet's `runSettle` used, now parameterized over WHICH
    // async seam produced the result so `performSettle` and `performAttest`
    // share one handler instead of two near-duplicate ones)

    private func run(_ action: @escaping () async -> SettlementService.SettleResult) {
        isWorking = true
        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) { failure = nil }
        Task { @MainActor in
            let result = await action()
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
                // An attestation IS a settlement for the member (Ruling C).
                onSettled(updated)
            case .pendingWitness, .attestationRefused:
                // `.pendingWitness`: the member claimed and the witness saw
                // nothing yet. `.attestationRefused`: the member asked to
                // attest but the witness CAN operate — `ObligationPolicy`'s
                // own doc calls reaching this "a caller bug" as a STANDING
                // choice, never a live decision, but tapping it here is not
                // a bug: it is the honest answer to "the witness can check,
                // so it will." Both fold into the same "nothing to do but
                // wait" latch.
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                    awaitingWitness = true
                }
                TitheLog.session.info("LedgerView fulfill: witness outcome with no dedicated surface here — HomeView's .pending card owns it")
            }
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
