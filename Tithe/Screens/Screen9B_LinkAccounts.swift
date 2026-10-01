import SwiftUI

// MARK: - Screen 9B — Link Accounts
// Conditional: shown only when selectedMethod == .future (savings/investments path).
// Three-part screen:
//   1. Destination type choice (Savings vs Investments) — cosmetic, drives copy throughout app
//   2. Link checking account (source) — Plaid Link
//   3. Link destination account (savings/investment) — Plaid Link
// "Skip for now" allowed — consequences recorded as .owed until accounts linked.

struct Screen9B_LinkAccounts: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var bankService: BankConnectionService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Tracks which linking step we're on within this screen.
    enum LinkStep {
        case chooseDestination // Step 1: pick Savings vs Investments
        case linkChecking     // Step 2: Plaid Link for checking
        case linkDestination  // Step 3: Plaid Link for savings/investment
        case complete         // Both linked — ready to advance
    }

    @State private var linkStep: LinkStep = .chooseDestination

    /// Whether a Plaid Link sheet is actively presented.
    @State private var showingPlaidLink = false

    /// The member's own commitment (S4-2), captured on the complete step, where
    /// the source/destination accounts and amount are known.
    @State private var hasCommitted = false

    /// Set when the destination funding source could not be created (most often a
    /// non-ACH-routable brokerage/investment account). Surfaced on the destination
    /// step so the user can pick an ACH-capable account instead of silently
    /// advancing into a broken setup.
    @State private var destinationLinkError: String?
    @State private var isVerifyingDestination = false
    @State private var sourceLinkError: String?
    @State private var isVerifyingSource = false

    var body: some View {
        ZStack {
            // UI 2.0 "Paper" setup ground (mist) — fixed-light tokens only.
            AuditMistGround()

            VStack(spacing: 0) {
                // Self-chrome: bare back chevron (matches the sibling Paper setup
                // screens — KYC 09a, Amount 09). Back returns to the previous
                // onboarding screen (KYC), as before.
                HStack {
                    Button { state.goBack() } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(AppColor.ink62)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                    Spacer()
                }
                .padding(.horizontal, Space.xl)
                .padding(.top, Space.top)

                // Dynamic content based on step
                switch linkStep {
                case .chooseDestination:
                    destinationChoiceContent
                case .linkChecking:
                    linkCheckingContent
                case .linkDestination:
                    linkDestinationContent
                case .complete:
                    completeContent
                }

                Spacer()

                // Bottom actions
                bottomActions

                Spacer().frame(height: Space.xxl)
            }
        }
        .onAppear {
            // If user already chose and linked accounts (came back from later screen), restore state
            if state.linkedAccount != nil && state.linkedDestinationAccount != nil {
                linkStep = .complete
            } else if state.linkedAccount != nil {
                linkStep = .linkDestination
            }
        }
        .sheet(isPresented: $showingPlaidLink) {
            if let token = bankService.currentLinkToken {
                PlaidLinkView(
                    linkToken: token,
                    bankService: bankService,
                    onSuccess: { publicToken, institution, accountName, mask, type, accountId in
                        handleLinkSuccess(
                            publicToken: publicToken,
                            institutionName: institution,
                            accountName: accountName,
                            accountMask: mask,
                            accountType: type,
                            accountId: accountId
                        )
                        showingPlaidLink = false
                    },
                    onExit: {
                        bankService.handleExit()
                        showingPlaidLink = false
                    }
                )
                .titheTypeCeiling()
            }
        }
        // Redact in the App Switcher snapshot — institution names, account
        // labels, and masked numbers are financial identity data.
        .privacySensitive()
    }

    // MARK: - Step 1: Destination Choice

    private var destinationChoiceContent: some View {
        VStack(spacing: 0) {
            // Leading-aligned headline + sub, natural wrapping — matches the
            // KYC sibling (Screen9A) pattern.
            VStack(alignment: .leading, spacing: 12) {
                AppText.displayTitle("Where does your tithe go?")
                    .fixedSize(horizontal: false, vertical: true)

                Text("Choose where your money redirects when focus breaks.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.lg)

            Spacer().frame(height: 32)

            VStack(spacing: 10) {
                DestinationRadioRow(
                    title: "Savings",
                    subtitle: DestinationType.savings.subtitle,
                    isSelected: state.destinationType == .savings,
                    action: { state.destinationType = .savings }
                )
                // Founder ruling 2026-09-11 (savings-only at V1, `LinkAccountsPolicy`): the
                // Investments card is hidden while brokerage is off. The `|| state
                // .destinationType == .investments` keeps it showing for a member whose state
                // already carries `.investments` from an older install (pre-policy, or a flip
                // and un-flip): the ruling narrows what new members can PICK, not what an
                // already-selected member sees, so nobody is stranded on a card that vanished.
                if LinkAccountsPolicy.shippedDestinations.contains(.investments) || state.destinationType == .investments {
                    DestinationRadioRow(
                        title: "Investments",
                        subtitle: DestinationType.investments.subtitle,
                        isSelected: state.destinationType == .investments,
                        action: { state.destinationType = .investments }
                    )
                }
            }
            .padding(.horizontal, Space.xl)
        }
    }

    // MARK: - Step 2: Link Checking

    private var linkCheckingContent: some View {
        VStack(spacing: 0) {
            // Leading-aligned headline + sub, natural wrapping — matches the
            // KYC sibling (Screen9A) pattern.
            VStack(alignment: .leading, spacing: 12) {
                AppText.displayTitle("Link your checking account.")
                    .fixedSize(horizontal: false, vertical: true)

                Text("This is where your tithe is drawn from when you break focus early.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.lg)

            Spacer().frame(height: 40)

            if let account = state.linkedAccount {
                // Already linked — show confirmation
                linkedAccountBadge(account)
            } else if isVerifyingSource {
                // Holds here until the Dwolla source funding source is confirmed.
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(AppColor.ink)
                    Text("Setting up transfers…")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                linkAccountButton(label: "Connect Checking") {
                    sourceLinkError = nil
                    bankService.linkingPurpose = .source
                    Task { await bankService.fetchLinkToken() }
                }
                .onChange(of: bankService.linkState) { _, newState in
                    if case .ready = newState {
                        if bankService.mode == .mock {
                            mockLinkSuccess()
                        } else {
                            showingPlaidLink = true
                        }
                    } else if case .error(let linkError) = newState {
                        sourceLinkError = BankConnectionService.memberLine(for: linkError, purpose: .source)
                    }
                }
            }

            if let sourceLinkError {
                linkErrorLine(sourceLinkError)
            }
        }
    }

    // MARK: - Step 3: Link Destination

    private var linkDestinationContent: some View {
        VStack(spacing: 0) {
            let label = state.destinationType.label
            // Leading-aligned headline + sub, natural wrapping — matches the
            // KYC sibling (Screen9A) pattern.
            VStack(alignment: .leading, spacing: 12) {
                AppText.displayTitle("Link your \(label) account.")
                    .fixedSize(horizontal: false, vertical: true)

                Text("This is where your tithe lands when you break focus early.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.lg)

            Spacer().frame(height: 28)

            // The consent moment — founder's lines of record (CopyBank §12,
            // D2 revised). The witness observes this account read-only; the
            // copy states the four facts the code keeps. Strings come from
            // CopyBank ONLY — WitnessConsentCopyTests pins them verbatim.
            VStack(alignment: .leading, spacing: 10) {
                Text(CopyBank.WitnessConsent.headline)
                    .font(AppFont.labelStrong)
                    .foregroundColor(AppColor.ink)
                ForEach([CopyBank.WitnessConsent.access,
                         CopyBank.WitnessConsent.window,
                         CopyBank.WitnessConsent.retention], id: \.self) { line in
                    Text(line)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink62)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)

            Spacer().frame(height: 28)

            if let account = state.linkedDestinationAccount {
                linkedAccountBadge(account)
            } else if isVerifyingDestination {
                // Live destination linking holds here until the Dwolla funding
                // source is confirmed — the account isn't "linked" until then.
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(AppColor.ink)
                    Text("Setting up transfers…")
                        .font(AppFont.body)
                        .foregroundColor(AppColor.ink62)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                // The founder's CTA of record (D2) — deliberately not the
                // adaptive "Connect Savings/Investment Account" label.
                linkAccountButton(label: CopyBank.WitnessConsent.cta) {
                    destinationLinkError = nil
                    bankService.linkingPurpose = .destination
                    Task { await bankService.fetchLinkToken() }
                }
                .onChange(of: bankService.linkState) { _, newState in
                    if case .ready = newState {
                        if bankService.mode == .mock {
                            mockLinkSuccess()
                        } else {
                            showingPlaidLink = true
                        }
                    } else if case .error(let linkError) = newState {
                        destinationLinkError = BankConnectionService.memberLine(for: linkError, purpose: .destination)
                    }
                }
            }

            if let destinationLinkError {
                linkErrorLine(destinationLinkError)
            }

            // Show checking confirmation above
            if let source = state.linkedAccount {
                Spacer().frame(height: 24)
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(AppColor.ink40)
                        .accessibilityHidden(true)  // decorative; the text carries the meaning
                    Text(source.displayName)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink62)
                }
            }
        }
    }

    // MARK: - Complete

    /// The commitment (S4-2). Written verbatim to `tithe.commitment.text` on
    /// acceptance; the session gate enforces it.
    ///
    /// Part 2 plan 2, Task 6 (staged proposal): routed through `LinkCommitmentText.text(...)`,
    /// a shared, non-view helper the redesign live bridge also calls, so the formula has one
    /// implementation. Output unchanged.
    private var commitmentText: String {
        LinkCommitmentText.text(amount: Int(state.titheAmount), destinationLabel: state.destinationType.label)
    }

    private var completeContent: some View {
        VStack(spacing: 0) {
            AppText.displayHero("Linked.")
                .multilineTextAlignment(.center)

            Spacer().frame(height: 20)

            if let source = state.linkedAccount {
                accountRow(label: "From", account: source)
            }

            Spacer().frame(height: 12)

            Image(systemName: "arrow.down")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AppColor.ink40)
                .accessibilityHidden(true)

            Spacer().frame(height: 12)

            if let dest = state.linkedDestinationAccount {
                accountRow(label: "To", account: dest)
            }

            Spacer().frame(height: 24)

            // The settlement line: the member's own restatement of the commitment.
            Text(CopyBank.Commitment.moves(amount: Int(state.titheAmount), destination: state.destinationType.label))
                .foregroundColor(AppColor.ink62)
                .font(AppFont.body)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 28)

            TitheConsentRow(
                isOn: $hasCommitted,
                accessibilityLabel: commitmentText,
                onSuede: true
            ) {
                Text(commitmentText)
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, Space.lg)
    }

    private func accountRow(label: String, account: LinkedAccount) -> some View {
        HStack(spacing: 12) {
            AppText.eyebrow(label, color: AppColor.ink40)
                .frame(width: 44, alignment: .trailing)

            Text(account.displayName)
                .font(AppFont.body)
                .foregroundColor(AppColor.ink)
        }
    }

    // MARK: - Reusable Components

    private func linkedAccountBadge(_ account: LinkedAccount) -> some View {
        AccountCard(
            name: "\(account.institutionName) \(account.accountType.capitalized)",
            detail: "Connected ••••\(account.accountMask)"
        )
        .padding(.horizontal, Space.xl)
    }

    private func linkAccountButton(label: String, action: @escaping () -> Void) -> some View {
        SolidPill(
            title: label,
            isLoading: bankService.linkState == .loading,
            action: action
        )
        .padding(.horizontal, Space.xl)
    }

    /// The shared error-line rendering (rule of three: the source step, the
    /// destination step, and the token-fetch `.error` arm all needed the same
    /// bodySmall/oxblood/centered treatment before this extraction).
    private func linkErrorLine(_ message: String) -> some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 16)
            Text(message)
                .font(AppFont.bodySmall)
                .foregroundColor(AppColor.oxblood)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, Space.xl)
        }
    }

    // MARK: - Bottom Actions

    private var bottomActions: some View {
        VStack(spacing: 12) {
            switch linkStep {
            case .chooseDestination:
                SolidPill(title: "Continue") {
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .linkChecking
                    }
                }
                .padding(.horizontal, Space.xl)

            case .linkChecking:
                if state.linkedAccount != nil {
                    SolidPill(title: "Continue") {
                        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                            linkStep = .linkDestination
                        }
                        bankService.reset()
                    }
                    .padding(.horizontal, Space.xl)
                }

                if !isVerifyingSource {
                    skipButton
                }

            case .linkDestination:
                if state.linkedDestinationAccount != nil {
                    SolidPill(title: "Continue") {
                        withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                            linkStep = .complete
                        }
                    }
                    .padding(.horizontal, Space.xl)
                }

                // Hide skip while a destination link is verifying — otherwise the
                // in-flight Task could set linkedDestinationAccount after the user
                // has already advanced past this screen.
                if !isVerifyingDestination {
                    skipButton
                }

            case .complete:
                SolidPill(title: "Continue", isEnabled: hasCommitted) {
                    // Persist the exact commitment shown, plus an auditable
                    // server-side consent record (IP + timestamp). Part 2 plan 2,
                    // Task 6 (staged proposal): the three writes moved to
                    // LinkAccountsHandoff.recordCommitment, the same copy the
                    // redesign live bridge's recordCommitment() calls.
                    LinkAccountsHandoff.recordCommitment(
                        bankService: bankService,
                        amount: Int(state.titheAmount),
                        destinationLabel: state.destinationType.label
                    )
                    state.advance()
                }
                .padding(.horizontal, Space.xl)
                .animation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion), value: hasCommitted)
            }
        }
    }

    private var skipButton: some View {
        QuietAction(title: "I'll do this later") {
            state.advance()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Mock Link (DEBUG)

    /// Simulates a successful Plaid Link in mock mode without presenting the SDK.
    private func mockLinkSuccess() {
        let mock = bankService.mockLinkedAccount
        handleLinkSuccess(
            publicToken: mock.publicToken,
            institutionName: mock.institutionName,
            accountName: mock.accountName,
            accountMask: mock.accountMask,
            accountType: mock.accountType
        )
    }

    // MARK: - Plaid Link Handling

    // Part 2 plan 2, Task 6 v2 (staged proposal on `proposal/link-accounts-live-bridge`;
    // money-path HARD GATE). Re-based on the witness model 2026-09-11 (founder rulings that
    // date): the token-exchange / read-only-verification sequences below now run through
    // `LinkAccountsHandoff.linkSource`/`linkDestination`, the same shared copy the redesign live
    // bridge (`LinkAccountsLiveBridge`, that branch only) calls. No funding source is created or
    // checked; see `FUTURE-PATH-SELF-TRANSFER.md` for the model. Every line outside those two
    // calls is unchanged: `activeHandler = nil`, the mock-mode synchronous account write and
    // 0.8s beat, and the live-mode `isVerifyingSource`/`isVerifyingDestination` toggling. The
    // two hardcoded Dwolla-era error strings are gone: `.failed` now shows `linkFailureLine`
    // below, derived from `BankConnectionService.memberLine`.
    private func handleLinkSuccess(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String, accountId: String = "") {
        let account = LinkedAccount(
            institutionName: institutionName,
            accountName: accountName,
            accountMask: accountMask,
            accountType: accountType
        )

        switch bankService.linkingPurpose {
        case .source:
            sourceLinkError = nil
            if bankService.mode == .live {
                // Live: `recordLinkedAccount` performs the same local bookkeeping
                // `handleSuccess` would (save, publish, clear the active handler) WITHOUT
                // `handleSuccess`'s own detached exchange `Task`: `LinkAccountsHandoff
                // .linkSource` below awaits the ONE exchange itself, so calling
                // `handleSuccess` here too would exchange the same public token twice.
                bankService.recordLinkedAccount(account)
                // Commit the linked-account state + advance ONLY once the witness
                // exchange actually succeeds. If it fails, the backend holds no access
                // token for this account, so surface an error and let the member retry
                // rather than advancing into a silently broken link. Identity-match
                // verification stays non-blocking — it's a fraud signal, not a gate.
                isVerifyingSource = true
                Task {
                    let outcome = await LinkAccountsHandoff.linkSource(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
                    await MainActor.run {
                        isVerifyingSource = false
                        switch outcome {
                        case .linked:
                            state.linkedAccount = account
                            withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                                linkStep = .linkDestination
                            }
                        case .failed, .exited:
                            sourceLinkError = linkFailureLine(purpose: .source)
                        }
                    }
                }
            } else {
                // Mock mode: no backend wiring — link + advance after a brief beat.
                bankService.handleSuccess(
                    publicToken: publicToken,
                    institutionName: institutionName,
                    accountName: accountName,
                    accountMask: accountMask,
                    accountType: accountType,
                    accountId: accountId
                )
                state.linkedAccount = account
                Task {
                    try? await Task.sleep(for: .seconds(0.8))
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .linkDestination
                    }
                    bankService.reset()
                }
            }

        case .destination:
            bankService.activeHandler = nil
            destinationLinkError = nil
            if bankService.mode == .live {
                // Live: do NOT link optimistically. Commit the link + advance ONLY once
                // the witness exchange actually succeeds. Holding the link until success
                // keeps the Continue button from appearing mid-verification (it gates on
                // linkedDestinationAccount != nil).
                isVerifyingDestination = true
                Task {
                    let outcome = await LinkAccountsHandoff.linkDestination(bankService: bankService, account: account, publicToken: publicToken, accountId: accountId)
                    await MainActor.run {
                        isVerifyingDestination = false
                        switch outcome {
                        case .linked:
                            state.linkedDestinationAccount = account
                            withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                                linkStep = .complete
                            }
                        case .failed, .exited:
                            destinationLinkError = linkFailureLine(purpose: .destination)
                        }
                    }
                }
            } else {
                // Mock mode: no backend wiring — link + advance after a brief beat.
                state.linkedDestinationAccount = account
                Task {
                    try? await Task.sleep(for: .seconds(0.8))
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .complete
                    }
                }
            }
        }
    }

    /// The member-facing line for a `.failed` outcome from `LinkAccountsHandoff.linkSource`/
    /// `linkDestination` (Part 2 plan 2, Task 6 v2, witness model). Derived from `bankService
    /// .linkState` when the failure carries a real `PlaidLinkError`: the exchange's catch sets
    /// `.error(.linkError(...))` (`BankConnectionService.exchangePublicToken`), falling back to
    /// the same generic exchange-failed line (`.linkError`'s own mapping) for a `.failed` that
    /// reaches here with `linkState` in some other state. Replaces the two Dwolla-era hardcoded
    /// strings this task retires; no new user-facing string is introduced.
    ///
    /// The source arm always takes the fallback in practice: `linkSource` calls `reset()`
    /// (`linkState` back to `.idle`) before returning `.failed`, so by the time this runs for
    /// `purpose: .source` the state is already `.idle`, not `.error`. The destination arm has no
    /// such reset and does reach the `.error` branch. Both arms resolve to the same member-visible
    /// line either way, since `memberLine(for: .linkError(_))` ignores its payload.
    private func linkFailureLine(purpose: BankConnectionService.LinkingPurpose) -> String {
        if case .error(let linkError) = bankService.linkState {
            return BankConnectionService.memberLine(for: linkError, purpose: purpose)
        }
        return BankConnectionService.memberLine(for: .linkError(""), purpose: purpose)
    }
}

