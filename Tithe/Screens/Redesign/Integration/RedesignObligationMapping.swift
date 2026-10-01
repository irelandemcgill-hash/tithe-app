import Foundation

// MARK: - RedesignObligationMapping
//
// Obligation plan (2026-09-13), Task 1. Phase 7's four screens
// (`ObligationScreens.swift`) are router-only visual and name no service or
// money symbol (`ObligationScreensPinTests.testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine`)
// — this is the seam a real member's data crosses on its way to them, same
// shape as `RedesignHomeMapping` and `RedesignSessionLoopMapping`. Pure
// static functions over plain values; no clock, no store, no I/O of its own.
//
// Pinned row by row in `RedesignObligationMappingTests`.
enum RedesignObligationMapping {

    // MARK: - Ledger (`ledger`)

    struct LedgerInputs {
        let records: [ConsequenceRecord]
        let now: Date
        /// Step 3, Task 16: each money row's destination, the ONE resolver's
        /// (`DestinationNaming.destination`) for that record's method; the flow supplies it.
        let destination: (TitheMethod) -> String
    }

    /// The shipped display order: `LedgerView.groupByDate` groups newest-day-first
    /// and sorts each day's records newest-first, and a ledger has no other
    /// grouping to show — flattening reproduces the one order the member sees.
    static func ledgerRows(_ i: LedgerInputs) -> [RedesignLedgerRow] {
        LedgerView.groupByDate(i.records).flatMap(\.1).map { record in
            let status = ledgerStatus(record: record, now: i.now)
            let words = ledgerWords(record: record, destination: i.destination)
            return RedesignLedgerRow(
                amount: words.amount,
                destination: words.destination,
                status: status.word,
                note: ledgerNote(record: record, now: i.now),
                isPending: status.isPending,
                tier: ledgerTier(status: status.word)
            )
        }
    }

    /// Money rows read "$25" / "to Chase Savings" (the resolver's destination, Home's own "to %@");
    /// Fitness rows read their native-units figure and P-113 "read from Apple Health", never a
    /// dollar figure (Do-NOT #12).
    static func ledgerWords(record: ConsequenceRecord, destination: (TitheMethod) -> String) -> (amount: String, destination: String) {
        if record.method == .wellbeing {
            return (LedgerNarrative.movementPhrase(goalType: record.goalType, amount: record.amountOrGoal),
                    HomeRedirectsModule.Copy.stepsSource)
        }
        return (LedgerNarrative.formatDollars(record.amountOrGoal),
                RedesignHomeScreen.destinationLine(destination: destination(record.method)))
    }

    /// The board's B7 opacity rule, read off its rows: open items at 100% (Outstanding, Verified,
    /// Carried), settled at 85% (Settled, On your word, Completed, Closed), pending and lapsed at 70%.
    static func ledgerTier(status: String) -> RedesignLedgerRow.Tier {
        switch status {
        case "Pending", "Lapsed": return .quiet
        case "Settled", "On your word", "Completed", "Closed": return .settled
        default: return .open
        }
    }

    /// The status WORD and whether it is the one tinted status
    /// (`RedesignLedgerRow.isPending`). Fitness never becomes a money
    /// obligation (`ObligationPolicy.state` always answers `.notAnObligation`
    /// for it), so its three words are read directly from the record's own
    /// facts rather than through that policy.
    static func ledgerStatus(record: ConsequenceRecord, now: Date) -> (word: String, isPending: Bool) {
        if record.method == .wellbeing {
            if record.settledAt != nil { return ("Settled", false) }
            if record.outcome == .completed { return ("Completed", false) }
            return ("Carried", false)
        }
        switch ObligationPolicy.state(of: record, now: now) {
        case .outstanding: return ("Outstanding", false)
        case .pendingWitness: return ("Pending", true)
        case .verified: return ("Verified", false)
        case .attested: return ("On your word", false)
        case .lapsed: return ("Lapsed", false)
        case .notAnObligation:
            return (record.settledAt != nil || record.outcome == .completed) ? ("Settled", false) : ("Closed", false)
        }
    }

    /// "Opened 2 hours ago" inside a day, else "Aug 18" — P-8. Under 24h uses
    /// the member's own locale through `RelativeDateTimeFormatter`; at or past
    /// 24h a record's exact hour stops mattering and the date reads plainly.
    static func ledgerNote(record: ConsequenceRecord, now: Date, locale: Locale = .current) -> String {
        if now.timeIntervalSince(record.triggeredAt) < 86_400 {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            formatter.locale = locale
            return "Opened " + formatter.localizedString(for: record.triggeredAt, relativeTo: now)
        }
        return record.triggeredAt.formatted(Date.FormatStyle().month(.abbreviated).day().locale(locale))
    }

