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

    /// Nacha/Dwolla require the user to authorize debits of their account. Captured
    /// on the complete step, where the source/destination accounts and amount are known.
    @State private var hasAuthorizedDebit = false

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
                    }
                }
            }

            if let sourceLinkError {
                Spacer().frame(height: 16)
                Text(sourceLinkError)
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.oxblood)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, Space.xl)
            }
        }
    }

    // MARK: - Step 3: Link Destination

    private var linkDestinationContent: some View {
        VStack(spacing: 0) {
            // ── Comp: "Tithe Link Account.dc.html" (D2r2, 2026-08-20) ──
            // Two-segment step indicator: checking (done) · destination
            // (fills when the account links).
            HStack(spacing: 8) {
                Capsule().fill(AppColor.ink).frame(height: 3)
                Capsule()
                    .fill(state.linkedDestinationAccount != nil
                          ? AppColor.ink : AppColor.ink.opacity(0.16))
                    .frame(height: 3)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, 4)

            Spacer().frame(height: 26)

            // Centered title block — Bold 32, tight tracking, balanced wrap.
            VStack(spacing: 12) {
                Text(CopyBank.WitnessConsent.title)
                    .font(Font.custom(TitheTypography.Face.bold, size: 32, relativeTo: .title))
                    .tracking(-0.96)
                    .multilineTextAlignment(.center)
                    .foregroundColor(AppColor.ink)
                Text("This is where your tithe lands when you break focus early.")
                    .font(AppFont.bodyLarge)
                    .foregroundColor(AppColor.ink62)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 34)

            Spacer().frame(height: 34)

            // The consent moment — three icon rows, the comp's structure.
            // Strings come from CopyBank ONLY; WitnessConsentCopyTests pins
            // every headline and body verbatim (D2r2).
            VStack(alignment: .leading, spacing: 24) {
                witnessRow(icon: "eye",
                           title: CopyBank.WitnessConsent.headline,
                           body: CopyBank.WitnessConsent.access)
                witnessRow(icon: "clock.arrow.circlepath",
                           title: CopyBank.WitnessConsent.windowTitle,
                           body: CopyBank.WitnessConsent.window)
                witnessRow(icon: "checkmark",
                           title: CopyBank.WitnessConsent.retentionTitle,
                           body: CopyBank.WitnessConsent.retention)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)

            Spacer().frame(height: 30)

            if let account = state.linkedDestinationAccount {
                witnessAccountCard(account, status: .linked)
                    .padding(.horizontal, Space.xl)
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
                // The comp's pill CTA — 56pt capsule, espresso on paper-cream,
                // sentence case (D2r2 ends the uppercase chrome here).
                Button {
                    destinationLinkError = nil
                    bankService.linkingPurpose = .destination
                    Task { await bankService.fetchLinkToken() }
                } label: {
                    Text(CopyBank.WitnessConsent.cta)
                        .font(Font.custom(TitheTypography.Face.medium, size: 17, relativeTo: .body))
                        .foregroundColor(Color(hex: "F5F1EA"))  // comp btnFg
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Capsule().fill(TitheColors.espressoDeep))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Space.xl)
                .onChange(of: bankService.linkState) { _, newState in
                    if case .ready = newState {
                        if bankService.mode == .mock {
                            mockLinkSuccess()
                        } else {
                            showingPlaidLink = true
                        }
                    }
                }
            }

            if let destinationLinkError {
                Spacer().frame(height: 16)
                Text(destinationLinkError)
                    .font(AppFont.bodySmall)
                    .foregroundColor(AppColor.oxblood)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, Space.xl)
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

    /// The exact ACH debit authorization shown to and accepted by the user. Written
    /// verbatim to `tithe.poa.authorizationText` — the key SettlementService and
    /// ConsequenceService already send to Dwolla on every transfer.
    private var achAuthorizationText: String {
        let amount = Int(state.titheAmount)
        let source = state.linkedAccount?.displayName ?? "my linked checking account"
        let destination = state.linkedDestinationAccount?.displayName ?? "my linked \(state.destinationType.label) account"
        return "I authorize Tithe to debit \(source) $\(amount) each time I end a focus session early, and to transfer that amount to \(destination). This authorization stays in effect until I revoke it by removing my linked account in Settings or emailing support@takeyourtithe.com."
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

            // The settlement line: only the $ amount carries the lone oxblood
            // accent (the money moment); the rest stays ink.
            (Text("When focus breaks, ")
                .foregroundColor(AppColor.ink62)
             + Text("$\(Int(state.titheAmount))")
                .foregroundColor(AppColor.oxblood)
             + Text(" moves\nfrom checking to \(state.destinationType.label).")
                .foregroundColor(AppColor.ink62))
                .font(AppFont.body)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 28)

            TitheConsentRow(
                isOn: $hasAuthorizedDebit,
                accessibilityLabel: achAuthorizationText,
                onSuede: true
            ) {
                Text(achAuthorizationText)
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

    // MARK: - Witness Consent Comp Components (D2r2)

    /// One consent row from the comp: 22pt stroke icon · Medium 17 headline ·
    /// Roman 15 body at 62% ink.
    private func witnessRow(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .light))
                .foregroundColor(AppColor.ink.opacity(0.8))
                .frame(width: 22, height: 22)
                .padding(.top, 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppFont.labelStrong)
                    .foregroundColor(AppColor.ink)
                Text(body)
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// The comp's account-card states. `linked` is wired today; `pending`
    /// and `unreadable` are Slice 5's witness surfaces — the words are
    /// already pinned in CopyBank so they cannot drift before wiring.
    enum WitnessCardStatus { case linked, pending, unreadable }

    /// The linked-account card from the comp: blue 34pt tile, name, tail.
    private func witnessAccountCard(_ account: LinkedAccount,
                                    status: WitnessCardStatus) -> some View {
        let tail: String
        let tailColor: Color
        switch status {
        case .linked:
            tail = CopyBank.WitnessConsent.tailLinked(account.accountMask)
            tailColor = AppColor.ink.opacity(0.66)
        case .pending:
            tail = CopyBank.WitnessConsent.tailPending
            tailColor = AppColor.ink.opacity(0.66)
        case .unreadable:
            tail = CopyBank.WitnessConsent.tailUnreadable
            tailColor = AppColor.oxblood  // #D32929 — the comp's unreadable red
        }
        return HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 9)
                .fill(AppColor.babyBlue)
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: "building.columns")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(TitheColors.espressoDeep)
                )
                .accessibilityHidden(true)
            Text("\(account.institutionName) \(account.accountType.capitalized)")
                .font(AppFont.bodyLarge)
                .foregroundColor(AppColor.ink)
                .lineLimit(1)
            Spacer(minLength: 8)
            Text(tail)
                .font(AppFont.bodySmall)
                .foregroundColor(tailColor)
                .monospacedDigit()
        }
        .padding(EdgeInsets(top: 16, leading: 18, bottom: 16, trailing: 18))
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColor.ink.opacity(0.07)))
    }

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
                SolidPill(title: "Continue", isEnabled: hasAuthorizedDebit) {
                    let authText = achAuthorizationText
                    // Persist the exact authorization shown — consumed by SettlementService
                    // and ConsequenceService on every transfer — plus an auditable
                    // server-side consent record (IP + timestamp).
                    UserDefaults.standard.set(authText, forKey: "tithe.poa.authorizationText")
                    UserDefaults.standard.set(Date(), forKey: "tithe.poa.authorizationAcceptedAt")
                    Task { await bankService.recordConsent(type: "ach_authorization", text: authText) }
                    state.advance()
                }
                .padding(.horizontal, Space.xl)
                .animation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion), value: hasAuthorizedDebit)
            }
        }
    }

    private var skipButton: some View {
        QuietAction(title: CopyBank.WitnessConsent.later) {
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