// MARK: - Destination radio row (UI 2.0 — Paper single-choice card)

/// Title + one-line subtitle with a trailing oxblood radio; selected = oxblood
/// border + filled radio (single selection → one oxblood per screen). The Paper
/// counterpart to the metallic `SilverCard` path picker, for the lighter
/// savings/investments choice. Local to Link accounts (its only caller).
private struct DestinationRadioRow: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            TitheHaptics.selection()
            action()
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(AppFont.labelStrong)
                        .foregroundColor(AppColor.ink)
                    Text(subtitle)
                        .font(AppFont.bodySmall)
                        .foregroundColor(AppColor.ink40)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)
                radio
            }
            .padding(Space.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
                    .strokeBorder(isSelected ? AppColor.oxblood : AppColor.hair,
                                  lineWidth: isSelected ? 1.5 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to choose")
    }

    private var radio: some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? AppColor.oxblood : AppColor.ink.opacity(0.30), lineWidth: 1.5)
                .frame(width: 22, height: 22)
            if isSelected {
                Circle().fill(AppColor.oxblood).frame(width: 11, height: 11)
            }
        }
        .animation(.easeOut(duration: 0.12), value: isSelected)
    }
}

#Preview {
    Screen9B_LinkAccounts()
        .environmentObject(OnboardingState())
        .environmentObject(BankConnectionService())
}