    // MARK: - Fulfill (`fulfill`)

    static func fulfillLinkState(hasDestination: Bool) -> FulfillScreen.LinkState {
        hasDestination ? .linked : .notLinked
    }

    /// Step 2, Task 8b (her B4 sheet, v2): "Rows: Amount and From." Linked draws the amount and
    /// the account it leaves; not linked draws the Amount row alone (D7: there is no From to show,
    /// and an empty row is never drawn). The destination is the headline's ("Move it into %@."),
    /// so no Into row repeats it.
    static func fulfillRows(linkState: FulfillScreen.LinkState, amount: String, source: String?) -> [TitheMoveRows.Row] {
        switch linkState {
        case .linked:
            return [.init(FulfillScreen.Copy.amountKey, amount), .init(FulfillScreen.Copy.fromKey, source ?? "")]
        case .notLinked:
            return [.init(FulfillScreen.Copy.amountKey, amount)]
        }
    }

    /// Fix round 2 (F5a). `settlementService.hasLinkedDestination` (the fact that decides
    /// `fulfillLinkState`) and `LinkedAccountStore().load()` (the account RECORD) are read from
    /// different places and can disagree; a linked sheet must never render an empty From row, so
    /// the source falls back to "Checking" (the shipped `CopyBank.Obligation.putInstruction`'s own
    /// naming for the source account). Step 2 fix round 1: the Into half is gone with the Into row.
    static func fulfillSourceLabel(_ source: String?) -> String {
        source ?? "Checking"
    }

    /// Hunt #20 (2026-09-20). The shipped Home branches on `.cause` for both its CTA and its note
    /// (`HomeView.swift:1144`, `:1433-1436`); the redesign's fulfil screen described every
    /// obligation as a bank transfer — "Move it into your savings." / "From … Into …" /
    /// "I've made the transfer" / "Tithe checks once each time you open it. It cannot move the
    /// money for you." — and then opened Every.org. Every one of those is false of a gift.
    ///
    /// Existing strings only — the gift arm OMITS the sub, the account rows and the footnote
    /// rather than replacing them (nothing is written). `giveInstruction` and `giveCTA` are the
    /// shipped Home's own (`CopyBank.swift:1865`, `:1876`), new to this surface and recorded as
    /// such in the copy register.
    ///
    /// `.wellbeing` takes the same arm as `.future` — byte-identical to the behaviour before this
    /// branch existed. A fitness record is never a money obligation (`ObligationPolicy.state`)
    /// and never reaches this screen, so the branch neither serves it nor changes it.
    ///
    /// Step 2 (rulings addendum 36, B4): `transferDestination` is the one resolved destination
    /// (`DestinationNaming.destination`) the transfer arm's `.linked` headline names. `destination`
    /// stays the gift arm's cause, with today's gift words unchanged (revision "Reading").
    ///
    /// DATED CORRECTION 2026-10-01 (addendum 51, P-165): the gift arm's headline is the sheet's own
    /// P-165, without the deadline; giveCTA stays Home's.
    static func fulfillCopy(method: TitheMethod,
                            amount: Int,
                            destination: String,
                            linkState: FulfillScreen.LinkState = .notLinked,
                            rows: [TitheMoveRows.Row]? = nil,
                            transferDestination: String = DestinationNaming.noAccountFallback)
        -> (headline: String, sub: String?, rows: [TitheMoveRows.Row], footnote: String?, cta: String) {
        guard method == .cause else {
            // Step 3, Task 15 (Q20): not linked, the primary is P-141 "Link the account" and opens
            // the link flow; the claim would only come back `.needsRelink`.
            return (headline: FulfillScreen.Copy.headline(for: linkState, destination: transferDestination),
                    sub: FulfillScreen.Copy.sub(for: linkState),
                    rows: rows ?? FulfillScreen.Copy.rows(for: linkState, amount: LedgerNarrative.formatDollars(Double(amount))),
                    footnote: FulfillScreen.Copy.footnote,
                    cta: method == .future && linkState == .notLinked ? FulfillScreen.Copy.linkCTA : FulfillScreen.Copy.cta)
        }
        // Step 3, Task 15 (Q21): the gift names its cause (P-143 "To") and says where it opens
        // (P-142).
        return (headline: FulfillScreen.Copy.giftHeadline(amount: amount, cause: destination),
                sub: nil,
                rows: [.init(FulfillScreen.Copy.amountKey, LedgerNarrative.formatDollars(Double(amount))),
                       .init(FulfillScreen.Copy.toKey, destination)],
                footnote: FulfillScreen.Copy.giftFootnote,
                cta: CopyBank.Obligation.giveCTA)
    }

