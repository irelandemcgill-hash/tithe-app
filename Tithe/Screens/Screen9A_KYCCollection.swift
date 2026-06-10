import SwiftUI
import FirebaseAuth

/// Screen 9A — KYC collection for the savings (.future) method. (Suede form screen.)
///
/// Moving money between the user's own bank accounts (me-to-me ACH) requires a
/// *verified* Dwolla customer, which in turn requires identity details. We collect
/// the minimum Dwolla asks for (legal address, DOB, SSN last-4) and hand it straight
/// to the payments processor via `createDwollaCustomer`. The backend creates — or
/// upgrades an existing unverified customer to — a verified customer.
///
/// Privacy: the SSN lives only in this view's local `@State`. It is never written to
/// `OnboardingState`, SwiftData, or any persistent store, and is dropped the moment
/// this screen is torn down.
///
/// Copy here is the brand's *clear register* — plain, serious, no wit (this is a
/// money/identity moment). Final wording to be confirmed via `tithe-cmo`.
/// Design: suede wash form screen — fixed suede tokens only (TITHE-DESIGN-SYSTEM.md).
struct Screen9A_KYCCollection: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var bankService: BankConnectionService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Identity fields. SSN is the last 4 digits only and never leaves local state
    // except in the single call to the payments processor.
    @State private var address1 = ""
    @State private var city = ""
    @State private var usState = ""
    @State private var postalCode = ""
    @State private var dateOfBirth = Self.defaultDOB
    @State private var ssnLast4 = ""

    @State private var isSubmitting = false
    @State private var errorMessage: String?

    // Dwolla requires the end user to accept Dwolla's ToS + Privacy when a verified
    // customer is created. Gated, not pre-checked.
    @State private var hasAcceptedDwollaTerms = false
    @State private var showDwollaTerms = false
    @State private var showDwollaPrivacy = false

    private static let defaultDOB: Date = {
        // Default the picker ~25 years back so it lands in a plausible range.
        Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    }()

    private var isFormValid: Bool {
        !address1.trimmed.isEmpty
            && !city.trimmed.isEmpty
            && usState.trimmed.count == 2
            && postalCode.count == 5
            && ssnLast4.count == 4
    }

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: TitheSpacing.lg) {
                        Spacer().frame(height: 88)

                        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                            Text("Verify your identity")
                                .font(TitheTypography.suedeTitle)
                                .tracking(-0.7)
                                .foregroundColor(TitheColors.espressoDeep)

                            Text("Moving money into your own savings means your bank has to confirm it's really you. These details go straight to our payments partner to set that up. We don't store them.")
                                .font(TitheTypography.suedeSub)
                                .foregroundColor(TitheColors.ink70)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        SuedeField(label: "Legal address") {
                            TextField("123 Main St", text: $address1)
                                .textContentType(.fullStreetAddress)
                                .autocorrectionDisabled()
                        }

                        SuedeField(label: "City") {
                            TextField("Brooklyn", text: $city)
                                .textContentType(.addressCity)
                                .autocorrectionDisabled()
                        }

                        HStack(spacing: TitheSpacing.md) {
                            SuedeField(label: "State") {
                                TextField("NY", text: $usState)
                                    .textContentType(.addressState)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.characters)
                                    .onChange(of: usState) { _, newValue in
                                        let cleaned = newValue.uppercased().filter { $0.isLetter }
                                        usState = String(cleaned.prefix(2))
                                    }
                            }

                            SuedeField(label: "ZIP") {
                                TextField("11201", text: $postalCode)
                                    .keyboardType(.numberPad)
                                    .textContentType(.postalCode)
                                    .onChange(of: postalCode) { _, newValue in
                                        postalCode = String(newValue.filter(\.isNumber).prefix(5))
                                    }
                            }
                        }

                        SuedeField(label: "Date of birth") {
                            DatePicker(
                                "",
                                selection: $dateOfBirth,
                                in: ...Date(),
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                            .tint(TitheColors.espressoDeep)
                        }

                        SuedeField(label: "SSN (last 4)") {
                            SecureField("1234", text: $ssnLast4)
                                .keyboardType(.numberPad)
                                .onChange(of: ssnLast4) { _, newValue in
                                    ssnLast4 = String(newValue.filter(\.isNumber).prefix(4))
                                }
                        }

                        if let errorMessage {
                            // Errors on suede use rougeDark — the adaptive
                            // .destructive token would flip illegible in dark mode.
                            Text(errorMessage)
                                .font(Font.custom("Inter18pt-Regular", size: 14, relativeTo: .footnote))
                                .foregroundColor(TitheColors.rougeDark)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isStaticText)
                        }

                        TitheConsentRow(
                            isOn: $hasAcceptedDwollaTerms,
                            accessibilityLabel: "I agree to Dwolla's Terms of Service and Privacy Policy",
                            onSuede: true
                        ) {
                            VStack(alignment: .leading, spacing: TitheSpacing.xs) {
                                Text("Tithe moves money through Dwolla, our payments partner. By continuing, you agree to Dwolla's Terms of Service and Privacy Policy.")
                                    .font(Font.custom("Inter18pt-Regular", size: 13, relativeTo: .footnote))
                                    .foregroundColor(TitheColors.ink70)
                                    .lineSpacing(4)
                                    .fixedSize(horizontal: false, vertical: true)
                                HStack(spacing: TitheSpacing.sm) {
                                    Button("Dwolla Terms") { showDwollaTerms = true }
                                        .frame(minHeight: 44)
                                    Text("·").foregroundColor(TitheColors.ink45)
                                    Button("Dwolla Privacy") { showDwollaPrivacy = true }
                                        .frame(minHeight: 44)
                                }
                                .font(Font.custom("Inter18pt-Medium", size: 13, relativeTo: .footnote))
                                .foregroundColor(TitheColors.rougeDark)
                            }
                        }
                        .padding(.top, TitheSpacing.xs)
                    }
                    .padding(.bottom, TitheSpacing.lg)
                }

                // When identity is filled but the terms box is unchecked, say so —
                // otherwise the disabled Continue is a silent dead-end.
                if isFormValid && !hasAcceptedDwollaTerms {
                    Text("Check the box above to agree to Dwolla's terms and continue.")
                        .font(TitheTypography.suedeMicro)
                        .foregroundColor(TitheColors.ink70)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, TitheSpacing.sm)
                        .transition(.opacity)
                }

                TitheSuedeCTA(
                    title: isSubmitting ? "Verifying…" : "Continue",
                    kind: .red,
                    isEnabled: canSubmit && !isSubmitting
                ) {
                    submit()
                }
                .animation(TitheAnimation.motion(.easeInOut, reduceMotion: reduceMotion), value: canSubmit)
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
        .sheet(isPresented: $showDwollaTerms) {
            NavigationStack {
                LegalWebView(url: LegalLinks.dwollaTerms)
                    .navigationTitle("Dwolla Terms")
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
        .sheet(isPresented: $showDwollaPrivacy) {
            NavigationStack {
                LegalWebView(url: LegalLinks.dwollaPrivacy)
                    .navigationTitle("Dwolla Privacy")
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    /// Continue is enabled only when identity is valid AND Dwolla's terms are accepted.
    private var canSubmit: Bool { isFormValid && hasAcceptedDwollaTerms }

    // MARK: - Submission

    private func submit() {
        guard canSubmit, !isSubmitting else { return }
        isSubmitting = true
        errorMessage = nil

        let (firstName, lastName, email) = deriveIdentity()
        let dobString = Self.dobFormatter.string(from: dateOfBirth)

        // Snapshot the sensitive values into locals for the async call. Nothing here
        // is persisted; SSN exists only for the duration of this request.
        let addr = address1.trimmed
        let cityValue = city.trimmed
        let stateValue = usState.trimmed
        let zip = postalCode
        let ssn = ssnLast4

        Task {
            let result = await bankService.createDwollaCustomer(
                firstName: firstName,
                lastName: lastName,
                email: email,
                address1: addr,
                city: cityValue,
                state: stateValue,
                postalCode: zip,
                dateOfBirth: dobString,
                ssn: ssn
            )

            if result == .verified {
                // Record Dwolla ToS acceptance for retention / dispute defense:
                // a device-local copy plus an auditable server-side record (IP + timestamp).
                UserDefaults.standard.set(Date(), forKey: "tithe.dwolla.tosAcceptedAt")
                UserDefaults.standard.set("dwolla-tos-v1", forKey: "tithe.dwolla.tosVersion")
                await bankService.recordConsent(type: "dwolla_tos", version: "dwolla-tos-v1")
            }

            await MainActor.run {
                isSubmitting = false
                // Savings me-to-me ACH requires a VERIFIED customer. Sandbox auto-verifies;
                // production adjudicates, so surface each Dwolla KYC state distinctly.
                switch result {
                case .verified:
                    state.advance()
                case .retry, .unverified:
                    errorMessage = "We couldn't verify those details. Double-check your name, address, date of birth, and the last 4 of your SSN, then try again."
                case .needsDocument:
                    errorMessage = "We need another way to verify your identity. Email support@takeyourtithe.com and we'll help you finish."
                case .suspended:
                    errorMessage = "There's a problem with this account that we can't resolve here. Email support@takeyourtithe.com."
                case .failed:
                    errorMessage = "Something went wrong. Check your connection and try again."
                }
            }
        }
    }

    private func deriveIdentity() -> (first: String, last: String, email: String) {
        let user = Auth.auth().currentUser
        let display = (user?.displayName ?? "").trimmingCharacters(in: .whitespaces)
        let parts = display.split(separator: " ", maxSplits: 1).map(String.init)
        let first = parts.first ?? "Tithe"
        let last = parts.count > 1 ? parts[1] : "Member"
        return (first, last, user?.email ?? "")
    }

    private static let dobFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
