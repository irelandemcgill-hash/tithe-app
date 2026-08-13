import SwiftUI

// MARK: - ReceiptView (UI 2.0 — "16 Receipt", paper ground)
//
// The post-execution receipt for an early-exit money consequence (shown for
// SessionService.phase == .earlyExit, after 14 Exit confirm). A hairline ledger
// of what moved, with the amount as the lone oxblood accent and a running
// "to date" total. Amount/destination/account come from synchronous state (the
// consequence transfer is created async on the rail, so its id/status aren't yet
// reliable here); the to-date total reads the persisted ledger.

struct ReceiptView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Rows cascade in line by line — "what moved", revealed as a ledger.
    @State private var rowsShown = 0

    /// The record this receipt is actually reporting on — the most recent money
    /// consequence in the ledger.
    ///
    /// The receipt used to render entirely from onboarding CONFIG, so it asserted
    /// "What moved · $10.00 · Pending · settles in 1–3 days" on every path that
    /// reaches `.earlyExit` — including the ones where nothing moved: no linked
    /// account, missing authorization text, a failed transfer, or a suppressed
    /// trigger. The "I'll do this later" skip in Screen9B makes the no-account path
    /// mainline, so this was not an edge case. (audit P1)
    private var latestRecord: ConsequenceRecord? {
        ConsequenceStore().loadAll()
            .filter { $0.method != .wellbeing }
            .max { $0.triggeredAt < $1.triggeredAt }
    }

    /// True when the ledger says this obligation is still outstanding.
    private var isOwed: Bool { latestRecord?.outcome == .owed }

    /// Prefer the recorded amount over the configured one — they diverge whenever
    /// the member changed their tithe after the consequence fired.
    private var amountText: String {
        String(format: "$%.2f", latestRecord?.amountOrGoal ?? onboardingState.titheAmount)
    }

    private var destinationName: String {
        switch onboardingState.selectedMethod {
        case .future: return "Your Future"
        case .cause:  return onboardingState.selectedCharity?.name ?? "Your cause"
        default:      return "Your tithe"
        }
    }

    private var accountName: String? {
        guard onboardingState.selectedMethod == .future else { return nil }
        return onboardingState.linkedAccount?.displayName
    }

    private var totalLabel: String {
        onboardingState.selectedMethod == .cause ? "Given to date" : "Future to date"
    }

    /// Status row, method-aware (audit 2026-07-31, Area 2). The old single
    /// string — "Pending · settles in 1–3 days" — was savings settlement
    /// language shown on BOTH money paths. On the live charity path nothing
    /// settles over days: Every.org resolves through the deep link during the
    /// session (owed after five minutes, ConsequenceService.swift:71), and the
    /// very next screen says "the donation is complete." Same defect class the
    /// founder ruled out of ExitConfirmView.settleCopy the same day; this line
    /// hews to that ruled language. Flagged for a CMO pass (inline, per the
    /// dual-track copy policy). `.future` keeps the settles line deliberately —
    /// the founder deferred savings copy until the self-transfer UI exists.
    /// An `.owed` record means the obligation was recorded but nothing moved —
    /// promising a settlement there is the receipt lying about money. Say what is
    /// true and point at the place it can be resolved.
    private var statusText: String {
        if isOwed { return "Recorded, not yet settled" }
        return onboardingState.selectedMethod == .cause
            ? "Completing with Every.org"
            : "Pending, settles in 1–3 days"
    }

    /// Cumulative money moved for this method (persisted ledger). The just-fired
    /// consequence is created async on the rail, so it may land a beat after this
    /// view appears — the total corrects on next view.
    ///
    /// Outcome filter added 2026-08-02 (audit, Area 4): this summed EVERY record
    /// of the method — `.owed`, `.pending`, and `.expired` included — so "Given
    /// to date" counted donations that never completed and "Future to date"
    /// counted transfers that never executed. The house counting rule is
    /// documented twice: "the witness register reports money that actually
    /// moved, never money that might" (LedgerNarrative.swift:16-23, matching
    /// DashboardAccumulationEngine's precedent) — `.completed` only, which also
    /// covers `.owed` records later settled (settling flips the outcome). This
    /// row now obeys the same rule as every other money total in the app.
    private var toDateText: String {
        let total = ConsequenceStore().loadAll()
            .filter { $0.method == onboardingState.selectedMethod && $0.outcome == .completed }
            .reduce(0) { $0 + $1.amountOrGoal }
        return String(format: "$%.2f", total)
    }

    var body: some View {
        ZStack {
            AuditMistGround()

            VStack(alignment: .leading, spacing: 0) {
                // "What moved." is a claim. On an `.owed` record nothing did, and
                // the member is owed the truth on the screen that reports it.
                AppText.displayTitle(isOwed ? "What you owe." : "What moved.")
                    .padding(.top, Space.top)

                AppText.eyebrow("Recorded just now", color: AppColor.ink40)
                    .padding(.top, Space.xs)

                VStack(spacing: 0) {
                    receiptRow("Amount", amountText, valueColor: AppColor.oxblood, isFirst: true)
                        .appReveal(rowsShown > 0)
                    receiptRow("Destination", destinationName)
                        .appReveal(rowsShown > 1)
                    if let accountName {
                        receiptRow("Account", accountName)
                            .appReveal(rowsShown > 2)
                    }
                    receiptRow("Status", statusText)
                        .appReveal(rowsShown > (accountName != nil ? 3 : 2))
                }
                .padding(.top, Space.lg)

                Spacer()

                // Running total.
                HStack(alignment: .firstTextBaseline) {
                    AppText.eyebrow(totalLabel, color: AppColor.ink40)
                    Spacer()
                    Text(toDateText)
                        .font(AppFont.labelStrong)
                        .foregroundColor(AppColor.ink)
                        .monospacedDigit()
                }
                .padding(.bottom, 14)

                supportLine
                    .padding(.bottom, Space.lg)

                GhostPill(title: "Back to history") {
                    // Make the label true: flag the ledger route, then let the
                    // cover dismiss — HomeView (the tab-0 root since the
                    // Slice B dashboard retirement) consumes the flag on the
                    // ->idle transition and pushes Tithe History. At the
                    // post-money moment the button's promise and its behavior
                    // must not diverge (clear register).
                    UserDefaults.standard.set(true, forKey: HomeView.pendingLedgerRouteKey)
                    sessionService.returnToIdle()
                }
                .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
        .onAppear {
            let total = accountName != nil ? 4 : 3
            guard rowsShown < total else { return }
            if reduceMotion { rowsShown = total; return }
            for i in 0..<total {
                withAnimation(AppMotion.easeOut(0.45).delay(0.12 + Double(i) * AppMotion.staggerStep)) {
                    rowsShown = i + 1
                }
            }
        }
    }

    // MARK: - Rows

    private func receiptRow(_ label: String, _ value: String, valueColor: Color = AppColor.ink, isFirst: Bool = false) -> some View {
        VStack(spacing: 0) {
            if !isFirst { Rectangle().fill(AppColor.hair).frame(height: 1) }
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                // textCase, not .uppercased(): VoiceOver gets the original
                // word ("Amount", "Status") instead of risking letter-by-
                // letter spelling on the money receipt (a11y batch item 21).
                Text(label)
                    .textCase(.uppercase)
                    .font(AppFont.fieldLabel)
                    .tracking(AppFont.Track.fieldLabel)
                    .foregroundColor(AppColor.ink40)
                Spacer(minLength: 16)
                Text(value)
                    .font(AppFont.body)
                    .foregroundColor(valueColor)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 14)
            .frame(minHeight: 44)
        }
        .accessibilityElement(children: .combine)
    }

    private var supportLine: some View {
        Button {
            if let url = URL(string: "mailto:support@takeyourtithe.com") {
                UIApplication.shared.open(url)
            }
        } label: {
            (Text("Something look wrong? ").foregroundColor(AppColor.ink40)
             + Text("Contact support").foregroundColor(AppColor.ink).underline())
                .font(AppFont.bodySmall)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Contact support")
    }
}

#Preview {
    ReceiptView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
}