    /// The shipped rule, `HomeView.swift:992`
    /// (`lastCheckCapability.flatMap { $0 == .available ? nil : $0 }`): the quiet attest link
    /// renders only where the witness cannot structurally operate — a capability that IS
    /// available, or that was never checked, shows nothing. `lastCheckCapability` is Home's own
    /// `@State` (`HomeView.swift:164`), refreshed from `settlementService.lastWitnessCapability`
    /// after each check (`:1272`) — a mirror of the service's in-process value, not a second
    /// source of truth.
    ///
    /// Citation corrected 2026-09-13 (plan 6 final review): this previously cited
    /// `HomeView.swift:924`, which lands inside the unrelated `.repair` hero case — not the
    /// attest rule at all. Verified against the file at `5a675ea`.
    ///
    /// FD-123(b), PROPOSED 2026-09-19. `windowHasPassed` is the second door:
    /// past `ObligationPolicy.windowCloses(for:)` no transfer can be witnessed,
    /// so `ObligationPolicy.attest` now allows the word whatever the capability
    /// — and the control has to be on screen for the member to reach it,
    /// including on the ordinary first render where no check has run yet this
    /// foreground and `capability` is nil. The label is `FulfillScreen.Copy
    /// .secondary` ("Confirm on my word"), already `final` in the copy register
    /// and already drawn by this screen; no string is added.
    ///
    /// Hunt #1, the mapping half (2026-09-20). The FD-123(b) conversion above was ruled for the
    /// FUTURE path; it also opened "Confirm on my word" on a PHILANTHROPY obligation, where one
    /// tap would close a gift no charity received. `method` is the first door now, ahead of both
    /// of the rules below. The POLICY half (`ObligationPolicy.attest`, a digest-pinned file) is
    /// unchanged and stays a founder proposal (Proposal 2) — this closes the control a finger
    /// can reach, not the rule behind it.
    ///
    /// CORRECTED 2026-09-20, FD-130(b) item (b), the controller's recommended option 1 (UX audit
    /// group 3, `.planning/proposals/2026-09-20-ux-audit-group-3/README.md`). This deliberately
    /// CONTRADICTS Hunt #1's closure above, on purpose, for one case: `ConsequenceService
    /// .handleDonationComplete` (a digest-pinned file, untouched) is the ONLY writer that settles
    /// a Philanthropy record, reached only by the `tithe://donation-complete` deep link. If a
    /// member gives and that link never fires (Safari closed, the redirect broken, the host
    /// down), the record stays outstanding forever with no route back except "Give now" again —
    /// a member locked out after paying is worse than a member taken at their word, which Future
    /// already allows once its own window has passed. So: past the window, a Philanthropy record
    /// gets the control back too, exactly as it read before Hunt #1's same-day fix. BEFORE the
    /// window, a charity obligation still shows nothing (Hunt #1's closure stands there — the
    /// witness-capability branch below is unreached by `.cause`, same as today).
    static func attestVisible(method: TitheMethod, capability: WitnessCapability?, windowHasPassed: Bool) -> Bool {
        if windowHasPassed { return method == .future || method == .cause }
        guard method == .future, let capability else { return false }
        return capability != .available
    }

    // MARK: - ObDebtSettle (`obDebtSettle`)

    /// "Carried 10 days" / "Carried 8 days" — the eyebrow's own grammar,
    /// generalized past the fixture's literal ten (P-5).
    static func carriedEyebrow(days: Int) -> String {
        "Carried \(days) \(days == 1 ? "day" : "days")"
    }

    /// `CopyBank.Home.carriedDaysLabel` — the Home alert card's sub-line,
    /// lowercase, same generalization as `carriedEyebrow`.
    static func carriedWindowLabel(days: Int) -> String {
        CopyBank.Home.carriedDaysLabel(days)
    }

