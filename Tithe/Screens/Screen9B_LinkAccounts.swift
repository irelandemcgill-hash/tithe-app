import SwiftUI

// MARK: - Screen 9B — Link Accounts (Onboarding Redesign Task 9 — suede token
// family, spec §3/§4/§7)
//
// Conditional: shown only when selectedMethod == .future (savings/investments path).
// Three-part screen:
//   1. Destination type choice (Savings vs Investments) — cosmetic, drives copy throughout app
//   2. Link checking account (source) — Plaid Link
//   3. Link destination account (savings/investment) — Plaid Link
// "Skip for now" allowed — consequences recorded as .owed until accounts linked.
//
// Ground/type/chrome moved onto the `TitheColors`/`TitheTypography` suede
// ramp (Task 7's audit restyle precedent), replacing `AppColor`/`AppFont`/
// `AuditMistGround`/`SolidPill`. The destination/source headlines adopt
// spec §3's Future rail locked copy (`CopyBank.FutureRail`); their subs and
// the destination-link step's sub keep their shipped content with the
// capitalization-law fix (member-facing "Tithe" the value noun, spec §6).
//
// §7 REFUSAL, held exactly: the witness/link consent block below
// (`CopyBank.WitnessConsent`) and the commitment pledge (`TitheConsentRow`
// in `completeContent`) are UNTOUCHED — content AND presentation, not just
// the strings. Both blocks are restyled by nothing in this diff; leaving
// their font/color on the pre-redesign tokens is a deliberate, narrower
// scope than the rest of the screen, chosen because this is named in the
// brief as the task's most sensitive surface and the named mutant is
// exactly "a consent string touched." `AccountCard`/`QuietAction`/
// `PlaidLinkView` are also untouched — shared components used well outside
// this task's file list (Task 4's precedent: restyle the screen, not the
// shared components it calls).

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
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(spacing: 0) {
                // Self-chrome: bare back chevron (matches the sibling suede
                // setup screens — Amount 09). Back returns to the previous
                // onboarding screen (KYC), as before.
                HStack {
                    Button { state.goBack() } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(TitheSuedeChrome.back)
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
            // sibling Amount (Screen9) pattern.
            VStack(alignment: .leading, spacing: 12) {
                Text(CopyBank.FutureRail.destinationHeadline)
                    .font(TitheTypography.suedeTitleEmphatic)
                    .tracking(-0.3)
                    .foregroundColor(TitheColors.espressoDeep)
                    .fixedSize(horizontal: false, vertical: true)

                Text(CopyBank.FutureRail.destinationSub)
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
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
                DestinationRadioRow(
                    title: "Investments",
                    subtitle: DestinationType.investments.subtitle,
                    isSelected: state.destinationType == .investments,
                    action: { state.destinationType = .investments }
                )
            }
            .padding(.horizontal, Space.xl)
        }
    }

    // MARK: - Step 2: Link Checking

    private var linkCheckingContent: some View {
        VStack(spacing: 0) {
            // Leading-aligned headline + sub, natural wrapping — matches the
            // sibling Amount (Screen9) pattern.
            VStack(alignment: .leading, spacing: 12) {
                Text(CopyBank.FutureRail.sourceHeadline)
                    .font(TitheTypography.suedeTitleEmphatic)
                    .tracking(-0.3)
                    .foregroundColor(TitheColors.espressoDeep)
                    .fixedSize(horizontal: false, vertical: true)

                Text(CopyBank.FutureRail.sourceSub)
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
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
                        .tint(TitheColors.espressoDeep)
                    Text("Setting up transfers…")
                        .font(TitheTypography.suedeSub)
                        .foregroundColor(TitheColors.ink70)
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
            // sibling Amount (Screen9) pattern. Headline stays dynamic
            // (Savings/Investments) — not one of spec §3's locked Future
            // rail strings, so it keeps its shipped, method-aware grammar.
            VStack(alignment: .leading, spacing: 12) {
                Text("Link your \(label) account.")
                    .font(TitheTypography.suedeTitleEmphatic)
                    .tracking(-0.3)
                    .foregroundColor(TitheColors.espressoDeep)
                    .fixedSize(horizontal: false, vertical: true)

                Text(CopyBank.FutureRail.destinationLinkSub)
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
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
                        .tint(TitheColors.espressoDeep)
                    Text("Setting up transfers…")
                        .font(TitheTypography.suedeSub)
                        .foregroundColor(TitheColors.ink70)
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
                        .foregroundColor(TitheColors.ink45)
                        .accessibilityHidden(true)  // decorative; the text carries the meaning
                    Text(source.displayName)
                        .font(TitheTypography.suedeMicro)
                        .foregroundColor(TitheColors.ink70)
                }
            }
        }
    }

    // MARK: - Complete

    /// The commitment (S4-2). Written verbatim to `tithe.commitment.text` on
    /// acceptance; the session gate enforces it.
    private var commitmentText: String {
        CopyBank.Commitment.statement(amount: Int(state.titheAmount), destination: state.destinationType.label)
    }

    private var completeContent: some View {
        VStack(spacing: 0) {
            Text("Linked.")
                .font(TitheTypography.suedeTerminal)
                .foregroundColor(TitheColors.espressoDeep)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 20)

            if let source = state.linkedAccount {
                accountRow(label: "From", account: source)
            }

            Spacer().frame(height: 12)

            Image(systemName: "arrow.down")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(TitheColors.ink45)
                .accessibilityHidden(true)

            Spacer().frame(height: 12)

            if let dest = state.linkedDestinationAccount {
                accountRow(label: "To", account: dest)
            }

            Spacer().frame(height: 24)

            // The settlement line: the member's own restatement of the commitment.
            // String source (CopyBank.Commitment.moves) is unchanged by this task.
            Text(CopyBank.Commitment.moves(amount: Int(state.titheAmount), destination: state.destinationType.label))
                .foregroundColor(TitheColors.ink70)
                .font(TitheTypography.suedeSub)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 28)

            // §7 REFUSAL: the commitment pledge below (TitheConsentRow,
            // hasCommitted, commitmentText) is UNTOUCHED — content AND
            // presentation, byte-for-byte from the pre-restyle screen.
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
            Text(label)
                .font(TitheTypography.suedeKicker)
                .tracking(2.2)
                .textCase(.uppercase)
                .foregroundColor(TitheColors.ink45)
                .frame(width: 44, alignment: .trailing)

            Text(account.displayName)
                .font(TitheTypography.suedeSub)
                .foregroundColor(TitheColors.espressoDeep)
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

    /// Shared CTA chrome for both Plaid Link steps. NOTE: one caller passes
    /// `CopyBank.WitnessConsent.cta` as `label` (the destination step) — this
    /// restyles the button's fill/shape only; the label argument, and the
    /// string it carries, are unchanged by this task.
    private func linkAccountButton(label: String, action: @escaping () -> Void) -> some View {
        TitheSuedeCTA(
            title: label,
            kind: .denim,
            isLoading: bankService.linkState == .loading,
            action: action
        )
        .padding(.horizontal, Space.xl)
    }

    /// The shared error-line rendering (rule of three: the source step, the
    /// destination step, and the token-fetch `.error` arm all needed the same
    /// treatment before this extraction).
    private func linkErrorLine(_ message: String) -> some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 16)
            Text(message)
                .font(TitheTypography.suedeMicro)
                .foregroundColor(TitheColors.rouge)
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
                TitheSuedeCTA(title: "Continue", kind: .denim) {
                    withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                        linkStep = .linkChecking
                    }
                }
                .padding(.horizontal, Space.xl)

            case .linkChecking:
                if state.linkedAccount != nil {
                    TitheSuedeCTA(title: "Continue", kind: .denim) {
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
                    TitheSuedeCTA(title: "Continue", kind: .denim) {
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
                // consequence-adjacent moment — the money commitment itself.
                TitheSuedeCTA(title: "Continue", kind: .red, isEnabled: hasCommitted) {
                    // Persist the exact commitment shown, plus an auditable
                    // server-side consent record (IP + timestamp).
                    UserDefaults.standard.set(commitmentText, forKey: "tithe.commitment.text")
                    UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "tithe.commitment.acceptedAt")
                    Task { await bankService.recordConsent(type: "commitment", text: commitmentText) }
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

    private func handleLinkSuccess(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String, accountId: String = "") {
        let account = LinkedAccount(
            institutionName: institutionName,
            accountName: accountName,
            accountMask: accountMask,
            accountType: accountType
        )

        switch bankService.linkingPurpose {
        case .source:
            // Use existing BankConnectionService flow — saves account, exchanges token.
            sourceLinkError = nil
            bankService.handleSuccess(
                publicToken: publicToken,
                institutionName: institutionName,
                accountName: accountName,
                accountMask: accountMask,
                accountType: accountType,
                accountId: accountId
            )
            if bankService.mode == .live {
                // Live: commit the linked-account state + advance ONLY once the Dwolla
                // SOURCE funding source actually exists. If it can't be created, the
                // rail has no account to debit, so surface an error and let the user
                // retry rather than advancing into a silently broken setup. Identity-
                // match verification stays non-blocking — it's a fraud signal, not a gate.
                isVerifyingSource = true
                Task {
                    let ok = await bankService.createDwollaFundingSource(
                        purpose: .source,
                        accountName: "\(institutionName) \(accountName)"
                    )
                    let _ = await bankService.verifyAccountOwnership(purpose: .source)
                    await MainActor.run {
                        isVerifyingSource = false
                        if ok {
                            state.linkedAccount = account
                            withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                                linkStep = .linkDestination
                            }
                        } else {
                            sourceLinkError = "We couldn't set up transfers from that account. Make sure it's a checking account that supports transfers, then try again."
                        }
                        bankService.reset()
                    }
                }
            } else {
                // Mock mode: no backend wiring — link + advance after a brief beat.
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
                // Live: do NOT link optimistically. A non-ACH-routable account
                // (common for pure investment/brokerage holding accounts) fails
                // funding-source creation; commit the link + advance ONLY once the
                // Dwolla destination funding source actually exists. Holding the
                // link until success keeps the Continue button from appearing mid-
                // verification (it gates on linkedDestinationAccount != nil).
                isVerifyingDestination = true
                Task {
                    await bankService.exchangePublicToken(publicToken, accountId: accountId)
                    let ok = await bankService.createDwollaFundingSource(
                        purpose: .destination,
                        accountName: "\(institutionName) \(accountName)"
                    )
                    await MainActor.run {
                        isVerifyingDestination = false
                        if ok {
                            state.linkedDestinationAccount = account
                            withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                                linkStep = .complete
                            }
                        } else {
                            destinationLinkError = "We couldn't set up transfers to that account. For investments, connect your brokerage's cash or spending account (the one with a routing and account number), or choose savings instead."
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
                        .font(TitheTypography.suedeCardTitle)
                        .foregroundColor(TitheColors.espressoDeep)
                    Text(subtitle)
                        .font(TitheTypography.suedeMicro)
                        .foregroundColor(TitheColors.ink45)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)
                radio
            }
            .padding(Space.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Selected fill: `TitheColors.selectionCream` — "cream-tinted
            // selected surface (audit pills, app rows)", its own doc comment
            // naming exactly this role.
            .background(
                isSelected ? TitheColors.selectionCream : Color.clear,
                in: RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
                    .strokeBorder(isSelected ? TitheColors.rouge : TitheColors.inkControl,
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
                .strokeBorder(isSelected ? TitheColors.rouge : TitheColors.ink.opacity(0.30), lineWidth: 1.5)
                .frame(width: 22, height: 22)
            if isSelected {
                Circle().fill(TitheColors.rouge).frame(width: 11, height: 11)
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
