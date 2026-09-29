import SwiftUI

/// G2e, the email sheet (`design_handoff_tithe_launch/screenshots/system/G2e *.png`; board
/// `System Surfaces Workbench.dc.html`, four states: create, sign in, refused, reset sent).
/// Opened from the threshold (22) by "Create with email" / "Continue with email" and from the
/// sign-in-again gate (G2) by "Sign in with email". One sheet, two modes; the title is the mode.
///
/// Board rules, verbatim where quoted: "surface #2E1F13, 28px radius, large detent only (a
/// medium sheet fights the keyboard). Fields are quiet-tone cells (cream 8%, no stroke), 18px
/// radius, 6px air. Continue is the glass pill, disabled at 55% until the register says ok."
/// "Error is a notice, not a destructive act: 15px Medium, cream at 100%, under the fields.
/// Never rouge." "Any field edit clears the line. Continue stays enabled." "The link is
/// replaced in place by the sent line (P-89) at 70%. Shown for an unknown address too."
///
/// Plan `.planning/plans/2026-09-28-email-sign-in.md` (approved, register §T addendum 34).
/// The sheet talks to `AuthService` only; what it may submit and what a refusal reads as live
/// in `EmailAuthRegister`.
struct EmailAuthSheet: View {
    let mode: EmailAuthRegister.Mode

    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focus: Field?
    private enum Field { case email, password }

    private var validation: EmailAuthRegister.Validation {
        EmailAuthRegister.validate(email: email, password: password, mode: mode)
    }

    /// The notice under the fields: Firebase's refusal, or the register's own once the member
    /// has left the field it concerns.
    private var notice: String? {
        if let message = authService.errorMessage { return message }
        switch validation {
        case .invalidEmail where focus != .email:     return CopyBank.SignIn.errorInvalidEmail
        case .weakPassword where focus != .password:  return CopyBank.SignIn.errorWeakPassword
        default:                                      return nil
        }
    }

    private var emailAloneIsValid: Bool {
        EmailAuthRegister.validate(email: email, password: "x", mode: .signIn) == .ok
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text(mode == .create ? CopyBank.SignIn.createAccount : CopyBank.SignIn.signInAction)
                    .font(TitheTypography.displayHeadline)
                    .tracking(Metrics.titleTracking)
                    .foregroundStyle(TitheDark.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 12)
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(TitheDark.ink)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(CopyBank.SignIn.back)
            }
            .padding(.bottom, Metrics.titleGap)

            field(CopyBank.SignIn.emailPlaceholder, text: $email, secure: false, field: .email)
                .textContentType(mode == .create ? .username : .emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.next)
                .onSubmit { focus = .password }
                .padding(.bottom, Metrics.fieldAir)
            field(CopyBank.SignIn.passwordPlaceholder, text: $password, secure: true, field: .password)
                .textContentType(mode == .create ? .newPassword : .password)
                .submitLabel(.go)
                .onSubmit { submit() }

            if let notice {
                Text(notice)
                    .font(TitheTypography.noticeMedium15)
                    .foregroundStyle(TitheDark.ink)
                    .lineSpacing(Metrics.noticeLineSpacing)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Metrics.fieldInset)
                    .padding(.top, Metrics.noticeTop)
                    .accessibilityLabel(notice)
            }

            TithePillButton(CopyBank.SignIn.continueSignedIn, style: .glass,
                            enabled: validation == .ok, isWorking: authService.isLoading,
                            action: submit)
                .padding(.top, Metrics.ctaTop)

            if mode == .signIn {
                Group {
                    if authService.resetSent {
                        Text(CopyBank.SignIn.resetSent)
                            .font(TitheTypography.linkMedium16)
                            .foregroundStyle(TitheDark.ink.opacity(0.70))
                    } else {
                        Button(CopyBank.SignIn.resetPassword) {
                            Task { _ = await authService.sendPasswordReset(to: email) }
                        }
                        .font(TitheTypography.linkMedium16)
                        .foregroundStyle(TitheDark.ink.opacity(0.70))
                        .disabled(!emailAloneIsValid)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(.top, Metrics.linkTop)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Metrics.horizontalPadding)
        .padding(.top, Metrics.topPadding)
        .presentationDetents([.large])
        .presentationBackground(TitheDark.tile)
        .presentationCornerRadius(28)
        .preferredColorScheme(.dark)
        .onChange(of: email) { _, _ in authService.errorMessage = nil }
        .onChange(of: password) { _, _ in authService.errorMessage = nil }
        .onChange(of: authService.currentUser) { _, user in if user != nil { dismiss() } }
        .onChange(of: notice) { _, new in
            if let new { AccessibilityNotification.Announcement(new).post() }
        }
        .onAppear { focus = .email }
    }

    private func field(_ placeholder: String, text: Binding<String>, secure: Bool, field: Field) -> some View {
        Group {
            if secure {
                SecureField("", text: text, prompt: Text(placeholder).foregroundStyle(TitheDark.ink.opacity(0.55)))
            } else {
                TextField("", text: text, prompt: Text(placeholder).foregroundStyle(TitheDark.ink.opacity(0.55)))
            }
        }
        .font(TitheTypography.fieldRoman20)
        .foregroundStyle(TitheDark.ink)
        .padding(.horizontal, Metrics.fieldInset)
        .frame(height: Metrics.fieldHeight)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(TitheDark.quietTone))
        .focused($focus, equals: field)
        .accessibilityLabel(placeholder)
    }

    private func submit() {
        guard validation == .ok, !authService.isLoading else { return }
        Task {
            switch mode {
            case .create: await authService.createAccountWithEmail(email, password: password)
            case .signIn: await authService.signInWithEmail(email, password: password)
            }
        }
    }

    /// Measured on `G2e *.png` (804 x 1748 at 2x, so halved to points).
    enum Metrics {
        static let horizontalPadding: CGFloat = 28   // 56px
        static let topPadding: CGFloat = 28
        static let titleTracking: CGFloat = -0.03 * 44
        static let titleGap: CGFloat = 24
        static let fieldHeight: CGFloat = 60         // 120px
        static let fieldInset: CGFloat = 18
        static let fieldAir: CGFloat = 6             // "6px air"
        static let noticeTop: CGFloat = 12
        static let noticeLineSpacing: CGFloat = 15 * 0.4 - 3
        static let ctaTop: CGFloat = 22
        static let linkTop: CGFloat = 22
    }
}