    /// The carry card's native-units remaining deficit and the give card's
    /// dollar figure — the member's OWN set Tithe amount, never routed here
    /// (FD-6 is not answered by this mapping either).
    static func debtValues(debt: FitnessDebt, titheAmount: Double) -> (carry: String, give: String) {
        (
            LedgerNarrative.movementPhrase(goalType: debt.goalType, amount: debt.remainingDeficit),
            LedgerNarrative.formatDollars(titheAmount)
        )
    }

    // MARK: - Window disclosure (U-12, UX audit group 3, PROPOSAL 2026-09-20)
    //
    // `ObligationPolicy.windowCloses(for:)` (read-only; never edited here) has no render call
    // site — the member's first word of the 7-day window was `obLapsed`'s "The 7 days passed."
    // Fitness already states its own countdown (`CopyBank.Home.carriedWindowFormat`,
    // `HomeCarriedStandingCard.daysRemainingLabel`); this is the Future obligation's own line,
    // shown on `fulfill` and on Home's obligation card. FUTURE PATH ONLY — a gift has no deadline
    // in code (FD-129(c)), so a Philanthropy caller passes nil and nothing renders (Do-NOT #8).
    //
    // P-60a/b/c FINAL 2026-09-22 (founder, register T addendum 21; copy register rows added). Was: PROPOSED, not final — not in the copy register; this item is staged and
    // unlanded, and the strings are queued for the register only if the founder converts it.
    enum WindowDisclosureCopy {
        /// P-60c.
        static let lastDay = "Today is the last day to move it."
        /// P-60b, the singular.
        static let oneDayLeft = "1 day left to move it."
        /// P-60a, generalized past the literal examples in the drawing.
        static func daysLeft(_ n: Int) -> String { "\(n) days left to move it." }
    }

    /// Pure over `(now, windowCloses)`, table-tested at the boundaries: `remaining` is the time
    /// left before the window closes, floored to whole days. `obLapsed` owns what happens once
    /// the window has actually passed — this returns nil there, not a fourth sentence, so the two
    /// screens never disagree about whose state it is (Do-NOT #9).
    ///
    /// CORRECTED 2026-09-20 (fix round 1, reviewer). P-60c ("Today is the last day to move it.")
    /// used to fire for the whole final 24-HOUR BLOCK (`daysLeft == 0`), which is a calendar claim
    /// the arithmetic did not back: a record closing at 9:00am on day 7 said "today is the last
    /// day" starting at 9:00am on day 6, when the member in fact still had all of the next day.
    /// The under-24h branch now checks `calendar.isDate(now, inSameDayAs: windowCloses)` — "today"
    /// only when `now` and the close both fall on the SAME calendar day; otherwise the closing day
    /// is tomorrow, and the singular ("1 day left") says so. `calendar` is injectable (default
    /// `.current`) so a test can pin a time zone rather than depend on the machine running it.
    static func daysLeftToMoveLabel(now: Date, windowCloses: Date, calendar: Calendar = .current) -> String? {
        let remaining = windowCloses.timeIntervalSince(now)
        guard remaining > 0 else { return nil }
        let daysLeft = Int(remaining / 86_400)
        if daysLeft >= 2 { return WindowDisclosureCopy.daysLeft(daysLeft) }
        if daysLeft == 1 { return WindowDisclosureCopy.oneDayLeft }
        return calendar.isDate(now, inSameDayAs: windowCloses) ? WindowDisclosureCopy.lastDay : WindowDisclosureCopy.oneDayLeft
    }

    // MARK: - Account labels (Task 2, controller ruling R-b)

    /// The shipped `LinkedAccount.displayName` carries a masked "•••4289" suffix meant for a
    /// settings/receipt context; the fulfill node's `moveRows` draws only the plain
    /// "Chase Checking" pair the prototype shows — no mask, no bullet glyph. Pure string
    /// composition, no store read of its own; callers hand it the account's own facts.
    static func accountLabel(institution: String, type: String) -> String {
        institution + " " + type.capitalized
    }

    /// Step 2 controller ruling (2026-09-29, on D6): the linked destination's NAME everywhere a
    /// destination string is filled is the label the B4 Into row already draws ("Chase Savings"),
    /// not the raw Plaid `accountName` (which can be "Savings" or a long product name). One
    /// function, so `HomeView`'s destination input and the Into row cannot disagree.
    static func destinationLabel(for account: LinkedAccount?) -> String? {
        account.map { accountLabel(institution: $0.institutionName, type: $0.accountType) }
    }
}
